[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$repositoryRoot = Split-Path -Parent $PSScriptRoot

if (-not (Get-Command codex -ErrorAction SilentlyContinue)) {
    throw "Codex CLI was not found in PATH."
}

& codex plugin marketplace add $repositoryRoot
if ($LASTEXITCODE -ne 0) {
    throw "Could not add the local Codex marketplace."
}

& codex plugin add windows-agent-notifier@personal
if ($LASTEXITCODE -ne 0) {
    throw "Could not install the Codex plugin."
}

Write-Host "Codex plugin installed for the current user."
Write-Host "Review and trust its hooks, then start a new task."
