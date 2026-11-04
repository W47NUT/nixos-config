-- Loaded by hypr-vars before upstream registers its bindings. Annotate only:
-- preserve dispatchers, flags, handles and unbind behaviour. No upstream edits.
local labels = {
    kbLauncher = "Shell · Launcher (release Super)",
    kbSession = "Session · Session menu",
    kbShowSidebar = "Shell · Sidebar / desktop controls",
    kbClearNotifs = "Shell · Clear notifications",
    kbShowPanels = "Shell · Show launcher and panels",
    kbLock = "Session · Lock screen",
    kbRestoreLock = "Session · Restore shell and lock",
    kbSleep = "Session · Suspend",
    kbPrevWs = "Workspaces · Previous monitor-local workspace",
    kbNextWs = "Workspaces · Next monitor-local workspace",
    kbPrevWsGroup = "Workspaces · Back 10 monitor-local workspaces",
    kbNextWsGroup = "Workspaces · Forward 10 monitor-local workspaces",
    kbMoveWinToWsNext = "Workspaces · Move window to next monitor-local workspace",
    kbMoveWinToWsPrev = "Workspaces · Move window to previous monitor-local workspace",
    kbMoveWinToWsSpecial = "Workspaces · Move window to special workspace",
    kbMoveWinFromWsSpecial = "Workspaces · Move window from special workspace",
    kbWindowCycleNext = "Windows · Cycle next window",
    kbWindowCyclePrev = "Windows · Cycle previous window",
    kbWindowGroupCycleNext = "Groups · Next window in group",
    kbWindowGroupCyclePrev = "Groups · Previous window in group",
    kbToggleGroup = "Groups · Toggle window group",
    kbUngroup = "Groups · Move window out of group",
    kbGroupLockActive = "Groups · Lock active group",
    kbWindowDecreaseWidth = "Windows · Decrease width",
    kbWindowIncreaseWidth = "Windows · Increase width",
    kbWindowDecreaseHeight = "Windows · Decrease height",
    kbWindowIncreaseHeight = "Windows · Increase height",
    kbMoveWindow = "Windows · Drag window",
    kbResizeWindow = "Windows · Resize window",
    kbCenterWindow = "Windows · Center window",
    kbNormalizeWindow = "Windows · Resize to 55% × 70% and center",
    kbWindowPip = "Windows · Picture in picture",
    kbPinWindow = "Windows · Pin window",
    kbWindowFullscreen = "Windows · Fullscreen",
    kbWindowBorderedFullscreen = "Windows · Maximize (keep borders)",
    kbToggleWindowFloating = "Windows · Toggle floating",
    kbCloseWindow = "Windows · Close window",
    kbSpecialWs = "Special · Toggle special workspace",
    kbSystemMonitorWs = "Special · btop system monitor",
    kbMusicWs = "Special · Spotify",
    kbCommunicationWs = "Special · Vesktop",
    kbTodoWs = "Special · Todo workspace",
    kbTerminal = "Apps · Terminal",
    kbBrowser = "Apps · Zen Browser",
    kbEditor = "Apps · Neovim",
    kbFileExplorer = "Apps · Thunar",
    kbAudioSettings = "Apps · Audio settings",
    kbScreenshot = "Capture · Screenshot",
    kbScreenshotFreeze = "Capture · Freeze and select screenshot",
    kbScreenshotRegion = "Capture · Region screenshot",
    kbRecord = "Capture · Record screen",
    kbRecordSound = "Capture · Record screen with sound",
    kbRecordRegion = "Capture · Record region",
    kbColorPicker = "Capture · Pick color",
    kbMediaToggle = "Media · Play / pause",
    kbMediaNext = "Media · Next track",
    kbMediaPrev = "Media · Previous track",
    kbMediaStop = "Media · Stop",
    kbVolumeMute = "Media · Mute audio output",
    kbClipboard = "Clipboard · History",
    kbClipboardDel = "Clipboard · Delete history entry",
    kbClipboardPasteLatest = "Clipboard · Paste latest entry",
    kbEmoji = "Clipboard · Emoji picker",
}
local function normalise(key)
    local parts = {}
    for part in key:lower():gmatch("[^+%s]+") do parts[#parts + 1] = part end
    local last = table.remove(parts)
    table.sort(parts)
    return table.concat(parts, "+") .. "+" .. (last or "")
end
local fixed = {}
local function add(key, label) fixed[normalise(key)] = label end
-- The upstream wheel chord deliberately performs both actions. Present its
-- combined meaning rather than exposing an internal launcherInterrupt row.
add("SUPER + mouse_up", "Workspaces · Previous monitor-local workspace; interrupt launcher")
add("SUPER + mouse_down", "Workspaces · Next monitor-local workspace; interrupt launcher")
add("SUPER + slash", "Reference · Keyboard shortcuts")
add("SUPER + R", "Apps · Obsidian")
add("SUPER + bracketleft", "Scrolling · Narrower column (configured widths)")
add("SUPER + bracketright", "Scrolling · Wider column (configured widths)")
add("SUPER + A", "Scrolling · Fit active column into view")
add("SUPER + Up", "Workspaces · Previous monitor-local workspace")
add("SUPER + Down", "Workspaces · Next monitor-local workspace")
add("SUPER + SHIFT + Up", "Workspaces · Move window to previous monitor-local workspace")
add("SUPER + SHIFT + Down", "Workspaces · Move window to next monitor-local workspace")
for i = 1, 10 do
    local key = tostring(i % 10)
    add("SUPER + " .. key, "Workspaces · Focus monitor-local workspace " .. i)
    add("SUPER + ALT + " .. key, "Workspaces · Move and follow to monitor-local workspace " .. i)
    add("SUPER + SHIFT + " .. key, "Workspaces · Move silently to monitor-local workspace " .. i)
end
for _, direction in ipairs({ "left", "right" }) do
    add("SUPER + " .. direction, "Scrolling · Focus " .. direction .. " window / column")
    add("SUPER + SHIFT + " .. direction, "Scrolling · Move window " .. direction)
end
add("SUPER + mouse:272", "Windows · Drag window")
add("SUPER + mouse:273", "Windows · Resize window")
add("CTRL + SUPER + SHIFT + R", "Session · Stop Caelestia (release)")
add("CTRL + SUPER + ALT + R", "Session · Restart Caelestia (release)")
add("SUPER + ALT + F12", "Shell · Test notification")
local media = {
    XF86MonBrightnessUp = "Brightness up", XF86MonBrightnessDown = "Brightness down",
    XF86AudioPlay = "Play / pause", XF86AudioPause = "Play / pause",
    XF86AudioNext = "Next track", XF86AudioPrev = "Previous track", XF86AudioStop = "Stop",
    XF86AudioMute = "Mute audio output", XF86AudioMicMute = "Mute microphone",
    XF86AudioRaiseVolume = "Volume up", XF86AudioLowerVolume = "Volume down",
}
for key, label in pairs(media) do add(key, "Media · " .. label) end
local original = hl.bind
hl.bind = function(key, action, opts)
    local flags = {}
    for k, v in pairs(opts or {}) do flags[k] = v end
    if not flags.description and not flags.desc then
        local canonical = normalise(key)
        local description = fixed[canonical]
        if not description then
            local vars = require("variables") -- Overrides have been merged by now.
            for name, label in pairs(labels) do
                local keys = vars[name]
                if type(keys) == "string" then keys = { keys } end
                if type(keys) == "table" then
                    for _, candidate in ipairs(keys) do
                        if candidate ~= "" and normalise(candidate) == canonical then description = label end
                    end
                end
            end
        end
        flags.description = description
    end
    return original(key, action, flags)
end
return {}
