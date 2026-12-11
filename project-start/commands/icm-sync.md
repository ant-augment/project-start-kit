---
description: Audit an existing ICM workspace for drift: stale routing, dead links, naming violations, empty outputs, missing CONTEXT.md files, stale Inputs tables, archived files in active folders, and unpropagated Layer 3 changes. Reports findings by severity and offers discrete fixes you confirm before applying.
---

Load the `icm-architect` skill and run it in **sync mode**. The skill to load is the one that came with this command: under a plugin, the one listed under the same plugin name this command was run under (`<plugin-name>:icm-architect`); in a kit copy, this project's own `.claude/skills/icm-architect/SKILL.md`. A skill of the same name from any other plugin or kit is a different skill, not a substitute.

The skill will handle everything: confirming this is an ICM workspace, reading the workspace, running all eight drift checks, reporting findings, and applying confirmed fixes. Do not begin any of those steps before loading the skill.

If neither route provides the skill, say: "The icm-architect skill is not installed. If you installed project-start as a plugin, update or reinstall the plugin, reload plugins, and run this command again. If you copied the kit, copy its `skills/icm-architect/` folder to `.claude/skills/icm-architect/` and run `/icm-sync` again."
