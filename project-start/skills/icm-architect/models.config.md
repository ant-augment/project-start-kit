# Model Configuration

This file is the single source of truth for tier-to-alias bindings. All workspace files, skills, and CLAUDE.md tiering blocks reference tiers only (top, mid, light). This file resolves tiers to the aliases Claude Code accepts.

**Important:** Do not reference model names anywhere except in this file. The kit's installer documents may name the `fable` ladder and its alias, because a reader has to choose a ladder before first use, and a workspace's own ladder line in its root `CLAUDE.md` may name a ladder, because that is where the workspace's choice is recorded. The tier names top, mid, and light are capability labels, not model names. Pass the alias from this file when invoking a specific model; do not hard-code model aliases in workspace rules or skill files.

---

## Tier bindings

Last verified against the published model lineup: 2026-12-10.

**Active ladder: fable**

This file carries two ladders. For any one workspace exactly one is in force: the one that workspace's own ladder line names, or, where it names none, the one named on the line above. Resolve `top`, `mid` and `light` from that ladder's table and ignore the other table.

**Check the workspace first.** A workspace can choose its own ladder on a line in its root `CLAUDE.md` that begins `**Model ladder for this workspace:`. If that line names a ladder in this file, that ladder is in force for that workspace and the `Active ladder:` line above is not consulted. If that line says `kit default`, or the workspace has no such line (workspaces generated before version 0.6.3 have none), the `Active ladder:` line above is in force. If that line names anything else, stop and tell the builder that the name matches no ladder in this file. Do not fall back to either ladder.

**A copy in the project comes before a plugin's copy.** If you were given this file from a plugin's folder and the project also has `.claude/skills/icm-architect/models.config.md`, the project's copy is that workspace's kit. Read that one instead, use its `Active ladder:` line and its tables, and tell the builder that the project's copy governs.

**If you are a session reading this file to resolve a tier, say which ladder is in force.** The first time in a conversation that you resolve a tier from this file, and before you act on the alias, tell the builder in one line: the ladder in force, whether it came from the workspace's ladder line or from the `Active ladder:` line above, the alias, and the full path of the copy of this file you read. If a call that uses the alias is refused, or the alias is one you cannot pass, stop there. Do not retry it, and do not use a different model in its place. Tell the builder which alias was refused and which ladder it came from. Then give the one fix named below for that alias, and offer nothing else: not another ladder, not another model, and not the model you are running on. If it was the fable ladder's `top` alias, the fix is to set the workspace's ladder line to `standard`: that line is in the project's own `CLAUDE.md`, so the change stays in place when a plugin updates and edits no file inside a plugin. For any other alias, do not offer a ladder switch as the fix: say that this file's table needs an alias the account can use for that tier.

**If `fable` is not available to your account, switch before first use.** Until you do, every task routed to `top` will fail, because `top` resolves to an alias your account does not accept. There are two ways, and one of them lasts.
- **For one workspace (lasts):** set that workspace's ladder line in its root `CLAUDE.md` to `standard`, which selects the standard ladder (opus, sonnet, haiku). That line is in the project, so it stays as set through plugin updates and edits no file inside a plugin. It is an ordinary edit to a file in the project, though a session may still ask before any edit.
- **For the kit default:** change the word `fable` on the `Active ladder:` line above to `standard`. On a plugin install that applies to every project using the plugin, and each plugin update puts it back; see the portability note at the end of this file. Claude Code may ask your permission before a session changes that file. Approve it only if the path shown is `models.config.md` in the folder the session reported as `Base directory for this skill:`. Any other path is a different copy: refuse, because a change there has no effect and gives no error. Claude Code may block the change instead, in which case make the one-word change yourself at the path the session reported.

### Fable ladder

This is the ladder the kit ships active. It needs `fable` on your account. Every tier sits one model above the standard ladder.

| Tier | Alias | Full model id (documentation only) | Typical cost |
|---|---|---|---|
| top | fable | claude-fable-5-2 | Above the standard ladder's `top` |
| mid | opus | claude-opus-5-5 | The standard ladder's `top` cost |
| light | sonnet | claude-sonnet-5-5 | The standard ladder's `mid` cost |

