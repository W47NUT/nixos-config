# Repository architecture

`hosts/default.nix` explicitly exports exactly `xana-dell` and `aorus`. For two
known x86_64 workstations, explicit composition is easier to review than directory
discovery and unused custom flake outputs. Flake-parts remains; no Home Manager or
new deployment framework is introduced. The supported flake system is x86_64-linux.

| Location | Responsibility |
| --- | --- |
| `flake.nix`, `flake.lock` | Pinned inputs, package/dev-shell/check outputs |
| `hosts/x86_64-linux/xana-dell/` | Original hardware, storage, boot, stateVersion, monitor block, Niri default |
| `hosts/x86_64-linux/aorus/default.nix` | Direct software and captured-hardware imports |
| `hosts/x86_64-linux/aorus/hardware-configuration.nix` | Unmodified installer capture: actual ext4 root/EFI UUIDs, storage modules, Intel KVM/microcode, no swap |
| `hosts/x86_64-linux/aorus/configuration.nix` | Desktop composition, firmware, boot policy and new-install stateVersion |
| `profiles/workstation/` | Base + development + common desktop + Niri/DMS |
| `profiles/base/` | Account, locale, Nix, NetworkManager, SSH, Tailscale, audit |
| `profiles/development/` | Docker, editor, shell, Python 3, T3 Code and maintenance commands |
| `profiles/desktop/` | Audio, Bluetooth, applications, fonts, portals, Ranger and optional Zen |
| `profiles/caelestia/` | Hyprland/Caelestia shell, Lua, shortcuts, themes and rotation |
| `profiles/nvidia/` | Kernel-matched NVIDIA driver, modesetting and 64/32-bit acceleration |
| `profiles/gaming/` | Steam/Proton GE, host-selected Lutris, XIVLauncher, GameMode, MangoHud, Winetricks |
| `packages/bitwarden-desktop/` | Hash-pinned official OSS release with its matching Electron runtime |
| `packages/default/`, `packages/vuln/` | Explicit rebuild wrapper and vulnerability inspection |
| `dotfiles/`, `assets/` | Maintained application customization and shared Xana visual assets |
| `tests/` | Host/security assertions, build-only AORUS fixture, comparison and desktop integration |

Both hosts import the same Caelestia and Zen profiles. Dell retains its original
hardware file and stateVersion; AORUS uses its own storage and [Hyprland monitor rules](AORUS_DISPLAYS.md).
AORUS has no PRIME setup because the 12900KF has no integrated GPU. No monitor
connector, filesystem UUID, root partition or swap/resume device is guessed.
AORUS stateVersion 26.05 is chosen for a new installation using the pinned release.

The shared Caelestia profile explicitly exports only the native `hyprland.desktop`
and optional `niri.desktop` session entries. The pinned Hyprland package also ships
`hyprland-uwsm.desktop`, even with NixOS UWSM disabled; exporting the whole package
made that unsupported launch path selectable in DMS Greeter. A small session-only
derivation copies the native desktop entry without changing compositor binaries.
These are the two supported sessions for these two machines; adding another
compositor would require updating this explicit session list. See
[AORUS_LOGIN_FIX.md](AORUS_LOGIN_FIX.md) for live evidence and deployment.

The real AORUS target directly imports the installer-generated hardware captured
on 2026-11-29. Its ext4 root and vfat `/boot` use the actual UUIDs; there is no
encryption or swap. The temporary missing-hardware assertion is removed. The preflight fixture
imports the same software composition with a temporary-memory root and disabled
bootloader, solely to build its closure. It is not a third exported host and must
never be installed. Installation validation builds the real AORUS target.

Niri's shared KDL template receives Dell's unchanged output block; AORUS initially
uses automatic display configuration. XWayland Satellite supplies X11 applications
without forcing DISPLAY=:0. DMS/Wallust are scoped to Niri; Caelestia starts through
Hyprland's upstream hook. Wallpaper rotation and shell selection share the
writable `community` collection, seeded non-destructively with bundled wallpapers.

Store-backed configuration is immutable. Generated themes, btop settings/logs,
DMS settings and Caelestia state need writable home directories. `C` tmpfiles rules
seed absent files; they preserve existing user choices. `L+` rules own named links;
move conflicting personal files aside before deployment rather than discarding them.
Kitty control uses private runtime sockets for each session, with socket-only access.

Dedicated AI capabilities are absent from shared/AORUS configuration, and CUDA is
not globally enabled. Docker and ordinary NVIDIA driver libraries remain available.
T3 Code is a desktop client. Its package includes the desktop entry and icon.
It shares the already-pinned Nixpkgs revision used by Equibop. Python 3 comes
from the hosts' stable Nixpkgs. The separately installed Codex CLI and its user
configuration stay outside the system generation. Disable the T3 Code package's
bundled Codex option so the launcher uses the existing user installation.
The Dell's independently managed Creature Lab/Ollama installation is not imported,
removed or reconfigured. Package/service assertions guard AORUS's intended boundary.

The former host and compatibility import are removed. Unused Waybar layouts and
copied Ranger reference implementations are removed; Ranger retains its hidden filter, Kitty previews and Dracula theme, with maintained
package-supplied bindings, commands and preview paths. Optional
applications are retained where their removal would need a separate usage decision.

`main` is the authoritative shared source. AORUS runs the native-session fix,
has an editable checkout synchronized with main, and has the transferred
community wallpaper collection. See [SYNCHRONIZATION.md](SYNCHRONIZATION.md)
for the transfer record. Generated desktop state and per-machine monitor
settings remain outside bulk synchronization.
