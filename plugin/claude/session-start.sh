#!/usr/bin/env bash
# SessionStart context for the RoR Command Center Claude Code plugin.
# Plain stdout is added to the session. Keep the text factual.
set -eu

root="${CLAUDE_PLUGIN_ROOT:-}"
if [ -z "$root" ]; then
  printf '%s\n' "RoR Command Center plugin: CLAUDE_PLUGIN_ROOT is unset."
  exit 0
fi

printf '%s\n' "RoR Command Center plugin root: ${root}"
printf '%s\n' "Canonical skills, standards, agents, workflows, and templates: ${root}/.ai"
printf '%s\n' "Claude specialist adapters: ${root}/.claude/agents"
printf '%s\n' "When the open project contains its own .ai directory, that per-repo copy takes precedence."
printf '%s\n' "The rorcc CLI and lib/rorcc/docker-legacy are not loaded by this plugin."