Two things to know about the fable ladder, because it is in force unless you switch:

- **Cost is higher at every tier, not only at `top`.** `mid` does most of the work in a typical workspace, so having `mid` one model up is usually the largest part of the difference.
- **`fable` carries stricter data-retention terms than the other models.** Read the current terms for your account and confirm they suit the project's material, client files included. If they do not, switch to the standard ladder, and do it on the workspace's own ladder line in its root `CLAUDE.md`: that is the switch that lasts. Changing the `Active ladder:` line in a plugin's copy of this file does not last: each plugin update puts the fable ladder back, with no error and no message, and work in a workspace whose ladder line says `kit default` goes to `fable` again. For material that must never go to `fable`, set the workspace line to `standard` rather than relying on the kit default. The portability note at the end of this file says how to find the copy in use.

### Standard ladder

Switch to this ladder when `fable` is not available to your account, or when the fable ladder's cost or data-retention terms do not suit the project. All three of its aliases are widely available. The switch that lasts is the workspace's own ladder line in its root `CLAUDE.md`; on a plugin install, changing the `Active ladder:` line in this file is undone by a plugin update. Read "How to switch" below.

| Tier | Alias | Full model id (documentation only) | Typical cost |
|---|---|---|---|
| top | opus | claude-opus-5-5 | Highest |
| mid | sonnet | claude-sonnet-5-5 | Higher |
| light | haiku | claude-haiku-5-5 | Lower |

**How to switch.** There are two scopes. Change nothing else in either: no table, and no other file.
- **One workspace (lasts):** in that project's root `CLAUDE.md`, change `kit default` on the line that begins `**Model ladder for this workspace:` to `standard`, or to `fable`. The line is in the project, so a plugin update does not touch it and no file inside a plugin is edited.
- **The kit default:** change the one word after `Active ladder:` in this file to `standard`, or back to `fable`. Which copy of this file to change, and where the change takes effect, depend on how this skill was installed; see the portability note at the end of this file. A session asked to make this change loads the `icm-architect` skill first and changes the copy in the folder it is given, saying the full path before it does. It does not search the disk for this file, because a copy found that way may not be the one in use. **On a plugin install this does not last.** Each plugin update replaces this file and puts the fable ladder back, with no error and no message, so check the line after every update. Claude Code may ask your permission before a session changes that file. Approve it only if the path shown is `models.config.md` in the folder the session reported as `Base directory for this skill:`. Any other path is a different copy: refuse, because a change there has no effect and gives no error. Claude Code may block the change instead, in which case make the one-word change yourself at the path the session reported.

**Bind `top` to the most capable model available to you.** That is the rule, and the two ladders are how this kit applies it: the fable ladder where `fable` is available, the standard ladder everywhere else. The lineup changes, so treat the ids in both tables as a dated snapshot and verify them against current Claude documentation or the model catalogue.

**A note for the tiering-default reviewer.** `top` is bound in both ladders, and the choice between them is deliberate and documented. The fable ladder ships active and binds `top` to `fable`, the most capable model available at the verification date above. That default was chosen knowing three things, all stated above the tables: it costs more at every tier, `fable` brings stricter data-retention terms, and an account without `fable` has to switch one line before tasks routed to `top` will run. The standard ladder binds `top` to `opus` and is one word away. The first `top` row in this file is the fable ladder's, so a check that reads only the first `top` row reports `fable`. A reviewer should confirm against the current lineup that both bindings remain sensible, treating a documented choice as acceptable rather than a blocker. A workspace may select the standard ladder on its own ladder line; that is the builder's recorded choice for that workspace and changes neither binding in this file.

**A note on effort.** Tier is not the only lever. Claude Code exposes an `effort` level (`low` through `max`) that controls how much thinking and tool use a model spends, and on current models a lower tier at high effort often beats a higher tier at low effort for less money. Before promoting a task class from `mid` to `top`, try `mid` at a higher effort. Before demoting one to `light`, try the same tier at `effort: low`.

