---
name: classify-legacy-findings
description: "Sort legacy-assessment findings into one change type each: update, optimization, security, bugfix, or debt. Optimization stays separate from updates. Use after the legacy review and the Docker runtime report, before the modernization plan."
---
# classify-legacy-findings

## Purpose

Turn the review and the runtime report into one classification file. Each finding gets one change type. The modernization plan and the execution plan copy those types. They do not invent a second taxonomy.

**Use when:** `.ai/workflows/legacy-assessment.yaml` reaches phase `classification`, or a person asks to sort an existing legacy review the same way.

**Do not use when:** the work is a production incident, a day-to-day bug, or a debt-register scan by itself. Live outages stay `.ai/workflows/production-incident.yaml`. Day-to-day defects stay `.ai/skills/bug-triage/SKILL.md`. `tech-debt-analysis` still owns the debt register. Do not modify `archive/`.

## Inputs

- Confirmed scope from phase `scope-access` (app or module, copy path)
- Review outputs inside the assessed tree: `docs/modules/_system-map.md`, `docs/modules/*.md`, `docs/tech-debt/register.md`, `docs/architecture/adr-*.md`
- Runtime report: `docs/architecture/runtime-check-<app>.md` inside the copy. A recorded boot failure is an input, not a reason to stop.
- Template: `.ai/templates/legacy-change-classification.md`
- Standards: `.ai/standards/legacy-rails.md`, `.ai/standards/collaboration.md`

## Outputs

- One file inside the assessed copy: `docs/architecture/change-classification-<app>.md`
- No application code changes. No tracker issues.

## Change types

Assign exactly one `change_type` per finding.

| change_type | Assign when |
|-------------|-------------|
| `update` | The finding is a Rails, Ruby, gem, compatibility, or support change. |
| `optimization` | The finding is performance, a slow query, duplication, a heavy process, or missing tests, and it does not need a version change. |
| `security` | The finding is a vulnerability, an authorization gap, an unsafe default, or a secret. |
| `bugfix` | The finding is behavior that is already wrong. |
| `debt` | The finding is cleanup that is neither a version change nor an optimization. |

Rules:

1. `optimization` and `update` never share a row. A slow query that is fixed only by raising Rails is `update`. The same slow query, fixed on the current version, is `optimization`. Write two rows only when both kinds of work exist.
2. A gem bump whose only motive is a vulnerability is `security`, not `update`. A later Rails upgrade that exists to reach a supported line is a separate `update` row.
3. Missing tests that pin current behavior are `optimization`, not `update`.
4. Firefox failures in the runtime report are an environment limit. Do not classify them as `bugfix`. Other test failures are findings.
5. Boot unavailable, or a failed boot that the report attributes to Docker, the network, or a Ruby version with no image, is an open question. It is not an application defect unless the report shows an application error.
6. Debt-register categories are not change types. Use them as evidence: end-of-life runtime and blocking gems lean `update`; missing tests lean `optimization`; an auth or injection note leans `security`; dead code and tangled structure lean `debt`. The row's `change_type` is still one of the five values above.

## What this borrows

Incident triage and the archived game-studio file under `archive/game-studio-original/` contribute only the shape: one row per item, a closed label set, and a duplicate flag. That archive stays untouched. The active `.ai/skills/bug-triage` skill is a separate read-only defect triage and is not this classifier. They do not contribute severity, sprint assignment, incident command, or file paths under `production/`. Do not sort this file by severity. Group it by change type. Keep source order inside a type.

## Execution Steps

1. **Load** — Read the template, the review outputs, and the runtime report. If a path is missing, ask. Do not scan the app again before scope and access were confirmed.
2. **Collect** — One candidate per inventory risk, debt-register entry, retrospective-ADR action, and runtime failure that is not a Firefox environment failure.
3. **Label** — Set one `change_type` using the table above. Id `F-001` upward, stable inside the file.
4. **Duplicates** — Do not merge rows. Point `possible_duplicate_of` at the earlier id when the behavior is the same.
5. **Empty types** — Keep every heading. Write `None` when a type has no rows.
6. **Draft** — Show the file and wait for approval before writing it.
7. **Write** — Write the one file in the copy. Do not edit application code.

## Validation Checklist

- [ ] Every row has one of `update`, `optimization`, `security`, `bugfix`, `debt`
- [ ] No optimization row is also an update, and no update row is filed as optimization
- [ ] Firefox-only failures are not rows
- [ ] The debt register is cited as evidence where it was used, and its category names are not used as `change_type`
- [ ] No application file was edited and no tracker issue was created

## Agent

`rails-architect`

## Workflow

`.ai/workflows/legacy-assessment.yaml` → phase `classification`

The next phase copies this file into `.ai/templates/modernization-plan.md` under Findings by change type.
