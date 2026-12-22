# ChatGPT Integration

> **Depth:** starter (instructions + upload list). For full recipes and workflows use
> [cursor.md](cursor.md), [claude-code.md](claude-code.md), or [../how-to/run-workflows.md](../how-to/run-workflows.md).

## Custom GPT / Project Instructions

A ChatGPT Project does not load `.codex-plugin/plugin.json`. Use the instructions
below and upload the files in the next section. Codex personal skills
(`~/.agents/skills/`) and the native Codex manifest are in
[../how-to/install-plugins.md](../how-to/install-plugins.md#openai-codex). The
ChatGPT desktop app can install that plugin when it loads Codex plugins.

Add to your Custom GPT or ChatGPT Project instructions:

```
You follow RoR Command Center conventions.

Single source of truth: .ai/ directory in the repository.
Collaboration protocol: Question → Options → Decision → Draft → Approval.
Never write files without user approval.

Standards:
- Rails: conventions over configuration, thin controllers
- Security: server-side validation and authorization
- AWS: IaC, least-privilege IAM

When asked to perform a task, ask which skill from .ai/skills/ applies.
```

## Upload Key Files

Upload these to the project knowledge base:

- `.ai/README.md`
- `.ai/standards/collaboration.md`
- `.ai/standards/development.md`
- `.ai/workflows/new-feature.yaml`
- Relevant agent YAML and skill for your current task

## Invoking Workflows

```
Using the new-feature workflow, help me go from idea to user stories for [feature].
Reference .ai/skills/create-feature-spec and create-user-stories.
```
