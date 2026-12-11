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

## Choosing the model ladder

Nothing has to be chosen before the first run. The kit's default is its fable model ladder, and Stage D's summary names the ladder in force for your workspace and how to change it.

After the run, the choice lives in your project, not in the plugin: one line in the generated root `CLAUDE.md`, inside `## Model tiering`, reads `**Model ladder for this workspace: kit default**`. If `fable` is not available to your account, replace `kit default` with `standard`, or every task routed to the top tier will fail. That is an ordinary edit to a file in your project, and it survives plugin updates.

`kit default` means the `Active ladder:` line in the `icm-architect` skill's `models.config.md`, inside the plugin. Each plugin update puts the fable ladder back there, so set the ladder on the workspace line rather than in the plugin's file. If you do change the plugin's file, Claude Code may ask your permission (approve it) or block the edit, in which case make the one-word change yourself at the path the session gives you. The permission prompt itself was not observed in testing. `docs/project-start/README.md` has the detail.

Shared projects: if you have this plugin and teammates rely on a kit copy of the drift hook in a repository shared through Git, the duplicate-hook test now asks first whether the project is shared, and in that case removes nothing committed. Instead it has you turn the plugin off for that project on your machine only. See `docs/project-start/CHANGELOG.md`.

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
