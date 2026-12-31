-- If LuaRocks is installed, make sure that packages installed through it are
-- found (e.g. lgi). If LuaRocks is not installed, do nothing.
pcall(require, "luarocks.loader")

-- Standard awesome library
local gears = require("gears")
local awful = require("awful")
require("awful.autofocus")
-- Widget and layout library
local wibox = require("wibox")
-- Theme handling library
local beautiful = require("beautiful")
-- Notification library
package.loaded["naughty.dbus"] = {}
local naughty = require("naughty")
local menubar = require("menubar")
local hotkeys_popup = require("awful.hotkeys_popup")
-- Enable hotkeys help widget for VIM and other apps
-- when client with a matching name is opened:
-- require("awful.hotkeys_popup.keys")

-- Load Debian menu entries
-- local debian = require("debian.menu")
-- local has_fdo, freedesktop = pcall(require, "freedesktop")

-- {{{ Error handling
-- Check if awesome encountered an error during startup and fell back to
-- another config (This code will only ever execute for the fallback config)
if awesome.startup_errors then
    naughty.notify({ preset = naughty.config.presets.critical,
                     title = "Oops, there were errors during startup!",
                     text = awesome.startup_errors })
end

-- Handle runtime errors after startup
do
    local in_error = false
    awesome.connect_signal("debug::error", function (err)
        -- Make sure we don't go into an endless error loop
        if in_error then return end
        in_error = true

        naughty.notify({ preset = naughty.config.presets.critical,
                         title = "Oops, an error happened!",
                         text = tostring(err) })
        in_error = false
    end)
end
-- }}}

-- {{{ Variable definitions
local home = os.getenv("HOME") or ""
-- Themes define colours, icons, font and wallpapers.
beautiful.init(gears.filesystem.get_configuration_dir() .. "themes/xl/theme.lua")
-- beautiful.init(gears.filesystem.get_themes_dir() .. "default/theme.lua")
-- beautiful.init(gears.filesystem.get_themes_dir() .. "gtk/theme.lua")
-- beautiful.init(gears.filesystem.get_themes_dir() .. "sky/theme.lua")
-- beautiful.init(gears.filesystem.get_themes_dir() .. "xresources/theme.lua")
-- beautiful.init(gears.filesystem.get_themes_dir() .. "zenburn/theme.lua")

local widget_hotkeys_popup_path = "/usr/share/awesome/lib/awful/hotkeys_popup/widget.lua"
local f = io.open(widget_hotkeys_popup_path, "r")
if f then
    local src = f:read("*all")
    f:close()
    src = src:gsub(
        "function%(a,b%) return %(a%.mod or ''%)%.%.a%.key<%(b%.mod or ''%)%.%.b%.key end",
        'function(a,b) return (a.description or ""):gsub("<[^>]+>",""):lower() < (b.description or ""):gsub("<[^>]+>",""):lower() end'
    )
    src = src:gsub(
        'markup%.font%(self%.font,%s*modifiers %.%. %(key%.key or ""%) %.%. " "%s*%) %.%. markup%.font%(self%.description_font,%s*key%.description or ""%s*%)',
        'markup.font(self.description_font, (key.description or "") .. " ") .. markup.font(self.font, modifiers .. (key.key or ""))'
    )
    local patched_widget = load(src, widget_hotkeys_popup_path)()
    hotkeys_popup.widget = patched_widget
    hotkeys_popup.show_help = patched_widget.show_help
    hotkeys_popup.add_hotkeys = patched_widget.add_hotkeys
    hotkeys_popup.add_group_rules = patched_widget.add_group_rules
    awful.key.hotkeys_widget = patched_widget.new()
end
local all_groups = {
    "App",
    "I/O",
    "Menu",
    "Run Launcher",
    "Window Manager",
}
for _, g in ipairs(all_groups) do
    hotkeys_popup.widget.add_group_rules(g, { color = "#00ADD8" })
end
local orig_awful_key = awful.key
awful.key = setmetatable({
    new = function(mod, key, press, release, data)
        local d = type(release) == "table" and release or data
        if d and d.description then
            d.description = '<span foreground="#CCFF00">' .. gears.string.xml_escape(d.description) .. '</span>'
        end
        return orig_awful_key.new(mod, key, press, release, data)
    end
}, {
    __index = orig_awful_key,
    __call  = function(_, mod, key, press, release, data)
        local d = type(release) == "table" and release or data
        if d and d.description then
            d.description = '<span foreground="#CCFF00">' .. gears.string.xml_escape(d.description) .. '</span>'
        end
        return orig_awful_key(mod, key, press, release, data)
    end
})

-- This is used later as the default terminal and editor to run.
terminal = "x-terminal-emulator"
editor = os.getenv("EDITOR") or "editor"
editor_cmd = terminal .. " -e " .. editor

-- Default modkey.
-- Usually, Mod4 is the key with a logo between Control and Alt.
-- If you do not like this or do not have such a key,
-- I suggest you to remap Mod4 to another key using xmodmap or other tools.
-- However, you can use another modifier like Mod1, but it may interact with others.
modkey = "Mod4"

key_meta          = "Mod1"
key_super         = "Mod4"
key_control       = "Control"
key_shift         = "Shift"
key_return        = "Return"
key_space         = "space"
key_escape        = "Escape"
key_prtsc         = "Print"
key_tab           = "Tab"
key_grave         = "grave"
key_delete        = "Delete"
key_left          = "Left"
key_down          = "Down"
key_up            = "Up"
key_right         = "Right"
key_slash         = "slash"
key_plus          = "equal"
key_minus         = "minus"
key_pgup          = "Prior" or "Page_Up"
key_pgdn          = "Next" or "Page_Down"
key_bracketleft   = "bracketleft"
key_bracketright  = "bracketright"
key_period        = "period"
key_comma         = "comma"

-- Table of layouts to cover with awful.layout.inc, order matters.
awful.layout.layouts = {
    awful.layout.suit.tile,
    awful.layout.suit.tile.left,
    awful.layout.suit.tile.bottom,
    awful.layout.suit.tile.top,
    awful.layout.suit.spiral.dwindle,
    awful.layout.suit.spiral,
    awful.layout.suit.fair,
    awful.layout.suit.fair.horizontal,
    awful.layout.suit.corner.nw,
    awful.layout.suit.corner.ne,
    awful.layout.suit.corner.sw,
    awful.layout.suit.corner.se,
    -- awful.layout.suit.floating,
    -- awful.layout.suit.max,
    -- awful.layout.suit.max.fullscreen,
    -- awful.layout.suit.magnifier,
}
-- }}}

-- {{{ Menu
-- Create a launcher widget and a main menu
-- myawesomemenu = {
--    { "hotkeys", function() hotkeys_popup.show_help(nil, awful.screen.focused()) end },
--    { "manual", terminal .. " -e man awesome" },
--    { "edit config", editor_cmd .. " " .. awesome.conffile },
--    { "restart", awesome.restart },
--    { "quit", function() awesome.quit() end },
-- }

-- local menu_awesome = { "awesome", myawesomemenu, beautiful.awesome_icon }
-- local menu_terminal = { "open terminal", terminal }

-- if has_fdo then
--     mymainmenu = freedesktop.menu.build({
--         before = { menu_awesome },
--         after =  { menu_terminal }
--     })
-- else
--     mymainmenu = awful.menu({
--         items = {
--                   menu_awesome,
--                   { "Debian", debian.menu.Debian_menu.Debian },
--                   menu_terminal,
--                 }
--     })
-- end

-- mylauncher = awful.widget.launcher({
--     image = beautiful.awesome_icon,
--     menu = mymainmenu,
-- })

-- Menubar configuration
menubar.utils.terminal = terminal -- Set the terminal for applications that require it
-- }}}

-- Keyboard map indicator and switcher
-- mykeyboardlayout = awful.widget.keyboardlayout()

