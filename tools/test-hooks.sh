#!/bin/sh
# test-hooks.sh - proves the git hook templates block what they should and allow what they should.
# Runs before every push to dextack (see .githooks/). Run by hand: sh tools/test-hooks.sh
#
# Fake secrets are built from pieces so this file never contains one itself.

# Hooks set these; a nested test repo must not inherit them.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_PREFIX GIT_OBJECT_DIRECTORY
# Exercise ordinary hooks even when launched from the CLI's full scan.
unset DEXTACK_CHECK_ALL

root="$(cd "$(dirname "$0")/.." && pwd)"
tpl="$root/tools/templates/githooks"
tmp="$(mktemp -d 2>/dev/null || mktemp -d -t dextack)"
trap 'rm -rf "$tmp"' EXIT
pass=0; failed=0

ok()  { pass=$((pass + 1)); }
bad() { printf 'test-hooks: FAIL %s\n' "$*" >&2; failed=$((failed + 1)); }

cd "$tmp" || exit 1
# Exercise the stack's own entry point without recursively running its test suite.
(
    set -e
    mkdir stack
    cd stack
    git init -q .
    mkdir -p .githooks tools/templates/githooks
    cp "$root/.githooks/run-checks.sh" .githooks/
    cp "$tpl/run-checks.sh" tools/templates/githooks/
    printf 'touch fast\n' > .githooks/pre-commit.checks
    printf 'touch full\nexit 1\n' > .githooks/pre-push.checks
    sh .githooks/run-checks.sh pre-commit >/dev/null 2>&1
    test -f fast
    if sh .githooks/run-checks.sh pre-push >/dev/null 2>&1; then exit 1; fi
    test -f full
)
if [ "$?" = 0 ]; then ok; else bad "stack runner must run both stages and propagate failures"; fi

git init -q . && git config user.email test@example.invalid && git config user.name test && git config commit.gpgsign false
mkdir .githooks && cp "$tpl/run-checks.sh" "$tpl/pre-commit" "$tpl/pre-push" .githooks/ && chmod +x .githooks/*
git config core.hooksPath .githooks
printf 'echo fast-ok\n' > .githooks/pre-commit.checks
printf 'echo full-ok\n' > .githooks/pre-push.checks
git add .githooks && git commit -qm hooks 2>/dev/null || { bad "could not commit the hooks themselves"; }

# expect_commit <allow|block> <label> <file> <content>
expect_commit() {
    printf '%s\n' "$4" > "$3"
    git add -f "$3"
    if git commit -qm "$2" >/dev/null 2>&1; then got=allow; else got=block; fi
    if [ "$got" = "$1" ]; then ok; else bad "$2: expected $1, got $got"; fi
    if [ "$got" = block ]; then git reset -q -- "$3"; rm -f "$3"; fi
}

aws="AKIA""ABCDEFGHIJKLMNOP"
pk="-----BEGIN RSA PRIV""ATE KEY-----"
gh="ghp_""abcdefghijklmnopqrstuvwxyz0123456789AB"
sk="sk-""ant-abcdefghijklmnopqrstuvwxyz"
pw="pass""word = \"hunter2hunter2\""

expect_commit allow "clean code"           a.js  'const x = 1;'
expect_commit block "AWS key"              b.js  "aws = \"$aws\""
expect_commit block "private key"          k.txt "$pk"
expect_commit block "GitHub token"         c.js  "t = '$gh'"
expect_commit block "API key"              d.js  "k = '$sk'"
expect_commit block "password"             e.py  "$pw"
expect_commit allow "allowed line"         f.py  "$pw  # dextack:allow"
expect_commit block ".env file"            .env  'X=1'
expect_commit allow ".env.example"         .env.example 'X='
expect_commit block "pem file"             cert.pem 'x'

# A failing fast check blocks the commit; CRLF in a checks file is tolerated.
printf 'false\n' > .githooks/pre-commit.checks
expect_commit block "failing fast check"   g.js  'y'
printf 'echo fast-ok\r\n\r\n' > .githooks/pre-commit.checks
expect_commit allow "CRLF checks file"     h.js  'z'

# A failing full check blocks the push; passing ones allow it.
if sh .githooks/pre-push </dev/null >/dev/null 2>&1; then ok; else bad "pre-push with passing checks should pass"; fi
printf 'false\n' > .githooks/pre-push.checks
if sh .githooks/pre-push </dev/null >/dev/null 2>&1; then bad "pre-push with a failing check should block"; else ok; fi

# Full scan (as `dextack check` runs it) finds a secret already committed with --no-verify.
printf 'echo full-ok\n' > .githooks/pre-push.checks
printf 'k = "%s"\n' "$aws" > late.js && git add late.js && git commit -qm late --no-verify
if DEXTACK_CHECK_ALL=1 sh .githooks/run-checks.sh pre-commit >/dev/null 2>&1; then bad "full scan missed a committed secret"; else ok; fi
if log="$(sh .githooks/pre-push </dev/null 2>&1)"; then bad "ordinary pre-push missed a committed secret"
elif printf '%s' "$log" | grep -qF "$aws"; then bad "pre-push printed a secret"
elif printf '%s' "$log" | grep -qF 'late.js'; then ok
else bad "pre-push failed without identifying the file"; fi

if [ "$failed" -gt 0 ]; then
    printf 'test-hooks: %d passed, %d FAILED\n' "$pass" "$failed" >&2
    exit 1
fi
printf 'test-hooks: all %d passed\n' "$pass" >&2
exit 0
