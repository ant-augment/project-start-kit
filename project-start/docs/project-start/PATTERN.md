---
name: project-start
description: >
  Bootstrap kit for brand-new projects: runs an adversarial discovery interview, authors one
  spec per deliverable, and scaffolds a governed ICM workspace whose CLAUDE.md carries the
  maintenance protocol, stance, anti-AI writing rules, and model-tiering, with a PostToolUse
  hook that self-heals routing drift (emits additionalContext to the session). Supersedes
  icm-init for new projects. Use it at the very start of a new project, before any code.
version: 0.6.4
tags: onboarding, icm, project-setup, model-tiering, governance, hooks
---

# project-start

## When to use

Use this pattern when starting a brand-new project of any kind in an empty or near-empty folder, before any `CLAUDE.md` or workspace structure exists. The pattern covers any project type: branding, marketing, a launch video, a custom web application, a research pipeline, or a multi-deliverable combination.

The pattern runs an adversarial discovery interview, authors one or more spec documents, and scaffolds a fully governed ICM workspace whose `CLAUDE.md` already carries a maintenance protocol, a stance block, an anti-AI writing block, and model-tiering rules, and a drift-check hook whose registration is confirmed (by the plugin or the kit copy) from the first session. Stage D confirms the hook; it does not install it.

### Attribution

The Interpretable Context Methodology is described in Van Clief and McDermott, *Interpretable Context Methodology: Folder Structure as Agent Architecture*, arXiv:2603.16021. This pattern is an independent implementation of the method's ideas, not the paper's own reference code. `github.com/RinDig/icm-architect` (MIT licence) is the method author's own reference implementation, and the exit ramp, derived stage status, negative inputs, and token-budget guidance in this pattern's bundled `icm-architect` skill were adopted from it. This pattern's own code and prose are released under this project's licence; the cited paper and reference implementation retain their own MIT licence and copyright.

**Do not use this pattern:**
- To migrate an existing populated folder. That is `icm-init`'s `/icm-migrate` job.
- On a healthy ICM workspace that already has a `CLAUDE.md`. Use `/icm-sync` for ongoing drift audits.
- When you already have clear specs and only need the workspace scaffold. The interview phase adds time; skip to Stage C by running `/icm-init` directly if specs are already agreed.

---

## Roles

### Role 1: Interviewer (Stage A)

**Responsibility.** Run an adversarial discovery interview. Challenge vague answers, surface unstated assumptions, and confirm the project type, scope, deliverables, non-goals, reference material, integrations, and the builder's preferred English variant.

**Suggested model.** Sonnet or better. The interview requires reasoning about ambiguity and choosing good follow-up questions.

**Suggested tools.** AskUserQuestion (for discrete choices when available), free-form text fallback.

**Definition of done.**
- [ ] All eight Stage A topics covered: project type, primary outcomes, non-goals and risks, tackling flow, reference material, integrations, English variant, multi-deliverable confirmation.
- [ ] Vague answers challenged at least once before being accepted.
- [ ] Interview transcript recorded verbatim.
- [ ] Multi-deliverable decision made explicit: one spec per deliverable, or one combined spec.

---

### Role 2: Spec Author (Stage B)

**Responsibility.** Convert the interview transcript into one or more spec documents, one per deliverable when the brief is multi-deliverable. Each spec must contain five sections: goal, scope, success criteria, deliverables, non-goals.

**Suggested model.** Sonnet or better. Spec authoring requires synthesis and careful scoping.

**Suggested tools.** Write.

**Definition of done.**
- [ ] One spec file per deliverable (or one combined spec if the builder confirmed single-scope).
- [ ] Each spec contains all five sections.
- [ ] No silent assumptions: any ambiguity surfaced in the interview is resolved or flagged in the spec.
- [ ] Builder confirms the specs before Stage C proceeds.

---

### Role 3: Workspace Architect (Stage C)

**Responsibility.** Scaffold the ICM workspace: choose the layer model (3-layer or 5-layer), choose the archetype, derive workspace/stage names, and write all structural files. Always include a routed `inputs/` folder.

