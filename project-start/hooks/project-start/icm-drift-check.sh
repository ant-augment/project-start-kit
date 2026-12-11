#!/bin/sh
# icm-drift-check.sh
# version: 0.6.2
#
# Keep this string, and the one in the fix-directive footer near the end of this
# file, in step with the pattern version whenever this script changes. They are
# what a bug report quotes, and 0.6.0 shipped with both still reading 0.5.0 after
# the exclusion list had already changed.
# PostToolUse hook for ICM workspaces.
#
# Checks four structural drift patterns after every Write or Edit tool call,
# scoped to workspaces that actually look like ICM (D1) and attributed to
# the file this particular write touched (D2), rather than the whole-tree,
# every-write sweep earlier versions ran. See CHANGELOG.md 0.5.0 for why.
#
# Supported registrations, two, and a workspace should have exactly one:
#   - Kit copy: this script at .claude/hooks/icm-drift-check.sh, invoked from the
#     project's .claude/settings.json via
#     "sh \"$CLAUDE_PROJECT_DIR/.claude/hooks/icm-drift-check.sh\"". This is the
#     only supported placement for a kit copy as of 0.3.0; see INSTALL.md
#     "Upgrading" for prior placements and how to move to this one.
#   - Plugin: the plugin's own hooks/hooks.json invokes the plugin's copy of this
#     script through ${CLAUDE_PLUGIN_ROOT}.
# Workspace-root resolution is the same in both (CLAUDE_PROJECT_DIR, then pwd).
# Two registrations run every check twice per edit, so use one.
#
# No installed copy of this script identifies its own version to a human reading
# a drift report in the terminal; the version above is for a builder diffing two
# copies (grep "^# version:") to tell a stale install from a current one, and it
# is echoed into the emitted directive below so a report is traceable to the
# script that produced it.
#
# Emits hookSpecificOutput.additionalContext JSON to the session when drift is
# detected, so the model reads the directive and acts on it in the same turn.
# The envelope shape below is unchanged by this revision; D1-D4 change when
# and what is reported, not the output contract. Whether this specific copy
# still emits a well-formed envelope must be confirmed by running it against
# a synthetic payload, not by reading this comment; see
# tests/verification-checklist-icm-drift-hook-scope.md for the exact command.
#
#   - Claude Code sends a JSON payload on stdin containing tool_name, tool_input, cwd, etc.
#   - To surface output to the MODEL (not just the user), exit 0 and emit a single JSON
#     object on stdout of the form:
#       {"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"<string>"}}
#   - Plain stdout on exit 0 (without the hookSpecificOutput envelope) is shown to the
#     USER ONLY and does not enter the model's context. This hook uses the envelope.
#   - When no drift is found, emit nothing and exit 0.
#
# Portability: POSIX sh. No bash-isms. No jq dependency. JSON is hand-constructed.
# No \b (a GNU grep extension that never matches on BSD grep); token boundaries use
# explicit character classes instead. Root resolution: $CLAUDE_PROJECT_DIR (set by
# Claude Code hooks) or pwd as fallback.
#
# -----------------------------------------------------------------------------
# D5, the permanent scope statement. Read this before adding a ninth check.
#
# This hook checks that files are routed correctly and nothing else. It will
# never carry a prose rule, a spelling rule, or an AI-tell rule, regardless of
# how convenient it is as a delivery mechanism, because a mechanical check
# that decides such a rule applies by pattern-matching free English in
# CLAUDE.md cannot be made to fail closed: 0.4.0 tried exactly this (a
# Unicode em-dash check gated on whether CLAUDE.md's prose "said" the ban
# applied), was blocked twice by adversarial review because the gate went
# fail-open on a rewording and fail-on on a permissive-sounding sentence, and
# was reverted rather than shipped (see CHANGELOG.md 0.3.1). AI-tell checking
# stays a manual, on-demand process. See PATTERN.md's Known limitations and
# drift-rules.md for the same statement in their own words.
# -----------------------------------------------------------------------------

set -e

# Byte-oriented matching on both BSD and GNU userlands, for every grep/sed/awk
# call below. Set once, globally, rather than per-call: 0.4.0's fix round
# added this per-call and then twice shipped a new call without it, because
# a per-call convention is easy to forget on the next new line of code.
export LC_ALL=C

# -----------------------------------------------------------------------
# Read the JSON payload from stdin (sent by Claude Code). D2 below parses
# tool_input.file_path out of it; consuming stdin here is also good practice
# regardless, since some environments block if stdin is never read.
# -----------------------------------------------------------------------
_stdin=$(cat)

# -----------------------------------------------------------------------
# Resolve workspace root. $CLAUDE_PROJECT_DIR is set by Claude Code when a
# hook runs; fall back to the current working directory for a manual test
# run. Normalise away exactly one trailing slash so the path-prefix
# containment check in D2 is not silently defeated by a doubled separator
# (a doubled slash makes a literal-prefix match fail even though the
# filesystem would collapse it), guarding against emptying the variable if
# WORKSPACE_ROOT is the filesystem root itself.
# -----------------------------------------------------------------------
if [ -n "$CLAUDE_PROJECT_DIR" ]; then
    WORKSPACE_ROOT="$CLAUDE_PROJECT_DIR"
