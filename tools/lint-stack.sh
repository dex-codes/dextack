#!/bin/sh
# lint-stack.sh - checks that keep dextack portable, light and self-contained.
# Runs before every commit to dextack (see .githooks/). Run by hand: sh tools/lint-stack.sh
#
#   1. every skill has valid frontmatter (name = folder, description <= 1024 chars)
#   2. size budgets (rules are loaded on every turn, so they must stay small)
#   3. no AI model names in skills or rules (they go stale; adapters/ maps levels to models)
#   4. no tool-specific names in skills (keeps them working in any tool)
#   5. every skill referenced exists, and every skill is listed in AGENTS.md
#   6. every playbook in dex-mode's table exists, and every playbook is in the table
#   7. no personal name in skills (identity lives only in AGENTS.md "About me")
#   8. shell scripts parse, and hook templates keep LF line endings
#   9. known PowerShell pitfalls (e.g. [string](& cmd) can be null in PowerShell 5.1)
#  10. every route has a request and an expected outcome in tools/skill-cases.md

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root" || exit 1
problems=0
fail() { printf 'lint-stack: %s\n' "$*" >&2; problems=$((problems + 1)); }

MAX_SKILL=6144
MAX_PLAYBOOK=3072
MAX_RULES=8192

# ---- 1 + 2. Skill frontmatter and sizes --------------------------------------
for dir in skills/*/; do
    dir="${dir%/}"
    folder="${dir#skills/}"
    file="$dir/SKILL.md"
    if [ ! -f "$file" ]; then fail "$dir has no SKILL.md"; continue; fi

    if [ "$(head -n 1 "$file" | tr -d '\r')" != "---" ]; then
        fail "$file must start with a --- frontmatter line"
        continue
    fi
    front="$(sed -n '2,/^---[[:space:]]*$/p' "$file" | tr -d '\r')"
    printf '%s\n' "$front" | grep -qxE -- '---[[:space:]]*' || fail "$file: unclosed frontmatter"
    name="$(printf '%s\n' "$front" | sed -n 's/^name:[[:space:]]*//p' | head -n 1)"
    desc="$(printf '%s\n' "$front" | sed -n 's/^description:[[:space:]]*//p' | head -n 1)"

    [ "$name" = "$folder" ] || fail "$file: name '$name' must match its folder '$folder'"
    printf '%s' "$name" | grep -Eq '^[a-z0-9]([a-z0-9-]{0,62}[a-z0-9])?$' \
        || fail "$file: name must be 1-64 lowercase letters, digits or hyphens"
    [ -n "$desc" ] || fail "$file: missing description"
    len=$(printf '%s' "$desc" | wc -c)
    [ "$len" -le 1024 ] || fail "$file: description is $len chars (max 1024)"

    size=$(wc -c < "$file")
    [ "$size" -le "$MAX_SKILL" ] || fail "$file is $size bytes (max $MAX_SKILL): split it or cut it"
done

for pb in skills/*/playbooks/*.md; do
    [ -f "$pb" ] || continue
    size=$(wc -c < "$pb")
    [ "$size" -le "$MAX_PLAYBOOK" ] || fail "$pb is $size bytes (max $MAX_PLAYBOOK)"
done

size=$(wc -c < AGENTS.md)
[ "$size" -le "$MAX_RULES" ] || fail "AGENTS.md is $size bytes (max $MAX_RULES): it loads on every turn in every tool"

# ---- 3. No model names ---------------------------------------------------------
models='\b(opus|sonnet|haiku|fable|mythos)\b|\bgpt-?[0-9]|\bgemini-?[0-9]|\bllama-?[0-9]|\bgrok-?[0-9]|\bclaude-[a-z]+-[0-9]'
hits="$(grep -rnIiE "$models" skills AGENTS.md 2>/dev/null)"
[ -z "$hits" ] || fail "AI model names found (put model choices in adapters/, not skills or rules):
$hits"

# ---- 4. No tool-specific names in skills ---------------------------------------
toolish='AskUserQuestion|TodoWrite|subagent_type|run_in_background|Task tool|\.cursor/|\.claude/skills|~/\.codex|~/\.gemini|Bugbot|cursor-team-kit'
hits="$(grep -rnIE "$toolish" skills 2>/dev/null)"
[ -z "$hits" ] || fail "tool-specific names in skills (use neutral words; map them in adapters/):
$hits"

# ---- 5. Skill references -------------------------------------------------------
refs="$(grep -rhoIE '\*\*[a-z0-9-]+\*\* skill' skills AGENTS.md 2>/dev/null | sed 's/\*\*//g; s/ skill$//' | sort -u)"
listed="$(grep -oE '^- \*\*[a-z0-9-]+\*\*:' AGENTS.md | sed 's/^- \*\*//; s/\*\*:$//' | sort -u)"
for r in $refs $listed; do
    [ -f "skills/$r/SKILL.md" ] || fail "refers to the '$r' skill, but skills/$r/SKILL.md doesn't exist"
