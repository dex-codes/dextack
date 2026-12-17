#!/bin/sh
# Share the project runner with dextack check, without copying the template.
root="$(git rev-parse --show-toplevel)" || exit 1
exec sh "$root/tools/templates/githooks/run-checks.sh" "$@"
