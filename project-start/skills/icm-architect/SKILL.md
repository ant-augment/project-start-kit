---
name: icm-architect
description: Fires only in a workspace that has, or is about to have, a root CLAUDE.md governed by the ICM method. Does not fire for source-tree scaffolding (creating a src/ layout, a repo skeleton, or a dependency setup), for updating documentation content to match code changes, for migrating an existing non-ICM folder into ICM structure (this skill has no migrate mode), or for adding a plain descriptive CLAUDE.md to a code repository. Use whenever a user wants to scaffold an ICM workspace from scratch, inject governance blocks into an existing CLAUDE.md, audit an existing ICM workspace for drift, or run the Stage C + Stage D phases of /project-start. Also use when a user asks to install or check the automatic drift-check hook in an existing ICM workspace, or for routing or docs to stay in sync, self-heal, or be checked automatically (it verifies the hook and names the fix; it writes none). Triggers on "/project-start" (Stages C+D), "/icm-sync", "scaffold an ICM workspace", "set up a governed CLAUDE.md project folder", "audit this ICM workspace for drift", "sync the ICM routing docs", "is the routing stale in this workspace". Runs in three modes: init (creates a workspace from questionnaire answers), governance-injection (injects the four governed blocks and verifies the hook), and sync (audits an existing workspace and offers drift fixes). May decline to scaffold at Stage C when a workspace is not warranted for the work described; see Init mode Step 0. Always read this file before running any command.
version: 0.3.3
---

# ICM Architect

This skill runs in three modes. Read the mode selection rule below and jump to the correct procedure.

---

## Mode selection

| Trigger | Mode |
|---|---|
| `/project-start` loaded this skill for Stage C | **Init mode** |
| Init mode scaffold complete; Stage D requested | **Governance-injection mode** |
| `/icm-sync` or audit/sync/check-staleness requested | **Sync mode** |

If ambiguous, ask: "Do you want to scaffold a new ICM workspace (init), inject governance blocks into an existing CLAUDE.md (governance-injection), or audit an existing workspace (sync)?"

**Loaded only to find `models.config.md`.** A session that a workspace's tiering block sent here only to find the model configuration, or that was asked to change the kit default, runs no mode. It reads `./models.config.md` (beside this file, in this skill's base directory), follows what that file says, and returns to its task. It does not search the disk for another copy of that file: the copy beside this file is the one in use. One check first: if this skill was loaded from a plugin and the project also has its own copy at `.claude/skills/icm-architect/`, the project's copy is that workspace's kit. Read `.claude/skills/icm-architect/models.config.md` in the project instead, and tell the builder that the project's copy governs.

**Loaded only to give the duplicate-hook test.** A builder who asks for the duplicate-hook test, or asks what to do about a drift check that runs twice, gets the test from Governance-injection mode, Step 3: its opening paragraph and all six steps, in full. Run no mode, ask no mode question, and change nothing; the builder runs the test.

**Loaded to add the ladder line to an older workspace.** A workspace generated before 0.6.3 has a `## Model tiering` section with no line that begins `**Model ladder for this workspace:`. When the builder asks for that line to be added, run no mode. Replace only the first paragraph of the section (it begins "This workspace uses a three-tier capability model") with the opening of `./templates/governance/tiering-block.md`: everything under that file's heading, down to but not including `**Auto-delegate instruction.**`. Write the line with the ladder the builder named in the request, or as `kit default` if they named none. Change nothing else in `CLAUDE.md`, then say what the line now reads and that the builder can change it at any time. If the section already has a ladder line, add nothing.

---

## Init mode (Stage C)

### Step 0: Exit ramp check

Before the existing-CLAUDE.md check and before running the question protocol, decide whether a scaffolded workspace is the right tool at all.

The guardrail: chat, then a saved prompt or a single skill, then folders plus one agent, and only climb the ladder when the rung below is genuinely automated already. A workspace for a thing done once, or done for the first time with no stated intention to repeat it, is scaffolding built for a job that does not yet exist.

**Decline and stop, before running the question protocol, when the request (and `setup/interview.md` or `setup/architecture-brief.md`, if either already exists) describes:**
- A single, one-off piece of work with no stated repetition ("write a one-off launch announcement email", "set up a folder for this one talk").
- Work that repeats but is small and uniform enough for one saved prompt (fixed instructions, no branching, no distinct stages, one output type) or a single skill file.
- A short, bounded task that fits inside one working session, even if the builder calls it a "project".

**Do not decline, and proceed straight to the existing-CLAUDE.md check, when the request describes:**
- Work that has already repeated: the builder names a frequency, a count, or a pattern ("about two a month", "same six steps each time", "I do this every ...").
- Work with distinct stages, hand-offs, or output types that a single prompt or skill could not track ("I keep losing the intermediate files between steps").
- A pipeline or multi-deliverable brief, even on its first run and even with no stated intention to repeat it. Recurring structure strengthens the case but is not required here; see precedence rule 3.

**Precedence when these bullets conflict.** Naming phases does not make work repeat: a talk has research, outline, slides and rehearsal, and still happens once.

Resolve conflicts in this order, stopping at the first that applies:

