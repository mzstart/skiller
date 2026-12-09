#Requires -Version 5.1
<#
.SYNOPSIS
  Installs Skiller skills on Windows by linking each skills\skiller* folder into the agent skill directories.

.DESCRIPTION
  Uses directory junctions, which need neither admin rights nor Developer Mode.
  Equivalent of install.sh for Windows.

.PARAMETER GeminiCli
  Also link skills into ~\.gemini\skills (Gemini CLI).

.PARAMETER Uninstall
  Remove skiller* links from the target directories (never touches real folders).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\install.ps1
#>
[CmdletBinding()]
param(
  [switch]$GeminiCli,
  [switch]$Uninstall
)

$ErrorActionPreference = 'Stop'

$RepoDir   = $PSScriptRoot
$SkillsDir = Join-Path $RepoDir 'skills'
$HomeDir   = $env:USERPROFILE

$Targets = @(
  (Join-Path $HomeDir '.agents\skills'),
  (Join-Path $HomeDir '.claude\skills'),
  (Join-Path $HomeDir '.gemini\config\skills')
)

$GeminiCliDir = Join-Path $HomeDir '.gemini\skills'
if ($GeminiCli -or (Test-Path -LiteralPath $GeminiCliDir -PathType Container)) {
  $Targets += $GeminiCliDir
}

function Test-IsLink([string]$Path) {
  $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
  return $null -ne $item -and [bool]($item.Attributes -band [IO.FileAttributes]::ReparsePoint)
}

function Remove-Link([string]$Path) {
  # Non-recursive delete: removes the junction/symlink itself, never the target's contents.
  [IO.Directory]::Delete($Path, $false)
}

$Skills = Get-ChildItem -LiteralPath $SkillsDir -Directory -Filter 'skiller*'

foreach ($target in $Targets) {
  if ($Uninstall) {
    if (Test-Path -LiteralPath $target -PathType Container) {
      foreach ($skill in $Skills) {
        $dest = Join-Path $target $skill.Name
        if (Test-IsLink $dest) {
          Remove-Link $dest
          Write-Host "Removed link: $dest"
        }
      }
    }
    continue
  }

  New-Item -ItemType Directory -Path $target -Force | Out-Null

  foreach ($skill in $Skills) {
    $dest = Join-Path $target $skill.Name
    if (Test-IsLink $dest) {
      Remove-Link $dest
    } elseif (Test-Path -LiteralPath $dest) {
      Write-Warning "Skipping $dest (exists and is not a link)"
      continue
    }
    New-Item -ItemType Junction -Path $dest -Target $skill.FullName | Out-Null
    Write-Host "Linked: $dest -> $($skill.FullName)"
  }
}

Write-Host 'Done.'
