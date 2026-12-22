# Change classification: [Application]

**Status:** Draft
**Date:** [YYYY-MM-DD]
**Scope:** [whole app or module, as confirmed]
**Sources:** [system map, module audits, tech-debt register, retrospective ADRs, runtime report]

This file sorts findings. It does not change application behavior and it does not create tracker issues.

One finding, one row, one `change_type`. Do not merge two findings into one row. If two rows describe the same behavior, keep both and set `possible_duplicate_of` to the other id.

`optimization` and `update` are different types. Do not put a finding in `update` because it would be convenient to ship it with a version bump. Do not put a version bump in `optimization`.

Allowed `change_type` values:

| change_type | Use when |
|-------------|----------|
| `update` | Rails, Ruby, gems, compatibility, or support. The work changes a version or replaces something that blocks a supported version. |
| `optimization` | Performance, slow queries, duplication, heavy processes, or missing tests. The work does not require a version change. |
| `security` | A vulnerability, an authorization gap, an unsafe default, or exposed secrets. A gem bump that exists only to close the vulnerability stays `security`. |
| `bugfix` | Current behavior is wrong against what the application already intends. |
| `debt` | Cleanup that is not a version change and not an optimization. Dead code, tangled structure, naming. |

`tech-debt-analysis` categories (Architecture, code quality, test, documentation, infrastructure) are evidence from the debt register. They are not `change_type` values.

## Update

| Id | Finding | Evidence | Source | Notes |
|----|---------|----------|--------|-------|
| F-001 | | | | |

## Optimization

| Id | Finding | Evidence | Source | Notes |
|----|---------|----------|--------|-------|
| | | | | |

## Security

| Id | Finding | Evidence | Source | Notes |
|----|---------|----------|--------|-------|
| | | | | |

## Bug fix

| Id | Finding | Evidence | Source | Notes |
|----|---------|----------|--------|-------|
| | | | | |

## Debt cleanup

| Id | Finding | Evidence | Source | Notes |
|----|---------|----------|--------|-------|
| | | | | |

Write `None` under a heading when that type has no rows.

## Possible duplicates

| Id | possible_duplicate_of | Why |
|----|----------------------|-----|
| | | |

## Open questions

- [ ] 

## References

- Workflow: `.ai/workflows/legacy-assessment.yaml` phase `classification`
- Skill: `classify-legacy-findings`
- Not used as this classifier: `.ai/workflows/production-incident.yaml` phase `triage`, and `.ai/skills/bug-triage` (day-to-day defects). The copy under `archive/` stays untouched.
- Evidence, not types: `tech-debt-analysis` and `docs/tech-debt/register.md`
