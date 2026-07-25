[CmdletBinding()]
param(
    [string]$Title = "Agent needs attention",
    [string]$Message = "A coding agent is waiting for you.",
    [ValidateSet("default", "beep", "alarm", "none")]
    [string]$Sound = "default",
    [ValidateRange(1, 10)]
    [int]$Repeat = 1,
    [switch]$Popup
)

if ($env:OS -ne "Windows_NT") {
    exit 0
}

if ($env:AGENT_NOTIFY_DISABLED -eq "1") {
    exit 0
}

$hookInput = $null
try {
    if ([Console]::IsInputRedirected) {
        $stdinText = [Console]::In.ReadToEnd()
        if ($stdinText) {
            $hookInput = $stdinText | ConvertFrom-Json
        }
    }
} catch {}

if ($hookInput -and $hookInput.hook_event_name -eq "Stop" -and $hookInput.transcript_path -and (Test-Path $hookInput.transcript_path)) {
    try {
        $lines = Get-Content -Path $hookInput.transcript_path -Tail 6
        for ($i = $lines.Count - 1; $i -ge 0; $i--) {
            $entry = $null
            try { $entry = $lines[$i] | ConvertFrom-Json } catch { continue }
            if ($entry.type -ne "assistant") { continue }
            $askQuestion = $entry.message.content | Where-Object { $_.type -eq "tool_use" -and $_.name -eq "AskUserQuestion" }
            if ($askQuestion) {
                # PreToolUse already played the fanfare for this pending question.
                exit 0
            }
            break
        }
    } catch {}
}

$selectedSound = if ($env:AGENT_NOTIFY_SOUND) {
    $env:AGENT_NOTIFY_SOUND.ToLowerInvariant()
} else {
    $Sound
}

$selectedRepeat = $Repeat
if ($env:AGENT_NOTIFY_REPEAT -match '^\d+$') {
    $selectedRepeat = [Math]::Max(1, [Math]::Min(10, [int]$env:AGENT_NOTIFY_REPEAT))
}

function Play-MarchFanfare {
    # A short original brass-like march pattern synthesized with square-wave tones.
    $notes = @(
        @{ Frequency = 196; Duration = 260 },
        @{ Frequency = 196; Duration = 260 },
        @{ Frequency = 196; Duration = 260 },
        @{ Frequency = 156; Duration = 190 },
        @{ Frequency = 233; Duration = 70 },
        @{ Frequency = 196; Duration = 300 },
        @{ Frequency = 156; Duration = 190 },
        @{ Frequency = 233; Duration = 70 },
        @{ Frequency = 196; Duration = 420 }
    )

    foreach ($note in $notes) {
        [Console]::Beep($note.Frequency, $note.Duration)
        Start-Sleep -Milliseconds 35
    }
}

for ($index = 0; $index -lt $selectedRepeat; $index++) {
    switch ($selectedSound) {
        "alarm" {
            [System.Media.SystemSounds]::Exclamation.Play()
            Start-Sleep -Milliseconds 180
            [System.Media.SystemSounds]::Asterisk.Play()
        }
        "beep" {
            [System.Media.SystemSounds]::Beep.Play()
        }
        "none" {}
        default {
            Play-MarchFanfare
        }
    }

    if ($index -lt ($selectedRepeat - 1)) {
        Start-Sleep -Milliseconds 250
    }
}

if ($Popup -or $env:AGENT_NOTIFY_POPUP -eq "1") {
    $escapedTitle = $Title.Replace("'", "''")
    $escapedMessage = $Message.Replace("'", "''")
    $popupCommand = @"
Add-Type -AssemblyName PresentationFramework
[System.Windows.MessageBox]::Show('$escapedMessage', '$escapedTitle') | Out-Null
"@

    Start-Process powershell.exe -WindowStyle Hidden -ArgumentList @(
        "-NoProfile",
        "-ExecutionPolicy",
        "Bypass",
        "-Command",
        $popupCommand
    )
}
