#!/usr/bin/env python3
"""Build desktop artifacts and validate pinned Lua in an isolated HOME.

Does not activate NixOS, contact a laptop, or start a graphical session.
Run from the repository root: python3 tests/verify-caelestia.py
"""
import json
import importlib.util
import os
import re
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
FLAKE = os.environ.get("NIXOS_TEST_FLAKE", "git+" + ROOT.as_uri())
PREFIX = FLAKE + "#nixosConfigurations.xana-dell.config."


def run(*args, **kwargs):
    return subprocess.check_output(args, cwd=ROOT, text=True, **kwargs).strip()


print(run("nix", "eval", "--no-write-lock-file", "--option", "allow-import-from-derivation", "false",
          "--impure", "--json", "--expr",
          "import ./tests/caelestia-eval.nix { flake = builtins.getFlake " + json.dumps(FLAKE) + "; }"))
outputs = json.loads(run("nix", "build", "--no-write-lock-file", "--no-link", "--json", "--max-jobs", "1", "--cores", "2",
                         PREFIX + "system.build.caelestia-dotfiles",
                         PREFIX + "programs.hyprland.package",
                         PREFIX + "system.build.caelestia-cli",
                         PREFIX + "system.build.caelestia-shell",
                         PREFIX + "system.build.caelestia-cli-config",
                         PREFIX + "system.build.caelestia-shortcuts"))
