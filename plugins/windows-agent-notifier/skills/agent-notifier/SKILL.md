---
name: agent-notifier
description: Explains the automatic Windows alerts emitted when an agent finishes a turn or needs user attention.
---

# Agent Notifier

This plugin installs lifecycle hooks that notify the user automatically.

The hooks play:

- An alarm when a permission request needs the user's attention.
- The completion fanfare before an interactive question is shown.
- A short, low brass-like marching fanfare when the main agent finishes a turn,
  including turns that end with a question for the user.

Do not call a separate notification tool at the end of a turn. The `Stop` hook
handles that automatically.

On non-Windows systems, the bundled script exits without changing agent
behavior.

## Changing the sound

Available sounds:

- `default` — brass-like marching fanfare. Best when the user is away from the
  computer.
- `beep` — a single short system beep. Best when the user is at the computer.
- `alarm` — a two-tone alert sound.
- `silent` — no audio; raises a Windows toast with the event's title and
  message instead. Use this if the user wants no sound at all but still wants
  to see what happened.

When the user expresses a preference in natural language (e.g. "estou longe do
computador", "só um beep", "desativa o som", "volta pro padrão"), run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}\scripts\set-sound.ps1" -Sound <default|beep|alarm|silent>
```

This persists the choice for a single user (`HKCU\Environment`) without
touching any hook or plugin configuration file. Future hook invocations pick
it up immediately, including in already-running sessions.
