[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("default", "beep", "alarm", "silent")]
    [string]$Sound
)

if ($env:OS -ne "Windows_NT") {
    exit 0
}

[System.Environment]::SetEnvironmentVariable("AGENT_NOTIFY_SOUND", $Sound, "User")
Write-Output "Agent notification sound set to '$Sound'."
