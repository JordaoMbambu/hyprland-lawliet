-- Règles : comment certaines fenêtres et certains panneaux se comportent.
-- Pour connaître la classe d'une fenêtre : hyprctl clients

-- ── Noctalia (barre, panneaux, dock, notifications) ────────────────────────
-- Recommandé par la doc Noctalia : ses calques ont déjà leurs animations, celles
-- de Hyprland par-dessus provoquent des déchirures à la réouverture d'un panneau.
hl.layer_rule({
    name  = "noctalia",
    match = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
    no_anim      = true,
    blur         = true,
    blur_popups  = true,
    ignore_alpha = 0.5,
})

-- Fenêtre de réglages de Noctalia
hl.window_rule({
    name   = "noctalia-reglages",
    match  = { class = "^dev\\.noctalia\\.Noctalia$" },
    float  = true,
    size   = { 1080, 860 },
    center = true,
})

-- ── Fenêtres qui doivent flotter, comme dans GNOME ─────────────────────────
-- Boîtes « Ouvrir / Enregistrer » du portail (les boîtes de dialogue propres
-- aux applications flottent déjà toutes seules)
hl.window_rule({
    name   = "boites-de-fichiers",
    match  = { class = "^xdg-desktop-portal-gtk$" },
    float  = true,
    size   = { 960, 640 },
    center = true,
})

hl.window_rule({
    name   = "petits-outils",
    match  = { class = "^(org\\.gnome\\.Calculator|org\\.pulseaudio\\.pavucontrol|pavucontrol|nm-connection-editor|blueman-manager)$" },
    float  = true,
    center = true,
})

-- Vidéo incrustée (Firefox, Brave) : flottante, épinglée, en bas à droite
hl.window_rule({
    name  = "video-incrustee",
    match = { title = "^(Picture[- ]in[- ][Pp]icture|Incrustation vidéo)$" },
    float = true,
    pin   = true,
    size  = { 480, 270 },
    move  = "monitor_w-500 monitor_h-300",
})

-- ── Comportement ───────────────────────────────────────────────────────────
-- Pas de mise en veille pendant une vidéo ou un jeu en plein écran
hl.window_rule({
    name         = "pas-de-veille-en-plein-ecran",
    match        = { class = ".*" },
    idle_inhibit = "fullscreen",
})

-- L'ondulation ne concerne que les fenêtres flottantes
hl.window_rule({
    name      = "pas-d-ondulation-en-mosaique",
    match     = { float = false },
    no_wobble = true,
})

-- Correctif officiel pour le glisser-déposer des applications XWayland
hl.window_rule({
    name  = "glisser-deposer-xwayland",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- Espace des fenêtres réduites : grandes marges, pour bien les distinguer
hl.workspace_rule({
    workspace = "special:reduit",
    gaps_out  = 70,
    gaps_in   = 14,
})
