def is_ignored($win; $rules):
    ([
        $rules[] |
        select(
            (($win.window_properties.instance // "") == .inst) and
            (($win.window_properties.class // "") == .cls) and
            (.title == "" or (($win.window_properties.title // "") | test(.title)))
        )
    ] | length) > 0;

def is_whitelisted($inst; $cls):
    (
        [
            # Exact instance
            "libreoffice.libreoffice-calc",
            "libreoffice.libreoffice-writer",
            "libreoffice.libreoffice-impress",
            "brave-browser.Brave-browser",
            "vivaldi-stable.Vivaldi-stable",
            "Navigator.firefox",
            "epiphany.epiphany",
            "chromium.Chromium",
            "obs.obs",
            empty
        ] | index($inst + "." + $cls) != null
    ) or (
        [
            # Exact Class only
            "Xfce4-terminal",
            "Tilix",
            "Alacritty",
            "kitty",
            "Geany",
            "Gedit",
            "cudatext",
            "NotepadNext",
            "com.microsoft.VSCode",
            "Thunar",
            "Nemo",
            "Pcmanfm",
            "Caja",
            empty
        ] | index($cls) != null
    );

def is_desktop_mgr($props):
    (
        ($props.instance == "nemo-desktop"   and $props.class == "Nemo-desktop" and $props.title == "Desktop") or
        ($props.instance == "spacefm"        and $props.class == "Spacefm"      and $props.title == "spacefm") or
        ($props.instance == "pcmanfm"        and $props.class == "Pcmanfm"      and $props.title == "pcmanfm") or
        ($props.instance == "xfdesktop"      and $props.class == "Xfdesktop"    and $props.title == "Desktop") or
        ($props.instance == "desktop_window" and $props.class == "Caja"         and $props.title == "Desktop") or
        false
    );
