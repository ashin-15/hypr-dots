"""Install or run the twice-daily local capture schedule."""

from __future__ import annotations

import argparse
import subprocess
import sys
from datetime import UTC, datetime

from capture import Capture
from common import (
    CAPTURE_STATE,
    HOME,
    PRIVATE,
    REPO,
    ensure_user,
    lock,
    reject_symlink_parents,
    run,
    write_json,
)

TIMER = "cachyos-capture.timer"


def unit_files() -> dict[str, str]:
    script = str(REPO / "scripts/schedule.py")
    script = script.replace("\\", "\\\\").replace('"', '\\"').replace("%", "%%")
    return {
        "cachyos-capture.service": f'''[Unit]
Description=Capture CachyOS environment

[Service]
Type=oneshot
ExecStart=/usr/bin/python3 "{script}"
Environment="PATH=/home/ashin/.local/bin:/home/ashin/.npm-global/bin:/home/ashin/.bun/bin:/home/ashin/.cargo/bin:/usr/local/bin:/usr/bin"
Environment=HOME=/home/ashin
Nice=10
IOSchedulingClass=idle
TimeoutStartSec=2h
''',
        TIMER: """[Unit]
Description=Capture CachyOS environment twice daily

[Timer]
OnCalendar=*-*-* 09,21:00:00
Persistent=true
AccuracySec=1min
Unit=cachyos-capture.service

[Install]
WantedBy=timers.target
""",
    }


def install() -> None:
    directory = HOME / ".config/systemd/user"
    reject_symlink_parents(directory / TIMER)
    directory.mkdir(parents=True, exist_ok=True)
    for name, text in unit_files().items():
        destination = directory / name
        if destination.is_symlink():
            raise RuntimeError(f"Resolve existing unit symlink manually: {destination}")
        destination.write_text(text)
        destination.chmod(0o644)
    run(["systemctl", "--user", "daemon-reload"])
    run(["systemctl", "--user", "enable", "--now", TIMER])
    run(["systemctl", "--user", "restart", TIMER])
    print(
        "Twice-daily capture schedule installed. Captures remain local until you push."
    )


def capture_scheduled() -> None:
    with lock(REPO / ".state/operation.lock"):
        if not (PRIVATE / ".git").exists():
            raise RuntimeError(f"Private settings checkout is missing: {PRIVATE}")
        Capture(PRIVATE).execute()
        write_json(CAPTURE_STATE, {"last_success_at": datetime.now(UTC).isoformat()})
    try:
        run(
            [
                "notify-send",
                "CachyOS capture complete",
                "Local settings backup completed. Changes have not been pushed.",
            ]
        )
    except (OSError, subprocess.CalledProcessError) as error:
        print(f"Capture succeeded, but notification failed: {error}", file=sys.stderr)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--install", action="store_true", help="Install and enable user timer"
    )
    args = parser.parse_args()
    ensure_user()
    if args.install:
        install()
    else:
        capture_scheduled()


if __name__ == "__main__":
    try:
        main()
    except (
        OSError,
        RuntimeError,
        TypeError,
        ValueError,
        subprocess.CalledProcessError,
    ) as error:
        print(f"Scheduled capture stopped: {error}", file=sys.stderr)
        sys.exit(1)
