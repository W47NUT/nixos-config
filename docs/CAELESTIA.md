# Caelestia + Hyprland on xana-dell

## Scope and architecture

This branch adds `profiles/caelestia`, imported only by `hosts/x86_64-linux/xana-dell`.
It does not replace `profiles/xana`, introduce Home Manager, or change the other
`xana` host's desktop selection. The repository's flake-parts host discovery is
unchanged. Niri remains the default session and Dank Greeter remains installed.
No installer, pacman, `caelestia install`, or `caelestia update` is needed.

The official shell flake's `with-cli` package supplies the complete shell, QML
plugin, Quickshell, fonts, helpers and CLI. Its upstream dependency graph is kept
intact for Qt ABI compatibility. The CLI is taken from the shell's own locked
input, not a second independently updated copy. Stable NixOS Hyprland 0.55.4
already has the Lua API and native scrolling layout; no layout plugin is used.

The complete upstream `hypr/` configuration is pinned by the non-flake
`caelestia-dots` input and built with narrowly scoped NixOS adaptations:

- Nix store paths for polkit and keyboard data, a static night-light location
  instead of Arch's Geoclue demo agent, qt6ct instead of Arch QtEngine;
- one Caelestia launch in the upstream compositor-start hook;
- native monitor-relative workspace selectors rather than global +/- offsets;
- vertical arrows reserved for workspace navigation;
- local app/cursor/suspend choices through the upstream Lua override mechanism.

All upstream rules, animations, decoration, groups, input, utilities, shell
shortcuts and gestures remain loaded. Optional upstream browser/editor/Spotify
extension installations are deliberately not applied to personal applications.

## Before activation (performed by the owner, not by the implementation agent)

1. Pull `feat/caelestia-hyprland`. Review the diff and keep the previous boot
   generation. Do not merge to main until desktop tests pass.
2. Back up any existing `~/.config/hypr` and `~/.config/caelestia` directories
   belonging to `w47nut`. This profile declaratively owns upstream Lua files,
   `hypr-vars.lua`, `hypr-user.lua`, `cli.json`, and its dedicated Kitty config.
   Existing regular files/directories at managed symlink locations should be
   moved aside first; do not rely on tmpfiles to migrate arbitrary directories.
3. Build without activation on an appropriate Nix builder:

   ```sh
   nix build --no-link .#nixosConfigurations.xana-dell.config.system.build.toplevel
   python3 tests/verify-caelestia.py
   ```

4. When ready, perform the normal local NixOS boot/switch workflow for
   `.#xana-dell` from README.md. Log out fully and log back in (or reboot), so
   user tmpfiles and new `ydotool`/`i2c` group membership take effect.

No laptop deployment or activation is performed by this repository change.

## First login and daily use

Select **Hyprland** in Dank Greeter's session picker. Niri is still the default;
select **Niri** whenever you want the existing DMS environment. Use a full logout
between them; concurrent graphical logins as the same Unix user are unsupported.

On first Hyprland startup, absent Caelestia state is initialized with the bundled
forest wallpaper and the dynamic scheme. Existing scheme state is preserved.
To explicitly enable wallpaper-based colors for pre-existing state:

```sh
caelestia wallpaper -f ~/.local/share/wallpapers/xana/forest.png
caelestia scheme set -n dynamic
```

Change wallpapers in the shell or with `caelestia wallpaper -f /path/to/image`.
The picker uses the existing `~/.local/share/wallpapers/xana` collection. User
images can be selected by changing `paths.wallpaperDir` in shell settings.

Essential keys:

| Key | Action |
| --- | --- |
| Super (press/release) | Caelestia launcher |
| Super+Return / Super+T | Kitty, with session-specific dynamic colors |
| Super+W | Brave |
| Super+E | Thunar |
| Super+Left / Right | Focus horizontal windows/columns |
| Super+[ / ] | Cycle native column widths |
| Super+A | Fit active column into view |
| Super+Up / Down | Previous/next workspace on the focused monitor |
| Super+Shift+Up / Down | Move window to previous/next monitor-local workspace |
| Super+1…0 | First through tenth available workspace on this monitor |
| Super+Alt+1…0 | Move window to that monitor-local workspace |
| Super+Shift+1…0 | Move silently to that monitor-local workspace |
| Super+PageUp / PageDown, Super+wheel | Monitor-local workspace navigation |
| Super+L | Caelestia lockscreen |
| Super+V | Clipboard history |
| Super+N | Sidebar/desktop controls |
| Ctrl+Alt+Delete | Session menu |
| Super+R | Obsidian (instead of uninstalled Todoist) |
| Ctrl+Shift+Escape | btop special workspace, using Kitty |
| Super+M / Super+D | Spotify / Vesktop special workspace |

Native `r-1`/`r+1` and `r~N` selectors skip workspaces owned by other monitors.
They create available workspaces as needed; they do not make fixed global
workspace banks or exactly reproduce Niri's automatic trailing-empty workspace
model. Workspace labels remain Hyprland's global IDs. The shell is seeded with
`perMonitor=true`, `showUnoccupied=false` so it displays actual monitor ownership
rather than synthesizing a global group of empty workspace buttons.

