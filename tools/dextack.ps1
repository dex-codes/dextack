<#
dextack command line.

  dextack init    Set up the current folder for AI agents
  dextack sync    Link skills and rules into every installed AI tool
  dextack where   Show where dextack lives
  dextack help    Show help
#>
param(
    [Parameter(Position = 0)][string]$Command = 'help',
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Rest
)

$ErrorActionPreference = 'Stop'
$Repo = Split-Path -Parent $PSScriptRoot
$Utf8 = New-Object System.Text.UTF8Encoding($false)

function Show-Help {
    Write-Host ''
    Write-Host 'dextack - your portable AI working stack'
    Write-Host ''
    Write-Host '  dextack init    Set up this folder for AI agents (AGENTS.md, CLAUDE.md, context\,'
    Write-Host '                  and git hooks: secret scan + checks before commit and push)'
    Write-Host '  dextack check   Run all of this repo''s checks now (do this before a PR)'
    Write-Host '  dextack sync    Link your skills and rules into every installed AI tool'
    Write-Host '                  (add -WhatIf to preview, -All to include tools not installed yet)'
    Write-Host '  dextack layer add <folder> [name]   Add a folder of guardrails (rules and/or skills)'
    Write-Host '  dextack layer list                  Show guardrail layers and what they contain'
    Write-Host '  dextack layer remove <name>         Remove a guardrail layer'
    Write-Host '  dextack where   Show where dextack lives'
    Write-Host '  dextack help    Show this help'
    Write-Host ''
}

function Test-InGitRepo([string]$Dir) {
    $d = Get-Item -LiteralPath $Dir
    while ($d) {
        if (Test-Path -LiteralPath (Join-Path $d.FullName '.git')) { return $true }
        $d = $d.Parent
    }
    return $false
}

