-- Écrit par Noctalia à partir du modèle ~/.config/noctalia/templates/lawliet-hyprland.lua.
-- Ne modifie pas ce fichier : il est régénéré à chaque changement de mode
-- jour/nuit ou de palette. Hyprland le lit dans lawliet/palette.lua.
return {
    mode = "{{ mode }}",
    sombre = {
        primaire   = "{{ colors.primary.dark.hex }}",
        secondaire = "{{ colors.secondary.dark.hex }}",
        tertiaire  = "{{ colors.tertiary.dark.hex }}",
        erreur     = "{{ colors.error.dark.hex }}",
        fond       = "{{ colors.surface.dark.hex }}",
        carte      = "{{ colors.surface_container.dark.hex }}",
        texte      = "{{ colors.on_surface.dark.hex }}",
        contour    = "{{ colors.outline_variant.dark.hex }}",
    },
    clair = {
        primaire   = "{{ colors.primary.light.hex }}",
        secondaire = "{{ colors.secondary.light.hex }}",
        tertiaire  = "{{ colors.tertiary.light.hex }}",
        erreur     = "{{ colors.error.light.hex }}",
        fond       = "{{ colors.surface.light.hex }}",
        carte      = "{{ colors.surface_container.light.hex }}",
        texte      = "{{ colors.on_surface.light.hex }}",
        contour    = "{{ colors.outline_variant.light.hex }}",
    },
}
