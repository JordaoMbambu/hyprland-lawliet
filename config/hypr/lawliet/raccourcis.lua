-- Raccourcis clavier et souris.
--
-- Chaque raccourci est déclaré avec lier(touches, affichage, description, action).
-- La description sert aussi à fabriquer l'aide affichée par SUPER+F1 : un
-- raccourci ajouté ici apparaît donc tout seul dans l'aide.

local prefs      = require("lawliet.preferences")
local apparence  = require("lawliet.apparence")
local reduire    = require("lawliet.reduire")
local ecrans     = require("lawliet.ecrans")

local aide = {}

local function lier(touches, affichage, description, action, options)
    options = options or {}
    if description then
        options.description = description
        aide[#aide + 1] = affichage .. "\t" .. description
    end
    return hl.bind(touches, action, options)
end

local function titre(texte)
    aide[#aide + 1] = "── " .. texte .. " ──"
end

local function cmd(commande) return hl.dsp.exec_cmd(commande) end
local function noctalia(message) return hl.dsp.exec_cmd("noctalia msg " .. message) end

local fichier_aide = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/lawliet-raccourcis.txt"

-- ── Applications ───────────────────────────────────────────────────────────
titre("Applications")
if prefs.super_seul_ouvre_lanceur then
    lier("SUPER + Super_L", "Super (seul)", "Ouvrir le lanceur d'applications", noctalia("panel-toggle launcher"), { release = true })
end
lier("SUPER + A",           "Super + A",        "Ouvrir le lanceur d'applications", noctalia("panel-toggle launcher"))
lier("SUPER + space",       "Super + Espace",   nil,                                 noctalia("panel-toggle launcher"))
lier("SUPER + Return",      "Super + Entrée",   "Terminal",                          cmd(prefs.terminal))
lier("CTRL + ALT + T",      "Ctrl + Alt + T",   nil,                                 cmd(prefs.terminal))
lier("SUPER + E",           "Super + E",        "Fichiers",                          cmd(prefs.fichiers))
lier("SUPER + B",           "Super + B",        "Navigateur web",                    cmd(prefs.navigateur))
lier("SUPER + R",           "Super + R",        "Lanceur de secours (hyprlauncher)", cmd("hyprlauncher"))

-- ── Panneaux ───────────────────────────────────────────────────────────────
titre("Panneaux")
lier("SUPER + N",           "Super + N",        "Réglages rapides et notifications", noctalia("panel-toggle control-center"))
lier("SUPER + V",           "Super + V",        "Historique du presse-papiers",      noctalia("panel-toggle clipboard"))
lier("SUPER + semicolon",   "Super + ;",        "Émojis",                            noctalia("panel-toggle launcher /emo"))
lier("SUPER + I",           "Super + I",        "Réglages du bureau",                noctalia("settings-toggle"))
lier("SUPER + SHIFT + W",   "Super + Maj + W",  "Choisir le fond d'écran",           noctalia("panel-toggle wallpaper"))
lier("SUPER + P",           "Super + P",        "Écrans : dupliquer, étendre, un seul écran", cmd(ecrans.menu))
hl.bind("XF86Display", cmd(ecrans.menu))   -- touche « projecteur » du clavier, s'il y en a une
lier("SUPER + F1",          "Super + F1",       "Afficher cette aide",               cmd("noctalia dmenu -p 'Raccourcis' < '" .. fichier_aide .. "' > /dev/null"))

-- ── Session ────────────────────────────────────────────────────────────────
titre("Session")
lier("SUPER + L",              "Super + L",            "Verrouiller l'écran",                   noctalia("session lock"))
lier("CTRL + ALT + Delete",    "Ctrl + Alt + Suppr",   "Menu éteindre, redémarrer, déconnecter", noctalia("panel-toggle session"))
lier("SUPER + Escape",         "Super + Échap",        nil,                                      noctalia("panel-toggle session"))
lier("CTRL + ALT + BackSpace", "Ctrl + Alt + Retour",  "Quitter Hyprland (secours)",
    cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

-- ── Fenêtres ───────────────────────────────────────────────────────────────
titre("Fenêtres")
lier("SUPER + Q",           "Super + Q",        "Fermer la fenêtre",                 hl.dsp.window.close())
lier("ALT + F4",            "Alt + F4",         nil,                                 hl.dsp.window.close())
lier("SUPER + F",           "Super + F",        "Agrandir ou restaurer", hl.dsp.window.fullscreen({ mode = "maximized" }))
lier("SUPER + SHIFT + F",   "Super + Maj + F",  "Plein écran",                       hl.dsp.window.fullscreen({ mode = "fullscreen" }))
lier("SUPER + H",           "Super + H",        "Réduire la fenêtre, ou la ressortir si elle est réduite", reduire.basculer)
lier("SUPER + SHIFT + H",   "Super + Maj + H",  "Voir les fenêtres réduites",        reduire.montrer)
lier("SUPER + W",           "Super + W",        "Fenêtre flottante ou en mosaïque",  hl.dsp.window.float({ action = "toggle" }))
lier("SUPER + J",           "Super + J",        "Inverser le sens du partage",       hl.dsp.layout("togglesplit"))
lier("SUPER + equal",       "Super + =",        "Remettre la fenêtre en 50/50 avec sa voisine", hl.dsp.layout("splitratio 1 exact"))
lier("ALT + Tab",           "Alt + Tab",        "Passer d'une fenêtre à l'autre",    noctalia("window-switcher hold"))
lier("SUPER + Tab",         "Super + Tab",      nil,                                 noctalia("window-switcher hold"))

lier("SUPER + left",  "Super + flèches", "Donner le clavier à la fenêtre voisine", hl.dsp.focus({ direction = "left" }))
lier("SUPER + right", "", nil, hl.dsp.focus({ direction = "right" }))
lier("SUPER + up",    "", nil, hl.dsp.focus({ direction = "up" }))
lier("SUPER + down",  "", nil, hl.dsp.focus({ direction = "down" }))

lier("SUPER + SHIFT + left",  "Super + Maj + flèches", "Déplacer la fenêtre", hl.dsp.window.move({ direction = "left" }))
lier("SUPER + SHIFT + right", "", nil, hl.dsp.window.move({ direction = "right" }))
lier("SUPER + SHIFT + up",    "", nil, hl.dsp.window.move({ direction = "up" }))
lier("SUPER + SHIFT + down",  "", nil, hl.dsp.window.move({ direction = "down" }))

lier("SUPER + CTRL + left",  "Super + Ctrl + flèches", "Redimensionner la fenêtre", hl.dsp.window.resize({ x = -40, y = 0, relative = true }), { repeating = true })
lier("SUPER + CTRL + right", "", nil, hl.dsp.window.resize({ x = 40,  y = 0,   relative = true }), { repeating = true })
lier("SUPER + CTRL + up",    "", nil, hl.dsp.window.resize({ x = 0,   y = -40, relative = true }), { repeating = true })
lier("SUPER + CTRL + down",  "", nil, hl.dsp.window.resize({ x = 0,   y = 40,  relative = true }), { repeating = true })

lier("SUPER + mouse:272", "Super + clic gauche", "Déplacer la fenêtre à la souris",       hl.dsp.window.drag(),   { mouse = true })
lier("SUPER + mouse:273", "Super + clic droit",  "Redimensionner la fenêtre à la souris", hl.dsp.window.resize(), { mouse = true })

-- ── Bureaux ────────────────────────────────────────────────────────────────
titre("Bureaux")
-- Rangée de chiffres : on lie la position physique des touches (code:10 = la
-- touche « & 1 »), ce qui marche quelle que soit la disposition du clavier.
for i = 1, 10 do
    local touche = "code:" .. (9 + i)
    hl.bind("SUPER + " .. touche,         hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. touche, hl.dsp.window.move({ workspace = i }))
end
aide[#aide + 1] = "Super + & é \" ' ( - è _ ç à\tAller au bureau 1 à 10"
aide[#aide + 1] = "Super + Maj + & é \" ' ( …\tEnvoyer la fenêtre sur ce bureau"

lier("SUPER + Next",          "Super + Page suivante",    "Bureau suivant",   hl.dsp.focus({ workspace = "r+1" }))
lier("SUPER + Prior",         "Super + Page précédente",  "Bureau précédent", hl.dsp.focus({ workspace = "r-1" }))
lier("CTRL + ALT + right",    "Ctrl + Alt + → / ←",       nil,                hl.dsp.focus({ workspace = "r+1" }))
lier("CTRL + ALT + left",     "",                         nil,                hl.dsp.focus({ workspace = "r-1" }))
lier("SUPER + SHIFT + Next",  "Super + Maj + Page suiv.", "Emmener la fenêtre sur le bureau suivant",   hl.dsp.window.move({ workspace = "r+1" }))
lier("SUPER + SHIFT + Prior", "Super + Maj + Page préc.", "Emmener la fenêtre sur le bureau précédent", hl.dsp.window.move({ workspace = "r-1" }))
lier("SUPER + mouse_down",    "Super + molette",          "Faire défiler les bureaux", hl.dsp.focus({ workspace = "e+1" }))
lier("SUPER + mouse_up",      "",                         nil,                         hl.dsp.focus({ workspace = "e-1" }))
aide[#aide + 1] = "3 doigts à l'horizontale\tChanger de bureau (pavé tactile)"

-- ── Captures d'écran ───────────────────────────────────────────────────────
-- code:107 = la touche Impr. écran. On passe par son code car Alt+Impr envoie
-- un autre symbole (Sys_Req) sur beaucoup de claviers.
titre("Captures d'écran")
lier("code:107",           "Impr. écran",        "Capturer une zone",         noctalia("screenshot-region"))
lier("SHIFT + code:107",   "Maj + Impr. écran",  "Capturer tout l'écran",     noctalia("screenshot-fullscreen"))
lier("ALT + code:107",     "Alt + Impr. écran",  "Capturer la fenêtre",       noctalia("screenshot-window"))
lier("SUPER + code:107",   "Super + Impr. écran", "Capturer puis annoter",    noctalia("screenshot-annotate"))
lier("SUPER + SHIFT + S",  "Super + Maj + S",    "Capturer une zone (sans touche Impr.)", noctalia("screenshot-region"))
lier("SUPER + S",          "Super + S",          "Capturer avec Flameshot (zone, flèches, texte)", cmd("flameshot gui"))
lier("SUPER + SHIFT + C",  "Super + Maj + C",    "Pipette : copier la couleur d'un pixel", cmd("hyprpicker -a"))

-- ── Apparence ──────────────────────────────────────────────────────────────
titre("Apparence")
lier("SUPER + SHIFT + T",  "Super + Maj + T",    "Basculer jour / nuit maintenant",      noctalia("theme-mode-toggle"))
lier("SUPER + CTRL + T",   "Super + Ctrl + T",   "Revenir au jour / nuit automatique",   noctalia("theme-mode-set auto"))
lier("SUPER + F2",         "Super + F2",         "Changer de style : plat ou verre",     apparence.basculer_style)
lier("SUPER + F3",         "Super + F3",         "Mode économie : couper les effets",    apparence.basculer_economie)

-- ── Touches multimédia du portable ─────────────────────────────────────────
local verrou_repete = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  noctalia("volume-up"),       verrou_repete)
hl.bind("XF86AudioLowerVolume",  noctalia("volume-down"),     verrou_repete)
hl.bind("XF86AudioMute",         noctalia("volume-mute"),     { locked = true })
hl.bind("XF86AudioMicMute",      noctalia("mic-mute"),        { locked = true })
hl.bind("XF86MonBrightnessUp",   noctalia("brightness-up"),   verrou_repete)
hl.bind("XF86MonBrightnessDown", noctalia("brightness-down"), verrou_repete)
hl.bind("XF86AudioPlay",  cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",  cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",  cmd("playerctl previous"),   { locked = true })

-- ── Fichier d'aide pour SUPER+F1 ───────────────────────────────────────────
do
    local lignes = {}
    for _, ligne in ipairs(aide) do
        -- les entrées sans affichage (« "" \t … ») sont des variantes déjà décrites
        if ligne:sub(1, 1) ~= "\t" then lignes[#lignes + 1] = ligne end
    end
    local f = io.open(fichier_aide, "w")
    if f then
        f:write(table.concat(lignes, "\n"), "\n")
        f:close()
    end
end
