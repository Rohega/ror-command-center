---
name: create-execution-plan
description: "Turn a legacy modernization plan into a tool-neutral execution plan with epics, user stories, relative estimates, dependencies, and iteration order. Use after legacy-onboarding writes a modernization plan, including when that plan is still a draft."
---
# create-execution-plan

## Purpose

Read one modernization plan and write one execution plan a person can later copy into a tracker. The plan is not tied to Jira, Pivotal Tracker, Asana, or any other tool.

**Use when:** a modernization plan in the shape of `.ai/templates/modernization-plan.md` exists (usually `docs/architecture/modernization-plan-<app>.md`) and the team needs epics, stories, estimates, dependencies, and a suggested iteration order.

**Do not use when:** the input is a new-feature specification. That path stays `create-user-stories`, which writes `docs/stories/[feature-slug]/US-NNN.md`. Do not change that skill and do not emit those per-story files from this one.

## Inputs

- One modernization plan
- Template: `.ai/templates/execution-plan.md`
- Story shape shared with `create-user-stories`: "As a [role], I want [action], so that [benefit]", acceptance criteria, unique ids, dependencies, traceability to the source
- Standards: `.ai/standards/legacy-rails.md`, `.ai/standards/collaboration.md`

## Outputs

- One file in the target application: `docs/plans/execution-plan-<slug>.md`
- The file holds the human-readable plan and one fenced `yaml` block with the same ids, estimates, dependencies, and order. Do not write a second file.
- A worked sample from a draft Fat Free CRM plan lives at `examples/legacy-execution-plan/execution-plan-fat-free-crm.md`. Do not overwrite an application's plan with that sample.

## Hard rules

1. Do not create or update issues in any external tool. Do not call a tracker API. The plan file is the only deliverable.
2. Do not change application code. Do not edit legacy-onboarding phase ids, skills, gates, or outputs.
3. Read the source status from the first line that contains `Status:`.
   - The source is approved only when that line contains `Approved` and does not contain `Draft`, `pending`, or `Review`.
   - Every other status is unapproved. Missing status is unapproved.
4. When the source is unapproved, set the execution plan `status` to `draft` and `approval` to `not_approved`, and include this sentence verbatim:

   This execution plan is a draft derived from an unapproved modernization plan. It is not an approved backlog.

5. Never give the execution plan the status Approved. Saving the file records the draft. It does not accept the backlog. A human can accept the execution plan only after the modernization plan itself is approved.
6. Do not turn Non-Goals into stories. Put "kept until later" items in Deferred unless the plan already sequences them.
7. Do not invent product features, calendar dates, team capacity, or tracker-specific fields.
8. Estimates use only 1, 2, 3, 5, or 8. A larger slice is split, not estimated as 13. Record the basis from the scope of the step. Do not invert a priority score into an effort number. Points are a relative planning size, not a commitment and not a vendor story point.
9. `depends_on` is only a blocker the source plan states or that its sequence requires: characterization before a behavior change, and one Rails bump before the next. A suggested sequence that is not a blocker belongs in `execution_order` only.
10. Call a suggested timebox an iteration. Say once that a team may schedule an iteration as a sprint. Do not create sprints in a tool.
11. When the source has Findings by change type, set `change_type` on every epic and every story to `update`, `optimization`, `security`, `bugfix`, or `debt`. The story value matches its epic. `optimization` is not `update`. When the source has no such section, omit `change_type`. Do not write null. `schema_version` stays `1` either way. A plan written before change types existed stays valid without the keys.

## Execution Steps

1. **Load** — Read the modernization plan path the user gave and `.ai/templates/execution-plan.md`. If no path was given, ask for it.
2. **Status** — Apply the status rule before writing stories.
3. **Extract** — Goals, non-goals, inventory rows, findings by change type, strangler steps, characterization items, upgrade rows, milestones, rollback, and open questions.
4. **Epics** — One epic per strangler step or milestone group. Keep characterization as its own first epic. Ids `EPIC-01` upward. When the source has Findings by change type, split a step that mixes types so each epic has one `change_type`. Do not put `optimization` and `update` in the same epic.
5. **Stories** — INVEST slices that fit one reviewable pull request, or a named split plan. Ids `US-001` upward. Acceptance criteria use Given/When/Then. Trace every story to a source section.
6. **Inferred work** — If a risk is in the inventory but the strangler table does not sequence it, set `inferred: true` and say that in the story. Do not hide the inference.
7. **Estimate** — Choose 1, 2, 3, 5, or 8 from the scope. Cite the basis in `estimate_basis`.
8. **Dependencies and order** — Fill `depends_on` and one `execution_order` that lists every story once. Each dependency must appear earlier in that order. When a story is blocked by an open question, skip it and continue with the next story that is not blocked.
9. **Iterations** — Group the order into `ITER-01` upward. If a group is too large for one timebox, say how to split it. Do not assign dates.
10. **Open questions** — Copy them through. Do not answer them. List the question id on every story that cannot be finished until it is answered.
11. **Draft** — Show the full Markdown, including the YAML block, and wait for approval before writing the file.
12. **Write** — After approval, write the one file and re-check the validation list. If the source was unapproved, the written status stays `draft`.

## Validation Checklist

- [ ] One output file, and its `yaml` fence matches the sections above it
- [ ] An unapproved source includes the verbatim draft sentence, `status: draft`, and `approval: not_approved`
- [ ] The execution plan is not marked Approved
- [ ] Every story has an id, epic, iteration, estimate in {1, 2, 3, 5, 8}, acceptance criteria, and a source reference
- [ ] `execution_order` lists each story once, and every `depends_on` id is earlier in that list
- [ ] Non-goals have no stories
- [ ] No tracker issue was created
- [ ] `change_type` is present on every epic and story only when the source has Findings by change type, and no epic mixes `optimization` with `update`
- [ ] `schema_version` is still `1`

## Agent

`product-owner`

## Workflow

`.ai/workflows/legacy-execution-plan.yaml` → phase `execution-plan`

Optional follow-on after `.ai/workflows/legacy-onboarding.yaml`. It is not one of that workflow's phases.

`.ai/workflows/legacy-assessment.yaml` also runs this skill, after a human has reviewed the modernization plan. A plan that is still Draft stays a draft here.

How to run it and how to copy the result into a tracker: `docs/how-to/legacy-execution-plan.md`.