done
for dir in skills/*/; do
    s="$(basename "$dir")"
    printf '%s\n' "$listed" | grep -qx "$s" || fail "skill '$s' isn't listed under 'My skills' in AGENTS.md, so agents won't know it exists"
done

# ---- 6. dex-mode playbooks -----------------------------------------------------
if [ -f skills/dex-mode/SKILL.md ]; then
    table="$(grep -oE '^\| `[a-z0-9-]+\.md`' skills/dex-mode/SKILL.md | sed 's/^| `//; s/`$//' | sort -u)"
    for p in $table; do
        [ -f "skills/dex-mode/playbooks/$p" ] || fail "dex-mode lists playbooks/$p, which doesn't exist"
    done
    for pb in skills/dex-mode/playbooks/*.md; do
        [ -f "$pb" ] || continue
        b="$(basename "$pb")"
        printf '%s\n' "$table" | grep -qx "$b" || fail "playbook $b isn't in dex-mode's table, so it will never be picked"
    done
fi

# Each route needs a concrete trial. Behaviour is evaluated by a fresh reader.
if ! awk -F ' *[|] *' '
    FNR == NR { routes[$1] = 1; next }
    /^\|/ && $2 != "Route" && $2 !~ /^-+$/ {
        if (NF != 5 || !($2 in routes) || $3 !~ /[^[:space:]]/ || $4 !~ /[^[:space:]]/) {
            print "Invalid skill trial at line " FNR > "/dev/stderr"
            bad = 1
        }
        seen[$2] = 1
    }
    END {
        for (r in routes) if (!(r in seen)) {
            print "Missing trial for " r > "/dev/stderr"
            bad = 1
        }
        exit bad
    }
' - tools/skill-cases.md <<EOF
$listed
$table
EOF
then fail "check tools/skill-cases.md"; fi

# ---- 7. No personal name in skills ---------------------------------------------
me="$(sed -n 's/^- Name:[[:space:]]*\([A-Za-z][A-Za-z-]*\).*/\1/p' AGENTS.md | head -n 1)"
if [ -n "$me" ]; then
    hits="$(grep -rnIw "$me" skills 2>/dev/null)"
    [ -z "$hits" ] || fail "skills mention '$me' by name (say \"the user\"; identity lives in AGENTS.md):
$hits"
else
    fail "AGENTS.md has no '- Name: ...' line under 'About me'"
fi

# ---- 8. Scripts ----------------------------------------------------------------
[ -f .githooks/run-checks.sh ] || fail "missing .githooks/run-checks.sh entry point for dextack check"
for f in tools/templates/githooks/run-checks.sh tools/templates/githooks/pre-commit tools/templates/githooks/pre-push bin/dextack tools/*.sh .githooks/pre-commit .githooks/pre-push .githooks/run-checks.sh; do
    [ -f "$f" ] || continue
    sh -n "$f" 2>/dev/null || fail "$f has a shell syntax error"
    if grep -q "$(printf '\r')" "$f"; then fail "$f has Windows (CRLF) line endings; hooks need LF"; fi
done

# ---- 9. PowerShell pitfalls we've been bitten by ---------------------------------
# [string](& cmd) is $null in Windows PowerShell 5.1 when cmd prints nothing, so a later
# .Trim() crashes. "$(& cmd)" is always a string.
hits="$(grep -nE '\[string\][[:space:]]*\([[:space:]]*&' sync.ps1 tools/*.ps1 2>/dev/null)"
[ -z "$hits" ] || fail "use \"\$(& cmd)\" instead of [string](& cmd): it can be null in PowerShell 5.1:
$hits"

if [ "$problems" -gt 0 ]; then
    printf 'lint-stack: %d problem(s)\n' "$problems" >&2
    exit 1
fi
printf 'lint-stack: ok\n' >&2
exit 0
