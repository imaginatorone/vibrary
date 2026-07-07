<#
  Vibrary - repair / doctor (Windows / any PowerShell).
  Re-copies every skill (heals missing/corrupt files) and rewrites the instruction files,
  then prints a health report. Non-destructive to your own custom skills.

    .\repair.ps1                 # heal all tools from the library, then verify
    .\repair.ps1 -Tool codex     # heal one tool
    .\repair.ps1 -VerifyOnly     # just report, change nothing
#>
[CmdletBinding()]
param(
  [ValidateSet('all','claude','codex','antigravity','local')]
  [string[]]$Tool = @('all'),
  [switch]$VerifyOnly
)
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$H    = $HOME

if (-not $VerifyOnly) {
  & (Join-Path $PSScriptRoot 'install.ps1') -Tool $Tool -Categories 'all' -Force
  Write-Host ""
}

Write-Host "== Doctor report ==" -ForegroundColor Cyan
$checks = @(
  @{ n='claude skills';        p="$H/.claude/skills";                    dir=$true },
  @{ n='claude CLAUDE.md';     p="$H/.claude/CLAUDE.md";                 dir=$false },
  @{ n='codex skills';         p="$H/.codex/skills";                     dir=$true },
  @{ n='codex AGENTS.md';      p="$H/.codex/AGENTS.md";                  dir=$false },
  @{ n='antigravity .agents';  p="$H/.agents/skills";                    dir=$true },
  @{ n='agy CLI skills';       p="$H/.gemini/antigravity-cli/skills";    dir=$true },
  @{ n='gemini AGENTS.md';     p="$H/.gemini/AGENTS.md";                 dir=$false },
  @{ n='gemini GEMINI.md';     p="$H/.gemini/GEMINI.md";                 dir=$false },
  @{ n='local skills';         p="$H/.vibrary/skills";                   dir=$true },
  @{ n='local AGENTS.md';      p="$H/.vibrary/AGENTS.md";                dir=$false }
)
foreach ($c in $checks) {
  if (Test-Path $c.p) {
    if ($c.dir) { $cnt = (Get-ChildItem $c.p -Directory -ErrorAction SilentlyContinue | Measure-Object).Count; Write-Host ("  OK  {0,-22} {1} skills" -f $c.n, $cnt) -ForegroundColor Green }
    else        { Write-Host ("  OK  {0,-22} present" -f $c.n) -ForegroundColor Green }
  } else {
    Write-Host ("  --  {0,-22} missing" -f $c.n) -ForegroundColor DarkYellow
  }
}
$libCount = (Get-ChildItem (Join-Path $Root 'skills') -Directory | Measure-Object).Count
Write-Host "  library: $libCount skills available in Vibrary" -ForegroundColor Cyan
