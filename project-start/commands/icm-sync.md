---
description: Audit an existing ICM workspace for drift: stale routing, dead links, naming violations, empty outputs, missing CONTEXT.md files, stale Inputs tables, archived files in active folders, and unpropagated Layer 3 changes. Reports findings by severity and offers discrete fixes you confirm before applying.
---

Load the `icm-architect` skill and run it in **sync mode**. A plugin install provides the skill as `<plugin-name>:icm-architect`; a kit copy provides it at `.claude/skills/icm-architect/SKILL.md`.

The skill will handle everything: confirming this is an ICM workspace, reading the workspace, running all eight drift checks, reporting findings, and applying confirmed fixes. Do not begin any of those steps before loading the skill.

If neither route provides the skill, say: "The icm-architect skill is not installed. If you installed project-start as a plugin, update or reinstall the plugin, reload plugins, and run this command again. If you copied the kit, copy its `skills/icm-architect/` folder to `.claude/skills/icm-architect/` and run `/icm-sync` again."