## State, themes and fallback isolation

- Upstream Lua files are store-backed; `hypr/scheme` is a writable directory and
  `current.lua` is runtime-generated. Never link the entire directory to the store.
- `shell.json` is seeded only when absent and remains writable for interactive
  shell settings. Later rebuilds preserve it; move it aside to reseed defaults.
- Palette/wallpaper/rendered templates live under `~/.local/state/caelestia`.
- Kitty uses its own Caelestia config and generated theme include. Live color
  reload addresses only its dedicated Unix sockets; no global PTY recoloring.
  The existing Niri Kitty/Wallust configuration is unchanged.
- DMS and its wallpaper timer are wanted by/part of `niri.service`, not generic
  graphical/timer targets. The timer no longer pulls in DMS. Session guards and
  a Hyprland-start cleanup prevent a leftover DMS service from competing.
- No separate Caelestia systemd autostart is added. Clipboard watchers and shell
  startup are provided once by the upstream Hyprland start hook. Installed SwayNC,
  Avizo and other personal apps are retained but are not autostarted here.
- GTK CSS/dconf and the shared Niri Fuzzel configuration are deliberately not
  rewritten. Caelestia clipboard/emoji menus use a CLI-only Fuzzel wrapper and
  their own generated theme under `~/.local/state/caelestia/theme`. Shell,
  Hyprland, Kitty and these menus follow the wallpaper palette without competing
  with the working fallback. Existing personal GTK application styling is kept.
- Qt uses qt6ct/Fusion as a NixOS-compatible substitute; Arch QtEngine/Darkly and
  privileged Brave/Papirus-policy recoloring are not enabled. Brave remains the
  default browser, without writing browser policies under `/etc`.

Night light uses Gammastep with a static approximate Seminole, FL position (the
owner's current location), avoiding dependence on location-provider availability.
NixOS does not ship Arch's Geoclue demo agent, so that autostart is removed.
Change the coordinates in the Nix adaptation when moving. Sleep shortcut uses suspend, not suspend-then-hibernate;
actual hibernation depends on machine swap/resume setup and is not provisioned.

## Implementation validation results

- `nix flake check --no-build --keep-going`: passed for x86_64-linux, including
  both NixOS configurations. Existing flake-parts custom-output warnings remain;
  other architectures were not checked.
- Official shell/CLI, adapted dotfiles, Hyprland 0.55.4 and portal 1.3.12: built.
- `python3 tests/verify-caelestia.py`: passed. This exercised the built Lua tree
  through `Hyprland --verify-config` (`config ok`), CLI startup, actual wallpaper
  palette generation and Kitty/Fuzzel template rendering, PAM/source patches,
  host/fallback assertions, and absence of shared GTK/Fuzzel theme writes.
- Final independent static review: no security or logic blockers identified.
- The unmodified full `xana-dell` system build **failed** in the existing
  `bitwarden-desktop-2026.5.0` package's `build:renderer`/Webpack step. The underlying
  renderer failure was not diagnosed to a definitive root cause. Its derivation
  is `/nix/store/75s2zv9ri8d6cldsm8c4v8gdy9n1is6a-bitwarden-desktop-2026.5.0.drv`;
  evaluating main at `e1ce8158cf82f057931651b550836379f6617acd` produced the exact
  same derivation. No package revision, security exception or application removal
  was introduced to bypass this inherited failure.
- A separate, temporary diagnostic evaluation of the complete system with only
  Bitwarden omitted from the user package list **built successfully**, including
  Niri, DMS, Dank Greeter and the Caelestia desktop. This exclusion is NOT in the
  repository configuration. The normal full target remains blocked until the
  existing Bitwarden package can be built or obtained from a suitable cache.

Resolve that package blocker before activation; do not interpret the diagnostic
build as a successful build of the unchanged full target. No configuration was
activated or deployed, and no real graphical or authentication session was tested.

## Desktop acceptance checklist (requires the real laptop)

Keep a recovery TTY available before testing lock/suspend:

- Select both Hyprland and Niri from Dank Greeter; verify logout/login in both
  directions. Confirm `systemctl --user is-active dms.service` is inactive in
  Hyprland and active in Niri. Check no duplicate shell/notification processes.
- Verify `hyprctl configerrors`, launcher, notifications, clipboard text/images,
  screenshot/recording, dynamic wallpaper palette and live Kitty colors.
- Test password unlock, wrong password handling, suspend/resume and lid behavior.
  Fingerprint/Howdy are disabled. PAM routes to the declared NixOS `caelestia`
  service, but a successful build is not proof of successful authentication.
- Test two displays: Super+Up/Down on one must leave the other unchanged; also
  test numeric bindings, window moves, plugging/unplugging and scaling.
- Test PipeWire volume/media, NetworkManager, Bluetooth, brightness, DDC and power
  profile controls. External-monitor DDC requires hardware support.
- Test Brave screen sharing/file chooser through Hyprland portals and confirm
  Niri's existing GNOME portal still works after switching back.

Automated headless checks cannot certify these hardware/session behaviors.
See `RECOVERY.md` for generation rollback and TTY recovery.
