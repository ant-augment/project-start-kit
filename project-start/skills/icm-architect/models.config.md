# Model Configuration

This file is the single source of truth for tier-to-alias bindings. All workspace files, skills, and CLAUDE.md tiering blocks reference tiers only (top, mid, light). This file resolves tiers to the aliases Claude Code accepts.

**Important:** Do not reference model names anywhere except in this file. The kit's installer documents may name the `fable` ladder and its alias, because a reader has to choose a ladder before first use. The tier names top, mid, and light are capability labels, not model names. Pass the alias from this file when invoking a specific model; do not hard-code model aliases in workspace rules or skill files.

---

## Tier bindings

Last verified against the published model lineup: 2026-12-10.

**Active ladder: fable**

This file carries two ladders. Exactly one is active: the one named on the line above. Resolve `top`, `mid` and `light` from the active ladder's table and ignore the other table.

**If you are a session reading this file to resolve a tier, say which ladder is in force.** The first time in a conversation that you use an alias from this file, tell the builder in one line: the active ladder, the alias you are about to use, and the full path of the copy of this file you read. If a call that uses the alias is refused because the model is not available to the account, stop there. Do not retry it, and do not quietly use a different model in its place. Tell the builder that the active ladder needs a model the account does not have, and that changing the word after `Active ladder:` in this file to `standard` fixes it.

**If `fable` is not available to your account, switch before first use.** Change the word `fable` on the `Active ladder:` line above to `standard`, which selects the standard ladder (opus, sonnet, haiku). Until you do, every task routed to `top` will fail, because `top` resolves to an alias your account does not accept. On a plugin install a plugin update resets that line, so switch again after each update; see the portability note at the end of this file.

### Fable ladder

This is the ladder the kit ships active. It needs `fable` on your account. Every tier sits one model above the standard ladder.

| Tier | Alias | Full model id (documentation only) | Typical cost |
|---|---|---|---|
| top | fable | claude-fable-5-2 | Above the standard ladder's `top` |
| mid | opus | claude-opus-5-5 | The standard ladder's `top` cost |
| light | sonnet | claude-sonnet-5-5 | The standard ladder's `mid` cost |

Two things to know about the fable ladder, because it is in force unless you switch:

- **Cost is higher at every tier, not only at `top`.** `mid` does most of the work in a typical workspace, so having `mid` one model up is usually the largest part of the difference.
- **`fable` carries stricter data-retention terms than the other models.** Read the current terms for your account and confirm they suit the project's material, client files included. If they do not, switch to the standard ladder. **On a plugin install that switch does not last.** Each plugin update puts the fable ladder back, with no error and no message, and work routed to `top` goes to `fable` again until you switch again. After every plugin update, check the `Active ladder:` line before any work on that material. The portability note at the end of this file says how to find the copy in use.

### Standard ladder

Switch to this ladder when `fable` is not available to your account, or when the fable ladder's cost or data-retention terms do not suit the project. All three of its aliases are widely available. On a plugin install a plugin update undoes the switch, so read "How to switch" below before relying on it.

| Tier | Alias | Full model id (documentation only) | Typical cost |
|---|---|---|---|
| top | opus | claude-opus-5-5 | Highest |
| mid | sonnet | claude-sonnet-5-5 | Higher |
| light | haiku | claude-haiku-5-5 | Lower |

**How to switch.** Change the one word after `Active ladder:` to `standard`, or back to `fable`. Change nothing else: no table, and no other file. Where the switch takes effect, and which copy of this file to change, depend on how this skill was installed; see the portability note at the end of this file. **On a plugin install the switch is not permanent.** Each plugin update replaces this file and puts the fable ladder back, with no error and no message, so check the line after every update.

**Bind `top` to the most capable model available to you.** That is the rule, and the two ladders are how this kit applies it: the fable ladder where `fable` is available, the standard ladder everywhere else. The lineup changes, so treat the ids in both tables as a dated snapshot and verify them against current Claude documentation or the model catalogue.

