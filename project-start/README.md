# project-start

A Claude Code plugin packaging of the `project-start` pattern: a bootstrap kit that takes an empty project folder to a fully governed ICM workspace in one flow, via an adversarial discovery interview, spec authoring, workspace scaffolding, and governance injection.

Full pattern documentation (what it does, when to use it, the worked example) lives in `docs/project-start/`. This file covers installing and running it as a plugin specifically.

## Install

```
/plugin marketplace add ant-augment/project-start-kit
/plugin install project-start@forge-studio
/reload-plugins
```

Or point Claude Code at this plugin directory directly if you cloned the repo locally instead.

## Before the first run: choose the model ladder

Nothing in the run asks you to do this, so do it now. The kit ships with its fable model ladder active. If `fable` is not available to your account, switch one line in the `icm-architect` skill's `models.config.md` to the standard ladder first, or every task routed to the top tier will fail. If `fable` is available, read that file's notes on cost and data-retention terms before leaving it active.

To find the file, ask the session to load the `project-start:icm-architect` skill, to run none of its modes, and to report the line it is given that begins `Base directory for this skill:`. The file is `models.config.md` in that folder. A machine can hold more than one copy of it, and only that one is in use.

The switch does not last. Each plugin update puts the fable ladder back, with no error and no message, so check the `Active ladder:` line after every update. `docs/project-start/README.md` has the detail.

Claude Code protects files inside a plugin. When the session goes to change the file it may ask for your permission: approve it. If it says the edit was blocked instead, make the one-word change yourself in the file at the path the session gave you.

Known in this version: Claude Code keeps more than one copy of the models file, and a new session may read a copy other than the one you switched. After switching, ask a new session which ladder is active and the full path of the file it read, and compare that path with the one you changed.

## Running it

Once installed, commands are namespaced by plugin name. The commands documented throughout `docs/project-start/` as `/project-start` and `/icm-sync` are invoked as:

```
/project-start:project-start
/project-start:icm-sync
```

Everywhere the bundled docs and skills say `/project-start` or `/icm-sync`, read it as the namespaced form above. Note the plugin name (`project-start`) and the repo name (`project-start-kit`) differ; the marketplace add command uses the repo name, everything else uses the plugin name.

## What's inside

```
commands/project-start.md   Thin wrapper: loads project-scoping (Stage A+B), then icm-architect (Stage C+D).
commands/icm-sync.md        Full workspace drift audit; the manual fallback after hooks.
skills/project-scoping/     Stage A adversarial interview + Stage B spec authoring.
skills/icm-architect/       Stage C scaffold + Stage D governance injection + sync mode.
hooks/project-start/        PostToolUse drift-check hook, wired via hooks/hooks.json.
docs/project-start/         Full pattern documentation, worked example, changelog.
```

The drift-check hook fires automatically on every `Write`/`Edit` once this plugin is installed and active; you do not need to run anything to enable it.
