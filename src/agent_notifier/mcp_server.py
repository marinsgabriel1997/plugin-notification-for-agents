from __future__ import annotations

from typing import Literal

from mcp.server.fastmcp import FastMCP

from .notifier import notify


mcp = FastMCP("windows-agent-notifier")


@mcp.tool()
def notify_user(
    title: str = "Agent needs attention",
    message: str = "A coding agent is waiting for you.",
    sound: Literal["default", "beep", "alarm", "none"] = "default",
    repeat: int = 1,
    popup: bool = False,
) -> dict:
    """Play a local alert when Claude Code or Codex needs user attention."""

    result = notify(
        title=title,
        message=message,
        sound=sound,
        repeat=repeat,
        popup=popup,
    )
    return result.__dict__


def main() -> None:
    mcp.run()


if __name__ == "__main__":
    main()