**Suggested model.** Sonnet or better. Layer model and archetype decisions require reasoning about the project's shape.

**Suggested tools.** Write, Read.

**Definition of done.**
- [ ] Layer model chosen and rationale stated.
- [ ] Archetype chosen and rationale stated.
- [ ] All structural files written: `CLAUDE.md`, `CONTEXT.md`, stage files (5-layer), `REFERENCES.md` or `references/` folder (3-layer).
- [ ] `inputs/` folder created and appears in the routing table.
- [ ] `setup/questionnaire.md` written.
- [ ] Every routing table path resolves to an existing file (self-check performed).

---

### Role 4: Governance Injector (Stage D)

**Responsibility.** Inject the four governed blocks into the root `CLAUDE.md` in the correct order, write the `specs/` folder with the authored specs, and confirm the drift hook is registered, either by the plugin that bundles this kit or by the kit copy in the project. This role verifies registration and never writes hook files.

**Suggested model.** Sonnet or better.

**Suggested tools.** Write, Edit.

**Definition of done.**
- [ ] Root `CLAUDE.md` contains the four governed blocks in order: maintenance protocol, stance block, anti-AI block, tiering block.
- [ ] The anti-AI block's English variant placeholder is filled from the interview answer.
- [ ] `specs/` folder exists with one spec file per deliverable.
- [ ] The drift hook is registered by exactly one route: a plugin that bundles this kit (its `hooks/hooks.json` calls the plugin's own copy through `${CLAUDE_PLUGIN_ROOT}`), or a kit copy (`.claude/settings.json`'s `PostToolUse` entry calls `.claude/hooks/icm-drift-check.sh` at that exact path, the only supported location for a kit copy).
- [ ] Registration was verified, not written. If both routes were read from files, the builder was warned that the check is very probably running twice per edit and was given the duplicate-hook test in full, not told to remove the local copy. If a plugin was seen only in the session's list of skills and commands, the builder was told how to confirm it before removing anything.
- [ ] The builder was told the ladder in force for the workspace and how to change it.

---

## Coordination

**Starting condition.** The builder has either copied `bootstrap-kit/` into an empty project folder, or installed and enabled a plugin that bundles this kit, and runs `/project-start` (`/<plugin-name>:project-start` on a plugin install).

**Order of operations.**

