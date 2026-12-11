## Model tiering

This workspace uses a three-tier capability model. All workspace files name tiers by capability only (top, mid, light). The model alias for each tier comes from a ladder table in the `icm-architect` skill's `models.config.md`. Which ladder this workspace uses is set on the next line, in this file.

**Model ladder for this workspace: kit default**

`kit default` means the ladder named on the `Active ladder:` line of `models.config.md`. To choose a ladder for this workspace, replace `kit default` on the line above with the name of a ladder in that file, for example `standard`, and change nothing else. The line above then decides, whatever `models.config.md` says. It belongs to this project: a plugin update does not change it, and changing it edits no file outside this project. To change the kit default instead, for every workspace that says `kit default`, load the skill as step 2 below says and change the `Active ladder:` line in the `models.config.md` in the folder you are given. Do not search the disk for that file.

**Resolving a tier.** When you need the model for a tier, do these in order:

1. Read the ladder line above. Any value other than `kit default` names the ladder in force for this workspace.
2. Load the `icm-architect` skill that belongs to this workspace's kit, and run none of its modes. If this project has its own copy at `.claude/skills/icm-architect/`, that copy is this workspace's kit, even when a plugin that bundles the kit is enabled as well: load it (your list shows it as `icm-architect`, with no plugin name in front) and not the plugin's. Otherwise a plugin lists it as `<plugin-name>:icm-architect`, under the same plugin name as `project-scoping`. When the skill loads you are given a line that begins `Base directory for this skill:`. Read `models.config.md` in that folder. Do not search the disk for a file of that name: a machine can hold other copies, and one found that way may not be the copy in use.
3. Before you act on the alias, tell the builder in one line: the ladder in force, whether it came from the line above or from the kit default, the alias, and the full path of the `models.config.md` you read. If the project has its own copy and a plugin has one too, say that the project's copy governs.
4. Stop and tell the builder, without guessing, using a different model or falling back to another ladder, if the line above names a ladder that file does not have, if you cannot load the skill or find the file in its folder, or if a call that uses the alias is refused. Offer none of those as an option either: not another model, not the model you are running on, and not another ladder. Give only the fix that `models.config.md` names for that case.

**Auto-delegate instruction.** When a session recognises that a task belongs to a different tier than the current model, it should delegate: spawn a subagent at the appropriate tier for the task, or ask the user to invoke the relevant model directly. Do not silently execute a top-tier task on a light model because it was convenient.

**Try effort before changing tier.** Claude Code exposes an `effort` level (`low`, `medium`, `high`, `xhigh`, `max`) that controls how much thinking and tool use a model spends on a task. It is a separate lever from tier and often the better one. Before promoting a task class to a higher tier, try the current tier at a higher effort. Before demoting one to save cost, try the same tier at `effort: low`, which is usually cheaper and better than a smaller model at default effort. Tier is about the kind of thinking a task needs; effort is about how much of it. A subagent can set `effort` in its own frontmatter, so a delegated task can carry its own setting.

### Tier routing

| Tier | Task classes | Delegate when |
|---|---|---|
| **top** | Planning and architecture decisions; spec authoring and requirements analysis; complex coding (multi-system, algorithmic, security-sensitive); verification and review of mid/light output; any task where reasoning quality is the limiting factor | The task requires sustained reasoning, high-stakes decisions, or verification of another model's output |
| **mid** | Isolated coding tasks (single-file, bounded scope); content production (drafts, copy, summaries); analysis and recommendations; multi-file edits within a defined spec | The task requires capability but not deep reasoning; the scope is bounded and the contract is clear |
| **light** | Reading `.md` files for sync and audit; mechanical transforms (bulk renames, reformatting, search-and-replace); structured data extraction from clearly formatted files; any high-volume, low-reasoning task | The task is repetitive, bounded, and does not require judgement; errors would be caught by a subsequent review step |

### What belongs at top (detail)

Route these task classes to the top tier without exception:
- Initial planning for a new project or workstream (deciding what to do and in what order).
- Architecture decisions (choosing between approaches with significant trade-offs).
- Authoring or reviewing specs, briefs, or requirements documents.
- Complex coding that spans multiple systems, involves security properties, or requires novel algorithms.
- Verification: reviewing mid or light output for correctness, completeness, and alignment with the spec.

### What belongs at light (detail)

Route these task classes to the light tier when delegation is possible:
- Running `/icm-sync` drift-pattern checks across `.md` files.
- Mechanical text transforms: renaming variables, reformatting tables, replacing strings.
- Extracting structured data from clearly formatted source files.
- Any task where the instructions are fully specified and no judgement is needed.

When light output feeds into top-tier work, the top tier always verifies before accepting.
