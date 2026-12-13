-- Programmes lancés à l'ouverture de la session.
--
-- Noctalia fournit à lui seul la barre, le dock, le lanceur, les notifications,
-- le fond d'écran, le verrouillage, les réglages rapides et l'agent
-- d'authentification. On ne lance donc ni waybar, ni dunst, ni hyprpaper,
-- ni hypridle, ni hyprpolkitagent : ils feraient doublon.
--
-- Hyprland exporte lui-même son environnement vers systemd et D-Bus ; il ne
-- faut pas ajouter de ligne dbus-update-activation-environment ici.

local marqueur = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/lawliet/bienvenue"

local function premiere_fois()
    local f = io.open(marqueur, "r")
    if f then f:close(); return false end
    return true
end

hl.on("hyprland.start", function()
    hl.exec_cmd("noctalia")

    if premiere_fois() then
        hl.exec_cmd("mkdir -p \"$(dirname '" .. marqueur .. "')\" && touch '" .. marqueur .. "'")
        hl.timer(function()
            hl.notification.create({
                text      = "Bienvenue. SUPER+F1 affiche tous les raccourcis · SUPER seul ouvre le lanceur · SUPER+Entrée ouvre un terminal",
                timeout   = 20000,
                icon      = "hint",
                font_size = 14,
            })
        end, { timeout = 3000, type = "oneshot" })
    end
end)
