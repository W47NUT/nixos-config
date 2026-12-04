#!/usr/bin/env python3
"""Exercise the packaged xana-screenshot in isolated Sway.

Pass the path to xana-screenshot. Put sway, swaymsg, wtype, wl-copy and
wl-paste on PATH. Pass generated Niri configurations with --niri-config to
check their bindings using Niri on PATH.
"""

import argparse
import json
import os
from pathlib import Path
import re
import signal
import socket
import struct
import subprocess
import sys
import tempfile
import time


def wait_for(probe, description, process):
    deadline = time.monotonic() + 5
    while time.monotonic() < deadline:
        result = probe()
        if result:
            return result
        if process.poll() is not None:
            break
        time.sleep(0.02)
    raise AssertionError(f"Timed out waiting for {description} (exit={process.poll()})")


def wayland_request(connection, object_id, opcode, arguments=b""):
    connection.sendall(struct.pack("=II", object_id, (8 + len(arguments)) << 16 | opcode) + arguments)


def add_virtual_pointer(connection):
    # Headless Sway has no pointer device. Keep a virtual device connected.
    with connection.makefile("rb") as events:
        wayland_request(connection, 1, 1, struct.pack("=I", 2))  # wl_display.get_registry
        wayland_request(connection, 1, 0, struct.pack("=I", 3))  # wl_display.sync
        manager = b"zwlr_virtual_pointer_manager_v1\0"
        global_id = None
        while True:
            object_id, header = struct.unpack("=II", events.read(8))
            body = events.read((header >> 16) - 8)
            if object_id == 3:  # wl_callback.done
                break
            if object_id == 2 and header & 0xFFFF == 0:  # wl_registry.global
                name, length = struct.unpack_from("=II", body)
                if body[8:8 + length] == manager:
                    global_id = name
        assert global_id is not None, "Sway did not offer a virtual pointer manager"
        interface = manager.ljust((len(manager) + 3) & ~3, b"\0")
        binding = struct.pack("=II", global_id, len(manager)) + interface + struct.pack("=II", 1, 4)
        wayland_request(connection, 2, 0, binding)
        wayland_request(connection, 4, 0, struct.pack("=II", 0, 5))  # create_virtual_pointer
        wayland_request(connection, 1, 0, struct.pack("=I", 6))
        while True:
            object_id, header = struct.unpack("=II", events.read(8))
            events.read((header >> 16) - 8)
            if object_id == 6:
                return


