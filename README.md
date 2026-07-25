# Windows Agent Notifier

Installable plugin that plays a Windows sound when Claude Code or Codex finishes
a turn or needs permission.

The plugin bundles:

- lifecycle hooks for automatic alerts;
- a shared skill that explains the notification behavior;
- a self-contained PowerShell notifier;
- manifests for both Claude Code and Codex.

No MCP server, Python environment, or per-project configuration is required for
the plugin.

## Install for Claude Code

Run from this repository:

```powershell
.\scripts\install-claude-code.ps1
```

Equivalent commands:

```powershell
claude plugin marketplace add . --scope user
claude plugin install windows-agent-notifier@agent-notifier-local --scope user
```

The user scope makes the plugin available in every project. Start a new Claude
Code session or run `/reload-plugins` after installation.

## Install for Codex

Run from this repository:

```powershell
.\scripts\install-codex.ps1
```

Equivalent commands:

```powershell
codex plugin marketplace add .
codex plugin add windows-agent-notifier@personal
```

Codex asks you to review and trust plugin hooks before running them. Start a new
task after installation so the plugin and skill are loaded.

## Behavior

- `PreToolUse`: plays the completion fanfare before Codex `request_user_input`
  or Claude Code `AskUserQuestion` displays an interactive question.
- `PermissionRequest`: plays the alarm twice.
- `Stop`: plays a short, low brass-like marching fanfare once.

The `Stop` event also covers turns that end with a question, so the user receives
an alert when the agent is waiting for an answer.

Optional environment variables:

- `AGENT_NOTIFY_DISABLED=1`: disable all sounds.
- `AGENT_NOTIFY_SOUND=default|beep|alarm|none`: override the sound.
- `AGENT_NOTIFY_REPEAT=1..10`: override repetition count.
- `AGENT_NOTIFY_POPUP=1`: also open a Windows message box.

## Manual Test

```powershell
.\plugins\windows-agent-notifier\scripts\notify.ps1 `
  -Title "Notifier test" `
  -Message "The plugin is working." `
  -Sound alarm `
  -Repeat 2
```

Official references:

- [Claude Code plugins](https://code.claude.com/docs/en/plugins)
- [Claude Code plugin marketplaces](https://code.claude.com/docs/en/plugin-marketplaces)
- [Codex plugins](https://developers.openai.com/plugins/)
