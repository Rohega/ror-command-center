#!/usr/bin/env bash
# Validate Cursor and Claude Code plugin manifests against the repo layout.
# JSON syntax, required metadata, and referenced paths. No network, no CLIs.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"

if ! command -v python3 >/dev/null 2>&1; then
  printf 'FAIL python3 is required to validate plugin manifests\n'
  exit 1
fi

python3 - "$ROOT" <<'PY'
import json
import re
import struct
import sys
import zlib
from pathlib import Path

root = Path(sys.argv[1]).resolve()
errors = []

NAME = "ror-command-center"
VERSION = "0.1.0"
REPO = "https://github.com/Rohega/ror-command-center"
KEYWORDS = [
    "rails",
    "ruby",
    "ruby-on-rails",
    "hotwire",
    "skills",
    "agents",
    "standards",
]
KEBAB = re.compile(r"^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$")
SEMVER = re.compile(r"^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$")
COMPONENT_KEYS = {
    "skills",
    "agents",
    "commands",
    "hooks",
    "outputStyles",
    "themes",
    "mcpServers",
    "rules",
}
LOGO = "./plugin/logo.png"
PNG_SIG = b"\x89PNG\r\n\x1a\n"


def fail(message):
    errors.append(message)


def load_json(rel):
    path = root / rel
    if not path.is_file():
        fail(f"missing {rel}")
        return None
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        fail(f"{rel}: invalid JSON ({exc})")
        return None


def as_list(value):
    if isinstance(value, str):
        return [value]
    if isinstance(value, list):
        return value
    return None


def resolve_rel(raw, label):
    if not isinstance(raw, str) or not raw.startswith("./"):
        fail(f"{label} must be a relative path starting with ./ (got {raw!r})")
        return None
    if raw.startswith("//") or "\\" in raw:
        fail(f"{label} is not a portable relative path: {raw}")
        return None
    parts = Path(raw).parts
    if ".." in parts or any(part.startswith("/") for part in parts):
        fail(f"{label} escapes the plugin root: {raw}")
        return None
    resolved = (root / raw).resolve()
    if resolved != root and root not in resolved.parents:
        fail(f"{label} resolves outside the repo: {raw}")
        return None
    return resolved


def frontmatter(text, label):
    if not text.startswith("---\n"):
        fail(f"{label} is missing YAML frontmatter")
        return ""
    end = text.find("\n---", 4)
    if end == -1:
        fail(f"{label} frontmatter is not closed")
        return ""
    return text[4:end]


def check_metadata(doc, label, author_keys):
    if not isinstance(doc, dict):
        fail(f"{label} is not an object")
        return
    if doc.get("name") != NAME or not KEBAB.match(str(doc.get("name", ""))):
        fail(f"{label} name must be {NAME}")
    if doc.get("displayName") != "RoR Command Center":
        fail(f"{label} displayName mismatch")
    description = doc.get("description")
    if not isinstance(description, str) or len(description.strip()) < 20:
        fail(f"{label} description is missing or too short")
    if doc.get("version") != VERSION or not SEMVER.match(str(doc.get("version", ""))):
        fail(f"{label} version must be {VERSION}")
    author = doc.get("author")
    if not isinstance(author, dict) or author.get("name") != "Rohega":
        fail(f"{label} author.name must be Rohega")
    elif set(author) - author_keys:
        fail(f"{label} author has unsupported keys: {sorted(set(author) - author_keys)}")
    if doc.get("homepage") != REPO or doc.get("repository") != REPO:
        fail(f"{label} homepage/repository must be {REPO}")
    if doc.get("license") != "MIT":
        fail(f"{label} license must be MIT")
    if doc.get("keywords") != KEYWORDS:
        fail(f"{label} keywords mismatch")


def check_skill_dir(path, label):
    if path is None or not path.is_dir():
        fail(f"{label} is not a skill directory")
        return
    found = [child for child in path.iterdir() if child.is_dir() and not child.name.startswith(".")]
    if not found:
        fail(f"{label} has no skills")
        return
    for skill_dir in sorted(found):
        skill_md = skill_dir / "SKILL.md"
        if not skill_md.is_file():
            fail(f"{skill_dir.relative_to(root)} is missing SKILL.md")
            continue
        matter = frontmatter(skill_md.read_text(encoding="utf-8"), str(skill_md.relative_to(root)))
        match = re.search(r"(?m)^name:\s*['\"]?([A-Za-z0-9-]+)['\"]?\s*$", matter)
        if not match or match.group(1) != skill_dir.name:
            fail(f"{skill_dir.name} frontmatter name must match the directory")
        if not re.search(r"(?m)^description:\s*(\S|>|\|)", matter):
            fail(f"{skill_dir.name} is missing a description")