-- {{{ Wibar
-- Create a textclock widget
-- mytextclock = wibox.widget.textclock()

local function create_free_text_widget(opts)
    local pref   = opts.pref   or ""
    local suff   = opts.suff   or ""
    local txt    = opts.txt    or ""
    local val_bg = opts.val_bg or "#000000"
    local val_fg = opts.val_fg or "#FF1493"
    local markup_str = string.format(
        "<span background='#000000' foreground='#00ADD8'>%s</span>" ..
        "<span background='%s' foreground='%s'>%s</span>" ..
        "<span background='#000000' foreground='#00ADD8'>%s</span>",
        gears.string.xml_escape(pref),
        val_bg,
        val_fg,
        gears.string.xml_escape(txt),
        gears.string.xml_escape(suff)
    )
    local tb = wibox.widget {
        markup = markup_str,
        font   = "JetBrains Mono 6",
        align  = "center",
        valign = "center",
        widget = wibox.widget.textbox,
    }
    if opts.cmd_click and opts.cmd_click ~= "" then
        tb:buttons(gears.table.join(
            awful.button({}, 1, function()
                awful.spawn.with_shell(opts.cmd_click)
            end)
        ))
    end
    if opts.tooltip and opts.tooltip ~= "" then
        awful.tooltip {
            objects      = { tb },
            text         = opts.tooltip,
            delay_show   = 0.2,
            bg           = "#000000",
            fg           = "#CCFF00",
            border_color = "#FF1493",
            border_width = 1,
            font         = "JetBrains Mono 8",
        }
    end
    return tb
end

local function create_pango_cmd_widget(opts)
    local tb = wibox.widget {
        markup = "",
        font   = "JetBrains Mono 6",
        align  = "center",
        valign = "center",
        widget = wibox.widget.textbox,
    }
    local tt = awful.tooltip {
        objects      = { tb },
        text         = "",
        delay_show   = 0.2,
        bg           = "#000000",
        fg           = "#CCFF00",
        border_color = "#FF1493",
        border_width = 1,
        font         = "JetBrains Mono 8",
    }
    if opts.cmd_click and opts.cmd_click ~= "" then
        tb:buttons(gears.table.join(
            awful.button({}, 1, function()
                awful.spawn.with_shell(opts.cmd_click)
            end)
        ))
    end
    local function refresh()
        awful.spawn.easy_async_with_shell(opts.cmd, function(stdout, stderr)
            if stdout and stdout ~= "" then
                tb.markup = stdout:gsub("[\r\n]+$", "")
            end
            if stderr then
                local clean_err = stderr:gsub("\27%[2J", ""):gsub("^[\r\n]+", ""):gsub("[\r\n]+$", "")
                if clean_err ~= "" then
                    tt.text = clean_err
                end
            end
        end)
    end
    refresh()
    gears.timer {
        timeout   = opts.interval or 2,
        call_now  = false,
        autostart = true,
        callback  = refresh,
    }
    return tb
end

local spawned_indicator_pids = {}
local function create_stream_pango_widget(opts)
    local tb = wibox.widget {
        markup = "",
        font   = "JetBrains Mono 8",
        align  = "center",
        valign = "center",
        widget = wibox.widget.textbox,
    }
    local container = wibox.widget {
        tb,
        bg     = "#FFFFFF",
        fg     = "#000000",
        widget = wibox.container.background,
    }
    local tt = awful.tooltip {
        objects      = { container },
        text         = "",
        delay_show   = 0.2,
        bg           = "#000000",
        fg           = "#CCFF00",
        border_color = "#FF1493",
        border_width = 1,
        font         = "JetBrains Mono 8",
    }
    if opts.cmd_click and opts.cmd_click ~= "" then
        container:buttons(gears.table.join(
            awful.button({}, 1, function()
                awful.spawn.with_shell(opts.cmd_click)
            end)
        ))
    end
    local cur_pid = nil
    local ls_err_ln = {}
    local function start_stream()
        if cur_pid then
            awesome.kill(cur_pid, 9)
            cur_pid = nil
        end
        ls_err_ln = {}
        local pid = awful.spawn.with_line_callback(opts.cmd, {
            stdout = function(line)
                if line == nil then return end
                if line == "" then
                    tb.text = ""
                else
                    tb.markup = line
                end
            end,
            stderr = function(line)
                if not line then return end
                if line:find("^\27%[2J") then
                    ls_err_ln = {}
                    local fst = line:gsub("^\27%[2J", "")
                    if fst ~= "" then
                        table.insert(ls_err_ln, fst)
                    end
                else
                    table.insert(ls_err_ln, line)
                end
                tt.text = table.concat(ls_err_ln, "\n")
            end,
        })
        if type(pid) == "number" then
            cur_pid = pid
            table.insert(spawned_indicator_pids, pid)
        end
    end
    start_stream()
    container.restart = start_stream
    return container
end

local function create_bottom_panel_widget_static_btn(opts)
    local tb = wibox.widget {
        markup = string.format(
            "<span background='#FFFFFF' foreground='#000000'>%s</span>",
            gears.string.xml_escape(opts.text or "")
        ),
        font   = "JetBrains Mono 8",
        align  = "center",
        valign = "center",
        widget = wibox.widget.textbox,
    }
    local container = wibox.widget {
        tb,
        bg     = "#FFFFFF",
        fg     = "#000000",
        widget = wibox.container.background,
    }
    container:connect_signal("mouse::enter", function()
        tb.markup = string.format(
            "<span background='#E0E0E0' foreground='#000000'>%s</span>",
            gears.string.xml_escape(opts.text or "")
        )
    end)
    container:connect_signal("mouse::leave", function()
        tb.markup = string.format(
            "<span background='#FFFFFF' foreground='#000000'>%s</span>",
            gears.string.xml_escape(opts.text or "")
        )
    end)
    if opts.on_click then
        container:buttons(gears.table.join(
            awful.button({}, 1, opts.on_click)
        ))
    end
    if opts.tooltip and opts.tooltip ~= "" then
        awful.tooltip {
            objects      = { container },
            text         = opts.tooltip,
            delay_show   = 0.2,
            bg           = "#000000",
            fg           = "#CCFF00",
            border_color = "#FF1493",
            border_width = 1,
            font         = "JetBrains Mono 8",
        }
    end
    return container
end

-- Create a wibox for each screen and add it
-- local taglist_buttons = gears.table.join(
--                     awful.button({ }, 1, function(t) t:view_only() end),
--                     awful.button({ modkey }, 1, function(t)
--                                               if client.focus then
--                                                   client.focus:move_to_tag(t)
--                                               end
--                                           end),
--                     -- awful.button({ }, 3, awful.tag.viewtoggle),
--                     awful.button({ modkey }, 3, function(t)
--                                               if client.focus then
--                                                   client.focus:toggle_tag(t)
--                                               end
--                                           end),
--                     -- awful.button({ }, 4, function(t) awful.tag.viewnext(t.screen) end),
--                     -- awful.button({ }, 5, function(t) awful.tag.viewprev(t.screen) end),
--                     {}
--                 )

-- local tasklist_buttons = gears.table.join(
--                      awful.button({ }, 1, function (c)
--                                               if c == client.focus then
--                                                   c.minimized = true
--                                               else
--                                                   c:emit_signal(
--                                                       "request::activate",
--                                                       "tasklist",
--                                                       {raise = true}
--                                                   )
--                                               end
--                                           end),
--                      awful.button({ }, 3, function()
--                                               awful.menu.client_list({ theme = { width = 250 } })
--                                           end),
--                      -- awful.button({ }, 4, function ()
--                      --                          awful.client.focus.byidx(1)
--                      --                      end),
--                      -- awful.button({ }, 5, function ()
--                      --                          awful.client.focus.byidx(-1)
--                      --                      end),
--                      {}
--                 )

local function set_wallpaper(s)
    -- Wallpaper
    if beautiful.wallpaper then
        local wallpaper = beautiful.wallpaper
        -- If wallpaper is a function, call it with the screen
        if type(wallpaper) == "function" then
            wallpaper = wallpaper(s)
        end
        gears.wallpaper.maximized(wallpaper, s, true)
    end
end

-- Re-set wallpaper when a screen's geometry changes (e.g. different resolution)
screen.connect_signal("property::geometry", set_wallpaper)

-- {{{ Dock
local function load_fav_apps()
    local primary_path = home .. "/willyhorizont.github.io/.config/fav-apps.txt"
    local fallback_path = home .. "/willyhorizont.github.io/linux-debian-lxde/fav-apps.txt"

    local f = io.open(primary_path, "r") or io.open(fallback_path, "r")
    local apps = {}
    if not f then return apps end

    for line in f:lines() do
        if not line:match("^%s*$") and not line:match("^%s*#") then
            local _, cmd_raw, wm_class, icon_name, desc = line:match("^%s*(%S+)%s+(%S+)%s+(%S+)%s+(%S+)%s*(.-)%s*$")
            if cmd_raw and wm_class then
                local cmd = cmd_raw:gsub("%.desktop$", "")
                table.insert(apps, {
                    wm_class = wm_class,
                    cmd      = cmd,
                    icon     = icon_name,
                    desc     = (desc and desc ~= "") and desc or cmd,
                })
            end
        end
    end
    f:close()
    return apps
end

local fav_apps = load_fav_apps()

local icon_index = nil

local function build_icon_index()
    icon_index = {}
    local cmd = string.format(
        'find /usr/share/icons /usr/share/pixmaps "%s/.local/share/icons" \\( -name "*.png" -o -name "*.svg" \\) 2>/dev/null',
        home
    )
    local p = io.popen(cmd)
    if not p then return end
    for full_path in p:lines() do
        local name = full_path:match("([^/]+)$")
        local base_name = name and (name:match("^(.+)%.png$") or name:match("^(.+)%.svg$"))
        if base_name then
            local size = 0
            if full_path:match("scalable") then
                size = 9999
            else
                local w = full_path:match("(%d+)x%d+")
                if w then size = tonumber(w) or 0 end
            end
            local priority = full_path:lower():match("papirus") and (100000 + size) or size
            local existing = icon_index[base_name]
            if not existing or priority > existing.priority then
                icon_index[base_name] = { priority = priority, path = full_path }
            end
        end
    end
    p:close()
end

local fallback_icon_cached = nil
local function get_fallback_icon()
    if fallback_icon_cached then return fallback_icon_cached end
    local fallbacks = {
        "/usr/share/icons/Papirus/32x32/mimetypes/unknown.svg",
        "/usr/share/icons/breeze/emblems/22/emblem-question.svg",
        "/usr/share/icons/Adwaita/scalable/status/image-missing.svg",
        "/usr/share/icons/Papirus/32x32/status/image-missing.svg",
        "/usr/share/icons/breeze/status/22/image-missing.svg",
    }
    for _, fb in ipairs(fallbacks) do
        if gears.filesystem.file_readable(fb) then
            fallback_icon_cached = fb
            return fb
        end
    end
    fallback_icon_cached = beautiful.awesome_icon
    return fallback_icon_cached
end

local function get_icon_path(icon_name)
    if not icon_index then
        build_icon_index()
    end
    if not icon_name or icon_name == "" then
        return get_fallback_icon()
    end
    if gears.filesystem.file_readable(icon_name) then
        return icon_name
    end
    local entry = icon_index[icon_name]
    return entry and entry.path or get_fallback_icon()
end

local function create_panel_launcher_btn(opts)
    local btn = wibox.widget {
        {
            {
                image  = get_icon_path(opts.icon),
                resize = true,
                widget = wibox.widget.imagebox,
            },
            forced_width  = 24,
            forced_height = 24,
            halign        = "center",
            valign        = "center",
            widget        = wibox.container.place,
        },
        left   = 5,
        right  = 5,
        top    = 2,
        bottom = 2,
        widget = wibox.container.margin,
    }
    local container = wibox.widget {
        btn,
        bg     = "#00000000",
        shape  = function(cr, w, h) gears.shape.rounded_rect(cr, w, h, 4) end,
        widget = wibox.container.background,
    }
    container:connect_signal("mouse::enter", function()
        container.bg = "#CCCCCC"
    end)
    container:connect_signal("mouse::leave", function()
        container.bg = "#00000000"
    end)
    container:buttons(gears.table.join(
        awful.button({}, 1, function()
            local s = awful.screen.focused()
            if s and s.close_dock_menu then s.close_dock_menu() end
            awful.spawn.with_shell(opts.exec)
        end)
    ))
    awful.tooltip {
        objects      = { container },
        markup       = string.format(
            "<b>%s</b>\n%s",
            gears.string.xml_escape(opts.name),
            gears.string.xml_escape(opts.comment)
        ),
        delay_show   = 0.2,
        bg           = "#000000",
        fg           = "#CCFF00",
        border_color = "#FF1493",
        border_width = 1,
        font         = "JetBrains Mono 8",
    }
    return container
end

local function get_full_wm_class(c)
    local inst = c.instance and c.instance ~= "" and c.instance or nil
    local cls  = c.class    and c.class    ~= "" and c.class    or nil
    if inst and cls then
        return inst .. "." .. cls
    elseif cls then
        return cls
    elseif inst then
        return inst
    else
        return "unknown.Unknown"
    end
end

local function load_window_ignore()
    local primary_path  = home .. "/willyhorizont.github.io/.config/awesome/.windowignore"
    local fallback_path = home .. "/willyhorizont.github.io/.config/.windowignore"
    local f = io.open(primary_path, "r") or io.open(fallback_path, "r")
    local ignore_class = {}
    local ignore_class_and_title = {}
    if not f then
        return ignore_class, ignore_class_and_title
    end
    for line in f:lines() do
        local trimmed = line:match("^%s*(.-)%s*$")
        if trimmed ~= "" and not trimmed:match("^#") then
            local win_class, title = trimmed:match("^(%S+)%s*(.-)$")
            if win_class and win_class ~= "" then
                if title and title ~= "" then
                    ignore_class_and_title[win_class] = title
                else
                    ignore_class[win_class] = true
                end
            end
        end
    end
    f:close()
    return ignore_class, ignore_class_and_title
end

local ignore_class_map, ignore_class_title_map = load_window_ignore()

local function is_ignored_win(c)
    if not c then return true end
    local cur_class = get_full_wm_class(c)
    if ignore_class_map[cur_class] then
        return true
    end
    local req_title = ignore_class_title_map[cur_class]
    if req_title then
        local cur_title = c.name or ""
        local lua_pat = req_title:gsub("%-", "%%-")
        if cur_title == req_title or cur_title:match(lua_pat) then
            return true
        end
    end
    return false
end

local function create_dock_widget(s)
    local dock_layout = wibox.layout.fixed.horizontal()
    dock_layout.spacing = 4
    local dock_menu = nil
    local function close_dock_menu()
        if dock_menu then
            dock_menu.visible = false
            dock_menu = nil
        end
    end
    s.close_dock_menu = close_dock_menu
    client.connect_signal("button::press", close_dock_menu)
    root.buttons(gears.table.join(
        root.buttons(),
        awful.button({}, 1, close_dock_menu),
        awful.button({}, 3, close_dock_menu),
        {}
    ))
    local function update_dock()
        dock_layout:reset()
        local groups = {}
        local ordered_keys = {}
        for _, app in ipairs(fav_apps) do
            local key = app.wm_class
            groups[key] = { app = app, clients = {} }
            table.insert(ordered_keys, key)
        end
        for _, c in ipairs(client.get(s)) do
            if not is_ignored_win(c) then
                local full_wm_class = get_full_wm_class(c)
                if not groups[full_wm_class] then
                    groups[full_wm_class] = {
                        app = {
                            wm_class = full_wm_class,
                            cmd      = nil,
                            icon     = nil,
                            desc     = full_wm_class,
                        },
                        clients = {}
                    }
                    table.insert(ordered_keys, full_wm_class)
                end
                table.insert(groups[full_wm_class].clients, c)
            end
        end
        for _, key in ipairs(ordered_keys) do
            local item = groups[key]
            local count = #item.clients
            local is_focused = false
            for _, c in ipairs(item.clients) do
                if client.focus == c then
                    is_focused = true
                    break
                end
            end
            local icon_widget
            if count > 0 and item.clients[1].icon then
                icon_widget = wibox.widget {
                    client = item.clients[1],
                    widget = awful.widget.clienticon
                }
            else
                icon_widget = wibox.widget {
                    image = get_icon_path(item.app.icon),
                    resize = true,
                    widget = wibox.widget.imagebox
                }
            end
            local indicator_color = "#00000000"
            if is_focused then
                indicator_color = "#FF1493"
            elseif count > 0 then
                indicator_color = "#00ADD8"
            end
            local icon_size = (count > 0) and 20 or 24
            local button_content
            if count > 0 then
                local count_str = tostring(count)
                local badge_label = (#count_str > 1) and "▲" or count_str
                local bottom_indicator = wibox.widget {
                    {
                        {
                            wibox.widget.base.make_widget(),
                            forced_width  = 8,
                            forced_height = 3,
                            bg            = indicator_color,
                            shape         = gears.shape.rounded_bar,
                            widget        = wibox.container.background,
                        },
                        {
                            markup = string.format('<span foreground="#000000" font="JetBrains Mono Bold 6">%s</span>', badge_label),
                            widget = wibox.widget.textbox,
                        },
                        spacing = 2,
                        layout  = wibox.layout.fixed.horizontal,
                    },
                    halign = "center",
                    widget = wibox.container.place,
                }
                button_content = wibox.widget {
                    {
                        icon_widget,
                        forced_width  = icon_size,
                        forced_height = icon_size,
                        halign        = "center",
                        valign        = "center",
                        widget        = wibox.container.place,
                    },
                    bottom_indicator,
                    spacing = 1,
                    layout  = wibox.layout.fixed.vertical,
                }
            else
                button_content = wibox.widget {
                    icon_widget,
                    forced_width  = icon_size,
                    forced_height = icon_size,
                    halign        = "center",
                    valign        = "center",
                    widget        = wibox.container.place,
                }
            end
            local app_button = wibox.widget {
                {
                    button_content,
                    left   = 5,
                    right  = 5,
                    top    = 2,
                    bottom = 2,
                    widget = wibox.container.margin,
                },
                bg     = is_focused and "#BDBDBD" or "#00000000",
                shape  = function(cr, w, h) gears.shape.rounded_rect(cr, w, h, 4) end,
                widget = wibox.container.background,
            }
            local app_name = item.app.desc
            local tooltip_text = (count > 0) and ("(" .. count .. ") " .. app_name) or app_name
            awful.tooltip {
                objects      = { app_button },
                markup       = string.format("<b>%s</b>", gears.string.xml_escape(tooltip_text)),
                delay_show   = 0.2,
                bg           = "#000000",
                fg           = "#CCFF00",
                border_color = "#FF1493",
                border_width = 1,
                font         = "JetBrains Mono 8",
            }
            app_button:connect_signal("mouse::enter", function()
                app_button.bg = is_focused and "#D4D4D4" or "#EAEAEA"
            end)
            app_button:connect_signal("mouse::leave", function()
                app_button.bg = is_focused and "#BDBDBD" or "#00000000"
            end)
            local function activate_client(c)
                if c.first_tag and not c.first_tag.selected then
                    c.first_tag:view_only()
                end
                c:emit_signal("request::activate", "dock", { raise = true })
            end
            app_button:buttons(gears.table.join(
                awful.button({}, 1, function()
                    if dock_menu then dock_menu:hide(); dock_menu = nil end
                    if count == 0 then
                        if item.app.cmd then awful.spawn(item.app.cmd) end
                    elseif count == 1 then
                        local c = item.clients[1]
                        if client.focus ~= c then
                            activate_client(c)
                        end
                    else
                        local next_idx = 1
                        for idx, c in ipairs(item.clients) do
                            if client.focus == c then
                                next_idx = (idx % count) + 1
                                break
                            end
                        end
                        activate_client(item.clients[next_idx])
                    end
                end),
                awful.button({}, 2, function()
                    if dock_menu then dock_menu:hide(); dock_menu = nil end
                    if item.app.cmd then awful.spawn(item.app.cmd) end
                end),
                awful.button({}, 3, function()
                    close_dock_menu()
                    if #item.clients == 0 then return end
                    local m = mouse.coords()
                    local margin_right = 16
                    local max_allowed_width = math.max(120, (s.workarea.x + s.workarea.width) - m.x - margin_right)
                    local rows = wibox.layout.fixed.vertical()
                    for _, c in ipairs(item.clients) do
                        local ws_label = c.first_tag and ("[" .. c.first_tag.name .. "] ") or ""
                        local full_text = ws_label .. (c.name or c.class or "Window")
                        local tb = wibox.widget {
                            markup    = gears.string.xml_escape(full_text),
                            font      = "JetBrains Mono 8",
                            widget    = wibox.widget.textbox,
                        }
                        local row = wibox.widget {
                            {
                                tb,
                                left   = 6,
                                right  = 6,
                                top    = 4,
                                bottom = 4,
                                widget = wibox.container.margin,
                            },
                            bg     = "#000000",
                            fg     = "#CCFF00",
                            widget = wibox.container.background,
                        }
                        row:connect_signal("mouse::enter", function()
                            row.bg = "#00ADD8"
                            row.fg = "#000000"
                        end)
                        row:connect_signal("mouse::leave", function()
                            row.bg = "#000000"
                            row.fg = "#CCFF00"
                        end)
                        row:buttons(gears.table.join(
                            awful.button({}, 1, function()
                                close_dock_menu()
                                activate_client(c)
                            end)
                        ))
                        rows:add(row)
                    end
                    dock_menu = awful.popup {
                        widget              = rows,
                        maximum_width       = max_allowed_width,
                        border_color        = "#FF1493",
                        border_width        = 1,
                        bg                  = "#000000",
                        ontop               = true,
                        preferred_positions = { "top" },
                        preferred_anchors   = { "front" },
                        placement           = function(c)
                            awful.placement.next_to(c, {
                                preferred_positions = { "top" },
                                preferred_anchors   = { "front" },
                                geometry            = {
                                    x      = m.x,
                                    y      = s.workarea.y + s.workarea.height,
                                    width  = 1,
                                    height = 1,
                                },
                            })
                        end,
                        visible             = true,
                    }
                end)
            ))
            dock_layout:add(app_button)
        end
    end
    for _, sig in ipairs({ "manage", "unmanage", "focus", "unfocus", "property::minimized", "property::hidden", "tagged", "untagged" }) do
        client.connect_signal(sig, update_dock)
    end
    tag.connect_signal("property::selected", update_dock)
    update_dock()
    return dock_layout
end
-- }}}

local function ensure_tag(s, target_num)
    for idx = #s.tags + 1, target_num do
        awful.tag.add(tostring(idx), {
            screen = s,
            layout = awful.layout.layouts[1],
        })
    end
    return s.tags[target_num]
end

local function is_client_on_tag(c, t)
    if not c or not c.valid or not t then return false end
    for _, ct in ipairs(c:tags()) do
        if ct == t then
            return true
        end
    end
    return false
end

local function get_is_ws_not_empty(t)
    if not t or not t.screen then return false end
    for _, c in ipairs(client.get(t.screen)) do
        if not is_ignored_win(c) and is_client_on_tag(c, t) then
            return true
        end
    end
    return false
end

local function add_new_ws()
    local s = awful.screen.focused()
    if not s then return end
    local max_ws_num = 1
    for _, t in ipairs(s.tags) do
        if t.selected or get_is_ws_not_empty(t) then
            local num = tonumber(t.name)
            if num and num > max_ws_num then
                max_ws_num = num
            end
        end
    end
    local new_tag = ensure_tag(s, max_ws_num + 1)
    if new_tag then
        new_tag:view_only()
    end
end

local function cycle_all_wins(step)
    local s = awful.screen.focused()
    if not s then return end
    local all_wins = {}
    local seen = {}
    for _, t in ipairs(s.tags) do
        for _, c in ipairs(client.get(s)) do
            if not seen[c] and not is_ignored_win(c) and is_client_on_tag(c, t) then
                seen[c] = true
                table.insert(all_wins, c)
            end
        end
    end
    local count = #all_wins
    if count == 0 then return end
    local cur_idx = nil
    for i, c in ipairs(all_wins) do
        if client.focus == c then
            cur_idx = i
            break
        end
    end
    local next_idx
    if cur_idx then
        next_idx = ((cur_idx - 1 + step) % count) + 1
    else
        next_idx = (step > 0) and 1 or count
    end
    local target = all_wins[next_idx]
    if target and target.valid then
        if target.first_tag and not target.first_tag.selected then
            target.first_tag:view_only()
        end
        target.minimized = false
        target:emit_signal("request::activate", "cycle_win", { raise = true })
    end
end

local function cycle_win_next()
    cycle_all_wins(1)
end

local function cycle_win_prev()
    cycle_all_wins(-1)
end

local function smart_cycle_next()
    local s = awful.screen.focused()
    if not s then return end
    if awful.layout.get(s) == awful.layout.suit.floating then
        cycle_win_next()
    else
        local active_tags = {}
        local cur_pos = 1
        for _, t in ipairs(s.tags) do
            if t.selected or get_is_ws_not_empty(t) then
                table.insert(active_tags, t)
                if t.selected then cur_pos = #active_tags end
            end
        end
        if #active_tags > 1 then
            local next_pos = (cur_pos % #active_tags) + 1
            active_tags[next_pos]:view_only()
        else
            awful.tag.viewnext(s)
        end
    end
end

local function smart_cycle_prev()
    local s = awful.screen.focused()
    if not s then return end
    if awful.layout.get(s) == awful.layout.suit.floating then
        cycle_win_prev()
    else
        local active_tags = {}
        local cur_pos = 1
        for _, t in ipairs(s.tags) do
            if t.selected or get_is_ws_not_empty(t) then
                table.insert(active_tags, t)
                if t.selected then cur_pos = #active_tags end
            end
        end
        if #active_tags > 1 then
            local prev_pos = ((cur_pos - 2 + #active_tags) % #active_tags) + 1
            active_tags[prev_pos]:view_only()
        else
            awful.tag.viewprev(s)
        end
    end
end

-- {{{ WS
local max_ws_count = 5

local function create_ws_widget(s)
    local ws_layout = wibox.layout.fixed.horizontal()
    ws_layout.spacing = 0
    local function count_tag_wins(t)
        if not t or not t.screen then return 0 end
        local count = 0
        for _, c in ipairs(client.get(t.screen)) do
            if not is_ignored_win(c) and is_client_on_tag(c, t) then
                count = count + 1
            end
        end
        return count
    end
    local function update_ws()
        ws_layout:reset()
        local active_tags = {}
        local cur_idx = nil
        for _, t in ipairs(s.tags) do
            if t.selected or count_tag_wins(t) > 0 then
                table.insert(active_tags, t)
                if t.selected then
                    cur_idx = #active_tags
                end
            end
        end
        local n = #active_tags
        if n == 0 then return end
        cur_idx = cur_idx or 1
        local items = {}
        local function make_tag_entry(t)
            local cur = t.selected
            return {
                label     = t.name,
                bg_col    = cur and "#00ADD8" or "#000000",
                fg_col    = cur and "#000000" or "#CCFF00",
                hover_bg  = cur and "#33C2E6" or "#2A2A2A",
                hover_fg  = cur and "#000000" or "#FFFFFF",
                win_count = count_tag_wins(t),
                tooltip   = string.format("%d windows", count_tag_wins(t)),
                on_lmb    = function()
                    if s.close_dock_menu then s.close_dock_menu() end
                    t:view_only()
                end,
            }
        end
        local function make_nav_entry(label, target_tag)
            return {
                label     = label,
                bg_col    = "#000000",
                fg_col    = "#CCFF00",
                hover_bg  = "#2A2A2A",
                hover_fg  = "#FFFFFF",
                win_count = count_tag_wins(target_tag),
                tooltip   = (label == "<") and "click to go to prev ws" or "click to go to next ws",
                on_lmb    = function()
                    if s.close_dock_menu then s.close_dock_menu() end
                    target_tag:view_only()
                end,
            }
        end
        table.insert(items, {
            label     = "#",
            bg_col    = "#CCFF00",
            fg_col    = "#000000",
            hover_bg  = "#B8E600",
            hover_fg  = "#000000",
            tooltip   = "click to go to other ws",
            win_count = 0,
            on_lmb    = function()
                if s.close_dock_menu then s.close_dock_menu() end
                awful.spawn.with_shell(home .. "/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --goto-ws")
            end,
        })
        if n <= max_ws_count or max_ws_count < 3 then
            for i = 1, n do
                table.insert(items, make_tag_entry(active_tags[i]))
            end
        else
            local edge_limit = max_ws_count - 1
            if cur_idx <= edge_limit then
                -- Cur WS in the LEFT
                for i = 1, edge_limit do
                    table.insert(items, make_tag_entry(active_tags[i]))
                end
                table.insert(items, make_nav_entry(">", active_tags[edge_limit + 1]))
            elseif cur_idx >= (n - edge_limit + 1) then
                -- Cur WS in the RIGHT
                local first_visible = n - edge_limit + 1
                table.insert(items, make_nav_entry("<", active_tags[first_visible - 1]))
                for i = first_visible, n do
                    table.insert(items, make_tag_entry(active_tags[i]))
                end
            else
                -- Cur WS in the MIDDLE
                table.insert(items, make_nav_entry("<", active_tags[cur_idx - 2]))
                table.insert(items, make_tag_entry(active_tags[cur_idx - 1]))
                table.insert(items, make_tag_entry(active_tags[cur_idx]))
                table.insert(items, make_tag_entry(active_tags[cur_idx + 1]))
                table.insert(items, make_nav_entry(">", active_tags[cur_idx + 2]))
            end
        end
        table.insert(items, {
            label     = "+",
            bg_col    = "#CCFF00",
            fg_col    = "#000000",
            hover_bg  = "#B8E600",
            hover_fg  = "#000000",
            win_count = 0,
            tooltip   = "click to add new ws",
            on_lmb    = function()
                if s.close_dock_menu then s.close_dock_menu() end
                add_new_ws()
                -- awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --plus --i3-mode")
            end,
        })
        for idx, entry in ipairs(items) do
            if idx > 1 then
                local sep = wibox.widget {
                    wibox.widget.base.make_widget(),
                    forced_width = 2,
                    bg           = "#FF1493",
                    widget       = wibox.container.background,
                }
                ws_layout:add(sep)
            end
            local escaped_label = gears.string.xml_escape(entry.label)
            local normal_markup = string.format('<span foreground="%s" font="JetBrains Mono Bold 8">%s</span>', entry.fg_col, escaped_label)
            local hover_markup  = string.format('<span foreground="%s" font="JetBrains Mono Bold 8">%s</span>', entry.hover_fg, escaped_label)
            local tb = wibox.widget {
                markup = normal_markup,
                align  = "center",
                valign = "center",
                widget = wibox.widget.textbox,
            }
            local ws_box = wibox.widget {
                {
                    tb,
                    left   = 7,
                    right  = 7,
                    widget = wibox.container.margin,
                },
                bg     = entry.bg_col,
                widget = wibox.container.background,
            }
            ws_box:connect_signal("mouse::enter", function()
                ws_box.bg = entry.hover_bg
                tb.markup = hover_markup
            end)
            ws_box:connect_signal("mouse::leave", function()
                ws_box.bg = entry.bg_col
                tb.markup = normal_markup
            end)
            if entry.tooltip then
                awful.tooltip {
                    objects      = { ws_box },
                    text         = entry.tooltip,
                    delay_show   = 0.2,
                    bg           = "#000000",
                    fg           = "#CCFF00",
                    border_color = "#FF1493",
                    border_width = 1,
                    font         = "JetBrains Mono 8",
                }
            end
            ws_box:buttons(gears.table.join(
                awful.button({}, 1, entry.on_lmb)
            ))
            ws_layout:add(ws_box)
        end
    end
    local is_updating_ws = false
    local function schedule_update_ws()
        if is_updating_ws then return end
        is_updating_ws = true
        gears.timer.delayed_call(function()
            is_updating_ws = false
            update_ws()
        end)
    end
    for _, sig in ipairs({ "manage", "unmanage", "tagged", "untagged", "property::skip_taskbar", "property::name", "property::hidden" }) do
        client.connect_signal(sig, schedule_update_ws)
    end
    tag.connect_signal("property::selected", schedule_update_ws)
    tag.connect_signal("property::name", schedule_update_ws)
    update_ws()
    return wibox.widget {
        ws_layout,
        top    = 6,
        bottom = 6,
        left   = 6,
        right  = 6,
        widget = wibox.container.margin,
    }
end
-- }}}

local last_ws_before_show_desktop = nil
local minimized_by_show_desktop = {}

local function toggle_show_desktop()
    local s = awful.screen.focused()
    if not s then return end
    local cur_tag = s.selected_tag
    if not cur_tag then return end
    local wins = {}
    for _, c in ipairs(cur_tag:clients()) do
        if not is_ignored_win(c) then
            table.insert(wins, c)
        end
    end
    if awful.layout.get(s) == awful.layout.suit.floating then
        local any_visible = false
        for _, c in ipairs(wins) do
            if not c.minimized then
                any_visible = true
                break
            end
        end
        if any_visible then
            minimized_by_show_desktop = {}
            for _, c in ipairs(wins) do
                if not c.minimized then
                    c.minimized = true
                    table.insert(minimized_by_show_desktop, c)
                end
            end
        else
            for _, c in ipairs(minimized_by_show_desktop) do
                if c.valid and c.minimized then
                    c.minimized = false
                end
            end
            minimized_by_show_desktop = {}
            if #wins > 0 then
                wins[1]:emit_signal("request::activate", "show_desktop", { raise = true })
            end
        end
    else
        if #wins == 0 then
            local target = last_ws_before_show_desktop
            last_ws_before_show_desktop = nil
            if target and target.valid and target ~= cur_tag then
                target:view_only()
            else
                smart_cycle_prev()
            end
        else
            last_ws_before_show_desktop = cur_tag
            add_new_ws()
        end
    end
end
_G.toggle_show_desktop = toggle_show_desktop

local function run_vol_cmd(cmd)
    awful.spawn.easy_async_with_shell(cmd, function()
        for s in screen do
            if s.w_vol and s.w_vol.restart then s.w_vol.restart() end
        end
    end)
end

local function run_mic_cmd(cmd)
    awful.spawn.easy_async_with_shell(cmd, function()
        for s in screen do
            if s.w_mic and s.w_mic.restart then s.w_mic.restart() end
        end
    end)
end

local function run_powr_cmd(cmd)
    awful.spawn.easy_async_with_shell(cmd, function()
        for s in screen do
            if s.w_powr and s.w_powr.restart then s.w_powr.restart() end
        end
    end)
end

local last_session_state_file = "/tmp/awesome-last-session.lua"
awful.screen.connect_for_each_screen(function(s)
    -- Wallpaper
    set_wallpaper(s)

    -- Each screen has its own tag table.
    -- awful.tag({ "1", "2", "3", "4", "5", "6", "7", "8", "9" }, s, awful.layout.layouts[1])
    -- awful.tag({ "1" }, s, awful.layout.layouts[1])
    -- awful.tag({ "1", "2", "3", "4", "5", "6", "7", "8", "9", "10" }, s, awful.layout.layouts[1])
    local restored = false
    local f_state = io.open(last_session_state_file, "r")
    if f_state then
        f_state:close()
        local ok, state = pcall(dofile, last_session_state_file)
        os.remove(last_session_state_file)
        if ok and type(state) == "table" and state.names and #state.names > 0 then
            local layouts = {}
            for i = 1, #state.names do
                local l_idx = state.layouts and state.layouts[i] or 1
                layouts[i] = awful.layout.layouts[l_idx] or awful.layout.layouts[1]
            end
            awful.tag(state.names, s, layouts)
            if state.selected and s.tags[state.selected] then
                s.tags[state.selected]:view_only()
            end
            restored = true
        end
    end
    if not restored then
        awful.tag({ "1" }, s, awful.layout.layouts[1])
    end

    -- Create a promptbox for each screen
    -- s.mypromptbox = awful.widget.prompt()
    -- Create an imagebox widget which will contain an icon indicating which layout we're using.
    -- We need one layoutbox per screen.
    s.mylayoutbox = awful.widget.layoutbox(s)
    s.mylayoutbox:buttons(gears.table.join(
                           awful.button({ }, 1, function () awful.layout.inc( 1) end),
                           awful.button({ }, 3, function () awful.layout.inc(-1) end),
                           -- awful.button({ }, 4, function () awful.layout.inc( 1) end),
                           -- awful.button({ }, 5, function () awful.layout.inc(-1) end),
                           {}
                        ))
    s.mylayoutbox_container = wibox.widget {
        {
            {
                s.mylayoutbox,
                forced_width  = 24,
                forced_height = 24,
                halign        = "center",
                valign        = "center",
                widget        = wibox.container.place,
            },
            left   = 5,
            right  = 5,
            top    = 2,
            bottom = 2,
            widget = wibox.container.margin,
        },
        bg     = "#00000000",
        shape  = function(cr, w, h) gears.shape.rounded_rect(cr, w, h, 4) end,
        widget = wibox.container.background,
    }
    s.mylayoutbox_container:connect_signal("mouse::enter", function()
        s.mylayoutbox_container.bg = "#CCCCCC"
    end)
    s.mylayoutbox_container:connect_signal("mouse::leave", function()
        s.mylayoutbox_container.bg = "#00000000"
    end)
    -- Create a taglist widget
    -- s.mytaglist = awful.widget.taglist {
    --     screen  = s,
    --     filter  = awful.widget.taglist.filter.all,
    --     buttons = taglist_buttons
    -- }

    -- Create a tasklist widget
    -- s.mytasklist = awful.widget.tasklist {
    --     screen  = s,
    --     filter  = awful.widget.tasklist.filter.currenttags,
    --     buttons = tasklist_buttons
    -- }

    -- wibar top bar
    local desktop_session = os.getenv("DESKTOP_SESSION") or "awesome"
    local w_sprm = create_pango_cmd_widget({
        cmd       = home .. '/willyhorizont.github.io/linux-debian-lxde/SPRM-c --pango --pref " " --suff " |"',
        interval  = 2,
        cmd_click = "x-terminal-emulator -e btop",
    })
    local w_uptime = create_pango_cmd_widget({
        cmd      = home .. '/willyhorizont.github.io/linux-debian-lxde/uptime-c --pango --pref " " --suff " |"',
        interval = 30,
    })
    local w_space = create_free_text_widget({
        txt       = " SPACE ",
        cmd_click = "xdg-open https://willyhorizont.github.io",
        tooltip   = "https://willyhorizont.github.io",
    })
    local w_available = create_free_text_widget({
        txt       = " AVAILABLE ",
        cmd_click = "xdg-open https://willyhorizont.github.io",
        tooltip   = "https://willyhorizont.github.io",
    })
    local w_whatisthis = create_free_text_widget({
        txt       = " " .. desktop_session .. " @ Linux Debian LXDE ",
        pref      = "|",
        suff      = "",
        val_bg    = "#CCFF00",
        val_fg    = "#000000",
        cmd_click = 'x-terminal-emulator -e sh -c "fastfetch; exec $SHELL" &',
        tooltip   = "click to open fastfetch",
    })
    local w_whoami = create_free_text_widget({
        txt       = " willyhorizont.github.io ",
        pref      = "|",
        suff      = "",
        val_bg    = "#00ADD8",
        val_fg    = "#000000",
        cmd_click = "xdg-open https://willyhorizont.github.io",
        tooltip   = "click to open https://willyhorizont.github.io",
    })
    local w_suckmyclock = create_pango_cmd_widget({
        cmd       = home .. '/willyhorizont.github.io/linux-debian-lxde/SuckMyClock-c --pango --pref "| " --suff " "',
        interval  = 1,
        cmd_click = "x-terminal-emulator -e calcurse",
    })
    -- Create the wibox
    s.wibar_top_bar = awful.wibar({ position = "top", screen = s, height = 16, bg = "#000000", fg = "#FFFFFF" })
    -- Add widgets to the wibox
    s.wibar_top_bar:setup {
        layout = wibox.layout.align.horizontal,
        -- Left widgets
        {
            layout = wibox.layout.fixed.horizontal,
            w_sprm,
            w_uptime,
            -- mylauncher,
            -- s.mytaglist,
            -- s.mypromptbox,
        },
        -- nil, -- Middle widget
        -- s.mytasklist, -- Middle widget
        -- Middle widgets
        {
            {
                layout = wibox.layout.fixed.horizontal,
                w_space,
                w_available,
            },
            halign = "center",
            widget = wibox.container.place,
        },
        -- Right widgets
        {
            layout = wibox.layout.fixed.horizontal,
            w_whatisthis,
            w_whoami,
            w_suckmyclock,
            -- mykeyboardlayout,
            -- wibox.widget.systray(),
            -- mytextclock,
            -- s.mylayoutbox,
        },
    }
    s.btn_menu = create_panel_launcher_btn({
        name    = "Menu",
        comment = "rofi-windows-start-menu-mac-launchpad.sh",
        exec    = home .. "/willyhorizont.github.io/linux-debian-lxde/rofi-windows-start-menu-mac-launchpad.sh --yoffset 32",
        icon    = "distributor-logo-debian",
    })
    s.btn_launcher = create_panel_launcher_btn({
        name    = "Run Launcher",
        comment = "rofi",
        exec    = home .. "/willyhorizont.github.io/linux-debian-lxde/rofi-windows-start-menu-mac-launchpad.sh --spotlight",
        icon    = home .. "/willyhorizont.github.io/linux-debian-lxde/icons/awesome-logo.png",
    })
    s.btn_taskview = create_panel_launcher_btn({
        name    = "Windows Task View / Mac Mission Control",
        comment = "rofi-windows-task-view-mac-mission-control.sh",
        exec    = home .. "/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh",
        icon    = "workspace-switcher",
    })
    -- Create the custom dock & workspace switcher widgets
    s.suck_my_dock = create_dock_widget(s)
    s.myws   = create_ws_widget(s)

    -- wibar bottom panel
    local bottom_panel_h = 32
    local function get_systray_icon_sz_in_px(sz)
        return math.floor((bottom_panel_h - sz) / 2)
    end
    s.mysystray_container = wibox.widget {
        {
            wibox.widget.systray(),
            top    = get_systray_icon_sz_in_px(12),
            bottom = get_systray_icon_sz_in_px(12),
            left   = 5,
            right  = 5,
            widget = wibox.container.margin,
        },
        bg     = "#00000000",
        shape  = function(cr, w, h) gears.shape.rounded_rect(cr, w, h, 4) end,
        widget = wibox.container.background,
    }
    s.mysystray_container:connect_signal("mouse::enter", function()
        s.mysystray_container.bg = "#CCCCCC"
    end)
    s.mysystray_container:connect_signal("mouse::leave", function()
        s.mysystray_container.bg = "#00000000"
    end)
    local w_idle = create_stream_pango_widget({
        cmd       = home .. '/willyhorizont.github.io/linux-debian-lxde/idle-indctr.sh --pango',
        cmd_click = "x-terminal-emulator -e " .. home .. "/willyhorizont.github.io/linux-debian-lxde/idle-mgr.sh",
    })
    local w_bt = create_stream_pango_widget({
        cmd       = home .. '/willyhorizont.github.io/linux-debian-lxde/bt.sh --indicator --pref "| " --pango',
        cmd_click = "x-terminal-emulator -e " .. home .. "/willyhorizont.github.io/linux-debian-lxde/bt.sh",
    })
    local w_net = create_stream_pango_widget({
        cmd       = home .. '/willyhorizont.github.io/linux-debian-lxde/net.sh --indicator --pref "| " --pango',
        cmd_click = "x-terminal-emulator -e " .. home .. "/willyhorizont.github.io/linux-debian-lxde/net.sh",
    })
    local w_cam = create_stream_pango_widget({
        cmd       = home .. '/willyhorizont.github.io/linux-debian-lxde/cam.sh --indicator --pref "| " --pango',
        cmd_click = "x-terminal-emulator -e " .. home .. "/willyhorizont.github.io/linux-debian-lxde/cam.sh",
    })
    local w_mic = create_stream_pango_widget({
        cmd       = home .. '/willyhorizont.github.io/linux-debian-lxde/mic.sh --indicator --pref "| " --pango',
        cmd_click = "x-terminal-emulator -e " .. home .. "/willyhorizont.github.io/linux-debian-lxde/mic.sh",
    })
    s.w_mic = w_mic
    local w_vol = create_stream_pango_widget({
        cmd       = home .. '/willyhorizont.github.io/linux-debian-lxde/vol.sh --indicator --pref "| " --pango',
        cmd_click = "x-terminal-emulator -e " .. home .. "/willyhorizont.github.io/linux-debian-lxde/vol.sh",
    })
    s.w_vol = w_vol
    local w_powr = create_stream_pango_widget({
        cmd       = home .. '/willyhorizont.github.io/linux-debian-lxde/powr-indctr.sh --pref "| " --sep " | " --pango',
        cmd_click = "x-terminal-emulator -e " .. home .. "/willyhorizont.github.io/linux-debian-lxde/powr-mgr.sh",
    })
    s.w_powr = w_powr
    s.btn_notif = create_bottom_panel_widget_static_btn({
        text     = "| 🔔 ",
        tooltip  = "Notification History",
        on_click = function()
            awful.spawn.with_shell("dunstctl history-pop")
        end,
    })
    s.btn_toggle_show_desktop = create_bottom_panel_widget_static_btn({
        text     = "| _ ",
        tooltip  = "Toggle Show Desktop",
        on_click = toggle_show_desktop,
    })
    -- Create the wibox
    s.wibar_bottom_panel = awful.wibar({ position = "bottom", screen = s, height = bottom_panel_h, bg = "#FFFFFF", fg = "#000000" })
    -- Add widgets to the wibox
    s.wibar_bottom_panel:setup {
        layout = wibox.layout.align.horizontal,
        -- Left widgets
        {
            layout = wibox.layout.fixed.horizontal,
            -- mylauncher,
            -- s.mytaglist,
            -- s.mypromptbox,
            s.btn_menu,
            s.btn_launcher,
            s.suck_my_dock,
            s.btn_taskview,
            s.myws,
            s.mylayoutbox_container,
        },
        nil, -- Middle widget
        -- s.mytasklist, -- Middle widget
        -- Right widgets
        {
            layout = wibox.layout.fixed.horizontal,
            -- mykeyboardlayout,
            -- mytextclock,
            s.mysystray_container,
            w_idle,
            w_bt,
            w_net,
            w_cam,
            w_mic,
            w_vol,
            w_powr,
            s.btn_notif,
            s.btn_toggle_show_desktop,
        },
    }

    s.wibar_top_bar:connect_signal("button::press", function()
        if s.close_dock_menu then s.close_dock_menu() end
    end)
    s.wibar_bottom_panel:connect_signal("button::press", function()
        if s.close_dock_menu then s.close_dock_menu() end
    end)
end)
-- }}}

-- {{{ Mouse bindings
root.buttons(gears.table.join(
    -- -- awful.button({ }, 3, function () mymainmenu:toggle() end),
    -- awful.button({ }, 4, awful.tag.viewnext),
    -- awful.button({ }, 5, awful.tag.viewprev),
    awful.button({ }, 1, function()
        local s = awful.screen.focused()
        if s and s.close_dock_menu then s.close_dock_menu() end
    end),
    {}
))
-- }}}

-- {{{ Key bindings

local cmd_vol_up = [[pactl set-sink-volume @DEFAULT_SINK@ +5% && VOL=$(pactl get-sink-volume @DEFAULT_SINK@ | awk '{print $5}' | head -n1 | tr -d '%'); if [ "${VOL:-0}" -gt 100 ]; then pactl set-sink-volume @DEFAULT_SINK@ 100%; fi]]
local cmd_mic_up = [[pactl set-source-volume @DEFAULT_SOURCE@ +5% && VOL=$(pactl get-source-volume @DEFAULT_SOURCE@ | awk '{print $5}' | head -n1 | tr -d '%'); if [ "${VOL:-0}" -gt 100 ]; then pactl set-source-volume @DEFAULT_SOURCE@ 100%; fi]]

globalkeys = gears.table.join(
    awful.key({ key_super, key_shift }, key_slash,            hotkeys_popup.show_help,                                                                                                                  {description = "show KB",                       group = "App"}),
    awful.key({ }, key_prtsc,                                 function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/screenshot.sh"                                     ) end, {description = "screenshot",                    group = "I/O"}),
    awful.key({ key_super }, key_prtsc,                       function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/screenshot.sh --full"                              ) end, {description = "screenshot full",               group = "I/O"}),
    awful.key({ key_super }, "p",                             function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/screenshot.sh --full"                              ) end, {description = "screenshot full",               group = "I/O"}),
    awful.key({ key_super, key_shift }, "s",                  function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/screenshot.sh --area"                              ) end, {description = "screenshot area",               group = "I/O"}),
    awful.key({ key_super, key_meta }, "p",                   function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/screenshot.sh --area"                              ) end, {description = "screenshot area",               group = "I/O"}),
    awful.key({ key_super, key_control }, key_prtsc,          function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/screenshot.sh --full --delay"                      ) end, {description = "screenshot full with delay",    group = "I/O"}),
    awful.key({ key_super, key_control }, "p",                function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/screenshot.sh --full --delay"                      ) end, {description = "screenshot full with delay",    group = "I/O"}),
    awful.key({ key_super, key_control, key_shift }, "s",     function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/screenshot.sh --area --delay"                      ) end, {description = "screenshot area with delay",    group = "I/O"}),
    awful.key({ key_super, key_control, key_meta }, "p",      function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/screenshot.sh --area --delay"                      ) end, {description = "screenshot area with delay",    group = "I/O"}),
    awful.key({ }, "XF86ScreenSaver",                    function () awful.spawn.with_shell("xtrlock") end,
              {description = "lock",                     group = "I/O"}),
    awful.key({ key_super, key_shift }, "l",             function () awful.spawn.with_shell("xtrlock") end,
              {description = "lock",                     group = "I/O"}),
    awful.key({ }, "XF86MonBrightnessUp",                function () run_powr_cmd("brightnessctl set +10%") end,
              {description = "brightness up",            group = "I/O"}),
    awful.key({ }, "XF86MonBrightnessDown",              function () run_powr_cmd("brightnessctl set 10%-") end,
              {description = "brightness down",          group = "I/O"}),
    awful.key({ key_super, key_meta }, "0",              function () run_powr_cmd("brightnessctl set +10%") end,
              {description = "brightness up",            group = "I/O"}),
    awful.key({ key_super, key_meta }, "9",              function () run_powr_cmd("brightnessctl set 10%-") end,
              {description = "brightness down",          group = "I/O"}),
    awful.key({ key_super, key_meta }, key_period,       function () run_powr_cmd("brightnessctl set +10%") end,
              {description = "brightness up",            group = "I/O"}),
    awful.key({ key_super, key_meta }, key_comma,        function () run_powr_cmd("brightnessctl set 10%-") end,
              {description = "brightness down",          group = "I/O"}),
    awful.key({ }, "XF86AudioRaiseVolume",               function () run_vol_cmd(cmd_vol_up) end,
              {description = "volume up",                group = "I/O"}),
    awful.key({ }, "XF86AudioLowerVolume",               function () run_vol_cmd("pactl set-sink-volume @DEFAULT_SINK@ -5%") end,
              {description = "volume down",              group = "I/O"}),
    awful.key({ }, "XF86AudioMute",                      function () run_vol_cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle") end,
              {description = "mute volume",              group = "I/O"}),
    awful.key({ }, "XF86AudioMicMute",                   function () run_mic_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle") end,
              {description = "mute mic",                 group = "I/O"}),
    awful.key({ key_super, key_meta }, key_plus,         function () run_vol_cmd(cmd_vol_up) end,
              {description = "volume up",                group = "I/O"}),
    awful.key({ key_super, key_meta }, key_minus,        function () run_vol_cmd("pactl set-sink-volume @DEFAULT_SINK@ -5%") end,
              {description = "volume down",              group = "I/O"}),
    awful.key({ key_super, key_meta }, key_up,           function () run_vol_cmd(cmd_vol_up) end,
              {description = "volume up",                group = "I/O"}),
    awful.key({ key_super, key_meta }, key_down,         function () run_vol_cmd("pactl set-sink-volume @DEFAULT_SINK@ -5%") end,
              {description = "volume down",              group = "I/O"}),
    awful.key({ key_super           }, "m",              function () run_vol_cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle") end,
              {description = "mute volume",              group = "I/O"}),
    awful.key({ key_super, key_meta }, key_bracketright, function () run_mic_cmd(cmd_mic_up) end,
              {description = "mic up",            group = "I/O"}),
    awful.key({ key_super, key_meta }, key_bracketleft,  function () run_mic_cmd("pactl set-source-volume @DEFAULT_SOURCE@ -5%") end,
              {description = "mic down",          group = "I/O"}),
    awful.key({ key_super, key_meta }, key_right,        function () run_mic_cmd(cmd_mic_up) end,
              {description = "mic up",            group = "I/O"}),
    awful.key({ key_super, key_meta }, key_left,         function () run_mic_cmd("pactl set-source-volume @DEFAULT_SOURCE@ -5%") end,
              {description = "mic down",          group = "I/O"}),
    awful.key({ key_super           }, "n",              function () run_mic_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle") end,
              {description = "mute mic",                 group = "I/O"}),
    -- cycle between Windows Virtual Desktops / Mac Spaces / Linux Workspaces
    awful.key({ key_control, key_meta }, key_left,   smart_cycle_prev,
              {description = "ws prev", group = "Window Manager"}),
    awful.key({ key_control, key_super }, key_left,   smart_cycle_prev,
              {description = "ws prev", group = "Window Manager"}),
    awful.key({ key_control, key_meta }, key_right,  smart_cycle_next,
              {description = "ws next", group = "Window Manager"}),
    awful.key({ key_control, key_super }, key_right,  smart_cycle_next,
              {description = "ws next", group = "Window Manager"}),
    -- awful.key({ key_control, key_meta }, key_left,   function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --prev --i3-mode") end,
    --           {description = "ws prev", group = "Window Manager"}),
    -- awful.key({ key_control, key_super }, key_left,   function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --prev --i3-mode") end,
    --           {description = "ws prev", group = "Window Manager"}),
    -- awful.key({ key_control, key_meta }, key_right,  function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --next --i3-mode") end,
    --           {description = "ws next", group = "Window Manager"}),
    -- awful.key({ key_control, key_super }, key_right,  function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --next --i3-mode") end,
    --           {description = "ws next", group = "Window Manager"}),
    awful.key({ key_control, key_meta }, key_space,  function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh") end,
              {description = "open Windows Virtual Desktops / Mac Spaces / Linux Workspaces manager", group = "App"}),
    awful.key({ key_control, key_super }, key_space,  function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh") end,
              {description = "open Windows Virtual Desktops / Mac Spaces / Linux Workspaces manager", group = "App"}),
    awful.key({ key_control, key_super }, key_tab,  function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh") end,
              {description = "open Windows Task View / Mac Mission Control", group = "App"}),
    awful.key({ key_control, key_meta }, key_tab,  function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh") end,
              {description = "open Windows Task View / Mac Mission Control", group = "App"}),
    awful.key({ key_control, key_super }, key_up,  function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh") end,
              {description = "open Windows Task View / Mac Mission Control", group = "App"}),
    awful.key({ key_control, key_meta }, key_up,  function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh") end,
              {description = "open Windows Task View / Mac Mission Control", group = "App"}),
    awful.key({ key_control, key_super }, "n", add_new_ws,
              {description = "ws new", group = "Window Manager"}),
    -- awful.key({ key_control, key_super }, "n", function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --plus --i3-mode") end,
    --           {description = "ws new", group = "Window Manager"}),
    awful.key({ key_control, key_super }, key_return,  function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --goto-ws") end,
              {description = "go to other ws", group = "Window Manager"}),
    awful.key({ key_control, key_super }, "x",  function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --mov-cur-win") end,
              {description = "move focused win to other ws", group = "Window Manager"}),
    awful.key({ key_control, key_shift, key_super }, "x",  function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --mov-cur-ws") end,
              {description = "move all win in cur ws to other ws", group = "Window Manager"}),
    -- awful.key({ modkey }, "Escape", awful.tag.history.restore,
    --           {description = "go back", group = "tag"}),
    -- awful.key({ modkey }, "j",
    --     function ()
    --         awful.client.focus.byidx( 1)
    --     end,
    --     {description = "focus next by index", group = "client"}
    -- ),
    -- awful.key({ modkey }, "k",
    --     function ()
    --         awful.client.focus.byidx(-1)
    --     end,
    --     {description = "focus previous by index", group = "client"}
    -- ),
    -- awful.key({ modkey }, "w", function () mymainmenu:show() end,
    --           {description = "show main menu", group = "awesome"}),
    awful.key({ key_super }, "a", function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-start-menu-mac-launchpad.sh --yoffset 32") end,
              {description = "open Windows Start Menu / Mac Launchpad", group = "Menu"}),
    awful.key({ key_meta }, "F1", function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-start-menu-mac-launchpad.sh --yoffset 32") end,
              {description = "open Windows Start Menu / Mac Launchpad", group = "Menu"}),
    awful.key({ key_super }, "F1", function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-start-menu-mac-launchpad.sh --yoffset 32") end,
              {description = "open Windows Start Menu / Mac Launchpad", group = "Menu"}),
    awful.key({ key_control }, key_escape, function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-start-menu-mac-launchpad.sh --yoffset 32") end,
              {description = "open Windows Start Menu / Mac Launchpad", group = "Menu"}),
    -- Layout manipulation
    -- awful.key({ modkey, "Shift"   }, "j", function () awful.client.swap.byidx(  1)    end,
    --           {description = "swap with next client by index", group = "client"}),
    -- awful.key({ modkey, "Shift"   }, "k", function () awful.client.swap.byidx( -1)    end,
    --           {description = "swap with previous client by index", group = "client"}),
    -- awful.key({ modkey, "Control" }, "j", function () awful.screen.focus_relative( 1) end,
    --           {description = "focus the next screen", group = "screen"}),
    -- awful.key({ modkey, "Control" }, "k", function () awful.screen.focus_relative(-1) end,
    --           {description = "focus the previous screen", group = "screen"}),
    -- awful.key({ modkey }, "u", awful.client.urgent.jumpto,
    --           {description = "jump to urgent client", group = "client"}),
    -- cycle between Windows Tasks / Mac applications / Linux windows
    awful.key({ key_meta },              key_tab,   cycle_win_next, {description = "cycle next win", group = "Window Manager"}),
    awful.key({ key_super },             key_tab,   cycle_win_next, {description = "cycle next win", group = "Window Manager"}),
    awful.key({ key_meta },              key_grave, cycle_win_next, {description = "cycle next win", group = "Window Manager"}),
    awful.key({ key_super },             key_grave, cycle_win_next, {description = "cycle next win", group = "Window Manager"}),
    awful.key({ key_meta,  key_shift },  key_tab,   cycle_win_prev, {description = "cycle prev win", group = "Window Manager"}),
    awful.key({ key_super, key_shift },  key_tab,   cycle_win_prev, {description = "cycle prev win", group = "Window Manager"}),
    awful.key({ key_meta,  key_shift },  key_grave, cycle_win_prev, {description = "cycle prev win", group = "Window Manager"}),
    awful.key({ key_super, key_shift },  key_grave, cycle_win_prev, {description = "cycle prev win", group = "Window Manager"}),
    -- awful.key({ key_meta },              key_tab,   function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --next --i3-mode") end, {description = "cycle next ws", group = "Window Manager"}),
    -- awful.key({ key_super },             key_tab,   function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --next --i3-mode") end, {description = "cycle next ws", group = "Window Manager"}),
    -- awful.key({ key_meta },              key_grave, function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --next --i3-mode") end, {description = "cycle next ws", group = "Window Manager"}),
    -- awful.key({ key_super },             key_grave, function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --next --i3-mode") end, {description = "cycle next ws", group = "Window Manager"}),
    -- awful.key({ key_meta,  key_shift },  key_tab,   function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --prev --i3-mode") end, {description = "cycle prev ws", group = "Window Manager"}),
    -- awful.key({ key_super, key_shift },  key_tab,   function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --prev --i3-mode") end, {description = "cycle prev ws", group = "Window Manager"}),
    -- awful.key({ key_meta,  key_shift },  key_grave, function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --prev --i3-mode") end, {description = "cycle prev ws", group = "Window Manager"}),
    -- awful.key({ key_super, key_shift },  key_grave, function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --prev --i3-mode") end, {description = "cycle prev ws", group = "Window Manager"}),
    -- awful.key({ modkey }, "Tab",
    --     function ()
    --         awful.client.focus.history.previous()
    --         if client.focus then
    --             client.focus:raise()
    --         end
    --     end,
    --     {description = "go back", group = "client"}),
    -- Standard program
    awful.key({ key_super }, key_return, function () awful.spawn("x-terminal-emulator") end,
              {description = "open Terminal Emulator", group = "App"}),
    awful.key({ key_control, key_meta }, "t", function () awful.spawn("x-terminal-emulator") end,
              {description = "open Terminal Emulator", group = "App"}),
    awful.key({ key_super }, "t", function () awful.spawn("x-terminal-emulator") end,
              {description = "open Terminal Emulator", group = "App"}),
    awful.key({ key_super }, "e", function () awful.spawn.with_shell("xdg-open .") end,
              {description = "open Windows File Explorer / Mac Finder / Linux File Manager", group = "App"}),
    awful.key({ key_super, key_shift }, "r", awesome.restart,
              {description = "Desktop Restart", group = "Window Manager"}),
    awful.key({ key_super, key_shift }, "k", function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/start-desktop.sh --kill") end,
              {description = "Desktop Kill", group = "Window Manager"}),
    awful.key({ key_control, key_meta }, key_delete, function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-powr-mnu.sh") end,
              {description = "open power menu", group = "App"}),
    awful.key({ key_control, key_super }, key_delete, function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-powr-mnu.sh") end,
              {description = "open power menu", group = "App"}),
    awful.key({ key_super, key_shift }, "e", function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-powr-mnu.sh") end,
              {description = "open power menu", group = "App"}),
    -- awful.key({ key_super, key_shift }, "e", awesome.quit,
    --           {description = "quit awesome", group = "Window Manager"}),
    -- WM control
    -- awful.key({ modkey }, "l",     function () awful.tag.incmwfact( 0.05)          end,
    --           {description = "increase master width factor", group = "layout"}),
    -- awful.key({ modkey }, "h",     function () awful.tag.incmwfact(-0.05)          end,
    --           {description = "decrease master width factor", group = "layout"}),
    -- awful.key({ modkey, "Shift"   }, "h",     function () awful.tag.incnmaster( 1, nil, true) end,
    --           {description = "increase the number of master clients", group = "layout"}),
    -- awful.key({ modkey, "Shift"   }, "l",     function () awful.tag.incnmaster(-1, nil, true) end,
    --           {description = "decrease the number of master clients", group = "layout"}),
    -- awful.key({ modkey, "Control" }, "h",     function () awful.tag.incncol( 1, nil, true)    end,
    --           {description = "increase the number of columns", group = "layout"}),
    -- awful.key({ modkey, "Control" }, "l",     function () awful.tag.incncol(-1, nil, true)    end,
    --           {description = "decrease the number of columns", group = "layout"}),
    awful.key({ key_super, key_shift }, key_pgdn, function () awful.layout.inc( 1)            end,
              {description = "Window Layout Next", group = "Window Manager"}),
    awful.key({ key_super, key_shift }, key_pgup, function () awful.layout.inc(-1)            end,
              {description = "Window Layout Previous", group = "Window Manager"}),
    -- awful.key({ modkey, "Control" }, "n",
    --           function ()
    --               local c = awful.client.restore()
    --               -- Focus restored client
    --               if c then
    --                 c:emit_signal(
    --                     "request::activate", "key.unminimize", {raise = true}
    --                 )
    --               end
    --           end,
    --           {description = "restore minimized", group = "client"}),
    -- Prompt
    -- awful.key({ modkey },            "r",     function () awful.screen.focused().mypromptbox:run() end,
    --           {description = "run prompt", group = "launcher"}),
    -- awful.key({ modkey }, "x",
    --           function ()
    --               awful.prompt.run {
    --                 prompt       = "Run Lua code: ",
    --                 textbox      = awful.screen.focused().mypromptbox.widget,
    --                 exe_callback = awful.util.eval,
    --                 history_path = awful.util.get_cache_dir() .. "/history_eval"
    --               }
    --           end,
    --           {description = "lua execute prompt", group = "awesome"}),
    -- Menubar
    -- awful.key({ modkey }, "p", function() menubar.show() end,
    --           {description = "show the menubar", group = "launcher"})
    awful.key({ key_super }, "d", function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-start-menu-mac-launchpad.sh --spotlight") end,
              {description = "open Mac Spotlight", group = "Run Launcher"}),
    awful.key({ key_super }, "r", function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-start-menu-mac-launchpad.sh --spotlight") end,
              {description = "open Mac Spotlight", group = "Run Launcher"}),
    awful.key({ key_meta }, key_space, function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-start-menu-mac-launchpad.sh --spotlight") end,
              {description = "open Mac Spotlight", group = "Run Launcher"}),
    awful.key({ key_super }, key_space, function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-start-menu-mac-launchpad.sh --spotlight") end,
              {description = "open Mac Spotlight", group = "Run Launcher"}),
    awful.key({ key_control, key_shift }, key_escape, function () awful.spawn.with_shell("x-terminal-emulator -e btop") end,
              {description = "open Windows Task Manager / Mac Activity Monitor", group = "App"}),
    awful.key({ key_super, key_meta }, key_escape, function () awful.spawn.with_shell("x-terminal-emulator -e btop") end,
              {description = "open Windows Task Manager / Mac Activity Monitor", group = "App"}),
    awful.key({ key_control, key_super }, "d", toggle_show_desktop,
              {description = "toggle show dekstop", group = "Window Manager"}),
    awful.key({ key_control, key_meta }, "d", toggle_show_desktop,
              {description = "toggle show dekstop", group = "Window Manager"}),
    awful.key({ key_super }, "F3", toggle_show_desktop,
              {description = "toggle show dekstop", group = "Window Manager"}),
    {}
)

local function set_client_tiling(c)
    if not c or not c.valid then return end
    if c.floating then
        c.saved_float_geo = c:geometry()
    end
    c.manual_tile_toggled  = true
    c.manual_float_toggled = false
    c.floating             = false
    c.ontop                = false
    c.above                = false
end

local function set_client_floating(c)
    if not c or not c.valid then return end
    local s = c.screen
    local cur_tag = c.first_tag or (s and s.selected_tag)
    if s and cur_tag then
        for _, other in ipairs(client.get(s)) do
            if other ~= c and other.valid and other.floating and not is_ignored_win(other) and
            other.instance ~= "welcome-window" and
            other.instance ~= "idle-window" and
            is_client_on_tag(other, cur_tag) then
                set_client_tiling(other)
            end
        end
    end
    c.manual_float_toggled = true
    c.manual_tile_toggled  = false
    c.fullscreen           = false
    c.maximized            = false
    c.maximized_horizontal = false
    c.maximized_vertical   = false
    c.floating             = true
    c.ontop                = true
    if c.saved_float_geo then
        c:geometry({
            width  = c.saved_float_geo.width,
            height = c.saved_float_geo.height,
        })
    else
        local wa = s and s.workarea
        if wa then
            c:geometry({
                width  = math.floor(wa.width * 0.8),
                height = math.floor(wa.height * 0.8),
            })
        end
    end
    awful.placement.centered(c, { honor_workarea = true })
end

local function toggle_client_float_tile(c)
    if not c or not c.valid then return end
    if c.floating then
        set_client_tiling(c)
    else
        set_client_floating(c)
    end
    if c.screen then
        awful.layout.arrange(c.screen)
    end
end

clientkeys = gears.table.join(
    -- awful.key({ modkey }, "f",
    --     function (c)
    --         c.fullscreen = not c.fullscreen
    --         c:raise()
    --     end,
    --     {description = "toggle fullscreen", group = "client"}),
    -- awful.key({ modkey, "Shift"   }, "c",      function (c) c:kill()                         end,
    --           {description = "close", group = "client"}),
    awful.key({ key_meta }, "F4",      function (c) c:kill()                         end,
              {description = "kill focused window", group = "Window Manager"}),
    awful.key({ key_super }, "q",      function (c) c:kill()                         end,
              {description = "kill focused window", group = "Window Manager"}),
    awful.key({ key_meta }, "q",      function (c) c:kill()                         end,
              {description = "kill focused window", group = "Window Manager"}),
    awful.key({ key_super, key_shift }, "q",   function (c) c:kill()                         end,
              {description = "kill focused window", group = "Window Manager"}),
    awful.key({ key_super, key_shift }, "t", toggle_client_float_tile,
              {description = "toggle floating",     group = "Window Manager"}),
    -- awful.key({ modkey, "Control" }, "space",  awful.client.floating.toggle                     ,
    --           {description = "toggle floating", group = "client"}),
    -- awful.key({ modkey, "Control" }, "Return", function (c) c:swap(awful.client.getmaster()) end,
    --           {description = "move to master", group = "client"}),
    -- awful.key({ modkey }, "o",      function (c) c:move_to_screen()               end,
    --           {description = "move to screen", group = "client"}),
    -- awful.key({ modkey }, "t",      function (c) c.ontop = not c.ontop            end,
    --           {description = "toggle keep on top", group = "client"}),
    -- awful.key({ modkey }, "n",
    --     function (c)
    --         -- The client currently has the input focus, so it cannot be
    --         -- minimized, since minimized clients can't have the focus.
    --         c.minimized = true
    --     end ,
    --     {description = "minimize", group = "client"}),
    -- awful.key({ modkey }, "m",
    --     function (c)
    --         c.maximized = not c.maximized
    --         c:raise()
    --     end ,
    --     {description = "(un)maximize", group = "client"}),
    -- awful.key({ modkey, "Control" }, "m",
    --     function (c)
    --         c.maximized_vertical = not c.maximized_vertical
    --         c:raise()
    --     end ,
    --     {description = "(un)maximize vertically", group = "client"}),
    -- awful.key({ modkey, "Shift"   }, "m",
    --     function (c)
    --         c.maximized_horizontal = not c.maximized_horizontal
    --         c:raise()
    --     end ,
    --     {description = "(un)maximize horizontally", group = "client"}),
    {}
)

-- Bind all key numbers to tags.
-- Be careful: we use keycodes to make it work on any keyboard layout.
-- This should map on the top row of your keyboard, usually 1 to 9.
-- for i = 1, 9 do
--     globalkeys = gears.table.join(globalkeys,
--         -- View tag only.
--         awful.key({ modkey }, "#" .. i + 9,
--                   function ()
--                         local screen = awful.screen.focused()
--                         local tag = screen.tags[i]
--                         if tag then
--                            tag:view_only()
--                         end
--                   end,
--                   {description = "go to ws ["..i.."]", group = "Window Manager"}),
--         -- Toggle tag display.
--         -- awful.key({ modkey, "Control" }, "#" .. i + 9,
--         --           function ()
--         --               local screen = awful.screen.focused()
--         --               local tag = screen.tags[i]
--         --               if tag then
--         --                  awful.tag.viewtoggle(tag)
--         --               end
--         --           end,
--         --           {description = "toggle tag #" .. i, group = "tag"}),
--         -- Move client to tag.
--         awful.key({ key_super, "Shift" }, "#" .. i + 9,
--                   function ()
--                       if client.focus then
--                           local tag = client.focus.screen.tags[i]
--                           if tag then
--                               client.focus:move_to_tag(tag)
--                           end
--                      end
--                   end,
--                   {description = "mov focused win to ws #"..i, group = "Window Manager"}),
--         -- Toggle tag on focused client.
--         -- awful.key({ modkey, "Control", "Shift" }, "#" .. i + 9,
--         --           function ()
--         --               if client.focus then
--         --                   local tag = client.focus.screen.tags[i]
--         --                   if tag then
--         --                       client.focus:toggle_tag(tag)
--         --                   end
--         --               end
--         --           end,
--         --           {description = "toggle focused client on tag #" .. i, group = "tag"}),
--         {}
--     )
-- end

for i = 1, 10 do
    local ws_pad = string.format("%02d", i)
    local keycode = "#" .. (i + 9)
    globalkeys = gears.table.join(globalkeys,
        -- go to other ws
        awful.key({ key_super }, keycode,
                  function ()
                      local screen = awful.screen.focused()
                      local tag = ensure_tag(screen, i)
                      if tag then
                          tag:view_only()
                      end
                  end,
                  {description = "go to ws ["..ws_pad.."]", group = "Window Manager"}),
        -- awful.key({ key_super }, keycode,
        --           function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --goto-ws --number " .. i) end,
        --           {description = "go to ws ["..ws_pad.."]", group = "Window Manager"}),
        -- move focused win to other ws
        awful.key({ key_super, key_shift }, keycode,
                  function ()
                      if client.focus then
                          local tag = ensure_tag(client.focus.screen, i)
                          if tag then
                              client.focus:tags({ tag })
                              tag:view_only()
                          end
                      end
                  end,
                  {description = "move focused win to ws ["..ws_pad.."]", group = "Window Manager"}),
        -- awful.key({ key_super, key_shift }, keycode,
        --           function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --mov-cur-win --number " .. i) end,
        --           {description = "move focused win to ws ["..ws_pad.."]", group = "Window Manager"}),
        -- move all win in cur ws to other ws
        awful.key({ key_super, key_control, key_shift }, keycode,
                  function ()
                      local screen = awful.screen.focused()
                      local cur_tag = screen.selected_tag
                      local target_tag = ensure_tag(screen, i)
                      if cur_tag and target_tag and cur_tag ~= target_tag then
                          for _, c in ipairs(client.get(screen)) do
                              if not is_ignored_win(c) and is_client_on_tag(c, cur_tag) then
                                  c:tags({ target_tag })
                              end
                          end
                          target_tag:view_only()
                      end
                  end,
                  {description = "move all win in cur ws to ws ["..ws_pad.."]", group = "Window Manager"})
        -- awful.key({ key_super, key_control, key_shift }, keycode,
        --           function () awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/rofi-windows-task-view-mac-mission-control.sh --mov-cur-ws --number " .. i) end,
        --           {description = "move all win in cur ws to ws ["..ws_pad.."]", group = "Window Manager"})
    )
end

clientbuttons = gears.table.join(
    awful.button({ }, 1, function (c)
        c:emit_signal("request::activate", "mouse_click", {raise = true})
    end),
    awful.button({ modkey }, 1, function (c)
        c:emit_signal("request::activate", "mouse_click", {raise = true})
        awful.mouse.client.move(c)
    end),
    awful.button({ modkey }, 3, function (c)
        c:emit_signal("request::activate", "mouse_click", {raise = true})
        awful.mouse.client.resize(c)
    end),
    {}
)

-- Set keys
root.keys(globalkeys)
-- }}}

-- {{{ Rules
-- Rules to apply to new clients (through the "manage" signal).
local tiling_whitelist = {
    -- {{{ Mandatory
    -- }}}
    
    -- {{{ Office
    { instance = "libreoffice",               class = "libreoffice-calc",                                           type = "normal", },
    { instance = "libreoffice",               class = "libreoffice-writer",                                         type = "normal", },
    { instance = "libreoffice",               class = "libreoffice-impress",                                        type = "normal", },
    -- }}}
    
    -- {{{ Terminal Emulator
    {                                         class = "Xfce4-terminal",                                             type = "normal", },
    {                                         class = "Tilix",                                                      type = "normal", },
    {                                         class = "Alacritty",                                                  type = "normal", },
    {                                         class = "kitty",                                                      type = "normal", },
    -- }}}
    
    -- {{{ Text Editor
    {                                         class = "Geany",                                                      type = "normal", },
    {                                         class = "Gedit",                                                      type = "normal", },
    {                                         class = "cudatext",                                                   type = "normal", },
    {                                         class = "NotepadNext",                                                type = "normal", },
    
    {                                         class = "com.microsoft.VSCode",                                       type = "normal", },
    -- }}}
    
    -- {{{ File Manager
    {                                         class = "Thunar",                                                     type = "normal", },
    {                                         class = "Nemo",                                                       type = "normal", },
    {                                         class = "Pcmanfm",                                                    type = "normal", },
    {                                         class = "Caja",                                                       type = "normal", },
    -- }}}
    
    -- {{{ Web Browser
    { instance = "brave-browser",             class = "Brave-browser",                                              type = "normal", },
    { instance = "vivaldi-stable",            class = "Vivaldi-stable",                                             type = "normal", },
    { instance = "Navigator",                 class = "firefox",                                                    type = "normal", },
    { instance = "epiphany",                  class = "epiphany",                                                   type = "normal", },
    { instance = "chromium",                  class = "Chromium",                                                   type = "normal", },
    -- }}}
    
    -- {{{ Screenrecorder
    { instance = "obs",                       class = "obs",                                              type = "normal", },
    -- }}}
}

local function is_launcher_win(c)
    local cls = c and c.class or ""
    return cls == "Rofi" or cls == "Xfce4-appfinder"
end

local function is_tiling_allowed(c)
    if not c or not c.valid then return false end
    local inst  = c.instance or ""
    local cls   = c.class or ""
    local title = c.name or ""
    local wtype = c.type or ""
    -- local wrole      = c.role or ""
    -- local is_modal   = c.modal or false
    -- local is_trans   = (c.transient_for ~= nil)
    -- local no_tbar    = c.requests_no_titlebar or false
    -- local is_urgent  = c.urgent or false
    -- local wmachine   = c.machine or ""
    -- local wpid       = c.pid
    for _, rule in ipairs(tiling_whitelist) do
        local match_inst  = (not rule.instance) or (inst  == rule.instance or inst:match(rule.instance))
        local match_class = (not rule.class)    or (cls   == rule.class    or cls:match(rule.class))
        local match_title = (not rule.title)    or (title == rule.title    or title:match(rule.title))
        local match_type  = (not rule.type)     or (wtype == rule.type     or wtype:match(rule.type))
        -- local match_role    = (not rule.role)                or (wrole == rule.role or wrole:match(rule.role))
        -- local match_modal   = (rule.modal == nil)            or (is_modal == rule.modal)
        -- local match_trans   = (rule.is_transient == nil)     or (is_trans == rule.is_transient)
        -- local match_no_tbar = (rule.no_titlebar == nil)      or (no_tbar == rule.no_titlebar)
        -- local match_urgent  = (rule.urgent == nil)           or (is_urgent == rule.urgent)
        -- local match_machine = (not rule.machine)             or (wmachine == rule.machine or wmachine:match(rule.machine))
        -- local match_pid     = (not rule.pid)                 or (wpid == rule.pid)
        if true and
            match_inst and
            match_class and
            match_title and
            match_type and
            -- match_role and
            -- match_modal and
            -- match_trans and
            -- match_no_tbar and
            -- match_urgent and
            -- match_machine and
            -- match_pid and
            true then
            return true
        end
    end
    return false
end

local desktop_managers = {
    { instance = "nemo-desktop",              class = "Nemo-desktop",               name = "^Desktop$",    },
    { instance = "spacefm",                   class = "Spacefm",                    name = "^spacefm$",    },
    { instance = "pcmanfm",                   class = "Pcmanfm",                    name = "^pcmanfm$",    },
    { instance = "xfdesktop",                 class = "Xfdesktop",                  name = "^Desktop$",    },
    { instance = "desktop_window",            class = "Caja",                       name = "^Desktop$",    },
}

local function is_desktop_mgr(c)
    if not c or not c.valid then return false end
    local inst  = c.instance or ""
    local cls   = c.class or ""
    local title = c.name or ""
    for _, dm in ipairs(desktop_managers) do
        if inst == dm.instance and cls == dm.class and title:match(dm.name) then
            return true
        end
    end
    return false
end

local desktop_mgr_props = {
    sticky            = true,
    floating          = true,
    fullscreen        = false,
    maximized         = false,
    below             = true,
    ontop             = false,
    border_width      = 0,
    titlebars_enabled = false,
    skip_taskbar      = true,
    size_hints_honor  = false,
}

local function sync_desktop_mgr_geo(c)
    if not c or not c.valid or not c.screen then return end
    local wa = c.screen.workarea
    local g  = c:geometry()
    if g.x ~= wa.x or g.y ~= wa.y or g.width ~= wa.width or g.height ~= wa.height then
        c:geometry(wa)
    end
end

local function desktop_mgr_cb(c)
    c.fullscreen   = false
    c.maximized    = false
    c.below        = true
    c.ontop        = false
    c.border_width = 0
    c:lower()
    sync_desktop_mgr_geo(c)
    c:connect_signal("property::geometry", sync_desktop_mgr_geo)
    c:connect_signal("property::fullscreen", function()
        if c.fullscreen then c.fullscreen = false end
        c:lower()
    end)
    c:connect_signal("property::ontop", function()
        if c.ontop then c.ontop = false end
        c:lower()
    end)
end

awful.rules.rules = {
    -- All clients will match this rule.
    {
        rule = { },
        properties = {
            border_width         = beautiful.border_width,
            border_color         = beautiful.border_normal,
            focus                = awful.client.focus.filter,
            raise                = true,
            keys                 = clientkeys,
            buttons              = clientbuttons,
            screen               = awful.screen.preferred,
            placement            = awful.placement.centered + awful.placement.no_offscreen,
            size_hints_honor     = false,
            maximized            = false,
            maximized_horizontal = false,
            maximized_vertical   = false,
            floating             = true,
            ontop                = true,
        },
    },
    -- Add titlebars to normal clients and dialogs
    {
        rule_any = {
            type = { "normal", "dialog" },
        },
        properties = { titlebars_enabled = true },
    },
    -- Desktop Manager rule
    { rule = { instance = "nemo-desktop",              class = "Nemo-desktop",               name = "^Desktop$",                                  },             properties = desktop_mgr_props, callback = desktop_mgr_cb, },
    { rule = { instance = "spacefm",                   class = "Spacefm",                    name = "^spacefm$",                                  },             properties = desktop_mgr_props, callback = desktop_mgr_cb, },
    { rule = { instance = "pcmanfm",                   class = "Pcmanfm",                    name = "^pcmanfm$",                                  },             properties = desktop_mgr_props, callback = desktop_mgr_cb, },
    { rule = { instance = "xfdesktop",                 class = "Xfdesktop",                  name = "^Desktop$",                                  },             properties = desktop_mgr_props, callback = desktop_mgr_cb, },
    { rule = { instance = "desktop_window",            class = "Caja",                       name = "^Desktop$",                                  },             properties = desktop_mgr_props, callback = desktop_mgr_cb, },
    -- Run Launcher and Menu rule
    { rule = { instance = "rofi",                      class = "Rofi",                                                                            },             properties = { floating = true, border_width = 0, titlebars_enabled = false, ontop = true, placement = awful.placement.centered, }, },
    { rule = { instance = "xfce4-appfinder",           class = "Xfce4-appfinder",                                                                 },             properties = { floating = true, border_width = 0, titlebars_enabled = false, ontop = true, placement = awful.placement.centered, buttons = gears.table.join(awful.button({ }, 1, function(c) c:emit_signal("request::activate", "mouse_click", { raise = true }) end)), } },
    -- Idle rule
    { rule = { instance = "xpenguins",                 class = "Xpenguins",                                                                       },             properties = { floating = true, border_width = 0, titlebars_enabled = false, focusable = false, skip_taskbar = true, sticky = true, below = true, ontop = false } },
}
-- }}}

-- {{{ Signals
local function apply_window_mode(c)
    if not c or not c.valid or not c.screen then return end
    if is_ignored_win(c) or is_launcher_win(c) then return end
    local is_floating_layout = (awful.layout.get(c.screen) == awful.layout.suit.floating)
    if is_tiling_allowed(c) and not is_floating_layout and not c.manual_float_toggled then
        c.floating             = false
        c.maximized            = false
        c.maximized_horizontal = false
        c.maximized_vertical   = false
        c.ontop                = false
        c.above                = false
        awful.layout.arrange(c.screen)
    elseif not is_tiling_allowed(c) and not c.manual_tile_toggled then
        if true and
        c.instance ~= "welcome-window" and
        c.instance ~= "idle-window" and
        true then
            local cur_tag = c.first_tag or c.screen.selected_tag
            if cur_tag then
                for _, other in ipairs(client.get(c.screen)) do
                    if other ~= c and other.valid and other.floating and not is_ignored_win(other) and
                    other.instance ~= "welcome-window" and
                    other.instance ~= "idle-window" and
                    is_client_on_tag(other, cur_tag) then
                        set_client_tiling(other)
                    end
                end
            end
        end
        c.floating  = true
        c.ontop     = true
        c.minimized = false
        awful.placement.centered(c, { honor_workarea = true })
    end
end

client.connect_signal("manage", function (c)
    -- -- Set the windows at the slave,
    -- -- i.e. put it at the end of others instead of setting it master.
    -- -- if not awesome.startup then awful.client.setslave(c) end
    -- if awesome.startup
    --   and not c.size_hints.user_position
    --   and not c.size_hints.program_position then
    --     -- Prevent clients from being unreachable after screen count changes.
    --     awful.placement.no_offscreen(c)
    -- end
    c.hidden               = false
    c.minimized            = false
    c.maximized            = false
    c.maximized_horizontal = false
    c.maximized_vertical   = false
    if not is_desktop_mgr(c) and c.class ~= "Xpenguins" then
        c.sticky = false
    end
    awful.placement.no_offscreen(c)
    apply_window_mode(c)
    if false or
        is_desktop_mgr(c) or
        c.class == "Xpenguins" or
        false then
        c.border_width = 0
        c.below = true
        c.ontop = false
        c:lower()
    else
        c:raise()
    end
    if c.screen then
        awful.layout.arrange(c.screen)
    end
end)

client.connect_signal("request::maximize", function(c, context)
    if context == "ewmh" and awful.layout.get(c.screen) ~= awful.layout.suit.floating then
        c.maximized = false
        c.floating  = false
        awful.layout.arrange(c.screen)
    end
end)

client.connect_signal("property::floating", function(c)
    if not c or not c.valid or is_ignored_win(c) or is_launcher_win(c) then return end
    if c.manual_float_toggled or c.manual_tile_toggled then
        c.ontop = c.floating
        if not c.floating then
            c.above = false
        end
    else
        apply_window_mode(c)
    end
end)

client.connect_signal("property::hidden", function(c)
    if not c or not c.valid then return end
    if c.hidden then
        c.hidden = false
    end
end)

client.connect_signal("property::sticky", function(c)
    if not c or not c.valid or is_desktop_mgr(c) or c.class == "Xpenguins" then return end
    if c.sticky then
        c.sticky = false
    end
end)

client.connect_signal("property::minimized", function(c)
    if not c or not c.valid or is_desktop_mgr(c) then return end
    local is_floating_layout = (c.screen and awful.layout.get(c.screen) == awful.layout.suit.floating)
    if c.minimized and (not is_floating_layout or not is_tiling_allowed(c)) then
        c.minimized = false
    end
end)

client.connect_signal("property::ontop", function(c)
    if not c or not c.valid or is_ignored_win(c) or is_launcher_win(c) then return end
    if c.ontop and not c.floating and c.screen and awful.layout.get(c.screen) ~= awful.layout.suit.floating then
        c.ontop = false
    end
end)

-- Add a titlebar if titlebars_enabled is set to true in the rules.
client.connect_signal("request::titlebars", function(c)
    -- buttons for the titlebar
    local buttons = gears.table.join(
        awful.button({ }, 1, function()
            c:emit_signal("request::activate", "titlebar", {raise = true})
            awful.mouse.client.move(c)
        end),
        awful.button({ }, 3, function()
            c:emit_signal("request::activate", "titlebar", {raise = true})
            awful.mouse.client.resize(c)
        end),
        {}
    )

    local float_btn  = awful.titlebar.widget.floatingbutton(c)
    float_btn:buttons(gears.table.join(
        awful.button({}, 1, function()
            toggle_client_float_tile(c)
        end)
    ))

    local function get_next_empty_ws_num(s)
        local max_ws_num = 1
        for _, t in ipairs(s.tags) do
            if t.selected or get_is_ws_not_empty(t) then
                local num = tonumber(t.name)
                if num and num > max_ws_num then
                    max_ws_num = num
                end
            end
        end
        return max_ws_num + 1
    end

    local function count_cur_tag_wins(s, cur_tag)
        if not s or not cur_tag then return 0 end
        local cnt = 0
        for _, win in ipairs(client.get(s)) do
            if not is_ignored_win(win) and is_client_on_tag(win, cur_tag) then
                cnt = cnt + 1
            end
        end
        return cnt
    end

    -- [-] Move window to next empty workspace without switching workspace (rofi-windows-task-view-mac-mission-control.sh --move-cur-win --away)
    local min_btn = awful.titlebar.widget.minimizebutton(c)
    min_btn:buttons(gears.table.join(
        awful.button({}, 1, function()
            local s = c.screen
            if not s then return end
            local tgt_num = get_next_empty_ws_num(s)
            local target_tag = ensure_tag(s, tgt_num)
            if target_tag then
                c:tags({ target_tag })
                awful.layout.arrange(s)
            end
        end)
    ))

    -- [O] Move window to next empty workspace & follow (--mov-cur-win)
    -- [V] When solo in workspace, tile together with the workspace on its left
    local max_is_hovered = false
    local max_btn = wibox.widget {
        image  = beautiful.titlebar_maximized_button_focus_inactive,
        resize = true,
        widget = wibox.widget.imagebox,
    }
    local function update_max_btn_icon()
        if not c.valid or not c.screen then return end
        local cur_tag = c.first_tag
        local is_solo = (count_cur_tag_wins(c.screen, cur_tag) <= 1)
        if is_solo then
            max_btn.image = max_is_hovered
                and beautiful.titlebar_maximized_button_focus_active_hover
                or  beautiful.titlebar_maximized_button_focus_active
        else
            max_btn.image = max_is_hovered
                and beautiful.titlebar_maximized_button_focus_inactive_hover
                or  beautiful.titlebar_maximized_button_focus_inactive
        end
    end
    max_btn:connect_signal("mouse::enter", function()
        max_is_hovered = true
        update_max_btn_icon()
    end)
    max_btn:connect_signal("mouse::leave", function()
        max_is_hovered = false
        update_max_btn_icon()
    end)
    max_btn:buttons(gears.table.join(
        awful.button({}, 1, function()
            local s = c.screen
            if not s then return end
            local cur_tag = c.first_tag
            local is_solo = (count_cur_tag_wins(s, cur_tag) <= 1)
            if is_solo then
                -- [V] Tile together with the workspace on the left
                local left_tag = nil
                for _, t in ipairs(s.tags) do
                    if t == cur_tag then
                        break
                    end
                    if get_is_ws_not_empty(t) then
                        left_tag = t
                    end
                end
                if not left_tag and cur_tag and cur_tag.index > 1 then
                    left_tag = s.tags[cur_tag.index - 1]
                end
                if left_tag then
                    c.manual_tile_toggled  = true
                    c.manual_float_toggled = false
                    c.floating             = false
                    c.ontop                = false
                    c.above                = false
                    c:tags({ left_tag })
                    left_tag:view_only()
                    awful.layout.arrange(s)
                end
            else
                -- [O] Move window to next empty workspace & switch to it
                local tgt_num = get_next_empty_ws_num(s)
                local target_tag = ensure_tag(s, tgt_num)
                if target_tag then
                    c:tags({ target_tag })
                    target_tag:view_only()
                    awful.layout.arrange(s)
                end
            end
        end)
    ))

    local close_btn = awful.titlebar.widget.closebutton(c)

    local titlebar_btn_group = wibox.layout.fixed.horizontal()
    titlebar_btn_group.spacing = 4
    titlebar_btn_group:add(float_btn)
    titlebar_btn_group:add(min_btn)
    titlebar_btn_group:add(max_btn)
    titlebar_btn_group:add(close_btn)

    local function schedule_update_max_btn()
        gears.timer.delayed_call(update_max_btn_icon)
    end
    client.connect_signal("manage", schedule_update_max_btn)
    client.connect_signal("unmanage", schedule_update_max_btn)
    client.connect_signal("tagged", schedule_update_max_btn)
    client.connect_signal("untagged", schedule_update_max_btn)
    tag.connect_signal("property::selected", schedule_update_max_btn)
    c:connect_signal("unmanage", function()
        client.disconnect_signal("manage", schedule_update_max_btn)
        client.disconnect_signal("unmanage", schedule_update_max_btn)
        client.disconnect_signal("tagged", schedule_update_max_btn)
        client.disconnect_signal("untagged", schedule_update_max_btn)
        tag.disconnect_signal("property::selected", schedule_update_max_btn)
    end)
    update_max_btn_icon()

    awful.titlebar(c, { size = 16 }) : setup {
        { -- Left
            {
                titlebar_btn_group,
                {
                    awful.titlebar.widget.iconwidget(c),
                    buttons = buttons,
                    layout  = wibox.layout.fixed.horizontal,
                },
                spacing = 4,
                layout  = wibox.layout.fixed.horizontal,
            },
            top    = 2,
            bottom = 2,
            left   = 4,
            right  = 6,
            widget = wibox.container.margin,
        },
        { -- Middle
            {
                { -- Title
                    align  = "left",
                    widget = awful.titlebar.widget.titlewidget(c)
                },
                right  = 6,
                widget = wibox.container.margin,
            },
            buttons = buttons,
            layout  = wibox.layout.flex.horizontal,
        },
        nil, -- Right
        -- { -- Right
        --     -- awful.titlebar.widget.floatingbutton(c),
        --     -- awful.titlebar.widget.ontopbutton(c),
        --     -- awful.titlebar.widget.stickybutton(c),
        --     -- awful.titlebar.widget.minimizebutton(c),
        --     -- awful.titlebar.widget.maximizedbutton(c),
        --     top    = 2,
        --     bottom = 2,
        --     right  = 4,
        --     widget = wibox.container.margin,
        -- },
        layout = wibox.layout.align.horizontal,
    }
end)

-- Enable sloppy focus, so that focus follows mouse.
-- client.connect_signal("mouse::enter", function(c)
--     c:emit_signal("request::activate", "mouse_enter", {raise = false})
-- end)

client.connect_signal("focus", function(c)
    if is_desktop_mgr(c) then
        c.border_width = 0
        c.below = true
        c.ontop = false
        c:lower()
        return
    end
    c.border_color = beautiful.border_focus or "#FF1493"
end)
client.connect_signal("unfocus", function(c) c.border_color = beautiful.border_normal or "#666666" end)

-- ws.sh --untrail-mode
local is_syncing_ws = false
local function sync_trailing_ws()
    is_syncing_ws = false
    if awesome.startup then return end
    for s in screen do
        local cur_idx = nil
        local max_non_empty_idx = 1
        for i, t in ipairs(s.tags) do
            if t.selected then
                cur_idx = i
            end
            if get_is_ws_not_empty(t) then
                max_non_empty_idx = i
            end
        end
        if not cur_idx then return end
        local target_len = math.max(1, cur_idx, max_non_empty_idx)
        local cur_len = #s.tags
        if target_len < cur_len then
            for i = cur_len, target_len + 1, -1 do
                local t = s.tags[i]
                if t and t.screen and not t.selected and not get_is_ws_not_empty(t) then
                    for _, c in ipairs(t:clients()) do
                        if c.valid and not is_desktop_mgr(c) and c.class ~= "Xpenguins" then
                            c:kill()
                        end
                    end
                    t:delete()
                end
            end
        end
    end
end
client.connect_signal("untagged", function(c)
    if not c or not c.valid or is_desktop_mgr(c) or c.class == "Xpenguins" then return end
    if #c:tags() == 0 and c.screen and c.screen.selected_tag then
        c:tags({ c.screen.selected_tag })
    end
end)
client.connect_signal("tagged", function(c, new_tag)
    if not c or not c.valid or is_desktop_mgr(c) or c.class == "Xpenguins" then return end
    if #c:tags() > 1 and new_tag then
        c:tags({ new_tag })
    end
end)
local function schedule_sync_trailing_ws()
    if is_syncing_ws then return end
    is_syncing_ws = true
    gears.timer.delayed_call(sync_trailing_ws)
end
for _, sig in ipairs({ "manage", "unmanage", "tagged", "untagged" }) do
    client.connect_signal(sig, schedule_sync_trailing_ws)
end
tag.connect_signal("property::selected", schedule_sync_trailing_ws)
schedule_sync_trailing_ws()

awesome.connect_signal("exit", function(is_restarting)
    for _, pid in ipairs(spawned_indicator_pids) do
        awesome.kill(-pid, 9)
        awesome.kill(pid, 9)
    end
    if not is_restarting then return end
    local s = awful.screen.focused() or screen[1]
    if not s or #s.tags == 0 then return end
    local names = {}
    local layouts = {}
    local selected_idx = 1
    for i, t in ipairs(s.tags) do
        table.insert(names, string.format("%q", t.name))
        if t.selected then
            selected_idx = i
        end
        local l_idx = 1
        for idx, l in ipairs(awful.layout.layouts) do
            if l == t.layout then
                l_idx = idx
                break
            end
        end
        table.insert(layouts, tostring(l_idx))
    end
    local f = io.open(last_session_state_file, "w")
    if f then
        f:write(string.format(
            "return { names = { %s }, layouts = { %s }, selected = %d }\n",
            table.concat(names, ", "),
            table.concat(layouts, ", "),
            selected_idx
        ))
        f:close()
    end
end)

awful.spawn.with_shell("~/willyhorizont.github.io/linux-debian-lxde/start-desktop.sh")
-- }}}
