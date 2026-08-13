# Walk test

This file defines the walk test the `icm-architect` skill runs in init mode (as the final step, alongside the routing self-check) and periodically in sync mode. It also carries the token-budget targets referenced by check 4 below, so this is the one place a session needs to read to run either check.

---

## Two different questions, not one check twice

Init mode already runs a routing self-check: for every path named in a routing table entry, confirm the file exists. That proves the workspace is not **broken**. A path that resolves to nothing is a hard failure a cold session would hit immediately.

The walk test proves something the self-check cannot: that the workspace is **navigable**. A workspace can have every path resolve correctly and still be unusable, if the entry file buries the routing table under prose, if a stage contract omits what a builder should not load, or if working out "is this done" requires reading five files instead of scanning one folder.

Run both. Neither substitutes for the other. The self-check is mechanical (does the path exist); the walk test is a comprehension exercise. It is normally best run by a human or a fresh session reading files cold, not derived from the templates by inspection: a template can look correct and still fail the walk test once real content and a real reader are involved.

---

## The four checks

### Check 1: Cold orientation

Starting from nothing but the entry file (`CLAUDE.md`), a reader with no prior context on this workspace must be able to answer, in order:

1. "Where am I?" -- answerable from the entry file alone.
2. "Where do I go to do [a specific task named in the routing table]?" -- answerable from the entry file plus at most two further file reads.
3. "Which stages (or workspace folders, for a 3-layer workspace) are done?" -- see check 3.

Fail this check if any answer needs a third read, needs someone to point at the right file, or comes out wrong. This includes confirming `inputs/` and, where the archetype implies repeated units of work, `_templates/` are both present in the routing table and folder structure, not just present on disk: an unrouted folder cannot be oriented to from the entry file.

### Check 2: Stage contract completeness

For a 5-layer workspace, every stage's `CONTEXT.md` must name, without the reader having to infer it:

- Its exact inputs (the Inputs table, plus the `Do NOT load` line naming what an eager builder would wrongly pull in).
- The job (the Purpose and Process sections).
- The output (the Outputs table).
- The human check (the Human check section, phrased as a concrete act, not "review" or "approve").

Fail this check if any of the four is missing, generic, or requires cross-referencing another file to complete.

A 3-layer workspace has no stage contracts. This check does not apply; there is nothing to fail it against.

### Check 3: Status answerable by scanning `output/`

For each 5-layer stage, "is this stage done" must be answerable purely by checking whether that stage's `output/` folder holds files other than `.gitkeep`. Nothing in any file should declare a status the reader is meant to trust instead of checking.

Fail this check if any file carries a hand-maintained field recording **whether a stage is complete**, or if a builder would need to read prose to determine completion rather than looking at the folder.

**What this check is and is not about.** The subject is stage completion, and only that. Several fields in the shipped templates look superficially similar and are deliberately allowed, because none of them answers "is this stage done":

| Allowed | Why it is not a completion field |
|---|---|
| The Inputs table's `Status` and `Last reviewed` columns | These record whether a *reference* is still current, a different question with a different lifecycle. `/icm-sync` Rule 8 reads them. |
| The `**Result:**` line under the human check | Records the outcome of one human act, not the state of the stage. A stage can be complete with a failed check, and incomplete with a passed one. |
| The hand-off checklist's tick boxes | A mechanical per-hand-off aide-memoire. It does not determine completion; `output/` does. |
| A `_templates/` seed listing what the deliverables *are* | Naming the outputs is not tracking them. |

Fail the check if any of those mutate into a completion record: a `Status: complete` on the contract itself, a "stage done" column, a progress percentage, or a seed file whose boxes are ticked off as the work proceeds. The test is whether a builder could get a *different* answer about completion from a file than from scanning `output/`. If they could, the file is the defect.

A 3-layer workspace has no stages and therefore no per-stage derived status. Its `CONTEXT.md` "Active tasks" checklist is a working list, not a status field standing in for the filesystem, and this check does not apply to it.

**`_templates/` seed content is in scope for this check too.** A seeded file inside `_templates/` (a checklist, a brief, a tracker) is status-shaped if it carries tick boxes, a "done" column, or any other field meant to be updated as work against a specific instance progresses, and that fails this check exactly as a stage `Status:` field would. A seed may list what the outputs are and where they land; it may not track whether they have landed yet. This is where the collision hid the first time: the seed itself is not a stage contract, so it is easy to check the stage contracts and miss it. It hid this way in a real build of this lineage: the freelancer overlay's mandated seed carried per-client tick boxes and this check is what caught it.

### Check 4: No routing file carries content payload

The entry file's Routing table and Folder structure blocks, and the workspace `CONTEXT.md`'s stage-overview material, exist to point a reader at the right file. Fail this check if either one contains the actual working content it should be pointing at instead: draft text, full reference material, or answers copied in rather than linked.

**The governance blocks are a deliberate, recorded exception, not a fresh violation to flag here.** This lineage's entry file carries four governed blocks (maintenance protocol, stance, writing rules, model tiering) directly in `CLAUDE.md`, in full, by design: `CLAUDE.md` is the one file loaded automatically, so governance placed anywhere else risks being governance that is never read. That is a behavioural instruction, not the workspace's working content, so it does not trip this check on its own. Whether that trade-off is still the right one, and whether some of that payload can move behind a pointer without obedience dropping, is exactly what this cycle's B1 investigation tests separately. Do not use this check to pre-empt or relitigate that question; if B1 changes the entry-file template, this check's exception line is what gets revisited.

---

## Token budgets

These are approximate size targets, not hard limits, and they are stated as ranges so a human or a session can estimate them from file length without running a tokeniser. Check 1 and check 4 above are the comprehension checks; this section is the size check that supports both of them, a file within budget is not automatically navigable, but a file well outside budget is a strong signal that something belongs in a separate reference instead.