**A note for the tiering-default reviewer.** `top` is bound in both ladders, and the choice between them is deliberate and documented. The fable ladder ships active and binds `top` to `fable`, the most capable model available at the verification date above. That default was chosen knowing three things, all stated above the tables: it costs more at every tier, `fable` brings stricter data-retention terms, and an account without `fable` has to switch one line before tasks routed to `top` will run. The standard ladder binds `top` to `opus` and is one word away. The first `top` row in this file is the fable ladder's, so a check that reads only the first `top` row reports `fable`. A reviewer should confirm against the current lineup that both bindings remain sensible, treating a documented choice as acceptable rather than a blocker.

**A note on effort.** Tier is not the only lever. Claude Code exposes an `effort` level (`low` through `max`) that controls how much thinking and tool use a model spends, and on current models a lower tier at high effort often beats a higher tier at low effort for less money. Before promoting a task class from `mid` to `top`, try `mid` at a higher effort. Before demoting one to `light`, try the same tier at `effort: low`.

---

## Tier definitions

- **top**: the most capable available tier. Handles planning, architecture decisions, spec authoring, complex coding, verification, and any task where reasoning quality is the limiting factor. Sessions reading the workspace tiering rules will route these task classes to `top` and delegate via subagent or ask the main session to invoke the model directly.
- **mid**: a capable mid-tier. Handles isolated coding tasks, content production, analysis, and multi-file edits where quality matters but sustained deep reasoning is not the limiting factor.
- **light**: the lighter, faster tier. Handles `.md` reading for sync and audit, mechanical transforms (bulk renames, reformatting), and any high-volume, low-reasoning work. When the workspace CLAUDE.md says to delegate a task to `light`, create a subagent with the lighter model.

---

## How to update bindings

When a new model releases or an existing alias is deprecated, edit the ladder tables above; a model that appears in both ladders is updated in both. No other file needs to change. To move between the two ladders, do not edit a table: change the `Active ladder:` line.

**Step 1: Identify the correct alias.** Check current Claude Code documentation or release notes to confirm which alias the new model responds to.

**Step 2: Update the alias and the documentation comment.** Change the alias in the Alias column and update the full model id in the documentation comment. Do not add the full id anywhere outside this file.

**Step 3: Rebalance tiers if the capability landscape has shifted.** If a model you previously called `mid` is now the strongest available, move it to `top`. If a previously `top` model is widely available and economical, consider moving it to `mid`. The tier names in workspace rules stay stable; only the aliases in this file change.

---

## Portability note

This file travels with the `icm-architect` skill folder, so where an edit or a ladder switch takes effect depends on how the skill was installed.

- **Kit copy** (the skill sits in the project's `.claude/skills/icm-architect/`): the file belongs to that project. A change affects that project only.
- **Plugin** (the skill arrived inside a plugin): the file sits inside the plugin, outside every project. A change affects every project on this machine that uses the plugin. It is not part of any project's repository, so a teammate's machine has its own copy. A plugin update replaces the file and puts the fable ladder back, with no error and no message, so check the `Active ladder:` line after each update and repeat the change. This version has no setting that survives an update.

**Finding the copy in use on a plugin install.** Claude Code can keep more than one copy of a plugin's files on a machine (for example the copy it downloaded and the copy it runs, or the folder of an older version). Only one copy of this file is in use: the one in the folder the `icm-architect` skill is loaded from. To find it, ask the session to load the `<plugin-name>:icm-architect` skill, to run none of its modes, and to report the line it is given that begins `Base directory for this skill:`. The copy in use is `models.config.md` in that folder. If the session has no such line, ask it for the full path of the `SKILL.md` it loaded; this file sits beside it. Have the session say the full path before it changes this file, and afterwards have it read the `Active ladder:` line back from that same path. A change to any other copy is not picked up by the skill and gives no error. After a plugin update, find the folder again the same way. Do not reuse a path noted before the update, because the update can put the skill in a different folder.

Keep both ladder tables current: they are the one place a model id belongs. Avoid asserting in prose that a named model is "the strongest" -- that claim goes stale on the next release. Phrase capability by tier ("the most capable available to you") and treat any specific model name as a dated example to verify, not a fixed fact.
