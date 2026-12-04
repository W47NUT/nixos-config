-- Loaded after the complete pinned upstream Caelestia Lua configuration.
hl.bind("SUPER + slash", hl.dsp.exec_cmd("caelestia-shortcuts"))
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("xana-screenshot region"), {
    description = "Capture · Copy region to clipboard (Esc cancels)",
})
hl.bind("Print", function()
    local monitor = hl.get_monitor_at_cursor()
    if monitor then
        local output = "'" .. monitor.name:gsub("'", "'\\''") .. "'"
        hl.exec_cmd("xana-screenshot monitor " .. output)
    end
end, {
    description = "Capture · Copy monitor under cursor to clipboard",
})
-- Share one collection between the shell picker and CLI random-wallpaper actions.
hl.env("CAELESTIA_WALLPAPERS_DIR", os.getenv("HOME") .. "/.local/share/wallpapers/community")
hl.config({
    general = { layout = "scrolling" },
    scrolling = {
        column_width = 0.5,
        explicit_column_widths = "0.35, 0.5, 0.65, 1.0",
        follow_focus = true,
    },
})

hl.bind("SUPER + bracketleft", hl.dsp.layout("colresize -conf"))
hl.bind("SUPER + bracketright", hl.dsp.layout("colresize +conf"))
hl.bind("SUPER + A", hl.dsp.layout("fit active"))

-- Hyprland's native r selectors skip workspaces owned by other monitors,
-- including uncreated workspaces bound to another output by workspace rules.
-- Unlike +1/-1 they do not pull another monitor's workspace into focus.
hl.bind("SUPER + Up", hl.dsp.focus({ workspace = "r-1" }), { repeating = true })
hl.bind("SUPER + Down", hl.dsp.focus({ workspace = "r+1" }), { repeating = true })
hl.bind("SUPER + SHIFT + Up", hl.dsp.window.move({ workspace = "r-1" }))
hl.bind("SUPER + SHIFT + Down", hl.dsp.window.move({ workspace = "r+1" }))
for i = 1, 10 do
    local key = tostring(i % 10)
    local ws = "r~" .. i
    hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = ws }))
    hl.bind("SUPER + ALT + " .. key, hl.dsp.window.move({ workspace = ws }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = ws, follow = false }))
end
-- Caelestia's default special-workspace app launchers hard-code foot and
-- Todoist. Keep the UI actions, but use installed personal applications.
hl.unbind("SUPER + R")
hl.bind("SUPER + R", hl.dsp.exec_cmd("obsidian"))
