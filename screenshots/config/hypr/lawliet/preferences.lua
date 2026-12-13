-- Tes réglages. Modifie une valeur, enregistre : Hyprland recharge tout seul.

return {
    -- Applications
    terminal   = "kitty",
    fichiers   = "nautilus --new-window",
    navigateur = "firefox",

    -- Clavier : "fr" + "azerty" pour un clavier français, "us" + "" pour un
    -- clavier américain… (les mêmes noms que dans GNOME)
    clavier          = "fr",
    clavier_variante = "azerty",

    -- Curseur de la souris : nom d'un thème installé (par exemple
    -- "Bibata-Modern-Classic"), ou "" pour garder celui du système.
    curseur = "",

    -- Écrans : 1 = taille réelle. Essaie 1.25 si tout est trop petit.
    echelle = 1,
    -- Noms de tes écrans, donnés par la commande : hyprctl monitors all
    -- L'écran d'un portable s'appelle presque toujours eDP-1. Un écran externe
    -- porte le nom de sa prise : HDMI-A-1, DP-1, DP-2…
    ecran_portable    = "eDP-1",
    ecran_externe_nom = "HDMI-A-1",
    -- Où se trouve l'écran externe par rapport au portable :
    -- "droite", "gauche", "dessus" ou "miroir"
    ecran_externe = "droite",
    -- Fréquence de l'écran externe :
    -- "preferred" : celle qu'il annonce par défaut (souvent 60 Hz)
    -- "highrr"    : la plus haute qu'il sait faire. Reviens à "preferred" si
    --               l'image devient noire ou instable (câble qui ne suit pas).
    frequence_externe = "preferred",

    -- Souris
    -- true  : la fenêtre sous le pointeur reçoit le clavier (habitude Hyprland)
    -- false : il faut cliquer une fenêtre pour lui donner le clavier (habitude GNOME)
    focus_au_survol = true,

    -- Appuyer puis relâcher la touche SUPER seule ouvre le lanceur, comme dans GNOME.
    -- Passe à false si le lanceur s'ouvre à des moments non voulus.
    super_seul_ouvre_lanceur = true,

    -- Fenêtres
    espace_entre_fenetres = 6,   -- en pixels, de chaque côté
    espace_bord_ecran     = 14,
    bordure               = 3,   -- épaisseur du contour
    rebord                = 7,   -- hauteur du rebord 3D sous chaque fenêtre (0 = aucun)
    arrondi               = 12,

    -- Style de départ : "plat" (contours nets et rebord 3D) ou "verre" (flou et ombres douces).
    -- SUPER+F2 bascule entre les deux pendant la session.
    style = "plat",

    -- Les fenêtres flottantes ondulent quand on les déplace.
    fenetres_souples = true,

    -- Heures de secours pour le mode jour, utilisées seulement si Noctalia n'a pas
    -- encore écrit ses couleurs. Les vraies heures se règlent dans
    -- ~/.config/noctalia/config.toml, section [location].
    heure_jour = 7,
    heure_nuit = 19,
}
