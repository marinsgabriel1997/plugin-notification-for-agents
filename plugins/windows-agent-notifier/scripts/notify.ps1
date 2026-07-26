[CmdletBinding()]
param(
    [string]$Title = "Agent needs attention",
    [string]$Message = "A coding agent is waiting for you.",
    [ValidateSet("default", "beep", "alarm", "silent")]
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
        # Walk backward from the end of the transcript to the start of the
        # current turn (the last real user message, not a tool_result), and
        # check whether AskUserQuestion was used anywhere in between. If so,
        # PreToolUse already alerted the user for this turn; skip Stop's sound
        # so answering a question doesn't also ring a second, separate alert.
        $lines = Get-Content -Path $hookInput.transcript_path -Tail 400
        $askedQuestionThisTurn = $false
        for ($i = $lines.Count - 1; $i -ge 0; $i--) {
            $entry = $null
            try { $entry = $lines[$i] | ConvertFrom-Json } catch { continue }

            if ($entry.type -eq "assistant") {
                $askQuestion = $entry.message.content | Where-Object { $_.type -eq "tool_use" -and $_.name -eq "AskUserQuestion" }
                if ($askQuestion) {
                    $askedQuestionThisTurn = $true
                }
                continue
            }

            if ($entry.type -eq "user" -and $entry.message.content -is [string]) {
                # Reached the real user prompt that started this turn.
                break
            }
        }

        if ($askedQuestionThisTurn) {
            exit 0
        }
    } catch {}
}

$persistedSound = [System.Environment]::GetEnvironmentVariable("AGENT_NOTIFY_SOUND", "User")

$selectedSound = if ($persistedSound) {
    $persistedSound.ToLowerInvariant()
} elseif ($env:AGENT_NOTIFY_SOUND) {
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

function Play-Beep {
    # Same base tone as the fanfare's opening note, so all tones feel related.
    [Console]::Beep(196, 200)
}

function Play-Alarm {
    # Two low/high cycles using Console.Beep, independent of the Windows sound
    # scheme (SystemSounds silently degrade to a generic beep on schemes that
    # don't map Exclamation/Asterisk, making "alarm" indistinguishable from "beep").
    for ($cycle = 0; $cycle -lt 2; $cycle++) {
        [Console]::Beep(196, 150)
        [Console]::Beep(392, 150)
    }
}

function Show-Toast {
    param(
        [string]$Title,
        [string]$Message
    )

    try {
        [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType=WindowsRuntime] | Out-Null
        [Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom, ContentType=WindowsRuntime] | Out-Null

        $template = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent(
            [Windows.UI.Notifications.ToastTemplateType]::ToastText02
        )
        $textNodes = $template.GetElementsByTagName("text")
        $textNodes.Item(0).AppendChild($template.CreateTextNode($Title)) | Out-Null
        $textNodes.Item(1).AppendChild($template.CreateTextNode($Message)) | Out-Null

        $toast = [Windows.UI.Notifications.ToastNotification]::new($template)
        # Reuse PowerShell's own registered AppUserModelID so the toast can be
        # raised without installing anything or registering a shortcut.
        $appId = "{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe"
        [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show($toast)
    } catch {
        # WinRT toast activation can be blocked in some environments; fall back
        # to a deterministic beep so "silent" still surfaces something.
        Play-Beep
    }
}

if ($selectedSound -eq "silent") {
    Show-Toast -Title $Title -Message $Message
} else {
    for ($index = 0; $index -lt $selectedRepeat; $index++) {
        switch ($selectedSound) {
            "alarm" {
                Play-Alarm
            }
            "beep" {
                Play-Beep
            }
            default {
                Play-MarchFanfare
            }
        }

        if ($index -lt ($selectedRepeat - 1)) {
            Start-Sleep -Milliseconds 250
        }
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
