local awful = require("awful")
local s = awful.screen.focused()
local n = tonumber(_G.tgt_ws_nm)

if n and n >= 1 then
    local cur = #s.tags

    if n > cur then
        for i = cur + 1, n do
            awful.tag.add(tostring(i), {
                screen = s,
                layout = awful.layout.layouts[1],
            })
        end
    elseif n < cur then
        for i = cur, n + 1, -1 do
            local t = s.tags[i]
            if t and not t.selected and #t:clients() == 0 then
                t:delete()
            end
        end
    end
end

-- usage: awesome-client "_G.tgt_ws_nm = '13'; dofile('$HOME/Codes/linux-debian-lxde/awesome/set-num-ws.lua')"
