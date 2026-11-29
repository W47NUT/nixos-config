# Caelestia + Hyprland on xana-dell

## Scope and architecture

The Caelestia feature history adds `profiles/caelestia`, imported only by
`hosts/x86_64-linux/xana-dell`. Stage 2 extracts the former shared `profiles/xana`
into `profiles/workstation` and its base/development/desktop modules; no Home
Manager is introduced. The retired Lenovo `xana` definition remains temporarily for tests;
AORUS is planned and has no host definition yet. The repository's flake-parts
host discovery is unchanged. Niri remains the default session and Dank Greeter
remains installed.
No installer, pacman, `caelestia install`, or `caelestia update` is needed.

The Dell host owns its unchanged Niri default. DMS/Wallust session isolation now
lives in `profiles/desktop/niri`, while this profile owns Caelestia/Hyprland only.
See [ARCHITECTURE.md](ARCHITECTURE.md) and
[CONSOLIDATION_STAGE2.md](CONSOLIDATION_STAGE2.md) for the structural extraction.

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

1. Use the reviewed revision selected for deployment. Review the diff, preserve
   unfinished work and keep the previous boot generation. Main currently
   predates the Caelestia/Zen work; consolidation waits for validation. Do not
   automatically pull or switch branches in a worktree with unfinished changes.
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
The current picker and hourly random rotation use
`~/.local/share/wallpapers/community`. That collection is manually populated; the
repository does not create it yet. The bundled `xana` collection supplies the
first-start forest image. Provisioning the community directory is deferred;
Stage 1 preserves the current desktop behavior and existing user images. User
images can also be selected by changing `paths.wallpaperDir` in shell settings.

Essential keys:

| Key | Action |
| --- | --- |
| Super (press/release) | Caelestia launcher |
| Super+/ | Searchable keyboard shortcut reference; press again to close |
| Super+Return / Super+T | Kitty, with session-specific dynamic colors |
| Super+W | Zen Browser |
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

## Keyboard shortcut reference