**Estimating without a tokeniser:** as a rough rule of thumb, one token is roughly four characters of English prose, or about three words for every four tokens. A block of plain prose running to 100 words is roughly 130 tokens. Tables and code blocks pack more characters per visual line than prose, so weight them a little heavier when eyeballing rather than counting lines alone.

**Layer 0 is a function of stage count, not a flat range.** A flat 130 to 170 line target was checked against real builds and found too narrow once stage count moves off the template's three-stage default: two independent builds gave 176 lines at three stages and 190 lines at six. Fitting a line to those two points gives a fixed cost of about 160 lines (identity, the four governed blocks in full, folder structure, stage hand-off protocol, naming conventions, skills/MCP section, attribution) plus about 5 lines per stage, which is where the formula below comes from; the per-stage figure is smaller than Lineage A's because most of this lineage's Layer 0 weight is the fixed governance payload, not the per-stage routing and folder-structure rows. Re-derive it the same way if the templates change: take the fixed sections (identity, all four governed blocks, stage hand-off protocol, naming conventions, skills/MCP section, attribution) as the base, and measure how many lines one stage's routing row plus its folder-structure entry actually costs, then multiply by N.

| Layer | What it is | Approximate size target |
|---|---|---|
| Layer 0 -- entry file (`CLAUDE.md`) | Identity, routing table, folder structure, naming conventions, plus the four governed blocks | Roughly `(185 + 5N)` to `(230 + 5N)` lines, where N is the stage count. **This formula is for 5-layer workspaces only. A 3-layer workspace has its own band of roughly 160 to 210 lines**, which is not the same thing as the formula evaluated at N=3: a 3-layer entry file renders no stage rows, no stage folder-structure lines, and often no `_templates/` row, so it lands well below what the formula would predict. One 3-layer build has been measured, at 175 lines. In tokens, roughly `7.3 x` the lower bound to `7.7 x` the upper bound. At the template's default of three stages that is about 200 to 245 lines (roughly 1,460 to 1,890 tokens); at six stages about 215 to 260 lines (roughly 1,570 to 2,000 tokens).

**How this figure was derived, and why the band is wide.** Two builds were measured at 176 lines (three stages) and 190 (six) while the entry-file templates still carried abridged governed blocks. Those templates were then brought back into line with the canonical text in `templates/governance/`, which lengthens every generated entry file. One build has been measured since: **222 lines at six stages**, against a predicted 235, so the restoration adds rather less than the raw block diff suggests, and the base was fitted to the measurement rather than the prediction.

The band is deliberately wide because only one post-restoration build has been measured and the fixed sections do not all scale with N: the skills and MCP section collapses to a line when nothing is wired, and the seeded reference list is as long as the archetype's reference count. Treat a file near either edge as normal and check what is present rather than padding or trimming to hit a number. Re-fit the base from a fresh build whenever the governed blocks or the template's fixed sections change again; the per-stage slope of 5 lines (one routing row plus one folder-structure line) is unaffected by governance changes and should hold. This is higher than Lineage A's Layer 0 because the governance payload is deliberate; B1 is testing whether the routing portion and the governance portion can be measured and slimmed separately without the file losing obedience. |
| Layer 1 -- workspace context (`CONTEXT.md`) | Current state, what good looks like, active tasks | Roughly 40 to 80 lines, around 300 to 600 tokens. |
| Layer 2 -- stage contract (5-layer stage `CONTEXT.md`) | Purpose, inputs, process, outputs, human check | Roughly 50 to 90 lines per stage, around 400 to 700 tokens. |
| Layer 3 -- reference files | Domain material the work depends on | Varies by domain; treat a single reference file above roughly 500 lines (around 3,000 to 4,000 tokens) as a candidate to split rather than grow further. |
| Layer 4 -- output artefacts | Working deliverables in `output/` | No budget. These are the work itself, not context loaded speculatively, and are read on demand rather than up front. |

**Per-step range.** The total context a session loads to perform one unit of work (the entry file plus the one stage contract plus whatever that contract's Inputs table names) should land roughly between 2,000 and 8,000 tokens. Below 2,000 usually means a stage is under-specified; above 8,000 usually means either a stage contract has grown a content payload it should not carry (see check 4) or a reference file listed in that stage's Inputs table has grown past the Layer 3 guidance above.

---

## Running the walk test

This is read by a human or a cold session, not executed by a script. To run it:

1. Open the entry file only. Attempt to answer "where am I" (check 1, part 1).
2. Pick one task type from the routing table. Attempt to answer "where do I go to do this" using the entry file plus at most two further reads (check 1, part 2). Include `inputs/` and, if present, `_templates/` as candidate answers, not just stage folders.
3. For a 5-layer workspace, open each stage's `output/` folder (not its `CONTEXT.md`) and state which stages are done, without reading any prose (check 3).
4. Open one stage's `CONTEXT.md` (5-layer) and confirm it names inputs, the `Do NOT load` line, the job, the outputs, and one human check phrased as an act (check 2).
5. Re-read the entry file's Routing table and Folder structure blocks, and the workspace `CONTEXT.md`, looking for content that should have been a link instead, remembering that the four governed blocks are the recorded exception, not a finding (check 4).
6. Roughly gauge each file read against the token budgets table above.

Report a pass or fail per check, not an overall score. A single check failing is enough to say the workspace is not yet navigable, even if the other three pass.

---

## When to run it

- **Init mode:** immediately after the routing self-check, as part of the same setup pass, before governance-injection mode runs and before telling the builder setup is complete.
- **Sync mode:** periodically, as a health check alongside (not replacing) the eight drift patterns, particularly when a builder reports the workspace "feels hard to find things in" even though drift checks come back clean.
