# Caelestia + Hyprland desktops

## Scope and architecture

Both active host definitions import the shared `profiles/caelestia` capability.
Dell defaults to Niri/DMS; AORUS defaults to Hyprland/Caelestia, with Niri available.
See [ARCHITECTURE.md](ARCHITECTURE.md) and [IMPLEMENTATION.md](IMPLEMENTATION.md)
for current composition and validation. Earlier feature results below are historical.

## Before activation (performed by the owner, not by the implementation agent)

1. Use the reviewed revision selected for deployment. Review the diff, preserve
   unfinished work, and keep the previous boot generation.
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

Select **Hyprland** in Dank Greeter's session picker. Dell defaults to Niri; AORUS defaults to Hyprland;
select **Niri** whenever you want the existing DMS environment. Use a full logout
between them; concurrent graphical logins as the same Unix user are unsupported.

On first Hyprland startup, absent Caelestia state is initialized with the bundled
forest wallpaper and the dynamic scheme. Existing scheme state is preserved.
To explicitly enable wallpaper-based colors for pre-existing state:

```sh
caelestia wallpaper -f ~/.local/share/wallpapers/community/forest.png
caelestia scheme set -n dynamic
```

Change wallpapers in the shell or with `caelestia wallpaper -f /path/to/image`.
The picker and hourly rotation use `~/.local/share/wallpapers/community`, which is
seeded with bundled images and can be supplemented with personal downloads.
See [AORUS_DISPLAYS.md](AORUS_DISPLAYS.md) for AORUS's per-output wallpapers,
display settings and shared palette behavior.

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
| Super+M / Super+D | Spotify / Equibop special workspace |
| Super+Shift+S | Drag a region to copy it to the clipboard. Escape cancels. |
| Print Screen | Copy the entire monitor under the pointer to the clipboard |

Native `r-1`/`r+1` and `r~N` selectors skip workspaces owned by other monitors.
They create available workspaces as needed; they do not make fixed global
workspace banks or exactly reproduce Niri's automatic trailing-empty workspace
model. Workspace labels remain Hyprland's global IDs. The shell is seeded with
`perMonitor=true`, `showUnoccupied=false` so it displays actual monitor ownership
rather than synthesizing a global group of empty workspace buttons.

## Discord and screenshots on both hosts

Search for **Equibop** in the application launcher in either session. Its
packaged desktop entry and icon come from the dedicated `nixpkgs-equibop` input,
which pins the verified 3.3.4 build and its runtime dependencies. Caelestia's
Super+D also opens Equibop in the communication workspace. Vesktop's existing
profile (`${XDG_CONFIG_HOME:-~/.config}/vesktop`) remains available if you return
to Vesktop. Equibop keeps its own settings and may prompt you to sign in.

