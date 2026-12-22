# Execution Plan: [Application]

**Status:** Draft — derived from an unapproved modernization plan
**Source:** [path or title of the modernization plan]
**Source status:** [status line copied from the source]
**Date:** [YYYY-MM-DD]

This execution plan is a draft derived from an unapproved modernization plan. It is not an approved backlog.

Use that sentence only when the source is not approved. When the source status is Approved, delete the sentence and set **Status** to `Proposed — not yet accepted`. Do not write Approved on this plan.

This file is the only deliverable. Do not create issues in a tracker while producing it. The YAML block at the end is the copy a person imports. The sections above it must use the same ids.

---

## Goals

- [Copied from the modernization plan. Do not add goals.]

## Non-Goals

- [Copied from the modernization plan. No story may implement these.]

## Deferred

- [Items the plan says to keep until later, and that are not already a sequenced story.]

## Estimate scale

Relative planning size for one reviewable change. Allowed values: 1, 2, 3, 5, 8. Not a calendar duration and not a vendor story point. Not a commitment.

| Points | Use when |
|--------|----------|
| 1 | One check or config change already covered by characterization |
| 2 | One narrow spec group or a single known seam |
| 3 | One controller or gem seam with specs, still one pull request |
| 5 | Several related seams, or one gem replacement with an adapter |
| 8 | One Rails bump, or a change that needs a named split plan |

## Epics

| Epic | Outcome | Iteration | Change type | Depends on | Stories |
|------|---------|-----------|-------------|----------------|---------|
| EPIC-01 | | ITER-01 | | | |

`Change type` is one of `update`, `optimization`, `security`, `bugfix`, `debt` when the modernization plan has Findings by change type. Omit the column when it does not. An epic has one change type. `optimization` and `update` are not the same epic.

## Iterations

Iterations are a suggested grouping. A team may schedule one as a sprint, a milestone, or more than one timebox. This plan does not create those timeboxes.

| Iteration | Name | Stories | Points | Scheduling |
|-----------|------|---------|--------|------------|
| ITER-01 | | | | |

## Stories

### US-001 [Title]

**Epic:** EPIC-01 · **Iteration:** ITER-01 · **Estimate:** 3 · **Change type:** update · **Depends on:** none · **Blocked by:** none

Omit **Change type** when the source plan has no Findings by change type section. When it is present, it matches the epic and is one of `update`, `optimization`, `security`, `bugfix`, `debt`.

As a [role], I want [action], so that [benefit].

**Acceptance criteria**

- Given [context], when [action], then [outcome].

**Source:** [section of the modernization plan]

**Estimate basis:** [scope of this step, not a reversed priority score]

## Execution order

1. US-001

Skip a story that is still blocked by an open question. Continue with the next story that is not blocked.

## Open questions

| Id | Question | Blocks |
|----|----------|--------|
| OQ-01 | | |

## Rollback

- [Per-step rollback copied from the source. Do not invent a new deploy mechanism.]

## Copying this into a tracker

The mapping below is for a person. This plan does not connect to a tracker.

| Plan field | What to create |
|------------|----------------|
| Epic `EPIC-NN` | One parent item. Keep the id in the title. |
| Story `US-NNN` | One child item. Title `US-NNN: …`. Body is the narrative, acceptance criteria, and source. |
| `estimate` | The tracker's numeric estimate field. If it has none, leave the number in the description. Do not convert points to hours. |
| `depends_on` | A blocking link. The predecessor blocks this story. |
| `execution_order` | The rank or backlog order, after blocking links. |
| Iteration `ITER-NN` | One timebox, milestone, or section. If the scheduling note names several timeboxes, create that many. |
| Open question | An open item that blocks the stories listed on it. Do not answer it in the tracker import. |
| `status: draft` | A draft label or holding area. Do not place those items on a committed board. |
| `change_type` | A label or custom field with that token. Omit when the plan has no change type. Do not fold `optimization` into `update`. |

Field names in Jira, Pivotal Tracker, Asana, and other tools: `docs/how-to/legacy-execution-plan.md`.

## Structured plan

```yaml
schema_version: 1
kind: execution_plan
status: draft
approval: not_approved
draft_notice: "This execution plan is a draft derived from an unapproved modernization plan. It is not an approved backlog."
source:
  title: ""
  status_text: ""
  approved: false
estimate_scale:
  unit: relative_point
  allowed: [1, 2, 3, 5, 8]
  commitment: false
iterations: []
epics: []
stories: []
execution_order: []
open_questions: []
non_goals: []
deferred: []
```

Key rules for the YAML:

- `stories[].estimate` is one of 1, 2, 3, 5, 8.
- `stories[].depends_on` lists story ids only. Use `[]` when there is no blocker.
- `execution_order` lists every story id once.
- `source.approved` is `true` only under the status rule in the skill.
- When `source.approved` is `false`, `status` stays `draft` and `draft_notice` is the verbatim sentence.
- `schema_version` stays `1`. `epics[].change_type` and `stories[].change_type` are optional. Omit both keys when the source has no Findings by change type section. Do not set them to null.
- When the keys are present, each value is `update`, `optimization`, `security`, `bugfix`, or `debt`. A story's value equals its epic's value. An `optimization` story does not sit in an `update` epic.