Press **Super+/** (US keyboard: Hyprland keysym `slash`, without Shift) to open
an overlay-layer, centered, searchable reference. Type part of a key, application
or action (for example `Scrolling` or `monitor-local`); use arrows to browse.
**Escape**, **Super+/** again, or **Enter** dismisses it. Selecting a row never
executes its action. The reference includes scrolling column widths/fit,
monitor-local workspace focus/moves, apps, shell controls, capture, groups,
clipboard and media keys.

The locked Caelestia shell's shortcut daemon/IPC interfaces and CLI were checked:
there is no built-in shortcut-reference viewer. Hyprland exposes registered
bindings through `hyprctl -j binds` but does not provide a reference UI. This
implementation therefore reuses the existing Fuzzel dmenu interface and
Caelestia-generated Fuzzel palette, rather than adding another shell/application
framework or patching upstream QML. Rounded corners, readable monospace key
columns, category labels and search highlighting use the wallpaper colors.
Colors are read when opening; reopen after changing the palette. Before the
first palette is generated, Fuzzel's default colors are the fallback.

`caelestia-shortcuts` queries the **live compositor**, not a separately maintained
list of chords. `shortcut-descriptions.lua`, loaded by the early `hypr-vars.lua`
hook, adds descriptions to actual `hl.bind` registrations without changing their
actions, flags or handles. Upstream labels follow the resolved `variables` table;
the Xana overrides describe scrolling and local-workspace semantics. Future
unlabelled bindings still appear with their raw dispatcher/argument; add semantic
labels to the helper when introducing new Lua callbacks. The upstream wheel
chords both navigate workspaces and interrupt the launcher; identical rows are
coalesced with that combined meaning. The late `hypr-user.lua`
hook registers the toggle exactly once. No upstream source or Niri/DMS bindings
are changed. A private, session-specific control socket closes only this viewer;
there is no broad `pkill fuzzel`. Fuzzel itself permits only one menu per Wayland
display: dismiss an existing clipboard/emoji menu before opening the reference.

Within the actual Hyprland session, inspect without opening a window:

```sh
caelestia-shortcuts --list
hyprctl -j binds | jq '.[] | select(.modmask == 64 and .key == "slash")'
```

The command refuses to run outside a Hyprland instance. There is no persistent
viewer daemon, global Fuzzel configuration write or laptop activation hook.

### Reference validation

```sh
python3 tests/test-shortcuts.py
lua tests/shortcut-descriptions.lua profiles/caelestia
python3 tests/verify-caelestia.py
```

The extended integration test builds the packaged viewer, runs the actual pinned
Hyprland Lua parser and records registrations while forwarding them unchanged.
It checks all 137 registrations across 135 configured chords have descriptions
and that Super+slash has exactly one registration (before deduplication). It also
checks native workspace selectors and the existing host/fallback, PAM and
palette-generation invariants.

An optional real-UI smoke test uses **test-only** Sway/pixman and wtype on an
isolated headless output; neither is added to the NixOS profile:

```sh
CAELESTIA_TEST_SWAY="$(nix build --no-link --print-out-paths --impure --expr '(builtins.getFlake (toString ./.)).inputs.nixpkgs.legacyPackages.x86_64-linux.sway-unwrapped')/bin/sway" \
CAELESTIA_TEST_WTYPE="$(nix build --no-link --print-out-paths --impure --expr '(builtins.getFlake (toString ./.)).inputs.nixpkgs.legacyPackages.x86_64-linux.wtype')/bin/wtype" \
CAELESTIA_TEST_FUZZEL="$(nix build --no-link --print-out-paths --impure --expr '(builtins.getFlake (toString ./.)).inputs.nixpkgs.legacyPackages.x86_64-linux.fuzzel')" \
python3 tests/verify-caelestia.py
```

During earlier feature validation, flake evaluation, component builds, unit tests, the real Lua
parser and generated-theme validation passed. Real Fuzzel launch and private
socket/Escape/Enter dismissal were exercised under headless Sway, not on the laptop.
A historical headless Hyprland launch on a former off-device test builder
failed because that environment lacked the required GPU/GBM setup; those checks
did not establish live Hyprland IPC or physical Super+/ dispatch.
The full system build was retried but stopped at the execution time limit while
building the same inherited Bitwarden derivation documented below; a complete
system build is not claimed. Nothing was deployed or activated.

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
  privileged Brave/Papirus-policy recoloring are not enabled. Zen Browser (beta)
  is the Dell default; Brave stays installed with its user data intact. Browser policies under `/etc` remain disabled.

Night light uses Gammastep with a static approximate Seminole, FL position (the
owner's current location), avoiding dependence on location-provider availability.
NixOS does not ship Arch's Geoclue demo agent, so that autostart is removed.
Change the coordinates in the Nix adaptation when moving. Sleep shortcut uses suspend, not suspend-then-hibernate;
actual hibernation depends on machine swap/resume setup and is not provisioned.

## Historical implementation validation results

These results describe earlier feature work, not tests rerun during Stage 1.
References below to off-device testing concern a former builder; there is no
active VPS or server. Current infrastructure consists only of the Dell laptop
and the AORUS desktop awaiting NixOS installation. See
[CONSOLIDATION_STAGE1.md](CONSOLIDATION_STAGE1.md) for current evaluation-only checks.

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
- Open Super+/, search for scrolling/workspace shortcuts, close with Escape and
  Super+/ again; verify wallpaper colors and readable sizing on each output.
- Test two displays: Super+Up/Down on one must leave the other unchanged; also
  test numeric bindings, window moves, plugging/unplugging and scaling.
- Test PipeWire volume/media, NetworkManager, Bluetooth, brightness, DDC and power
  profile controls. External-monitor DDC requires hardware support.
- Test Zen screen sharing/file chooser through Hyprland portals and confirm
  Niri's existing GNOME portal still works after switching back.

Automated headless checks cannot certify these hardware/session behaviors.
See `RECOVERY.md` for generation rollback and TTY recovery.

### Dell Zen Browser migration

Zen is installed only on `xana-dell` from `zen-browser-flake`'s default/beta
package. The pinned package defines `zen-beta.desktop`. Both `BROWSER` and
`DEFAULT_BROWSER` are `zen-beta` on the Dell; the Lenovo keeps Brave. Caelestia's
Super+W and Niri's Super+Alt+B launch Zen on the Dell. The shared Niri config is
rendered using each host's browser setting; all other bindings are unchanged.
Brave stays installed, and its profiles and user data are untouched.

Nix syntax checks, lockfile scope checks, and full Dell system derivation
evaluation passed historically on a former off-device test builder. Targeted
evaluation confirmed the Dell MIME defaults and the retained retired Lenovo
target's Brave defaults with no Zen package installed.

After rebuilding the Dell and logging into a fresh session, check:

```sh
printf '%s\n' "$BROWSER" "$DEFAULT_BROWSER"
command -v zen-beta
ls /run/current-system/sw/share/applications/zen-beta.desktop
xdg-mime query default x-scheme-handler/http
xdg-mime query default x-scheme-handler/https
xdg-mime query default text/html
xdg-mime query default application/xhtml+xml
xdg-open https://example.com
```

The MIME queries should return `zen-beta.desktop`. Existing per-user
`~/.config/mimeapps.list` or desktop-specific MIME settings can override the
system defaults; check those if a query still returns Brave. Test both browser
shortcuts, HTML file opening, portals/screen sharing, and that Brave still opens
its existing profile. That historical off-device validation did not establish
Dell activation or graphical behavior. No such builder is part of the current
infrastructure.
