#!/usr/bin/env pwsh
# Setup implementation plan for a feature

[CmdletBinding()]
param(
    [switch]$Json,
    [switch]$Fresh,
    [switch]$Help
)

$ErrorActionPreference = 'Stop'

# Show help if requested
if ($Help) {
    Write-Output "Usage: ./setup-plan.ps1 [-Json] [-Fresh] [-Help]"
    Write-Output "  -Json     Output results in JSON format"
    Write-Output "  -Fresh    Start plan.md again from the template (the old plan is backed up first)"
    Write-Output "  -Help     Show this help message"
    exit 0
}

# Load common functions
. "$PSScriptRoot/common.ps1"

# Get all paths and variables from common functions
$paths = Get-FeaturePathsEnv

# Check if we're on a proper feature branch (only for git repos)
if (-not (Test-FeatureBranch -Branch $paths.CURRENT_BRANCH -HasGit $paths.HAS_GIT)) { 
    exit 1 
}

# Ensure the feature directory exists
New-Item -ItemType Directory -Path $paths.FEATURE_DIR -Force | Out-Null

# Never overwrite an existing plan: it holds decisions and answers recorded in earlier runs.
# A re-run updates it (PLAN_MODE=update). -Fresh backs it up, then starts again from the template.
# Status messages go to the information stream so -Json output stays valid JSON.
$template = Join-Path $paths.REPO_ROOT '.specify/templates/plan-template.md'
$planMode = 'new'
$planBackup = ''

$planExists = (Test-Path $paths.IMPL_PLAN -PathType Leaf) -and ((Get-Item $paths.IMPL_PLAN).Length -gt 0)
$sameAsTemplate = $false
if ($planExists -and (Test-Path $template)) {
    $sameAsTemplate = (Get-FileHash $template).Hash -eq (Get-FileHash $paths.IMPL_PLAN).Hash
}

if ($planExists -and -not $sameAsTemplate) {
    if ($Fresh) {
        $planBackup = "$($paths.IMPL_PLAN).$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
        Copy-Item $paths.IMPL_PLAN $planBackup
        $planMode = 'fresh'
        Write-Information "Backed up existing plan to $planBackup" -InformationAction Continue
    } else {
        $planMode = 'update'
        Write-Information "Keeping existing plan at $($paths.IMPL_PLAN) (update mode; pass -Fresh to start again)" -InformationAction Continue
    }
}

if ($planMode -ne 'update') {
    if (Test-Path $template) {
        Copy-Item $template $paths.IMPL_PLAN -Force
        Write-Information "Copied plan template to $($paths.IMPL_PLAN)" -InformationAction Continue
    } else {
        Write-Warning "Plan template not found at $template"
        # Create a basic plan file if template doesn't exist
        New-Item -ItemType File -Path $paths.IMPL_PLAN -Force | Out-Null
    }
}

# Output results
if ($Json) {
    $result = [PSCustomObject]@{
        FEATURE_SPEC = $paths.FEATURE_SPEC
        IMPL_PLAN = $paths.IMPL_PLAN
        SPECS_DIR = $paths.FEATURE_DIR
        BRANCH = $paths.CURRENT_BRANCH
        HAS_GIT = $paths.HAS_GIT
        CHARTER = $paths.CHARTER
        CONSTITUTION = $paths.CONSTITUTION
        PLAN_MODE = $planMode
        PLAN_BACKUP = $planBackup
    }
    $result | ConvertTo-Json -Compress
} else {
    Write-Output "FEATURE_SPEC: $($paths.FEATURE_SPEC)"
    Write-Output "IMPL_PLAN: $($paths.IMPL_PLAN)"
    Write-Output "SPECS_DIR: $($paths.FEATURE_DIR)"
    Write-Output "BRANCH: $($paths.CURRENT_BRANCH)"
    Write-Output "HAS_GIT: $($paths.HAS_GIT)"
    Write-Output "CHARTER: $($paths.CHARTER)"
    Write-Output "CONSTITUTION: $($paths.CONSTITUTION)"
    Write-Output "PLAN_MODE: $planMode"
    Write-Output "PLAN_BACKUP: $planBackup"
}
