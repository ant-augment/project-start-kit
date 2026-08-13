# 5-layer stage folder structure

This document describes the layout of each numbered stage folder in a 5-layer ICM workspace.

---

## Per-stage layout

Each stage folder follows this structure:

```
NN_stage-name/
  CONTEXT.md          (stage contract: inputs, process, outputs, hand-off checklist)
  references/         (stage-specific reference files)
  output/             (working artefacts produced by this stage)
```

`NN` is a zero-padded two-digit number (01, 02, 03...). Stage numbering starts at 01.

---

## Root-level shared folders

In addition to the numbered stage folders, a 5-layer workspace has:

```
references/           (cross-stage shared reference files available to all stages)
inputs/               (client files, decision notes, incoming material; always present and routed)
_config/              (workspace configuration files; not loaded into stage context)
_shared/              (cross-stage shared assets: templates, style guides, brand files)
_templates/           (present only when the archetype implies a repeating unit of work; see "_templates folder" below)
specs/                (spec documents authored in Stage B of /project-start)
_archive/             (created lazily on first archive; see "_archive folder" below)
```

---

## Output folder conventions

- The `output/` folder inside each stage holds files produced during that stage.
- Files in `output/` are the hand-off artefacts; the next stage reads them from its Inputs table.
- When a stage is complete, its `output/` files are referenced in the receiving stage's CONTEXT.md.
- Superseded outputs are moved to `output/_archive/` rather than deleted.

---

## References folder conventions

- Each stage has a `references/` folder for stage-specific material.
- The root `references/` folder holds material that any stage may need.
- Stage CONTEXT.md files specify which reference folder files to load in their Inputs table.
- When a file in `references/` is updated, all stage CONTEXT.md files that list it in their Inputs table are flagged for review (Rule 4 of the maintenance protocol).

---

## inputs/ folder

The `inputs/` folder is always present and always has a routing table entry. It receives:
- Client-supplied files before they are classified into a stage.
- Decision notes and meeting records.
- Reference material that has not yet been placed in a stage's references folder.

Files in `inputs/` should be moved to the appropriate stage folder or references folder once their role is understood.

---

## _templates folder

The `_templates/` folder holds one seed folder per repeating unit of work, present only when the chosen archetype's overlay identifies such a unit (see the archetype's "Repeating unit of work" section). A new instance of that unit is created by copying the seed folder, never by starting from a blank page. Not every workspace has this folder: an archetype whose stage folders already are the reusable pipeline shape (research-pipeline, production-pipeline) does not generate one in this version.

**Where an instantiated copy goes.** Copy the seed folder into `inputs/<instance-name>/`, never into any stage's `output/`. `inputs/` already exists in every workspace this lineage generates and is already routed as "Storing or retrieving client files, decision notes, or reference material", which is exactly what a freshly copied seed is. `output/` is what A2's derived-completion rule reads: a stage counts as done once its `output/` holds files other than `.gitkeep`, so a seed landing there would mark a stage complete before any work has happened on this instance. Seed content itself must carry no hand-maintained status; see the overlay's "Repeating unit of work" section and check 3 of `walk-test.md`.

## _archive folder

The root-level `_archive/` folder holds two kinds of thing: superseded stage outputs moved out of `output/_archive/` per Rule 5 of the maintenance protocol, and whole files removed from active use during a sync pass. It is not created at init time. It comes into existence lazily, the first time something actually needs archiving, not as an empty placeholder in a fresh workspace. A workspace that has never archived anything correctly has no `_archive/` folder at all. The hook's exclusion list at `icm-drift-check.sh` already recognises both `archive` and `_archive` as folders that need no routing entry, so a lazily created `_archive/` does not trip the unrouted-top-level-folder check.
