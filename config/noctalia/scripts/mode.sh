#!/usr/bin/env bash
# Appelé par Noctalia au démarrage et à chaque bascule jour/nuit (voir [hooks]
# dans config.toml). Aligne ce que Noctalia ne gère pas lui-même :
#   1. le thème d'icônes : Lawliet-Jour (dossiers bleu acier) ou Lawliet-Nuit
#      (dossiers or), créés par l'installation ; à défaut, Papirus clair ou sombre ;
#   2. le fond d'écran, s'il fait partie d'une paire « nom-jour » / « nom-nuit ».
#
# Pour ajouter ta propre paire : deux images dans le même dossier, nommées par
# exemple montagne-jour.jpg et montagne-nuit.jpg. Choisis l'une des deux comme
# fond d'écran ; l'autre prendra le relais à la bascule.
set -u

mode="${NOCTALIA_THEME_MODE:-}"
if [ -z "$mode" ]; then
    mode="$(noctalia msg theme-mode-get 2>/dev/null | tr -d '[:space:]')"
fi
case "$mode" in
    light) suffixe="jour"; choix=("Lawliet-Jour" "Papirus-Light") ;;
    dark)  suffixe="nuit"; choix=("Lawliet-Nuit" "Papirus-Dark") ;;
    *)     exit 0 ;;
esac

# 1. Icônes : le premier thème du choix qui existe
icones=""
for theme in "${choix[@]}"; do
    for base in "${XDG_DATA_HOME:-$HOME/.local/share}/icons" "$HOME/.icons" /usr/share/icons; do
        if [ -f "$base/$theme/index.theme" ]; then
            icones="$theme"
            break 2
        fi
    done
done
if [ -n "$icones" ]; then
    gsettings set org.gnome.desktop.interface icon-theme "$icones" 2>/dev/null
    # Applications Qt (prise en compte à leur prochaine ouverture)
    qt="${XDG_CONFIG_HOME:-$HOME/.config}/qt6ct/qt6ct.conf"
    if [ -f "$qt" ] && ! grep -qx "icon_theme=$icones" "$qt"; then
        sed -i "s|^icon_theme=.*|icon_theme=$icones|" "$qt"
    fi
fi

# 2. Fond d'écran
actuel="$(noctalia msg wallpaper-get 2>/dev/null | head -n 1)"
if [[ "$actuel" =~ ^(.*)-(jour|nuit)\.([A-Za-z0-9]+)$ ]]; then
    cible="${BASH_REMATCH[1]}-${suffixe}.${BASH_REMATCH[3]}"
    if [ "$cible" != "$actuel" ] && [ -f "$cible" ]; then
        noctalia msg wallpaper-set "$cible" >/dev/null 2>&1
    fi
fi
exit 0
