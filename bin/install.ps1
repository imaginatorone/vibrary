<#
  Vibrary - installer (Windows / any PowerShell 5.1+ or pwsh on macOS/Linux).
  Copies skills + writes global "skills-first" instruction files for AI coding tools.
  Works on a bare OS (no AI tool installed): targets the standard home paths so a tool
  finds them once installed. Pure file ops - no Node/git required.

  Examples:
    .\install.ps1                                  # all tools, full library
    .\install.ps1 -Tool claude,codex               # only those tools
    .\install.ps1 -Tool local                       # generic local/custom AI target
    .\install.ps1 -Categories threejs,telegram     # only those categories
#>
[CmdletBinding()]
param(
  [ValidateSet('all','claude','codex','antigravity','local')]
  [string[]]$Tool = @('all'),
  [string]$Categories = 'all',
  [switch]$Force
)
$ErrorActionPreference = 'Stop'
$Root   = Split-Path -Parent $PSScriptRoot
$Skills = Join-Path $Root 'skills'
$Manif  = Join-Path $Root 'manifests'
$Instr  = Join-Path $Root 'instructions'
$Bdir   = Join-Path $Root 'backups'
$H      = $HOME

if (-not (Test-Path $Skills)) { throw "skills/ not found next to bin/ - run this from inside Vibrary folder." }

function Resolve-Tools([string[]]$t) { if ($t -contains 'all') { @('claude','codex','antigravity','local') } else { $t } }

function Get-SelectedSkills([string]$cats) {
  if ($cats -eq 'all') { return (Get-ChildItem $Skills -Directory).Name }
  $names = @()
  foreach ($c in ($cats -split ',')) {
    $c = $c.Trim(); if (-not $c) { continue }
    $mf = Join-Path $Manif "$c.txt"
    if (Test-Path $mf) { $names += (Get-Content $mf | Where-Object { $_ -match '\S' } | ForEach-Object { $_.Trim() }) }
    else { Write-Warning "no manifest '$c' (see manifests/)" }
  }
  $names | Select-Object -Unique
}

function Backup-File([string]$f) {
  if (Test-Path $f) {
    New-Item -ItemType Directory -Force -Path $Bdir | Out-Null
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    Copy-Item $f (Join-Path $Bdir ((Split-Path -Leaf $f) + ".$stamp.bak")) -Force
  }
}

function Install-Skills([string]$destDir, [string[]]$names) {
  New-Item -ItemType Directory -Force -Path $destDir | Out-Null
  $i = 0
  foreach ($n in $names) {
    $src = Join-Path $Skills $n
    if (Test-Path $src) {
      $dst = Join-Path $destDir $n
      if (Test-Path $dst) { Remove-Item -Recurse -Force $dst }
      Copy-Item -Recurse -Force $src $dst
      $i++
    }
  }
  return $i
}

function Write-Instruction([string]$srcName, [string]$destPath) {
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $destPath) | Out-Null
  Backup-File $destPath
  Copy-Item (Join-Path $Instr $srcName) $destPath -Force
}

$tools = Resolve-Tools $Tool
$names = Get-SelectedSkills $Categories
Write-Host "== Vibrary - install ==" -ForegroundColor Cyan
Write-Host "tools: $($tools -join ', ')  |  categories: $Categories  |  skills: $($names.Count)"

foreach ($t in $tools) {
  switch ($t) {
    'claude' {
      $c = Install-Skills (Join-Path $H '.claude/skills') $names
      Write-Instruction 'claude-CLAUDE.md' (Join-Path $H '.claude/CLAUDE.md')
      Write-Host ("  [claude]      {0} skills -> ~/.claude/skills  + CLAUDE.md" -f $c) -ForegroundColor Green
    }
    'codex' {
      $c = Install-Skills (Join-Path $H '.codex/skills') $names
      Write-Instruction 'codex-AGENTS.md' (Join-Path $H '.codex/AGENTS.md')
      Write-Host ("  [codex]       {0} skills -> ~/.codex/skills  + AGENTS.md" -f $c) -ForegroundColor Green
    }
    'antigravity' {
      $c1 = Install-Skills (Join-Path $H '.agents/skills') $names
      $c2 = Install-Skills (Join-Path $H '.gemini/antigravity-cli/skills') $names
      Write-Instruction 'gemini-AGENTS.md' (Join-Path $H '.gemini/AGENTS.md')
      Write-Instruction 'gemini-GEMINI.md' (Join-Path $H '.gemini/GEMINI.md')
      Write-Host ("  [antigravity] {0} skills -> ~/.agents/skills ; {1} -> agy CLI  + GEMINI.md/AGENTS.md" -f $c1, $c2) -ForegroundColor Green
    }
    'local' {
      $c = Install-Skills (Join-Path $H '.vibrary/skills') $names
      Write-Instruction 'local-AGENTS.md' (Join-Path $H '.vibrary/AGENTS.md')
      Write-Host ("  [local]       {0} skills -> ~/.vibrary/skills  + AGENTS.md" -f $c) -ForegroundColor Green
    }
  }
}
Write-Host "Done. Restart your AI tools to pick up new skills + instructions." -ForegroundColor Cyan
