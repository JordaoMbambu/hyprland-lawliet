-- Lawliet Ultime : configuration Hyprland (format Lua, Hyprland >= 0.57)
--
-- Ce fichier ne fait que charger les modules du dossier lawliet/.
-- Pour changer un réglage courant (terminal, navigateur, tailles, effets),
-- modifie lawliet/preferences.lua : c'est le seul fichier prévu pour ça.
--
-- Vérifier la config sans quitter ta session :
--     Hyprland --verify-config -c ~/.config/hypr/hyprland.lua
-- Si la config est cassée, Hyprland garde trois raccourcis de secours :
--     SUPER+Q terminal · SUPER+R lanceur · SUPER+M quitter

-- Hyprland peut garder l'état Lua entre deux rechargements : on vide le cache
-- de require pour que chaque module soit bien relu.
local function charger(nom)
    package.loaded[nom] = nil
    return require(nom)
end

charger("lawliet.preferences")
charger("lawliet.palette")
charger("lawliet.entrees")
charger("lawliet.ecrans")
charger("lawliet.apparence")
charger("lawliet.animations")
charger("lawliet.regles")
charger("lawliet.reduire")
charger("lawliet.raccourcis")
charger("lawliet.demarrage")

-- Tes ajouts personnels : lawliet/perso.lua, chargé seulement s'il existe.
local dossier = debug.getinfo(1, "S").source:match("^@(.*)/[^/]*$")
local perso = io.open(dossier .. "/lawliet/perso.lua", "r")
if perso then
    perso:close()
    charger("lawliet.perso")
end