def rule_files(path):
    if path is None or not path.is_dir():
        return []
    return [item for item in path.iterdir() if item.suffix in {".md", ".mdc", ".markdown"} and item.is_file()]


def agent_names(path):
    if path is None or not path.is_dir():
        return []
    return sorted(item.name for item in path.glob("*.md") if item.is_file())


def check_png(path, label):
    if path is None or not path.is_file():
        fail(f"{label} file is missing")
        return
    data = path.read_bytes()
    if len(data) < 33 or not data.startswith(PNG_SIG):
        fail(f"{label} is not a PNG")
        return
    length = int.from_bytes(data[8:12], "big")
    if length != 13 or data[12:16] != b"IHDR":
        fail(f"{label} PNG is missing a valid IHDR")
        return
    if zlib.crc32(data[12:29]) & 0xFFFFFFFF != int.from_bytes(data[29:33], "big"):
        fail(f"{label} PNG IHDR checksum is invalid")
        return
    width, height = struct.unpack(">II", data[16:24])
    if (width, height) != (512, 512):
        fail(f"{label} must be 512x512 (got {width}x{height})")
    if data[24] not in {1, 2, 4, 8, 16} or data[25] not in {0, 2, 3, 4, 6}:
        fail(f"{label} PNG has an invalid color type")
    if b"IEND" not in data[-12:]:
        fail(f"{label} PNG is missing IEND")


cursor = load_json(".cursor-plugin/plugin.json")
claude = load_json(".claude-plugin/plugin.json")
market = load_json(".claude-plugin/marketplace.json")

if cursor is not None:
    expected = {
        "name",
        "displayName",
        "description",
        "version",
        "author",
        "homepage",
        "repository",
        "license",
        "keywords",
        "logo",
        "skills",
        "rules",
        "agents",
    }
    if set(cursor) != expected:
        fail(f"cursor plugin.json keys must be {sorted(expected)}")
    check_metadata(cursor, "cursor plugin.json", {"name", "email"})
    skill_paths = as_list(cursor.get("skills"))
    rule_paths = as_list(cursor.get("rules"))
    agent_paths = as_list(cursor.get("agents"))
    if skill_paths != ["./.ai/skills"]:
        fail("cursor skills must point at ./.ai/skills")
    if rule_paths != ["./plugin/cursor/rules", "./.cursor/rules"]:
        fail("cursor rules must point at the plugin bridge and .cursor/rules")
    if agent_paths != ["./.cursor/agents"]:
        fail("cursor agents must point at ./.cursor/agents")
    for raw in (skill_paths or []) + (rule_paths or []) + (agent_paths or []):
        resolve_rel(raw, f"cursor path {raw}")
    check_skill_dir(resolve_rel("./.ai/skills", "cursor skills"), "cursor skills")
    rule_dirs = [resolve_rel(raw, f"cursor rules {raw}") for raw in (rule_paths or [])]
    names = []
    for directory in rule_dirs:
        files = rule_files(directory)
        if not files:
            fail(f"{directory} has no rule files")
        names.extend(item.name for item in files)
        for rule in files:
            matter = frontmatter(rule.read_text(encoding="utf-8"), str(rule.relative_to(root)))
            if "description:" not in matter or (
                "alwaysApply:" not in matter and "globs:" not in matter
            ):
                fail(f"{rule.relative_to(root)} needs a description and alwaysApply or globs")
    if "rorcc-plugin.mdc" not in names or "ai-index.mdc" not in names:
        fail("cursor rules must include rorcc-plugin.mdc and ai-index.mdc")
    if (root / ".cursor/rules/rorcc-plugin.mdc").exists():
        fail("rorcc-plugin.mdc must stay outside .cursor/rules so per-repo install does not copy it")
    cursor_agents = agent_names(resolve_rel("./.cursor/agents", "cursor agents"))
    if len(cursor_agents) < 1:
        fail("cursor agents directory is empty")
    if cursor.get("logo") != LOGO:
        fail(f"cursor logo must be {LOGO}")
    check_png(
        resolve_rel(cursor.get("logo"), "cursor logo") if isinstance(cursor.get("logo"), str) else None,
        "cursor logo",
    )

