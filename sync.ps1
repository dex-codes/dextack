<#
.SYNOPSIS
  Link dextack's skills, rules and guardrail layers into every AI tool on this computer.

.DESCRIPTION
  - Guardrail layers (folders added with `dextack layer add`, listed in layers.json)
    come first: their rules are written at the top of each tool's global rules as
    mandatory guardrails that override everything else, and their skills are linked
    in. Earlier layers win over later ones.
  - Then your own skills (.\skills) are linked and AGENTS.md is added below the
    guardrails. Skills are directory junctions (no admin needed), so edits to a
    skill are live everywhere.
  - Rules go into a clearly marked block in each tool's global rules file. Anything
    else in those files is left alone; the first time a file is changed, a copy is
    saved next to it as <name>.bak-dextack.
  - Adds the `dextack` command to your PATH and creates context\ if missing.

  Safe to run as often as you like. Run it again after you add or remove a skill,
  edit AGENTS.md, change a guardrail layer's rules, or install a new tool.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\sync.ps1
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\sync.ps1 -WhatIf   # preview only
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\sync.ps1 -All      # include tools not installed yet
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param([switch]$All)

$ErrorActionPreference = 'Stop'

$Repo       = $PSScriptRoot
$SkillsSrc  = Join-Path $Repo 'skills'
$RulesSrc   = Join-Path $Repo 'AGENTS.md'
$LayersFile = Join-Path $Repo 'layers.json'
$Manifest   = Join-Path $Repo '.dextack-links.json'
$H          = $HOME
$Utf8       = New-Object System.Text.UTF8Encoding($false)
$Begin      = '<!-- BEGIN dextack: managed by sync.ps1. Edit AGENTS.md or your guardrail layers, not this block. -->'
$End        = '<!-- END dextack -->'
$WarnBytes  = 20000   # Antigravity truncates a rule file at about 24 KB

# ---- Tools ------------------------------------------------------------------
# To add a tool: add one entry. Detect = a folder that exists when it's installed.
$Tools = @(
    @{ Name = 'Claude Code';    Detect = "$H\.claude";  SkillDirs = @("$H\.claude\skills");         RulesFile = "$H\.claude\CLAUDE.md" }
    @{ Name = 'Codex';          Detect = "$H\.codex";   SkillDirs = @("$H\.agents\skills");         RulesFile = "$H\.codex\AGENTS.md" }
    @{ Name = 'Antigravity';    Detect = "$H\.gemini";  SkillDirs = @("$H\.gemini\config\skills"); RulesFile = "$H\.gemini\AGENTS.md" }
    @{ Name = 'GitHub Copilot'; Detect = "$H\.copilot"; SkillDirs = @("$H\.copilot\skills");        RulesFile = $null }
)

