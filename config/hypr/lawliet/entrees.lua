-- Variables d'environnement, clavier, souris, pavé tactile.

local prefs = require("lawliet.preferences")

-- Les écrans sont réglés dans ecrans.lua (menu SUPER+P).

-- Curseur : le thème choisi dans preferences.lua, sinon celui du système
if prefs.curseur and prefs.curseur ~= "" then
    hl.env("XCURSOR_THEME", prefs.curseur)
end
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Applications Qt : thème géré par qt6ct, que Noctalia recolore
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

-- Applications Electron (Obsidian, Discord, VS Code) en Wayland natif : texte net
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

hl.config({
    input = {
        kb_layout  = prefs.clavier,
        kb_variant = prefs.clavier_variante,

        numlock_by_default = true,
        repeat_delay = 500,   -- mêmes valeurs que dans GNOME
        repeat_rate  = 33,

        follow_mouse = prefs.focus_au_survol and 1 or 2,
        sensitivity  = 0,

        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            disable_while_typing = true,
            clickfinger_behavior = false,  -- clic droit par zone, comme dans GNOME
        },
    },

    gestures = {
        workspace_swipe_forever = true,  -- on peut enchaîner plusieurs bureaux d'un seul geste
    },

    cursor = {
        inactive_timeout = 0,
    },
})

-- Trois doigts à l'horizontale : changer de bureau
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})