if claude is not None:
    expected = {
        "name",
        "displayName",
        "description",
        "version",
        "author",
        "homepage",
        "repository",
        "license",
        "keywords",
        "icon",
        "skills",
        "agents",
        "hooks",
    }
    if set(claude) != expected:
        fail(f"claude plugin.json keys must be {sorted(expected)}")
    check_metadata(claude, "claude plugin.json", {"name", "email", "url"})
    if claude.get("icon") != LOGO:
        fail(f"claude icon must be {LOGO}")
    if "logo" in claude:
        fail("claude plugin.json has no logo field; use icon")
    if claude.get("skills") != "./.ai/skills":
        fail("claude skills must point at ./.ai/skills")
    check_skill_dir(resolve_rel("./.ai/skills", "claude skills"), "claude skills")
    agents = claude.get("agents")
    if not isinstance(agents, list) or not agents:
        fail("claude agents must be a non-empty list of markdown files")
        agents = []
    listed = []
    for raw in agents:
        path = resolve_rel(raw, f"claude agent {raw}")
        if path is None:
            continue
        if path.suffix != ".md" or not path.is_file():
            fail(f"claude agent is not an existing .md file: {raw}")
            continue
        if path.parent != (root / ".claude/agents"):
            fail(f"claude agent must live in .claude/agents: {raw}")
        matter = frontmatter(path.read_text(encoding="utf-8"), raw)
        if not re.search(r"(?m)^name:\s*\S+", matter) or "description:" not in matter:
            fail(f"{raw} needs name and description frontmatter")
        listed.append(path.name)
    on_disk = agent_names(root / ".claude/agents")
    if listed != on_disk:
        fail(f"claude agents list must match .claude/agents exactly ({listed} != {on_disk})")
    cursor_disk = agent_names(root / ".cursor/agents")
    if cursor_disk != on_disk:
        fail("cursor and claude agent filenames must stay in sync")
    hook_raw = claude.get("hooks")
    hook_path = resolve_rel(hook_raw, "claude hooks") if isinstance(hook_raw, str) else None
    if hook_raw != "./plugin/claude/hooks.json":
        fail("claude hooks must point at ./plugin/claude/hooks.json")
    hooks_doc = load_json("plugin/claude/hooks.json")
    if isinstance(hooks_doc, dict):
        session = hooks_doc.get("hooks", {}).get("SessionStart")
        if not isinstance(session, list) or not session:
            fail("claude SessionStart hook is missing")
        else:
            command = session[0].get("hooks", [{}])[0].get("command", "")
            if "plugin/claude/session-start.sh" not in command or "${CLAUDE_PLUGIN_ROOT}" not in command:
                fail("SessionStart must run plugin/claude/session-start.sh via CLAUDE_PLUGIN_ROOT")
    script = root / "plugin/claude/session-start.sh"
    if not script.is_file():
        fail("missing plugin/claude/session-start.sh")

if market is not None:
    if set(market) != {"name", "description", "owner", "plugins"}:
        fail("marketplace.json must contain only name, description, owner, and plugins")
    if market.get("name") != NAME:
        fail("marketplace name must be ror-command-center")
    description = market.get("description")
    if not isinstance(description, str) or len(description.strip()) < 20:
        fail("marketplace description is missing or too short")
    owner = market.get("owner")
    if not isinstance(owner, dict) or owner.get("name") != "Rohega":
        fail("marketplace owner.name must be Rohega")
    elif set(owner) - {"name", "email", "url"}:
        fail("marketplace owner has unsupported keys")
    plugins = market.get("plugins")
    if not isinstance(plugins, list) or len(plugins) != 1 or not isinstance(plugins[0], dict):
        fail("marketplace must list exactly one plugin")
    else:
        entry = plugins[0]
        if entry.get("name") != NAME or entry.get("source") != "./":
            fail('marketplace plugin source must be "./" for this repo')
        if entry.get("version") != VERSION or entry.get("license") != "MIT":
            fail("marketplace plugin version/license mismatch")
        if entry.get("homepage") != REPO or entry.get("repository") != REPO:
            fail("marketplace plugin homepage/repository mismatch")
        author = entry.get("author")
        if not isinstance(author, dict) or author.get("name") != "Rohega":
            fail("marketplace plugin author.name must be Rohega")
        if entry.get("keywords") != KEYWORDS:
            fail("marketplace plugin keywords mismatch")
        listing = {"logo", "icon"} & set(entry)
        if listing:
            fail(f"marketplace entry must not declare {sorted(listing)}")
        overlap = COMPONENT_KEYS & set(entry)
        if overlap:
            fail(f"marketplace entry must not redeclare components: {sorted(overlap)}")

