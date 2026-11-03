#!/usr/bin/env python3
"""Read-only Caelestia shortcut reference. Selecting a row never executes it."""
import argparse
import fcntl
import json
import os
from pathlib import Path
import select
import socket
import subprocess
import sys
import time

KEY_NAMES = {
    "slash": "/", "bracketleft": "[", "bracketright": "]", "comma": ",",
    "period": ".", "minus": "-", "equal": "=", "backslash": "\\",
    "mouse:272": "Left mouse", "mouse:273": "Right mouse",
    "mouse_up": "Wheel up", "mouse_down": "Wheel down", "super_l": "Super",
    "page_up": "Page Up", "page_down": "Page Down",
}


def format_bindings(bindings):
    if not isinstance(bindings, list):
        raise ValueError("Hyprland did not return a binding list")
    rows = set()
    for bind in bindings:
        if bind.get("enabled") is False:
            continue
        mods = int(bind.get("modmask", 0))
        keys = [name for mask, name in [(64, "Super"), (4, "Ctrl"), (8, "Alt"), (1, "Shift"), (128, "Mod5"), (32, "Mod3"), (16, "Mod2"), (2, "Caps")] if mods & mask]
        key = bind.get("key") or f"code:{bind.get('keycode', 0)}"
        keys.append(KEY_NAMES.get(key.lower(), key if key.startswith("XF86") else key.title()))
        chord = " + ".join(keys)
        if bind.get("release"):
            chord += " (release)"
        if bind.get("submap"):
            chord = f"[{bind['submap']}] {chord}"
        description = bind.get("description") or " · ".join(filter(None, [bind.get("dispatcher"), bind.get("arg")])) or "Unlabelled binding"
        # One input line per binding, even for future multi-line descriptions.
        description = " ".join(description.split())
        rows.add(f"{chord:<42}  {description}")
    return sorted(rows, key=lambda row: (row.split("  ")[-1].casefold(), row.casefold()))


def show(rows, theme, runtime):
    """A private socket toggles only this viewer, never another Fuzzel process."""
    # Session-specific files: don't collide with another compositor instance.
    instance = os.environ.get("HYPRLAND_INSTANCE_SIGNATURE", "unknown")
    import hashlib
    identity = hashlib.sha256(instance.encode()).hexdigest()[:12]
    base = runtime / f"caelestia-shortcuts-{identity}"
    with open(str(base) + ".lock", "w") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            with socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM) as client:
                # The first process may still be creating its control socket.
                for _ in range(50):
                    try:
                        client.sendto(b"close", str(base) + ".sock")
                        return 0
                    except (FileNotFoundError, ConnectionRefusedError):
                        # The owner may have finished shutting down, rather
                        # than still be starting. A completed close satisfies
                        # this toggle; don't unexpectedly reopen the overlay.
                        try:
                            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
                            return 0
                        except BlockingIOError:
                            time.sleep(0.01)
            raise RuntimeError("Shortcut viewer is starting but did not respond")
        address = str(base) + ".sock"
        Path(address).unlink(missing_ok=True)
        with socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM) as server:
            server.bind(address)
            os.chmod(address, 0o600)
            proc = None
            try:
                command = ["fuzzel", "--config", str(theme) if theme.is_file() else "/dev/null",
                           "--dmenu", "--only-match", "--no-sort", "--no-icons", "--counter",
                           "--namespace=caelestia-shortcuts", "--layer=overlay", "--font=CaskaydiaCove Nerd Font:size=11",
                           "--width=100", "--lines=18", "--border-radius=20", "--inner-pad=16",
                           "--prompt=⌨  ", "--placeholder=Search shortcuts · Esc or Super+/ to close",
                           "--mesg-mode=wrap"]
                message = "XANA  /  KEYBOARD REFERENCE\nScrolling columns · monitor-local workspaces\nType to filter · arrows to browse · Enter closes (never runs actions)\n\n"
                command.append("--mesg=" + message.rstrip())
                proc = subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, text=True)
                assert proc.stdin is not None
                proc.stdin.write("\n".join(rows) + "\n")
                proc.stdin.close()
                toggled = False
                while proc.poll() is None:
                    if select.select([server], [], [], 0.1)[0]:
                        server.recv(64)
                        toggled = True
                        proc.terminate()
                        break
                code = proc.wait(timeout=3)
                # Fuzzel 1.14 uses 2 for dmenu cancellation. Treat SIGTERM/1 as
                # success only when we requested the termination ourselves.
                return 0 if code in (0, 2) or (toggled and code in (1, -15)) else code
            finally:
                if proc is not None and proc.poll() is None:
                    proc.kill()
                    proc.wait()
                Path(address).unlink(missing_ok=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--list", action="store_true", help="print the live reference without opening a window")
    args = parser.parse_args()
    if not os.environ.get("HYPRLAND_INSTANCE_SIGNATURE"):
        parser.error("Run inside the Hyprland session; Niri is not supported or modified")
    result = subprocess.run(["hyprctl", "-j", "binds"], check=True, capture_output=True, text=True)
    rows = format_bindings(json.loads(result.stdout))
    if args.list:
        print("\n".join(rows))
        return 0
    state = Path(os.environ.get("XDG_STATE_HOME", str(Path.home() / ".local/state")))
    return show(rows, state / "caelestia/theme/fuzzel.ini", Path(os.environ["XDG_RUNTIME_DIR"]))


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
        print(f"caelestia-shortcuts: {error}", file=sys.stderr)
        sys.exit(2)