1. `/project-start` loads the `project-scoping` skill and runs it in interview mode (Stage A). The skill records the transcript verbatim to `setup/interview.md`.
2. `project-scoping` switches to spec-authoring mode (Stage B). The builder confirms the specs. Specs are written to `specs/`.
3. `/project-start` then loads the `icm-architect` skill and runs it in init mode (Stage C). The architect reads `setup/interview.md` to inform questionnaire answers. It proposes a plan and waits for builder confirmation before writing any files.
4. `icm-architect` runs governance injection (Stage D). The four governed blocks are injected into `CLAUDE.md`. Hook registration is verified (the plugin's, or the kit copy that `INSTALL.md` Step 1 placed), never written.
5. The skill performs a self-check: every routing table path resolves to a file. It then confirms completion to the builder.

**Shared state.** `setup/interview.md` is the handoff artefact between Stage A/B and Stage C/D. It carries the verbatim transcript and a structured summary used by `icm-architect` to pre-fill questionnaire answers.

**Handoffs.**
- Stage A writes `setup/interview.md`. Stage B reads it to author specs.
- Stage B writes `specs/*.md`. Stage C reads the specs to understand deliverable shape.
- Stage C writes all structural files. Stage D edits `CLAUDE.md` to inject the governed blocks.

**Terminating condition.** The root `CLAUDE.md` contains all four governed blocks, all routing table paths resolve, `inputs/` exists and is routed, `specs/` contains at least one spec, and the drift hook is registered, by the plugin or by a wired kit copy.

**Fan-out note.** Subagents cannot spawn subagents in Claude Code. All stage transitions happen in the main session. The command files load the skills; the skills contain all stage logic.

---

## Worked example

See `example/` for a complete walkthrough of a mixed brand, web, and launch-video project.

The example contains:

- `brief.md` -- the vague multi-deliverable brief the builder arrived with.
- `interview.md` -- the verbatim Stage A interview transcript, the primary coordination artefact.
- `specs/` -- three generated specs: one for brand identity, one for the marketing website, one for the launch video.
- `generated-CLAUDE.md` -- the scaffolded root `CLAUDE.md` showing all four governed blocks in order, plus the routed `inputs/` entry.
- `notes.md` -- what worked during the run, what would break in edge cases.

The example uses a tea brand launch (Camellia & Co.) as the project. It demonstrates how a vague brief ("I need a brand, a website, and a video") becomes three distinct specs and a fully governed ICM workspace.

---

## Adapting to a new workspace

This pattern ships as a portable `bootstrap-kit/`. The adaptation guide below assumes you are sitting in an empty project folder in a workspace that does not look like the forge.

**If the kit arrived inside a plugin.**

Skip Step 1 and the settings check in Step 5; the plugin supplies the commands, the skills and the hook. The commands are namespaced: run `/<plugin-name>:project-start` and, later, `/<plugin-name>:icm-sync`. The plugin registers the drift hook itself, so do not also copy the kit's hook into the project, or every check runs twice. The workspace's ladder line, in its root `CLAUDE.md`, lasts through plugin updates. The models config lives inside the plugin and is replaced when the plugin updates, so a kit-default change or rebinding made there is undone by each update, with no error and no message, and has to be checked and repeated. Step 2 says how to find the copy in use. What differs from the steps below: the commands in Steps 4 and 5 take the plugin prefix (`/<plugin-name>:project-start`, `/<plugin-name>:icm-sync`), and `bootstrap-kit/INSTALL.md` is the kit-copy route's file and is not part of a plugin.

**If you are building a plugin that bundles this kit.**

Stage D recognises one plugin layout. A hook registered another way may still fire, but Stage D will not find it and will stop. The plugin must carry the two skills at `skills/icm-architect/` and `skills/project-scoping/`, the two commands in `commands/`, the hook script at `hooks/project-start/icm-drift-check.sh`, and a `hooks/hooks.json` whose `PostToolUse` entry calls that script through `${CLAUDE_PLUGIN_ROOT}`:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "sh \"${CLAUDE_PLUGIN_ROOT}/hooks/project-start/icm-drift-check.sh\""
          }
        ]
      }
    ]
  }
}
```

Do not ship the kit's own `hooks/settings.json` as the plugin's `hooks.json` unchanged. Its command points at `.claude/hooks/` inside the project, which does not exist on a plugin install: the hook would never fire, with no error, and Stage D would find no plugin registration and stop. Hooks declared inline in the plugin's `plugin.json`, or at a custom path, are not recognised by Stage D in this version. After building the plugin, confirm the hook is live before relying on it: in a scratch ICM workspace with no local hook files, ask the session to add one deliberately stale routing row. Exactly one `DRIFT-1a` directive should arrive.

**Step 1: Copy the bootstrap kit (kit copy only).**

Copy the contents of `bootstrap-kit/` into the root of your empty project folder. The kit installs:
- `.claude/commands/project-start.md`
- `.claude/commands/icm-sync.md`
- `.claude/skills/project-scoping/` (with `SKILL.md` and `references/`)
- `.claude/skills/icm-architect/` (with `SKILL.md`, `references/`, `templates/`, `archetypes/`)
- `bootstrap-kit/hooks/icm-drift-check.sh` and `bootstrap-kit/hooks/settings.json`, copied to `.claude/hooks/icm-drift-check.sh` and `.claude/settings.json` respectively -- the only supported location for a kit copy

See `bootstrap-kit/INSTALL.md` for the exact copy commands. That file is the kit-copy route's and is not part of a plugin.

**Step 2: Configure models.**

Nothing has to be chosen before the run. There are two things to know, and the first is the one that lasts.

*The workspace's ladder line.* The generated root `CLAUDE.md` carries one line inside `## Model tiering`: `**Model ladder for this workspace: kit default**`. Its value is `kit default`, or the name of a ladder defined in `models.config.md` (today `standard` or `fable`). A value other than `kit default` decides the ladder for that workspace, whatever the file's `Active ladder:` line says; a value that matches no ladder stops the session rather than falling back. To choose, replace `kit default` with the ladder's name and change nothing else. It is an ordinary edit to a file in the project, not to a file inside a plugin, though a session may still ask before any edit. It lasts through plugin updates, and no stage or command of the kit ever changes it afterwards. If `fable` is not available to your account, set it to `standard` before the first working session, or every task routed to `top` will fail.

