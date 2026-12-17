<#
test-powershell.ps1 - proves dextack's PowerShell parts work, on this machine.
Runs before every push of dextack (via tools/test-powershell.sh).

  1. Every .ps1 file in dextack parses without errors.
  2. `dextack init` in a throwaway repo creates everything, detects the project's
     commands, turns the hooks on, and changes nothing when run a second time.
  3. `dextack check` passes on that clean repo, a normal commit goes through the
     installed hooks, and a commit containing a secret is blocked.

Everything happens in a temporary folder; your tools, layers and projects are not touched.
#>
$ErrorActionPreference = 'Stop'
$Repo = Split-Path -Parent $PSScriptRoot
$Cli  = Join-Path $Repo 'tools\dextack.ps1'
$script:failed = 0
$script:passed = 0
function Pass { $script:passed++ }
function Fail([string]$Message) { Write-Host "test-powershell: FAIL $Message"; $script:failed++ }
function Check([bool]$Condition, [string]$Message) { if ($Condition) { Pass } else { Fail $Message } }

# ---- 1. Parse every script ------------------------------------------------------
$scripts = @(Get-ChildItem -LiteralPath $Repo -Recurse -File -Filter '*.ps1' |
             Where-Object { $_.FullName -notmatch '\\\.git\\' })
foreach ($f in $scripts) {
    $tokens = $null; $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($f.FullName, [ref]$tokens, [ref]$errors)
    if (@($errors).Count) {
        foreach ($e in @($errors)) { Fail ("{0} line {1}: {2}" -f $f.Name, $e.Extent.StartLineNumber, $e.Message) }
    } else { Pass }
}

# ---- 2 + 3. Smoke-test init and check in a throwaway repo -----------------------
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('dextack-test-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $tmp | Out-Null
function TmpPath([string]$Rel) { Join-Path $tmp $Rel }
function Invoke-Cli([string[]]$CliArgs) {
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $Cli @CliArgs 2>&1 | ForEach-Object { "$_" }
    return [pscustomobject]@{ Code = $LASTEXITCODE; Out = ($out -join "`n") }
}

$eap = $ErrorActionPreference
$ErrorActionPreference = 'Continue'   # git writes progress and notices to stderr
Push-Location -LiteralPath $tmp
try {
    & git init -q . 2>$null | Out-Null
    & git config user.email 'test@example.invalid'
    & git config user.name 'dextack test'
    & git config commit.gpgsign false
    [IO.File]::WriteAllText((TmpPath 'package.json'), '{ "name": "demo", "scripts": { "lint": "echo lint", "test": "echo test", "build": "echo build" } }')

    $r = Invoke-Cli @('init')
    Check ($r.Code -eq 0) "dextack init exited with $($r.Code):`n$($r.Out)"
    foreach ($p in @('AGENTS.md', 'CLAUDE.md', 'context\now.md', 'context\inbox\README.md', '.gitattributes',
                     '.githooks\run-checks.sh', '.githooks\pre-commit', '.githooks\pre-push',
                     '.githooks\pre-commit.checks', '.githooks\pre-push.checks')) {
        Check (Test-Path -LiteralPath (TmpPath $p)) "dextack init did not create $p"
    }
    if (Test-Path -LiteralPath (TmpPath '.githooks\pre-commit.checks')) {
        Check ([IO.File]::ReadAllText((TmpPath '.githooks\pre-commit.checks')) -match 'npm run lint') 'pre-commit.checks is missing the detected lint command'
        Check ([IO.File]::ReadAllText((TmpPath '.githooks\pre-push.checks')) -match 'npm run test') 'pre-push.checks is missing the detected test command'
        Check (-not [IO.File]::ReadAllText((TmpPath '.githooks\run-checks.sh')).Contains("`r")) 'run-checks.sh was written with Windows line endings'
    }
    if (Test-Path -LiteralPath (TmpPath 'CLAUDE.md')) {
        Check ([IO.File]::ReadAllText((TmpPath 'CLAUDE.md')).Trim() -eq '@AGENTS.md') 'CLAUDE.md does not import AGENTS.md'
    }
    Check (("$(& git config --get core.hooksPath)").Trim() -eq '.githooks') 'dextack init did not turn the hooks on'

    # Running init again must change nothing.
    # Compare the small file byte for byte, even in shells without Get-FileHash.
    $before = [Convert]::ToBase64String([IO.File]::ReadAllBytes((TmpPath 'AGENTS.md')))
    $r = Invoke-Cli @('init')
    Check ($r.Code -eq 0) "second dextack init exited with $($r.Code):`n$($r.Out)"
    Check ([Convert]::ToBase64String([IO.File]::ReadAllBytes((TmpPath 'AGENTS.md'))) -ceq $before) 'second dextack init changed AGENTS.md'
    $rules = [regex]::Matches([IO.File]::ReadAllText((TmpPath '.gitattributes')), '\.githooks/\*\* text eol=lf').Count
    Check ($rules -eq 1) ".gitattributes has the hooks rule $rules times (expected 1)"

    # Check, commit through the hooks, and block a secret. (npm may not exist here, so use stand-in checks.)
    [IO.File]::WriteAllText((TmpPath '.githooks\pre-commit.checks'), "echo fast-ok`r`n")
    [IO.File]::WriteAllText((TmpPath '.githooks\pre-push.checks'), "echo full-ok`r`n")
    $r = Invoke-Cli @('check')
    Check ($r.Code -eq 0) "dextack check failed on a clean repo:`n$($r.Out)"

    & git add -A 2>$null | Out-Null
    & git commit -qm 'first' 2>$null | Out-Null
    Check ($LASTEXITCODE -eq 0) 'a clean commit was blocked by the installed hooks'

    [IO.File]::WriteAllText((TmpPath 'leak.js'), ('const k = "AKIA' + 'ABCDEFGHIJKLMNOP";'))
    & git add leak.js 2>$null | Out-Null
    & git commit -qm 'leak' 2>$null | Out-Null
    Check ($LASTEXITCODE -ne 0) 'the installed pre-commit hook let a secret through'

    $r = Invoke-Cli @('help')
    Check ($r.Code -eq 0 -and $r.Out -match 'dextack doctor') 'dextack help failed or is missing commands'

    # Doctor must run to the end and report on this project, both with hooks on and with them off
    # (its verdict depends on your real setup, so only "it finished" is asserted).
    foreach ($state in @('on', 'off')) {
        if ($state -eq 'off') { & git config --unset core.hooksPath }
        $r = Invoke-Cli @('doctor')
        Check ($r.Out -match 'doctor: (healthy|\d+ problem)' -and $r.Out -match 'This project') "dextack doctor didn't finish with hooks $state`:`n$($r.Out)"
        if ($state -eq 'off') {
            Check ($r.Out -match 'installed but off') "dextack doctor didn't report the hooks being off:`n$($r.Out)"
            & git config core.hooksPath .githooks
        }
    }
}
finally {
    Pop-Location
    $ErrorActionPreference = $eap
    try { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction Stop } catch { Write-Host "test-powershell: note: couldn't delete $tmp" }
}

if ($script:failed) {
    Write-Host "test-powershell: $($script:passed) passed, $($script:failed) FAILED"
    exit 1
}
Write-Host "test-powershell: all $($script:passed) passed"
exit 0
