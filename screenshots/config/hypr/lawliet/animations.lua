-- Animations : ouvertures avec un léger rebond, bureaux qui glissent.
-- La vitesse est en dixièmes de seconde (5 = une demi-seconde).

-- Coupées si le mode économie (SUPER+F3) est en service : voir apparence.lua.
local apparence = require("lawliet.apparence")

hl.config({ animations = { enabled = not apparence.economie_active() } })

hl.curve("doux",    { type = "bezier", points = { { 0.23, 1 },    { 0.32, 1 } } })
hl.curve("rebond",  { type = "bezier", points = { { 0.34, 1.35 }, { 0.64, 1 } } })
hl.curve("lineaire", { type = "bezier", points = { { 0, 0 },      { 1, 1 } } })
hl.curve("ressort", { type = "spring", mass = 1, stiffness = 240, damping = 24 })

-- Fenêtres
hl.animation({ leaf = "windows",     enabled = true, speed = 4.5, spring = "ressort" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 4,   bezier = "rebond", style = "popin 85%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 2,   bezier = "doux",   style = "popin 90%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4.5, spring = "ressort" })

-- Fondus
hl.animation({ leaf = "fade",       enabled = true, speed = 3,   bezier = "doux" })
hl.animation({ leaf = "fadeIn",     enabled = true, speed = 2,   bezier = "doux" })
hl.animation({ leaf = "fadeOut",    enabled = true, speed = 1.5, bezier = "doux" })
hl.animation({ leaf = "fadeShadow", enabled = true, speed = 3,   bezier = "doux" })
hl.animation({ leaf = "border",     enabled = true, speed = 4,   bezier = "doux" })

-- Calques (lanceurs, menus d'autres programmes). Ceux de Noctalia ont leurs
-- propres animations : voir regles.lua.
hl.animation({ leaf = "layers",    enabled = true, speed = 3,   bezier = "doux",     style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "lineaire", style = "fade" })

-- Bureaux : glissement horizontal, comme dans GNOME
hl.animation({ leaf = "workspaces",       enabled = true, speed = 4.5, bezier = "doux", style = "slidefade 12%" })
-- Espace des fenêtres réduites : arrive par le bas
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4,   bezier = "doux", style = "slidevert" })