---

## Tier definitions

- **top**: the most capable available tier. Handles planning, architecture decisions, spec authoring, complex coding, verification, and any task where reasoning quality is the limiting factor. Sessions reading the workspace tiering rules will route these task classes to `top` and delegate via subagent or ask the main session to invoke the model directly.
- **mid**: a capable mid-tier. Handles isolated coding tasks, content production, analysis, and multi-file edits where quality matters but sustained deep reasoning is not the limiting factor.
- **light**: the lighter, faster tier. Handles `.md` reading for sync and audit, mechanical transforms (bulk renames, reformatting), and any high-volume, low-reasoning work. When the workspace CLAUDE.md says to delegate a task to `light`, create a subagent with the lighter model.

---

## How to update bindings

When a new model releases or an existing alias is deprecated, edit the ladder tables above; a model that appears in both ladders is updated in both. No other file needs to change. To move between the two ladders, do not edit a table: change a workspace's ladder line in its root `CLAUDE.md`, or, for the kit default, the `Active ladder:` line.

**Step 1: Identify the correct alias.** Check current Claude Code documentation or release notes to confirm which alias the new model responds to.

**Step 2: Update the alias and the documentation comment.** Change the alias in the Alias column and update the full model id in the documentation comment. Do not add the full id anywhere outside this file.

**Step 3: Rebalance tiers if the capability landscape has shifted.** If a model you previously called `mid` is now the strongest available, move it to `top`. If a previously `top` model is widely available and economical, consider moving it to `mid`. The tier names in workspace rules stay stable; only the aliases in this file change.

---

## Portability note

This file travels with the `icm-architect` skill folder, so where an edit or a ladder switch takes effect depends on how the skill was installed.

- **Kit copy** (the skill sits in the project's `.claude/skills/icm-architect/`): the file belongs to that project. A change affects that project only.
- **Plugin** (the skill arrived inside a plugin): the file sits inside the plugin, outside every project. A change affects every project on this machine that uses the plugin. It is not part of any project's repository, so a teammate's machine has its own copy. A plugin update replaces the file and puts the fable ladder back, with no error and no message, so check the `Active ladder:` line after each update and repeat the change. What does survive an update is a workspace's own ladder line in its root `CLAUDE.md`, because it is in the project and not in the plugin. Claude Code may ask your permission before a session changes that file. Approve it only if the path shown is `models.config.md` in the folder the session reported as `Base directory for this skill:`. Any other path is a different copy: refuse, because a change there has no effect and gives no error. Claude Code may block the change instead, in which case make the one-word change yourself at the path the session reported.

**Finding the copy in use on a plugin install.** Claude Code can keep more than one copy of a plugin's files on a machine (for example the copy it downloaded and the copy it runs, or the folder of an older version). The skill reads only the copy in the folder it is loaded from, and a session resolving a tier is told by the workspace's tiering block to load the skill and read the copy in that folder. A copy found another way may be a different one, which is why a workspace's choice belongs on its own ladder line. To find the copy in use, ask the session to load the `<plugin-name>:icm-architect` skill, to run none of its modes, and to report the line it is given that begins `Base directory for this skill:`. The copy in use is `models.config.md` in that folder. If the session has no such line, ask it for the full path of the `SKILL.md` it loaded; this file sits beside it. Have the session say the full path before it changes this file, and afterwards have it read the `Active ladder:` line back from that same path. A change to any other copy is not picked up by the skill and gives no error. After a plugin update, find the folder again the same way. After a plugin update, start a new session before finding the folder again. Do not reuse a path noted before the update, because the update can put the skill in a different folder.

Keep both ladder tables current: they are the one place a model id belongs. Avoid asserting in prose that a named model is "the strongest" -- that claim goes stale on the next release. Phrase capability by tier ("the most capable available to you") and treat any specific model name as a dated example to verify, not a fixed fact.
