---------------------------
-- willyhorizont.github.io XL theme --
---------------------------

local theme_assets = require("beautiful.theme_assets")
local xresources   = require("beautiful.xresources")
local gears        = require("gears")
local dpi          = xresources.apply_dpi
local gfs          = require("gears.filesystem")
local themes_path  = gfs.get_configuration_dir() .. "themes/xl/"
local tb_dir = themes_path .. "titlebar/"

local theme = {}

theme.font          = "JetBrains Mono 8"

theme.bg_normal             = "#FFFFFF"
theme.bg_focus              = "#FFFFFF"
theme.bg_urgent             = "#FF0000"
theme.bg_minimize           = "#FF0000"
theme.bg_systray    = theme.bg_normal

theme.fg_normal             = "#000000"
theme.fg_focus              = "#000000"
theme.fg_urgent             = "#000000"
theme.fg_minimize           = "#000000"

theme.titlebar_bg_normal    = "#EEEEEE"
theme.titlebar_fg_normal    = "#666666"
theme.titlebar_bg_focus     = "#FFFFFF"
theme.titlebar_fg_focus     = "#000000"

theme.useless_gap           = dpi(2)
theme.gap_single_client     = true
theme.border_width          = dpi(2)
theme.border_normal         = "#666666"
theme.border_focus          = "#FF1493"
theme.border_marked         = "#00ADD8"

theme.hotkeys_bg               = "#000000"
theme.hotkeys_fg               = "#FF1493"
theme.hotkeys_modifiers_fg     = "#FF1493"
theme.hotkeys_border_color     = "#FF1493"
theme.hotkeys_border_width     = dpi(2)
theme.hotkeys_label_bg         = "#00ADD8"
theme.hotkeys_label_fg         = "#000000"
theme.hotkeys_font             = "JetBrains Mono 8"
theme.hotkeys_description_font = "JetBrains Mono 8"
theme.hotkeys_group_margin     = dpi(8)

-- There are other variable sets
-- overriding the default one when
-- defined, the sets are:
-- taglist_[bg|fg]_[focus|urgent|occupied|empty|volatile]
-- tasklist_[bg|fg]_[focus|urgent]
-- titlebar_[bg|fg]_[normal|focus]
-- tooltip_[font|opacity|fg_color|bg_color|border_width|border_color]
-- mouse_finder_[color|timeout|animate_timeout|radius|factor]
-- prompt_[fg|bg|fg_cursor|bg_cursor|font]
-- hotkeys_[bg|fg|border_width|border_color|shape|opacity|modifiers_fg|label_bg|label_fg|group_margin|font|description_font]
-- Example:
--theme.taglist_bg_focus = "#ff0000"

-- Generate taglist squares:
local taglist_square_size = dpi(4)
theme.taglist_squares_sel = theme_assets.taglist_squares_sel(
    taglist_square_size, theme.fg_normal
)
theme.taglist_squares_unsel = theme_assets.taglist_squares_unsel(
    taglist_square_size, theme.fg_normal
)

-- Variables set for theming notifications:
-- notification_font
-- notification_[bg|fg]
-- notification_[width|height|margin]
-- notification_[border_color|border_width|shape|opacity]

-- Variables set for theming the menu:
-- menu_[bg|fg]_[normal|focus]
-- menu_[border_color|border_width]

theme.menu_submenu_icon = themes_path .. "submenu.png"
theme.menu_height       = dpi(15)
theme.menu_width        = dpi(100)

-- You can add as many variables as
-- you wish and access them by using
-- beautiful.variable in your rc.lua
--theme.bg_widget = "#cc0000"

-- Define the image to load

theme.titlebar_close_button_normal                    = tb_dir .. "close.png"
theme.titlebar_close_button_focus                     = tb_dir .. "close.png"
theme.titlebar_close_button_normal_hover              = tb_dir .. "close-hover.png"
theme.titlebar_close_button_focus_hover               = tb_dir .. "close-hover.png"
theme.titlebar_minimize_button_normal                 = tb_dir .. "minimize.png"
theme.titlebar_minimize_button_focus                  = tb_dir .. "minimize.png"
theme.titlebar_minimize_button_normal_hover           = tb_dir .. "minimize-hover.png"
theme.titlebar_minimize_button_focus_hover            = tb_dir .. "minimize-hover.png"
theme.titlebar_floating_button_normal_inactive        = tb_dir .. "float.png"
theme.titlebar_floating_button_focus_inactive         = tb_dir .. "float.png"
theme.titlebar_floating_button_normal_active          = tb_dir .. "tile.png"
theme.titlebar_floating_button_focus_active           = tb_dir .. "tile.png"
theme.titlebar_floating_button_normal_inactive_hover  = tb_dir .. "float-hover.png"
theme.titlebar_floating_button_focus_inactive_hover   = tb_dir .. "float-hover.png"
theme.titlebar_floating_button_normal_active_hover    = tb_dir .. "tile-hover.png"
theme.titlebar_floating_button_focus_active_hover     = tb_dir .. "tile-hover.png"
theme.titlebar_maximized_button_normal_inactive       = tb_dir .. "maximize.png"
theme.titlebar_maximized_button_focus_inactive        = tb_dir .. "maximize.png"
theme.titlebar_maximized_button_normal_active         = tb_dir .. "unmaximize.png"
theme.titlebar_maximized_button_focus_active          = tb_dir .. "unmaximize.png"
theme.titlebar_maximized_button_normal_inactive_hover = tb_dir .. "maximize-hover.png"
theme.titlebar_maximized_button_focus_inactive_hover  = tb_dir .. "maximize-hover.png"
theme.titlebar_maximized_button_normal_active_hover   = tb_dir .. "unmaximize-hover.png"
theme.titlebar_maximized_button_focus_active_hover    = tb_dir .. "unmaximize-hover.png"

local function layout_icon(filename)
    return gears.color.recolor_image(themes_path .. "layouts/" .. filename, "#FF1493")
end

theme.wallpaper = themes_path .. "background_white.png"

-- You can use your own layout icons like this:
theme.layout_fairh      = layout_icon("fairhw.png")
theme.layout_fairv      = layout_icon("fairvw.png")
-- theme.layout_floating   = layout_icon("floatingw.png")
-- theme.layout_magnifier  = layout_icon("magnifierw.png")
-- theme.layout_max        = layout_icon("maxw.png")
-- theme.layout_fullscreen = layout_icon("fullscreenw.png")
theme.layout_tilebottom = layout_icon("tilebottomw.png")
theme.layout_tileleft   = layout_icon("tileleftw.png")
theme.layout_tile       = layout_icon("tilew.png")
theme.layout_tiletop    = layout_icon("tiletopw.png")
theme.layout_spiral     = layout_icon("spiralw.png")
theme.layout_dwindle    = layout_icon("dwindlew.png")
theme.layout_cornernw   = layout_icon("cornernww.png")
theme.layout_cornerne   = layout_icon("cornernew.png")
theme.layout_cornersw   = layout_icon("cornersww.png")
theme.layout_cornerse   = layout_icon("cornersew.png")

-- Generate Awesome icon:
theme.awesome_icon = theme_assets.awesome_icon(
    theme.menu_height, theme.bg_focus, theme.fg_focus
)

-- Define the icon theme for application icons. If not set then the icons
-- from /usr/share/icons and /usr/share/icons/hicolor will be used.
-- theme.icon_theme = nil
theme.icon_theme = "Papirus"

return theme

-- vim: filetype=lua:expandtab:shiftwidth=4:tabstop=8:softtabstop=4:textwidth=80
