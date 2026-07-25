# Agent Notification Guidance

Use the configured Windows notification MCP server whenever user attention is useful.

Call `notify_user` when:

- You need the user's answer, approval, or a decision before continuing.
- You are blocked and cannot make meaningful progress.
- You finish a long-running task.

Use concise notification text. Include the project or task name in the title when possible.