Both Hyprland and Niri use the same two screenshot shortcuts. **Super+Shift+S**
opens Slurp. Drag and release to copy the region, or press **Escape** to cancel
and keep the previous clipboard contents. **Print Screen** copies the monitor
containing the pointer, even when keyboard focus is on another monitor. Paste
the result directly into an application. The shortcut updates the clipboard
after Grim captures a PNG successfully. A failed capture keeps the old clipboard.
If a display disconnects during a region selection, Slurp cancels the selection
because the desktop coordinates may have shifted. Print Screen also cancels
if Slurp's selected monitor disappears before it can return the output name.
The session's clipboard history may retain the image. You can find both actions
in the **Super+/** reference in either session.

The shared desktop profile provides `xana-screenshot`. Hyprland's Print
binding reads the output name with `hl.get_monitor_at_cursor()` and passes it
to the command. For Niri, a small patch to the pinned Slurp release adds `-P`,
which identifies the pointer's output through a transparent Wayland layer
surface. The early Hyprland hook clears the two upstream bindings so the late
hook can register each clipboard action once with its own shortcut description.

Run `python3 -B tests/test-screenshots.py /path/to/xana-screenshot` with
Sway, `swaymsg`, `wtype`, and `wl-clipboard` on PATH to check capture and
output removal in an isolated session. Pass each generated Niri config as
`--niri-config /path/to/config.kdl` with Niri on PATH to check its screenshot
bindings. `tests/verify-caelestia.py` checks the Hyprland registrations.

After activation, check both sessions on each host. Confirm Equibop opens from
the launcher and that Super+D opens or shows it in Hyprland. Paste a dragged
region into a chat draft, cancel a second selection with Escape, and verify the
first image still pastes. On AORUS, put the pointer on a different monitor from
keyboard focus and verify that Print Screen captures only the pointer's monitor.

## Audio on the bar

Click the speaker icon beside the network and Bluetooth indicators to choose the
default output or microphone, change output volume, or mute either device.
Scrolling on the icon adjusts the default output volume wherever the bar places
the speaker. **Open settings** opens Caelestia's native Audio page for
per-application controls. The existing advanced PipeWire mixer remains
available through `pwvucontrol`.

The shared Caelestia package enables the speaker wherever its status icons are
shown, including on existing installations with writable shell preferences. It
uses the current wallpaper palette. After deployment, test click, scroll, device
selection, and both mute buttons on each active display, and confirm the
Bluetooth popup still opens on hover.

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
hook registers the Hyprland viewer toggle exactly once. Niri uses its native
hotkey overlay. A private, session-specific control socket closes the Hyprland viewer;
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
- Palette, wallpaper, and rendered templates live under `$XDG_STATE_HOME/caelestia`.
  The default state directory is `~/.local/state`.
- Kitty uses its own Caelestia config and generated theme include. Live color
  reload addresses only its dedicated Unix sockets; no global PTY recoloring.
  Niri uses its own private runtime sockets and socket-only Kitty control.
- DMS and its wallpaper timer are wanted by/part of `niri.service`, not generic
  graphical/timer targets. The timer no longer pulls in DMS. Session guards and
  a Hyprland-start cleanup prevent a leftover DMS service from competing.
- No separate Caelestia systemd autostart is added. Clipboard watchers and shell
  startup are provided once by the upstream Hyprland start hook. Installed SwayNC,
  Avizo and other personal apps are retained but are not autostarted here.
- GTK CSS/dconf and the shared Niri Fuzzel configuration are deliberately not
  rewritten. Caelestia clipboard/emoji menus use a CLI-only Fuzzel wrapper and
  their own generated theme under `$XDG_STATE_HOME/caelestia/theme`. Shell,
  Hyprland, Kitty and these menus follow the wallpaper palette without competing
  with the working fallback. Existing personal GTK application styling is kept.
- Qt uses qt6ct/Fusion as a NixOS-compatible substitute; Arch QtEngine/Darkly and
  privileged Brave/Papirus-policy recoloring are not enabled. Zen Browser (beta)
  is the Dell default; Brave stays installed with its user data intact. Browser policies under `/etc` remain disabled.

Night light uses Gammastep with a static location in the Nix configuration.
NixOS does not ship Arch's Geoclue demo agent, so that autostart is removed.
Change the coordinates in the Nix adaptation when moving. Sleep shortcut uses suspend, not suspend-then-hibernate;
actual hibernation depends on machine swap/resume setup and is not provisioned.

## Historical implementation validation results

These results describe earlier feature work. References to off-device testing
concern a former builder. The Dell laptop and the installed AORUS desktop are
the two active machines. See [CONSOLIDATION_STAGE1.md](CONSOLIDATION_STAGE1.md)
for the earlier consolidation audit.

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
  repository configuration. That historical target remained blocked at the time; current results are
  recorded separately in IMPLEMENTATION.md.

The dependency has since been replaced; do not interpret the historical diagnostic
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

Zen is installed on both hosts from the pinned beta package, with
`zen-beta.desktop` MIME defaults and `BROWSER`/`DEFAULT_BROWSER=zen-beta`.
Caelestia Super+W and Niri Super+Alt+B select Zen. Brave and its existing profiles
remain installed. The shared Niri template follows the host's browser policy.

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
