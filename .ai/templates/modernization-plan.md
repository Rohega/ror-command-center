# Modernization Plan: [System/Module]

**Status:** [Draft | Review | Approved]  
**Author:** [Documentation Writer / Rails Architect]  
**Date:** [YYYY-MM-DD]  
**Current state:** [Rails version, key gems, deploy target]  
**Target state:** [desired version/architecture]

---

## Goals

- [Business and technical outcomes — e.g. supportable upgrades, lower defect rate]

## Non-Goals

- [Explicitly out of scope to prevent scope creep]

## Current State Summary

[Link to the relevant `legacy-module-audit.md`(s). Summarize the biggest risks.]

## Inventory & Risk Register

| Item | Type (model/job/integration/gem) | Risk | Impact × Effort | Priority |
|------|----------------------------------|------|-----------------|----------|
| | | | | |

## Findings by change type

Copy `docs/architecture/change-classification-<app>.md` when that file exists. One table per type. A row keeps the `change_type` it was given. Do not move an optimization row into Update because a later upgrade would also touch that code.

`update` is a Rails, Ruby, gem, compatibility, or support change. `optimization` is performance, a slow query, duplication, a heavy process, or missing tests, without a version change. `security`, `bugfix`, and `debt` stay in their own tables. `debt` is cleanup that is neither a version change nor an optimization.

### Update

| Id | Finding | Evidence | Notes |
|----|---------|----------|-------|
| | | | |

### Optimization

| Id | Finding | Evidence | Notes |
|----|---------|----------|-------|
| | | | |

### Security

| Id | Finding | Evidence | Notes |
|----|---------|----------|-------|
| | | | |

### Bug fix

| Id | Finding | Evidence | Notes |
|----|---------|----------|-------|
| | | | |

### Debt cleanup

| Id | Finding | Evidence | Notes |
|----|---------|----------|-------|
| | | | |

When the assessment did not classify findings, write `Not classified` under this heading and leave the five tables out. Do not invent types.

## Strangler Fig Sequencing

Order of incremental replacement (lowest risk / highest value first). A step that mixes `update` and `optimization` becomes two steps.

| Step | Boundary | Change type | Approach (flag, facade, adapter) | Rollback | Done when |
|------|----------|-------------|----------------------------------|----------|-----------|
| 1 | | update or optimization or security or bugfix or debt | | | |
| 2 | | | | | |

## Characterization Test Plan

- [Seams to pin before refactor — see `.ai/standards/legacy-rails.md`]
- [Golden master / approval targets, if any]

## Rails Upgrade Path (if applicable)

Only `update` findings belong in this table. Optimization findings stay in Findings by change type. They are not upgrade steps.

| From → To | Blocking gems | Deprecations to clear | Validation |
|-----------|---------------|------------------------|------------|
| | | | |

## Milestones

| Milestone | Deliverable | Gate |
|-----------|-------------|------|
| M1 | | |
| M2 | | |

## Rollback & Safety

- Per-step rollback: [flag flip / revert / restore prior release]
- Data migration reversibility: [link to migration strategy]

## Open Questions

- [ ] 

## References

- Standard: `.ai/standards/legacy-rails.md`
- Workflow: `.ai/workflows/legacy-onboarding.yaml`
- Chained assessment, when used: `.ai/workflows/legacy-assessment.yaml`
- Skills: `reverse-document-legacy`, `tech-debt-analysis`, `classify-legacy-findings` (only when a classification file exists)
- Classification template: `.ai/templates/legacy-change-classification.md`
- Optional next step, after this plan exists: skill `create-execution-plan` and template `.ai/templates/execution-plan.md`. It does not approve this plan. Copy `change_type` onto epics and stories. Do not put `optimization` and `update` in the same epic.
