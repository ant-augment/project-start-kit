---
name: project-start
description: >
  Bootstrap kit for brand-new projects: runs an adversarial discovery interview, authors one
  spec per deliverable, and scaffolds a governed ICM workspace whose CLAUDE.md carries the
  maintenance protocol, stance, anti-AI writing rules, and model-tiering, with a PostToolUse
  hook that self-heals routing drift (emits additionalContext to the session). Supersedes
  icm-init for new projects. Use it at the very start of a new project, before any code.
version: 0.6.1
tags: onboarding, icm, project-setup, model-tiering, governance, hooks
---

# project-start

## When to use

Use this pattern when starting a brand-new project of any kind in an empty or near-empty folder, before any `CLAUDE.md` or workspace structure exists. The pattern covers any project type: branding, marketing, a launch video, a custom web application, a research pipeline, or a multi-deliverable combination.

The pattern runs an adversarial discovery interview, authors one or more spec documents, and scaffolds a fully governed ICM workspace whose `CLAUDE.md` already carries a maintenance protocol, a stance block, an anti-AI writing block, and model-tiering rules, with auto-sync hooks active from the first session.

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

**Responsibility.** Inject the four governed blocks into the root `CLAUDE.md` in the correct order, write the `specs/` folder with the authored specs, activate hooks by writing `settings.json`.

**Suggested model.** Sonnet or better.

**Suggested tools.** Write, Edit.

**Definition of done.**
- [ ] Root `CLAUDE.md` contains the four governed blocks in order: maintenance protocol, stance block, anti-AI block, tiering block.
- [ ] The anti-AI block's English variant placeholder is filled from the interview answer.
- [ ] `specs/` folder exists with one spec file per deliverable.
- [ ] `.claude/settings.json`'s `PostToolUse` hook is wired to `.claude/hooks/icm-drift-check.sh` at that exact path -- the only supported location as of 0.3.0.
- [ ] Hook script and `settings.json` were verified against the copy `INSTALL.md` Step 1 placed, not freshly written by this stage.

---

## Coordination

**Starting condition.** The builder has copied `bootstrap-kit/` into an empty project folder and runs `/project-start`.

**Order of operations.**

1. `/project-start` loads the `project-scoping` skill and runs it in interview mode (Stage A). The skill records the transcript verbatim to `setup/interview.md`.
2. `project-scoping` switches to spec-authoring mode (Stage B). The builder confirms the specs. Specs are written to `specs/`.
3. `/project-start` then loads the `icm-architect` skill and runs it in init mode (Stage C). The architect reads `setup/interview.md` to inform questionnaire answers. It proposes a plan and waits for builder confirmation before writing any files.
4. `icm-architect` runs governance injection (Stage D). The four governed blocks are injected into `CLAUDE.md`. The hook files are verified against the copy `INSTALL.md` Step 1 already placed, not written fresh.
5. The skill performs a self-check: every routing table path resolves to a file. It then confirms completion to the builder.

**Shared state.** `setup/interview.md` is the handoff artefact between Stage A/B and Stage C/D. It carries the verbatim transcript and a structured summary used by `icm-architect` to pre-fill questionnaire answers.

**Handoffs.**
- Stage A writes `setup/interview.md`. Stage B reads it to author specs.
- Stage B writes `specs/*.md`. Stage C reads the specs to understand deliverable shape.
- Stage C writes all structural files. Stage D edits `CLAUDE.md` to inject the governed blocks.

**Terminating condition.** The root `CLAUDE.md` contains all four governed blocks, all routing table paths resolve, `inputs/` exists and is routed, `specs/` contains at least one spec, and `settings.json` is present with the hook wired.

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

**Step 1: Copy the bootstrap kit.**

Copy the contents of `bootstrap-kit/` into the root of your empty project folder. The kit installs:
- `.claude/commands/project-start.md`
- `.claude/commands/icm-sync.md`
- `.claude/skills/project-scoping/` (with `SKILL.md` and `references/`)
- `.claude/skills/icm-architect/` (with `SKILL.md`, `references/`, `templates/`, `archetypes/`)
- `bootstrap-kit/hooks/icm-drift-check.sh` and `bootstrap-kit/hooks/settings.json`, copied to `.claude/hooks/icm-drift-check.sh` and `.claude/settings.json` respectively -- the only supported location as of 0.3.0

See `bootstrap-kit/INSTALL.md` for the exact copy commands.

**Step 2: Configure models.**

Open `.claude/skills/icm-architect/models.config.md`. The file maps `top`, `mid`, and `light` tiers to current model aliases. Edit the alias column to match the models available in your workspace. No other file needs changing when you update models.

**Step 3: Translate roles if you use agents instead of skills.**

This pattern bundles skills (instruction sets the main session reads and follows) rather than agent files. If your workspace uses `.claude/agents/` files instead, translate each role spec above into an agent system prompt:

