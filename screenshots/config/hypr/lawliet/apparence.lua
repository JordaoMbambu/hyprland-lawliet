-- Aspect des fenêtres : contours, rebord 3D, flou, effets.
--
-- Le rebord 3D est une ombre « nette » (sans flou) décalée vers le bas.
-- Dans Hyprland 0.57 le rectangle de l'ombre englobe le contour et reprend son
-- arrondi : avec range = 0 et un décalage vertical, il dépasse donc exactement
-- de la hauteur voulue sous la fenêtre.

local prefs = require("lawliet.preferences")
local pal   = require("lawliet.palette")

local M = {}

-- Réglages communs aux deux styles
hl.config({
    general = {
        gaps_in  = prefs.espace_entre_fenetres,
        gaps_out = prefs.espace_bord_ecran,

        layout = "dwindle",

        -- Redimensionner en attrapant le bord d'une fenêtre à la souris
        resize_on_border        = true,
        extend_border_grab_area = 12,
        hover_icon_on_border    = true,

        -- Les fenêtres flottantes s'aimantent entre elles et aux bords de l'écran
        snap = {
            enabled      = true,
            window_gap   = 12,
            monitor_gap  = 12,
            respect_gaps = true,
        },

        allow_tearing = false,
    },

    decoration = {
        rounding       = prefs.arrondi,
        rounding_power = 2,

        -- Le contour fait partie de la fenêtre : l'ombre (donc le rebord) l'englobe
        border_part_of_window = true,

        active_opacity   = 1.0,
        fullscreen_opacity = 1.0,

        blur = {
            enabled  = true,
            size     = 6,
            passes   = 2,
            vibrancy = 0.17,
            popups   = true,
        },

        wobble = {
            enabled = prefs.fenetres_souples,
        },
    },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        background_color         = pal.fond,
        font_family              = "Adwaita Sans",

        -- Une application qui demande l'attention passe au premier plan, comme dans GNOME
        focus_on_activate = true,

        -- Une fenêtre agrandie (SUPER+F) ou en plein écran le reste quand on passe à
        -- une autre fenêtre du même bureau : c'est la nouvelle qui prend sa place en
        -- grand, et l'ancienne revient en grand quand on y retourne.
        -- (2, la valeur d'origine, quittait le grand écran et repartageait l'écran.)
        on_focus_under_fullscreen = 1,

        key_press_enables_dpms  = true,
        mouse_move_enables_dpms = true,

        animate_manual_resizes = true,

        -- La session est lancée par uwsm, pas par start-hyprland : pas d'avertissement
        disable_watchdog_warning = true,
    },

    binds = {
        allow_workspace_cycles = true,
    },

    xwayland = {
        force_zero_scaling = true,
    },

    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },
})

-- Les deux styles. Seules les clés qui diffèrent sont listées.
local styles = {
    -- Plat : contours épais, rebord 3D net, aucune transparence
    plat = {
        general = {
            border_size = prefs.bordure,
            col = {
                active_border   = pal.contour_actif,
                inactive_border = pal.contour_inactif,
            },
        },
        decoration = {
            inactive_opacity = 1.0,
            shadow = {
                enabled        = prefs.rebord > 0,
                sharp          = true,
                range          = 0,
                offset         = { 0, prefs.rebord },
                scale          = 1.0,
                color          = pal.rebord_actif,
                color_inactive = pal.rebord_inactif,
            },
        },
    },

    -- Verre : contour fin, ombre douce, fenêtres inactives légèrement translucides
    verre = {
        general = {
            border_size = 2,
            col = {
                active_border   = pal.contour_actif,
                inactive_border = pal.contour_inactif,
            },
        },
        decoration = {
            inactive_opacity = 0.93,
            shadow = {
                enabled        = true,
                sharp          = false,
                range          = 22,
                render_power   = 3,
                offset         = { 0, 6 },
                scale          = 1.0,
                color          = "rgba(00000066)",
                color_inactive = "rgba(00000033)",
            },
        },
    },
}

-- Ce qu'on choisit avec SUPER+F2 et SUPER+F3 est noté dans $XDG_RUNTIME_DIR. Le
-- choix survit ainsi aux rechargements de la config (bascule jour/nuit à 7h et
-- 19h, fichier enregistré…), mais pas à la fin de la session.
local FICHIER = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/lawliet-apparence"

-- Une ligne : style choisi, style de preferences.lua au moment du choix, économie (0 ou 1)
local function lire_etat()
    local f = io.open(FICHIER, "r")
    if not f then return nil end
    local ligne = f:read("*l") or ""
    f:close()
    local style, base, eco = ligne:match("^(%S+)%s+(%S+)%s+([01])$")
    return style, base, eco == "1"
end

local style_de_base = styles[prefs.style] and prefs.style or "plat"
local style_note, base_notee, economie = lire_etat()
economie = economie or false
-- Le style noté ne vaut plus si « style » a changé dans preferences.lua entre-temps
local style_actuel = (styles[style_note] and base_notee == style_de_base) and style_note or style_de_base
hl.config(styles[style_actuel])

local function noter_etat()
    local f = io.open(FICHIER, "w")
    if not f then return end
    f:write(style_actuel, " ", style_de_base, " ", economie and "1" or "0", "\n")
    f:close()
end

-- Sans animations ni flou ni ondulation. Au chargement de la config, les
-- animations sont coupées par animations.lua, qui est lu après ce fichier.
local function appliquer_economie()
    hl.config({
        animations = { enabled = not economie },
        decoration = {
            blur   = { enabled = not economie },
            wobble = { enabled = (not economie) and prefs.fenetres_souples },
        },
    })
end
if economie then appliquer_economie() end

function M.economie_active() return economie end

-- SUPER+F2 : passer d'un style à l'autre (jusqu'à la fin de la session ;
-- pour un choix permanent, change « style » dans preferences.lua)
function M.basculer_style()
    style_actuel = (style_actuel == "plat") and "verre" or "plat"
    hl.config(styles[style_actuel])
    noter_etat()
    hl.notification.create({
        text    = "Style : " .. (style_actuel == "plat" and "plat, rebord 3D" or "verre, ombres douces"),
        timeout = 2500,
        icon    = "info",
    })
end

-- SUPER+F3 : mode économie, sans animations ni flou ni ondulation (batterie)
function M.basculer_economie()
    economie = not economie
    appliquer_economie()
    noter_etat()
    hl.notification.create({
        text    = economie and "Mode économie activé : effets coupés" or "Mode économie désactivé : effets rétablis",
        timeout = 2500,
        icon    = "info",
    })
end

return M
