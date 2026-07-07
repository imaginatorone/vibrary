<#
  Vibrary - per-project skill picker (Windows / any PowerShell).
  Add a SMALL, curated set of skills/plugins to one project so the AI stays focused and
  avoids token overload. Generates a detailed AGENTS.md + .claude/CLAUDE.md for any AI tool.

  Run from inside your project folder, or pass -Path <projectDir>.

    project.ps1 search <query>          # search 1800+ skills by name/description
    project.ps1 add <skill> [skill...]  # copy skill(s) into this project + regen docs
    project.ps1 remove <skill> [...]    # remove skill(s) from this project + regen docs
    project.ps1 list                    # show this project's selected skills
    project.ps1 plugin add|remove <name># enable/disable a Claude plugin for this project
    project.ps1 edit <skill>            # print the editable path of a project skill
    project.ps1 doc                     # (re)generate AGENTS.md + .claude/CLAUDE.md
    project.ps1 init                    # scaffold .vibrary/, .claude/skills, .agents/skills
#>
[CmdletBinding()]
param(
  [Parameter(Position=0)][string]$Command = 'help',
  [Parameter(Position=1, ValueFromRemainingArguments=$true)][string[]]$Rest,
  [string]$Path = (Get-Location).Path
)
$ErrorActionPreference = 'Stop'
$SBRoot = Split-Path -Parent $PSScriptRoot
$Lib    = Join-Path $SBRoot 'skills'
$Index  = Join-Path $SBRoot 'manifests/index.tsv'
if (-not (Test-Path $Path)) { New-Item -ItemType Directory -Force -Path $Path | Out-Null }
$Proj   = (Resolve-Path $Path).Path
$SBDir  = Join-Path $Proj '.vibrary'
$Sel    = Join-Path $SBDir 'selected.txt'
$CDir   = Join-Path $Proj '.claude/skills'
$ADir   = Join-Path $Proj '.agents/skills'
$Settings = Join-Path $Proj '.claude/settings.json'

function Ensure-Init {
  New-Item -ItemType Directory -Force -Path $SBDir,$CDir,$ADir | Out-Null
  if (-not (Test-Path $Sel)) { '' | Set-Content $Sel }
}
function Get-Selected { if (Test-Path $Sel) { @(Get-Content $Sel | ForEach-Object { $_.Trim() } | Where-Object { $_ }) } else { @() } }
function Set-Selected($l) { $u = @($l | ForEach-Object { "$_".Trim() } | Where-Object { $_ } | Sort-Object -Unique); Set-Content -Path $Sel -Value $u }

$script:Descs = $null
function Load-Descs { if ($script:Descs) { return }; $script:Descs = @{}; if (Test-Path $Index) { foreach ($ln in (Get-Content $Index)) { $p = $ln -split "`t"; if ($p.Count -ge 1) { $script:Descs[$p[0]] = if ($p.Count -ge 3) { $p[2] } else { '' } } } } }
function Desc($n) { Load-Descs; if ($script:Descs.ContainsKey($n)) { $script:Descs[$n] } else { '' } }

function Cmd-Search($terms) {
  $t = @($terms) | Where-Object { $_ }
  if (-not $t) { Write-Host "usage: vibrary search <query>"; return }
  $hits = Get-Content $Index | Where-Object { $line = $_; -not (($t | ForEach-Object { $line -imatch [regex]::Escape($_) }) -contains $false) }
  if (-not $hits) { Write-Host "no matches for: $($t -join ' ')"; return }
  $hits | Select-Object -First 80 | ForEach-Object { $p = $_ -split "`t"; $d = if ($p.Count -ge 3) { $p[2] } else { '' }; "{0,-40} {1}" -f $p[0], $d.Substring(0,[Math]::Min(90,$d.Length)) }
  if ($hits.Count -gt 80) { Write-Host "... ($($hits.Count) total; refine query)" }
}

function Cmd-Add($names) {
  if (-not $names) { Write-Host "usage: vibrary add <skill> [skill...]"; return }
  Ensure-Init
  foreach ($n in $names) {
    $src = Join-Path $Lib $n
    if (-not (Test-Path $src)) { Write-Warning "no skill '$n' (try: vibrary search $n)"; continue }
    if (Test-Path (Join-Path $CDir $n)) { Remove-Item -Recurse -Force (Join-Path $CDir $n) }
    if (Test-Path (Join-Path $ADir $n)) { Remove-Item -Recurse -Force (Join-Path $ADir $n) }
    Copy-Item -Recurse -Force $src (Join-Path $CDir $n)
    Copy-Item -Recurse -Force $src (Join-Path $ADir $n)
    Add-Content -Path $Sel -Value $n; Write-Host "+ $n"
  }
  Set-Selected (Get-Selected); Cmd-Doc   # read back from disk, dedupe, rewrite
}

