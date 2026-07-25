from __future__ import annotations

import platform
import subprocess
import time
from dataclasses import dataclass


@dataclass(frozen=True)
class NotificationResult:
    title: str
    message: str
    sound: str
    repeat: int
    popup_requested: bool
    popup_started: bool
    platform: str


def notify(
    title: str = "Agent needs attention",
    message: str = "A coding agent is waiting for you.",
    sound: str = "default",
    repeat: int = 1,
    popup: bool = False,
) -> NotificationResult:
    repeat = max(1, min(int(repeat), 10))
    sound = sound.lower().strip()
    system = platform.system()

    if sound != "none":
        for index in range(repeat):
            _play_sound(sound, system)
            if index < repeat - 1:
                time.sleep(0.25)

    popup_started = False
    if popup and system == "Windows":
        popup_started = _start_windows_popup(title, message)

    return NotificationResult(
        title=title,
        message=message,
        sound=sound,
        repeat=repeat,
        popup_requested=popup,
        popup_started=popup_started,
        platform=system,
    )


def _play_sound(sound: str, system: str) -> None:
    if system == "Windows":
        import winsound

        if sound == "alarm":
            for frequency in (880, 988, 880):
                winsound.Beep(frequency, 160)
            return

        if sound == "beep":
            winsound.Beep(880, 180)
            return

        winsound.MessageBeep(winsound.MB_ICONEXCLAMATION)
        return

    print("\a", end="", flush=True)


def _start_windows_popup(title: str, message: str) -> bool:
    escaped_title = _escape_powershell_single_quoted(title)
    escaped_message = _escape_powershell_single_quoted(message)
    command = (
        "Add-Type -AssemblyName PresentationFramework; "
        f"[System.Windows.MessageBox]::Show('{escaped_message}', '{escaped_title}') | Out-Null"
    )

    try:
        subprocess.Popen(
            [
                "powershell",
                "-NoProfile",
                "-ExecutionPolicy",
                "Bypass",
                "-WindowStyle",
                "Hidden",
                "-Command",
                command,
            ],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    except OSError:
        return False

    return True


def _escape_powershell_single_quoted(value: str) -> str:
    return value.replace("'", "''")

