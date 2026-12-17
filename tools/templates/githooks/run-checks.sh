#!/bin/sh
# Shift-left checks for this repo, installed by `dextack init`.
#
#   pre-commit: secret scan + the fast checks in .githooks/pre-commit.checks
#   pre-push:   tracked-file scan + full checks in .githooks/pre-push.checks
#
# Run by hand:  sh .githooks/run-checks.sh pre-commit   (or pre-push)
# Everything:   dextack check
#
# Edit the commands in the *.checks files (one per line, # for comments).
# A line that trips the secret scan but is safe can be marked with: dextack:allow

stage="${1:-pre-commit}"
root="$(git rev-parse --show-toplevel)" || exit 1
cd "$root" || exit 1
fail=0

say() { printf '%s\n' "$*" >&2; }

# ---- 1. Secret scan -----------------------------------------------------------
# Scan the tracked working tree before pushes and during manual full checks.
if [ "$stage" = "pre-push" ]; then DEXTACK_CHECK_ALL=1; fi
if [ "$stage" = "pre-commit" ] || [ -n "$DEXTACK_CHECK_ALL" ]; then
    if [ -n "$DEXTACK_CHECK_ALL" ]; then
        files="$(git ls-files)"
    else
        files="$(git diff --cached --name-only --diff-filter=ACMR)"
    fi

    # Files that are secrets by their name.
    badfiles="$(printf '%s\n' "$files" \
        | grep -E '(^|/)\.env(\.[^/]*)?$|\.(pem|key|p12|pfx|jks)$|(^|/)id_(rsa|dsa|ecdsa|ed25519)$|(^|/)credentials\.json$|service[-_]?account[^/]*\.json$' \
        | grep -vE '\.(example|sample|template)$')"
    if [ -n "$badfiles" ]; then
        say "dextack: these files look like secrets and must not be committed:"
        say "$badfiles"
        fail=1
    fi

    # Secret-looking content.
    known='AKIA[0-9A-Z]{16}|-----BEGIN ([A-Z]+ )*PRIVATE KEY-----|AIza[0-9A-Za-z_-]{35}|gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{40,}|xox[abprs]-[A-Za-z0-9-]{10,}|sk-[A-Za-z0-9_-]{20,}|AccountKey=[A-Za-z0-9+/=]{20,}'
    generic='(password|passwd|pwd|secret|api[_-]?key|access[_-]?token|auth[_-]?token|client[_-]?secret)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"'[:space:]]{8,}["'"'"']'

    if command -v gitleaks >/dev/null 2>&1 && [ -z "$DEXTACK_CHECK_ALL" ]; then
        gitleaks git --pre-commit --staged --redact --no-banner >&2 || fail=1
    else
        if [ -n "$DEXTACK_CHECK_ALL" ]; then
            hits="$( { git grep -nIE "$known" -- . ':(exclude).githooks/*'; git grep -nIiE "$generic" -- . ':(exclude).githooks/*'; } 2>/dev/null | grep -v 'dextack:allow')"
        else
            added="$(git diff --cached -U0 --no-color --diff-filter=ACMR -- . ':(exclude).githooks/*' | grep -E '^\+' | grep -vE '^\+\+\+ ' | grep -v 'dextack:allow')"
            hits="$( { printf '%s\n' "$added" | grep -E "$known"; printf '%s\n' "$added" | grep -iE "$generic"; } )"
        fi
        if [ -n "$hits" ]; then
            say "dextack: possible secrets found:"
            # Never echo matching content into logs.
            if [ -n "$DEXTACK_CHECK_ALL" ]; then
                printf '%s\n' "$hits" | cut -d: -f1 | sort -u >&2
            else
                say "Check the staged additions."
            fi
            say "Remove them (use environment variables or a secret manager). If a line is safe, add 'dextack:allow' to it."
            fail=1
        fi
    fi
fi

# ---- 2. Project checks --------------------------------------------------------
checks="$root/.githooks/$stage.checks"
if [ -f "$checks" ]; then
    while IFS= read -r cmd; do
        cmd="$(printf '%s' "$cmd" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
        case "$cmd" in ''|'#'*) continue ;; esac
        say "dextack [$stage]: $cmd"
        if ! sh -c "$cmd" </dev/null; then
            say "dextack: FAILED: $cmd"
            fail=1
        fi
    done <<EOF
$(tr -d '\r' < "$checks")
EOF
fi

if [ "$fail" -ne 0 ]; then
    say ""
    say "dextack: $stage checks failed - fix the problems above and try again."
    say "(Commands live in .githooks/$stage.checks.)"
    exit 1
fi
say "dextack: $stage checks passed."
exit 0