dots, hypr, cli, shell, cli_config, shortcuts = [Path(item["outputs"]["out"]) for item in outputs]
with tempfile.TemporaryDirectory(prefix="caelestia-verify-") as tmp:
    home = Path(tmp)
    hyprconf = home / ".config/hypr"
    shutil.copytree(dots, hyprconf)
    for path in [hyprconf, *hyprconf.rglob("*")]:
        if path.is_dir():
            path.chmod(0o700)
    (hyprconf / "scheme/current.lua").write_text((hyprconf / "scheme/default.lua").read_text())
    personal = home / ".config/caelestia"
    personal.mkdir()
    for name in ["hypr-vars.lua", "hypr-user.lua", "shortcut-descriptions.lua"]:
        shutil.copyfile(ROOT / "profiles/caelestia" / name, personal / name)
    env = {**os.environ, "HOME": tmp, "XDG_CONFIG_HOME": str(home / ".config"),
           "XDG_STATE_HOME": str(home / "custom state")}
    # Observe real registrations while still forwarding every call to Hyprland.
    # This is not a mock compositor response; the actual parser validates them.
    probe = hyprconf / "verify-shortcuts.lua"
    probe.write_text(r'''
local registrations = {}
local bind, unbind = hl.bind, hl.unbind
hl.bind = function(key, action, opts)
    local result = bind(key, action, opts)
    local id = key:lower():gsub("%s+", "")
    registrations[id] = registrations[id] or {}
    table.insert(registrations[id], { key, (opts or {}).description or "" })
    return result
end
hl.unbind = function(key)
    registrations[key:lower():gsub("%s+", "")] = nil
    return unbind(key)
end
dofile(os.getenv("HOME") .. "/.config/hypr/hyprland.lua")
local file = assert(io.open(os.getenv("HOME") .. "/registered-shortcuts.tsv", "w"))
for _, entries in pairs(registrations) do
    for _, entry in ipairs(entries) do file:write(entry[1], "\t", entry[2], "\n") end
end
file:close()
''')
    result = subprocess.run([str(hypr / "bin/Hyprland"), "--verify-config", "--config",
                             str(probe)], env=env, text=True,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    print(result.stdout)
    if result.returncode:
        raise SystemExit(result.returncode)
    registered = [line.split("\t") for line in (home / "registered-shortcuts.tsv").read_text().splitlines()]
    slash = [entry for entry in registered if entry[0].lower().replace(" ", "") == "super+slash"]
    assert slash == [["SUPER + slash", "Reference · Keyboard shortcuts"]], slash
    for chord, description in [
        ("print", "Capture · Copy monitor under cursor to clipboard"),
        ("super+shift+s", "Capture · Copy region to clipboard (Esc cancels)"),
    ]:
        screenshots = [label for key, label in registered if key.lower().replace(" ", "") == chord]
        assert screenshots == [description], (chord, screenshots)
    print("PASS: Hyprland registers both screenshot chords once")
    assert all(len(entry) == 2 and entry[1] for entry in registered), registered
    assert ["SUPER + Down", "Workspaces · Next monitor-local workspace"] in registered
    assert ["SUPER + SHIFT + 0", "Workspaces · Move silently to monitor-local workspace 10"] in registered
    chord_count = len({entry[0].lower().replace(" ", "") for entry in registered})
    print(f"PASS: {len(registered)} registrations / {chord_count} chords described, one conflict-free Super+slash")
    # Native selectors, not globally numbered +/- workspaces.
    binds = (hyprconf / "hyprland/keybinds.lua").read_text()
    assert 'workspace = "+1"' not in binds
    assert 'workspace = "r+1"' in binds
    assert '"up", "down"' not in binds
    execs = (hyprconf / "hyprland/execs.lua").read_text()
    assert "/usr/lib/" not in execs
    for executable in re.findall(r'hl.exec_cmd\("(/nix/store/[^" ]+)', execs):
        assert Path(executable).is_file(), executable
    pam = (shell / "share/caelestia-shell/modules/lock/Pam.qml").read_text()
    assert 'config: "caelestia"' in pam
    assert 'configDirectory: "/etc/pam.d"' in pam
    print(run(str(cli / "bin/caelestia"), "--help", env=env))
    clipboard_source = next(cli.glob("lib/python*/site-packages/caelestia/subcommands/clipboard.py")).read_text()
    assert "caelestia-fuzzel" in clipboard_source
    # Exercise real palette generation and template rendering without any
    # compositor, D-Bus, PAM, dconf, /etc policies or personal application writes.
    cfg = json.loads(cli_config.read_text())
    assert not cfg["theme"]["enableGtk"]
    assert not cfg["theme"]["enableFuzzel"]
    assert not cfg["theme"]["enableTerm"]
    assert not cfg["theme"]["enableChromium"]
    cfg["theme"]["enableHypr"] = False # No IPC server during this headless test.
    cfg["theme"].pop("postHook")
    (personal / "cli.json").write_text(json.dumps(cfg))
    (personal / "templates").mkdir()
    shutil.copyfile(ROOT / "profiles/caelestia/kitty-theme.conf", personal / "templates/kitty.conf")
    shutil.copyfile(ROOT / "profiles/caelestia/fuzzel-theme.ini", personal / "templates/fuzzel.ini")
    run(str(cli / "bin/caelestia"), "wallpaper", "-f",
        str(ROOT / "assets/wallpapers/xana/forest.png"), env=env)
    run(str(cli / "bin/caelestia"), "scheme", "set", "-n", "dynamic", env=env)
    state = Path(env["XDG_STATE_HOME"]) / "caelestia"
    assert Path((state / "wallpaper/path.txt").read_text()) == ROOT / "assets/wallpapers/xana/forest.png"
    assert not (home / ".local/state/caelestia").exists()
    palette = json.loads((state / "scheme.json").read_text())
    assert palette["name"] == "dynamic"
    rendered = (state / "theme/kitty.conf").read_text()
    assert len(rendered.splitlines()) == 21
    assert all(re.fullmatch(r"\w+\s+#[0-9a-fA-F]{6}", line) for line in rendered.splitlines())
    fuzzel_theme = (state / "theme/fuzzel.ini").read_text()
    assert "{{" not in fuzzel_theme
    assert not (home / ".config/fuzzel").exists()
    assert not (home / ".config/gtk-3.0").exists()
    print("PASS: real wallpaper palette + Kitty/Fuzzel templates, no shared fallback theme writes")
    print(run(str(shortcuts / "bin/caelestia-shortcuts"), "--help", env=env))
    if os.environ.get("CAELESTIA_TEST_SWAY"):
        spec = importlib.util.spec_from_file_location("ui_probe", ROOT / "tests/verify-shortcuts-runtime.py")
        assert spec is not None and spec.loader is not None
        probe_module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(probe_module)
        fuzzel = Path(os.environ["CAELESTIA_TEST_FUZZEL"])
        run(str(fuzzel / "bin/fuzzel"), "--config", str(state / "theme/fuzzel.ini"), "--check-config")
        rows = [f"{key:<42}  {description}" for key, description in sorted(registered)]
        probe_module.verify(rows, state / "theme/fuzzel.ini", home,
                            fuzzel, os.environ["CAELESTIA_TEST_SWAY"], os.environ["CAELESTIA_TEST_WTYPE"])
print("PASS: NixOS invariants, complete Lua config, native selectors, NixOS PAM patch, CLI smoke test")