*The kit default in `models.config.md`.* The file carries two ladders that map `top`, `mid` and `light` to model aliases, and one line, `Active ladder:`, which is the kit default and governs any workspace whose ladder line says `kit default` (or that has no such line). The kit ships with the fable ladder active; read the file's notes on its cost and data-retention terms. On a kit copy the file is at `.claude/skills/icm-architect/models.config.md` and a change stays as you set it; where a plugin that bundles this kit is enabled for the same project, the project's copy is the one that governs. On a plugin install it sits inside the plugin, at `skills/icm-architect/models.config.md` under the plugin's own folder. A machine can hold more than one copy of that folder (for example the copy Claude Code downloaded and the copy it runs, or an older version's); the skill reads only the copy in the folder it is loaded from. To reach it, start a new session after any plugin update, ask the session to load the `<plugin-name>:icm-architect` skill, to run none of its modes, and to report the line it is given that begins `Base directory for this skill:`. The file is `models.config.md` in that folder. Have the session say the file's full path before it changes anything, and read the `Active ladder:` line back from that same path afterwards: a change to any other copy is not picked up by the skill and gives no error. On a plugin install a change there applies to every project on the machine and is undone by each plugin update, with no error and no message. Claude Code may ask your permission before a session changes that file. Approve it only if the path shown is `models.config.md` in the folder the session reported as `Base directory for this skill:`. Any other path is a different copy: refuse, because a change there has no effect and gives no error. Claude Code may block the change instead, in which case make the one-word change yourself at the path the session reported. This is why a workspace that must never use `fable` should set its own ladder line to `standard` rather than rely on the kit default. No other file needs changing when you update models.

**Step 3: Translate roles if you use agents instead of skills.**

This pattern bundles skills (instruction sets the main session reads and follows) rather than agent files. If your workspace uses `.claude/agents/` files instead, translate each role spec above into an agent system prompt:

- The Interviewer role becomes an `interviewer.md` agent whose system prompt encodes the Stage A protocol from `project-scoping/SKILL.md`.
- The Spec Author role becomes a `spec-author.md` agent.
- The Workspace Architect and Governance Injector roles fold into a single `icm-architect.md` agent whose prompt encodes the Stage C and D procedures.

Each agent's description field should be pushy: state the capability and the trigger condition.

**Step 4: Run the pattern.**

In a new Claude Code session in your project folder, run `/project-start` (`/<plugin-name>:project-start` on a plugin install). The command loads the `project-scoping` skill. You will be interviewed about your project. At the end of Stage B you confirm your specs. At the end of Stage D you have a governed workspace.

**Step 5: Post-install customisation.**

After the first run:
- Fill in the reference files under `references/` with your actual content.
- Review the anti-AI block in `CLAUDE.md` and adjust the hype-word blacklist to your domain.
- Kit copy only: verify `.claude/settings.json`'s `command` references `.claude/hooks/icm-drift-check.sh` at that exact path (no executable bit needed; the hook runs via `sh`).
- Run `/icm-sync` (`/<plugin-name>:icm-sync` on a plugin install) after your first working session to catch any immediate drift.

**Customising the governance blocks.**

The four governed blocks are templates; you own them once they are generated. Common adjustments:
- Stance block: remove the devil's advocate prompt if you prefer a more collaborative tone.
- Anti-AI block: add domain-specific hype words to the blacklist.
- Tiering block: adjust the task-class routing if your project type concentrates work differently across tiers.
- Maintenance protocol: add a Rule 6 if your workspace has a recurring pattern the five existing rules do not cover.

