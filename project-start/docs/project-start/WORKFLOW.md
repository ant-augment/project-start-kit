# project-start workflow

This document describes the runtime flow from the moment the builder runs `/project-start` to the moment the governed workspace is ready. It is written for someone who has installed the kit, either by copying `bootstrap-kit/` into a project or as a plugin that bundles it, and is about to run the command for the first time. Where the two routes differ, this document says so; plugin users type the namespaced command (`/<plugin-name>:project-start`).

---

## Prerequisites

Pick one route, never both.

- **Kit copy:** you have copied `bootstrap-kit/` into an empty project folder, with the hook at `.claude/hooks/icm-drift-check.sh` and `.claude/settings.json` (the only supported location for a kit copy; the hook is invoked via `sh`, so no executable bit is required).
- **Plugin:** a plugin that bundles this kit is installed and enabled. It supplies the commands, the skills and the hook registration, so nothing is copied into the project. Run `/<plugin-name>:project-start`.
- Either way, you have an active Claude Code session in the project folder.
- Either way, nothing has to be chosen before the run. The kit ships with its fable ladder as the default, and Stage D's summary names the ladder in force and how to change it. A workspace chooses its own ladder on one line in its root `CLAUDE.md`, and that lasts through plugin updates. An account without `fable` should set that line to `standard` before the first working session. The kit default lives in the `icm-architect` skill's `models.config.md`, which on a plugin install sits inside the plugin and is put back by each update. `README.md`, "Before the first run", says how.

If you have not copied the kit yet, `bootstrap-kit/INSTALL.md` is the kit-copy route's file. It is not part of a plugin, so a plugin reader will not find it in the install.

---

## Stage A: adversarial discovery interview

`/project-start` loads the `project-scoping` skill and runs it in **interview mode**.

The skill asks about eight topics in order:

1. **Project type.** What are you building? The skill accepts any project type.
2. **Primary outcomes.** What does success look like for each deliverable?
3. **Non-goals and risks.** What is explicitly out of scope? What could go wrong?
4. **Tackling flow.** How do you intend to approach the work (e.g. brand first, then website, then video)?
5. **Reference material.** What background material should always be available (brand guidelines, voice guide, briefs)?
6. **Integrations.** Any third-party tools, APIs, or MCP servers to wire in?
7. **English variant.** UK, US, AU, or other? This fills the anti-AI block's variant placeholder.
8. **Multi-deliverable confirmation.** If the brief covers more than one deliverable, the skill names them and asks: "One spec per deliverable, or one combined spec?" Your answer drives Stage B.

**Adversarial behaviour.** The skill is designed to push back on vague answers. If you say "I want a nice website", it will ask "What makes it nice? Who is it for? What does the visitor do on it?" It challenges answers once. If you give a second vague answer, it records it as-is with a flag in the interview transcript.

**Output.** The transcript is written verbatim to `setup/interview.md`. This is the handoff artefact; nothing else is written in Stage A.

---

## Stage B: spec authoring

The `project-scoping` skill switches to **spec-authoring mode**.

Using the interview transcript, the skill drafts one spec document per deliverable (or one combined spec if you confirmed single-scope in Stage A).

Each spec contains five sections:
- **Goal.** One or two sentences stating what this deliverable is for.
- **Scope.** What is included and what is explicitly excluded.
- **Success criteria.** How you will know the deliverable is done.
- **Deliverables.** The specific outputs (files, artefacts, decisions).
- **Non-goals.** What this spec does not cover, repeated explicitly.

The skill presents the draft specs to you. You can request changes. When you confirm, the specs are written to `specs/`. Confirmation is required before Stage C begins.

---

## Stage C: workspace scaffold

`/project-start` loads the `icm-architect` skill and runs it in **init mode**.

The skill reads `setup/interview.md` to pre-fill its questionnaire answers. It proposes:

- **Layer model.** 3-layer (single ongoing space) or 5-layer (sequential stages). The rationale is shown.
- **Archetype.** One of seven options based on your project type. The rationale is shown.
- **Workspace or stage names.** Derived from the archetype and your interview answers.
- **Reference files to seed.** Based on the reference material you named in Stage A.

The skill waits for your confirmation (Group 7 of the question protocol) before writing any files.

After confirmation, files are written in this order:

