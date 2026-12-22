---
name: bug-triage
description: "Triage a day-to-day Rails bug read-only until a root cause is verified at file:line. Requires a symptom, reproduction or log evidence, and 2–3 tested hypotheses. Use for defects and wrong behavior. Do not use for live outages, new features, diff review, or documentation-only work."
---
# bug-triage

## Purpose

Triage one day-to-day bug or defect in any Rails application. Stay read-only until the root cause is verified. Hand off a Triage Package. Do not start the fix in this skill.

This is not `.ai/workflows/production-incident.yaml`. That workflow is for a live outage: the app is down, error rate is spiking, or users cannot complete a critical path right now. A single wrong result, a failing request, or a bad job in an otherwise up app stays here.

This is not the file under `archive/game-studio-original/`. Do not read it, copy it, or edit `archive/`. This skill does not assign sprints, an incident commander, or paths under `production/`.

This is not `classify-legacy-findings` (legacy findings into change types) and not `tech-debt-analysis` (the debt register).

**Use when:** a bug, defect, regression, wrong value, failed request, or failed job needs a cause before anyone edits code.

**Do not use when:**

- The request is a new feature or enhancement and nothing is already wrong.
- The request is a review of a diff that already exists. Use `ponytail-review`, `review-rails-models`, `sql-review`, or `.ai/standards/code-review.md`.
- The request is documentation only. Use `document-module` or `document-user-guide`.
- The request is a live production outage. Use `.ai/workflows/production-incident.yaml`.

## Read-only gate

Do not edit application code, tests, schema, routes, or configuration in this skill. Do not "try a fix" to see if a hypothesis holds. Reading, searching, and asking are allowed.

If the bug capture or the evidence below is missing, list the gaps and stop. Do not invent a root cause.

The reply is the Triage Package. Write `docs/qa/triage-<slug>.md` only after the person approves that file.

## Inputs

Minimal bug capture, all of it, before any hypothesis:

- Symptom: expected behavior and actual behavior, in one or two sentences.
- Where it shows up: HTTP request, background job, mailer, console, or page. Name the action or job class when known.
- Who or what is affected, when known. Write "unknown" when it is not.

And one of these (both when they exist):

- Reproduction: numbered steps, or the request (method, path, params with secrets redacted) that produces the actual behavior.
- Evidence: a log excerpt or stacktrace. Keep the exception class and the first application frame. Redact secrets, tokens, and personal data.

Not required: a ticket id, a sprint, a hosting vendor, or a product name. The target is whatever Rails app is in the session.

## Outputs

A Triage Package / Handoff with these sections, in this order:

1. Symptom and reproduction/evidence
2. Tested hypotheses
3. Verified root cause (`file:line`), or an explicit statement that it is not established
4. Impact
5. Routing recommendation

No application diff.

## Execution Steps

1. **Capture** — Record the minimal bug capture. If expected vs actual is missing, ask once and stop.
2. **Evidence** — Require reproduction steps or a log/stacktrace. If neither is present, ask once and stop. Do not hypothesize from a one-line complaint.
3. **Locate** — Search only the path implied by the symptom (controller, model, service, job, serializer, view, mailer). Record candidate `file:line` locations. A cause without a line is not verified.
4. **Hypotheses** — State 2 or 3 hypotheses. Each one names the `file:line` it would implicate and the observation that would confirm or reject it. Do not open a fourth unless the first three are all rejected.
5. **Test** — For each hypothesis, read the code and compare it to the reproduction or the stack. Mark it `confirmed`, `rejected`, or `inconclusive`. Testing means reading and matching evidence. It does not mean editing.
6. **Cause** — A root cause is verified only when one hypothesis is `confirmed`, the others are `rejected` or `inconclusive`, and the confirmed one cites `file:line` plus the evidence that matches it. If none is confirmed, write "root cause not established" and do not pick a favorite.
7. **Impact** — State what breaks (response, persisted data, job, email), how often if known, and whether bad data may already be stored. Unknown stays unknown.
8. **Route** — Apply the routing table below. Name the next skill or role. Do not start that work in this skill.
9. **Package** — Emit the Triage Package. Wait for approval before writing a file.

## Routing

| Cause | Route |
|-------|--------|
| Business logic, API contract, validation, functional error, or wrong data. The cause is one verified `file:line`. | Backend fix path. Hand off to `backend-rails-developer`. The fix follows `.ai/standards/development.md` and `.ai/standards/testing.md`, including a regression check for non-trivial logic. This skill does not implement it. |
| Performance: N+1, slow query, missing index, memory bloat, or a slow background job. | `performance-audit`. A single SQL statement can also go to `sql-review` from that skill. Do not tune queries here. |
| Root cause still open across more than one module, or every hypothesis is inconclusive. | Deeper investigation before any edit. Name the modules and the question that is still open. Do not recommend a code change. |

## Validation Checklist

- [ ] Symptom states expected and actual behavior
- [ ] Reproduction steps or a redacted log/stacktrace is in the package
- [ ] Two or three hypotheses were tested and each is confirmed, rejected, or inconclusive
- [ ] Verified cause cites `file:line` and the evidence, or the package says the cause is not established
- [ ] Impact is stated without invented scope
- [ ] Routing matches the table and does not start the fix
- [ ] No application file was edited
- [ ] `archive/` was not read for this triage and was not modified
- [ ] A live outage was sent to `production-incident` instead of being forced through this skill

## Agent

`qa-engineer` — see `.ai/agents/qa-engineer.yaml`

The fix, when the route says so, is `backend-rails-developer`. Performance follow-up is `rails-architect` via `performance-audit`.
