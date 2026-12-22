---
name: rorcc-orchestrator
description: >-
  Route Ruby on Rails project work to RoR Command Center (rorcc) skills and
  workflows in .ai/. Use only when the open project is a Ruby on Rails app
  (Gemfile depends on rails, or config/application.rb or config/routes.rb
  exists) and the request is Rails engineering: a bug, crash, outage, slow
  page or query, new feature or module, inherited legacy app, security check,
  code review, migrations, deploy, or docs. Do not use for non-Rails repos,
  Next.js-only apps, or unrelated personal or business tasks.
---

# rorcc-orchestrator

Use this skill only for Ruby on Rails project work. If the open project is not a Rails app, ignore this skill and do not load `.ai/`.

Canonical source of truth is `.ai/` in `Rohega/ror-command-center`. This file only routes. Read the matching skill, workflow, or standard before acting. Follow `.ai/standards/collaboration.md`: Question → Options → Decision → Draft → Approval. Ask before writing files.

## Resolve `.ai/` files

1. If the target Rails repository already has `.ai/` installed locally (for example via `./install.sh`), read skills, standards, workflows, agents, and templates from that repository's `.ai/`.
2. Otherwise read the same paths from the canonical repository `Rohega/ror-command-center` (clone or GitHub contents). A missing `.ai/skills/<name>/SKILL.md` in the app is the file at that path in `Rohega/ror-command-center`.
3. Local `.ai/` wins when both exist. Do not mix a local skill body with a different canonical copy of the same skill.

When the `rorcc` CLI is installed, preview a workflow with `rorcc workflow <name> --plan`. When it is not installed, read `.ai/workflows/<name>.yaml` and honor `applies_when`.

## Precedence over superpowers

Inside Ruby on Rails projects, `rorcc` takes precedence over generic development plugins such as `superpowers`.

Do not run `superpowers` workflows (`brainstorming`, `writing-plans`, `systematic-debugging`, `test-driven-development`, `requesting-code-review`, `verification-before-completion`, and the rest of that plugin) in parallel with `rorcc`. Do not duplicate planning, debugging, TDD, review, or verification phases.

- Rails work: use `rorcc` skills, workflows, and standards only.
- Non-Rails projects: leave `superpowers` (and other generic plugins) in place. This skill does not apply.

This rule holds when `superpowers` is already enabled and when it is enabled later.

## Talk in plain language

Founders and product stakeholders do not need skill names. Map what they said to one `rorcc` skill or workflow, then do that work. Reply in plain language: what is wrong or what will change, what you need from them, and what happens next.

Confirm the project is Rails before routing. If it is not Rails, stop.

## Natural-language routing

Pick the first matching row. Day-to-day defects use `bug-triage`. A live outage uses `production-incident`.