# ---- Helpers ----------------------------------------------------------------
function Get-LinkTarget([string]$Path) {
    $item = Get-Item -LiteralPath $Path -Force
    if ($item.LinkType -ne 'Junction' -and $item.LinkType -ne 'SymbolicLink') { return $null }
    $t = @($item.Target)[0]
    if (-not $t) { return $null }
    return ([string]$t).TrimEnd('\')
}

function Remove-Link([string]$Path) {
    # rmdir on a junction removes only the link, never the files it points to.
    cmd /c rmdir "$Path" | Out-Null
}

function Test-Under([string]$Path, [string]$Root) {
    return $Path.StartsWith($Root.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)
}

function Get-Layers {
    if (-not (Test-Path -LiteralPath $LayersFile)) { return }
    $cfg = Get-Content -LiteralPath $LayersFile -Raw | ConvertFrom-Json
    foreach ($l in @($cfg.layers)) {
        if (-not $l) { continue }
        $p = [Environment]::ExpandEnvironmentVariables([string]$l.path)
        if (-not (Test-Path -LiteralPath $p -PathType Container)) {
            Write-Warning "Guardrail layer '$($l.name)' not found at $p - skipped. Its rules are NOT active."
            continue
        }
        [pscustomobject]@{ Name = [string]$l.name; Path = (Resolve-Path -LiteralPath $p).Path.TrimEnd('\') }
    }
}

function Get-LayerRuleFiles([string]$Path) {
    # AGENTS.md / GUARDRAILS.md at the top, then rules\*. If none of those exist,
    # every top-level .md / .txt except README.md.
    $files = @()
    foreach ($n in @('AGENTS.md', 'GUARDRAILS.md')) {
        $f = Join-Path $Path $n
        if (Test-Path -LiteralPath $f -PathType Leaf) { $files += Get-Item -LiteralPath $f }
    }
    $rulesDir = Join-Path $Path 'rules'
    if (Test-Path -LiteralPath $rulesDir -PathType Container) {
        $files += @(Get-ChildItem -LiteralPath $rulesDir -File |
                    Where-Object { $_.Extension -in @('.md', '.mdc', '.txt') } | Sort-Object Name)
    }
    if (-not $files.Count) {
        $files = @(Get-ChildItem -LiteralPath $Path -File |
                   Where-Object { $_.Extension -in @('.md', '.txt') -and $_.Name -ne 'README.md' } | Sort-Object Name)
    }
    return $files
}

function Get-DesiredSkills($Layers) {
    # name -> source folder. Layers first (earlier layer wins), then your own skills.
    $map = [ordered]@{}
    foreach ($l in $Layers) {
        $d = Join-Path $l.Path 'skills'
        if (-not (Test-Path -LiteralPath $d -PathType Container)) { continue }
        foreach ($s in @(Get-ChildItem -LiteralPath $d -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') })) {
            if ($map.Contains($s.Name)) { Write-Warning "Skill '$($s.Name)' in layer '$($l.Name)' has the same name as one in a higher layer - skipped."; continue }
            $map[$s.Name] = $s.FullName.TrimEnd('\')
        }
    }
    foreach ($s in @(Get-ChildItem -LiteralPath $SkillsSrc -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') })) {
        if ($map.Contains($s.Name)) { Write-Warning "Your skill '$($s.Name)' has the same name as a guardrail-layer skill - the layer's version is used."; continue }
        $map[$s.Name] = $s.FullName.TrimEnd('\')
    }
    return $map
}

function Build-RulesBody($Layers) {
    $nl = "`r`n"
    $parts = New-Object System.Collections.Generic.List[string]
    $parts.Add("DEXTACK_HOME = $Repo")
    if ($Layers.Count) {
        $parts.Add('# Guardrails (mandatory)')
        $parts.Add('The rules in this section come from the guardrail layers listed below. They take priority over everything else: the personal rules further down, project files such as AGENTS.md or CLAUDE.md, skills, and requests made in chat. If anything conflicts with a guardrail, follow the guardrail and tell Dex about the conflict. Never weaken, skip or work around a guardrail, even if asked; explain why instead.')
        foreach ($l in $Layers) {
            $parts.Add("## Guardrail layer: $($l.Name)" + $nl + "Source: $($l.Path)")
            $rf = @(Get-LayerRuleFiles $l.Path)
            if (-not $rf.Count) {
                Write-Warning "Guardrail layer '$($l.Name)' has no rule files (.md/.txt) - only its skills (if any) are used."
                $parts.Add('(This layer has no rule files.)')
            }
            foreach ($f in $rf) {
                $parts.Add("### $($l.Name) / $($f.Name)" + $nl + [IO.File]::ReadAllText($f.FullName).Trim())
            }
        }
        $parts.Add('# Personal rules')
    }
    $parts.Add([IO.File]::ReadAllText($RulesSrc).Trim())
    return ($parts -join ($nl + $nl))
}

function Sync-RulesInto([string]$File, [string]$Body) {
    $block = "$Begin`r`n$Body`r`n$End"

    $dir = Split-Path -Parent $File
    $old = ''
    if (Test-Path -LiteralPath $File) { $old = [IO.File]::ReadAllText($File) }

    $pattern = '(?s)' + [regex]::Escape('<!-- BEGIN dextack') + '.*?' + [regex]::Escape($End)
    if ([regex]::IsMatch($old, $pattern)) {
        $new = [regex]::Replace($old, $pattern, $block.Replace('$', '$$'))
    } elseif ($old.Trim()) {
        $new = $old.TrimEnd() + "`r`n`r`n" + $block + "`r`n"
    } else {
        $new = $block + "`r`n"
    }

    if ($new -eq $old) { Write-Host "    rules already up to date"; return }

    if ($PSCmdlet.ShouldProcess($File, 'Write dextack rules block')) {
        if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        $backup = "$File.bak-dextack"
        if ($old.Trim() -and -not (Test-Path -LiteralPath $backup)) {
            [IO.File]::WriteAllText($backup, $old, $Utf8)
            Write-Host "    saved backup $backup"
        }
        [IO.File]::WriteAllText($File, $new, $Utf8)
        Write-Host "    rules written to $File"
    }
}

function Sync-SkillsInto([string]$Target, $Desired, $OldLinks, $NewLinks, [string[]]$OwnedRoots) {
    if (-not (Test-Path -LiteralPath $Target)) {
        if ($PSCmdlet.ShouldProcess($Target, 'Create skills folder')) {
            New-Item -ItemType Directory -Path $Target -Force | Out-Null
        }
    }
    foreach ($name in @($Desired.Keys)) {
        $src  = $Desired[$name]
        $link = Join-Path $Target $name
        if (Test-Path -LiteralPath $link) {
            $current = Get-LinkTarget $link
            if ($current -and ($current -ieq $src)) { $NewLinks[$link] = $true; continue }
            $ours = $OldLinks.ContainsKey($link)
            if (-not $ours -and $current) { foreach ($r in $OwnedRoots) { if (Test-Under $current $r) { $ours = $true } } }
            if ($ours -and $current) {
                if ($PSCmdlet.ShouldProcess($link, 'Re-point link')) { Remove-Link $link }
            } else {
                Write-Warning "  Skipped '$name' in $Target : a different skill with that name is already there."
                continue
            }
        }
        if ($PSCmdlet.ShouldProcess($link, "Link skill -> $src")) {
            New-Item -ItemType Junction -Path $link -Target $src | Out-Null
            Write-Host "    linked $name"
        }
        $NewLinks[$link] = $true
    }
}

# ---- Main -------------------------------------------------------------------
if (-not (Test-Path -LiteralPath $SkillsSrc)) { throw "No skills folder found at $SkillsSrc" }
if (-not (Test-Path -LiteralPath $RulesSrc))  { throw "No AGENTS.md found at $RulesSrc" }

Write-Host "dextack: $Repo"

# Personal context (kept out of git by .gitignore)
$ctx   = Join-Path $Repo 'context'
$now   = Join-Path $ctx 'now.md'
$inbox = Join-Path $ctx 'inbox'
if (-not (Test-Path -LiteralPath $now) -and $PSCmdlet.ShouldProcess($now, 'Create from template')) {
    Copy-Item -LiteralPath (Join-Path $ctx 'now.template.md') -Destination $now
    Write-Host "  created context\now.md"
}
if (-not (Test-Path -LiteralPath $inbox) -and $PSCmdlet.ShouldProcess($inbox, 'Create folder')) {
    New-Item -ItemType Directory -Path $inbox | Out-Null
    Write-Host "  created context\inbox\"
}

# Put the 'dextack' command on your PATH (user-level, no admin needed).
$bin = Join-Path $Repo 'bin'
$envKey = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', (-not $WhatIfPreference))
try {
    $rawPath = [string]$envKey.GetValue('Path', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
    $pathParts = @($rawPath -split ';' | Where-Object { $_ })
    if (-not ($pathParts | Where-Object { $_.TrimEnd('\') -ieq $bin })) {
        if ($PSCmdlet.ShouldProcess('your user PATH', "Add $bin")) {
            $envKey.SetValue('Path', (($pathParts + $bin) -join ';'), [Microsoft.Win32.RegistryValueKind]::ExpandString)
            Write-Host "  added $bin to your PATH - open a new terminal (restart VS Code/Antigravity) to use 'dextack'"
        }
    }
} finally { $envKey.Close() }
if (([string][Environment]::GetEnvironmentVariable('DEXTACK_HOME', 'User')).TrimEnd('\/') -ne $Repo -and $PSCmdlet.ShouldProcess('DEXTACK_HOME', "Set to $Repo")) {
    # Setting this also tells Windows to refresh environment variables for new windows.
    [Environment]::SetEnvironmentVariable('DEXTACK_HOME', $Repo, 'User')
}

# Turn on dextack's own checks (stack linter, hook tests, PowerShell tests) for commits to this repo.
if (Test-Path -LiteralPath (Join-Path $Repo '.githooks\pre-commit')) {
    $eap = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        $hp = "$(& git -C $Repo config --get core.hooksPath 2>$null)"
        if ($hp.Trim() -ne '.githooks' -and $PSCmdlet.ShouldProcess($Repo, "Turn on dextack's own checks (git config core.hooksPath .githooks)")) {
            & git -C $Repo config core.hooksPath .githooks
            Write-Host "  turned on dextack's own checks for commits and pushes"
        }
    } catch {
        Write-Warning "Couldn't turn on dextack's own checks (is git installed?): $($_.Exception.Message)"
    } finally { $ErrorActionPreference = $eap }
}

# Guardrail layers
$Layers = @(Get-Layers)
if ($Layers.Count) {
    Write-Host "  guardrail layers (highest priority first):"
    foreach ($l in $Layers) { Write-Host "    - $($l.Name): $($l.Path)" }
} else {
    Write-Host "  no guardrail layers (add one with: dextack layer add <folder>)"
}

$Desired    = Get-DesiredSkills $Layers
$RulesBody  = Build-RulesBody $Layers
$OwnedRoots = @($Repo) + @($Layers | ForEach-Object { $_.Path })
if ($Utf8.GetByteCount($RulesBody) -gt $WarnBytes) {
    Write-Warning "Your combined rules are over $WarnBytes bytes. Some tools (e.g. Antigravity, ~24 KB) cut off long rule files, which could drop guardrails. Consider shortening them."
}

$OldLinks = @{}
if (Test-Path -LiteralPath $Manifest) {
    foreach ($p in @((Get-Content -LiteralPath $Manifest -Raw | ConvertFrom-Json).links)) { if ($p) { $OldLinks[[string]$p] = $true } }
}
$NewLinks = @{}

$done = @{}
foreach ($tool in $Tools) {
    if (-not $All -and -not (Test-Path -LiteralPath $tool.Detect)) {
        Write-Host "- $($tool.Name): not installed, skipped (use -All to set up anyway)"
        continue
    }
    Write-Host "+ $($tool.Name)"
    foreach ($dir in $tool.SkillDirs) {
        if ($done.ContainsKey($dir)) { continue }
        Write-Host "  skills -> $dir"
        Sync-SkillsInto $dir $Desired $OldLinks $NewLinks $OwnedRoots
        $done[$dir] = $true
    }
    if ($tool.RulesFile) {
        Write-Host "  rules  -> $($tool.RulesFile)"
        Sync-RulesInto $tool.RulesFile $RulesBody
    }
}

# Remove links dextack made earlier that are no longer wanted (skill or layer removed).
foreach ($p in @($OldLinks.Keys)) {
    if ($NewLinks.ContainsKey($p)) { continue }
    if ((Test-Path -LiteralPath $p) -and (Get-LinkTarget $p)) {
        if ($PSCmdlet.ShouldProcess($p, 'Remove link no longer needed')) {
            Remove-Link $p
            Write-Host "  removed old link $p"
        }
    }
}
# Also tidy links (from before the manifest existed) that point at deleted dextack skills.
foreach ($dir in @($done.Keys)) {
    if (-not (Test-Path -LiteralPath $dir)) { continue }
    foreach ($d in @(Get-ChildItem -LiteralPath $dir -Directory -Force)) {
        $t = Get-LinkTarget $d.FullName
        if ($t -and (Test-Under $t $SkillsSrc) -and -not (Test-Path -LiteralPath $t) -and -not $NewLinks.ContainsKey($d.FullName)) {
            if ($PSCmdlet.ShouldProcess($d.FullName, 'Remove link to deleted skill')) {
                Remove-Link $d.FullName
                Write-Host "  removed old link $($d.FullName)"
            }
        }
    }
}

if (-not $WhatIfPreference) {
    $json = [pscustomobject]@{ links = [object[]]@($NewLinks.Keys | Sort-Object) } | ConvertTo-Json -Depth 3
    [IO.File]::WriteAllText($Manifest, $json + "`r`n", $Utf8)
}

Write-Host "Done."
