# Grok Bot Integration

How to adopt RoR Command Center in Grok Bot without copying the 28 canonical skills into the bot library. Canonical assets live in `plugin/grokbot/`. Skill bodies stay in `.ai/skills/`. `./install.sh` does not copy `plugin/` into target apps.

Public Grok Bot template: `[placeholder — add the published template URL here once it is published]`

---

## What ships in this repository

| Path | Role |
|------|------|
| `plugin/grokbot/skills/rorcc-orchestrator/SKILL.md` | Rails-only router. Maps plain-language requests to `.ai/` skills and workflows. |
| `plugin/grokbot/skills/getting-started/SKILL.md` | First conversation after a template import. Isolates repos, accounts, name, and conventions. |
| `plugin/grokbot/bot-profile.md` | Storefront name, description, and base memories for a public template export. |

`rorcc-orchestrator` applies only to a Ruby on Rails project (a `Gemfile` that depends on `rails`, or `config/application.rb` / `config/routes.rb`). On any other repository it stays idle.

`.ai/` resolution: if the target Rails app already has `.ai/` (for example after `./install.sh`), use that copy. Otherwise read the same paths from `Rohega/ror-command-center`.

---

## Path A — New Rails projects and non-technical users (public bot template)

Use this path when someone wants a dedicated Rails bot and does not already have project bots.

1. Import the public RoR Command Center template when the placeholder URL above is filled in.
2. Until that URL exists, create a clean dedicated bot from `plugin/grokbot/`:
   - Set the storefront `name` and `description` from `plugin/grokbot/bot-profile.md`.
   - Add skills `getting-started` and `rorcc-orchestrator` from `plugin/grokbot/skills/`.
   - Save the base memories listed in `bot-profile.md`.
   - Export a **public** template from that dedicated bot.
3. Do not export a personal coordinator bot, and do not mix another bot's memories, connectors, or unrelated skills into the public template.
4. On first chat, `getting-started` asks, one question at a time: which Rails repo(s), which GitHub or issue-tracker connectors and accounts, what to call the bot, and any team conventions. Answers are stored as that bot's memories so each imported copy stays isolated to its owner's projects.

Non-technical owners can then describe work in plain language. `rorcc-orchestrator` picks the matching skill or workflow.

---

## Path B — Existing Rails project bots

Use this path when Rails bots already exist and must keep their own accounts, repositories, and rules.

1. Add **only** `rorcc-orchestrator` to the shared Grok Bot skill library (`plugin/grokbot/skills/rorcc-orchestrator/SKILL.md`). Do not duplicate all 28 skills from `.ai/skills/`.
2. Enable that skill on each existing Rails project bot.
3. Instruct those bots to adopt `rorcc` for Rails work: read `.ai/` using the resolution order above, and follow `rorcc-orchestrator`.
4. Leave each bot's connectors, watched repositories, and local rules unchanged.

`getting-started` is for a newly imported template bot. Existing bots skip that first-run interview unless the owner wants to restate repos and accounts.

---

## Coexistence with superpowers

Both `plugin/grokbot/skills/rorcc-orchestrator/SKILL.md` and `plugin/grokbot/bot-profile.md` include the same precedence rule:

Inside Ruby on Rails projects, `rorcc` takes precedence over generic development plugins such as `superpowers` (`brainstorming`, `writing-plans`, `systematic-debugging`, `test-driven-development`, `requesting-code-review`, `verification-before-completion`, and the rest of that plugin). Do not run both frameworks in parallel or duplicate planning, debugging, TDD, review, or verification phases. Use `rorcc` for Rails work and leave `superpowers` for non-Rails projects.

The rule covers `superpowers` that is already installed and `superpowers` that is enabled later. Path A packs the rule as a base memory so it survives import. Path B relies on the skill text (and the same memory, if the owner adds it).

---

## Keeping in sync with `.ai/`

`.ai/` is the source of truth. `plugin/grokbot/` is a thin adapter.

When a skill, workflow, or standard is added, renamed, or removed:

1. Update the routing table and canonical name lists in `plugin/grokbot/skills/rorcc-orchestrator/SKILL.md` so every referenced name matches `.ai/` on `main`.
2. Update `plugin/grokbot/bot-profile.md` only if storefront text or base memories changed.
3. Re-export the public template from the dedicated base bot (Path A). Existing Path B bots pick up the skill when the shared library copy is replaced.
4. Run `bash tests/plugin-manifest.sh` (also invoked by `bash tests/smoke.sh`).

Do not paste `.ai/skills/*/SKILL.md` bodies into `plugin/grokbot/`.

---

## Related

- Plugin install for Cursor, Claude Code, and Codex: [../how-to/install-plugins.md](../how-to/install-plugins.md)
- Per-repo copy of `.ai/`: [../INSTALL.md](../INSTALL.md)
- Workflow names: [../how-to/run-workflows.md](../how-to/run-workflows.md)
