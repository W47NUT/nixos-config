#!/usr/bin/env python3
"""Check exported sessions and fresh-home Hyprland provisioning, without a desktop.

Builds the real hosts' session-directory artifacts, runs actual user tmpfiles in
temporary homes, and invokes Hyprland's default configuration parser. Never starts
a compositor/session, touches the real home, or activates a system.
"""

import configparser
import json
import os
from pathlib import Path
import shlex
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parents[1]
FLAKE = os.environ.get("NIXOS_TEST_FLAKE", "path:" + str(ROOT))
HOSTS = ("aorus", "xana-dell")


def run(*args, **kwargs):
    return subprocess.check_output(args, cwd=ROOT, text=True, **kwargs)


configs = json.loads(run(
    "nix", "eval", "--no-write-lock-file", "--option",
    "allow-import-from-derivation", "false", "--impure", "--json", "--expr",
    "let flake = builtins.getFlake " + json.dumps(FLAKE) + "; in "
    "builtins.mapAttrs (_: host: let c = host.config; in { "
    "desktops = c.services.displayManager.sessionData.desktops.outPath; "
    "systemPath = c.system.path.outPath; "
    "home = c.users.users.w47nut.home; "
    "rules = c.systemd.user.tmpfiles.users.w47nut.rules; "
    "defaultSession = c.services.displayManager.defaultSession; "
    "}) flake.nixosConfigurations",
))
assert sorted(configs) == sorted(HOSTS)
run("nix", "build", "--no-write-lock-file", "--no-link", *[
    FLAKE + "#nixosConfigurations." + host + ".config." + artifact
    for host in HOSTS
    for artifact in ("services.displayManager.sessionData.desktops", "system.path")
])

for host in HOSTS:
    config = configs[host]
    sessions = Path(config["desktops"]) / "share/wayland-sessions"
    # Check files, not just providedSessions metadata: NixOS links every file.
    assert sorted(p.name for p in sessions.iterdir()) == [
        "hyprland.desktop", "niri.desktop",
    ], list(sessions.iterdir())
    x11 = Path(config["desktops"]) / "share/xsessions"
    assert not list(x11.iterdir())
    entries = {}
    for path in sessions.iterdir():
        desktop = configparser.ConfigParser(interpolation=None)
        desktop.read(path)
        command = shlex.split(desktop["Desktop Entry"]["Exec"])
        assert command, path
        executable = Path(command[0])
        if not executable.is_absolute():
            executable = Path(config["systemPath"]) / "bin" / executable
        assert executable.is_file(), command
        assert not any("uwsm" in arg.lower() for arg in command), command
        entries[path.stem] = command
    assert config["defaultSession"] == ("hyprland" if host == "aorus" else "niri")
    assert Path(entries["hyprland"][0]).name == "start-hyprland"

    with tempfile.TemporaryDirectory(prefix=host + "-first-login-") as tmp:
        home = Path(tmp) / "home"
        home.mkdir(mode=0o700)
        rules = Path(tmp) / "user-tmpfiles.conf"
        rules.write_text("\n".join(
            rule.replace("%h", str(home)).replace(config["home"], str(home))
            for rule in config["rules"]
        ) + "\n")
        run("systemd-tmpfiles", "--user", "--create", "--prefix=" + str(home), str(rules))
        lua = home / ".config/hypr/hyprland.lua"
        scheme = home / ".config/hypr/scheme/current.lua"
        assert lua.is_file() and lua.is_symlink()
        assert scheme.is_file() and not scheme.is_symlink()
        assert scheme.stat().st_mode & 0o777 == 0o600
        assert scheme.stat().st_uid == os.getuid()
        # A second provisioning run must preserve writable user palette state.
        scheme.write_text(scheme.read_text() + "\n-- preserved user palette\n")
        run("systemd-tmpfiles", "--user", "--create", "--prefix=" + str(home), str(rules))
        assert scheme.read_text().endswith("-- preserved user palette\n")
        runtime = Path(tmp) / "runtime"
        runtime.mkdir(mode=0o700)
        env = {key: value for key, value in os.environ.items() if key not in {
            "HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY", "DISPLAY",
            "DBUS_SESSION_BUS_ADDRESS",
        }}
        env.update(HOME=str(home), XDG_CONFIG_HOME=str(home / ".config"),
                   XDG_STATE_HOME=str(home / ".local/state"),
                   XDG_CACHE_HOME=str(home / ".cache"), XDG_RUNTIME_DIR=str(runtime))
        hyprland = Path(entries["hyprland"][0]).with_name("Hyprland")
        output = run(str(hyprland), "--verify-config", env=env,
                     stderr=subprocess.STDOUT, timeout=30)
        assert "config ok" in output, output
        assert "No config file found" not in output, output
        assert not (home / ".config/hypr/hyprland.conf").exists()
    print(f"PASS: {host}: native Hyprland + Niri exports, fresh-home default parser, writable preserved palette")
