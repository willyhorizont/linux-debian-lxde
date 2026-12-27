local awful = require("awful")

local s = awful.screen.focused()
local t = s and s.selected_tag
if not t then return false end

for _, c in ipairs(t:clients()) do
    if c.valid and not c.minimized and not c.skip_taskbar and not c.below and (c.floating or awful.layout.get(s) == awful.layout.suit.floating) then
        return true
    end
end

return false
