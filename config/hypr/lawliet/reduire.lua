-- Réduire une fenêtre, comme dans GNOME.
--
-- Hyprland n'a pas de vraie commande « réduire ». On range donc la fenêtre dans
-- un espace à part (« reduit »), qu'on peut afficher pour la reprendre.
-- Le bouton « réduire » des barres de titre ne marche pas : Hyprland 0.57 dit aux
-- applications qu'il ne sait pas réduire (Fichiers grise l'option) et ne transmet
-- pas leur demande (vérifié : window.minimize ne se déclenche pas).
-- On garde le branchement sur window.minimize pour les demandes venant d'un dock
-- ou d'une barre des tâches (pas vérifié).

local ESPACE = "reduit"
local NOM    = "special:" .. ESPACE

local M = {}

-- Bureau d'origine de chaque fenêtre réduite (adresse de la fenêtre → numéro du
-- bureau), pour la ressortir là où elle était. C'est noté dans un fichier de
-- $XDG_RUNTIME_DIR pour survivre aux rechargements de la config.
local FICHIER  = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/lawliet-reduites"
local origines = {}

do
    local f = io.open(FICHIER, "r")
    if f then
        for ligne in f:lines() do
            local adresse, bureau = ligne:match("^(%S+)%s+(%d+)$")
            if adresse then origines[adresse] = tonumber(bureau) end
        end
        f:close()
    end
end

local function noter_origines()
    local f = io.open(FICHIER, "w")
    if not f then return end
    for adresse, bureau in pairs(origines) do
        f:write(adresse, " ", bureau, "\n")
    end
    f:close()
end

-- Oublie les fenêtres qui ne sont plus réduites (fermées entre-temps, par exemple)
local function oublier_les_absentes()
    local presentes = {}
    for _, w in ipairs(hl.get_workspace_windows(NOM) or {}) do
        presentes[w.address] = true
    end
    for adresse in pairs(origines) do
        if not presentes[adresse] then origines[adresse] = nil end
    end
end

local function est_reduite(w)
    return w ~= nil and w.workspace ~= nil and w.workspace.name == NOM
end

-- Referme l'espace des fenêtres réduites s'il est affiché sur l'écran actif
local function cacher_espace()
    local affiche = hl.get_active_special_workspace()
    if affiche and affiche.name == NOM then
        hl.dispatch(hl.dsp.workspace.toggle_special(ESPACE))
    end
end

function M.reduire(w)
    w = w or hl.get_active_window()
    if not w or est_reduite(w) then return end
    oublier_les_absentes()
    local bureau = w.workspace
    if bureau and bureau.id and bureau.id > 0 then
        origines[w.address] = bureau.id
        noter_origines()
    end
    hl.dispatch(hl.dsp.window.move({ window = w, workspace = NOM, follow = false }))
end

-- Ressort la fenêtre sur son bureau d'origine, et y emmène l'écran. Si on ne
-- connaît pas son origine, elle ressort sur le bureau affiché.
function M.restaurer(w)
    if not w or not est_reduite(w) then return end
    local ici = hl.get_active_workspace()
    if not ici then return end
    local cible = origines[w.address] or ici.id
    origines[w.address] = nil
    noter_origines()
    -- Elle part sur un autre bureau : on referme l'espace des fenêtres réduites,
    -- sinon il resterait affiché par-dessus ce bureau.
    if cible ~= ici.id then cacher_espace() end
    hl.dispatch(hl.dsp.window.move({ window = w, workspace = cible, follow = true }))
    hl.dispatch(hl.dsp.focus({ window = w }))
end

-- SUPER+H : réduit la fenêtre active ; sur une fenêtre déjà réduite, la ressort
function M.basculer()
    local w = hl.get_active_window()
    if not w then return end
    if est_reduite(w) then
        M.restaurer(w)
    else
        M.reduire(w)
    end
end

-- SUPER+MAJ+H : affiche ou masque l'espace des fenêtres réduites
function M.montrer()
    local fenetres = hl.get_workspace_windows(NOM)
    if not fenetres or #fenetres == 0 then
        hl.notification.create({ text = "Aucune fenêtre réduite", timeout = 2000, icon = "info" })
        return
    end
    hl.dispatch(hl.dsp.workspace.toggle_special(ESPACE))
end

-- Bouton « réduire » d'une barre de titre, ou demande venant du dock
hl.on("window.minimize", function(w, reduire)
    if reduire then
        M.reduire(w)
    else
        M.restaurer(w)
    end
end)

-- Une fenêtre qui s'ouvre pendant que l'espace des fenêtres réduites est affiché
-- s'y rangerait. On la met sur le bureau, et on referme l'espace pour la voir.
hl.on("window.open", function(w)
    if not est_reduite(w) then return end
    local ici = hl.get_active_workspace()
    if not ici then return end
    cacher_espace()
    hl.dispatch(hl.dsp.window.move({ window = w, workspace = ici.id, follow = true }))
    hl.dispatch(hl.dsp.focus({ window = w }))
end)

-- Une fenêtre réduite qui demande l'attention : on la ressort pour de bon, au
-- lieu de laisser Hyprland afficher l'espace des fenêtres réduites.
hl.on("window.urgent", function(w)
    if est_reduite(w) then M.restaurer(w) end
end)

return M