function Get-ProjectFacts([string]$Dir) {
    $f = @{ Stack = @(); Install = $null; Build = $null; Run = $null; Test = $null; Lint = $null; Fast = @(); Notes = @() }

    function Has([string]$Name) { Test-Path -LiteralPath (Join-Path $Dir $Name) }

    # Node.js
    if (Has 'package.json') {
        $pm = 'npm'
        if (Has 'pnpm-lock.yaml') { $pm = 'pnpm' }
        elseif (Has 'yarn.lock') { $pm = 'yarn' }
        elseif ((Has 'bun.lockb') -or (Has 'bun.lock')) { $pm = 'bun' }
        $runner = @{ npm = 'npm run'; pnpm = 'pnpm'; yarn = 'yarn'; bun = 'bun run' }[$pm]
        $f.Stack += "Node.js ($pm)"
        $f.Install = "$pm install"
        $scripts = @()
        try {
            $pkg = Get-Content -LiteralPath (Join-Path $Dir 'package.json') -Raw | ConvertFrom-Json
            if ($pkg.scripts) { $scripts = @($pkg.scripts.PSObject.Properties | ForEach-Object { $_.Name }) }
        } catch { $f.Notes += 'package.json could not be read.' }
        if ($scripts -contains 'build') { $f.Build = "$runner build" }
        foreach ($s in @('dev', 'start', 'serve')) { if (-not $f.Run -and $scripts -contains $s) { $f.Run = "$runner $s" } }
        if ($scripts -contains 'test') { $f.Test = "$runner test" }
        foreach ($s in @('lint', 'check', 'typecheck', 'format')) { if (-not $f.Lint -and $scripts -contains $s) { $f.Lint = "$runner $s" } }
        foreach ($s in @('lint', 'typecheck', 'type-check', 'check', 'format:check')) { if ($scripts -contains $s) { $f.Fast += "$runner $s" } }
        if ($scripts.Count) { $f.Notes += 'package.json scripts: ' + ($scripts -join ', ') }
    }

    # .NET
    $sln  = @(Get-ChildItem -LiteralPath $Dir -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -in @('.sln', '.slnx') })
    $proj = @(Get-ChildItem -LiteralPath $Dir -File -Recurse -Depth 2 -ErrorAction SilentlyContinue |
              Where-Object { $_.Extension -in @('.csproj', '.fsproj', '.vbproj') })
    if ($sln.Count -or $proj.Count) {
        $f.Stack += '.NET'
        $target = ''
        if ($sln.Count) { $target = ' "' + $sln[0].Name + '"' }
        if (-not $f.Install) { $f.Install = "dotnet restore$target" }
        if (-not $f.Build)   { $f.Build   = "dotnet build$target" }
        if (-not $f.Test)    { $f.Test    = "dotnet test$target" }
        if (-not $f.Run -and $proj.Count -eq 1) {
            $rel = $proj[0].FullName.Substring($Dir.TrimEnd('\').Length).TrimStart('\')
            $f.Run = "dotnet run --project `"$rel`""
        }
    }

    # Python
    if ((Has 'pyproject.toml') -or (Has 'requirements.txt')) {
        $f.Stack += 'Python'
        if (Has 'uv.lock')               { $i = 'uv sync';                         $t = 'uv run pytest' }
        elseif (Has 'poetry.lock')       { $i = 'poetry install';                  $t = 'poetry run pytest' }
        elseif (Has 'requirements.txt')  { $i = 'pip install -r requirements.txt'; $t = 'pytest' }
        else                             { $i = 'pip install -e .';                $t = 'pytest' }
        if (-not $f.Install) { $f.Install = $i }
        if (-not $f.Test -and ((Has 'tests') -or (Has 'pytest.ini') -or (Has 'conftest.py'))) { $f.Test = $t }
        if ((Has 'pyproject.toml') -and ([IO.File]::ReadAllText((Join-Path $Dir 'pyproject.toml')) -match '\[tool\.ruff')) {
            $f.Fast += 'ruff check .'
            if (-not $f.Lint) { $f.Lint = 'ruff check .' }
        }
    }

    # Go / Rust
    if (Has 'go.mod') {
        $f.Stack += 'Go'
        if (-not $f.Build) { $f.Build = 'go build ./...' }
        if (-not $f.Test)  { $f.Test  = 'go test ./...' }
        $f.Fast += 'go vet ./...'
    }
    if (Has 'Cargo.toml') {
        $f.Stack += 'Rust'
        if (-not $f.Build) { $f.Build = 'cargo build' }
        if (-not $f.Test)  { $f.Test  = 'cargo test' }
        if (-not $f.Run)   { $f.Run   = 'cargo run' }
    }

    # Other useful signals
    if (Has 'Makefile') {
        $targets = @(Select-String -LiteralPath (Join-Path $Dir 'Makefile') -Pattern '^([A-Za-z0-9][A-Za-z0-9_.-]*):' |
                     ForEach-Object { $_.Matches[0].Groups[1].Value } | Select-Object -Unique)
        if ($targets.Count) { $f.Notes += 'Makefile targets: ' + ($targets -join ', ') }
    }
    $found = @()
    foreach ($n in @('Dockerfile', 'docker-compose.yml', 'compose.yaml', 'cloudbuild.yaml', 'app.yaml', 'terraform', '.github\workflows', '.env.example')) {
        if (Has $n) { $found += $n }
    }
    if ($found.Count) { $f.Notes += 'Also found: ' + ($found -join ', ') }

    return $f
}

function Format-Command([string]$Label, $Value) {
    if ($Value) { return "- ${Label}: ``$Value``" }
    return "- ${Label}: TODO"
}

function Get-GitTop([string]$Dir) {
    $top = $null
    try { $top = & git -C $Dir rev-parse --show-toplevel 2>$null } catch { $top = $null }
    if (-not $top -or $LASTEXITCODE -ne 0) { return $null }
    return ([string]$top).Trim().Replace('/', '\').TrimEnd('\')
}

function Write-LfFile([string]$Path, [string]$Text) {
    [IO.File]::WriteAllText($Path, $Text.Replace("`r`n", "`n"), $Utf8)
}

function Install-Hooks([string]$Dir, $Facts) {
    $hooks = Join-Path $Dir '.githooks'
    $tpl   = Join-Path $PSScriptRoot 'templates\githooks'
    if (-not (Test-Path -LiteralPath $hooks)) { New-Item -ItemType Directory -Path $hooks | Out-Null }

    $created = @()
    foreach ($n in @('run-checks.sh', 'pre-commit', 'pre-push')) {
        $dst = Join-Path $hooks $n
        if (Test-Path -LiteralPath $dst) { continue }
        Write-LfFile $dst ([IO.File]::ReadAllText((Join-Path $tpl $n)))
        $created += $n
    }

    $pc = Join-Path $hooks 'pre-commit.checks'
    if (-not (Test-Path -LiteralPath $pc)) {
        $lines = @('# Fast checks before every commit: one command per line, # for comments.',
                   '# Keep these quick (lint, format check, type check). The secret scan always runs too.')
        $fast = @($Facts.Fast | Select-Object -Unique)
        if ($fast.Count) { $lines += $fast } else { $lines += '# TODO: add your lint / type-check command, e.g. npm run lint' }
        Write-LfFile $pc (($lines -join "`n") + "`n")
        $created += 'pre-commit.checks'
    }
    $pp = Join-Path $hooks 'pre-push.checks'
    if (-not (Test-Path -LiteralPath $pp)) {
        $lines = @('# Full checks before every push: these should match what CI runs.',
                   '# One command per line, # for comments.')
        $full = @(@($Facts.Build, $Facts.Test) | Where-Object { $_ })
        if ($full.Count) { $lines += $full } else { $lines += '# TODO: add your build and test commands, e.g. npm test' }
        Write-LfFile $pp (($lines -join "`n") + "`n")
        $created += 'pre-push.checks'
    }
    if ($created.Count) { Write-Host ('  created .githooks\ (' + ($created -join ', ') + ')') } else { Write-Host '  .githooks\ already set up.' }

    # Hook scripts must keep LF line endings on every machine.
    $ga = Join-Path $Dir '.gitattributes'
    $gaText = ''
    if (Test-Path -LiteralPath $ga) { $gaText = [IO.File]::ReadAllText($ga) }
    if ($gaText -notmatch '(?m)^\.githooks/\*\* text eol=lf') {
        $sep = ''
        if ($gaText -and -not $gaText.EndsWith("`n")) { $sep = "`n" }
        [IO.File]::WriteAllText($ga, $gaText + $sep + ".githooks/** text eol=lf`n", $Utf8)
        Write-Host '  updated .gitattributes (hooks keep LF line endings)'
    }

    # Turn the hooks on.
    $top = Get-GitTop $Dir
    if (-not $top) {
        Write-Warning "Hooks created but NOT active: this isn't a git repo yet. Run 'git init', then 'dextack init' again."
        return
    }
    if ($top -ine $Dir.TrimEnd('\')) {
        Write-Warning "Hooks created but NOT active: run 'dextack init' from the repo root ($top)."
        return
    }
    $cur = $null
    try { $cur = & git -C $Dir config --get core.hooksPath 2>$null } catch { $cur = $null }
    if ($cur) { $cur = ([string]$cur).Trim() }
    if ($cur -eq '.githooks') {
        Write-Host '  git hooks already on'
    } elseif ($cur) {
        Write-Warning "This repo already runs hooks from '$cur' (e.g. Husky), so dextack's hooks were NOT turned on. Call 'sh .githooks/run-checks.sh pre-commit' and '... pre-push' from your existing hooks."
    } else {
        $gitHooks = ([string](& git -C $Dir rev-parse --git-path hooks)).Trim()
        if (-not [IO.Path]::IsPathRooted($gitHooks)) { $gitHooks = Join-Path $Dir $gitHooks }
        $custom = @(Get-ChildItem -LiteralPath $gitHooks -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -ne '.sample' })
        if ($custom.Count) {
            Write-Warning ("This repo has its own hooks in .git\hooks (" + (($custom | ForEach-Object { $_.Name }) -join ', ') + "). Turning on .githooks would disable them, so it was skipped. Move them into .githooks\, then run: git config core.hooksPath .githooks")
        } else {
            & git -C $Dir config core.hooksPath .githooks
            Write-Host '  turned on git hooks: secret scan + fast checks before commit, full checks before push'
        }
    }
    # Record the executable bit so the hooks also run for Mac/Linux teammates.
    $eap = $ErrorActionPreference; $ErrorActionPreference = 'Continue'   # git's CRLF notices on stderr are not errors
    try { & git -C $Dir add --chmod=+x -- .githooks/run-checks.sh .githooks/pre-commit .githooks/pre-push 2>$null | Out-Null }
    finally { $ErrorActionPreference = $eap }
    Write-Host '  staged the hook scripts as executable (for Mac/Linux teammates)'
}

function Get-GitSh {
    $git = Get-Command git -ErrorAction SilentlyContinue
    if ($git) {
        $gitRoot = Split-Path -Parent (Split-Path -Parent $git.Source)
        foreach ($c in @("$gitRoot\bin\sh.exe", "$gitRoot\usr\bin\sh.exe")) { if (Test-Path -LiteralPath $c) { return $c } }
    }
    $sh = Get-Command sh -ErrorAction SilentlyContinue
    if ($sh) { return $sh.Source }
    throw "Couldn't find sh.exe from Git for Windows. Is Git installed?"
}

function Invoke-Check {
    $top = Get-GitTop (Get-Location).Path
    if (-not $top) { throw 'Not inside a git repository.' }
    $script = Join-Path $top '.githooks\run-checks.sh'
    if (-not (Test-Path -LiteralPath $script)) { throw "No dextack checks in this repo. Run 'dextack init' in $top first." }
    $sh = Get-GitSh
    $env:DEXTACK_CHECK_ALL = '1'
    $failed = $false
    foreach ($stage in @('pre-commit', 'pre-push')) {
        Write-Host "== $stage checks (secret scan covers all tracked files) =="
        & $sh $script.Replace('\', '/') $stage | Out-Host   # its messages go straight to the console
        if ($LASTEXITCODE -ne 0) { $failed = $true }
    }
    Write-Host ''
    if ($failed) { Write-Host 'dextack check: FAILED'; exit 1 }
    Write-Host 'dextack check: all passed'
    exit 0
}

function Invoke-Init {
    $dir = (Get-Location).Path
    if ($dir.TrimEnd('\') -ieq $Repo.TrimEnd('\')) {
        throw "This is the dextack repo itself. Run 'dextack init' inside a project folder."
    }
    $name   = Split-Path -Leaf $dir
    $agents = Join-Path $dir 'AGENTS.md'
    $claude = Join-Path $dir 'CLAUDE.md'

    Write-Host "dextack init: $dir"
    if (-not (Test-InGitRepo $dir)) { Write-Warning "Not a git repository yet. Run 'git init' if this project should be one." }

    $f = Get-ProjectFacts $dir
    if (Test-Path -LiteralPath $agents) {
        Write-Host '  AGENTS.md already exists - left as it is.'
        if ([IO.File]::ReadAllText($agents) -notmatch '\.githooks') {
            Write-Host "  (Tip: ask your agent to add a '## Checks' section about .githooks and 'dextack check' to it.)"
        }
    } else {
        $L = New-Object System.Collections.Generic.List[string]
        $L.Add("# $name")
        $L.Add('')
        $L.Add('<!-- Created by `dextack init`. Ask your agent to run the init-project skill to fill in the TODOs, then check them. Keep this file about the project, not about you: your personal rules live in dextack. -->')
        $L.Add('')
        $L.Add('## What this is')
        $L.Add('TODO: one or two lines on what this project does and who uses it.')
        $L.Add('')
        $L.Add('## Stack')
        if ($f.Stack.Count) { $L.Add('- ' + ($f.Stack -join ', ') + ' (detected)') } else { $L.Add('- TODO') }
        $L.Add('')
        $L.Add('## Commands')
        $L.Add((Format-Command 'Install' $f.Install))
        $L.Add((Format-Command 'Build' $f.Build))
        $L.Add((Format-Command 'Run' $f.Run))
        $L.Add((Format-Command 'Test' $f.Test))
        $L.Add((Format-Command 'Lint / check' $f.Lint))
        foreach ($n in $f.Notes) { $L.Add("- Note: $n") }
        $L.Add('')
        $L.Add('## Layout')
        $skip = @('node_modules', 'bin', 'obj', 'dist', 'build', 'out', 'target', 'venv', '__pycache__', 'coverage')
        $dirs = @(Get-ChildItem -LiteralPath $dir -Directory -ErrorAction SilentlyContinue |
                  Where-Object { -not $_.Name.StartsWith('.') -and $skip -notcontains $_.Name })
        if ($dirs.Count) { foreach ($d in $dirs) { $L.Add("- ``$($d.Name)/`` - TODO") } } else { $L.Add('- TODO') }
        $L.Add('')
        $L.Add('## Conventions')
        $L.Add('- TODO: naming, branching, PR and commit rules specific to this project.')
        $L.Add('')
        $L.Add("## Don't")
        $L.Add('- Never commit secrets, `.env` files or credentials.')
        $L.Add('- TODO: anything agents must never touch in this project.')
        $L.Add('')
        $L.Add('## Owners')
        $L.Add('- TODO: who owns this and who should review changes.')
        $L.Add('')
        $L.Add('## Project context')
        $L.Add('- `context/now.md`: where this project stands right now. Read it before starting work; update it when something important changes.')
        $L.Add('- `context/inbox/`: saved email and chat threads about this project, newest first by file name.')
        $L.Add('- Both are committed with the project: never put passwords, keys or personal data in them.')
        $L.Add('')
        $L.Add('## Checks (shift left)')
        $L.Add('- Before every commit, a git hook scans for secrets and runs the fast checks in `.githooks/pre-commit.checks`.')
        $L.Add('- Before every push, it runs the full checks in `.githooks/pre-push.checks`. These must match what CI runs.')
        $L.Add('- Run `dextack check` (or `sh .githooks/run-checks.sh pre-push`) before saying work is done or opening a PR.')
        $L.Add('- Never bypass the hooks (`--no-verify`) unless the owner explicitly says so. Fix the cause instead.')
        [IO.File]::WriteAllText($agents, (($L -join "`r`n") + "`r`n"), $Utf8)
        Write-Host '  created AGENTS.md'
        if ($f.Stack.Count) { Write-Host ('  detected: ' + ($f.Stack -join ', ')) }
    }

    # Claude Code reads CLAUDE.md; point it at AGENTS.md so there's one source of truth.
    if (Test-Path -LiteralPath $claude) {
        $c = [IO.File]::ReadAllText($claude)
        if ($c -notmatch '(?m)^@AGENTS\.md\s*$') {
            Write-Host "  CLAUDE.md already exists - add a line '@AGENTS.md' to it so Claude Code reads AGENTS.md."
        } else {
            Write-Host '  CLAUDE.md already points at AGENTS.md.'
        }
    } else {
        [IO.File]::WriteAllText($claude, "@AGENTS.md`r`n", $Utf8)
        Write-Host '  created CLAUDE.md (points Claude Code at AGENTS.md)'
    }

    # Project context: committed with this project's own git.
    $ctx       = Join-Path $dir 'context'
    $now       = Join-Path $ctx 'now.md'
    $inbox     = Join-Path $ctx 'inbox'
    $inboxNote = Join-Path $inbox 'README.md'
    $templates = Join-Path $PSScriptRoot 'templates'

    if (-not (Test-Path -LiteralPath $inbox)) { New-Item -ItemType Directory -Path $inbox -Force | Out-Null }

    if (Test-Path -LiteralPath $now) {
        Write-Host '  context\now.md already exists - left as it is.'
    } else {
        $t = [IO.File]::ReadAllText((Join-Path $templates 'project-now.md')).Replace('{{PROJECT}}', $name)
        [IO.File]::WriteAllText($now, $t, $Utf8)
        Write-Host '  created context\now.md'
    }

    if (Test-Path -LiteralPath $inboxNote) {
        Write-Host '  context\inbox\ already set up.'
    } else {
        # A file inside the folder so git tracks it (git ignores empty folders).
        Copy-Item -LiteralPath (Join-Path $templates 'project-inbox-readme.md') -Destination $inboxNote
        Write-Host '  created context\inbox\'
    }

    Install-Hooks $dir $f

    Write-Host ''
    Write-Host 'Next: in your AI tool, run /init-project (or say "use the init-project skill")'
    Write-Host 'to fill in the TODOs and check commands, then review and commit.'
}

function Invoke-Sync([string[]]$SyncArgs) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Repo 'sync.ps1') @SyncArgs | Out-Host
    return $LASTEXITCODE
}

$LayersFile = Join-Path $Repo 'layers.json'

function Read-Layers {
    if (-not (Test-Path -LiteralPath $LayersFile)) { return }
    $cfg = Get-Content -LiteralPath $LayersFile -Raw | ConvertFrom-Json
    foreach ($l in @($cfg.layers)) { if ($l) { [pscustomobject]@{ name = [string]$l.name; path = [string]$l.path } } }
}

function Save-Layers($Layers) {
    $obj  = [pscustomobject]@{ layers = [object[]]@($Layers) }
    $json = $obj | ConvertTo-Json -Depth 5
    [IO.File]::WriteAllText($LayersFile, $json + "`r`n", $Utf8)
}

function Show-LayerContents([string]$Path) {
    $rules = @()
    foreach ($n in @('AGENTS.md', 'GUARDRAILS.md')) { if (Test-Path -LiteralPath (Join-Path $Path $n)) { $rules += $n } }
    $rd = Join-Path $Path 'rules'
    if (Test-Path -LiteralPath $rd) {
        $rules += @(Get-ChildItem -LiteralPath $rd -File | Where-Object { $_.Extension -in @('.md', '.mdc', '.txt') } | ForEach-Object { "rules\$($_.Name)" })
    }
    if (-not $rules.Count) {
        $rules = @(Get-ChildItem -LiteralPath $Path -File | Where-Object { $_.Extension -in @('.md', '.txt') -and $_.Name -ne 'README.md' } | ForEach-Object { $_.Name })
    }
    $skills = @()
    $sd = Join-Path $Path 'skills'
    if (Test-Path -LiteralPath $sd) {
        $skills = @(Get-ChildItem -LiteralPath $sd -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') } | ForEach-Object { $_.Name })
    }
    $other = @(Get-ChildItem -LiteralPath $Path -File -Recurse -Depth 1 -ErrorAction SilentlyContinue |
               Where-Object { $_.Extension -in @('.pdf', '.docx', '.doc', '.pptx', '.xlsx') } | ForEach-Object { $_.Name })
    if ($rules.Count)  { Write-Host ('  rules:  ' + ($rules -join ', ')) } else { Write-Host '  rules:  (none found)' }
    if ($skills.Count) { Write-Host ('  skills: ' + ($skills -join ', ')) }
    if ($other.Count) {
        Write-Warning ("These files can't be loaded as rules (not plain text): " + ($other -join ', ') + '. Convert the parts that matter to .md and put them in the folder.')
    }
}

function Invoke-Layer([string[]]$A) {
    $sub = 'list'
    if ($A -and $A.Count) { $sub = $A[0].ToLowerInvariant() }
    $layers = @(Read-Layers)

    if ($sub -eq 'list') {
        if (-not $layers.Count) { Write-Host 'No guardrail layers yet. Add one with: dextack layer add <folder> [name]'; return }
        Write-Host 'Guardrail layers (highest priority first):'
        $i = 1
        foreach ($l in $layers) {
            $p = [Environment]::ExpandEnvironmentVariables($l.path)
            $state = ''
            if (-not (Test-Path -LiteralPath $p -PathType Container)) { $state = '   <-- NOT FOUND, rules not active' }
            Write-Host ("  {0}. {1}  {2}{3}" -f $i, $l.name, $l.path, $state)
            if (-not $state) { Show-LayerContents $p }
            $i++
        }
        return
    }

    if ($sub -eq 'add') {
        if ($A.Count -lt 2) { throw 'Usage: dextack layer add <folder> [name]' }
        if (-not (Test-Path -LiteralPath $A[1] -PathType Container)) { throw "Folder not found: $($A[1])" }
        $full = (Resolve-Path -LiteralPath $A[1]).Path.TrimEnd('\')
        $name = Split-Path -Leaf $full
        if ($A.Count -ge 3) { $name = $A[2] }
        if (@($layers | Where-Object { $_.name -ieq $name }).Count) { throw "A layer called '$name' already exists. Remove it first, or give this one a different name." }
        if (@($layers | Where-Object { ([Environment]::ExpandEnvironmentVariables($_.path)).TrimEnd('\') -ieq $full }).Count) { throw 'That folder is already a guardrail layer.' }
        Write-Host "Adding guardrail layer '$name': $full"
        Show-LayerContents $full
        $layers += [pscustomobject]@{ name = $name; path = $full }
        Save-Layers $layers
        Write-Host ''
        exit (Invoke-Sync @())
    }

    if ($sub -eq 'remove') {
        if ($A.Count -lt 2) { throw 'Usage: dextack layer remove <name>' }
        $keep = @($layers | Where-Object { $_.name -ine $A[1] })
        if ($keep.Count -eq $layers.Count) { throw "No guardrail layer called '$($A[1])'. See: dextack layer list" }
        Save-Layers $keep
        Write-Host "Removed guardrail layer '$($A[1])'."
        Write-Host ''
        exit (Invoke-Sync @())
    }

    throw "Unknown command: dextack layer $sub. Use: add, list, remove."
}

switch ($Command.ToLowerInvariant()) {
    'init'  { Invoke-Init }
    'check' { Invoke-Check }
    'sync'  { exit (Invoke-Sync $Rest) }
    'layer' { Invoke-Layer $Rest }
    'layers' { Invoke-Layer @('list') }
    'where' { Write-Host $Repo }
    { $_ -in @('help', '-h', '--help', '/?') } { Show-Help }
    default { Write-Host "Unknown command '$Command'."; Show-Help; exit 1 }
}
