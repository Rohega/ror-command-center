---
name: classify-legacy-findings
description: "Sort legacy-assessment findings into one change type each: update, optimization, security, bugfix, or debt. Optimization stays separate from updates. Use after the legacy review and the Docker runtime report, before the modernization plan."
user-invocable: true
allowed-tools: Read, Glob, Grep, Write, Edit, Bash, Task, AskUserQuestion
model: sonnet
---

# classify-legacy-findings

**Canonical skill:** `.ai/skills/classify-legacy-findings/SKILL.md`

Execute this skill according to the canonical definition. Do not duplicate execution steps here — read the canonical file at session start.
