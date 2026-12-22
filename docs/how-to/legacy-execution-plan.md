> Language: English | [Español](#versión-en-español)

# Turn a modernization plan into an execution plan

**Audience:** Someone who already has a modernization plan from `legacy-onboarding` and wants epics, stories, estimates, dependencies, and an iteration order without picking a tracker.
**Outcome:** One Markdown file. It does not create issues in Jira, Pivotal Tracker, Asana, or any other tool.

## When to run it

Run it after `docs/architecture/modernization-plan-<app>.md` exists. It is optional. `legacy-onboarding` still ends at the modernization plan, and its phases are unchanged.

The skill is `create-execution-plan`. The workflow is a single phase around that skill:

```bash
rorcc workflow legacy-execution-plan --plan
rorcc skill create-execution-plan
rorcc workflow legacy-execution-plan
```

`--plan` prints the selected skill and does not call a model. In this kit that preview is **1 declared / 1 selected**.

Cursor or Claude, from the project that holds the modernization plan:

```
Follow .ai/skills/create-execution-plan/SKILL.md
for docs/architecture/modernization-plan-<app>.md.
Write docs/plans/execution-plan-<app>.md only.
Do not create tracker issues.
```

A worked sample, produced from a Fat Free CRM plan that is still a draft, is [examples/legacy-execution-plan/execution-plan-fat-free-crm.md](../../examples/legacy-execution-plan/execution-plan-fat-free-crm.md). That file is not a plan for this kit.

## What the file contains

`docs/plans/execution-plan-<slug>.md` has two views of one plan:

- Headings for goals, non-goals, epics, iterations, stories, order, and open questions.
- One `yaml` fence with the same ids. Copy that fence when you need fields. If the prose and the YAML disagree, fix the file before importing. They are supposed to match.

Story text uses the same shape as `create-user-stories` (role, want, benefit, acceptance criteria, id, dependencies, source). This skill does not write `docs/stories/US-NNN.md`. That output stays on the new-feature path.

Estimates are relative points: 1, 2, 3, 5, or 8. They are not hours, not a commitment, and not a vendor's story points. An iteration is a suggested grouping. A team may schedule it as a sprint. The plan does not create the sprint.

## Change type

When the modernization plan has a Findings by change type section, every epic and every story copies `change_type`: `update`, `optimization`, `security`, `bugfix`, or `debt`. One epic has one type. `optimization` and `update` do not share an epic.

When that section is absent, omit `change_type`. `schema_version` stays `1` either way. An execution plan written before this field existed is still valid.

In a tracker, put the token in a label or a custom field. Do not rename `optimization` to `update` while copying.

## Draft source

The skill reads the first `Status:` line of the modernization plan.

The source counts as approved only when that line contains `Approved` and does not contain `Draft`, `pending`, or `Review`. Anything else, including a missing line, is unapproved.

An unapproved source forces every one of these:

- The execution plan status is `draft`.
- `approval` is `not_approved`.
- The file contains this sentence: "This execution plan is a draft derived from an unapproved modernization plan. It is not an approved backlog."

Saving the file does not accept it. A person accepts the execution plan only after the modernization plan is approved. Until then, do not start the behavior-changing stories.

## Map the file into a tracker

Do this yourself, in whichever tracker you use. The kit does not connect to one.

1. Read `status`. If it is `draft`, create the items in a holding area (icebox, backlog not on a board, or the tracker's draft state) and label them `draft`.
2. Create one parent item per epic. Keep `EPIC-NN` in the title.
3. Create one child item per story. Title it `US-NNN: …`. Put the narrative, the acceptance criteria, and the source refs in the body.
4. Put `estimate` in the tracker's numeric estimate field. If the tracker has no such field, leave the number in the description. Do not turn points into hours.
5. For each id in `depends_on`, add a blocking link: the predecessor blocks the story. Then rank the board with `execution_order`.
6. Create one timebox, milestone, or section per iteration. If that iteration's scheduling note names several timeboxes, create that many, in the order the note gives. Do not drop a 13-point or 26-point iteration into one sprint.
7. Create one open item per open question, and leave the stories in `blocks` unscheduled until the question is answered.
8. Skip a blocked story and continue with the next story in `execution_order` that is not blocked.

| Plan field | Jira | Pivotal Tracker | Asana | Any other tracker |
|------------|------|-----------------|-------|-------------------|
| Epic | Epic | Epic | Section, or a parent task | Parent work item |
| Story | Story under that epic | Story under that epic | Task under the parent | Child work item |
| `estimate` | Story points | Estimate | Number custom field, or the description | Numeric estimate |
| `depends_on` | "is blocked by" | Blocker | Dependency | Predecessor link |
| `execution_order` | Rank | Priority order | Section order | Backlog order |
| Iteration | Sprint only when the scheduling note fits one sprint; otherwise a version or several sprints | Iteration, split the same way | Milestone or section | Timebox |
| Acceptance criteria | Description | Description | Description | Body |
| Open question | Task or checklist item on the epic | Chore | Task | Open item that blocks the listed stories |
| `status: draft` | Label `draft`, off the active sprint | Label `draft`, icebox | Tag `draft`, no due date | Holding area, not a committed board |
| `change_type` | Label or custom field | Label | Tag or custom field | Label. Leave it off when the plan has no change type. |

Stories marked `inferred: true` came from a risk the strangler table did not sequence. Confirm them when the modernization plan is approved. Drop them if the approved plan says to leave that behavior as it is.

---

## Versión en español

# Convertir un plan de modernización en un plan de ejecución

**Audiencia:** Quien ya tiene un plan de modernización de `legacy-onboarding` y necesita épicas, historias, estimados, dependencias y un orden de iteraciones, sin elegir una herramienta.
**Resultado:** Un archivo Markdown. No crea incidencias en Jira, Pivotal Tracker, Asana ni en ninguna otra herramienta.

## Cuándo ejecutarlo

Después de que exista `docs/architecture/modernization-plan-<app>.md`. Es opcional. `legacy-onboarding` sigue terminando en el plan de modernización, y sus fases no cambian.

```bash
rorcc workflow legacy-execution-plan --plan
rorcc skill create-execution-plan
rorcc workflow legacy-execution-plan
```

`--plan` no llama a un modelo. En este kit el preview es **1 declarada / 1 seleccionada**.

En Cursor o Claude, desde el proyecto que tiene el plan:

```
Sigue .ai/skills/create-execution-plan/SKILL.md
para docs/architecture/modernization-plan-<app>.md.
Escribe solo docs/plans/execution-plan-<app>.md.
No crees incidencias en un tracker.
```

El ejemplo generado desde el plan en borrador de Fat Free CRM está en [examples/legacy-execution-plan/execution-plan-fat-free-crm.md](../../examples/legacy-execution-plan/execution-plan-fat-free-crm.md). No es un plan de este kit.

## Qué contiene el archivo

`docs/plans/execution-plan-<slug>.md` tiene el plan en secciones y el mismo plan en un bloque `yaml`. Si el texto y el YAML no coinciden, corrige el archivo antes de copiarlo.

Las historias usan la forma de `create-user-stories` (rol, quiero, para, criterios, id, dependencias, origen). Este skill no escribe `docs/stories/US-NNN.md`.

Los puntos son 1, 2, 3, 5 u 8. No son horas ni un compromiso. Una iteración es un agrupamiento sugerido. El equipo puede agendarla como sprint. El plan no crea el sprint.

## Tipo de cambio

Si el plan de modernización tiene Findings by change type, cada épica y cada historia copian `change_type`: `update`, `optimization`, `security`, `bugfix` o `debt`. Una épica tiene un solo tipo. `optimization` y `update` no comparten épica.

Si esa sección no existe, se omite `change_type`. `schema_version` sigue en `1`. Un plan de ejecución anterior a este campo sigue siendo válido.

En el tracker, el token va en una etiqueta o en un campo propio. No renombres `optimization` a `update` al copiar.

## Si el plan de origen sigue en borrador

El origen está aprobado solo si la primera línea `Status:` contiene `Approved` y no contiene `Draft`, `pending` ni `Review`. Si no, el plan de ejecución queda en `draft`, con `approval: not_approved`, y debe incluir esta frase:

"This execution plan is a draft derived from an unapproved modernization plan. It is not an approved backlog."

Guardar el archivo no lo acepta. Una persona acepta el plan de ejecución solo después de que el plan de modernización esté aprobado. Hasta entonces no empieces las historias que cambian comportamiento.

## Copiarlo a un tracker

Hazlo a mano, en el tracker que uses.

1. Si `status` es `draft`, crea los ítems en un área de espera y etiquétalos `draft`.
2. Un ítem padre por épica, con `EPIC-NN` en el título.
3. Un ítem hijo por historia, titulado `US-NNN: …`, con la narrativa, los criterios y la fuente en el cuerpo.
4. Pon `estimate` en el campo numérico. Si no hay campo, deja el número en la descripción. No conviertas los puntos en horas.
5. Por cada id en `depends_on`, crea un enlace de bloqueo: el predecesor bloquea la historia. Después ordena el tablero con `execution_order`.
6. Un timebox, hito o sección por iteración. Si la nota de agenda pide varios timeboxes, crea esa cantidad, en ese orden. No metas una iteración de 13 o 26 puntos en un solo sprint.
7. Un ítem abierto por cada pregunta abierta. Las historias en `blocks` no se agendan hasta responder la pregunta.
8. Si una historia sigue bloqueada, sáltala y sigue con la siguiente de `execution_order` que no esté bloqueada.

| Campo del plan | Jira | Pivotal Tracker | Asana | Cualquier otro tracker |
|----------------|------|-----------------|-------|------------------------|
| Épica | Epic | Epic | Sección, o tarea padre | Ítem padre |
| Historia | Story bajo esa épica | Story bajo esa épica | Tarea bajo el padre | Ítem hijo |
| `estimate` | Story points | Estimate | Campo numérico, o la descripción | Estimado numérico |
| `depends_on` | "is blocked by" | Blocker | Dependencia | Enlace de predecesor |
| `execution_order` | Rank | Orden de prioridad | Orden de la sección | Orden del backlog |
| Iteración | Sprint solo si la nota cabe en un sprint; si no, una versión o varios sprints | Iteration, partida igual | Hito o sección | Timebox |
| Criterios de aceptación | Descripción | Descripción | Descripción | Cuerpo |
| Pregunta abierta | Tarea o checklist en la épica | Chore | Tarea | Ítem abierto que bloquea las historias listadas |
| `status: draft` | Etiqueta `draft`, fuera del sprint activo | Etiqueta `draft`, icebox | Etiqueta `draft`, sin fecha | Área de espera, no un tablero comprometido |
| `change_type` | Etiqueta o campo propio | Etiqueta | Etiqueta o campo propio | Etiqueta. Omítela si el plan no trae tipo de cambio. |

Las historias con `inferred: true` salen de un riesgo que la tabla strangler no ordenó. Confírmalas cuando el plan de modernización se apruebe. Quítalas si el plan aprobado dice dejar ese comportamiento como está.
