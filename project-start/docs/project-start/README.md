# project-start

A portable bootstrap kit that takes an empty project folder to a fully governed ICM workspace in one flow. Run `/project-start`, get interviewed about what you are building, review the generated specs, and end with a `CLAUDE.md` that already carries a maintenance protocol, a stance block, an anti-AI writing block, and model-tiering rules, with auto-sync hooks active from the first session.

Interpretable Context Methodology is described in Van Clief and McDermott, *Interpretable Context Methodology: Folder Structure as Agent Architecture*, arXiv:2603.16021. This pattern is an independent implementation; `github.com/RinDig/icm-architect` (MIT licence) is the method author's own reference implementation, credited in `PATTERN.md` for what this pattern adopted from it.

---

## What it does

1. **Stage A -- adversarial discovery interview.** The `project-scoping` skill interviews you about your project: what you are building, who it is for, what success looks like, what to avoid, whether you are working in English or another variant. Vague answers are challenged. Nothing is assumed silently.

2. **Stage B -- spec authoring.** One spec document per deliverable. Each spec has five sections: goal, scope, success criteria, deliverables, non-goals. A multi-deliverable brief (e.g. brand + website + video) produces three distinct specs.

3. **Stage C -- workspace scaffold.** The `icm-architect` skill proposes a layer model (3-layer or 5-layer) and an archetype, derives workspace and stage names from your answers, and writes all structural files. An `inputs/` folder is always created and routed.

4. **Stage D -- governance injection.** The root `CLAUDE.md` receives four governed blocks in order: maintenance protocol, stance block, anti-AI writing block, model-tiering block. Auto-sync hooks are activated.

---

## When to use

Use `/project-start` when:
- You are starting a new project of any kind in an empty or near-empty folder.
- No `CLAUDE.md` or workspace structure exists yet.
- You want specs authored and governance baked in from the first session.

Do not use `/project-start` when:
- You are migrating an existing populated folder. Use `icm-init`'s `/icm-migrate` instead.
- You already have agreed specs and only need the workspace scaffold. Use `/icm-init` directly.
- The workspace already exists and you want a drift audit. Use `/icm-sync`.

---

## Supersedes `icm-init` for new projects

`project-start` is the recommended path for new projects. It wraps `icm-architect` (from `icm-init`) and adds the interview, spec authoring, and governance injection that `icm-init` does not do. `icm-init` stays released for migration of existing folders and for situations where specs are already agreed.

---

## Installation

There are two routes. Pick one and never both: using both registers the drift hook twice, and every check then runs twice per edit.

**Plugin.** Install and enable a plugin that bundles this kit. Its commands are namespaced (`/<plugin-name>:project-start`, `/<plugin-name>:icm-sync`), and the plugin registers the drift hook itself, so nothing is copied into your project. Choose the model ladder first (see "Before the first run" below), then run `/<plugin-name>:project-start` in a new Claude Code session.

**Kit copy.**
1. Copy the contents of `bootstrap-kit/` into the root of your empty project folder.
2. See `bootstrap-kit/INSTALL.md` for the exact steps and a verification checklist.
3. Run `/project-start` in a new Claude Code session.

**Before the first run, on either route: choose the model ladder.** Nothing in the run asks you to, so do it now. The kit ships with its fable model ladder active. If `fable` is not available to your account, switch one line in the `icm-architect` skill's `models.config.md` to the standard ladder first, or every task routed to the top tier will fail. If `fable` is available, read that file's notes on cost and data-retention terms before leaving it active. On a plugin install, two more things apply. The file sits inside the plugin and a machine can hold more than one copy of it, so find the copy in use: ask the session to load the `<plugin-name>:icm-architect` skill, to run none of its modes, and to report the line it is given that begins `Base directory for this skill:`. The file is in that folder. And the switch does not last: each plugin update puts the fable ladder back, with no error and no message, so check the `Active ladder:` line after every update. `PATTERN.md`, "Adapting to a new workspace", Step 2, has the detail.

---

## Bundle contents

```
bootstrap-kit/
  commands/
    project-start.md    Thin wrapper: loads project-scoping (A+B), then icm-architect (C+D).
    icm-sync.md         Full workspace drift audit; the manual fallback after hooks.
  skills/
    project-scoping/    Stage A adversarial interview + Stage B spec authoring.
    icm-architect/      Stage C scaffold + Stage D governance injection + sync mode.
  hooks/
    icm-drift-check.sh  PostToolUse hook: four structural drift checks, scoped to workspaces
                        with a positive ICM marker and attributed to the write that triggered
                        it, emits fix directives. Never carries a prose or AI-tell rule.
    settings.json       Wires the hook to Write|Edit tool events.
  INSTALL.md            Copy instructions and verification checklist.
```

---

## Folder naming

Generated workspaces use an underscore prefix for folders that are about the workspace rather than of the work: `_config/`, `_shared/`, and (where the archetype calls for it) `_templates/`. `references/`, `inputs/`, `specs/`, and `setup/` stay unprefixed on purpose; see `PATTERN.md`'s adaptation guide and `bootstrap-kit/skills/icm-architect/references/naming-conventions.md` for the full rule and the per-folder reasoning.

If you have a workspace generated by an earlier version, it will still have `shared/` and `archive/` instead of `_shared/` and `_archive/`. The drift hook recognises both spellings for `archive`/`_archive` for this version, so an existing workspace is not newly flagged; nothing renames it automatically. See `PATTERN.md`'s "Folder naming migration for existing workspaces" if you want to bring it up to date.

---

## Pattern documentation

- `PATTERN.md` -- roles, coordination, worked example reference, adaptation guide, known limitations.
- `WORKFLOW.md` -- stage-by-stage walkthrough, hook behaviour, `/icm-sync` fallback, common mistakes.
- `CHANGELOG.md` -- version history.
- `example/` -- a complete walkthrough of a mixed brand, web, and launch-video project.