else
    WORKSPACE_ROOT="$(pwd)"
fi
if [ "$WORKSPACE_ROOT" != "/" ]; then
    WORKSPACE_ROOT="${WORKSPACE_ROOT%/}"
fi
CLAUDE_MD="$WORKSPACE_ROOT/CLAUDE.md"

# -----------------------------------------------------------------------
# Derived copy of CLAUDE.md, computed once and reused by every structural
# read below: M1, M3, FOLDER_FOUND, DRIFT-1a's routing-block extraction,
# and D4's anchor-section extraction all read this file, never the raw
# CLAUDE_MD. A heading that exists only inside a fenced code block (a
# "## Routing table" shown as a worked example inside a document that is
# not itself an ICM workspace, say) is not a live marker and must not pull
# an unrelated folder into scope, nor inflate M3_COUNT, nor be picked as
# the start of a routing or folder-structure section by the naive
# heading-to-next-heading awk scoping further down; reading the raw file
# for any one of these five reads reopens exactly that hole even if every
# other one strips correctly, which is why this is one derived copy
# consumed everywhere rather than stripping done separately at each read
# site. See CHANGELOG.md 0.5.0.
#
# This is deliberately NOT "drop every fenced line", the policy DRIFT-2
# uses further down for the file a write just touched. Both shipped
# CLAUDE.md.template files (three-layer and five-layer) put the real
# "## Folder structure" section's entire content, the folder-tree diagram,
# inside a genuine fence purely for markdown rendering; dropping all fenced
# content unconditionally would delete that diagram from every real,
# generated ICM workspace's derived copy and make D4 report every folder
# named only in that diagram as undocumented on its very first write, the
# exact false-positive class this pattern exists to remove. So the fence
# tracker below buffers each fenced block's lines rather than discarding
# them immediately, and only discards the whole buffered block if it
# contains at least one line matching one of the six governed headings
# (the signature of "this fence is a worked example of ICM structure, not
# real content"); a fence with no such line, like a folder-tree diagram or
# an ordinary shell example, is flushed back out unchanged. The underlying
# open/close arithmetic, length- and character-aware so a four-backtick
# fence containing a three-backtick line is not mistaken for closed, is
# the same tracker DRIFT-2 uses further down; only the buffer-and-decide
# emit policy is new, for the reason above.
#
# If CLAUDE.md itself has a fence that opens but is never closed by a run
# of the same character at least as long, the tracker cannot see past it;
# the fallback below is the raw file rather than the partially-processed
# one, since silently discarding every real heading after an unclosed
# fence is a worse failure than occasionally reading a fenced example as
# if it were live, and DRIFT-2 already reports DRIFT-2-SKIPPED on the
# write that introduced an unclosed fence in a tracked .md file.
# -----------------------------------------------------------------------
CLAUDE_MD_STRIPPED="/tmp/icm_claude_stripped_$$"
if [ -f "$CLAUDE_MD" ]; then
    if STRIP_OUT=$(awk '
        function is_governed_heading(l) {
            return (l ~ /^## Routing table/ || l ~ /^## Folder structure/ || l ~ /^## Maintenance protocol/ || l ~ /^## Stance/ || l ~ /^## Writing rules/ || l ~ /^## Model tiering/)
        }
        BEGIN { flen = 0; fchar = ""; buf_n = 0; has_heading = 0 }
        {
            line = $0
            stripped = line
            sub(/^[ \t]*/, "", stripped)
            if (match(stripped, /^(```+|~~~+)/)) {
                run = substr(stripped, RSTART, RLENGTH)
                rchar = substr(run, 1, 1)
                rlen = length(run)
                if (flen == 0) {
                    flen = rlen; fchar = rchar; buf_n = 0; has_heading = 0
                    next
                }
                if (rchar == fchar && rlen >= flen) {
                    if (has_heading == 0) { for (i = 1; i <= buf_n; i++) print buf[i] }
                    flen = 0; fchar = ""; buf_n = 0; has_heading = 0
                    next
                }
                buf_n++; buf[buf_n] = line
                if (is_governed_heading(line)) has_heading = 1
                next
            }
            if (flen > 0) {
                buf_n++; buf[buf_n] = line
                if (is_governed_heading(line)) has_heading = 1
                next
            }
            print
        }
        END { if (flen > 0) exit 1 }
    ' "$CLAUDE_MD" 2>/dev/null); then
        printf '%s\n' "$STRIP_OUT" > "$CLAUDE_MD_STRIPPED" 2>/dev/null || : > "$CLAUDE_MD_STRIPPED"
    else
        cat "$CLAUDE_MD" > "$CLAUDE_MD_STRIPPED" 2>/dev/null || : > "$CLAUDE_MD_STRIPPED"
    fi
else
    : > "$CLAUDE_MD_STRIPPED"
fi

# =========================================================================
# D1: positive ICM marker gate.
#
# An ICM workspace is one where at least one of three structural markers
# holds. Absent all three, this folder is not an ICM workspace and the hook
# has no business in it, however many ordinary Claude Code projects with an
# ordinary CLAUDE.md exist on this machine.
#
#   M1: a line matching "^## Routing table" exists in the root CLAUDE.md,
#       outside any fenced code block.
#   M2: at least one NN_* directory exists at the workspace root.
#   M3: at least two of the four governed block headings exist in the root
#       CLAUDE.md, outside any fenced code block: "^## Maintenance
#       protocol", "^## Stance", "^## Writing rules", "^## Model tiering".
#
# M3 is two-of-four, not one-of-four, because a single stray heading (a
# "## Writing rules" section in an unrelated project's style guide, say) is
# plausible on its own; all four together in an unrelated project is not.
# M3 exists at all because a 3-layer generated workspace has no NN_* folders,
# so M2 alone under-covers it, and a workspace that renamed its routing
# heading would otherwise be indistinguishable from a random folder that
# happens to have a CLAUDE.md.
#
# Both M1 and M3 read $CLAUDE_MD_STRIPPED, not $CLAUDE_MD: a heading that
# exists only inside a fenced code block that itself looks like a governed
# heading (documentation about ICM structure, not an ICM workspace itself)
# does not count as a real marker; see the derivation comment above
# CLAUDE_MD_STRIPPED for exactly what is and is not removed.
# -----------------------------------------------------------------------
M1=0
if [ -f "$CLAUDE_MD" ]; then
    if grep -q '^## Routing table' "$CLAUDE_MD_STRIPPED" 2>/dev/null; then
        M1=1
    fi
fi

M2=0
for _stage_dir in "$WORKSPACE_ROOT"/[0-9][0-9]_*/; do
    if [ -d "$_stage_dir" ]; then
        M2=1
        break
    fi
done

M3_COUNT=0
if [ -f "$CLAUDE_MD" ]; then
    if grep -q '^## Maintenance protocol' "$CLAUDE_MD_STRIPPED" 2>/dev/null; then M3_COUNT=$((M3_COUNT + 1)); fi
    if grep -q '^## Stance' "$CLAUDE_MD_STRIPPED" 2>/dev/null; then M3_COUNT=$((M3_COUNT + 1)); fi
    if grep -q '^## Writing rules' "$CLAUDE_MD_STRIPPED" 2>/dev/null; then M3_COUNT=$((M3_COUNT + 1)); fi
    if grep -q '^## Model tiering' "$CLAUDE_MD_STRIPPED" 2>/dev/null; then M3_COUNT=$((M3_COUNT + 1)); fi
fi
M3=0
if [ "$M3_COUNT" -ge 2 ]; then
    M3=1
fi

IN_SCOPE=0
if [ "$M1" -eq 1 ] || [ "$M2" -eq 1 ] || [ "$M3" -eq 1 ]; then
    IN_SCOPE=1
fi

# A root CLAUDE.md is a necessary condition, not merely one signal among
# three. M1 and M3 both read CLAUDE.md so they cannot hold without it, but
# M2 is a filesystem glob and holds on any folder containing an NN_* directory.
# Without this clause an ordinary repository with an `01_something/` folder and
# no CLAUDE.md at all was pulled into scope and then told, at length, that a
# routing heading could not be found in a file that does not exist: 1106 bytes
# of directives about a workspace that was never an ICM workspace. Every check
# below reads CLAUDE.md for its routing truth, so no check can say anything
# meaningful without it, and the two SKIPPED notices are actively misleading in
# that state. This is the same noise class the scope gate was added to remove,
# reached through a different door.
if [ ! -f "$CLAUDE_MD" ]; then
    IN_SCOPE=0
fi

# ---------------------------------------------------------------------
# The fail-open trap, stated so nobody collapses it into the wrong shape.
#
# "Out of scope" and "in scope but this specific check cannot run" are NOT
# the same case, and they must produce opposite behaviour:
#
#   - Out of scope (IN_SCOPE=0, none of M1/M2/M3 hold): this folder is not
#     an ICM workspace at all. Exit silently below, emitting nothing, not
#     even a skip notice. Silence here is correct and deliberate.
#   - In scope but the routing heading specifically is missing (M2 or M3
#     holds, M1 does not, checked further down as DRIFT-1a-SKIPPED): this
#     folder IS an ICM workspace by every structural signal except the one
#     DRIFT-1a needs, most likely because the heading was renamed. The
#     check cannot run, and a silently-skipped Critical check is a worse
#     failure than the false positives 0.2.3/0.3.0 were fixing, which is
#     why it announces itself instead of looking identical to a clean pass.
#
# Do not simplify the gate below into "silent whenever there is no routing
# table": that sentence describes the first case only and, applied whole,
# reintroduces the fail-open bug 0.3.0 spent an entire release removing.
# The two cases are kept apart by computing IN_SCOPE from all three markers
# here, and gating DRIFT-1a-SKIPPED on M1 alone, separately, further down.
# ---------------------------------------------------------------------
if [ "$IN_SCOPE" -eq 0 ]; then
    rm -f "$CLAUDE_MD_STRIPPED"
    exit 0
fi

# =========================================================================
# D2: parse tool_input.file_path from the PostToolUse payload, without jq,
# so every check below can report only the damage this write caused.
#
# grep -o with a POSIX bracket-expression pattern (no ERE needed, no jq). If
# tool_input.file_path is absent or the payload is malformed, grep finds no
# match and exits 1, which would trip `set -e` inside this command
# substitution if left unguarded; "|| true" absorbs that, matching the
# doctrine below at the JSON-escaping block, which this revision inherits
# and every new command substitution in this file follows.
# -----------------------------------------------------------------------
PAYLOAD_PARSE_FAILED=0
MATCH=$(printf '%s\n' "$_stdin" | grep -o '"file_path"[[:space:]]*:[[:space:]]*"[^"]*"' | head -n 1) || true
if [ -z "$MATCH" ]; then
    PAYLOAD_PARSE_FAILED=1
    WRITTEN=""
else
    WRITTEN=$(printf '%s\n' "$MATCH" | sed 's/^"file_path"[[:space:]]*:[[:space:]]*"//; s/"$//') || true
    if [ -z "$WRITTEN" ]; then
        PAYLOAD_PARSE_FAILED=1
    fi
fi

# Resolve a relative payload path against the workspace root before the
# containment test below, so a relative file_path (if Claude Code ever
# sends one) is not silently treated as out-of-workspace.
if [ -n "$WRITTEN" ]; then
    case "$WRITTEN" in
        /*) : ;;
        *) WRITTEN="$WORKSPACE_ROOT/$WRITTEN" ;;
    esac
fi

# Containment guard: if the written path is not under $WORKSPACE_ROOT, it is
# not attributable to this workspace's rules. The pattern's left side is
# quoted, which treats $WORKSPACE_ROOT literally rather than as a case glob,
# so a workspace path containing "[", "*" or "?" still matches correctly.
if [ -n "$WRITTEN" ]; then
    case "$WRITTEN" in
        "$WORKSPACE_ROOT"/*) : ;;
        *) WRITTEN="" ;;
    esac
fi

# The root-level name (file or top-level folder) this write touched, if any,
# used by DRIFT-1b's attribution below. Empty if WRITTEN is empty or is the
# workspace root itself.
ROOT_CANDIDATE=""
if [ -n "$WRITTEN" ]; then
    WRITTEN_REL="${WRITTEN#"$WORKSPACE_ROOT"/}"
    case "$WRITTEN_REL" in
        */*) ROOT_CANDIDATE="${WRITTEN_REL%%/*}" ;;
        *) ROOT_CANDIDATE="$WRITTEN_REL" ;;
    esac
fi

# Optional workspace-level opt-out for DRIFT-2: one glob or literal link
# target per line, "#" comments, blank lines ignored. Absent the file,
# behaviour is unchanged. Documented in INSTALL.md and drift-rules.md.
IGNORE_FILE="$WORKSPACE_ROOT/.icm-drift-ignore"
is_ignored() {
    # $1 = the raw link target text as written in the markdown source.
    [ -f "$IGNORE_FILE" ] || return 1
    while IFS= read -r pat; do
        case "$pat" in
            '' | '#'*) continue ;;
        esac
        case "$1" in
            $pat) return 0 ;;
        esac
    done < "$IGNORE_FILE"
    return 1
}

TMPFILE="/tmp/icm_drift_$$"
: > "$TMPFILE"
FOUND=0
PRE_EXISTING_COUNT=0

# -----------------------------------------------------------------------
# Drift check 1a: stale routing entry, scoped to the "## Routing table"
# section only (unchanged scoping rationale from 0.2.3/0.3.0: CLAUDE.md
# prose elsewhere routinely names files in passing without those being
# routing entries).
#
# D2 attribution: only reported when this write touched CLAUDE.md itself
# (every stale entry in the routing table you just edited is fair game), or
# when a stale entry's own resolved path literally is the path this write
# touched (a duplicate or mis-cased entry pointing at the same target; rare,
# kept for literal fidelity to the design). Everything else that is
# genuinely stale is real but not caused by this write, and is folded into
# the one-line pre-existing count below instead of being named
# individually. /icm-sync still walks the whole table for the full audit.
#
# Scoped against $CLAUDE_MD_STRIPPED, not the raw file: this is what stops
# a decoy "## Routing table" heading sitting inside an earlier fenced
# example (documentation about ICM, not a real routing table) from being
# the heading this heading-to-next-heading scan happens to match first,
# which would otherwise extract the decoy's fake rows instead of the real
# table's. See the derivation comment above CLAUDE_MD_STRIPPED.
# -----------------------------------------------------------------------
ROUTING_BLOCK="/tmp/icm_routing_$$"
awk '/^## Routing table/{flag=1; next} /^## /{flag=0} flag' "$CLAUDE_MD_STRIPPED" > "$ROUTING_BLOCK" 2>/dev/null || : > "$ROUTING_BLOCK"

if [ "$M1" -eq 0 ]; then
    printf 'DRIFT-1a-SKIPPED: no '\''## Routing table'\'' heading (exact, case-sensitive) found in CLAUDE.md. The stale-routing-entry check did not run. This workspace is in scope (another ICM marker matched) but this specific check cannot see a routing table under a different heading; rename the heading to match, or update this hook, rather than trusting a silent pass.\n' >> "$TMPFILE"
    FOUND=1
else
    ATTRIB_ROUTING_EDIT=0
    if [ -n "$WRITTEN" ] && [ "$WRITTEN" = "$CLAUDE_MD" ]; then
        ATTRIB_ROUTING_EDIT=1
    fi
    SEEN_1A="/tmp/icm_seen1a_$$"
    : > "$SEEN_1A"
    while IFS= read -r line; do
        # Table rows are "| Task type | Read first | Also load | Skip |".
        # Column 1 is prose describing the row and routinely names a file in
        # passing without that being a routing path; strip it before
        # matching so only columns 2-4 are checked.
        case "$line" in
            \|*) line=$(printf '%s\n' "$line" | sed -E 's/^\|[^|]*\|//') || true ;;
        esac
        # Placeholder skip. Earlier versions read "brands/<brand>/links.md"
        # as the path "/links.md" and reported it missing on a correct workspace. The
        # rules, applied before the path pattern below:
        #   - An HTML line break (<br>, <br/>, <br />, any letter case) is a
        #     separator: it becomes a space and is never a placeholder.
        #   - A placeholder is "<", an ASCII letter, any run of characters other
        #     than < > and |, then ">". So <brand> and <brand name> are
        #     placeholders; <!-- -->, </b>, a lone < or >, and -> are not.
        #   - A routing token is a run delimited by whitespace, |, comma,
        #     semicolon, ( or ). A placeholder belongs to the token it touches,
        #     even when the placeholder itself contains spaces (it is collapsed
        #     to "<>" first, so the split cannot cut it in half).
        #   - A token containing a placeholder is dropped whole: not checked,
        #     not reported, not counted. Every other token goes through the
        #     same path pattern as before, so lines with no placeholder yield the
        #     same paths as before.
        # Rejected: matching the placeholder as a glob against existing folders.
        # A fresh workspace has no client or brand folder yet, so that would
        # report a Critical finding on a correct workspace.
        # Deliberate non-goals: a bare filename in a routing cell (even in a
        # parenthetical) stays a path from the workspace root, because deciding
        # it is commentary is inference over free English (see D5 above); and a
        # path wrapped in an HTML inline tag (<b>CONTEXT.md</b>) is skipped as
        # if it carried a placeholder.
        paths=$(printf '%s\n' "$line" \
            | sed -E -e 's/<[bB][rR][[:space:]]*\/?>/ /g' -e 's/<[A-Za-z][^<>|]*>/<>/g' \
            | awk '{ n = split($0, t, /[ \t|,;()]+/); for (i = 1; i <= n; i++) if (index(t[i], "<>") == 0) print t[i] }' \
            | grep -oE '[A-Za-z0-9_./][A-Za-z0-9_./-]+\.(md|json|sh)' 2>/dev/null) || true
        for path in $paths; do
            case "$path" in
                http*) continue ;;
                *\{\{*) continue ;;
            esac
            full_path="$WORKSPACE_ROOT/$path"
            if [ ! -e "$full_path" ]; then
                if grep -qF "$full_path" "$SEEN_1A" 2>/dev/null; then
                    continue
                fi
                printf '%s\n' "$full_path" >> "$SEEN_1A"
                ATTRIB=0
                if [ "$ATTRIB_ROUTING_EDIT" -eq 1 ]; then
                    ATTRIB=1
                elif [ -n "$WRITTEN" ] && [ "$full_path" = "$WRITTEN" ]; then
                    ATTRIB=1
                fi
                if [ "$ATTRIB" -eq 1 ]; then
                    printf 'DRIFT-1a: Routing entry references '\''%s'\'' in CLAUDE.md but that file does not exist. Fix: remove the entry if the file was deleted, update the path if it was moved, or create the file if it should exist.\n' "$path" >> "$TMPFILE"
                    FOUND=1
                else
                    PRE_EXISTING_COUNT=$((PRE_EXISTING_COUNT + 1))
                fi
            fi
        done
    done < "$ROUTING_BLOCK"
    rm -f "$SEEN_1A"
fi

# -----------------------------------------------------------------------
# Drift check 1b: undocumented root-level file or folder.
#
# D4: matched as a path against the "## Routing table" and "## Folder
# structure" sections specifically, bounded by non-path characters, rather
# than 0.3.0's bare substring match against the whole file (which cleared a
# file the moment its name happened to appear in unrelated prose, and
# flagged one whose routing entry used a different path form). "./" prefix
# and a trailing "/" are tolerated explicitly, since both are themselves
# path characters and would not otherwise act as boundaries; backticks and
# markdown link brackets need no special handling, since they are already
# outside the path-character class and so already act as boundaries.
#
# D2 attribution: only reported for the root-level name (file, or top-level
# folder) this write touched (ROOT_CANDIDATE, computed above). Every other
# undocumented root entry is real but not caused by this write, and is
# folded into the pre-existing count instead of being named individually.
#
# If neither anchor heading is found while the workspace is in scope, that
# is DRIFT-1b-SKIPPED, not a silent clean pass, following the same
# fail-closed doctrine as DRIFT-1a-SKIPPED above.
#
# Scoped against $CLAUDE_MD_STRIPPED, not the raw file, for the same
# decoy-heading reason as ROUTING_BLOCK above. This section's real content
# is routinely itself a fenced tree diagram (both shipped CLAUDE.md
# templates format it that way) with no governed heading inside it, so
# $CLAUDE_MD_STRIPPED preserves that diagram; only a fence that itself
# contains a governed heading line is removed. See the derivation comment
# above CLAUDE_MD_STRIPPED.
# -----------------------------------------------------------------------
FOLDER_BLOCK="/tmp/icm_folder_$$"
awk '/^## Folder structure/{flag=1; next} /^## /{flag=0} flag' "$CLAUDE_MD_STRIPPED" > "$FOLDER_BLOCK" 2>/dev/null || : > "$FOLDER_BLOCK"
FOLDER_FOUND=0
if [ -f "$CLAUDE_MD" ]; then
    if grep -q '^## Folder structure' "$CLAUDE_MD_STRIPPED" 2>/dev/null; then
        FOLDER_FOUND=1
    fi
fi

if [ "$M1" -eq 0 ] && [ "$FOLDER_FOUND" -eq 0 ]; then
    printf 'DRIFT-1b-SKIPPED: neither '\''## Routing table'\'' nor '\''## Folder structure'\'' heading (exact, case-sensitive) was found in CLAUDE.md. The undocumented-root-entry check did not run.\n' >> "$TMPFILE"
    FOUND=1
else
    ANCHOR_BLOCK="/tmp/icm_anchor_$$"
    cat "$ROUTING_BLOCK" "$FOLDER_BLOCK" > "$ANCHOR_BLOCK" 2>/dev/null || : > "$ANCHOR_BLOCK"

    for f in "$WORKSPACE_ROOT"/*; do
        [ -e "$f" ] || continue
        fname=$(basename "$f")
        case "$fname" in
            # Excluded: dotfiles, the three fixed-name routing files that are
            # never themselves routed, and the folder whose whole purpose is to
            # sit outside the working set.
            #
            # `_config`, `shared`/`_shared`, `inputs` and `specs` were previously
            # excluded here too, and that was wrong in a way that made the check
            # lie. The Maintenance protocol this pattern injects into every
            # workspace it creates says, in Rule 2a, that a new file "in a folder
            # not covered by any routing entry (for example `_config/`,
            # `_shared/`, or a stage's reference folder...) must appear in the
            # root CLAUDE.md routing table or folder-structure block in the same
            # session you create the file. Do not defer it." The hook silently
            # never checked the exact folders that rule names, so a workspace
            # could violate its own governance indefinitely with the drift check
            # reporting clean. `drift-rules.md` documented a shorter list again,
            # so the hook and /icm-sync disagreed on three folders and a user
            # trusting either was being misled by the other.
            #
            # `_config`, `_shared`, `inputs` and `specs` are documented by
            # construction in both shipped templates' `## Folder structure`
            # blocks, so a workspace this pattern generated still reports clean;
            # only one that dropped the entry is flagged, which is the point.
            #
            # `archive` and `_shared`/`shared` naming: this version renames the
            # generated `shared/` folder to `_shared/` and `archive/` to
            # `_archive/` (see naming-conventions.md's "Meta-folder convention").
            # `shared/`/`_shared/` was never on this exclusion list either way,
            # so no change was needed there: it always had to be documented via
            # the DOCUMENTED check above, and continues to be. `archive` WAS on
            # this exclusion list, so this line names both the old and new
            # spelling deliberately, for one version, so an existing workspace
            # generated before this rename (which still has an unprefixed
            # `archive/` folder) is not newly flagged by an upgraded copy of this
            # hook. See naming-conventions.md's "Backward compatibility" section.
            # This dual-spelling grace period is not permanent; a future version
            # may drop the old spelling.
            .* | CLAUDE.md | CONTEXT.md | REFERENCES.md | setup | archive | _archive) continue ;;
        esac

        # Escape the one regex metacharacter a filename realistically
        # contains (a literal dot) before building the token pattern below.
        NAME_ESCAPED=$(printf '%s\n' "$fname" | sed 's/\./\\./g') || true
        PATTERN="(^|[^A-Za-z0-9_./-])\\.?/?${NAME_ESCAPED}/?([^A-Za-z0-9_./-]|\$)"
        DOCUMENTED=0
        if grep -qE "$PATTERN" "$ANCHOR_BLOCK" 2>/dev/null; then
            DOCUMENTED=1
        fi

        if [ "$DOCUMENTED" -eq 0 ]; then
            ATTRIB=0
            if [ -n "$ROOT_CANDIDATE" ] && [ "$fname" = "$ROOT_CANDIDATE" ]; then
                ATTRIB=1
            fi
            if [ "$ATTRIB" -eq 1 ]; then
                printf 'DRIFT-1b: File or folder '\''%s'\'' exists at the workspace root but is not documented as a path in the '\''## Routing table'\'' or '\''## Folder structure'\'' section of CLAUDE.md (a mention elsewhere in the file, such as prose, does not count). Fix: add a routing entry or a folder-structure line naming it.\n' "$fname" >> "$TMPFILE"
                FOUND=1
            else
                PRE_EXISTING_COUNT=$((PRE_EXISTING_COUNT + 1))
            fi
        fi
    done
    rm -f "$ANCHOR_BLOCK"
fi
rm -f "$ROUTING_BLOCK" "$FOLDER_BLOCK"

# -----------------------------------------------------------------------
# Drift check 2: dead MD-to-MD links.
#
# D2: scoped to the file this write touched, not a workspace-wide `find`.
# This alone takes an out-of-scope-but-cluttered workspace from many
# findings on every write to none, and removes the unbounded
# `find "$WORKSPACE_ROOT" -name "*.md"` from the per-write path entirely.
# Deliberate trade-off, recorded per the handoff: a stale link elsewhere in
# the workspace that this write did not touch is not counted towards the
# pre-existing aggregate below either, because counting it costs a full-tree
# walk on every single write, which is the exact cost this revision removes
# from the other checks. Workspace-wide dead-link coverage stays /icm-sync's
# job; see WORKFLOW.md.
#
# D3: fenced blocks are stripped before matching, length- and
# character-aware (backtick and tilde), so a four-backtick fence containing
# a three-backtick line does not leave the tracker stuck "inside a fence"
# for the rest of the file, which is what a naive three-backtick toggle
# does (the same toggle `convention-guard` ships; the bug is not ported
# here). A fence still open at EOF is reported as DRIFT-2-SKIPPED rather
# than silently under-scanning the tail of the file, matching the
# DRIFT-1a-SKIPPED doctrine. Inline code spans (single-backtick pairs) are
# stripped after fence-stripping. Indented code blocks are not stripped;
# any false positive that results errs in the safe direction (a report
# against real code, not a silent miss) and is a known limitation.
#
# Declared placeholder targets (an optional root .icm-drift-ignore file) are
# excluded before the existence check.
# -----------------------------------------------------------------------
case "$WRITTEN" in
    *.md | *.MD)
        if [ -f "$WRITTEN" ]; then
            if EM_STRIPPED=$(awk '
                BEGIN { flen = 0; fchar = "" }
                {
                    line = $0
                    stripped = line
                    sub(/^[ \t]*/, "", stripped)
                    if (match(stripped, /^(```+|~~~+)/)) {
                        run = substr(stripped, RSTART, RLENGTH)
                        rchar = substr(run, 1, 1)
                        rlen = length(run)
                        if (flen == 0) { fchar = rchar; flen = rlen; next }
                        if (rchar == fchar && rlen >= flen) { fchar = ""; flen = 0; next }
                        next
                    }
                    if (flen > 0) { next }
                    print
                }
                END { if (flen > 0) exit 1 }
            ' "$WRITTEN" 2>/dev/null); then
                FENCE_UNBALANCED=0
            else
                FENCE_UNBALANCED=1
                EM_STRIPPED=""
            fi

            if [ "$FENCE_UNBALANCED" -eq 1 ]; then
                printf 'DRIFT-2-SKIPPED: %s has a fenced code block that opens but is never closed by a run of the same fence character at least as long as the opener. The dead-link check could not scan past that fence, so the rest of the file was not checked. Fix: close the fence.\n' "${WRITTEN#"$WORKSPACE_ROOT"/}" >> "$TMPFILE"
                FOUND=1
            else
                EM_NOCODE=$(printf '%s\n' "$EM_STRIPPED" | sed 's/`[^`]*`/ /g') || true
                SEEN_2="/tmp/icm_seen2_$$"
                : > "$SEEN_2"
                printf '%s\n' "$EM_NOCODE" | grep -oE '\[([^]]+)\]\(([^)]+\.md)\)' 2>/dev/null | while IFS= read -r match; do
                    target=$(printf '%s\n' "$match" | sed 's/.*](\(.*\))/\1/')
                    case "$target" in http*) continue ;; esac
                    if is_ignored "$target"; then
                        continue
                    fi
                    if grep -qF "$target" "$SEEN_2" 2>/dev/null; then
                        continue
                    fi
                    dir=$(dirname "$WRITTEN")
                    resolved="$dir/$target"
                    if [ ! -e "$resolved" ]; then
                        printf '%s\n' "$target" >> "$SEEN_2"
                        printf 'DRIFT-2: Dead link in %s: %s points to %s which does not exist. Fix: update the link target or remove the link.\n' \
                            "${WRITTEN#"$WORKSPACE_ROOT"/}" "$match" "$target" >> "$TMPFILE"
                    fi
                done
                rm -f "$SEEN_2"
            fi
        fi
        ;;
esac

# FOUND cannot cross the subshell boundary the `while` above runs in
# (it is the right-hand side of a pipe), so re-check by file size, same
# convention as 0.3.0.
if [ -s "$TMPFILE" ]; then
    FOUND=1
fi

# -----------------------------------------------------------------------
# Drift check 5: missing stage CONTEXT.md.
#
# D2 attribution: only reported when this write landed inside the stage
# folder itself (including creating it). Every other stage folder missing a
# CONTEXT.md is real but not caused by this write, and is folded into the
# pre-existing count.
# -----------------------------------------------------------------------
for d in "$WORKSPACE_ROOT"/[0-9][0-9]_*/; do
    [ -d "$d" ] || continue
    if [ ! -f "${d}CONTEXT.md" ]; then
        stage=$(basename "$d")
        ATTRIB=0
        if [ -n "$WRITTEN" ]; then
            case "$WRITTEN" in
                "$d"*) ATTRIB=1 ;;
            esac
        fi
        if [ "$ATTRIB" -eq 1 ]; then
            printf 'DRIFT-5: Stage folder '\''%s'\'' is missing a CONTEXT.md. A stage without a CONTEXT.md has no contract for a session to work from. Fix: create a CONTEXT.md from the stage template, or remove the folder if this stage is not yet ready.\n' "$stage" >> "$TMPFILE"
            FOUND=1
        else
            PRE_EXISTING_COUNT=$((PRE_EXISTING_COUNT + 1))
        fi
    fi
done

# -----------------------------------------------------------------------
# The pre-existing summary line. At most one line, a count with a pointer to
# /icm-sync, never an enumeration, per D2. Fed by the cheap, root-scoped
# checks only (1a, 1b, 5); DRIFT-2's workspace-wide coverage is deliberately
# excluded, see the comment above DRIFT-2.
#
# If the payload itself could not be parsed (PAYLOAD_PARSE_FAILED), this
# line is emitted even at a count of zero, because in that case no check
# above could attribute anything to this write, so PRE_EXISTING_COUNT
# actually holds every problem found, including any this write itself
# caused, and silence would look identical to a genuinely clean workspace.
# This is deliberately not a full sweep and not an enumeration; it is the
# one line the "do not go silent on a malformed payload" rule allows.
# -----------------------------------------------------------------------
if [ "$PRE_EXISTING_COUNT" -gt 0 ] || [ "$PAYLOAD_PARSE_FAILED" -eq 1 ]; then
    if [ "$PAYLOAD_PARSE_FAILED" -eq 1 ]; then
        NOTE=" Per-write attribution was unavailable for this run (this write's file path could not be read from the tool payload), so this count may include this write's own damage rather than only pre-existing damage."
    else
        NOTE=""
    fi
    printf 'Pre-existing: %d routing, undocumented-file, or missing-CONTEXT.md finding(s) elsewhere in this workspace were not caused by this write and are not named here.%s Run /icm-sync for the full audit.\n' "$PRE_EXISTING_COUNT" "$NOTE" >> "$TMPFILE"
    FOUND=1
fi

# -----------------------------------------------------------------------
# Dedup: collapse findings sharing a check identifier and a target, per D2's
# "no problem reported once per copy" rule. An exact-line dedup catches the
# common case (the same entry or target reported twice); it does not catch
# two differently-worded lines naming the same check and target, which is a
# known limitation of this pass rather than something attempted and missed.
# -----------------------------------------------------------------------
if [ -s "$TMPFILE" ]; then
    DEDUPED=$(awk '!seen[$0]++' "$TMPFILE") || true
    printf '%s\n' "$DEDUPED" > "$TMPFILE"
fi

# -----------------------------------------------------------------------
# Emit findings.
# When drift is found, emit a JSON hookSpecificOutput envelope so the model
# receives the directive in its next turn, not just the user's terminal.
# When no drift is found, emit nothing and exit 0.
#
# JSON escaping of the findings string:
#   Step 1: backslashes first (must be first, or later steps double-escape).
#   Step 2: double-quotes.
#   Step 3: carriage returns.
#   Step 4: tabs (literal tab char in the sed expression).
#   Step 5: actual newlines -> \n, using awk `print` (NOT `printf`) for the
#           separator. awk `printf "\\n"` re-interprets \n as a real newline;
#           `print "\\n"` emits the literal two-character escape, which is what
#           valid JSON requires inside a string.
# -----------------------------------------------------------------------
if [ "$FOUND" -eq 1 ]; then
    printf 'Fix directive: address each finding above before continuing. Update CLAUDE.md routing, create missing files, or remove stale entries as indicated. Run /icm-sync for a full audit including semantic drift patterns and any pre-existing findings this write did not touch. (icm-drift-check.sh version 0.6.2)\n' >> "$TMPFILE"

    ESCAPED=$(sed 's/\\/\\\\/g' "$TMPFILE") || true
    ESCAPED=$(printf '%s' "$ESCAPED" | sed 's/"/\\"/g') || true
    ESCAPED=$(printf '%s' "$ESCAPED" | sed 's/\r/\\r/g') || true
    ESCAPED=$(printf '%s' "$ESCAPED" | sed 's/	/\\t/g') || true
    ESCAPED=$(printf '%s' "$ESCAPED" | awk 'BEGIN{ORS=""} NR>1{print "\\n"} {printf "%s", $0} END{if(NR>0) print "\\n"}') || true

    printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"%s"}}' "$ESCAPED"
fi

rm -f "$TMPFILE" "$CLAUDE_MD_STRIPPED"
exit 0
