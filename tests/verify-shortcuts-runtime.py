#!/usr/bin/env python3
"""Exercise real Fuzzel on isolated Sway/pixman, not the owner's desktop.

Called by verify-caelestia.py when CAELESTIA_TEST_SWAY and
CAELESTIA_TEST_WTYPE point to test-only executables. No mock hyprctl responses.
Only tests presentation/dismissal; not physical Hyprland keyboard dispatch.
"""
import importlib.util
import multiprocessing
import os
from pathlib import Path
import subprocess
import shutil
import tempfile
import time


def verify(rows, theme, home, fuzzel, sway, wtype):
    # Unix socket paths must fit sun_path, even under the long scratch root.
    runtime = Path(tempfile.mkdtemp(prefix="s-"))
    config = home / "sway.conf"
    config.write_text("output HEADLESS-1 mode 1600x1000\nseat seat0 fallback true\nxwayland disable\n")
    env = {**os.environ, "HOME": str(home), "XDG_CONFIG_HOME": str(home / ".config"),
           "XDG_STATE_HOME": str(home / ".local/state"),
           "XDG_RUNTIME_DIR": str(runtime), "WLR_BACKENDS": "headless",
           "WLR_RENDERER": "pixman", "WLR_LIBINPUT_NO_DEVICES": "1"}
    for key in ["WAYLAND_DISPLAY", "DISPLAY", "SWAYSOCK"]:
        env.pop(key, None)
    path = Path(__file__).resolve().parents[1] / "profiles/caelestia/shortcuts.py"
    spec = importlib.util.spec_from_file_location("shortcuts", path)
    assert spec is not None and spec.loader is not None
    viewer = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(viewer)
    with open(home / "sway.log", "w+") as log:
        server = subprocess.Popen([sway, "--config", str(config)], env=env,
                                  stdout=log, stderr=subprocess.STDOUT)
        try:
            sockets = []
            for _ in range(100):
                sockets = [p for p in runtime.glob("wayland-*") if not p.name.endswith(".lock")]
                if sockets or server.poll() is not None:
                    break
                time.sleep(0.1)
            if not sockets:
                log.seek(0)
                raise RuntimeError("Headless test compositor failed: " + log.read())
            previous = dict(os.environ)
            os.environ.update(env)
            os.environ["WAYLAND_DISPLAY"] = sockets[0].name
            os.environ["PATH"] = str(fuzzel / "bin") + ":" + os.environ.get("PATH", "")
            try:
                # Fork keeps this test from needing an installed Python module.
                ctx = multiprocessing.get_context("fork")
                for dismissal in ["toggle", "escape", "return"]:
                    def child():
                        raise SystemExit(viewer.show(rows, theme, runtime))
                    proc = ctx.Process(target=child)
                    proc.start()
                    try:
                        time.sleep(1)
                        assert proc.is_alive(), "Fuzzel did not remain open"
                        if dismissal == "toggle":
                            assert viewer.show(rows, theme, runtime) == 0
                        else:
                            key = "Escape" if dismissal == "escape" else "Return"
                            # Sway starts without a keyboard. Give Fuzzel time to bind the
                            # virtual keyboard before the press and handle it before removal.
                            subprocess.run([wtype, "-s", "250", "-k", key, "-s", "250"], check=True)
                        proc.join(timeout=5)
                        assert proc.exitcode == 0, (dismissal, proc.exitcode)
                        print(f"PASS: real Fuzzel launch + {dismissal} dismissal (headless Sway/pixman)")
                    finally:
                        if proc.is_alive():
                            proc.terminate()
                            proc.join(timeout=5)
            finally:
                os.environ.clear()
                os.environ.update(previous)
        finally:
            if server.poll() is None:
                server.terminate()
                try:
                    server.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    server.kill()
                    server.wait()
            shutil.rmtree(runtime)
