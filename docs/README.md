# Documentation map

Three doors. Pick one and ignore the rest until you need them.

| I want to… | Start here |
|------------|------------|
| **Install / use** the framework in a Rails project | [User Manual](USER-MANUAL.md) · [INSTALL (Path A)](INSTALL.md) · [plugin (Cursor / Claude Code / Codex)](how-to/install-plugins.md) · [integrations/](integrations/) |
| **Contribute** to this kit (skills, agents, adapters) | [CONTRIBUTING.md](../CONTRIBUTING.md) · [how-to/use-agents.md](how-to/use-agents.md) · [how-to/create-specialist-agent.md](how-to/create-specialist-agent.md) |
| Study the **warehouse WMS example** (not the framework) | [Example index below](#example-only-warehouse-wms) · [examples/warehouse-wms/](../examples/warehouse-wms/) |

For AI sessions (not humans): root [`AGENTS.md`](../AGENTS.md), [`CLAUDE.md`](../CLAUDE.md), or [`.ai/README.md`](../.ai/README.md).

---

## Install / use

1. [User Manual](USER-MANUAL.md) — choose Path A (IDE), Path B (Ollama), or Docker.
2. [INSTALL.md](INSTALL.md) — step-by-step for Path A (`install.sh`). [how-to/install-plugins.md](how-to/install-plugins.md) — one Cursor / Claude Code / Codex install for every Rails repo.
3. Platform guides: [integrations/](integrations/) (Cursor, Claude Code, Ollama, Codex, …).
4. Daily use: [how-to/use-agents.md](how-to/use-agents.md) · **[how-to/run-workflows.md](how-to/run-workflows.md)** (`--plan`, verification, resume, run evidence) · [assess a legacy app without changing it](how-to/legacy-assessment.md) · [turn a modernization plan into an execution plan](how-to/legacy-execution-plan.md) · [test the new runtime in an existing project](how-to/test-runtime-existing-project.md) · [rorcc-cli.md](rorcc-cli.md).
5. CLI runner internals: [modules/workflow-runner.md](modules/workflow-runner.md).

## Contribute to the kit

1. [CONTRIBUTING.md](../CONTRIBUTING.md) — branching, PR expectations, contributor checklist.
2. Extend specialists: [how-to/create-specialist-agent.md](how-to/create-specialist-agent.md).
3. Canonical definitions: [`.ai/README.md`](../.ai/README.md).
4. App builder (kit decision, not the warehouse example): [ADR-0006](architecture/adr-0006-app-builder-outside-rorcc-inside.md) · [ADR-0007](architecture/adr-0007-action-runner.md) · [ADR-0008](architecture/adr-0008-security-pass.md) · [ADR-0009](architecture/adr-0009-preview.md) · [ADR-0010](architecture/adr-0010-stack-core.md) · [ADR-0011](architecture/adr-0011-next-stack.md) · [ADR-0012](architecture/adr-0012-external-shell.md) · [design](design/app-builder.md).

## EXAMPLE ONLY — warehouse WMS

These artifacts live under `docs/` for historical/reference reasons. They are **not** documentation of RoR Command Center itself. Do not treat them as the product of this repository.

| Artifact | Path |
|----------|------|
| Feature spec | [specs/warehouse-mvp.md](specs/warehouse-mvp.md) |
| User stories | [stories/warehouse-mvp/](stories/warehouse-mvp/) |
| Design | [design/warehouse-mvp.md](design/warehouse-mvp.md) |
| ADRs (stock, outbound, ERP, …) | [architecture/](architecture/) (`adr-0001` … `adr-0005`, reviews) |
| Phase 0 runbook | [runbooks/warehouse-mvp-phase-0-kickoff.md](runbooks/warehouse-mvp-phase-0-kickoff.md) |
| Runnable example app bootstrap | [examples/warehouse-wms/](../examples/warehouse-wms/) |

Install them into a project only with `./install.sh --with-examples <target>`.