**No forge-specific paths.** The `bootstrap-kit/` has no references to `forge/`, `released/`, `specs/`, `catalog/`, or `retros/`. It has no dependencies on this workspace. Every path in the kit is relative to the destination project root, to the skill's own folder, or, on a plugin install, to the plugin root.

**Step 6: Folder naming migration for existing workspaces.**

This version renames two generated folders: `shared/` becomes `_shared/`, and `archive/` becomes `_archive/`. `_config/` was already prefixed and is unchanged; `references/`, `inputs/`, `specs/`, and `setup/` stay unprefixed on purpose (see `bootstrap-kit/skills/icm-architect/references/naming-conventions.md`'s "Meta-folder convention" section for the rule and the per-folder rationale).

Nothing renames an existing workspace automatically. `icm-drift-check.sh` recognises both `archive` and `_archive` in its exclusion list for this version, so an existing workspace with an unprefixed `archive/` folder is not newly flagged after you upgrade the hook. `shared/` was never on that exclusion list (it has always had to be documented in `## Folder structure` to pass the hook's undocumented-entry check), so an existing workspace continues to pass exactly as it did before. Nothing about this rename requires you to touch an existing workspace.

If you want an existing workspace to match the new convention: rename the folder on disk, update every mention of the old name in that workspace's own `CLAUDE.md` (the `## Folder structure` block and the `## Naming conventions` block's "Archived files" line) in the same session, then run `/icm-sync` to confirm nothing was missed. Doing the rename without the `CLAUDE.md` update, or the reverse, is exactly the routing/filesystem mismatch drift pattern 1 exists to catch. The hook's dual-spelling recognition for `archive`/`_archive` is a grace period, not a permanent guarantee.

**Step 7: Add the ladder line to a workspace generated before 0.6.3.**

Such a workspace has no ladder line, so the kit default governs it. To add one, ask a session to load the `icm-architect` skill and add the ladder line to the workspace, naming the ladder you want (or `kit default`). The skill has a short procedure for exactly this request: it replaces the first paragraph of the workspace's `## Model tiering` section with the opening of `templates/governance/tiering-block.md`, everything above "**Auto-delegate instruction.**", writes the line with the ladder you named, and changes nothing else in the section. The value on the line is yours to change afterwards.

---

## Known limitations

**Shell hook checks routing correctness only, and this is a permanent boundary, not a gap to be closed.** The `icm-drift-check.sh` hook emits `hookSpecificOutput.additionalContext`, so its drift directive reaches the model on the next turn. It checks four structural patterns: stale routing entries, undocumented top-level files, dead MD links, and missing stage CONTEXT.md files. Semantic drift patterns (Layer 3 propagation, naming judgement) are not amenable to shell inspection; run `/icm-sync` for those. **No prose rule, spelling rule, or AI-tell rule will ever be added to this hook, regardless of how convenient it is as a delivery mechanism.** A 0.4.0 draft tried exactly this (a Unicode em-dash check gated on whether `CLAUDE.md`'s prose "said" the ban applied) and was reverted after two rounds of adversarial review, because a mechanical check that decides whether a rule applies by pattern-matching free English cannot be made to fail closed: it went silent in a workspace that genuinely banned the character and switched on in one that permitted it. See `CHANGELOG.md` 0.3.1 for the history. AI-tell checking stays a manual, on-demand process.

**The scope gate disables one automated release-gate check, and that coverage loss is not yet recovered.** The forge's `hook-contract-check.sh` validates a hook's emitted JSON by running it against a synthetic payload in a synthetic workspace. That workspace does not carry any ICM marker, so from 0.5.0 the hook correctly recognises it as out of scope and emits nothing, and the check downgrades from PASS to WARN: it can no longer confirm the envelope parses. The overall gate still reports `fails: 0`, so nothing is blocked, and the envelope was validated by hand at this release. But the automated behavioural validation for this hook is effectively switched off, and that same check previously caught a real shipped JSON-escaping defect in this artifact (see `retros/project-start.md`, v0.2 cycle, lesson 2). Recovering it needs a change to the forge's shared tooling, not to this pattern: the synthetic workspace has to be ICM-shaped. Recorded here rather than left in a conversation, because a coverage gap that only exists in someone's memory is indistinguishable from no gap at all.

**The hook only fires in a workspace with a positive ICM marker, and reports only the write that triggered it.** As of 0.5.0, the hook requires at least one of three structural markers before running anything: a `## Routing table` heading in the root `CLAUDE.md`, at least one `NN_*` stage folder, or at least two of the four governed block headings. Absent all three, an ordinary Claude Code project with an ordinary `CLAUDE.md` is silently out of scope; earlier versions ran an unscoped full-workspace sweep on every Write or Edit in every folder with a `CLAUDE.md`, which is what made the hook loud enough to be ignored. Within scope, each check reports only the routing entries, undocumented root entries, dead links, or missing `CONTEXT.md` files this specific write is responsible for, plus at most one aggregate count of everything else it found elsewhere, pointing at `/icm-sync` for the full audit. This is a deliberate trade-off for signal quality: a stale finding elsewhere in the workspace is real, but it is not named until `/icm-sync` runs.

**Drift check 1a (stale routing entry) requires the routing section in `CLAUDE.md` to be headed exactly `## Routing table`.** Both bundled layer templates satisfy this by construction. A hand-authored `CLAUDE.md` this pattern did not generate, or a workspace where the heading was later renamed, will not: the check reports `DRIFT-1a-SKIPPED` rather than silently checking nothing, but it still cannot detect stale routing entries until the heading matches. There is no heading-name configuration; renaming the section in `CLAUDE.md` back to the exact string is the fix. **Drift check 1b (undocumented root entry) has the equivalent dependency on `## Routing table` or `## Folder structure`**, and reports `DRIFT-1b-SKIPPED` if neither is present, for the same fail-closed reason.

**`DRIFT-2` (dead MD links) is scoped to the file the triggering write touched, not the whole workspace.** This is what keeps the hook quiet: a workspace-wide dead-link sweep on every single write is a cost this hook does not carry. `/icm-sync` still covers the full workspace for this pattern. An optional root `.icm-drift-ignore` file (one glob or literal link target per line, `#` comments) lets a workspace declare placeholder targets the check should never flag.

**The hook has two supported registrations, and a workspace should have exactly one.** A kit copy registers it at `.claude/hooks/icm-drift-check.sh`, called from `.claude/settings.json` (the only supported location for a kit copy, as of 0.3.0; earlier versions offered a workspace-root alternative, and that hedge is what let the script and the `settings.json` command string drift apart silently). A plugin registers it through its own `hooks/hooks.json`, which calls the plugin's copy through `${CLAUDE_PLUGIN_ROOT}`. Both together run every check twice per edit. Stage D sees a double registration from files only when it is running from the plugin. When it is running from a kit copy it can only look at the session's own list of skills and commands, which is weaker evidence: it does not show that the plugin is this kit, that it is enabled for this project, or that its hook runs. On that evidence Stage D never continues without a wired local hook, never says the plugin registers the hook, and never advises removing the local wiring. It gives the builder the duplicate-hook test and leaves removal until the test shows it is safe. The test counts only `DRIFT-1a` directives naming the test row's file: one deliberately stale routing row, added by the session in a single edit, and two or more directives naming it means the check runs more than once. Even when Stage D read both registrations from files, it goes through the test, because reading a registration shows it is written down, not that it runs. The test opens by asking whether the project is shared with anyone who does not have the plugin. In a repository shared with such people, the kit copy stays and the plugin is turned off for that project, in the builder's own `.claude/settings.local.json`; nothing committed is removed and the script is not deleted, because those files are the other people's only drift check. In a project nobody else uses, removal is two steps with a check between: take out the one `PostToolUse` entry (from `.claude/settings.local.json` first, if it has one), start a new session, repeat the test, and put the entry back if no directive arrives. `WORKFLOW.md`, "Installing the hook twice", gives the steps in full. Stage D does not look at workspaces scaffolded earlier, so an older kit-copy workspace on a machine that later gains the plugin will double-run until one of the two is switched off as the test describes. The hook's own messages name `/icm-sync` bare, and plugin users type the namespaced form `/<plugin-name>:icm-sync`. If you maintain a fork of this pattern with a different convention, the `command` string in `settings.json` and the path documented across `INSTALL.md`, `WORKFLOW.md`, and `icm-architect/SKILL.md`'s Stage D must all agree, or the hook goes silently inert.

**Stage D reports `"disableAllHooks": true` only from the project's two settings files.** It reads `.claude/settings.json` and `.claude/settings.local.json`. A user-level settings file can switch hooks off as well and is not checked, so a drift check that never fires may have that cause.

**Interview quality depends on builder engagement.** The adversarial interview is only as good as the builder's answers. Sparse one-word answers produce a weaker spec and a less well-adapted workspace. The skill challenges vague answers once; it does not loop indefinitely.

**Multi-track projects are approximated.** A brief with three radically different deliverables (brand, web, video) ends up in one workspace with one layer model. If the deliverables have divergent workflow shapes (one is a single ongoing space, another is a production pipeline), the layer model is a compromise. The builder may want to scaffold separate workspaces for each deliverable in that case.

**Migration is out of scope.** If the project folder already has files, use `icm-init`'s `/icm-migrate` command instead. This pattern assumes an empty or near-empty starting point.

**Model IDs must be kept current.** The `models.config.md` file maps tiers to current model aliases. When new models release or old ones are deprecated, the builder must update this file. The pattern does not self-update model bindings. Under a plugin the file is replaced on every plugin update, so a rebinding or a change to the kit default is silently undone and has to be repeated. A workspace's ladder line in its root `CLAUDE.md` does survive an update: it selects a ladder, so it can move a workspace between the two ladders the file defines, but it does not rebind an alias, and the tables stay in the skill file. A workspace generated before 0.6.3 has no ladder line and needs it added (on the kit-copy route, `INSTALL.md`, "Upgrading", and Step 7 below).

**Placeholder routing entries are skipped, and bare filenames are not.** A routing token containing a `<placeholder>` segment (for example `brands/<brand>/links.md`) stands for one file per client, brand or commission. The hook does not existence-check it and sync mode does not report it as stale; this is the supported way to route a per-instance file. A bare filename in a routing cell is still read as a file at the workspace root, even inside a parenthetical. That is deliberate: deciding that a filename in brackets is commentary would be inference over free English, which the hook's permanent scope forbids. A path wrapped in an HTML inline tag (`<b>CONTEXT.md</b>`) is skipped as if it carried a placeholder, so use Markdown formatting in routing cells.

**English variant is a placeholder.** The anti-AI block's English variant field is filled from the interview answer. If the builder did not answer the English variant question, the placeholder remains and must be filled manually.

---

### Where ICM as a method loses

The limitations above are about this implementation. The three below are about the method itself, regardless of how well any implementation of it is executed. Naming them honestly here, rather than only in the paper, is part of using ICM responsibly.

**Real-time multi-agent work.** ICM's contract is a folder a session reads before acting and writes to when it finishes. That contract assumes turns: one session reads a stable file, works, then writes. It has no answer for two or more agents reading and writing the same files concurrently in real time; the filesystem-as-state-machine idea depends on the filesystem being still while it is being read.

**High concurrency.** The same limit at larger scale. ICM was not designed for, and does not scale to, many simultaneous writers against one workspace. Routing tables, stage contracts, the governance blocks, and the drift hook all assume a small number of sessions taking turns, not a swarm.

**Automated mid-pipeline branching.** ICM's stage model is linear: stage N produces `output/`, stage N+1 reads it. The method has no native way to express a stage that branches into two different next stages depending on what it produced, decided automatically rather than by a human choosing which folder to work in next. Conditional pipelines need something else layered on top; ICM's folder structure does not express the branch.
