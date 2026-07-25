[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$repositoryRoot = Split-Path -Parent $PSScriptRoot

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    throw "Claude Code was not found in PATH."
}

& claude plugin marketplace add $repositoryRoot --scope user
if ($LASTEXITCODE -ne 0) {
    throw "Could not add the local Claude Code marketplace."
}

& claude plugin install windows-agent-notifier@agent-notifier-local --scope user
if ($LASTEXITCODE -ne 0) {
    throw "Could not install the Claude Code plugin."
}

Write-Host "Claude Code plugin installed for the current user."
Write-Host "Run /reload-plugins in an existing session, or start a new session."
