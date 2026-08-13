# Naming Conventions

This file defines the naming rules the `icm-architect` skill enforces during init and sync modes. These rules are also written into every generated CLAUDE.md so a fresh session can enforce them without loading the skill.

---

## Default convention (ICM baseline)

When the builder selects "No preference", the following defaults apply:

- **Folders:** kebab-case. Examples: `client-intake`, `01_research`, `references`.
- **Files:** kebab-case with `.md` extension. Examples: `voice-guide.md`, `brief-2026-04-30.md`.
- **Stage folders:** zero-padded two-digit prefix followed by underscore, then kebab-case name. Examples: `01_research`, `02_scriptwriting`, `03_production`.
- **Output files with dates:** ISO date prefix: `YYYY-MM-DD-filename.md`. Example: `2026-04-30-client-brief.md`.
- **Output files without dates:** kebab-case, no prefix. Example: `commission-brief.md`.
- **Draft files:** suffix `_draft`. Example: `chapter-one_draft.md`.
- **Archived files:** moved to `_archive/` folder; filename unchanged.

---

## User-selected overrides

When the builder selects a different convention in Group 5 of the question protocol, that convention is used throughout:

| User selection | Folder style | File style |
|---|---|---|
| kebab-case | kebab-case | kebab-case |
| snake_case | snake_case | snake_case |
| Sentence case | Sentence case | Sentence case |
| No preference | kebab-case (default) | kebab-case (default) |

The date prefix format follows the builder's date preference from Group 5.

---

## Meta-folder convention

An underscore prefix means "about the workspace, not of the work": bookkeeping that keeps the workspace itself running, as opposed to material the work is made of or reads directly to produce output. This distinction, not folder depth or how often a folder is touched, decides the prefix.

| Folder | Prefixed? | Rationale |
|---|---|---|
| `_config/` | Yes | Workspace configuration and setup metadata. Nothing in a stage's Inputs table ever points here; it exists purely to keep the workspace's own settings, never loaded as content. |
| `_shared/` | Yes | Cross-stage shared assets (templates, style guides, brand files) that support more than one stage's work but are not themselves a stage's contracted output or a piece of domain knowledge the work depends on. Renamed from `shared/` in this version; see the migration note below. |
| `_archive/` | Yes | Superseded outputs and dead files kept for audit trail. By definition this is the workspace's history, never live material a session should load to do current work. Renamed from `archive/` in this version; see the migration note below. Created lazily, the first time a file is actually archived, never pre-created at init time: an empty `_archive/` is not part of a fresh workspace. |
| `references/` | No (deliberate exception) | Layer 3 material a stage's Inputs table names directly and reads to do the work. This is of the work, not merely about the workspace, even though it also supports more than one stage. The one folder this convention leaves genuinely arguable; the deliberate call is to leave it unprefixed because stage contracts treat it as a first-class input. |
| `inputs/` | No | Client files, decision notes, and incoming reference material: the raw material the work is about, always created and routed. Clearly of the work, not administrivia about the workspace. |
| `specs/` | No | The spec documents authored in Stage B that define what the deliverables are. Planning artefacts the work is built against, not bookkeeping about the workspace's own shape. |
| `setup/` | No (deliberately deferred) | `setup/questionnaire.md`, `setup/interview.md`, and `setup/architecture-brief.md` are arguably meta by the same rule (they record how the workspace was built, not the work itself), but the reference implementation this pattern draws from has no equivalent concept to check the rule against, and renaming it was not part of the specific inconsistency this convention exists to fix. Left unprefixed and unchanged in this version. |
| Numbered stage folders (`01_research/`) | No (separate rule) | These follow the stage-folder numeric-underscore convention documented above, which encodes sequence, not workspace-versus-work. Not part of this convention. |

### Backward compatibility

`icm-drift-check.sh` recognises both `archive` and `_archive` in its root-level exclusion list for this version, so an existing workspace with an unprefixed `archive/` folder is not newly flagged after an upgrade. `shared/` was never on that exclusion list (it has always had to be documented in the `## Folder structure` block to pass the hook's undocumented-entry check), so an existing workspace's own `CLAUDE.md`, which still documents `shared/` under its old name, continues to pass exactly as it did before. Nothing about this rename requires an existing workspace to change anything.

### Migration note for existing workspaces

This version renames `shared/` to `_shared/` and `archive/` to `_archive/` in newly generated workspaces. Existing workspaces keep their current folder names; nothing renames them automatically.

If you want an existing workspace to match the new convention:

1. Rename the folder on disk (`shared/` to `_shared/`, `archive/` to `_archive/`).
2. Update every mention of the old name in that workspace's own `CLAUDE.md` (the `## Folder structure` block, and the `## Naming conventions` block's "Archived files" line) to the new name, in the same session as the rename.
3. Run `/icm-sync` afterwards to confirm nothing was missed.

Do the rename and the `CLAUDE.md` update together, in the same session. Renaming only the folder, or only the text, leaves the two out of step with each other, which is exactly the routing/filesystem mismatch drift pattern 1 exists to catch. The hook's dual-spelling recognition for `archive`/`_archive` is a grace period, not a permanent guarantee: a future version may recognise only the new spelling.

---

## Text embedded into generated CLAUDE.md

The following block is copied verbatim into the "Naming conventions" section of every generated CLAUDE.md. Substitute `[STYLE]` with the chosen style, `[DATE_FORMAT]` with the chosen date format.

```markdown
## Naming conventions

- **Folders:** [STYLE]. Examples: client-intake, references.
- **Files:** [STYLE] with .md extension.
- **Stage folders (5-layer only):** Zero-padded two-digit prefix, underscore, then name. Example: 01_research.
- **Dated output files:** [DATE_FORMAT] prefix. Example: [EXAMPLE].
- **Draft files:** Suffix _draft before the extension. Example: chapter-one_draft.md.
- **Archived files:** Move to `_archive/` folder; keep the filename unchanged.

When adding a new file, check its name against these rules before saving. If you are unsure, ask before creating the file.
```

---

## Rules enforced by `/icm-sync` drift detection

The sync audit checks the following naming violations:
1. A file in a stage folder that does not match the workspace's chosen naming convention.
2. A stage folder that does not use the `NN_name` prefix pattern (5-layer only).
3. An archived file that still lives in an active folder rather than `_archive/`.
4. A dated output file whose date format does not match the workspace's configured format.

Each violation is reported as a drift finding with severity "low" unless it is in a routing table, in which case severity is "medium".
