-- Run with Lua and the repository's profiles/caelestia on package.path.
package.path = arg[1] .. "/?.lua;" .. package.path
local received
hl = { bind = function(key, action, opts)
    received = { key, action, opts }
    return "original handle"
end }
package.loaded.variables = {
    kbTerminal = { "SUPER + Return", "SUPER + T" },
    kbTodoWs = "SUPER + R",
    kbGoToWs = "",
}
local found = pcall(require, "shortcut-descriptions")
assert(found, "shortcut description module is missing")
local action = function() end
local flags = { repeating = true }
assert(hl.bind("SUPER + T", action, flags) == "original handle")
assert(received[1] == "SUPER + T" and received[2] == action)
assert(received[3].description == "Apps · Terminal")
assert(received[3].repeating and flags.description == nil)
hl.bind("SUPER + R", action)
assert(received[3].description == "Apps · Obsidian")
hl.bind("SUPER + Down", action)
assert(received[3].description:find("monitor%-local"))
hl.bind("SUPER + SHIFT + 0", action)
assert(received[3].description:find("10") and received[3].description:find("silently"))
hl.bind("SUPER + slash", action, { description = "Reference · Keyboard shortcuts" })
assert(received[3].description == "Reference · Keyboard shortcuts")
hl.bind("SUPER + F13", action)
assert(received[3].description == nil, "unknown bindings must not invent a description")
print("PASS: descriptions follow actual variables; actions, flags and return handles preserved")
