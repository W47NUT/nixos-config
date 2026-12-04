-- Add descriptions through the supported early user hook; no upstream edits.
require("shortcut-descriptions")
local state = os.getenv("XDG_STATE_HOME")
if not state or state == "" then
    hl.env("XDG_STATE_HOME", os.getenv("HOME") .. "/.local/state")
end
return {
    terminal = "kitty --config ~/.config/caelestia/kitty.conf",
    browser = "zen-beta",
    editor = "kitty --config ~/.config/caelestia/kitty.conf -e nvim",
    fileExplorer = "thunar",
    audioSettings = "pwvucontrol",
    cursorTheme = "Bibata-Modern-Ice",
    sleepGestureCmd = "systemctl suspend",
    kbTerminal = { "SUPER + Return", "SUPER + T" },
    -- The late hook registers clipboard-only actions for these chords.
    kbScreenshot = "",
    kbScreenshotFreeze = "",
    -- Replace global numeric/group workspace actions with monitor-local
    -- bindings in hypr-user.lua. The rest of upstream's bindings remain.
    kbGoToWs = "",
    kbGoToWsGroup = "",
    kbMoveWinToWs = "",
    kbMoveWinToWsSilent = "",
    kbMoveWinToWsGroup = "",
}