codex = load_json(".codex-plugin/plugin.json")
if codex is not None:
    expected = {
        "name",
        "version",
        "description",
        "author",
        "homepage",
        "repository",
        "license",
        "keywords",
        "skills",
        "interface",
    }
    if set(codex) != expected:
        fail(f"codex plugin.json keys must be {sorted(expected)}")
    if not isinstance(codex, dict):
        fail("codex plugin.json is not an object")
    else:
        if codex.get("name") != NAME or not KEBAB.match(str(codex.get("name", ""))):
            fail(f"codex plugin.json name must be {NAME}")
        description = codex.get("description")
        if not isinstance(description, str) or len(description.strip()) < 20:
            fail("codex plugin.json description is missing or too short")
        if codex.get("version") != VERSION or not SEMVER.match(str(codex.get("version", ""))):
            fail(f"codex plugin.json version must be {VERSION}")
        author = codex.get("author")
        if not isinstance(author, dict) or author.get("name") != "Rohega":
            fail("codex plugin.json author.name must be Rohega")
        elif set(author) - {"name", "email", "url"}:
            fail(f"codex plugin.json author has unsupported keys: {sorted(set(author) - {'name', 'email', 'url'})}")
        if codex.get("homepage") != REPO or codex.get("repository") != REPO:
            fail(f"codex plugin.json homepage/repository must be {REPO}")
        if codex.get("license") != "MIT":
            fail("codex plugin.json license must be MIT")
        if codex.get("keywords") != KEYWORDS:
            fail("codex plugin.json keywords mismatch")
        if codex.get("skills") != "./.ai/skills":
            fail("codex skills must point at ./.ai/skills")
        check_skill_dir(resolve_rel("./.ai/skills", "codex skills"), "codex skills")
        interface = codex.get("interface")
        if not isinstance(interface, dict):
            fail("codex interface must be an object")
        else:
            if interface.get("displayName") != "RoR Command Center":
                fail("codex interface.displayName mismatch")
            if interface.get("developerName") != "Rohega":
                fail("codex interface.developerName must be Rohega")
            for key in ("logo", "composerIcon"):
                raw = interface.get(key)
                if raw != LOGO:
                    fail(f"codex interface.{key} must be {LOGO}")
                else:
                    check_png(resolve_rel(raw, f"codex {key}"), f"codex {key}")
            for key, raw in interface.items():
                if isinstance(raw, str) and raw.startswith("./"):
                    resolve_rel(raw, f"codex interface.{key}")

scoped_rules = (
    ".cursor/rules/ai-index.mdc",
    ".cursor/rules/minimalism.mdc",
    ".cursor/rules/native-agent-orchestration.mdc",
    ".cursor/rules/project-structure.mdc",
    ".cursor/rules/workflow-gates.mdc",
    "plugin/cursor/rules/rorcc-plugin.mdc",
)
for rel in scoped_rules:
    text = (root / rel).read_text(encoding="utf-8")
    if "alwaysApply: true" not in text:
        fail(f"{rel} must stay alwaysApply: true so per-repo chats still load it")
    lowered = text.lower()
    if "ruby on rails" not in lowered or ("ignore" not in lowered and "ignora" not in lowered):
        fail(f"{rel} must say it applies only to a Ruby on Rails project")
gates = " ".join((root / ".cursor/rules/workflow-gates.mdc").read_text(encoding="utf-8").split())
if "rorcc workflow new-feature --plan" not in gates:
    fail("workflow-gates must keep the optional rorcc plan command")
if "When that CLI is not installed" not in gates:
    fail("workflow-gates must say the rorcc CLI is optional without a local install")

install = (root / "install.sh").read_text(encoding="utf-8")
for forbidden in ('".cursor-plugin"', '".claude-plugin"', '".codex-plugin"', '"plugin"'):
    if forbidden in install:
        fail(f"install.sh must not copy {forbidden} into target apps")

