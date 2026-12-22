> Language: English | [Español](#versión-en-español)

# Assess a legacy Rails app without changing it

**Audience:** Someone who wants one pass over an inherited Rails app: understand it, try to boot a copy, sort the findings, and leave two plans. Assumed knowledge: a terminal, Docker, and this kit's `rorcc` command.
**Goal:** `docs/architecture/modernization-plan-<app>.md` in Draft, then `docs/plans/execution-plan-<app>.md`. The application behaves as it did before the pass.
**Last updated:** 2026-12-22

The workflow file is [`.ai/workflows/legacy-assessment.yaml`](../../.ai/workflows/legacy-assessment.yaml). It points at [legacy-onboarding](../../.ai/workflows/legacy-onboarding.yaml) and [legacy-execution-plan](../../.ai/workflows/legacy-execution-plan.yaml). It does not replace them. Those two still run on their own.

---

## Before you start

**Required:**

- [ ] A directory that contains `.ai/` (this repo, or a project installed with `install.sh`)
- [ ] The legacy app. Work on a **copy**. The container writes `tmp/rorcc-docker-legacy/.env` and can write `log/`, `tmp/`, and `Gemfile.lock`.
- [ ] Docker Engine and Docker Compose v2, for the runtime step. Skip that step only when the report says boot is unavailable.

**Not used:**

- Production data and real secrets, unless the person explicitly allows them in step 0
- Jira, Pivotal Tracker, Asana, or any other tracker. This pass does not create issues.

Preview, from the directory that contains `.ai/` (0 model calls):

```bash
rorcc workflow legacy-assessment --plan
```

In this kit that preview is **3 declared / 3 selected**. The three selected skills are `classify-legacy-findings`, `create-architecture-plan`, and `create-execution-plan`. Four phases print `selected: none`.

---

## What the CLI does not do

`rorcc workflow` runs a skill or, when a phase has no skill, an agent. It has no field that calls another workflow. It has no field that runs a shell script. A phase with neither a skill nor an agent is marked passed as soon as its gate, if it has one, is answered.

So the CLI does **not**:

- call `legacy-onboarding` or `legacy-execution-plan`
- run `lib/rorcc/docker-legacy/legacy-up.sh`
- make the copy of the app

The person or the AI following the workflow does those steps. `--auto` does not skip a gate. It does skip the per-phase Enter prompt. The gates on `review` and `runtime-check` are there so `--auto` still stops for the two steps the runner cannot perform.

Phases, in order:

| Phase id | Who does the work | Gate |
|----------|-------------------|------|
| `scope-access` | Person confirms. Nobody reads the app yet. | Scope and access confirmed with the user |
| `review` | Person or AI runs four `legacy-onboarding` phases | Review finished, behavior unchanged |
| `runtime-check` | Person or AI runs `legacy-up.sh` on the copy | Runtime report written |
| `classification` | Skill `classify-legacy-findings` | — |
| `modernization-plan` | Skill `create-architecture-plan`, using the modernization template | — |
| `plan-approval` | Person sets Status | Plan approved before any behavior change |
| `execution-plan` | Skill `create-execution-plan` | A human accepts the execution plan. A draft source stays a draft. |

---

## Steps

### 0. Scope and access

Ask, and wait, before opening the app:

- Which app, and which copy. Whole app or one module.
- Reading the code is allowed. Docker on that copy is allowed.
- The person makes the copy. The AI makes it only when this answer says so.
- No production data and no real secrets, unless the person allows them here.
- The pass does not change application behavior.

On the CLI, `y` is that confirmation. `n` stops the run.

### 1. Review

From the directory that contains `.ai/`:

```bash
rorcc workflow legacy-onboarding --only discovery,inventory,risk-assessment,reverse-documentation
```

`--only` treats every other phase of that workflow as already done, including `modernization-plan`. Do not edit `legacy-onboarding.yaml`. Its `risk-assessment` phase still runs `tech-debt-analysis` and `ponytail-audit`. This chain does not copy those skill names onto itself.

`discovery` has the same scope gate. Answer `y` there only because step 0 was already confirmed.

Outputs land in the assessed tree: `docs/modules/_system-map.md`, `docs/modules/*.md`, `docs/tech-debt/register.md`, `docs/architecture/adr-*.md`.

Answer the `review` gate `y` only after those four phases have finished.

### 2. Runtime check

On the copy, following [legacy-app-docker.md](../runbooks/legacy-app-docker.md):

```bash
lib/rorcc/docker-legacy/legacy-up.sh <copy> setup
lib/rorcc/docker-legacy/legacy-up.sh <copy> server
lib/rorcc/docker-legacy/legacy-up.sh <copy> test
lib/rorcc/docker-legacy/legacy-up.sh <copy> stop
```

Paths above are from this repo. Use the absolute path of `legacy-up.sh` if the shell is not sitting in the repo.

`stop` keeps the database and the gems. Do not run `destroy` unless the person allows it. `destroy` deletes both.

Do not pass `--ruby` when detection works. Detection reads `.ruby-version`, `.tool-versions`, `Gemfile`, and `Gemfile.lock`.

| Detected Ruby | What happens |
|---------------|----------------|
| 2.4 | Image 2.4 |
| 2.5 | Image 2.5 |
| 2.6 | Image 2.7, plus a warning. Record the warning. Do not ask for another image. |
| 2.7 | Image 2.7 |
| Anything else, including 2.3, 3.0, and 3.1 | The script stops. It has no template. Record "arranque no disponible para esta versión de Ruby" and continue. Do not force `--ruby`. |
| Nothing detected | The script asks for `--ruby`. Ask the person before passing `2.4`, `2.5`, or `2.7`. |

The 2.6 warning text is: `AVISO: la app pide Ruby 2.6; se usa la imagen 2.7 (no hay plantilla 2.6).`

Database detection reads `Gemfile` or `Gemfile.lock` (PostgreSQL or MySQL). `--db` overrides it.

If `setup`, `server`, or `test` fails, save the logs, then stop:

```bash
lib/rorcc/docker-legacy/legacy-up.sh <copy> logs
lib/rorcc/docker-legacy/legacy-up.sh <copy> stop
```

Do not edit the app so that it boots. Continue to classification. The report marks boot as failed and leaves the cause as an open question when the failure is the environment (Docker, network, Ruby version).

Feature specs that fail only because the image has no Firefox are an environment limit. On Fat Free CRM 0.18.0 that was 1699 examples and 34 failures, all under `spec/features`. Do not add Firefox to the image as part of this workflow. Other failures are findings.

Write `docs/architecture/runtime-check-<app>.md` **inside the copy**:

```markdown
# Runtime check: <app>

**Date:** YYYY-MM-DD
**Copy:** <path>
**Detected Ruby:** <version or "not detected">
**Image:** <2.4 | 2.5 | 2.7 | none>
**Ruby 2.6 warning:** <recorded line, or "not printed">
**Database:** <postgres | mysql | not detected>
**Setup:** <pass or fail, plus the command>
**Migrations:** <applied, failed, or not run>
**Server:** <response, or not reached>
**Tests:** <count, or not run>
**Firefox failures:** <count and paths>
**Other failures:** <count and the first useful lines>
**Logs:** <paths or the useful excerpt>
**Boot:** <available | failed | unavailable for this Ruby>
```

Answer the `runtime-check` gate `y` only after that file exists, including when boot was unavailable or failed.

### 3. Classification

Skill `classify-legacy-findings`. Template [`.ai/templates/legacy-change-classification.md`](../../.ai/templates/legacy-change-classification.md). Output, inside the copy: `docs/architecture/change-classification-<app>.md`.

Each finding gets one `change_type`:

| Token | Meaning |
|-------|---------|
| `update` | Rails, Ruby, gems, compatibility, support |
| `optimization` | Performance, slow queries, duplication, heavy processes, missing tests, without a version change |
| `security` | Vulnerability, authorization, unsafe default, secrets |
| `bugfix` | Behavior that is already wrong |
| `debt` | Cleanup that is not an update and not an optimization |

`optimization` and `update` stay in different sections. A version bump is not an optimization. A slow query fixed on the current version is not an update.

This step is not incident triage (`production-incident` phase `triage`) and not day-to-day defect triage (`.ai/skills/bug-triage/SKILL.md`). The file under `archive/game-studio-original/` stays untouched. Those lend the shape of the table (one row, a closed label, a duplicate flag). They do not lend severity or sprints. `tech-debt-analysis` still categorizes the debt register. Cite that register as evidence. Do not copy its category names into `change_type`.

### 4. Modernization plan

Leave it in **Draft**. Template [`.ai/templates/modernization-plan.md`](../../.ai/templates/modernization-plan.md). Output: `docs/architecture/modernization-plan-<app>.md` in the assessed tree.

The CLI runs `create-architecture-plan` for this phase. That skill does not load the modernization template on its own. Tell the session to follow the template. Copy Findings by change type into the five sections. The Rails upgrade path gets `update` rows only.

On the CLI this is the same skill `legacy-onboarding` uses for its `modernization-plan` phase. Running that phase by itself is:

```bash
rorcc workflow legacy-onboarding --only modernization-plan
```

Do that only after steps 0–3 exist. `--only` will not redo the review.

### 5. Plan approval

The person reads the modernization plan and sets **Status** to Approved, changes requested, or rejected.

Approving does not change the app and does not create issues. It only lets the execution plan leave draft later, outside the "still a draft" rule.

The CLI gate is `Plan approved before any behavior change`. The runner stops on `n` and will not reach the execution plan. Use `n` when the review is not finished. Use `y` when the Status line already records the decision. That includes a decision to keep Draft or to reject: the execution plan is still written, and it stays a draft. Do not answer `y` before the person has seen the plan.

### 6. Execution plan

Skill `create-execution-plan`. Output: `docs/plans/execution-plan-<app>.md`.

How to read it, and how a person later copies it into a tracker: [legacy-execution-plan.md](legacy-execution-plan.md). This workflow does not do that copy.

When the classification exists, every epic and story has `change_type`, and an epic does not mix `optimization` with `update`. When it does not, omit the key. `schema_version` stays `1` either way, so an older execution plan without the key is still valid.

If Status is not Approved, the execution plan is a draft, `approval` is `not_approved`, and the file contains:

```text
This execution plan is a draft derived from an unapproved modernization plan. It is not an approved backlog.
```

The execution-plan gate accepts the file. It does not approve behavior changes. A draft source cannot become an approved execution plan.

---

## Paste this to an assistant

```text
Follow .ai/workflows/legacy-assessment.yaml for the legacy app copy at <copy-path>.
Before reading the app, ask me for scope and access, and wait for my confirmation.
Run legacy-onboarding phases discovery, inventory, risk-assessment, and reverse-documentation.
Then, on the copy, run lib/rorcc/docker-legacy/legacy-up.sh
(setup, server, test, stop) following docs/runbooks/legacy-app-docker.md and write the runtime report.
If there is no image for this Ruby, or boot fails, do not change the code. Record it and continue.
Keep Firefox failures separate. Ruby 2.6 keeps the 2.7 image. Record the warning.
Classify each finding as update, optimization, security, bugfix, or debt.
Keep optimization separate from update.
Write the modernization plan as Draft and stop so I can approve it.
Then write the execution plan. If I do not approve the modernization plan, that execution plan stays a draft.
Do not change application behavior and do not create tracker issues.
```

---

## Verify it worked

- [ ] Nothing in the original app repo changed. Docker artifacts, if any, are on the copy.
- [ ] `docs/architecture/runtime-check-<app>.md` and `docs/architecture/change-classification-<app>.md` are inside the copy.
- [ ] The modernization plan Status is Draft until the person changes it.
- [ ] Optimization findings are not listed as Rails upgrade steps.
- [ ] The execution plan has no tracker ids created by this pass.
- [ ] An unapproved modernization plan produced a draft execution plan with the sentence in step 6.

## Troubleshooting

| Symptom | What to do |
|---------|------------|
| `selected: none` on review or runtime-check | Expected. Do the step yourself, then answer the gate. |
| `--auto` continues past review without docs | The gate was answered `y` too early. Answer `y` only after the four phases have finished. |
| `workflow invalid` | A skill or agent name in the YAML does not exist. Fix the YAML before a model runs. |
| Script says the Ruby has no template | Record unavailable boot. Continue. Do not pass a different `--ruby` to force it. |
| Tests fail only in `spec/features` looking for Firefox | Count them in **Firefox failures**. Do not file them as application bugs. |
| Gate `n` on plan approval | The run stops before the execution plan. Finish the review, record Status, and resume. Answer `y` once Status is written, even when Status stays Draft. |
| `rorcc workflow resume latest` | Continues a stopped run. It does not repeat a phase already passed. |

## Related

- Workflow index: [run-workflows.md](run-workflows.md)
- Docker runbook: [../runbooks/legacy-app-docker.md](../runbooks/legacy-app-docker.md)
- Execution plan mapping: [legacy-execution-plan.md](legacy-execution-plan.md)

---

## Versión en español

# Revisar una app Rails heredada sin cambiarla

**Audiencia:** Quien quiere una sola pasada sobre una app Rails heredada: entenderla, intentar levantarla en una copia, clasificar los hallazgos y dejar dos planes.
**Resultado:** `docs/architecture/modernization-plan-<app>.md` en Draft y después `docs/plans/execution-plan-<app>.md`. La app se comporta igual que antes.

El archivo es [`.ai/workflows/legacy-assessment.yaml`](../../.ai/workflows/legacy-assessment.yaml). Apunta a `legacy-onboarding` y a `legacy-execution-plan`. No los reemplaza.

## Antes

Hace falta un directorio con `.ai/`, una **copia** de la app y, para el arranque, Docker Engine y Docker Compose v2. No uses datos de producción ni secretos reales, salvo que la persona lo autorice en el paso 0. Este flujo no crea incidencias en ningún tracker.

```bash
rorcc workflow legacy-assessment --plan
```

En este kit el preview es **3 declaradas / 3 seleccionadas**. Las habilidades son `classify-legacy-findings`, `create-architecture-plan` y `create-execution-plan`. Cuatro fases salen `selected: none`.

## Qué no hace el CLI

`rorcc workflow` ejecuta una habilidad o, si la fase no tiene habilidad, un agente. No puede llamar a otro workflow ni ejecutar un script. Una fase sin habilidad y sin agente queda aprobada en cuanto se responde su gate, si lo tiene.

El CLI no llama a `legacy-onboarding` ni a `legacy-execution-plan`, no corre `legacy-up.sh` y no hace la copia. Lo hace la persona o la IA que sigue el flujo. `--auto` no salta los gates. Los gates de `review` y `runtime-check` existen para que `--auto` se detenga en los pasos que el runner no puede hacer.

## Pasos

### 0. Alcance y acceso

Antes de leer la app, confirma la app, la copia, si el alcance es toda la app o un módulo, que se autoriza la lectura y Docker sobre esa copia, y que no hay datos de producción ni secretos reales. La copia la hace la persona, o la IA solo si esta confirmación lo autoriza. La pasada no cambia el comportamiento. En el CLI, `y` es esa confirmación. `n` detiene la corrida.

### 1. Revisión

```bash
rorcc workflow legacy-onboarding --only discovery,inventory,risk-assessment,reverse-documentation
```

No edites `legacy-onboarding.yaml`. `--only` trata el resto de fases de ese flujo como hechas. `risk-assessment` sigue usando `tech-debt-analysis` y `ponytail-audit`. El gate de `discovery` repite el alcance: responde `y` solo porque el paso 0 ya se confirmó. Responde `y` al gate de `review` solo cuando esas cuatro fases terminaron.

### 2. Arranque

Sobre la copia, según [legacy-app-docker.md](../runbooks/legacy-app-docker.md):

```bash
lib/rorcc/docker-legacy/legacy-up.sh <copia> setup
lib/rorcc/docker-legacy/legacy-up.sh <copia> server
lib/rorcc/docker-legacy/legacy-up.sh <copia> test
lib/rorcc/docker-legacy/legacy-up.sh <copia> stop
```

`stop` conserva la base y las gemas. No uses `destroy` sin permiso. No pases `--ruby` si la detección funciona. Ruby 2.6 usa la imagen 2.7 y hay que registrar el aviso `AVISO: la app pide Ruby 2.6; se usa la imagen 2.7 (no hay plantilla 2.6).` Si la versión no tiene plantilla (por ejemplo 2.3, 3.0 o 3.1), registra "arranque no disponible para esta versión de Ruby" y sigue. No fuerces otra imagen.

Si `setup`, `server` o `test` fallan, guarda los logs (`logs`) y luego `stop`. No cambies el código para que arranque. Las fallas de `spec/features` solo por falta de Firefox son límite del entorno, no defectos de la app. En Fat Free CRM 0.18.0 fueron 34 de 1699. El resto sí son hallazgos.

Escribe `docs/architecture/runtime-check-<app>.md` dentro de la copia, con la versión de Ruby detectada, la imagen, el aviso 2.6 si salió, la base de datos, el resultado de `setup`, las migraciones, la respuesta del servidor, el total de pruebas, las fallas por Firefox, las otras fallas y los logs. Responde `y` al gate cuando ese archivo exista, también si el arranque falló o no estaba disponible.

### 3. Clasificación

La habilidad `classify-legacy-findings` escribe `docs/architecture/change-classification-<app>.md` dentro de la copia. Cada hallazgo tiene un solo tipo: `update`, `optimization`, `security`, `bugfix` o `debt`. Optimización y actualización van en secciones distintas. Una subida de versión no es una optimización. Una consulta lenta que se resuelve en la versión actual no es una actualización.

No es el triage de `production-incident` ni el triage de defectos cotidianos (`.ai/skills/bug-triage/SKILL.md`). El archivo bajo `archive/game-studio-original/` no se toca. Esos aportan la forma de la tabla. `tech-debt-analysis` sigue categorizando el registro de deuda. Cítalo como evidencia. No copies sus categorías como `change_type`.

### 4. Plan de modernización

Queda en **Draft**. Usa [`.ai/templates/modernization-plan.md`](../../.ai/templates/modernization-plan.md). El CLI corre `create-architecture-plan` y no carga esa plantilla solo. Pide que se siga la plantilla. Las cinco secciones de tipo de cambio se copian de la clasificación. La ruta de actualización de Rails solo lleva filas `update`.

### 5. Aprobación del plan

La persona lee el plan y deja **Status** en Approved, con cambios pedidos, o rechazado. Aprobar no cambia la app ni crea incidencias. El CLI se detiene con `n` y no llega al plan de ejecución. `n` significa que la revisión no terminó. `y` significa que la decisión ya está en Status. También se responde `y` si la decisión es dejarlo en Draft o rechazarlo, para que el plan de ejecución se escriba igual y siga en borrador. No respondas `y` antes de que la persona haya visto el plan.

### 6. Plan de ejecución

`create-execution-plan` escribe `docs/plans/execution-plan-<app>.md`. Cómo copiarlo a un tracker, a mano y fuera de este flujo: [legacy-execution-plan.md](legacy-execution-plan.md).

Si hubo clasificación, cada épica e historia lleva `change_type`, y una épica no mezcla `optimization` con `update`. Si no hubo clasificación, se omite la clave. `schema_version` sigue en `1`.

Si el plan de modernización no está Approved, el de ejecución queda en borrador e incluye esta frase:

```text
This execution plan is a draft derived from an unapproved modernization plan. It is not an approved backlog.
```

## Instrucción para pegar

```text
Sigue .ai/workflows/legacy-assessment.yaml para la app legacy en <ruta-copia>.
Antes de leer la app, pregúntame el alcance y el acceso, y espera mi confirmación.
Ejecuta legacy-onboarding en las fases discovery, inventory, risk-assessment y reverse-documentation.
Luego, sobre la copia, levanta la app con lib/rorcc/docker-legacy/legacy-up.sh
(setup, server, test, stop) siguiendo docs/runbooks/legacy-app-docker.md y registra el resultado.
Si no hay imagen para la versión de Ruby, o si el arranque falla, no cambies el código: regístralo y continúa.
Separa las fallas por falta de Firefox. Ruby 2.6 sigue con la imagen 2.7 y el aviso se registra.
Clasifica cada hallazgo como update, optimization, security, bugfix o debt.
Mantén la optimización separada de la actualización.
Genera el plan de modernización en Draft y detente para que yo lo apruebe.
Después genera el plan de ejecución. Si no apruebo el plan de modernización, el de ejecución queda en borrador.
No cambies el comportamiento de la app y no crees tareas en ninguna herramienta.
```

## Comprobar

- [ ] El repositorio original de la app no cambió.
- [ ] El informe de arranque y la clasificación están dentro de la copia.
- [ ] El plan de modernización sigue en Draft hasta que la persona lo cambie.
- [ ] Las optimizaciones no aparecen como pasos de actualización de Rails.
- [ ] No se crearon incidencias en un tracker.

| Síntoma | Qué hacer |
|---------|-----------|
| `selected: none` en review o runtime-check | Esperado. Haz el paso y luego responde el gate. |
| El script dice que esa versión de Ruby no tiene plantilla | Registra el arranque como no disponible y sigue. |
| Fallas solo de Firefox en `spec/features` | Van en fallas por Firefox, no como defectos de la app. |
| `n` en la aprobación del plan | La corrida se detiene. Termina la revisión, anota Status y reanuda. `y` cuando Status ya está escrito, aunque siga en Draft. |
