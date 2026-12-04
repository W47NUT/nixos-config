# Use Caelestia on Xana

Choose **Hyprland** in Dank Greeter to use Caelestia. This is AORUS's default.
On xana-dell, choose it in place of the default **Niri** session. Log out
fully before changing sessions. Both hosts pin Caelestia Shell 1.0.0. The
AORUS shell and CLI were inspected in the running session.

## Launch an app or find a setting

1. Tap and release **Super**. Type an app name and press **Enter**. Use the
   arrow keys to pick another result or **Escape** to close the launcher.
2. Type `>` to list launcher actions. Try `>calc 2+2`, `>settings`, or
   `>wallpaper ` with a trailing space. Search desktop file IDs with `@i `,
   categories with `@c `, or app keywords with `@k `.
3. In **Nexus → Apps → All apps**, select an app to mark it **Favourite** or
   **Hidden**. Enable fuzzy search in **Nexus → Panels → Launcher** if you
   want broader matches.
4. Press **Super+/** for the searchable shortcut reference. It reports active
   Hyprland binds, including the Xana overrides. Press **Super+/** again to close.

## Copy, capture, and record

| Action | Shortcut |
| --- | --- |
| Pick an item from clipboard history | **Super+V** |
| Copy a dragged region | **Super+Shift+S** |
| Copy the whole monitor under the pointer | **Print Screen** |
| Open Caelestia's native region editor | **Super+Alt+Shift+S** |
| Start or stop a recording | **Ctrl+Alt+R** |
| Start a recording with sound | **Super+Alt+R** |
| Record a region | **Super+Alt+Shift+R** |

Paste a copied capture into an app with **Ctrl+V**. Press **Escape** to cancel a
region capture. The two Xana copy shortcuts work in both Hyprland and Niri.
Clipboard history contains text and images. **Super+Alt+V** deletes a selected
item, and **Super+.** opens the emoji picker.

The native picker can select a window as well as a region. Run
`caelestia shell picker openClip` to use it, or `caelestia screenshot` to capture
the focused monitor with actions to open or save the result. The recorder saves
under **Videos/Recordings**. Open the bottom-edge Utilities panel for recorder
controls or run `caelestia record -p` to pause or resume.

## Move between windows and workspaces

Use **Super+Left/Right** to focus windows or columns. Use **Super+Up/Down** to
change workspace on the focused monitor, and add **Shift** to send a window
there. **Super+1…0** selects one of the first ten available workspaces on that
monitor. Hold **Super+Alt** and press a number to send the current window to it.
Click workspace indicators on the bar to switch by mouse.

**Super+[** and **Super+]** cycle scrolling column widths. **Super+A** fits
the active column into view. **Super+F** toggles fullscreen,
**Super+Alt+F** maximizes, and **Super+Alt+Space** toggles floating.
**Super+D** opens Equibop in a special workspace.
**Super+M** opens Spotify when installed, and **Ctrl+Shift+Escape** opens btop.

## Use the panels, notifications, and audio

- Press **Super+N** for the sidebar and notification history.
  **Ctrl+Alt+C** clears notifications. Turn on **Do not disturb** in Utilities
  to silence popups.
- Open the dashboard at the top edge, or run `caelestia shell drawers toggle dashboard`.
  Use its media controls for apps that expose MPRIS. Select a preferred player
  in **Nexus → Services**.
- Click the speaker on the bar for outputs, microphones, volume, and mute.
  Scroll over the icon to adjust volume. Open **Audio** in Nexus for
  per-app volume, or press **Ctrl+Alt+V** for the PipeWire mixer.
  In this build, the speaker stays visible, and click-to-open requires
  **Popout on hover** to be enabled in the status icon settings.
- Open Utilities at the bottom edge, or run `caelestia shell drawers toggle utilities`.
  The panel includes Wi-Fi, Bluetooth, microphone, wallpaper rotation,
  notifications, recording, and the game and idle controls.
- Press **Super+L** to lock or **Ctrl+Alt+Delete** for session actions.

## Change wallpaper, colors, and gaming controls

Use `>wallpaper ` to browse the community wallpaper folder. Use `>scheme`,
`>variant`, `>random`, `>dark`, or `>light` to change the palette or appearance.
The dynamic scheme derives colors from the selected wallpaper. Xana applies
those colors to Hyprland and its dedicated Kitty and Fuzzel configurations.

On AORUS, open **Monitor Wallpapers** for individual images and use the native
picker to set the shared palette source. See [AORUS displays](AORUS_DISPLAYS.md)
for ownership, file locations, and rotation behavior.

**Keep awake** applies an idle inhibitor. **Game Mode** changes Hyprland
effects such as gaps, blur, animations, and tearing policy. Use either switch
independently. Check status without toggling anything:

```sh
caelestia shell idleInhibitor isEnabled
caelestia shell gameMode isEnabled
caelestia shell notifs isDndEnabled
caelestia shell drawers list
caelestia shell -s
```

Game Mode is a compositor preset. Lutris, UMU, Proton, and the game's own
display mode have their own settings. See [Battle.net and WoW diagnostics](AORUS_WOW_DIAGNOSTICS.md)
for a startup comparison.

Read the pinned upstream [shell settings and IPC](https://github.com/caelestia-dots/shell/blob/bcbb5d5139d5159839c7362d8f4954ccc7dbd67d/README.md),
[CLI commands](https://github.com/caelestia-dots/cli/blob/fdb3e47038c77ec8e7bb6010ffbcae00501d420b/README.md),
and [default shortcuts](https://github.com/caelestia-dots/caelestia/blob/f9c50b542e338d6e426dc872ecf7a2b2932dd721/README.md).
