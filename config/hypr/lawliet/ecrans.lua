-- Écrans : disposition au démarrage, et menu SUPER+P comme Windows+P.
--
-- Les noms des écrans se règlent dans preferences.lua (liste : hyprctl monitors all).
-- Le choix fait dans le menu est noté dans $XDG_RUNTIME_DIR/lawliet-ecrans. Il
-- survit aux rechargements de la config (bascule jour/nuit à 7h et 19h…), mais
-- pas à la fin de la session : la suivante repart sur preferences.ecran_externe.

local prefs = require("lawliet.preferences")

local M = {}

local PORTABLE = prefs.ecran_portable or "eDP-1"
local FICHIER  = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/lawliet-ecrans"

local positions_externe = {
    dessus = "auto-up",
    droite = "auto-right",
    gauche = "auto-left",
}

local MODES = { portable = true, dupliquer = true, etendre = true, externe = true }

-- mirror = "" et disabled = false sont écrits à chaque fois : sans eux, Hyprland
-- garde le miroir ou l'extinction d'avant.
function M.appliquer(mode, externe)
    hl.monitor({ output = PORTABLE, mode = "preferred", position = "0x0", scale = prefs.echelle,
                 mirror = "", disabled = (mode == "externe") })
    if mode == "portable" then
        hl.monitor({ output = externe, disabled = true })
    elseif mode == "dupliquer" then
        hl.monitor({ output = externe, mode = "preferred", position = "auto", scale = prefs.echelle,
                     mirror = PORTABLE, disabled = false })
    else
        -- Étendre ou second écran seul : l'écran externe prend sa fréquence réglée
        -- dans preferences.lua. En miroir (ci-dessus), il reste sur "preferred".
        hl.monitor({ output = externe, mode = prefs.frequence_externe or "preferred", scale = prefs.echelle,
                     position = positions_externe[prefs.ecran_externe] or "auto-up",
                     mirror = "", disabled = false })
    end
end

local function lire()
    local f = io.open(FICHIER, "r")
    if not f then return nil end
    local ligne = f:read("*l") or ""
    f:close()
    local mode, externe = ligne:match("^(%S+)%s+(%S+)$")
    if not MODES[mode] then return nil end
    return mode, externe
end

local function noter(mode, externe)
    local f = io.open(FICHIER, "w")
    if not f then return end
    f:write(mode, " ", externe, "\n")
    f:close()
end

-- Appelé par le menu SUPER+P (voir M.menu) avec le nom du second écran.
function M.choisir(mode, externe)
    if not MODES[mode] then return end
    if not externe or externe == "" then
        hl.notification.create({ text = "Aucun second écran branché", timeout = 3000, icon = "info" })
        return
    end
    noter(mode, externe)
    M.appliquer(mode, externe)
end

-- Le menu : la liste s'affiche dans le lanceur de Noctalia, puis le choix est
-- renvoyé à M.choisir. Le second écran est le premier qui n'est pas celui du portable.
M.menu = [[
choix=$(printf '%s\n' 'Écran du portable seulement' 'Dupliquer' 'Étendre' 'Second écran seulement' | noctalia dmenu -p 'Écrans')
case "$choix" in
    'Écran du portable seulement') mode=portable ;;
    'Dupliquer')                   mode=dupliquer ;;
    'Étendre')                     mode=etendre ;;
    'Second écran seulement')      mode=externe ;;
    *) exit 0 ;;
esac
externe=$(hyprctl monitors all | awk '/^Monitor / && $2 != "]] .. PORTABLE .. [[" { print $2; exit }')
hyprctl eval "require('lawliet.ecrans').choisir('$mode', '$externe')"
]]

-- Au chargement de la config : le choix noté, sinon le réglage de preferences.lua.
-- Si le second écran a disparu entre-temps, on n'éteint pas le portable.
local mode, externe = lire()
if not mode or (mode == "externe" and not hl.get_monitor(externe)) then
    mode    = (prefs.ecran_externe == "miroir") and "dupliquer" or "etendre"
    externe = prefs.ecran_externe_nom or "HDMI-A-1"
end
M.appliquer(mode, externe)

-- Tout autre écran (DisplayPort, USB-C…) : placé automatiquement à droite
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = prefs.echelle })

-- Second écran débranché en mode « second écran seulement » : on rallume le
-- portable, sinon tout resterait noir. On attend une seconde pour que Hyprland
-- ait mis à jour sa liste d'écrans.
hl.on("monitor.removed", function()
    hl.timer(function()
        local m, e = lire()
        if m == "externe" and not hl.get_monitor(e) then
            os.remove(FICHIER)
            M.appliquer("etendre", e)
        end
    end, { timeout = 1000, type = "oneshot" })
end)

return M
