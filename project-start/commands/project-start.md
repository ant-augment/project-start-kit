---
description: Start a new project from scratch: run an adversarial discovery interview, author specs, scaffold a governed ICM workspace, and activate auto-sync hooks. Run this in an empty or near-empty project folder before any CLAUDE.md exists. May decline to scaffold, at Stage A before the interview or at Stage C before the question protocol, if the work described is a one-off or fits in a saved prompt or a single skill.
allowed-tools: Read, Write, Edit, Glob
---

Load the `project-scoping` skill and run Stages A and B (interview, then spec authoring). After Stage B is confirmed, load the `icm-architect` skill and run Stages C and D (scaffold, then governance injection). Both skills ship with this command: a plugin install provides them as `<plugin-name>:project-scoping` and `<plugin-name>:icm-architect`, and a kit copy provides them at `.claude/skills/project-scoping/SKILL.md` and `.claude/skills/icm-architect/SKILL.md`. The skills handle everything; do not begin any step before loading them.

Stage A opens with its own light exit ramp check, before the interview begins. If the opening request is a clear one-off, `project-scoping` will say so there and stop, before any interview topic runs. Stage C carries the fuller backstop version of the same check, using the same decline criteria plus whatever transcript and architecture brief exist by then, for any request Stage A's lighter check was not sure enough about to decline on the spot. Either point declining is a correct outcome, not an error.

If neither route provides the skills, say: "The project-start skills are not installed. If you installed project-start as a plugin, update or reinstall the plugin, reload plugins, and run this command again. If you copied the kit, copy `bootstrap-kit/` into this project again (see its `INSTALL.md`, Step 1) and run `/project-start` again."
