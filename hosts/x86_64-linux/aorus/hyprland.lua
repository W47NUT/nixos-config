
-- nwg-displays writes both formats. This session consumes only its Lua output.
local monitor_file = os.getenv("HOME") .. "/.config/hypr/aorus-monitors.lua"
local saved = io.open(monitor_file, "r")
if saved then
    saved:close()
    dofile(monitor_file)
end

hl.config({ cursor = { default_monitor = "DP-2" } })
hl.workspace_rule({ workspace = "1", monitor = "DP-2", default = true })

hl.window_rule({
    match = {
        xwayland = true,
        initial_class = "^wow[.]exe$",
        initial_title = "^World of Warcraft$",
    },
    tile = true,
    suppress_event = "maximize",
})