function Cmd-Remove($names) {
  if (-not $names) { Write-Host "usage: vibrary remove <skill> [skill...]"; return }
  Ensure-Init
  foreach ($n in $names) {
    Remove-Item -Recurse -Force (Join-Path $CDir $n) -ErrorAction SilentlyContinue
    Remove-Item -Recurse -Force (Join-Path $ADir $n) -ErrorAction SilentlyContinue
    Write-Host "- $n"
  }
  $keep = @(Get-Selected | Where-Object { $names -notcontains $_ })
  Set-Content -Path $Sel -Value $keep   # rewrite from disk state, proven-working pattern
  Cmd-Doc
}

function Cmd-List {
  $sel = @(Get-Selected)
  if (-not $sel) { Write-Host "no skills selected in this project. Add with: vibrary add <skill>"; return }
  Write-Host "Selected skills ($($sel.Count)):"
  foreach ($n in $sel) { $d = Desc $n; "  {0,-38} {1}" -f $n, $d.Substring(0,[Math]::Min(80,$d.Length)) }
}

function Cmd-Edit($names) {
  if (-not $names) { Write-Host "usage: vibrary edit <skill>"; return }
  foreach ($n in $names) { $p = Join-Path $CDir "$n/SKILL.md"; if (Test-Path $p) { Write-Host $p } else { Write-Warning "not in project: $n (add it first)" } }
}

function Cmd-Plugin($a) {
  if ($a.Count -lt 2) { Write-Host "usage: project plugin add|remove <plugin@marketplace>"; return }
  $op = $a[0]; $name = $a[1]
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Settings) | Out-Null
  $json = if (Test-Path $Settings) { Get-Content $Settings -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
  if (-not $json.PSObject.Properties.Name -contains 'enabledPlugins') { $json | Add-Member -NotePropertyName enabledPlugins -NotePropertyValue ([pscustomobject]@{}) -Force }
  $ep = $json.enabledPlugins
  if ($op -eq 'add')   { $ep | Add-Member -NotePropertyName $name -NotePropertyValue $true -Force; Write-Host "plugin enabled: $name" }
  elseif ($op -eq 'remove') { if ($ep.PSObject.Properties.Name -contains $name) { $ep.PSObject.Properties.Remove($name) }; Write-Host "plugin removed: $name" }
  else { Write-Host "unknown op '$op' (add|remove)"; return }
  ($json | ConvertTo-Json -Depth 10) | Set-Content $Settings
}

function Cmd-Doc {
  Ensure-Init
  $sel = @(Get-Selected); $name = Split-Path -Leaf $Proj
  $lines = @()
  $lines += "# $name - project skills (curated by Vibrary)"
  $lines += ""
  $lines += "**Use these skills proactively.** For any matching task, open the skill's SKILL.md"
  $lines += "and follow it instead of improvising. Only the skills below are installed here (to keep"
  $lines += "the AI focused and token-light); the full library lives in Vibrary."
  $lines += ""
  if ($sel) {
    $lines += "## Skills in this project"
    foreach ($n in $sel) { $d = Desc $n; $lines += "- **$n** - $d" ; $lines += "  - path: ``.agents/skills/$n/SKILL.md`` (Codex/Antigravity) - ``.claude/skills/$n/SKILL.md`` (Claude)" }
  } else { $lines += "_No skills selected yet. Add with: `vibrary add <skill>`._" }
  $lines += ""
  $lines += "## Defaults"
  $lines += "- Anti-slop UI (Taste), minimal diff (ponytail), terse prose (caveman)."
  $lines += "- Do it properly and beautifully - not the first templated output."
  $md = ($lines -join "`n") + "`n"
  Set-Content (Join-Path $Proj 'AGENTS.md') $md
  New-Item -ItemType Directory -Force -Path (Join-Path $Proj '.claude') | Out-Null
  Set-Content (Join-Path $Proj '.claude/CLAUDE.md') $md
  Write-Host "docs regenerated: AGENTS.md + .claude/CLAUDE.md ($($sel.Count) skills)"
}

function Cmd-Help { Get-Content $PSCommandPath | Select-String -Pattern '^\s*project\.ps1' | ForEach-Object { $_.Line.Trim() } }

switch ($Command.ToLower()) {
  'search' { Cmd-Search $Rest }
  'add'    { Cmd-Add $Rest }
  'remove' { Cmd-Remove $Rest }
  'rm'     { Cmd-Remove $Rest }
  'list'   { Cmd-List }
  'ls'     { Cmd-List }
  'edit'   { Cmd-Edit $Rest }
  'plugin' { Cmd-Plugin $Rest }
  'doc'    { Cmd-Doc }
  'gen'    { Cmd-Doc }
  'init'   { Ensure-Init; Cmd-Doc; Write-Host "initialized .vibrary in $Proj" }
  default  { Write-Host "Vibrary - project tool. Commands:"; Cmd-Help }
}