1. `setup/questionnaire.md`
2. Root `CLAUDE.md` (from the appropriate template, fully substituted, maintenance protocol verbatim)
3. Root `CONTEXT.md`
4. `REFERENCES.md` or `references/` folder (3-layer), or stage folders (5-layer)
5. `inputs/` folder (always created, always routed in `CLAUDE.md`)

The skill performs a self-check after writing: every path in the routing table resolves to a file.

---

## Stage D: governance injection

Still within the `icm-architect` skill, governance injection runs automatically after the scaffold self-check.

The four governed blocks are injected into the root `CLAUDE.md` in this order:

1. **Maintenance protocol.** The canonical five rules (verbatim from `references/maintenance-protocol.md`). Already placed by the template; injection confirms it is present and intact.
2. **Stance block.** Neutral, no flattery, devil's advocate, co-partner. Injected from `templates/governance/stance-block.md`.
3. **Anti-AI writing block.** Em-dash ban, hype-word blacklist, no "just/simply", English variant filled from your Stage A answer. Injected from `templates/governance/anti-ai-block.md`.
4. **Model-tiering block.** Task classes per tier (top, mid, light) plus auto-delegate instruction. Injected from `templates/governance/tiering-block.md`.

Hook registration is verified, not written. Stage D works out where the skill is running from. On a plugin install it checks the plugin's `hooks/hooks.json` and script; on a kit copy it checks that `.claude/hooks/icm-drift-check.sh` exists and `.claude/settings.json`'s `PostToolUse` command points at it at that exact path (both came from the Step 1 copy in `INSTALL.md`, before `/project-start` ever ran). If it reads both registrations from files (it is running from the plugin and the project also has a wired kit copy), Stage D carries on but warns that the check is very probably running twice on every edit. Reading both registrations from files shows that both are written down, not that both run, so Stage D gives the builder the duplicate-hook test in full (see "Installing the hook twice" below) rather than naming the local copy for removal outright; it removes nothing itself and does not offer to. Stage D stops, and writes no substitute hook, when it can read neither registration from files; its message then names both fixes, labelled by install mode. From a kit copy it cannot read a plugin's files, so it looks at the session's own list of skills and commands, or asks you. What it sees there is weaker evidence and never decides the outcome: Stage D does not continue on it, does not say the plugin registers the hook, and does not tell you to remove the local wiring. It tells you how to check instead: the duplicate-hook test, in full. Stage D also reads `.claude/settings.local.json` as well as `.claude/settings.json`, and reports `"disableAllHooks": true` in either, because hooks are then switched off and the drift check will not run. A user-level settings file can switch hooks off too and is not checked.

The closing summary also names the ladder in force for the workspace and how to change it. Stage D never changes the workspace's ladder line; it is written as `kit default` when the block is created and only the builder edits it afterwards.

The skill writes the `specs/` folder contents if not already written.

Final confirmation message lists all files created, the layer model and archetype chosen, and next steps.

---

## Auto-sync hook behaviour

After Stage D, the `icm-drift-check.sh` hook runs automatically after every `Write` or `Edit` tool call, but only in a workspace it recognises as an ICM workspace, and only against the file the write touched.

**Scope gate (as of 0.5.0).** Before any check runs, the hook looks for at least one of three structural markers: a `## Routing table` heading in the root `CLAUDE.md`, at least one `NN_*` stage folder, or at least two of the four governed block headings. Every workspace this pattern generates satisfies at least the first two by construction. If none of the three markers is present, the folder is not treated as an ICM workspace and the hook exits without emitting anything, including no skip notice: this is what keeps the hook out of ordinary Claude Code projects that happen to have a `CLAUDE.md`.

The hook checks four structural drift patterns:

1. **Stale routing entry.** A path in the `CLAUDE.md` routing table does not exist on disk. This check depends on the routing section being headed exactly `## Routing table`; if that heading is not found but the workspace is otherwise in scope, the hook reports `DRIFT-1a-SKIPPED` instead of silently reporting nothing, so a missing or renamed heading is visible rather than indistinguishable from a clean pass. A routing entry containing a `<placeholder>` segment, such as `brands/<brand>/links.md`, stands for one file per brand and is skipped rather than reported as missing.
2. **Undocumented new top-level file.** A file or folder exists at the workspace root but is not documented as a path in the `## Routing table` or `## Folder structure` section specifically; a mention anywhere else in `CLAUDE.md`, such as ordinary prose, does not count. If neither section heading is found, the hook reports `DRIFT-1b-SKIPPED` for the same reason as 1a above.
3. **Dead MD link.** A `.md` file contains a link to another `.md` file that does not exist. Link syntax inside fenced code blocks (backtick or tilde, tracked by fence length so a longer fence containing a shorter same-character run does not close it early) and inside inline code spans is excluded, as is any target listed in an optional root `.icm-drift-ignore` file.
4. **Missing stage `CONTEXT.md`.** A numbered stage folder (`NN_*`) exists but has no `CONTEXT.md`.

