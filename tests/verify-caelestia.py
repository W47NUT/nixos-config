#!/usr/bin/env python3
"""Build desktop artifacts and validate pinned Lua in an isolated HOME.

Does not activate NixOS, contact a laptop, or start a graphical session.
Run from the repository root: python3 tests/verify-caelestia.py
"""
import json
import os
import re
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
PREFIX = ".#nixosConfigurations.xana-dell.config."


def run(*args, **kwargs):
    return subprocess.check_output(args, cwd=ROOT, text=True, **kwargs).strip()


print(run("nix", "eval", "--impure", "--json", "--expr",
          "import ./tests/caelestia-eval.nix { flake = builtins.getFlake (toString ./.); }"))
outputs = json.loads(run("nix", "build", "--no-link", "--json", "--max-jobs", "1", "--cores", "2",
                         PREFIX + "system.build.caelestia-dotfiles",
                         PREFIX + "programs.hyprland.package",
                         PREFIX + "system.build.caelestia-cli",
                         PREFIX + "system.build.caelestia-shell",
                         PREFIX + "system.build.caelestia-cli-config"))
dots, hypr, cli, shell, cli_config = [Path(item["outputs"]["out"]) for item in outputs]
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
    for name in ["hypr-vars.lua", "hypr-user.lua"]:
        shutil.copyfile(ROOT / "profiles/caelestia" / name, personal / name)
    env = {**os.environ, "HOME": tmp, "XDG_CONFIG_HOME": str(home / ".config"),
           "XDG_STATE_HOME": str(home / ".local/state")}
    result = subprocess.run([str(hypr / "bin/Hyprland"), "--verify-config", "--config",
                             str(hyprconf / "hyprland.lua")], env=env, text=True,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    print(result.stdout)
    if result.returncode:
        raise SystemExit(result.returncode)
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
    palette = json.loads((home / ".local/state/caelestia/scheme.json").read_text())
    assert palette["name"] == "dynamic"
    rendered = (home / ".local/state/caelestia/theme/kitty.conf").read_text()
    assert len(rendered.splitlines()) == 21
    assert all(re.fullmatch(r"\w+\s+#[0-9a-fA-F]{6}", line) for line in rendered.splitlines())
    fuzzel_theme = (home / ".local/state/caelestia/theme/fuzzel.ini").read_text()
    assert "{{" not in fuzzel_theme
    assert not (home / ".config/fuzzel").exists()
    assert not (home / ".config/gtk-3.0").exists()
    print("PASS: real wallpaper palette + Kitty/Fuzzel templates, no shared fallback theme writes")
print("PASS: NixOS invariants, complete Lua config, native selectors, NixOS PAM patch, CLI smoke test")
