# AORUS displays in Hyprland

The reseed layout matches the arrangement saved on AORUS at 100% scale. The LG
sits above the Dell, and the Dell and Acer are bottom-aligned. Position is the
top-left corner in compositor pixels. The current saved layout takes precedence.

| Display | Output | Mode | Position |
| --- | --- | --- | --- |
| LG Ultrawide, top | HDMI-A-1 | 2560×1080 at 74.99 Hz | 0, 0 |
| Dell G3223D, bottom left | DP-2 | 2560×1440 at 165.08 Hz | 0, 1080 |
| Acer V277, bottom right | DP-1 | 1920×1080 at 100 Hz | 2560, 1440 |

Live Hyprland reported these as the active native modes and highest advertised
refresh rates at their respective native resolutions. The default cursor output and workspace 1 are on the G3223D. This
gives it a stable place to launch games while keeping Hyprland's normal
focus-based placement. Focus the Dell and launch the game there. Use the game's
display selector when offered or move its window to the Dell before fullscreen.
**Super+F** requests native fullscreen on the current output. Other displays
remain usable. Hyprland has no Windows-style global primary setting that every
Wayland, XWayland and Wine application must honor.

## Display Settings

Open **Display Settings** from the Caelestia launcher or run `aorus-displays`.
Drag the display rectangles to match your desk. Select a rectangle to set its
mode and scale. Apply and choose **Keep** if the result is usable. **Restore**
and the confirmation timeout put back the previous files and reload Hyprland.
An empty file stays empty, and a file created by the rejected layout is removed.

The packaged nwg-displays 0.4.3 already generates both `*.conf` and `*.lua`.
The previous Caelestia entry point loaded neither output file. Hyprland 0.55.4
also interprets `hyprctl dispatch` arguments as Lua in this session, while the
utility still submitted legacy DPMS commands. AORUS now loads the generated Lua
after the upstream configuration, adapts DPMS to the native dispatcher, and
explicitly reloads Lua on restore. Its wrapper uses `aorus-monitors.lua` and
`aorus-monitors.conf` under `~/.config/hypr`, so previous attempts at
`monitors.lua` and `monitors.conf` are left alone. Hyprland reads the Lua file.
User tmpfiles seed the Lua file once from the AORUS baseline. Subsequent saves
survive rebuilds and logins. Workspace assignment and wallpaper controls in
nwg-displays are disabled for this launcher, since those are owned by the AORUS
Hyprland rules and Caelestia.

## Monitor Wallpapers

Open **Monitor Wallpapers** or run `aorus-wallpapers`. Choose a connected
display, then choose an image. The file chooser starts in
`~/.local/share/wallpapers/community`, including its transferred subdirectories.
The existing Caelestia wallpaper picker, preview and CLI still control the
G3223D wallpaper and the shared theme. The LG and Acer start with separate
bundled images and store their selections in
`~/.local/state/caelestia/wallpaper/outputs/` (or the equivalent under
`XDG_STATE_HOME`). Caelestia watches those paths and uses its existing wallpaper
renderer for each desktop and wallpaper-based lock background.

The existing hourly user timer picks separately for each connected AORUS
display. It avoids both the current image and other active displays' images
when the collection is large enough. Identical copies count as one image.
Disconnected displays retain their
selections. The timer runs only in the active Hyprland session. The Dell laptop
retains its existing global picker and rotation.

The pinned shell has a single `Colours` singleton and the CLI generates one
`scheme.json` and one set of templates. Caelestia widgets, Hyprland borders, Kitty
and the custom Fuzzel menus therefore share the G3223D's dynamic palette. Changing
the LG or Acer image leaves that palette alone. Running extra shell instances
would duplicate shell services and still leave shared templates and application
colors global. Screen-specific Caelestia settings continue to control which shell
components appear on each display.

To trigger independent rotation immediately from the Hyprland session, run:

```zsh
systemctl --user start caelestia-wallpaper-rotate.service
systemctl --user list-timers caelestia-wallpaper-rotate.timer
```

This invokes the same one-shot service as the hourly timer. The last observed
scheduled run succeeded and updated all three distinct wallpaper paths.

## Verify after deployment

Use [the workstation deployment procedure](AORUS_INSTALL.md#deploy-the-reviewed-workstation)
and log in to Hyprland.

1. Run `hyprctl configerrors` and confirm it is empty. Run
   `hyprctl monitors` and check all three positions and modes. Move the pointer
   across the upper and lower edges and confirm each screen's Caelestia bar,
   workspace controls and launcher respond.
2. Move one screen slightly in **Display Settings**, apply, and choose **Restore**.
   Repeat and let the timer expire. Confirm the old arrangement returns both
   times. Apply a valid layout and keep it, then log out and back in to confirm
   it persists. For fractional scaling, use a value Hyprland accepts for the
   corresponding mode.
3. Pick three different images, including one in a collection subdirectory.
   Check that only the selected display changes. With the dynamic scheme active,
   verify that changing the G3223D updates the shared theme and changing the
   other two keeps it stable. Lock and unlock while viewing all three screens.
4. Run `systemctl --user start caelestia-wallpaper-rotate.service` to exercise the
   next rotation now. Check that each connected image changes and inspect
   `systemctl --user list-timers caelestia-wallpaper-rotate.timer`. Unplug and
   reconnect a secondary display and confirm its saved wallpaper returns.
5. Launch a known Steam or Proton game on the G3223D at native resolution.
   Verify it stays on that output in fullscreen and that focus and input work
   after Alt+Tab. Confirm the two other screens remain available. Log out and
   try Niri/DMS separately if you use the fallback.

To reset a bad layout from a TTY, move `~/.config/hypr/aorus-monitors.lua` to a
new backup filename and log in again so user tmpfiles can seed the baseline.
Alternatively, restore the baseline by copying
`hosts/x86_64-linux/aorus/monitors.lua` from the deployed revision into that
location after moving the old file aside. For system rollback use the retained
previous generation. See [RECOVERY.md](RECOVERY.md).
