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
