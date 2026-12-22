---
name: performance-audit
description: "Diagnose end-to-end Rails performance read-only: N+1, query plans, indexes, memory, controller/serializer/view time, job throughput, and caching. Record a baseline and evidence at file:line. Complements sql-review. Optimizations stay separate from framework or gem upgrades."
---
# performance-audit

## Purpose

Diagnose performance of a Rails application from the request or job path through the database, allocations, and cache. Produce prioritized findings and concrete optimizations. Stay read-only until a person approves a specific change.

This complements `sql-review`. It does not replace it. `sql-review` owns correctness and the rewrite of one SQL or ActiveRecord query. This skill finds which paths are expensive and what kind of change removes the cost. When the lever is the SQL text or a single plan, cite `sql-review` and do not paste a second full SQL review here.

Web server workers, threads, and proxy timeouts belong to `nginx-puma-review`. Day-to-day functional bugs belong to `bug-triage`. A live outage belongs to `.ai/workflows/production-incident.yaml`.

**Use when:** a request, page, serializer, or background job is slow; memory grows; a queue backs up; or `bug-triage` routed a performance cause here.

**Do not use when:**

- The only proposed remedy is a newer Rails, Ruby, or gem. That is an update, not an optimization. List it under Updates and stop. Do not implement a version bump in this skill.
- The input is already one query and the question is only its plan or rewrite. Use `sql-review`.
- The question is nginx or Puma configuration. Use `nginx-puma-review`.
- The behavior is wrong and there is no timing, query-count, or memory evidence. Use `bug-triage`.

## Read-only gate

Do not edit application code, Gemfile, schema, or job configuration in this skill. Do not add a gem. Prefer the logger, the database `EXPLAIN`, and tools already in the Gemfile.

Show the report in the reply. Write `docs/qa/performance-<slug>.md` only after the person approves that file.

## Inputs

- The slow path: route, job class, or code range. A Triage Package from `bug-triage` is enough when it names the cause.
- Evidence already in hand: log lines, timing, query counts, a stack, or an `EXPLAIN`. Absence of numbers is allowed; the report must then say what to measure before any change.
- Schema context when an index is in question: `db/schema.rb` or the equivalent structure file.
- Standards: `.ai/standards/postgresql.md` or `.ai/standards/mysql.md`, and `.ai/standards/sidekiq-activejob.md` when the app uses ActiveJob or Sidekiq.

Detect the job adapter from the app (Sidekiq, ActiveJob's queue adapter, or Delayed Job). Do not assume Sidekiq. Do not recommend switching adapters as the optimization.

## Outputs

A diagnosis report:

1. Baseline (numbers, or the measurement to capture before any change)
2. Findings, highest cost first
3. Recommendations that work on the current Rails and gem versions
4. Updates (version bumps), kept out of the findings
5. Handoffs (`sql-review`, `review-db-migrations`, `nginx-puma-review`)

Each finding has a priority, a `file:line`, the evidence (query, timing, or memory), and one recommendation.

## What to cover

Consider every row. Write "no evidence in this path" when a row does not apply. Do not skip a row silently.

| Area | Look for | Evidence to record |
|------|----------|--------------------|
| N+1 | Association access inside a loop; missing `includes`, `preload`, or `eager_load`; the same query shape repeated per row | `file:line`, query count or the repeated SQL, the association |
| Query plan | A hot query's plan. PostgreSQL: `EXPLAIN` or `EXPLAIN (ANALYZE, BUFFERS)`. MySQL: `EXPLAIN` or `EXPLAIN ANALYZE` | Plan summary: access type, rows, index used or not. Hand the rewrite to `sql-review` |
| Indexes | Foreign keys without an index, a filter that cannot use the leading column, a large sequential scan on a hot path | `file:line` of the query, columns, and a one-line index sketch. Migration safety is `review-db-migrations` when someone writes it |
| Memory | `Model.all` or an unbounded relation materialized in Ruby, `each` where `find_each` / `in_batches` fits, loading rows only to count or pluck a column, job arguments that carry whole records | `file:line`, allocation or RSS number when present, otherwise the pattern and the command or log that would confirm it |
| Controller, serializer, view | Time outside SQL: serializer N+1, a view that queries, a helper that loads per row | `file:line` and timing or query count |
| Jobs and queues | Throughput, queue latency, retry storms, concurrency against the DB pool, one job doing a full-table walk. Sidekiq, ActiveJob, or Delayed Job — whichever the app uses | Queue name, job class `file:line`, latency or runtime, contention note |
| Caching | Repeated identical work where staleness is acceptable: `Rails.cache.fetch`, fragment cache, HTTP cache. Not the first fix for an N+1 | `file:line`, what is repeated, invalidation, and why a cache is safe |
| Baseline | Before and after for every recommendation | Metric (query count, p95, plan rows, allocations, queue latency), the before value, and the after check |

## Optimizations are not upgrades

A change that needs a newer Rails, Ruby, or gem is an **update**. Put it in Updates. It is not a finding and it is not the recommended optimization.

A slow query fixed with an index, a tighter scope, `includes`, batching, or a cache on the current version is an **optimization**.

If both exist, write two items. Do not merge them. This matches the split used by `classify-legacy-findings`, without requiring that workflow.

## Execution Steps

1. **Bound** — Name the path under diagnosis (one request, one job, or one page). Refuse a whole-app rewrite.
2. **Baseline** — Record the numbers already measured. If none exist, the first recommendation is how to measure with the logger, `EXPLAIN`, or a profiler already in the Gemfile. Do not optimize from a guess.
3. **Walk the path** — Read the controller or job, the model or service it calls, the serializer or view, and the queries it emits. Note `file:line` for each cost.
4. **Cover the table** — Fill every area above, including the "no evidence" rows.
5. **Delegate SQL** — For a query whose text or plan is the lever, state the evidence here and point at `sql-review` for the rewrite.
6. **Prioritize** — Order findings by how often the path runs times how expensive one run is. P1 is user-facing or queue-blocking. P3 is rare or small.
7. **Recommend** — One current-version change per finding. Name the after measurement. Sketch an index; do not write the migration.
8. **Separate updates** — Move version bumps to Updates.
9. **Report** — Emit the report. Wait for approval before writing a file or editing the app.

## Validation Checklist

- [ ] Scope is one path, not an unbounded app rewrite
- [ ] Baseline numbers are recorded, or the report names the measurement required before any edit
- [ ] Every area in the table is present, including explicit "no evidence" rows
- [ ] Each finding has priority, `file:line`, and query, timing, or memory evidence
- [ ] Recommendations work without a Rails, Ruby, or gem upgrade
- [ ] Version bumps sit under Updates, not under findings
- [ ] A single-query rewrite points at `sql-review` instead of duplicating it
- [ ] An index sketch points at `review-db-migrations` before a migration is written
- [ ] No application file, Gemfile, or schema was edited
- [ ] The job adapter was detected, not assumed

## Agent

`rails-architect` — see `.ai/agents/rails-architect.yaml`

Implementation after approval is `backend-rails-developer`. Query rewrite is `sql-review`. Migration safety is `review-db-migrations`.
