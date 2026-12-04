# Diagnose Battle.net and WoW startup on AORUS

## Current launch path

The **Battle.net** application entry runs
`env LUTRIS_SKIP_INIT=1 lutris lutris:rungameid/1`. Lutris 0.5.23 resolves
game ID 1 to the installed Wine entry for Battle.net. The Lutris package
provides its own Python and the FHS environment for the launcher, including
32-bit and 64-bit Vulkan driver discovery. The desktop entry skips Lutris's
runtime update step. UMU can still resolve the latest Proton version.

Battle.net has **Enable Feral GameMode** off and inherits **GE-Proton (Latest)**
through UMU. Local UMU is 1.4.4, and both GE-Proton11-15 and GE-Proton11-16
are present. The successful and flickering comparison launches both used
GE-Proton11-16, verified from the live WoW processes.
Changing Proton versions can update the existing prefix.
[Lutris Wine runner](https://github.com/lutris/lutris/blob/v0.5.23/lutris/runners/wine.py)
· [Lutris UMU integration](https://github.com/lutris/lutris/blob/v0.5.23/lutris/util/wine/proton.py)

The running Hyprland 0.55.4 session uses XWayland 24.1.13 and NVIDIA
595.71.05. All three monitors were active at their saved native modes.
VRR and direct scanout were off in the observed session, with no game
running. The AORUS Lua sets the initial cursor output and workspace 1 to
`DP-2`.

## WoW startup rule

Before the correction, healthy WoW windows opened tiled. A flickering window
opened floating. Its X11 connection briefly advertised a fixed size, requested
coordinates that placed the window off-screen on the Dell, and repeatedly sent
maximize requests. Hyprland 0.55.4 toggles the maximized state on each request.
[Hyprland maximize handler](https://github.com/hyprwm/Hyprland/blob/a0136d8c04687bb36eb8a28eb9d1ff92aea99704/src/desktop/view/Window.cpp#L1240-L1246)

The [AORUS Hyprland configuration](../hosts/x86_64-linux/aorus/hyprland.lua)
starts the XWayland window with initial class `wow.exe` and initial title
`World of Warcraft` tiled and ignores its client maximize requests. Super+F
remains available for fullscreen. Battle.net uses a different class.

After activation, check that WoW stays on-screen through character selection,
Super+F works, and Alt+Tab can reach Battle.net and return to WoW on the same
workspace. These desktop checks are pending. If startup regresses, capture
the first map before moving the game.

Hyprland tracks two fullscreen states. In the earlier snapshot,
`fullscreen: 0` means the compositor applied no fullscreen state.
`fullscreenClient: 1` means the client-side state was maximized.
The two values can differ. Caelestia Game Mode adjusts compositor
effects and is independent of Feral GameMode and the game's display mode.
[Hyprland 0.55 window rules](https://wiki.hypr.land/0.55.0/configuring/basics/window-rules/)
· [Hyprland 0.55.4 IPC](https://github.com/hyprwm/Hyprland/blob/v0.55.4/src/debug/HyprCtl.cpp)

## Compare two launches

1. Open a terminal on the third display. Keep the three modes, the game's
   display settings, the runner, and both GameMode settings fixed. Quit WoW
   and Battle.net normally before each run.
2. In trial A, launch **Battle.net** from Caelestia and click **Play** while
   Battle.net is on the G3223D (`DP-2`). In trial B, use the same launcher
   and move Battle.net to the Acer (`DP-1`) before clicking **Play**.
3. Run the snapshot below before **Play**, during flicker or loss of focus,
   and at character selection. If moving WoW restores the window, take a
   snapshot just before and after the move. Capture the failure before
   testing **Super+F** or changing any game option. Note the trial, which
   screen showed the game, and what you saw.

 ```sh
 date -Is
 hyprctl -j clients | jq '[.[] |
   select([.class,.initialClass,.title] | map(. // "") | join(" ") |
          test("battle\\.net|wow|warcraft"; "i")) |
   {address,pid,class,initialClass,xwayland,mapped,hidden,visible,acceptsInput,
    monitor,workspace:.workspace.id,at,size,fullscreen,fullscreenClient,
    tags,focusHistoryID}]'
 hyprctl -j monitors | jq '[.[] |
   {id,name,width,height,refreshRate,vrr,focused,workspace:.activeWorkspace.id,
    directScanoutTo,activelyTearing}]'
 ps -eo pid,ppid,comm |
   awk 'tolower($3) ~ /^(umu-run|wine(64)?(-preloader)?|wineserver(64)?|battle\.net\.exe|wow(-64)?\.exe)$/'
 ```

4. With the matching process alive, check Lutris's game log for the
   `umu-run` invocation and the line naming GE-Proton. If the log omits the
   version, substitute the actual process ID below and compare the final
   path components of the returned Proton paths. Keep raw logs and full
   process environments local.

 ```sh
 pid=1234
 tr '\0' '\n' < "/proc/$pid/environ" |
   awk -F= '/^(PROTONPATH|STEAM_COMPAT_TOOL_PATHS|DISPLAY|WAYLAND_DISPLAY)=/ {
     sub(/^.*\//, "", $2); print $1 "=" $2
   }'
 ```

5. If WoW stays inaccessible, record the last snapshot before using
   **Stop** in Lutris. Check which game and launcher processes remain.
   Battle.net is configured to stay open, so its continued presence
   alone does not identify what happened to the WoW process.

| Pattern in the two trials | What to check next |
| --- | --- |
| WoW stays mapped but loses visibility or moves workspace | Confirm the monitor and focus change before testing a narrow per-game placement rule. |
| WoW stays alive with no mapped window | Check the Battle.net-to-WoW handoff and Wine window lifecycle. |
| WoW exits | Check Lutris's per-game log and the resolved runner. |
| Window state stays stable while flicker tracks a monitor or presentation state | Compare one windowed-fullscreen or borderless test on that output. Keep the driver and modes fixed. |
