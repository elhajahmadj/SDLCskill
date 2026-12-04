#Requires -Version 5.1
<#
.SYNOPSIS
    Installs the SDLC skill bundle into a Claude Code skills directory.

.DESCRIPTION
    Copies every skill in this bundle into either your user-level skills folder
    (~/.claude/skills, available to all projects) or a specific project's
    .claude/skills folder. Idempotent: re-running updates existing skills in place.

    The script works two ways:
      * Run from a clone/download — it copies from the ./skills folder next to it.
      * Run standalone (remote one-liner) — it downloads the repo zip from GitHub
        and installs from that.

.PARAMETER Scope
    'user'    -> installs to $HOME/.claude/skills  (all projects) [default]
    'project' -> installs to <ProjectPath>/.claude/skills

.PARAMETER ProjectPath
    Target project root for -Scope project. Defaults to the current directory.

.PARAMETER Skills
    Optional comma-separated list of skill names to install. Default: all.

.PARAMETER Force
    Overwrite existing skill folders without prompting (default behavior is to
    overwrite and report; this flag just suppresses the per-skill notice).

.EXAMPLE
    # From a clone, install everything for all projects:
    ./install.ps1

.EXAMPLE
    # Install into a single project:
    ./install.ps1 -Scope project -ProjectPath C:\src\my-app

.EXAMPLE
    # Install just the conductor + scaffolder:
    ./install.ps1 -Skills sdlc-skill,project-scaffold

.EXAMPLE
    # Remote one-liner (no clone needed):
    irm https://raw.githubusercontent.com/elhajahmadj/SDLCskill/main/install.ps1 | iex
#>
[CmdletBinding()]
param(
    [ValidateSet('user', 'project')]
    [string]$Scope = 'user',

    [string]$ProjectPath = (Get-Location).Path,

    [string[]]$Skills,

    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$repo = 'elhajahmadj/SDLCskill'
$branch = 'main'

function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "    $msg" -ForegroundColor Green }
function Write-Warn2($msg){ Write-Host "    $msg" -ForegroundColor Yellow }

# --- 1. Locate the source skills folder (local clone, else download) ----------
$sourceSkills = $null
$tempRoot = $null

$localSkills = Join-Path $PSScriptRoot 'skills'
if (Test-Path $localSkills) {
    $sourceSkills = $localSkills
    Write-Step "Using skills from this folder: $sourceSkills"
}
else {
    Write-Step "No local ./skills found - downloading $repo ($branch) from GitHub..."
    $tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("sdlcskill_" + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null
    $zip = Join-Path $tempRoot 'bundle.zip'
    $url = "https://github.com/$repo/archive/refs/heads/$branch.zip"
    try {
        Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
        Expand-Archive -Path $zip -DestinationPath $tempRoot -Force
    }
    catch {
        throw "Failed to download or extract the bundle from $url : $($_.Exception.Message)"
    }
    $extracted = Get-ChildItem -Path $tempRoot -Directory | Where-Object { $_.Name -like 'SDLCskill-*' } | Select-Object -First 1
    if (-not $extracted) { throw "Could not find the extracted bundle folder under $tempRoot." }
    $sourceSkills = Join-Path $extracted.FullName 'skills'
    if (-not (Test-Path $sourceSkills)) { throw "Downloaded bundle has no 'skills' folder." }
    Write-Ok "Downloaded to $sourceSkills"
}

# --- 2. Resolve the destination ----------------------------------------------
if ($Scope -eq 'user') {
    $dest = Join-Path $HOME '.claude/skills'
}
else {
    if (-not (Test-Path $ProjectPath)) { throw "ProjectPath '$ProjectPath' does not exist." }
    $dest = Join-Path (Resolve-Path $ProjectPath).Path '.claude/skills'
}
Write-Step "Installing to ($Scope scope): $dest"
if (-not (Test-Path $dest)) { New-Item -ItemType Directory -Path $dest -Force | Out-Null }

# --- 3. Pick the skills to install -------------------------------------------
$available = Get-ChildItem -Path $sourceSkills -Directory
if ($Skills) {
    $selected = $available | Where-Object { $Skills -contains $_.Name }
    $missing = $Skills | Where-Object { $_ -notin $available.Name }
    foreach ($m in $missing) { Write-Warn2 "Skipped '$m' - not found in the bundle." }
}
else {
    $selected = $available
}
if (-not $selected) { throw "No matching skills to install." }

# --- 4. Copy (overwrite existing, idempotent) --------------------------------
$installed = 0
foreach ($skill in $selected) {
    $target = Join-Path $dest $skill.Name
    $existed = Test-Path $target
    if ($existed) { Remove-Item -Path $target -Recurse -Force }
    Copy-Item -Path $skill.FullName -Destination $target -Recurse -Force
    $installed++
    if (-not $Force) {
        $verb = if ($existed) { 'updated' } else { 'installed' }
        Write-Ok "$verb  $($skill.Name)"
    }
}

# --- 4b. Install agents (if the bundle ships them, and no -Skills subset given) ---
$agentsInstalled = 0
$sourceAgents = Join-Path (Split-Path $sourceSkills -Parent) 'agents'
if ((Test-Path $sourceAgents) -and -not $Skills) {
    $agentDest = Join-Path (Split-Path $dest -Parent) 'agents'   # .claude/agents next to .claude/skills
    if (-not (Test-Path $agentDest)) { New-Item -ItemType Directory -Path $agentDest -Force | Out-Null }
    foreach ($agent in Get-ChildItem -Path $sourceAgents -File -Filter '*.md') {
        Copy-Item -Path $agent.FullName -Destination (Join-Path $agentDest $agent.Name) -Force
        $agentsInstalled++
        if (-not $Force) { Write-Ok "agent    $($agent.BaseName)" }
    }
    if ($agentsInstalled -gt 0) { Write-Step "Installed $agentsInstalled agent(s) to $agentDest" }
}

# --- 5. Cleanup + summary -----------------------------------------------------
if ($tempRoot -and (Test-Path $tempRoot)) { Remove-Item -Path $tempRoot -Recurse -Force -ErrorAction SilentlyContinue }

Write-Step "Done - $installed skill(s)$(if ($agentsInstalled) { " + $agentsInstalled agent(s)" }) installed to $dest"
Write-Host ""
Write-Host "Next: open a project in Claude Code and invoke the conductor, e.g." -ForegroundColor White
Write-Host "      'scaffold a new project'  (greenfield)" -ForegroundColor Gray
Write-Host "      'implement feature X'      (existing project)" -ForegroundColor Gray
Write-Host "The sdlc-skill conductor sequences the rest." -ForegroundColor White
