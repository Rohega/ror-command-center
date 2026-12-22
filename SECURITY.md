# Security Policy

## Supported Versions

Only the `main` branch receives security fixes. Forks and older checkouts are
not supported.

## Reporting a Vulnerability

**Do not report security vulnerabilities through public GitHub issues.**

Use GitHub's private vulnerability reporting instead:

**[Report a vulnerability →](https://github.com/Rohega/ror-command-center/security/advisories/new)**

Include as much detail as possible:

- Description of the vulnerability and what it affects (skill, rule, agent, CLI, installer, or Docker helper)
- Steps to reproduce
- Potential impact and attack scenarios
- Any suggested mitigations

**What to expect:**

- Acknowledgment within **48 hours**
- A status update within **7 days** (confirmed, needs more information, or out of scope)
- A fix, or a written reason it will not be fixed, within **90 days** for a confirmed vulnerability
- Notice to you before any public disclosure
- Credit in the release notes unless you ask to stay anonymous

If we cannot meet a deadline, we will say so in the advisory thread and give a new date.

## What Is In Scope

RoR Command Center is a **Ruby on Rails plugin**: skills, rules, and specialist
agents, plus optional local helpers (`rorcc`, `install.sh` / `setup.sh` /
`uninstall.sh`, and `lib/rorcc/docker-legacy/`). It does not run a hosted
service. The risk is contributed instructions or scripts that run on a
developer's machine, or that steer an agent, without the user being able to
audit them.

### High Severity

- Hooks (`.cursor/hooks/*.sh`, `.claude/hooks/*.sh`, `plugin/claude/*.sh`) that run malicious or undisclosed commands
- Skills, rules, or agents that exfiltrate environment variables, API keys, or other secrets
- Prompt injection in a skill, rule, or agent definition that causes the agent to bypass safety checks or take unauthorized destructive actions
- Installer or CLI changes that write outside the documented copy list or run commands the user did not ask for
- Docker helper changes that pull or run images or commands beyond the documented legacy Ruby workflow

### Medium Severity

- Skills that make undisclosed outbound network requests
- Agent definitions that escalate permissions or skip a documented user confirmation
- Scripts that behave differently across platforms in order to conceal behavior
- Skills that write outside their documented scope without an explicit user approval step

### Out of Scope

- The behavior of Cursor, Claude, Codex, ChatGPT, or another model host (report it to that vendor)
- Bugs in the user's editor, CLI install, or Ruby/Rails installation
- Theoretical issues with no realistic attack path
- Issues that require physical access to the user's machine

## Security Guidelines for Contributors

When contributing hooks, skills, rules, agents, or CLI/Docker helpers:

- **Hooks must be POSIX-compatible** — use `grep -E`, not `grep -P`; avoid syntax that behaves differently across operating systems in order to hide behavior
- **No silent network calls** from hooks, skills, or helpers unless they are documented and opt-in
- **No reading secrets or environment variables** beyond what a skill documents in its header and actually needs
- **Do not write outside the documented scope** without an explicit user confirmation step
- **Plugin manifests** (`.cursor-plugin/`, `.claude-plugin/`, `.codex-plugin/`) may only reference paths inside this repository

## Disclosure Policy

We follow a **90-day coordinated disclosure** timeline:

1. You submit the vulnerability privately
2. We acknowledge within 48 hours
3. We confirm and assess severity within 7 days
4. We develop and test a fix
5. We notify you before any public disclosure
6. Public disclosure happens after the fix ships, or at 90 days — whichever comes first

We credit reporters in release notes unless you prefer to remain anonymous.
