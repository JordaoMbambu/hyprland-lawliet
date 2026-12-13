-- Couleurs utilisées par Hyprland (contours, rebords, fond).
--
-- Source normale : lawliet/couleurs_auto.lua, écrit par Noctalia à chaque
-- changement de mode jour/nuit ou de palette. S'il n'existe pas encore,
-- on retombe sur la palette Lawliet ci-dessous, selon l'heure.

local prefs = require("lawliet.preferences")

local secours = {
    sombre = {
        primaire = "#DDBD8E", secondaire = "#86B3AC", tertiaire = "#C9916A", erreur = "#E0857B",
        fond = "#1B252F", carte = "#26333F", texte = "#E6E1CB", contour = "#3C4D5A",
    },
    clair = {
        primaire = "#2F5066", secondaire = "#7A5A3A", tertiaire = "#3F756E", erreur = "#B4473D",
        fond = "#F1ECD9", carte = "#E3DDC5", texte = "#24303B", contour = "#C4BDA2",
    },
}

local dossier = debug.getinfo(1, "S").source:match("^@(.*)/[^/]*$")

local function lire_couleurs_auto()
    local chemin = dossier .. "/couleurs_auto.lua"
    local f = io.open(chemin, "r")
    if not f then return nil end
    f:close()
    -- pcall : le fichier peut être en cours d'écriture au moment du rechargement
    local ok, t = pcall(dofile, chemin)
    if ok and type(t) == "table" and type(t.sombre) == "table" and type(t.clair) == "table" then
        return t
    end
    return nil
end

local function mode_selon_heure()
    local h = tonumber(os.date("%H"))
    return (h >= prefs.heure_jour and h < prefs.heure_nuit) and "clair" or "sombre"
end

local auto = lire_couleurs_auto()
local mode
if auto then
    mode = (auto.mode == "light") and "clair" or "sombre"
else
    mode = mode_selon_heure()
end
local c = (auto or secours)[mode]

-- "#RRGGBB" -> "rgba(RRGGBBAA)", le format attendu par Hyprland
local function rgba(hex, alpha)
    return "rgba(" .. hex:sub(2):lower() .. (alpha or "ff") .. ")"
end

-- Assombrit une couleur : facteur 1 = inchangée, 0 = noir
local function assombrir(hex, facteur)
    local r, g, b = hex:match("^#(%x%x)(%x%x)(%x%x)$")
    local function canal(x) return math.floor(tonumber(x, 16) * facteur + 0.5) end
    return string.format("#%02x%02x%02x", canal(r), canal(g), canal(b))
end

return {
    mode = mode,           -- "clair" ou "sombre"
    source = auto and "noctalia" or "secours",
    brut = c,              -- couleurs "#RRGGBB"
    rgba = rgba,
    assombrir = assombrir,

    -- Fenêtre active : contour dans la couleur d'accent, rebord plus foncé
    contour_actif   = rgba(c.primaire),
    rebord_actif    = rgba(assombrir(c.primaire, 0.58)),
    -- Fenêtres inactives : contour discret
    contour_inactif = rgba(c.contour),
    rebord_inactif  = rgba(assombrir(c.contour, 0.70)),

    fond = rgba(c.fond),
}