1. **Stated repetition beats a single-instance marker: build.** If the builder names a frequency, a count, or a pattern, build, even when they also name a specific instance. "Set me up for the Hartley audit, I run two of these a month" is repeated work that happens to have a current example, not a one-off. This rule settles repetition against a named instance and nothing else: it does **not** override the decline bullet above about work that repeats but fits in one saved prompt or one skill. Stating a frequency establishes that the work recurs, not that it needs a workspace.
2. **Otherwise, an explicit single-instance marker beats the stages bullet: decline.** A marker is the request pinning the work to **one occasion or one deadline**: "this one talk", "a one-off launch announcement email", "the conference next month". Where one is present and no repetition is stated, decline no matter how many phases the request names.
   **A single deliverable is not by itself a marker.** A brand launch with an identity, a website and a film is one project that runs for months across three output types with real hand-offs between them, and that is precisely the case this pattern exists for. Those reach rule 3 and build. The distinction is an occasion versus a body of work, not one versus many outputs.
3. **Otherwise, distinct stages and real hand-offs are enough: build.** Where a multi-stage brief carries no single-instance marker and no stated repetition, do not decline. Build on the strength of the hand-offs alone; the builder does not have to promise a second run.

Recurring structure is additional evidence for a build, not a second gate a request must separately clear. A first run with genuine hand-offs qualifies on its own.

If declining, say so plainly: name what in the request triggered the decision, and recommend the specific next rung down: if the work is small enough to just do directly, in chat, right now, say so and offer to do it; otherwise give a one-line description of what a saved prompt would contain, or what a single skill would do. Then stop. Do not run the existing-CLAUDE.md check or the question protocol.

If `setup/interview.md`, `specs/`, or `setup/architecture-brief.md` already exist because Stage A/B ran before this check declined, tell the builder these files describe work that will not get a workspace, and offer to delete them or leave them in place as notes; do not delete without the builder's confirmation.