def test_screenshots(screenshot, directory):
    env = {
        "PATH": os.environ["PATH"],
        "HOME": str(directory),
        "XDG_RUNTIME_DIR": str(directory),
        "WLR_BACKENDS": "headless",
        "WLR_HEADLESS_OUTPUTS": "2",
        "WLR_RENDERER": "pixman",
        "WLR_LIBINPUT_NO_DEVICES": "1",
    }
    config = directory / "sway.conf"
    config.write_text("""
xwayland disable
seat seat0 fallback true
focus_follows_mouse no
mouse_warping none
output HEADLESS-1 mode 800x600 position 0 0
output HEADLESS-2 mode 640x480 position 800 0
""")

    def run(*args, **kwargs):
        return subprocess.run(args, env=env, check=True, timeout=5, **kwargs)

    def ipc(command):
        reply = run("swaymsg", "-r", command, stdout=subprocess.PIPE)
        assert all(item["success"] for item in json.loads(reply.stdout)), reply.stdout

    def cursor(action):
        ipc(f"seat seat0 cursor {action}")

    def clipboard():
        return run("wl-paste", "--no-newline", stdout=subprocess.PIPE).stdout

    def expect_png(width, height):
        image = clipboard()
        assert image[:8] == b"\x89PNG\r\n\x1a\n", image[:32]
        dimensions = struct.unpack(">II", image[16:24])
        assert dimensions == (width, height), dimensions

    def select(mode, x, outputs, action=None):
        trace = directory / f"{mode}-{x}-{action.__name__ if action else outputs}.log"
        with trace.open("w") as log, subprocess.Popen(
            [screenshot, mode], env={**env, "WAYLAND_DEBUG": "client"},
            stdout=subprocess.DEVNULL, stderr=log, start_new_session=True,
        ) as selection:
            try:
                wait_for(
                    lambda: len(re.findall(r"wl_surface#\d+\.enter\(", trace.read_text())) >= outputs,
                    "selection surfaces to map", selection,
                )
                cursor(f"set {x} 100")
                if action:
                    wait_for(
                        lambda: re.search(r"wl_pointer#\d+\.enter\(", trace.read_text()),
                        "pointer focus on the selection", selection,
                    )
                    action(selection, trace)
                assert selection.wait(timeout=5) == 0
            except (AssertionError, subprocess.TimeoutExpired):
                print("\n".join(trace.read_text().splitlines()[-25:]), file=sys.stderr)
                raise
            finally:
                if selection.poll() is None:
                    os.killpg(selection.pid, signal.SIGKILL)
                    selection.wait()

    with socket.socket(socket.AF_UNIX) as pointer, (directory / "sway.log").open("w") as log, subprocess.Popen(
        ["sway", "--config", str(config)], env=env,
        stdout=log, stderr=subprocess.STDOUT,
    ) as compositor:
        try:
            env["SWAYSOCK"] = str(wait_for(
                lambda: next(directory.glob("sway-ipc.*.sock"), None),
                "Sway IPC socket", compositor,
            ))
            env["WAYLAND_DISPLAY"] = wait_for(
                lambda: next((p.name for p in directory.glob("wayland-*") if p.is_socket()), None),
                "Wayland socket", compositor,
            )
            pointer.settimeout(5)
            pointer.connect(str(directory / env["WAYLAND_DISPLAY"]))
            add_virtual_pointer(pointer)
            ipc("focus output HEADLESS-1")
            cursor("set 900 100")
            workspaces = run("swaymsg", "-r", "-t", "get_workspaces", stdout=subprocess.PIPE)
            assert [w["output"] for w in json.loads(workspaces.stdout) if w["focused"]] == ["HEADLESS-1"]
            select("monitor", 900, 2)
            expect_png(640, 480)
            run(screenshot, "monitor", "HEADLESS-1")
            expect_png(800, 600)
            print("PASS: pointer and explicit output selection")

            def move_drag(selection, trace, dx, dy):
                cursor("press button1")
                wait_for(lambda: re.search(r"wl_pointer#\d+\.button\(", trace.read_text()),
                         "pointer press", selection)
                # wl_fixed_t has eight fractional bits.
                milliseconds = int(time.monotonic() * 1000) & 0xFFFFFFFF
                wayland_request(pointer, 5, 0, struct.pack("=Iii", milliseconds, dx * 256, dy * 256))
                wayland_request(pointer, 5, 4)  # frame
                wait_for(lambda: re.search(r"wl_pointer#\d+\.motion\(", trace.read_text()),
                         "drag motion", selection)

            def drag(selection, trace):
                move_drag(selection, trace, 59, 39)
                cursor("release button1")

            select("region", 900, 2, drag)
            expect_png(60, 40)
            previous = clipboard()

            def cancel(_selection, _trace):
                run("wtype", "-s", "200", "-k", "Escape")

            select("region", 900, 2, cancel)
            assert clipboard() == previous
            print("PASS: region capture and Escape preserve clipboard as expected")

            def disconnect(selection, trace):
                move_drag(selection, trace, 80, 70)
                ipc("output HEADLESS-2 disable")
                cursor("release button1")

            select("region", 900, 2, disconnect)
            assert clipboard() == previous
            failed = subprocess.run(
                [screenshot, "monitor", "HEADLESS-2"], env=env,
                stderr=subprocess.PIPE, timeout=5,
            )
            assert failed.returncode > 0, failed
            assert clipboard() == previous
            print("PASS: Grim failure for the disconnected output preserves clipboard")

            cursor("set 100 100")
            select("monitor", 100, 1)
            expect_png(800, 600)
            print("PASS: output removal cancels the active drag and the remaining output captures")
            run("wl-copy", "--clear")
        finally:
            if compositor.poll() is not None:
                print((directory / "sway.log").read_text(), file=sys.stderr)
            compositor.terminate()
            compositor.wait(timeout=5)


def test_niri_bindings(config, home):
    env = {"PATH": os.environ["PATH"], "HOME": str(home), "XDG_CONFIG_HOME": str(home / ".config")}
    subprocess.run(["niri", "validate", "--config", config], env=env, check=True, timeout=10)
    contents = config.read_text()
    for chord, mode in [("Print", "monitor"), ("Super+Shift+S", "region")]:
        actions = re.findall(rf"^\s*{re.escape(chord)}\s+[^{{\n]*\{{\s*([^}}]*)\}}", contents, re.M)
        assert [action.strip() for action in actions] == [f'spawn "xana-screenshot" "{mode}";'], (
            chord, actions,
        )
    print(f"PASS: Niri registers both screenshot chords once in {config}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("screenshot", type=Path)
    parser.add_argument("--niri-config", action="append", type=Path, default=[])
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="screenshot-", dir="/tmp") as temporary:
        home = Path(temporary)
        test_screenshots(args.screenshot.absolute(), home)
        for config in args.niri_config:
            test_niri_bindings(config, home)
