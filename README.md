# Xana NixOS Configuration

Personal NixOS flake for the Dell laptop and planned AORUS workstation.

## Systems

| Host | Machine | Status |
| --- | --- | --- |
| `xana-dell` | Dell Pro 14 Plus | Active NixOS laptop |
| `aorus` | AORUS desktop | Planned NixOS gaming/development workstation; no host target yet |

There is no active VPS, server or other computer. The retired Lenovo `xana`
definition remains temporarily for compatibility with existing tests; it is not
an active machine. Its removal and the AORUS implementation are deferred.
Xana visual assets remain shared functionality and styling, independent of the
retired machine. `profiles/xana` is now a temporary compatibility import for it.

## Repository layout

```text
assets/                  Wallpapers, icons, and other visual assets
dotfiles/                Niri, Kitty, Starship, and application configuration
hosts/x86_64-linux/      Machine-specific NixOS configurations
lib/                     Shared Nix helper functions
modules/                 Flake-parts extensions (not ordinary host profiles)
packages/                Locally packaged software
profiles/workstation/    Shared workstation composition
profiles/base/           Base system, account and networking
profiles/development/    Shell, editor/tooling and Docker
profiles/desktop/        Common desktop, Niri/DMS, fonts and optional Zen
profiles/caelestia/      Optional Hyprland/Caelestia capability
profiles/xana/           Retired-host compatibility import
docs/RECOVERY.md         Rollback and rescue instructions
flake.nix                Flake inputs and exported configurations
flake.lock               Pinned dependency versions
```

## Experimental Caelestia desktop

The history on `feat/caelestia-hyprland` adds the complete Caelestia shell and
upstream Hyprland Lua desktop on `xana-dell` only. Niri/DMS remains the default fallback and Dank
Greeter remains installed. See [docs/CAELESTIA.md](docs/CAELESTIA.md) for build,
first-login, keybinding, state ownership, and desktop acceptance checks.

Stage 1 maintenance is on `maintenance/stage1-foundation`; it does not change
desktop session selection. The baseline, scope and validation are recorded in
[docs/CONSOLIDATION_STAGE1.md](docs/CONSOLIDATION_STAGE1.md).

Stage 1 is checkpointed locally at `dace9e4`. Stage 2 extracts shared configuration
without changing Dell desktop choices; its changes remain uncommitted for review.
See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for module ownership and
[docs/CONSOLIDATION_STAGE2.md](docs/CONSOLIDATION_STAGE2.md) for validation limits.

## Dell rebuild commands

Test the configuration without activating it:

```zsh
cd /etc/nixos-config
sudo nixos-rebuild build --flake .#xana-dell
```

Apply it immediately:

```zsh
cd /etc/nixos-config
sudo nixos-rebuild switch --flake .#xana-dell
```

Install it for the next boot without changing the current session:

```zsh
cd /etc/nixos-config
sudo nixos-rebuild boot --flake .#xana-dell
```

These are owner-operated commands for a separately authorized build/deployment;
Stage 1 does not execute them. The documented Bitwarden build blocker remains.

The corrected shell aliases select `/etc/nixos-config` and the configured host:

| Alias | Effect |
| --- | --- |
| `rebuild` | Build and activate this host with `sudo nixos-rebuild switch` |
| `dry-build` | Report required builds with `nixos-rebuild dry-build`; no activation |
| `build-vm` | Build a VM with `nixos-rebuild build-vm`; never activate the host or start the VM |
| `repl` | Open this host in the `nh os repl` configuration REPL |

These aliases take effect only after a future deployment and fresh shell. Use
the explicit commands until then; the currently deployed `build-vm` alias still
has the old unsafe meaning. A REPL is an interactive evaluator: for example,
inspect `config.networking.hostName` before considering any build.

The flake's default command also requires an explicit host and action:

```zsh
nix run --no-write-lock-file /etc/nixos-config -- xana-dell build
```

It accepts `build`, `build-vm`, `repl`, `switch`, `boot` or `test`. Without a host
and action, the wrapper prints usage and exits without invoking `nh`.
`switch`, `boot` and `test` require deployment
authorization. AORUS cannot be selected until its host definition exists.

## Health checks

```zsh
git status -sb
systemctl --failed --no-legend
systemctl --user --failed --no-legend
```

A finished checkpoint should have:

- a clean Git working tree;
- no failed system units;
- no failed user units;
- a successful `xana-dell` build.

## Branch policy

- `main` is the intended authoritative production branch, but currently predates
  the Caelestia/Zen work. Consolidation into `main` is deferred until validation.
- Experimental work belongs on a temporary feature branch.
- A feature branch must build successfully before merging into `main`.
- Stable milestones receive annotated Git tags.

Codex CLI is installed manually through OpenAI's official installer. No AI
services are added to shared profiles or AORUS; the Dell's existing external
Creature Lab/Ollama environment is outside this maintenance scope.

## Recovery

See [`docs/RECOVERY.md`](docs/RECOVERY.md) before repairing a failed build, login screen, or boot configuration.

## License

This repository is distributed under the terms in [`LICENSE`](LICENSE).
