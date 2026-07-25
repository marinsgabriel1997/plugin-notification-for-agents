---
name: agent-notifier
description: Use when a Codex task should notify the user on Windows after finishing, when blocked, or when user input is required.
---

# Agent Notifier

Use the `windows_agent_notifier.notify_user` MCP tool when user attention is useful.

Call it when:

- You need the user's answer, approval, or clarification before continuing.
- You are blocked and cannot make meaningful progress.
- You finish a task that took meaningful time or involved multiple steps.

Keep notification text short:

- `title`: include `Codex` and the reason, such as `Codex needs input` or `Codex finished`.
- `message`: one sentence with the action the user should take.
- `sound`: use `alarm` for input/blockers and `default` for completion.
- `repeat`: use `2` for input/blockers and `1` for completion.

Do not notify repeatedly for the same unchanged blocker.