**Per-write scope, not a workspace sweep.** The hook implements the four checks above once for the whole workspace scanned on every write, once per write, but reports only the damage attributable to the write that triggered it: a stale routing entry when you just edited `CLAUDE.md` (or the entry names the file you just wrote), an undocumented root entry when you just created it, a dead link only in the file you just wrote, and a missing `CONTEXT.md` only for the stage folder you just wrote into. Anything else the checks find elsewhere in the workspace is real drift, but it is not named; at most one summary line reports a count and points at `/icm-sync`. This is the change that took the hook from reporting on every unrelated file on every write to reporting only what the current write actually did.

When the hook detects any attributable drift, it emits a fix directive to the session. The directive names the specific file and proposes the fix. The session applies the fix immediately in the same tool call sequence.

**The hook does not fix things silently.** It emits a directive and the session acts on it. You can see what it found.

**What the hook does not catch.** Semantic drift patterns require human or model judgement and are not amenable to shell checking:
- Whether a Layer 3 reference file change has been propagated to downstream stages.
- Whether naming conventions have been violated in file content (as opposed to file names).
- Whether a stage CONTEXT.md's Inputs table still accurately reflects the current reference files.
- Workspace-wide dead-link coverage: the hook only ever scans the file the current write touched, so a stale link elsewhere in the workspace is real drift that only `/icm-sync` will surface.

For these patterns, run `/icm-sync`. It runs all eight drift checks including the four semantic ones, unattributed and workspace-wide, because it has no single write to scope to.

**Prose, spelling, and AI-tell rules are permanently out of scope for this hook.** It checks routing correctness and nothing else, and this is a design boundary, not a gap. See `PATTERN.md`'s Known limitations and `references/drift-rules.md` for the same statement and the history behind it.

---

## `/icm-sync`: the manual full-audit fallback

`/icm-sync` loads the `icm-architect` skill in sync mode and runs all eight drift checks. Use it:
- After the first few working sessions, to catch anything the hook missed.
- After any major structural change (renaming stages, adding a track, reorganising references).
- Whenever you suspect semantic drift that the hook cannot detect.

`/icm-sync` proposes fixes discretely. You confirm or skip each one.

---

## Hook output contract

The hook emits `hookSpecificOutput.additionalContext`. This is the only output shape that routes the drift directive into the model's context on the next turn. Plain stdout on exit 0 is shown to the user's terminal only, and does not reach the model. Whether a given installed copy still does this must be confirmed by running it against a synthetic payload; see `tests/verification-checklist-icm-drift-hook-scope.md` in the forge copy of this pattern for the exact command.

