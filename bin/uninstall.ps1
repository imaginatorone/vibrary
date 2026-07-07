<#
  Vibrary - uninstaller (Windows / any PowerShell).
  Removes ONLY skills Vibrary manages (names present in skills/) - never your own custom skills.

  Examples:
    .\uninstall.ps1 -Tool claude              # remove Vibrary skills + CLAUDE.md for Claude
    .\uninstall.ps1 -Skill threejs-shaders    # remove one skill from every tool
    .\uninstall.ps1 -All                       # remove everything Vibrary installed, all tools
    .\uninstall.ps1 -All -KeepInstructions     # keep the *.md instruction files
#>
[CmdletBinding()]
param(
  [ValidateSet('all','claude','codex','antigravity','local')]
  [string[]]$Tool = @(),
  [string]$Skill = '',
  [switch]$All,
  [switch]$KeepInstructions
)
$ErrorActionPreference = 'Stop'
$Root   = Split-Path -Parent $PSScriptRoot
$Skills = Join-Path $Root 'skills'
$H      = $HOME
if (-not $All -and $Tool.Count -eq 0 -and -not $Skill) {
  Write-Host "Nothing selected. Use -Tool, -Skill, or -All. (-h for help)" ; exit 1
}
$managed = @{}; if (Test-Path $Skills) { (Get-ChildItem $Skills -Directory).Name | ForEach-Object { $managed[$_] = $true } }

$toolDirs = @{
  claude      = @("$H/.claude/skills")
  codex       = @("$H/.codex/skills")
  antigravity = @("$H/.agents/skills", "$H/.gemini/antigravity-cli/skills")
  local       = @("$H/.vibrary/skills")
}
$instrFiles = @{
  claude      = @("$H/.claude/CLAUDE.md")
  codex       = @("$H/.codex/AGENTS.md")
  antigravity = @("$H/.gemini/AGENTS.md", "$H/.gemini/GEMINI.md")
  local       = @("$H/.vibrary/AGENTS.md")
}

function Remove-ManagedSkills([string[]]$dirs) {
  $n = 0
  foreach ($d in $dirs) {
    if (-not (Test-Path $d)) { continue }
    foreach ($s in (Get-ChildItem $d -Directory)) {
      if ($managed.ContainsKey($s.Name)) { Remove-Item -Recurse -Force $s.FullName; $n++ }
    }
  }
  return $n
}

# single-skill removal across all tools
if ($Skill) {
  $n = 0
  foreach ($t in @('claude','codex','antigravity','local')) {
    foreach ($d in $toolDirs[$t]) {
      $p = Join-Path $d $Skill
      if (Test-Path $p) { Remove-Item -Recurse -Force $p; $n++ }
    }
  }
  Write-Host "Removed skill '$Skill' from $n location(s)."
  exit 0
}

$tools = if ($All) { @('claude','codex','antigravity','local') } elseif ($Tool -contains 'all') { @('claude','codex','antigravity','local') } else { $Tool }

foreach ($t in $tools) {
  $n = Remove-ManagedSkills $toolDirs[$t]
  Write-Host "  [$t] removed $n Vibrary skills"
  if (-not $KeepInstructions) {
    foreach ($f in $instrFiles[$t]) { if (Test-Path $f) { Remove-Item -Force $f; Write-Host "        removed $(Split-Path -Leaf $f)" } }
  }
}
Write-Host "Uninstall done. Your own (non-Vibrary) skills were left untouched."
