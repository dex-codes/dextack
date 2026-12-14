#!/bin/sh
# Runs tools/test-powershell.ps1 with whichever PowerShell is available.
# Skips (passes) on a machine with no PowerShell, since dextack's PowerShell parts can't run there anyway.
root="$(cd "$(dirname "$0")/.." && pwd)"
if command -v powershell.exe >/dev/null 2>&1; then ps=powershell.exe
elif command -v pwsh >/dev/null 2>&1; then ps=pwsh
else
    printf 'test-powershell: no PowerShell found, skipped\n' >&2
    exit 0
fi
script="$root/tools/test-powershell.ps1"
if command -v cygpath >/dev/null 2>&1; then script="$(cygpath -w "$script")"; fi
exec "$ps" -NoProfile -ExecutionPolicy Bypass -File "$script"