- The Interviewer role becomes an `interviewer.md` agent whose system prompt encodes the Stage A protocol from `project-scoping/SKILL.md`.
- The Spec Author role becomes a `spec-author.md` agent.
- The Workspace Architect and Governance Injector roles fold into a single `icm-architect.md` agent whose prompt encodes the Stage C and D procedures.

Each agent's description field should be pushy: state the capability and the trigger condition.

**Step 4: Run the pattern.**

In a new Claude Code session in your project folder, run `/project-start`. The command loads the `project-scoping` skill. You will be interviewed about your project. At the end of Stage B you confirm your specs. At the end of Stage D you have a governed workspace.

**Step 5: Post-install customisation.**

After the first run:
- Fill in the reference files under `references/` with your actual content.
- Review the anti-AI block in `CLAUDE.md` and adjust the hype-word blacklist to your domain.
- Verify `.claude/settings.json`'s `command` references `.claude/hooks/icm-drift-check.sh` at that exact path (no executable bit needed; the hook runs via `sh`).
- Run `/icm-sync` after your first working session to catch any immediate drift.

**Customising the governance blocks.**

The four governed blocks are templates; you own them once they are generated. Common adjustments:
- Stance block: remove the devil's advocate prompt if you prefer a more collaborative tone.
- Anti-AI block: add domain-specific hype words to the blacklist.
- Tiering block: adjust the task-class routing if your project type concentrates work differently across tiers.
- Maintenance protocol: add a Rule 6 if your workspace has a recurring pattern the five existing rules do not cover.

**No forge-specific paths.** The `bootstrap-kit/` has no references to `forge/`, `released/`, `specs/`, `catalog/`, or `retros/`. It has no dependencies on this workspace. Every path in the kit is relative to the destination project root.

**Step 6: Folder naming migration for existing workspaces.**