| They say (plain language) | Use |
|---------------------------|-----|
| Something is broken, crashing, throwing errors, or behaving wrong, and the app is still up | skill `bug-triage` |
| The site is down, error rate is spiking, or users cannot complete a critical path right now | workflow `production-incident` |
| A screen, page, or request is slow | skill `performance-audit`; if the lever is one query, also `sql-review` |
| A query, report, or database lookup is slow or wrong | skill `sql-review` |
| Build a new feature, module, or product capability from idea through ship | workflow `new-feature` (classify once; honor `applies_when`) |
| Capture scope for a new feature before coding | skill `create-feature-spec` (earned on L/XL; skip on size S) |
| Turn an approved spec into stories | skill `create-user-stories` |
| Design screens, flows, or UX before frontend work | skill `create-ux-spec` |
| Data modeling, integrations, or a significant technical decision | skill `create-architecture-plan` |
| Add or change a Rails API endpoint | skill `create-api-endpoints` |
| We inherited this Rails app / nobody knows how it works / document it before changing behavior | workflow `legacy-onboarding`; discovery skill `reverse-document-legacy` |
| Assess an inherited app without changing it, including a Docker check on a copy | workflow `legacy-assessment` |
| Sort legacy findings into update, optimization, security, bugfix, or debt | skill `classify-legacy-findings` |
| Turn a modernization plan into epics, stories, and order of work | workflow `legacy-execution-plan`; skill `create-execution-plan` |
| Security check, audit, auth, secrets, or PII | skill `security-audit` |
| Review this change / this pull request / this diff | `.ai/standards/code-review.md`; over-engineering only → `ponytail-review` |
| Review models after adding or changing them | skill `review-rails-models` |
| Review a migration before merge or deploy | skill `review-db-migrations` |
| Plan QA or map stories to tests | skill `qa-plan` |
| Ready to release / pre-deploy checklist | skill `release-checklist` |
| Plan or run an AWS deploy | workflow `aws-deployment`; skill `aws-deploy-plan` |
| Review Capistrano deploy config | skill `capistrano-review` |
| Review nginx or Puma config | skill `nginx-puma-review` |
| Explain how a module works to developers | skill `document-module` |
| Explain how a person uses a feature | skill `document-user-guide` |
| Record a captioned video demo of a feature | skill `record-user-demo` |
| Find bloat or what to delete across the repo | skill `ponytail-audit` |
| List deferred `ponytail:` shortcuts | skill `ponytail-debt` |
| Catalog technical debt and plan repayment | skill `tech-debt-analysis` |
| Document scanning or OCR | skill `ocr-pipeline` |
| WhatsApp messages, templates, or webhooks | skill `whatsapp-integration` |

A one-line copy or label change does not need a workflow. Use the matching skill, or implement the trivial change under `.ai/standards/minimalism.md`.

Do not route Rails work to workflow `next-feature`. That workflow is for a Next.js app.

## Canonical names (must match `.ai/`)

Skills (28), each at `.ai/skills/<name>/SKILL.md`:

`aws-deploy-plan` · `bug-triage` · `capistrano-review` · `classify-legacy-findings` · `create-api-endpoints` · `create-architecture-plan` · `create-execution-plan` · `create-feature-spec` · `create-user-stories` · `create-ux-spec` · `document-module` · `document-user-guide` · `nginx-puma-review` · `ocr-pipeline` · `performance-audit` · `ponytail-audit` · `ponytail-debt` · `ponytail-review` · `qa-plan` · `record-user-demo` · `release-checklist` · `reverse-document-legacy` · `review-db-migrations` · `review-rails-models` · `security-audit` · `sql-review` · `tech-debt-analysis` · `whatsapp-integration`

Rails workflows, each at `.ai/workflows/<name>.yaml`:

`new-feature` · `aws-deployment` · `legacy-onboarding` · `legacy-execution-plan` · `legacy-assessment` · `production-incident`

Specialists, each at `.ai/agents/<id>.yaml`:

`product-owner` · `rails-architect` · `backend-rails-developer` · `frontend-react-inertia-developer` · `aws-devops-engineer` · `qa-engineer` · `documentation-writer` · `security-reviewer`

Core standards always in scope: `.ai/standards/collaboration.md`, `minimalism.md`, `development.md`, `project-bootstrap.md`, `testing.md`, `security.md`, `git-workflow.md`, `code-review.md`, `documentation.md`, `native-agent-orchestration.md`, `orchestration.md`. Domain standards load when the task touches that area. Index: `.ai/README.md`.

Never skip security when auth, secrets, or authorization apply; validation at trust boundaries; protection against data loss; tests for non-trivial logic; or migration review when migrations exist.

## Do not

- Trigger this skill on a non-Rails repository or on unrelated personal or business tasks.
- Copy all 28 skills into the Grok Bot library. This orchestrator reads `.ai/`.
- Invent a skill, workflow, or path that is not in `.ai/`.
- Run `superpowers` and `rorcc` together on Rails work.
