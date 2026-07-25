from __future__ import annotations

import argparse
import json

from .notifier import notify


def main() -> None:
    parser = argparse.ArgumentParser(description="Send a local notification for agent workflows.")
    parser.add_argument("--title", default="Agent needs attention")
    parser.add_argument("--message", default="A coding agent is waiting for you.")
    parser.add_argument("--sound", choices=["default", "beep", "alarm", "none"], default="default")
    parser.add_argument("--repeat", type=int, default=1)
    parser.add_argument("--popup", action="store_true")
    args = parser.parse_args()

    result = notify(
        title=args.title,
        message=args.message,
        sound=args.sound,
        repeat=args.repeat,
        popup=args.popup,
    )
    print(json.dumps(result.__dict__, ensure_ascii=False))


if __name__ == "__main__":
    main()

