# Stage 2 shared configuration extraction

Historical record: this describes the accepted stage at its checkpoint. For the
current implementation and validation, see [IMPLEMENTATION.md](IMPLEMENTATION.md).

## Starting checkpoint

Stage 1 was reviewed against `CONSOLIDATION_STAGE1.md`: exactly its 11 tracked
paths and two new documentation/instruction files were included. The backup was
excluded. The approved local checkpoint is:

```text
dace9e47871b98058991c45e42f25783f59d0451
chore: establish Stage 1 repository foundation
```

It is a child of `9003c23` on `maintenance/stage1-foundation`. No push, merge,
rebase, history rewrite, branch deletion or stash deletion was performed.
Stage 2 remains uncommitted for review.

## Structural changes

| Location | Responsibility |
| --- | --- |
| `profiles/workstation/default.nix` | Compose base, development, desktop and Niri |
| `profiles/base/default.nix` | Account basics, locale, Nix, networking, SSH/Tailscale, documentation, audit |
| `profiles/development/default.nix` | Existing editor/shell/tools, aliases and Docker |
| `profiles/development/atomicVim.nix` | Relocated, unchanged editor language configuration |
| `profiles/desktop/default.nix` | Existing applications, audio/Bluetooth, portals and customization |
| `profiles/desktop/fonts.nix` | Existing font policy, including its evaluation limitation |
| `profiles/desktop/niri/default.nix` | Niri/greeter, rendered config and DMS/Wallust lifecycle |
| `profiles/desktop/niri/dms/` | Relocated DMS customization and unchanged visual JSON |
| `profiles/desktop/zen.nix` | Zen package, environment and MIME policy extracted from Dell |

Dell explicitly imports workstation, Caelestia and Zen capabilities. Its default
session and existing monitor block are host-owned. The shared Niri template
renders the same text. The retired Lenovo retains a small `profiles/xana`
compatibility import and its previous monitor/session settings until retirement.

Caelestia retains its shell, Lua, templates, keybindings and rotation. Niri
service-scoping declarations moved to Niri integration, preserving conditions.
Repeated attribute prefixes were grouped. Dell's redundant Tailscale enable line
was removed because shared base configuration enables it.

No new GPU/gaming implementation, AORUS hardware, Home Manager, framework, AI
package/service or CUDA setting was added. Software removals, graphics changes,
wallpaper-directory provisioning, Kitty control, Zsh ownership and dependency/
security remediation remain separate work.

## Verification

Evaluation-only comparisons against `dace9e4` passed for both `xana-dell` and the
retained `xana` target, with no changed selected fields after documented
normalization. Coverage includes hostname/state/platform, aliases/environment,
account, package/font inventories and priorities, filesystems/boot, selected
services/timers, desktop/portal/MIME, security and rendered Niri configuration.
No failed NixOS assertions were found.

Dell's rendered Niri text is byte-for-byte identical to Stage 1. The installed
Niri parser accepted both hosts' rendered configurations in isolated temporary
homes. AtomicVim still precedes plain Neovim. Wallust and wallpaper-rotation
ExecStart values are unchanged. Some system-package and tmpfiles declarations
change order with module extraction; inventories, duplicate counts, priorities
and selected editor precedence are preserved. Not every build-time file collision
is certified by this comparison.

Moved AtomicVim configuration and DMS visual JSON match checkpoint bytes.
Hardware files, lockfile, Lua/keybindings, templates, wallpaper assets, Btop and
the Stage 1 command wrapper are preserved. No live configuration, personal files
or Docker/Creature Lab/Ollama state was changed.

Nix parsing, read-only formatting, Statix and Deadnix passed on changed profile/
host/snapshot modules. Python sources parsed without bytecode generation. The
four existing shortcut unit tests passed after permitting their temporary Unix
socket outside the sandbox; they did not contact the desktop. Documentation
fences, shell-example syntax, local links and `git diff --check` passed.
Preservation checks confirmed the checkpoint/refs, empty index, stash, backup,
lockfile and running generation 32 remain unchanged during Stage 2.
All 25 current Nix sources passed parsing. Existing Caelestia/fallback assertions
also passed with system-derivation fields omitted, reporting Hyprland `0.55.4`
and portal `1.3.12`.

```sh
python3 -B tests/compare-workstation.py --baseline dace9e4 --host xana-dell
python3 -B tests/compare-workstation.py --baseline dace9e4 --host xana
```

These use disposable copies and `nix eval --offline` with `--no-write-lock-file
--option allow-import-from-derivation false`. Hashes and unordered inventories
are normalized. No full system build or build-producing integration script ran.
Successful builds, activation, login, suspend, gaming and graphics are not claimed.

## Outstanding issues and next step

- Complete system evaluation still needs realization of the font-file derivation
  used by `builtins.readFile (pkgs.fetchurl ...)`. Font policy, URL and hash are
  preserved; builds stay disabled. Full system-derivation evaluation is not claimed.
- The historical Bitwarden Desktop build failure and `electron-39.8.10` exception
  remain unresolved. No dependency change or package exclusion bypasses them.
- Physical Dell sessions/hardware were not exercised. Main consolidation,
  retired-host removal and AORUS implementation remain pending.

Review this structural change before committing Stage 2. Next, propose targeted
font-evaluation and Bitwarden remediation separately, then perform authorized
validation. AORUS NVIDIA/gaming and installer-generated hardware support follow
with coordinated host-inventory/tests, ending with exactly `xana-dell` and
`aorus`. Installation and storage operations remain separately authorized;
the SanDisk is never an installation target.