GROK_ORCH = "plugin/grokbot/skills/rorcc-orchestrator/SKILL.md"
GROK_START = "plugin/grokbot/skills/getting-started/SKILL.md"
GROK_PROFILE = "plugin/grokbot/bot-profile.md"
GROK_DOC = "docs/integrations/grokbot.md"
SUPERPOWERS_SKILLS = (
    "brainstorming",
    "writing-plans",
    "systematic-debugging",
    "test-driven-development",
    "requesting-code-review",
    "verification-before-completion",
)
RAILS_WORKFLOWS = (
    "new-feature",
    "aws-deployment",
    "legacy-onboarding",
    "legacy-execution-plan",
    "legacy-assessment",
    "production-incident",
)


def read_required(rel):
    path = root / rel
    if not path.is_file():
        fail(f"missing {rel}")
        return ""
    return path.read_text(encoding="utf-8")


def require_frontmatter_name(text, rel, expected):
    matter = frontmatter(text, rel)
    match = re.search(r"(?m)^name:\s*['\"]?([A-Za-z0-9-]+)['\"]?\s*$", matter)
    if not match or match.group(1) != expected:
        fail(f"{rel} frontmatter name must be {expected}")
    if not re.search(r"(?m)^description:\s*(\S|>|\|)", matter):
        fail(f"{rel} is missing a description")
    return matter


def require_superpowers_precedence(text, rel):
    lowered = text.lower()
    if "superpowers" not in lowered:
        fail(f"{rel} must state the superpowers precedence rule")
        return
    if "precedence" not in lowered and "takes precedence" not in lowered:
        fail(f"{rel} must say rorcc takes precedence over superpowers")
    if "rails" not in lowered:
        fail(f"{rel} superpowers precedence must be scoped to Rails projects")


orch = read_required(GROK_ORCH)
start = read_required(GROK_START)
profile = read_required(GROK_PROFILE)
guide = read_required(GROK_DOC)

if orch:
    matter = require_frontmatter_name(orch, GROK_ORCH, "rorcc-orchestrator")
    desc = matter.lower()
    if "ruby on rails" not in desc and "rails" not in desc:
        fail(f"{GROK_ORCH} description must be scoped to Ruby on Rails projects")
    if "non-rails" not in desc and "not a rails" not in orch.lower():
        fail(f"{GROK_ORCH} description must say it does not apply to non-Rails repos")
    require_superpowers_precedence(orch, GROK_ORCH)
    for skill_name in SUPERPOWERS_SKILLS:
        if skill_name not in orch:
            fail(f"{GROK_ORCH} must name superpowers skill {skill_name}")
    skills_root = root / ".ai/skills"
    for skill_dir in sorted(p for p in skills_root.iterdir() if p.is_dir()):
        if skill_dir.name not in orch:
            fail(f"{GROK_ORCH} must reference canonical skill {skill_dir.name}")
    for workflow_name in RAILS_WORKFLOWS:
        if workflow_name not in orch:
            fail(f"{GROK_ORCH} must reference Rails workflow {workflow_name}")
        if not (root / f".ai/workflows/{workflow_name}.yaml").is_file():
            fail(f"missing .ai/workflows/{workflow_name}.yaml")
    if "Rohega/ror-command-center" not in orch:
        fail(f"{GROK_ORCH} must name the canonical repo Rohega/ror-command-center")
    if ".ai/" not in orch:
        fail(f"{GROK_ORCH} must describe .ai/ resolution")

if start:
    require_frontmatter_name(start, GROK_START, "getting-started")
    lowered = start.lower()
    if "one at a time" not in lowered:
        fail(f"{GROK_START} must ask setup questions one at a time")
    if "memory" not in lowered and "memories" not in lowered:
        fail(f"{GROK_START} must save answers to memory")

if profile:
    if "RoR Command Center" not in profile:
        fail(f"{GROK_PROFILE} must use storefront name RoR Command Center")
    require_superpowers_precedence(profile, GROK_PROFILE)
    if "placeholder" not in profile.lower():
        fail(f"{GROK_PROFILE} must include a placeholder for the public template link")

if guide:
    require_superpowers_precedence(guide, GROK_DOC)
    for needle in ("Path A", "Path B", "rorcc-orchestrator", "getting-started", "plugin/grokbot"):
        if needle not in guide:
            fail(f"{GROK_DOC} must document {needle}")

if errors:
    for message in errors:
        print(f"FAIL {message}")
    sys.exit(1)

print("PASS plugin manifests and referenced paths")
PY