**Note on sequencing.** `project-scoping` (Stage A) now runs its own early, lighter exit-ramp check before the interview begins, applying the same decline bullets as this one, though only the one-off bullet can fire that early (see that skill's Interview mode, Step 0). This Stage C check is the backstop for what that earlier check let through: a request Stage A judged genuinely ambiguous from the opening line alone, or this skill invoked directly without Stage A ever running. When `/project-start` runs end to end and Stage A already declined, this check never fires at all. When it does fire after Stage A has passed a request through, it has the fuller interview transcript and architecture brief to reason from, which Stage A never had.

If the work is not declined, continue to the existing-CLAUDE.md check below.

---

### Before writing any files

Read `setup/architecture-brief.md` if it exists. Use the recommended layer model and archetype as starting-point suggestions.

Check the current folder. If a `CLAUDE.md` already exists, say:
> "This folder already has a CLAUDE.md. If you want to add governance blocks to it, reply INJECT. If you want to audit it for drift, reply SYNC. If you want to start fresh, delete CLAUDE.md and run `/project-start` again."
- If INJECT: switch to governance-injection mode.
- If SYNC: switch to sync mode.
- Otherwise: stop. Write nothing.

---

### Step 1: Run the question protocol

Read `./references/question-protocol.md` in full before asking any questions.

Pre-fill answers from `setup/architecture-brief.md` and `setup/interview.md` where they exist. Show pre-filled answers to the builder and ask only the unanswered groups.

Run all seven question groups in order:
1. Project identity
2. Primary outcomes
3. Workflow shape (highest stakes; drives layer model decision)
4. Reference material
5. Naming conventions
6. Skills and MCPs
7. Confirmation and override (show the plan; wait for YES before writing anything)

Use AskUserQuestion for discrete choices when available. If unavailable, use the free-form fallback from the question protocol. Output (`setup/questionnaire.md`) is identical either way.

Write `setup/questionnaire.md` immediately after Group 7 is confirmed. This is the first file written.

---

### Step 2: Apply decision logic

After collecting all answers, read `./references/decision-logic.md` and determine:
1. **Layer model**: 3-layer or 5-layer. Show the one-line rationale.
2. **Archetype**: one of seven options. Show the one-line rationale.
3. **Confidence tier**: high, medium, low, or by-elimination.
4. **Workspace or stage names**: derived from archetype overlay + user answers.

Present this plan to the builder in Group 7 before proceeding.

---

### Step 3: Load the archetype overlay

Read the appropriate overlay from `./archetypes/[archetype-name]/overlay.md`. Use it to:
- Set default workspace or stage names, then adapt using the builder's answers.
- Set default reference file headings, then adapt to `reference_types` answers.
- Set default routing table entries, then adapt to the builder's actual workflows.

Adaptation must be substantive. The generated workspace must read as if it was built for this builder, not copied from a template.

---

### Step 4: Write files in this order

Do not deviate from this order. Each file may reference the previous.

1. `setup/questionnaire.md` (already done in Step 1).
2. Root `CLAUDE.md` -- from the appropriate template, fully substituted. Use the governed template (`./templates/three-layer/CLAUDE.md.template` or `./templates/five-layer/CLAUDE.md.template`). The four governed blocks are already in the template in the correct order; do not move or remove them.

   **Archetype caveat.** If confidence is medium, low, or by-elimination, insert the Archetype caveat paragraph in the `## Identity` section of CLAUDE.md, immediately after the main identity statement. Use the per-tier boilerplate from `./references/decision-logic.md`. If confidence is high, omit the caveat entirely.

3. Root `CONTEXT.md` -- from the appropriate template, fully substituted.
4. For 3-layer: `REFERENCES.md` (or `references/` folder if more than three reference types named).
5. For 5-layer: `CONTEXT.md` (workspace-level), then for each stage from 1 through N in order:
   - `NN_stage-name/CONTEXT.md`
   - `NN_stage-name/references/` containing exactly one file, `.gitkeep`, unless a first reference file was named
   - `NN_stage-name/output/` containing exactly one file, `.gitkeep`, and nothing else

   **`.gitkeep` is the completion sentinel, not a formality.** A stage is derived
   complete the moment its `output/` holds anything other than `.gitkeep`, so the
   placeholder you put there decides whether a freshly scaffolded workspace reports
   every stage as already finished. Write `.gitkeep`, empty, and never a
   `README.md`, a `.keep`, a `placeholder.md`, or a stub of the expected output.
   This skill is granted no Bash, so these folders are created by writing that file;
   if the environment cannot create a dotfile, say so and stop rather than
   substituting a differently named placeholder.

   Seed each stage's `Do NOT load` line with something specific to that stage and archetype (another stage's references, a prior run's output, the whole `_shared/` folder), not boilerplate repeated across stages. Seed the Human check with a concrete act that fits what this stage produces, never a generic "review" or "approve".

   **Write-time distinctness check, not a downstream one.** Before writing each stage's `Do NOT load` line and Human check, re-read every `Do NOT load` line and every Human check already written earlier in this same pass. If the line about to be written matches, or nearly matches, one already on the page, stop and rewrite it before moving on: name the actual folder, prior stage's output, or file type this specific stage's session would wrongly reach for, and the actual physical act this specific stage's own output invites. Do this while writing stage N, not after all stages are written. The walk test will check this again afterwards, but it should have nothing to catch by the time it runs.
6. For 5-layer: root `references/`, `_config/`, `_shared/` folders.
7. `inputs/` folder (always created, regardless of layer model or archetype).
8. `_templates/` folder, only when the archetype overlay's "Repeating unit of work" section names one (as of this version: content-creator, freelancer, designer). Seed it with the folder and placeholder files that section describes. Do not create `_templates/` for an archetype whose overlay says it does not apply.

   **Seed content must carry no hand-maintained status.** None of the files described in an overlay's "Repeating unit of work" section may include a tick box, a "done" column, or any other field meant to be updated by hand as a specific instance progresses; that is exactly what A2 rules out elsewhere, and a `_templates/` seed is not exempt just because it lives outside a stage contract. Where an overlay calls a seed file a "checklist", render it as a plain list naming what the outputs or criteria are, not a list to tick off.

   **Instantiating a seed: where the copy goes.** When a new instance of the repeating unit is started (a new client, a new commission, a new piece), copy the seed folder into `inputs/<instance-name>/`, never into any stage's `output/`. `inputs/` already exists and is already routed in every workspace this lineage generates, so no new routing entry is needed. A2 derives a stage's completion from `output/` holding files other than `.gitkeep`; landing a fresh seed there would mark the stage complete before any work has happened.
9. Workspace folders (3-layer) or confirm stage folders are created (5-layer).
10. `specs/` folder if `setup/architecture-brief.md` exists and specs are not yet written.

After writing all files, perform a self-check: for every file path mentioned in a routing table entry in CLAUDE.md, confirm the file exists. Report the result to the builder. A routing entry containing a `<placeholder>` segment (for example `brands/<brand>/links.md`) stands for one file per client, brand or commission, so it is a pattern and not a file, and this check skips it. Route a per-instance file in that placeholder form, never as a bare filename in a parenthetical, because the hook reads every bare `.md` name in a routing cell as a file at the workspace root.

---

### Step 5: Run the walk test

The self-check above proves the workspace is not broken: every routing-table path resolves to a real file. It does not prove the workspace is navigable by a cold reader. Immediately after the self-check, and before governance injection runs, run the walk test.

Read `./references/walk-test.md` and work through its four checks against the workspace you just wrote: cold orientation from the entry file plus at most two further reads, every stage contract naming its inputs, the `Do NOT load` line, the job, the outputs, and one human check, stage status answerable purely by scanning `output/`, and no routing file carrying content payload (remembering that the four governed blocks are a recorded exception to that last check, not a fresh finding). `./references/walk-test.md` also carries the token-budget targets; roughly gauge each written file against them. Confirm `inputs/`, and `_templates/` where the archetype calls for it, are both present and routed as part of this check.

If the walk test fails any check, fix the specific file before moving to Step 6. Report both the self-check result and the walk test result to the builder; passing the self-check alone is not sufficient to say setup is complete.

---

### Step 6: Confirm and pass to governance injection

Tell the builder:
- What was created (list of files and folders).
- The layer model and archetype chosen.
- The confidence tier (if below high, point to the Archetype caveat paragraph).
- That Stage D (governance injection) will now run automatically.

Do not ask for a second confirmation. Governance injection runs immediately.

---

## Governance-injection mode (Stage D)

### When this mode runs

Governance-injection mode runs automatically after init mode's self-check passes. It may also be invoked directly on an existing CLAUDE.md.

---

### Step 1: Confirm the four governed blocks

Read the root `CLAUDE.md`. Check whether all four governed blocks are present:

1. **Maintenance protocol** -- `## Maintenance protocol` heading with five rules.
2. **Stance block** -- `## Stance` heading with the four stance rules.
3. **Anti-AI writing block** -- `## Writing rules` heading with the em-dash ban, hype-word blacklist, and English variant.
4. **Model-tiering block** -- `## Model tiering` heading with the three-tier routing table and auto-delegate instruction.

If any block is missing, inject it from the governance templates:
- `./templates/governance/stance-block.md`
- `./templates/governance/anti-ai-block.md`
- `./templates/governance/tiering-block.md`

If `## Model tiering` is already present, leave it as it is, including its ladder line: that line is the builder's setting and no mode of this skill changes its value. A block injected from the governance template arrives with the line set to `kit default`. A section that is present but has no ladder line was generated before 0.6.3. This step does not rewrite it; Step 4 tells the builder, and the builder can then ask for the line to be added (see "Loaded to add the ladder line to an older workspace" under Mode selection).

The maintenance protocol comes from `./references/maintenance-protocol.md`. It is already in the CLAUDE.md template; injection confirms it is present and intact.

**`./templates/governance/` and `./references/maintenance-protocol.md` are the canonical source for governed-block content.** The five-layer and three-layer `CLAUDE.md.template` files embed identical copies of all four blocks inline, so an init-mode build gets full governance without a separate injection pass. The two copies must read the same, word for word. If a future change updates governance content (adding a rule, extending the hype-word blacklist, and so on), edit the canonical file first, then copy the change into both `CLAUDE.md.template` files in the same commit. Do not edit only the template: that is exactly how the two silently diverged before, including the loss of the not-an-em-dash table from the templates while the standalone file kept it.

**Injection order in CLAUDE.md:** the four governed blocks come last, after identity, routing table, folder structure, stage hand-off protocol, naming conventions, and skills/MCPs, in this order:
1. Maintenance protocol
2. Stance block
3. Anti-AI writing block
4. Model-tiering block

Do not change this order. This matches where the five-layer and three-layer `CLAUDE.md.template` files already place these blocks; injection mode is confirming and, where a block is missing, completing that same layout, not defining a different one.

---

### Step 2: Fill the English variant placeholder

In the anti-AI writing block, find the placeholder `[ENGLISH_VARIANT]`. Replace it with the variant from the interview transcript (`setup/interview.md`, Topic 7).

If no variant was given, replace it with `British English (UK)` and note in the session that the builder should review this.

---

### Step 3: Verify hook registration

This step verifies; it does not write. There is no `./templates/hooks/` in this skill: the hook is not a template this step fills in, it is a file that arrives by one of two routes. Writing, repairing, moving or deleting a hook file or a settings entry here would either trigger the per-file overwrite confirmation required by the Hard Rules below, or silently diverge from whatever the builder actually has in place. Neither is acceptable, so do not write. Report what you find.

**The two registrations.** The drift hook can be registered in two ways, and a workspace should have exactly one:
- **Plugin:** the kit arrived inside a plugin, whose own `hooks/hooks.json` calls the plugin's copy of `icm-drift-check.sh` through `${CLAUDE_PLUGIN_ROOT}`.
- **Kit copy:** `bootstrap-kit/` was copied into the project, so the script sits at `.claude/hooks/icm-drift-check.sh` and `.claude/settings.json` calls it (`INSTALL.md` Step 1).

Two registrations in one workspace make the check run twice on every Write or Edit. This step cannot read environment variables (you have Read, Write, Edit and Glob only), so it works out which route applies from files and from what the session can see.

**Where is this skill running from?** The directory this skill was loaded from is the base you already use to resolve `./references/...` (given when the skill was loaded, or known because you read `SKILL.md` by path). Paths in this step are stated as either relative to the project root or relative to this skill's own directory.
- If this skill's directory is `<project root>/.claude/skills/icm-architect`, it is running as a **kit copy**.
- If its path ends `/.claude/skills/icm-architect` under a `.claude` folder that is not this project's, it is a **user-level copy**. Treat it as a kit copy: there is no plugin root, so plugin evidence cannot be `files`. Say in the summary that the skill is a user-level copy. The hook is still looked for in this project's `.claude/` files.
- If it is anywhere else, it is running as a **plugin install**, and the plugin root is the folder two levels above this skill's directory (a packaged plugin keeps its skill at `<plugin root>/skills/icm-architect/`).
- If the skill text reached you with no path at all, do not search the disk. First load this skill again by the name the session's list shows for it, through the Skill tool, and use the line beginning `Base directory for this skill:`. Only if that is not possible, ask the builder one question: "Did you install project-start as a plugin, or copy bootstrap-kit into this project?" Take the answer on their word, and say in your summary that it was taken on the builder's word.

**Plugin evidence, `P`** (one of three values):
- `files`: this skill is a plugin install, `<plugin root>/hooks/hooks.json` exists, a `PostToolUse` command in it names `icm-drift-check.sh` through `${CLAUDE_PLUGIN_ROOT}`, and the script exists under the plugin root (expected at `<plugin root>/hooks/project-start/icm-drift-check.sh`). Do not match on exact quoting in the command string; match on the two names. The command shows the literal text `${CLAUDE_PLUGIN_ROOT}`, a placeholder Claude Code replaces with the plugin's folder when the hook runs: do not expect a full folder path there, and do not treat the placeholder as a mismatch.
- `listed`: no file check was possible, but there is weaker evidence of a plugin. Either this skill is a kit copy and your own list of available skills or slash commands shows a plugin-namespaced copy of this kit, or the skill's location could not be determined and the builder answered "plugin" to the question above. A builder who answers "copy" is treated as a kit copy. A plugin-namespaced copy of this kit means one plugin name under which your list shows `<plugin-name>:icm-architect` together with `<plugin-name>:project-scoping` or `<plugin-name>:project-start`. Entries under different plugin names do not add up, and an entry ending `:icm-architect`, `:icm-sync` or `:project-start` without that pairing does not count: other kits ship skills and commands with those names and register no drift hook. Those give `none`. `listed` is weaker evidence and must be reported as such. It does not show that the plugin is this kit, that it is enabled for this project, or that its hook runs.
- `none`: neither of the above. `none` means you saw no plugin registration. It does not mean none exists: when this skill is a kit copy it cannot read the plugin registry, and your list of skills and commands is not proof either way.

**Local evidence, `L`** (files in the project, relative to the project root; one of three values). Read `.claude/settings.json`, and read `.claude/settings.local.json` as well when it exists. Judge each file on its own first, then combine the two: one correctly wired file makes `L` `wired`, whatever the other file holds. An entry in either file counts the same way, and if both files call the script, say there are two local registrations, and that the script must stay for as long as either entry calls it. In either file, `"disableAllHooks": true` is reported: hooks are switched off there, the drift check will not run until that is removed, and the hook is never described as running or active. Only these two project files are read; say that a user-level settings file can switch hooks off too and is not checked.
- `wired`: `.claude/hooks/icm-drift-check.sh` exists and a `PostToolUse` command in at least one of those files references `.claude/hooks/icm-drift-check.sh` at that exact path (case and location must match). If the other file has a command that names `icm-drift-check.sh` at some other path, `L` is still `wired` and the row does not change. Report that entry beside the outcome: name the file it is in and the mismatch, say that it calls a script that is not at that path and so does nothing, and say that this step has not changed it. Never list a registration you read as "not found".
- `broken`: no file is wired as above, and at least one of them has a command naming `icm-drift-check.sh`, but not at that exact path, or the script is not there. A mismatch means the hook is wired to a script that will not run, and the failure is silent: no error, the check simply never fires.
- `absent`: neither file exists or names `icm-drift-check.sh`. A stray, unwired script file counts as absent, and you mention it.

**Outcomes.** Find the row for `P` and `L`:

| `P` | `L` | This step | What you tell the builder |
|---|---|---|---|
| `files` | `absent` | Continues | The plugin registers the hook. Name the `hooks.json` and the script you checked. No local hook files exist or are needed. Nothing was written. |
| `none` | `wired` | Continues | The kit copy registers the hook, at the path you checked. Then say what you looked at for a plugin and did not see, as an observation and not a conclusion (when this skill is a kit copy: no plugin copy of this kit shows in this session's list of skills and commands, and the plugin registry cannot be checked from here). Then add one standing sentence: if a plugin that bundles this kit is ever enabled for this project as well, the check may run twice per edit; nothing should be removed until the duplicate-hook test has been run, and the builder can ask any session to load this skill and give them that test. The test itself is not given on this row, because nothing here is known to be running twice. Never call this outcome a single, sole or only registration, and never say that no plugin is present. |
| `files` | `wired` | Continues, **with a double-registration warning** | See the warning below. |
| `listed` | `wired` | Continues | The kit copy registers the hook, at the path you checked; that much was read from files. Then give the plugin note below. Do not give the double-registration warning, do not say the plugin registers the hook, and do not tell the builder to remove anything except through the duplicate-hook test given in the note. Never call this outcome a single, sole or only registration either. |
| `files` | `broken` | Continues | The plugin registers the hook. The local entry points at a script that is not there (name the mismatch, and which settings file it is in). The local entry is not repaired. In a project shared with anyone who does not have the plugin, for example through a Git repository, it is not removed either: those people need it corrected, not taken out, and that is for whoever looks after the shared settings. In a project nobody else uses, it may be removed only this way: remove that one entry, start a new session, run step 1 of the duplicate-hook test, and expect exactly one directive naming the test file; if none arrives, put the entry back and run step 1 again (one now means that entry was the one running; none again means no drift check is running at all, which is a separate problem to report); then have the test row deleted. |
| `none` | `absent` or `broken` | **Stops before Step 4** | See the stop message below. |
| `listed` | `absent` or `broken` | **Stops before Step 4** | The stop message below, including its item 6 or item 7, whichever applies. Do not say the plugin registers the hook: that was not checked. When `L` is `broken`, do not tell the builder to remove the local entry; which fix they choose decides that. |

Five rules hold across the table:
- This step continues only on evidence read from files: `P` is `files`, or `L` is `wired`. It stops in every other case, whether `P` is `none` or `listed`.
- `listed` never changes what this step does. It never makes this step continue, never counts as the plugin registering the hook, and never leads to the double-registration warning. On `listed` evidence the only thing added to your message is the plugin note, and the only removal you may mention is the one inside the duplicate-hook test.
- This step never writes, repairs, moves or deletes a hook file or a settings entry, and it never offers to. Do not ask whether the builder would like you to remove, repair or copy anything, here or in Step 4. It verifies and reports; any change is the builder's to make after this stage.
- This step never claims a single registration it could not check, and on the `none`, `wired` row it could not: seeing no plugin copy in your list of skills and commands is not a check of the plugin registry. On that row, nothing in your message, including a heading or a summary label, may say or imply that there is one registration, that the check runs once per edit, or that no plugin is present. Report what you looked at and did not see, then give the standing sentence. `listed` is always labelled as identified from the session's command list or the builder's answer rather than from files. In the stop message, say that no plugin registration was found, never that none exists.
- **Rule R.** No sentence in this step may tell or permit the builder to remove, delete, unwire or replace a local hook script, or a settings entry that calls it, unless the same passage makes that conditional on the duplicate-hook test and carries all of its safeguards. The exception is the `files`, `broken` row, which carries its own check, and the correction of a broken entry in stop item 4, which changes one command and is checked by step 1 of the test. In a project shared with anyone who does not have the plugin, no sentence may tell or permit the builder to take a hook entry out of `.claude/settings.json` or to delete `.claude/hooks/icm-drift-check.sh`, test or no test: the advice there is to keep the kit copy and turn the plugin off for that project. Reading a registration from a file shows it is written down, not that it runs.

**The duplicate-hook test.** Give this to the builder in full, opening paragraph included, whenever this step tells or permits the builder to remove local hook wiring, and never do that without it. Two places name the test without giving it, because neither tells the builder to remove anything: the standing sentence on the `none`, `wired` row, and the "two or more" result in stop item 4. Both send the builder to ask for it. The builder runs it in an ordinary session after this stage. This step does not run it.

**Shared project first.** Before step 1, settle one thing: is this project shared with anyone who does not have the plugin, for example through a Git repository that other people work in? If it is, or you cannot tell, the hook files in `.claude/` are those people's only drift check, and this test takes nothing out of `.claude/settings.json` and deletes no script. Where steps 3 and 5 say "shared project", do that and nothing more.
1. Ask the session to add one deliberately stale row to the routing table in `CLAUDE.md`, naming a file that does not exist (for example `references/hook-test.md`), in a single edit, and to make no other change and act on no directive until it has said how many `DRIFT-1a` directives naming that file arrived after that one edit. Directives naming any other file do not count.
2. One: the check is not running twice. Remove nothing. None: no drift check is running at all, which is a different problem. Remove nothing.
3. Two or more: the check is running more than once. Change one thing only. Shared project: keep the kit copy and turn the plugin off for this project. Ask a session to set `"enabledPlugins": {"<plugin-name>@<marketplace>": false}` in `.claude/settings.local.json`, with the plugin's name as `/plugin` shows it. That file holds your own settings for this project and is not normally shared, so nobody else's setup changes. Leave `.claude/settings.json` and the script exactly as they are. A project nobody else uses: remove one `PostToolUse` entry that calls `.claude/hooks/icm-drift-check.sh`. Take it from `.claude/settings.local.json` if that file has one, otherwise from `.claude/settings.json`, and note which file it came from. Leave the script and the rest of that file as they are.
4. Have the test row deleted, start a new session, and run step 1 again with the same file name.
5. Exactly one: the registration that is left is running. Shared project: stop here and delete nothing. The script and its entry in `.claude/settings.json` stay, because other people's drift check depends on them. A project nobody else uses: do not delete the script yet. Look in `.claude/settings.json`, in `.claude/settings.local.json` and in your user-level settings for any entry that still calls `.claude/hooks/icm-drift-check.sh`. If there is one, or you cannot tell, leave the script where it is: that entry is the registration left and it needs the script. Only when no settings file calls it is the script unused, and it can then be deleted. None: the registration that was left is not running. Undo the one change made in step 3, and nothing else: put the entry back in the file it came from, or turn the plugin back on. Two or more: another registration exists. Look in `.claude/settings.local.json`, in user-level settings, and for a second plugin that bundles this kit, and find it before removing anything else.
6. Have the test row deleted.

**The double-registration warning** (only when `P` is `files` and `L` is `wired`) **must say:**
1. Both registrations were read from files, so the check is very probably running twice on every Write or Edit, in words a non-developer can follow (for example, every edit gets checked two times and any drift report appears twice). Reading the files does not show that both run.
2. How to confirm it, and what to change safely if it is confirmed: the duplicate-hook test, given in full, opening paragraph included.
3. Which registration stays depends on who uses the project, as the test says: in a project nobody else uses, the plugin's; in a project shared with people who do not have the plugin, the kit copy's, with the plugin turned off for that project.
4. This step has removed nothing.

**The plugin note** (whenever `P` is `listed`) **must say:**
1. What you saw and where it came from: the namespaced entries, named, from this session's list of skills and commands, or that the builder said the kit was installed as a plugin. Say that this is weaker evidence than reading the plugin's files: it does not show that the plugin is this kit, that it is enabled for this project, or that its hook runs.
2. When `L` is `wired`: that the drift check may therefore be running twice on every Write or Edit, that this step could not tell, and that nothing should be removed yet.
3. When `L` is `wired`, how the builder finds out is the duplicate-hook test, given in full.
4. That this step has removed nothing and written no hook file.

**The stop message must say:**
1. What was looked for and not found, each item named (the plugin's `hooks/hooks.json` entry and script, and the local `.claude/hooks/icm-drift-check.sh` and its `.claude/settings.json` entry).
2. The two fixes, each labelled with the install mode it applies to: install or update a plugin that bundles this kit (a plugin built to this kit's layout registers the hook itself, and this step confirms that when it is run from the plugin); or copy the kit's `hooks/icm-drift-check.sh` to `.claude/hooks/icm-drift-check.sh` and add the kit's `PostToolUse` entry from its `hooks/settings.json` to `.claude/settings.json` (the kit's `INSTALL.md`, Step 1). An existing `.claude/settings.json` is added to, never replaced whole.
3. A warning that if a plugin that bundles this kit is already installed and enabled for this project, the builder should not copy the hook as well, or the check will run twice. The way to confirm the plugin's registration is the plugin fix in item 2: in a new session, have the plugin's own copy of this skill loaded by its listed name and governance injection run. Do not point the builder at a command of the plugin: none of them runs this step in a folder that already has a `CLAUDE.md`.
4. When `L` is `broken`, the exact mismatch (what the settings file names, against what is expected), and what the kit-copy fix in item 2 means for that entry: correct that one command so that it calls `.claude/hooks/icm-drift-check.sh` as the kit's `hooks/settings.json` does, and change nothing else in the file. Do not add a second entry beside the broken one. Then, in a new session, run step 1 of the duplicate-hook test and read the count, because each result means something different. Exactly one directive naming the test file: the corrected entry is running. None: it is not running. Check that the script is at `.claude/hooks/icm-drift-check.sh` and that no settings file has `"disableAllHooks": true` (a user-level settings file can switch hooks off too), and run the sync command by hand until a directive does arrive. Two or more: another registration is running as well. Remove nothing, and ask a session to load this skill and give the duplicate-hook test. Whatever the result, have the test row deleted afterwards. A builder who is using the plugin leaves the broken entry alone until the plugin's registration has been confirmed.
5. That no substitute hook was written. Do not write one from memory: this skill does not carry the hook's content, the kit and the plugin do.
6. When `P` is `listed` because of entries in your list of skills and commands: items 1 and 4 of the plugin note. Then that the plugin fix in item 2 is the one to try first, and how: in a new session, ask for the plugin's own copy of this skill to be loaded by its listed name, and for governance injection to be run. Give that name exactly as your list shows it, and say that it is the plugin's copy and not the one in this project. Run from the plugin, this step can read the plugin's hook files. Do not name the plugin's `project-start` command as a way to do this: that command is for empty folders and stops at any folder that has a `CLAUDE.md`. Then that the kit-copy fix in item 2 is for a builder who is not using the plugin.
7. When `P` is `listed` only because the builder answered "plugin" and this skill's own folder could not be determined: do not give item 6. Say that this session could not tell which folder the skill was loaded from, so it could not read the plugin's hook files, and that a session can normally tell. Say that the governed blocks are in place and that only the hook check and the final summary are not done. Give the way forward: start a new session, load this skill by its listed plugin name so that its folder is known, and run governance injection again. Add that the builder can see whether a drift check is running at all with step 1 of the duplicate-hook test: one directive naming the test file means one is running.

---

### Step 4: Final self-check and summary

- Confirm all four governed blocks are present in CLAUDE.md in the correct order.
- Confirm `inputs/` exists and is in the routing table. Confirm `_templates/`, where the archetype overlay calls for it, exists and is in the routing table too.
- Confirm the hook registration outcome recorded in Step 3 (the Step 3 row that applied) and that nothing in this stage wrote, repaired or removed a hook file or a settings entry.
- Confirm `specs/` contains at least one spec file (or is empty with a note if Stage B was skipped).

Tell the builder:
- What was injected.
- How the drift hook is registered, repeating what Step 3 told the builder for the row that applied, with its standing sentence, warning or plugin note intact, and saying what was checked in plain words. Never show the builder this skill's internal names: `P`, `L`, `files`, `listed`, `none`, `wired`, `broken`, `absent`, or a reference to a table row. Add no claim that Step 3 did not make: the kit-copy outcome is never summarised as a single or only registration. Also say that this stage wrote no hook file.
- The ladder in force and how to change it. Read the ladder line in the root `CLAUDE.md`. If it names a ladder, say so and that this workspace's line set it. If it says `kit default`, read the `Active ladder:` line in `./models.config.md` (relative to this skill's own directory) and say that ladder is in force as the kit default. If there is no line, the workspace was generated before 0.6.3: say so, say that the kit default is in force until a line is added, and say that the builder can ask a session to load this skill and add the ladder line, naming the ladder they want. Then say: the line can be changed to `standard`, or to any ladder that file names, by editing that one line in `CLAUDE.md`; the change stays in place through plugin updates; and if the account cannot use the model that `top` resolves to, work routed to `top` is refused until the line is changed. This skill text itself names no model.
- Next step: "Begin by reading CLAUDE.md, then CONTEXT.md. Run the sync command after your first working session to check for any drift the hook did not catch." On a plugin install, give the sync command under the plugin name this skill was loaded under, with the real name filled in (`/<name>:icm-sync`); on a kit copy, give `/icm-sync`. Never show the builder the literal text `<plugin-name>`.

---

## Sync mode

### Step 1: Locate the workspace root

Confirm the working directory contains a `CLAUDE.md`. If it does not, say:
> "This does not look like an ICM workspace. There is no CLAUDE.md here. Run `/project-start` to create one, or navigate to your workspace root and run `/icm-sync` again."

---

### Step 2: Read the workspace

Read in this order:
1. `CLAUDE.md` -- routing table, layer model, naming conventions.
2. `CONTEXT.md` -- current workspace state.
3. All stage CONTEXT.md files (5-layer) or all workspace folder structure (3-layer).

Do not read `output/` or `_archive/` folders unless a drift check requires it.

---

### Step 3: Run drift checks

Read `./references/drift-rules.md` in full before running checks.

Check all eight drift patterns in order:
1. Routing/filesystem mismatch (1a stale entries -- Critical; 1b undocumented files -- Medium)
2. Dead MD-to-MD links (High)
3. Naming-convention violations (Low/Medium)
4. Empty stage outputs (Medium)
5. Missing CONTEXT.md in stage folders (High)
6. Stale references in Inputs tables (High)
7. Archived files in active folders (Medium)
8. Layer 3 changes not propagated (Medium)

Collect all findings before reporting. Do not fix anything yet.

**Periodic health check: the walk test.** The eight drift patterns above catch structural mismatches between routing and the filesystem; they do not catch a workspace that is technically correct but hard for a cold session to orient in. Periodically, particularly when a builder reports the workspace feels hard to find things in even though drift comes back clean, also run the walk test from `./references/walk-test.md` and report its result alongside the drift findings. This does not need to run on every single `/icm-sync` call.

---

### Step 4: Report findings

Present findings prioritised by severity (Critical first, then High, Medium, Low). For each finding:
- Name the drift pattern.
- State the file and location.
- Show the fix proposal.
- Ask: "Apply this fix? [YES / NO / SKIP]"

Collect the response before showing the next finding.

---

### Step 5: Apply confirmed fixes

For each finding where the builder said YES:
- Apply the fix exactly as proposed.
- If the fix requires updating a routing table, update it in the same step.
- Do not make unrequested changes alongside the fix.

After all fixes are applied, summarise: number fixed, number skipped, number declined. Tell the builder to run `/icm-sync` again after any major workspace changes.

---

## References (bundled)

- `./references/question-protocol.md` -- seven question groups, AskUserQuestion phrasing, free-form fallback.
- `./references/decision-logic.md` -- layer model and archetype mapping, confidence tiers, caveat boilerplate.
- `./references/maintenance-protocol.md` -- canonical maintenance protocol text for every CLAUDE.md.
- `./references/drift-rules.md` -- eight drift patterns, detection cues, severity, fix proposals.
- `./references/naming-conventions.md` -- naming rules enforced and embedded.
- `./references/walk-test.md` -- the four-check walk test (cold orientation, stage contract completeness, derived status, no content payload in routing files) and the token-budget targets it checks against.
- `./templates/three-layer/` -- templates for the 3-layer model (governed: four blocks included).
- `./templates/five-layer/` -- templates for the 5-layer model (governed: four blocks included).
- `./templates/governance/` -- standalone governance block templates for injection mode. This, plus `./references/maintenance-protocol.md` for the maintenance block, is the canonical source for governed-block content; see Governance-injection mode Step 1.
- `./archetypes/*/overlay.md` -- seven archetype overlays.
- `./models.config.md` -- tier-to-alias bindings (top/mid/light). The only file with model IDs.

---

## Hard rules (always apply)

- The skill may decline to build. If the Exit ramp check (init mode Stage C, Step 0) finds the work has not actually repeated, or fits in a single saved prompt or a single skill, say so, name the smaller alternative, and stop before the existing-CLAUDE.md check or the question protocol run. A decline is a correct outcome, not a failure.
- Never write files before the builder has confirmed the plan (init mode).
- Never overwrite an existing file without explicit per-file builder confirmation.
- In init mode, emit the Archetype caveat paragraph when confidence is medium, low, or by-elimination. Suppress it when confidence is high.
- Always embed the maintenance protocol verbatim. Never paraphrase or abbreviate it.
- Always run the self-check after init: confirm every routing table path resolves to an existing file (placeholder patterns excepted; see init mode Step 4).
- Always run the walk test after init (see `./references/walk-test.md`), immediately after the self-check and before governance injection. The self-check proves the workspace is not broken; the walk test proves it is navigable. They answer different questions and neither replaces the other.
- Always create `inputs/` and route it. No workspace leaves init mode without `inputs/`.
- Model IDs appear only in `./models.config.md`. Tiers are named top, mid, and light everywhere else.
- The four governed blocks must appear in CLAUDE.md in this order: maintenance protocol, stance, anti-AI, tiering.
- No mode of this skill changes the value on a workspace's ladder line. Init mode and governance injection write it as `kit default` when they create the block, and adding the line to an older workspace writes the value the builder asked for (see Mode selection). After that the value is the builder's. A builder who asks a session to change it is asking for an ordinary edit to `CLAUDE.md`, and nothing in this skill forbids that edit.
- UK English throughout all generated files. No em dashes.
