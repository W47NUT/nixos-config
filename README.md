# Xana NixOS configuration

NixOS gaming and development workstations, with exactly two exported hosts:

| Host | Status | Default desktop |
| --- | --- | --- |
| `xana-dell` | Existing Dell laptop | Niri + DMS; Hyprland + Caelestia available |
| `aorus` | Installed; primary desktop; graphical login fixed | Hyprland + Caelestia; Niri + DMS available |

Both use Zen, shared wallpapers/customization, development tools, Docker,
NetworkManager, SSH and Tailscale. AORUS additionally enables NVIDIA graphics and
gaming. The shared development profile provides Python 3 and the **T3 Code (Beta)**
launcher in both desktop sessions. T3 Code uses the independently installed Codex
CLI from OpenAI's official installer.
Dedicated AI tooling is excluded from AORUS. The Dell's external Creature Lab and
Ollama environment is outside repository management and remains untouched.

Start with [repository and desktop synchronization](docs/SYNCHRONIZATION.md),
[AORUS login fix](docs/AORUS_LOGIN_FIX.md),
[AORUS installation](docs/AORUS_INSTALL.md),
[architecture](docs/ARCHITECTURE.md), [implementation and validation](docs/IMPLEMENTATION.md),
[Caelestia user guide](docs/CAELESTIA_USER_GUIDE.md),
[desktop configuration and acceptance](docs/CAELESTIA.md), and [recovery](docs/RECOVERY.md).
Xana is the shared visual identity; it is not a third host.

## Build and deploy

Use an explicit host and preserve the lockfile. A build does not activate:

```sh
cd /etc/nixos-config
nix build --no-link --no-write-lock-file path:/etc/nixos-config#nixosConfigurations.xana-dell.config.system.build.toplevel
nix build --no-link --no-write-lock-file path:/etc/nixos-config#nixosConfigurations.aorus.config.system.build.toplevel
```

The preflight target is a **build-only test fixture, never an installation image**.
The actual `aorus` system imports its captured hardware file directly.
`path:` includes new files in an uncommitted working tree; a Git flake omits new
files until they are tracked. Never install from an incomplete source copy.

Deployment remains owner-operated and separately authorized. Before Dell's next
deployment, follow the btop ownership migration in [RECOVERY.md](docs/RECOVERY.md).
Once reviewed, the explicit activation command is:

```sh
sudo nixos-rebuild switch --flake path:/etc/nixos-config#xana-dell --no-write-lock-file
```

Aliases target `/etc/nixos-config` and the configured hostname: `rebuild` activates,
`dry-build` reports required builds, `build-vm` builds a VM, and `repl` opens the
configuration evaluator. Existing shells keep their old aliases until deployment;
in particular, do not trust the currently deployed old `build-vm` alias.
The optional default flake command takes explicit host and action:
`nix run --no-write-lock-file . -- xana-dell build`.

## Validation and history

```sh
nix flake check --no-build --no-write-lock-file --option allow-import-from-derivation false path:/etc/nixos-config
python3 -B tests/verify-sessions.py
python3 -B tests/test-shortcuts.py
python3 -B tests/verify-caelestia.py
```

`nix fmt` only formats Nix; it no longer applies semantic lint fixes. Check with
`nixfmt --check`, `statix check`, `deadnix --fail`, and `git diff --check`.
Real-target evaluation and builds use the captured AORUS hardware configuration.
The optional preflight fixture remains a software-only check. Hardware, session
switching, authentication, suspend and games require real-machine
acceptance even after successful builds.

`main` is authoritative for exactly `xana-dell` and `aorus`. The completed cleanup,
real AORUS hardware support and native-session login fix are consolidated without
rewriting history. Stage 1 (`dace9e4`) and Stage 2 (`0f189fa`) remain historical
checkpoints. Existing branches, stash and the ignored, untracked Dell recovery
backup are retained. Use implementation branches and `git pull --ff-only`; do not
activate a system merely to synchronize source.

AORUS's root-owned installation snapshot can be replaced with a user-owned clone
while retaining the complete snapshot as a recovery backup. The exact commands,
Dell wallpaper inventory/rsync, and manually managed asset boundaries are in
[SYNCHRONIZATION.md](docs/SYNCHRONIZATION.md). Downloaded community wallpapers stay
outside Git; both AORUS's picker and rotation use the writable `community` directory.

[License](LICENSE).
