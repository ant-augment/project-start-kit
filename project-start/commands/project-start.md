---
description: Start a new project from scratch: run an adversarial discovery interview, author specs, scaffold a governed ICM workspace, and activate auto-sync hooks. Run this in an empty or near-empty project folder before any CLAUDE.md exists. May decline to scaffold, at Stage A before the interview or at Stage C before the question protocol, if the work described is a one-off or fits in a saved prompt or a single skill.
allowed-tools: Read, Write, Edit, Glob
---

Load `.claude/skills/project-scoping/SKILL.md` and run Stages A and B (interview, then spec authoring). After Stage B is confirmed, load `.claude/skills/icm-architect/SKILL.md` and run Stages C and D (scaffold, then governance injection). The skills handle everything; do not begin any step before loading them.

Stage A opens with its own light exit ramp check, before the interview begins. If the opening request is a clear one-off, `project-scoping` will say so there and stop, before any interview topic runs. Stage C carries the fuller backstop version of the same check, using the same decline criteria plus whatever transcript and architecture brief exist by then, for any request Stage A's lighter check was not sure enough about to decline on the spot. Either point declining is a correct outcome, not an error.

If the skill files do not exist at the paths above, say: "The project-start skills are not installed. Copy `bootstrap-kit/` to your project root and run `/project-start` again."