This version renames two generated folders: `shared/` becomes `_shared/`, and `archive/` becomes `_archive/`. `_config/` was already prefixed and is unchanged; `references/`, `inputs/`, `specs/`, and `setup/` stay unprefixed on purpose (see `bootstrap-kit/skills/icm-architect/references/naming-conventions.md`'s "Meta-folder convention" section for the rule and the per-folder rationale).

Nothing renames an existing workspace automatically. `icm-drift-check.sh` recognises both `archive` and `_archive` in its exclusion list for this version, so an existing workspace with an unprefixed `archive/` folder is not newly flagged after you upgrade the hook. `shared/` was never on that exclusion list (it has always had to be documented in `## Folder structure` to pass the hook's undocumented-entry check), so an existing workspace continues to pass exactly as it did before. Nothing about this rename requires you to touch an existing workspace.

If you want an existing workspace to match the new convention: rename the folder on disk, update every mention of the old name in that workspace's own `CLAUDE.md` (the `## Folder structure` block and the `## Naming conventions` block's "Archived files" line) in the same session, then run `/icm-sync` to confirm nothing was missed. Doing the rename without the `CLAUDE.md` update, or the reverse, is exactly the routing/filesystem mismatch drift pattern 1 exists to catch. The hook's dual-spelling recognition for `archive`/`_archive` is a grace period, not a permanent guarantee.

---

## Known limitations

**Shell hook checks routing correctness only, and this is a permanent boundary, not a gap to be closed.** The `icm-drift-check.sh` hook emits `hookSpecificOutput.additionalContext`, so its drift directive reaches the model on the next turn. It checks four structural patterns: stale routing entries, undocumented top-level files, dead MD links, and missing stage CONTEXT.md files. Semantic drift patterns (Layer 3 propagation, naming judgement) are not amenable to shell inspection; run `/icm-sync` for those. **No prose rule, spelling rule, or AI-tell rule will ever be added to this hook, regardless of how convenient it is as a delivery mechanism.** A 0.4.0 draft tried exactly this (a Unicode em-dash check gated on whether `CLAUDE.md`'s prose "said" the ban applied) and was reverted after two rounds of adversarial review, because a mechanical check that decides whether a rule applies by pattern-matching free English cannot be made to fail closed: it went silent in a workspace that genuinely banned the character and switched on in one that permitted it. See `CHANGELOG.md` 0.3.1 for the history. AI-tell checking stays a manual, on-demand process.

**The scope gate disables one automated release-gate check, and that coverage loss is not yet recovered.** The forge's `hook-contract-check.sh` validates a hook's emitted JSON by running it against a synthetic payload in a synthetic workspace. That workspace does not carry any ICM marker, so from 0.5.0 the hook correctly recognises it as out of scope and emits nothing, and the check downgrades from PASS to WARN: it can no longer confirm the envelope parses. The overall gate still reports `fails: 0`, so nothing is blocked, and the envelope was validated by hand at this release. But the automated behavioural validation for this hook is effectively switched off, and that same check previously caught a real shipped JSON-escaping defect in this artifact (see `retros/project-start.md`, v0.2 cycle, lesson 2). Recovering it needs a change to the forge's shared tooling, not to this pattern: the synthetic workspace has to be ICM-shaped. Recorded here rather than left in a conversation, because a coverage gap that only exists in someone's memory is indistinguishable from no gap at all.

**The hook only fires in a workspace with a positive ICM marker, and reports only the write that triggered it.** As of 0.5.0, the hook requires at least one of three structural markers before running anything: a `## Routing table` heading in the root `CLAUDE.md`, at least one `NN_*` stage folder, or at least two of the four governed block headings. Absent all three, an ordinary Claude Code project with an ordinary `CLAUDE.md` is silently out of scope; earlier versions ran an unscoped full-workspace sweep on every Write or Edit in every folder with a `CLAUDE.md`, which is what made the hook loud enough to be ignored. Within scope, each check reports only the routing entries, undocumented root entries, dead links, or missing `CONTEXT.md` files this specific write is responsible for, plus at most one aggregate count of everything else it found elsewhere, pointing at `/icm-sync` for the full audit. This is a deliberate trade-off for signal quality: a stale finding elsewhere in the workspace is real, but it is not named until `/icm-sync` runs.

**Drift check 1a (stale routing entry) requires the routing section in `CLAUDE.md` to be headed exactly `## Routing table`.** Both bundled layer templates satisfy this by construction. A hand-authored `CLAUDE.md` this pattern did not generate, or a workspace where the heading was later renamed, will not: the check reports `DRIFT-1a-SKIPPED` rather than silently checking nothing, but it still cannot detect stale routing entries until the heading matches. There is no heading-name configuration; renaming the section in `CLAUDE.md` back to the exact string is the fix. **Drift check 1b (undocumented root entry) has the equivalent dependency on `## Routing table` or `## Folder structure`**, and reports `DRIFT-1b-SKIPPED` if neither is present, for the same fail-closed reason.

**`DRIFT-2` (dead MD links) is scoped to the file the triggering write touched, not the whole workspace.** This is what keeps the hook quiet: a workspace-wide dead-link sweep on every single write is a cost this hook does not carry. `/icm-sync` still covers the full workspace for this pattern. An optional root `.icm-drift-ignore` file (one glob or literal link target per line, `#` comments) lets a workspace declare placeholder targets the check should never flag.

**The hook and its config have exactly one supported location.** `.claude/hooks/icm-drift-check.sh` and `.claude/settings.json`, as of 0.3.0. Earlier versions offered a workspace-root alternative; that hedge is what let the hook script and the `settings.json` command string pointing at it drift apart silently. If you maintain a fork of this pattern with a different convention, the `command` string in `settings.json` and the path documented across `INSTALL.md`, `WORKFLOW.md`, and `icm-architect/SKILL.md`'s Stage D must all agree, or the hook goes silently inert.

**Interview quality depends on builder engagement.** The adversarial interview is only as good as the builder's answers. Sparse one-word answers produce a weaker spec and a less well-adapted workspace. The skill challenges vague answers once; it does not loop indefinitely.

**Multi-track projects are approximated.** A brief with three radically different deliverables (brand, web, video) ends up in one workspace with one layer model. If the deliverables have divergent workflow shapes (one is a single ongoing space, another is a production pipeline), the layer model is a compromise. The builder may want to scaffold separate workspaces for each deliverable in that case.

**Migration is out of scope.** If the project folder already has files, use `icm-init`'s `/icm-migrate` command instead. This pattern assumes an empty or near-empty starting point.

**Model IDs must be kept current.** The `models.config.md` file maps tiers to current model aliases. When new models release or old ones are deprecated, the builder must update this file. The pattern does not self-update model bindings.

**English variant is a placeholder.** The anti-AI block's English variant field is filled from the interview answer. If the builder did not answer the English variant question, the placeholder remains and must be filled manually.

---

### Where ICM as a method loses

The limitations above are about this implementation. The three below are about the method itself, regardless of how well any implementation of it is executed. Naming them honestly here, rather than only in the paper, is part of using ICM responsibly.

**Real-time multi-agent work.** ICM's contract is a folder a session reads before acting and writes to when it finishes. That contract assumes turns: one session reads a stable file, works, then writes. It has no answer for two or more agents reading and writing the same files concurrently in real time; the filesystem-as-state-machine idea depends on the filesystem being still while it is being read.

**High concurrency.** The same limit at larger scale. ICM was not designed for, and does not scale to, many simultaneous writers against one workspace. Routing tables, stage contracts, the governance blocks, and the drift hook all assume a small number of sessions taking turns, not a swarm.

**Automated mid-pipeline branching.** ICM's stage model is linear: stage N produces `output/`, stage N+1 reads it. The method has no native way to express a stage that branches into two different next stages depending on what it produced, decided automatically rather than by a human choosing which folder to work in next. Conditional pipelines need something else layered on top; ICM's folder structure does not express the branch.