Shell hooks catch structural drift plus nothing else, permanently: no prose, spelling, or AI-tell rule will be added to this hook, however convenient it would be as a delivery mechanism (see `PATTERN.md`'s Known limitations for the history). The four checks (stale routing entry, undocumented top-level file, dead MD link, missing stage CONTEXT.md) are amenable to mechanical shell inspection, and as of 0.5.0 are also scoped to a workspace with a positive ICM marker and attributed to the write that triggered them, per the Auto-sync hook behaviour section above. Semantic patterns remain with `/icm-sync`, which also carries workspace-wide dead-link coverage since the hook only ever scans the file in hand:
- Whether a Layer 3 reference file change has been propagated to downstream stages.
- Whether naming conventions have been violated in file content (not just file names).
- Whether a stage CONTEXT.md's Inputs table still accurately reflects the current reference files.
- Whether a dead MD link exists anywhere in the workspace outside the file most recently written.

Run `/icm-sync` periodically or after any major structural change.

---

## Common mistakes

**Running `/project-start` in a non-empty folder.** The skill will warn you and ask whether to scaffold alongside existing files or cancel. It will not overwrite anything without explicit confirmation.

**Skipping the interview.** The `/project-start` command requires running Stage A before Stage C. You cannot jump straight to scaffolding. If you already have specs, use `/icm-init` directly.

**Not confirming the plan.** The `icm-architect` skill will not write a single file until you reply YES to the plan in Group 7. Silence is not confirmation.

**Leaving the English variant blank.** If you skip the English variant question, the anti-AI block will contain a placeholder. Fill it in manually before your first working session, or run `/project-start` again with a clearer answer to the variant question.

**Installing the hook twice.** If a plugin that bundles this kit is enabled, its hook is running, and the project also has the copied hook wired in `.claude/settings.json`, every Write or Edit is checked two times and any drift report appears twice. Confirm that before changing anything. An enabled plugin does not show that its hook runs, and reading both registrations from files shows only that both are written down, not that both run. Removing the local wiring when the plugin's hook does not run leaves the workspace with no drift check and no error. Run this test in an ordinary session:

**Shared project first.** Before step 1, settle one thing: is this project shared with anyone who does not have the plugin, for example through a Git repository that other people work in? If it is, or you cannot tell, the hook files in `.claude/` are those people's only drift check, and this test takes nothing out of `.claude/settings.json` and deletes no script. Where steps 3 and 5 say "shared project", do that and nothing more.
1. Ask the session to add one deliberately stale row to the routing table in `CLAUDE.md`, naming a file that does not exist (for example `references/hook-test.md`), in a single edit, and to make no other change and act on no directive until it has said how many `DRIFT-1a` directives naming that file arrived after that one edit. Directives naming any other file do not count.
2. One: the check is not running twice. Remove nothing. None: no drift check is running at all, which is a different problem. Remove nothing.
3. Two or more: the check is running more than once. Change one thing only. Shared project: keep the kit copy and turn the plugin off for this project. Ask a session to set `"enabledPlugins": {"<plugin-name>@<marketplace>": false}` in `.claude/settings.local.json`, with the plugin's name as `/plugin` shows it. That file holds your own settings for this project and is not normally shared, so nobody else's setup changes. Leave `.claude/settings.json` and the script exactly as they are. A project nobody else uses: remove one `PostToolUse` entry that calls `.claude/hooks/icm-drift-check.sh`. Take it from `.claude/settings.local.json` if that file has one, otherwise from `.claude/settings.json`, and note which file it came from. Leave the script and the rest of that file as they are.
4. Have the test row deleted, start a new session, and run step 1 again with the same file name.
5. Exactly one: the registration that is left is running. Shared project: stop here and delete nothing. The script and its entry in `.claude/settings.json` stay, because other people's drift check depends on them. A project nobody else uses: do not delete the script yet. Look in `.claude/settings.json`, in `.claude/settings.local.json` and in your user-level settings for any entry that still calls `.claude/hooks/icm-drift-check.sh`. If there is one, or you cannot tell, leave the script where it is: that entry is the registration left and it needs the script. Only when no settings file calls it is the script unused, and it can then be deleted. None: the registration that was left is not running. Undo the one change made in step 3, and nothing else: put the entry back in the file it came from, or turn the plugin back on. Two or more: another registration exists. Look in `.claude/settings.local.json`, in user-level settings, and for a second plugin that bundles this kit, and find it before removing anything else.
6. Have the test row deleted.

In a project nobody else uses, the plugin's registration stays throughout and the local wiring is what goes. In a project shared with people who do not have the plugin, it is the other way round: the kit copy stays, committed files are not touched, and the plugin is turned off for that project in your own `.claude/settings.local.json`.

**Placing the kit-copy hook somewhere other than `.claude/hooks/`.** (Kit copy only.) The hook is invoked as `sh "$CLAUDE_PROJECT_DIR/.claude/hooks/icm-drift-check.sh"`, so no executable bit is required, but the path in `.claude/settings.json` must match exactly. A hook at the workspace root with `settings.json` still pointing at `.claude/hooks/` (or vice versa) fails silently: no error, the check simply never fires.

**Forgetting to update `models.config.md`.** When a new model releases or an old one is deprecated, open `models.config.md` and update the alias column. No other file needs changing. Tiers are always named by capability (top, mid, light) everywhere else. On a kit copy the file is at `.claude/skills/icm-architect/models.config.md`. On a plugin install it is inside the plugin, in the `icm-architect` skill's folder, and a plugin update replaces it. To find the copy in use, ask a session to load the `<plugin-name>:icm-architect` skill, run none of its modes, and report the line it is given that begins `Base directory for this skill:`. The ladder choice for one workspace is not in that file: it is the ladder line in the workspace's root `CLAUDE.md`, which an update does not touch.
