# MCP Notification for Agents

Local MCP server and CLI that lets Claude Code and Codex notify you on Windows when an agent finishes, pauses, or needs a decision.

## Architecture

- `agent_notifier.notifier`: Windows alert implementation. It uses Python's built-in `winsound` for audio and can optionally open a non-blocking Windows popup.
- `agent-notify`: command-line entry point for direct hooks and manual tests.
- `agent-notifier-mcp`: MCP stdio server exposing the `notify_user` tool.
- `plugins/windows-agent-notifier`: Codex plugin draft that bundles the MCP server plus reusable instructions.

The MCP server is the shared action surface. Claude Code can use it directly as an MCP server or from hooks. Codex can use it through MCP configuration and, later, as a local plugin.

## Install for Development

```powershell
python -m venv .venv
.\.venv\Scripts\python -m pip install -e .
```

Test the local notifier:

```powershell
.\.venv\Scripts\agent-notify --title "Agent done" --message "Claude Code or Codex needs you." --sound alarm --repeat 2 --popup
```

Run the MCP server manually:

```powershell
.\.venv\Scripts\agent-notifier-mcp
```

## Claude Code

Claude Code supports local stdio MCP servers and lifecycle hooks. The practical setup is:

1. Add this MCP server to the project or user scope.
2. Add hooks for deterministic moments such as `Stop` and `Notification`.
3. Add guidance in `CLAUDE.md` telling Claude when to call `notify_user` during normal reasoning.

See [examples/claude-code/.mcp.json](examples/claude-code/.mcp.json), [examples/claude-code/settings.json](examples/claude-code/settings.json), and [examples/claude-code/CLAUDE.md](examples/claude-code/CLAUDE.md).

## Codex

Codex can use MCP servers from config, and plugins are the right packaging layer when you want reusable instructions plus tools. This repo keeps both:

- [examples/codex/config.toml](examples/codex/config.toml) shows direct MCP configuration.
- [plugins/windows-agent-notifier](plugins/windows-agent-notifier) is a local plugin draft.

The important limitation is behavioral: MCP exposes the notification tool, but the agent still needs durable instructions to call it at the right moments. The plugin skill supplies those instructions for Codex.

## Next Work

- Add a first-class Windows toast backend instead of the current sound/popup MVP.
- Validate the Codex plugin with the local plugin validator.
- Add Claude Code plugin packaging once the exact plugin manifest target is chosen.
