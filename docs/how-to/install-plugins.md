> Language: English | [Español](#versión-en-español)

# Install RoR Command Center as a plugin

**Audience:** Rohega and a teammate who want the skills, rules, and agents in every Rails project.
**Goal:** Install once in Cursor and in Claude Code. Leave per-repo `./install.sh` working as it does today.
**Last updated:** 2026-12-22

The plugin is this repository. Manifests point at the canonical directories. Skill bodies stay in `.ai/skills/`; nothing is copied into a second skills tree.

Grok Bot is a separate adoption path. It does not use these plugin manifests. Guide: [docs/integrations/grokbot.md](../integrations/grokbot.md).

| Manifest | Role |
|----------|------|
| `.cursor-plugin/plugin.json` | Cursor plugin. One plugin at the repo root, which is what a later public Marketplace submission expects. |
| `.claude-plugin/plugin.json` | Claude Code plugin. |
| `.claude-plugin/marketplace.json` | Claude Code marketplace so `/plugin marketplace add` can see the plugin. |
| `.codex-plugin/plugin.json` | OpenAI Codex plugin. `skills` is `./.ai/skills`. The logo is `./plugin/logo.png`. |

There is no `.cursor-plugin/marketplace.json`. Cursor uses that file only for a repository that ships several plugins.

---

## What the plugin loads

| Piece | Cursor | Claude Code |
|-------|--------|-------------|
| Skills | `.ai/skills/<name>/SKILL.md` | The same directory. These are the full procedures, not the thin `.claude/skills/` stubs. |
| Rules | `.cursor/rules/*.mdc` plus `plugin/cursor/rules/rorcc-plugin.mdc` | Claude Code plugins have no rules component. Standards stay files under `.ai/standards/`. Skills and agents tell the model to read them. |
| Agents | `.cursor/agents/*.md` | `.claude/agents/*.md`, listed one file at a time because the Claude manifest does not accept an agents directory. |
| Where `.ai/` lives | Plugin root (the directory that contains `.cursor-plugin/plugin.json`) | `CLAUDE_PLUGIN_ROOT`, printed at session start by `plugin/claude/session-start.sh` |

`plugin/cursor/rules/rorcc-plugin.mdc` is loaded only by the Cursor plugin. It is not under `.cursor/rules/`, so `./install.sh` does not copy it into an app. `plugin/logo.png` is the official logo (`logo` in the Cursor manifest, `icon` in the Claude Code manifest, `interface.logo` in the Codex manifest). It stays under `plugin/`, so `./install.sh` does not copy it into an app either. `plugin/grokbot/` is the Grok Bot adapter ([docs/integrations/grokbot.md](../integrations/grokbot.md)); `./install.sh` does not copy `plugin/` into an app.

`ai-index`, `minimalism`, `native-agent-orchestration`, `project-structure`, `workflow-gates`, and `rorcc-plugin` stay `alwaysApply: true`. A Rails app and this repository still get them in every chat, including a new app before any Ruby file exists. Each rule says it applies only to a Ruby on Rails project or to this repository. On an unrelated repo, ignore them. `rorcc workflow` is optional when the plugin is installed without the local CLI.

When the open project already has its own `.ai/`, that copy wins. The plugin does not replace a per-repo install.

### What stays on the machine

These are not plugin components. They run only where this repository is checked out:

- `rorcc` and the scripts under `lib/rorcc/` (`workflow`, `agent`, `init`, …)
- `lib/rorcc/docker-legacy/` (legacy Ruby 2.4 / 2.5 / 2.7 Docker)
- `install.sh`, `setup.sh`, `uninstall.sh`
- Project hooks in `.cursor/hooks.json` and `.claude/settings.json` (commit and push gates). Those assume the framework sits inside the repo you have open. The plugin does not install them into other apps.

Workflows (`.ai/workflows/`) are YAML the CLI executes. They are not a Cursor or Claude plugin component. With the plugin installed, an agent can still read that YAML from the plugin root. Running `rorcc workflow` still needs the CLI on the machine.

Per-repo use is unchanged: `./install.sh /path/to/your-app` still copies `.ai/`, `.cursor/`, and `.claude/` into that app. `.cursor-plugin/`, `.claude-plugin/`, and `.codex-plugin/` are not in that copy list.

---

## Cursor — local install and test

Cursor discovers a local plugin only from `~/.cursor/plugins/local/<folder>/`, and only when that folder itself contains `.cursor-plugin/plugin.json`.

A symlink in that directory is loaded only when its target is also inside `~/.cursor/plugins/local`. A symlink to a clone somewhere else on disk is skipped. Copy the files.

```bash
git clone https://github.com/Rohega/ror-command-center.git
cd ror-command-center
mkdir -p ~/.cursor/plugins/local
rsync -a --delete --exclude '.git/' ./ ~/.cursor/plugins/local/ror-command-center/
```

Restart Cursor, or run **Developer: Reload Window**. Open **Customize** and confirm:

- Plugin **RoR Command Center**
- Rules, including `ai-index` (Always) and `rorcc-plugin` (Always)
- Skills such as `create-feature-spec` and `security-audit`
- Agents such as `rails-architect`

Then open a Rails app that does **not** contain `.ai/` and invoke a skill (`/create-feature-spec`, or ask for that skill by name). The procedure comes from the plugin. If the model needs `.ai/standards/...` and that path is missing in the app, it is the same file under `~/.cursor/plugins/local/ror-command-center/.ai/`.

On Teams and Enterprise, an admin may have to turn on **Allow local plugin imports** (Dashboard → Settings → Security & Identity → Marketplace and Plugins). It is off by default on Enterprise.

In the editor, a marketplace plugin and a local plugin with the same name both load. While you test, keep only one installed. Hosted Cloud Agents do not read `~/.cursor/plugins/local`; they load plugins installed for the account or the team.

Do not leave the local plugin enabled while the open workspace is this repository. This repo already loads `.cursor/rules/` as project rules, so the same rules would apply twice.

### Share and update with a teammate

Each machine keeps its own copy:

```bash
cd /path/to/ror-command-center
git pull
rsync -a --delete --exclude '.git/' ./ ~/.cursor/plugins/local/ror-command-center/
```

Reload the window after the copy. The teammate needs read access to `Rohega/ror-command-center` and runs the same clone and `rsync`.

To avoid repeating that on every machine, import the GitHub repository as a **team marketplace** (Dashboard → Plugins & MCPs → New marketplace → Import from a repository) and turn on auto-refresh. Teammates then install **RoR Command Center** from Customize. That path also works when local imports are disabled.

---

## Claude Code — install from GitHub

In a Claude Code session:

```text
/plugin marketplace add Rohega/ror-command-center
/plugin install ror-command-center@ror-command-center
```

The marketplace name and the plugin name are both `ror-command-center`. The id after `@` is the marketplace.

From a shell, the same steps are `claude plugin marketplace add Rohega/ror-command-center` and `claude plugin install ror-command-center@ror-command-center`.

Check without installing, from a clone:

```bash
claude plugin validate .
claude --plugin-dir /path/to/ror-command-center
```

Update after new commits land on the default branch:

```text
/plugin marketplace update ror-command-center
/plugin update ror-command-center@ror-command-center
```

The SessionStart hook prints the plugin root. Skills and agents that mention `.ai/...` are read from that directory when the app has no `.ai/` of its own. Slash skills from a per-repo `.claude/skills/` install are a separate path; you do not need them when this plugin is enabled.

---

## OpenAI Codex

Per-repo Codex still starts at [docs/integrations/codex.md](../integrations/codex.md) (`AGENTS.md`). The two paths below do not change `./install.sh`.

### Personal skills (every project)

Codex loads user skills from `~/.agents/skills/<name>/SKILL.md`. Copy each skill directory. Do not copy the rest of the repo, and do not delete skills you already keep in that folder.

```bash
git clone https://github.com/Rohega/ror-command-center.git
mkdir -p ~/.agents/skills
for dir in ror-command-center/.ai/skills/*/; do
  name="$(basename "$dir")"
  mkdir -p ~/.agents/skills/"$name"
  rsync -a --delete "$dir" ~/.agents/skills/"$name"/
done
```

Restart Codex. In a Rails app, ask for a skill by name (`create-feature-spec`, `security-audit`). Standards stay in the clone under `.ai/standards/`. When the app has no `.ai/`, point Codex at that clone or attach the standard the skill names. After `git pull`, run the same loop. `rsync --delete` only replaces that one skill directory.

### Native `.codex-plugin/plugin.json`

The clone is the plugin root. [`.codex-plugin/plugin.json`](../../.codex-plugin/plugin.json) follows the [openai/plugins](https://github.com/openai/plugins) manifest: `skills` is `./.ai/skills` and `interface.logo` / `interface.composerIcon` are `./plugin/logo.png`. Codex reads skills from the plugin root. It does not need a second skills tree.

To install that package locally, copy the clone (the directory that contains `.codex-plugin/plugin.json`) and point a personal marketplace entry at it. Merge the entry into `~/.agents/plugins/marketplace.json` if that file already lists other plugins.

```bash
git clone https://github.com/Rohega/ror-command-center.git
cd ror-command-center
mkdir -p ~/.codex/plugins
rsync -a --delete --exclude '.git/' ./ ~/.codex/plugins/ror-command-center/
```

```json
{
  "name": "local",
  "plugins": [
    {
      "name": "ror-command-center",
      "source": { "source": "local", "path": "./.codex/plugins/ror-command-center" },
      "policy": { "installation": "AVAILABLE", "authentication": "ON_INSTALL" },
      "category": "Coding"
    }
  ]
}
```

`source.path` is relative to the marketplace root (`~` for `~/.agents/plugins/marketplace.json`). Restart Codex or the ChatGPT desktop app, then install **RoR Command Center** from that local source. `./install.sh` does not copy `.codex-plugin/`.

### ChatGPT Projects

A ChatGPT Project does not read `.codex-plugin/plugin.json`. Put the project instructions and the upload list from [docs/integrations/chatgpt.md](../integrations/chatgpt.md) into the Project. The ChatGPT desktop app can install this plugin when it loads Codex plugins. A Project only sees files you upload.

---

## Later: public Cursor Marketplace

Not required for the owner and a teammate. When you submit:

1. The repository must be public. Marketplace plugins are open source and reviewed by hand, including later updates.
2. Submit the repository at [cursor.com/marketplace/publish](https://cursor.com/marketplace/publish).
3. This repo is a single plugin: `.cursor-plugin/plugin.json` at the root is the manifest. Add `.cursor-plugin/marketplace.json` only if a second plugin is split out.
4. Before submit: valid relative paths (no `..`, no absolute paths), `LICENSE` (MIT, already present), README plus this how-to, no secrets, and a local install test. The logo is committed at `plugin/logo.png` and referenced by the relative `logo` path in `.cursor-plugin/plugin.json`.
5. Private team distribution does not use that form. Use the team marketplace import above.

---

## Versión en español

**Audiencia:** Rohega y un compañero que quieren los skills, las rules y los agents en cada proyecto Rails.
**Objetivo:** instalar una vez en Cursor y en Claude Code, sin romper `./install.sh` por repositorio.
**Última actualización:** 2026-12-22

El plugin es este repositorio. Los manifiestos apuntan a los directorios canónicos. Los skills siguen en `.ai/skills/`.

Grok Bot es otra vía de adopción. No usa estos manifiestos. Guía: [docs/integrations/grokbot.md](../integrations/grokbot.md).

| Manifiesto | Para qué |
|------------|----------|
| `.cursor-plugin/plugin.json` | Plugin de Cursor. Un solo plugin en la raíz, listo para un envío futuro al Marketplace. |
| `.claude-plugin/plugin.json` | Plugin de Claude Code. |
| `.claude-plugin/marketplace.json` | Marketplace de Claude Code para `/plugin marketplace add`. |
| `.codex-plugin/plugin.json` | Plugin de OpenAI Codex. `skills` es `./.ai/skills`. El logo es `./plugin/logo.png`. |

No hay `.cursor-plugin/marketplace.json`. Cursor lo usa solo cuando el repo publica varios plugins.

### Qué cubre el plugin

| Pieza | Cursor | Claude Code |
|-------|--------|-------------|
| Skills | `.ai/skills/<name>/SKILL.md` | El mismo directorio (el procedimiento completo, no el stub de `.claude/skills/`). |
| Rules | `.cursor/rules/*.mdc` y `plugin/cursor/rules/rorcc-plugin.mdc` | Claude Code no tiene rules de plugin. Los standards siguen en `.ai/standards/`. |
| Agents | `.cursor/agents/*.md` | `.claude/agents/*.md`, archivo por archivo. |
| Dónde está `.ai/` | Raíz del plugin (la carpeta de `.cursor-plugin/plugin.json`) | `CLAUDE_PLUGIN_ROOT`, que imprime `plugin/claude/session-start.sh` al iniciar la sesión |

`rorcc-plugin.mdc` no está en `.cursor/rules/`, así que `./install.sh` no lo copia a la app. `plugin/logo.png` es el logo oficial (`logo` en el manifiesto de Cursor, `icon` en el de Claude Code, `interface.logo` en el de Codex). Sigue bajo `plugin/`, así que `./install.sh` tampoco lo copia a la app. `plugin/grokbot/` es el adaptador de Grok Bot ([docs/integrations/grokbot.md](../integrations/grokbot.md)); `./install.sh` no copia `plugin/` a la app.

`ai-index`, `minimalism`, `native-agent-orchestration`, `project-structure`, `workflow-gates` y `rorcc-plugin` siguen en `alwaysApply: true`. Una app Rails y este repositorio las reciben en cada chat, también en una app nueva antes de que exista un archivo Ruby. Cada regla dice que aplica solo a un proyecto Ruby on Rails o a este repositorio. En un repo que no es ninguno de los dos, se ignoran. `rorcc workflow` es opcional cuando el plugin está instalado sin el CLI local.

Si el proyecto abierto ya tiene su propio `.ai/`, manda esa copia.

### Qué sigue en la máquina

No viajan con el plugin:

- el CLI `rorcc` y `lib/rorcc/`
- `lib/rorcc/docker-legacy/`
- `install.sh`, `setup.sh`, `uninstall.sh`
- los hooks de `.cursor/hooks.json` y `.claude/settings.json` (gates de commit y push del repo)

Los workflows (`.ai/workflows/`) los ejecuta el CLI. No son un componente del plugin. El agente puede leer el YAML desde la raíz del plugin; `rorcc workflow` necesita el CLI instalado.

`./install.sh /ruta/a/tu-app` sigue copiando `.ai/`, `.cursor/` y `.claude/` a esa app. `.cursor-plugin/`, `.claude-plugin/` y `.codex-plugin/` no entran en esa copia.

### Cursor — probar en local

Cursor solo carga `~/.cursor/plugins/local/<carpeta>/` cuando esa carpeta contiene `.cursor-plugin/plugin.json`.

Un symlink se carga solo si el destino también está dentro de `~/.cursor/plugins/local`. Un symlink a un clone en otro sitio se ignora. Hay que copiar.

```bash
git clone https://github.com/Rohega/ror-command-center.git
cd ror-command-center
mkdir -p ~/.cursor/plugins/local
rsync -a --delete --exclude '.git/' ./ ~/.cursor/plugins/local/ror-command-center/
```

Reinicia Cursor o ejecuta **Developer: Reload Window**. En **Customize** deben aparecer el plugin **RoR Command Center**, rules (`ai-index`, `rorcc-plugin`), skills (`create-feature-spec`, `security-audit`) y agents (`rails-architect`).

Abre otra app Rails sin `.ai/` e invoca un skill. El procedimiento sale del plugin. Si hace falta `.ai/standards/...` y no está en la app, el archivo está en `~/.cursor/plugins/local/ror-command-center/.ai/`.

En Teams y Enterprise, un admin puede tener que activar **Allow local plugin imports** (Dashboard → Settings → Security & Identity → Marketplace and Plugins). En Enterprise viene apagado.

En el editor, un plugin del marketplace y uno local con el mismo nombre se cargan los dos. Mientras pruebas, deja solo uno. Los Cloud Agents alojados no leen `~/.cursor/plugins/local`.

No dejes el plugin local activo con este repositorio abierto: las rules del proyecto y las del plugin se aplicarían dos veces.

### Compartir y actualizar

En cada máquina:

```bash
cd /path/to/ror-command-center
git pull
rsync -a --delete --exclude '.git/' ./ ~/.cursor/plugins/local/ror-command-center/
```

Recarga la ventana. El compañero necesita acceso de lectura a `Rohega/ror-command-center` y corre el mismo clone y `rsync`.

Para no repetirlo, importa el repo de GitHub como **team marketplace** (Dashboard → Plugins & MCPs → New marketplace → Import from a repository) y activa el auto-refresh. Cada quien instala **RoR Command Center** desde Customize. También sirve cuando los imports locales están desactivados.

### Claude Code — instalar desde GitHub

```text
/plugin marketplace add Rohega/ror-command-center
/plugin install ror-command-center@ror-command-center
```

El nombre del marketplace y el del plugin son `ror-command-center`. Lo que va después de `@` es el marketplace.

Validar sin instalar, desde un clone:

```bash
claude plugin validate .
claude --plugin-dir /path/to/ror-command-center
```

Actualizar:

```text
/plugin marketplace update ror-command-center
/plugin update ror-command-center@ror-command-center
```

El hook de SessionStart imprime la raíz del plugin. Si la app no tiene `.ai/`, los skills y agents leen `.ai/...` desde esa raíz.

### OpenAI Codex

Codex por repositorio sigue en [docs/integrations/codex.md](../integrations/codex.md) (`AGENTS.md`). Estas dos vías no cambian `./install.sh`.

**Skills personales (cualquier proyecto).** Codex carga `~/.agents/skills/<name>/SKILL.md`. Copia cada directorio de skill. No copies el resto del repo y no borres skills que ya tengas ahí.

```bash
git clone https://github.com/Rohega/ror-command-center.git
mkdir -p ~/.agents/skills
for dir in ror-command-center/.ai/skills/*/; do
  name="$(basename "$dir")"
  mkdir -p ~/.agents/skills/"$name"
  rsync -a --delete "$dir" ~/.agents/skills/"$name"/
done
```

Reinicia Codex. En una app Rails pide el skill por nombre (`create-feature-spec`, `security-audit`). Los standards siguen en el clone, bajo `.ai/standards/`. Si la app no tiene `.ai/`, apunta Codex a ese clone o adjunta el standard que nombra el skill. Tras `git pull`, corre el mismo bucle. `rsync --delete` solo reemplaza ese directorio de skill.

**Manifiesto nativo `.codex-plugin/plugin.json`.** El clone es la raíz del plugin. `skills` es `./.ai/skills` y `interface.logo` / `interface.composerIcon` son `./plugin/logo.png`. Para instalar ese paquete, copia el clone (la carpeta que contiene `.codex-plugin/plugin.json`) y apunta una entrada del marketplace personal a esa copia. Si `~/.agents/plugins/marketplace.json` ya lista otros plugins, agrega la entrada; no reemplaces el archivo.

```bash
cd ror-command-center
mkdir -p ~/.codex/plugins
rsync -a --delete --exclude '.git/' ./ ~/.codex/plugins/ror-command-center/
```

```json
{
  "name": "local",
  "plugins": [
    {
      "name": "ror-command-center",
      "source": { "source": "local", "path": "./.codex/plugins/ror-command-center" },
      "policy": { "installation": "AVAILABLE", "authentication": "ON_INSTALL" },
      "category": "Coding"
    }
  ]
}
```

`source.path` es relativo a la raíz del marketplace (`~` para `~/.agents/plugins/marketplace.json`). Reinicia Codex o la app de escritorio de ChatGPT e instala **RoR Command Center** desde esa fuente local. `./install.sh` no copia `.codex-plugin/`.

**Proyectos de ChatGPT.** Un Project de ChatGPT no lee `.codex-plugin/plugin.json`. Usa las instrucciones y la lista de archivos de [docs/integrations/chatgpt.md](../integrations/chatgpt.md). La app de escritorio de ChatGPT puede instalar este plugin cuando carga plugins de Codex. Un Project solo ve los archivos que subes.

### Más adelante: Cursor Marketplace público

No hace falta para el dueño y un compañero. Cuando se envíe:

1. El repositorio tiene que ser público. Lo revisan a mano, también en cada actualización.
2. Enviar el repo en [cursor.com/marketplace/publish](https://cursor.com/marketplace/publish).
3. Este repo es un solo plugin: basta `.cursor-plugin/plugin.json`. `.cursor-plugin/marketplace.json` solo si se separa un segundo plugin.
4. Antes de enviar: rutas relativas válidas, `LICENSE` (MIT, ya está), README y esta guía, sin secretos, y una prueba local. El logo está en `plugin/logo.png` y el manifiesto de Cursor lo referencia con la ruta relativa `logo`.
5. La distribución privada del equipo no usa ese formulario. Usa el team marketplace de arriba.
