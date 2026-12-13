#!/usr/bin/env bash
# ╭──────────────────────────────────────────────────────────────────────────╮
# │ Lawliet Ultime : étape 2, à lancer DANS Hyprland, après la première      │
# │ connexion :   bash 2-configurer-dans-hyprland.sh                         │
# │                                                                          │
# │ Ce script ne change presque rien : il vérifie que chaque pièce tourne,   │
# │ applique une première fois les couleurs, et te dit précisément ce qui    │
# │ cloche s'il y a un problème. Tu peux le relancer autant de fois que      │
# │ tu veux.                                                                 │
# ╰──────────────────────────────────────────────────────────────────────────╯
# Les « ~/… » entre guillemets sont du texte affiché, pas des chemins utilisés.
# shellcheck disable=SC2088
set -uo pipefail

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
PROBLEMES=0

if [ -t 1 ]; then
    B=$'\e[1m'; V=$'\e[32m'; J=$'\e[33m'; R=$'\e[31m'; G=$'\e[2m'; N=$'\e[0m'
else
    B=""; V=""; J=""; R=""; G=""; N=""
fi
etape() { printf '\n%s━━ %s%s\n' "$B" "$1" "$N"; }
ok()    { printf '  %s✓%s %s\n' "$V" "$N" "$1"; }
info()  { printf '  %s·%s %s\n' "$G" "$N" "$1"; }
alerte(){ printf '  %s!%s %s\n' "$J" "$N" "$1"; }
ko()    { printf '  %s✗%s %s\n' "$R" "$N" "$1"; PROBLEMES=$((PROBLEMES + 1)); }

printf '%s\nLawliet Ultime : vérification dans Hyprland%s\n' "$B" "$N"

# ── 1. Session ─────────────────────────────────────────────────────────────
etape "1/6 · Session"

if [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    printf '  %s✗ Ce script doit être lancé depuis une session Hyprland.%s\n' "$R" "$N"
    echo "    Déconnecte-toi, choisis « Hyprland (uwsm-managed) » à la connexion, puis relance-le."
    exit 1
fi
ok "Hyprland $(hyprctl version -j 2>/dev/null | sed -n 's/.*"tag": *"v\{0,1\}\([^"]*\)".*/\1/p' | head -n 1)"

ERREURS="$(hyprctl configerrors 2>/dev/null | sed '/^\s*$/d')"
if [ -z "$ERREURS" ]; then
    ok "Aucune erreur dans la config Hyprland"
else
    ko "Hyprland signale des erreurs de config :"
    printf '%s\n' "$ERREURS" | sed 's/^/      /'
fi

DISPOSITION="$(hyprctl devices -j 2>/dev/null | python3 -I -c '
import json, sys
d = json.load(sys.stdin)
k = [x for x in d.get("keyboards", []) if x.get("main")] or d.get("keyboards", [])
print(k[0].get("active_keymap", "?") if k else "?")' 2>/dev/null)"
case "$DISPOSITION" in
    *French*|*fran*) ok "Clavier : $DISPOSITION" ;;
    *) info "Clavier : ${DISPOSITION:-inconnu} (réglage « clavier » dans ~/.config/hypr/lawliet/preferences.lua)" ;;
esac

# ── 2. Noctalia ────────────────────────────────────────────────────────────
etape "2/6 · Noctalia (barre, dock, panneaux)"

if ! command -v noctalia >/dev/null; then
    ko "Noctalia n'est pas installé : relance 1-installer-depuis-gnome.sh (ou sudo dnf install noctalia)."
else
    if ! pgrep -x noctalia >/dev/null; then
        alerte "Noctalia ne tournait pas : démarrage…"
        hyprctl dispatch 'hl.dsp.exec_cmd("noctalia")' >/dev/null
        for _ in $(seq 1 20); do pgrep -x noctalia >/dev/null && break; sleep 0.5; done
    fi
    if pgrep -x noctalia >/dev/null; then
        ok "Noctalia tourne ($(noctalia --version 2>/dev/null | head -n 1))"
    else
        ko "Noctalia ne démarre pas. Journal : ~/.cache/noctalia/noctalia.log"
        tail -n 8 "${XDG_CACHE_HOME:-$HOME/.cache}/noctalia/noctalia.log" 2>/dev/null | sed 's/^/      /'
    fi

    VALIDATION="$(noctalia config validate 2>&1)"
    if printf '%s' "$VALIDATION" | grep -q 'Config is valid' && ! printf '%s' "$VALIDATION" | grep -qE 'WARN|ERROR'; then
        ok "Config Noctalia valide"
    else
        ko "Config Noctalia : une erreur fait ignorer TOUTE la config (Noctalia repart sur ses réglages d'usine) :"
        printf '%s\n' "$VALIDATION" | sed 's/^/      /'
    fi

    ETAT_REGLAGES="${XDG_STATE_HOME:-$HOME/.local/state}/noctalia/settings.toml"
    if [ -s "$ETAT_REGLAGES" ]; then
        info "Réglages faits depuis la fenêtre Noctalia (prioritaires) : ${ETAT_REGLAGES/#$HOME/\~}"
    fi
fi

# ── 3. Couleurs ────────────────────────────────────────────────────────────
etape "3/6 · Couleurs (palette Lawliet, jour/nuit)"

if pgrep -x noctalia >/dev/null; then
    MODE="$(noctalia msg theme-mode-get 2>/dev/null | tr -d '[:space:]')"
    SCHEMA="$(noctalia msg color-scheme-get 2>/dev/null)"
    info "Mode actuel : ${MODE:-?} · palette : ${SCHEMA:-?}"
    noctalia msg templates-apply >/dev/null 2>&1
    sleep 2
fi

for f in "gtk-3.0/noctalia.css:applications GTK 3" \
         "gtk-4.0/noctalia.css:applications GTK 4 (Fichiers, Réglages…)" \
         "qt6ct/colors/noctalia.conf:applications Qt" \
         "kitty/themes/noctalia.conf:terminal kitty" \
         "hypr/lawliet/couleurs_auto.lua:contours des fenêtres Hyprland"; do
    chemin="${f%%:*}"; quoi="${f#*:}"
    if [ -s "$CONFIG/$chemin" ]; then
        ok "$quoi"
    else
        ko "$quoi : ~/.config/$chemin n'a pas été écrit"
    fi
done
if grep -q 'noctalia.css' "$CONFIG/gtk-4.0/gtk.css" 2>/dev/null; then
    ok "GTK 4 charge les couleurs Noctalia"
else
    ko "~/.config/gtk-4.0/gtk.css n'importe pas noctalia.css"
fi
if grep -q 'themes/noctalia.conf' "$CONFIG/kitty/kitty.conf" 2>/dev/null; then
    ok "kitty charge les couleurs Noctalia"
else
    alerte "kitty ne suit pas le jour/nuit : ajoute « include themes/noctalia.conf » à la fin de ~/.config/kitty/kitty.conf"
fi
ICONE_KITTY="$(sed -n 's/^Icon=//p' "${XDG_DATA_HOME:-$HOME/.local/share}/applications/kitty.desktop" 2>/dev/null | head -n 1)"
if [ -n "$ICONE_KITTY" ] && [ "${ICONE_KITTY#/}" != "$ICONE_KITTY" ]; then
    if [ -f "$ICONE_KITTY" ]; then
        ok "Icône Lawliet de kitty présente"
    else
        ko "L'icône de kitty pointe vers un fichier disparu : $ICONE_KITTY (relance 1-installer-depuis-gnome.sh)"
    fi
fi

# ── 4. Services du bureau ──────────────────────────────────────────────────
etape "4/6 · Notifications, portail, mots de passe"

SERVEUR="$(gdbus call --session --dest org.freedesktop.Notifications --object-path /org/freedesktop/Notifications \
    --method org.freedesktop.Notifications.GetServerInformation 2>/dev/null | cut -d"'" -f2)"
case "$SERVEUR" in
    *[Nn]octalia*) ok "Notifications gérées par Noctalia" ;;
    "")            ko "Aucun service de notifications ne répond" ;;
    *)             ko "Les notifications sont prises par « $SERVEUR » au lieu de Noctalia (voir le README, section Dépannage)" ;;
esac

SCHEMA_PORTAIL="$(gdbus call --session --dest org.freedesktop.portal.Desktop --object-path /org/freedesktop/portal/desktop \
    --method org.freedesktop.portal.Settings.ReadOne org.freedesktop.appearance color-scheme 2>/dev/null)"
if [ -n "$SCHEMA_PORTAIL" ]; then
    ok "Portail actif : les applications savent si on est en clair ou en sombre"
else
    ko "Le portail ne répond pas (partage d'écran, boîtes « Ouvrir » et mode sombre des applis touchés)"
fi

AGENT="$(noctalia msg config-get shell.polkit_agent 2>/dev/null | tr -d "[:space:]'\"" | tr '[:upper:]' '[:lower:]')"
if [ "$AGENT" = "true" ]; then
    ok "Agent d'authentification : Noctalia (fenêtres « mot de passe administrateur »)"
else
    ko "L'agent d'authentification de Noctalia est désactivé : les applis qui demandent le mot de passe administrateur échoueront (shell.polkit_agent = true dans ~/.config/noctalia/config.toml)"
fi
if pgrep -x hyprpolkitagent >/dev/null || pgrep -f polkit-gnome-authentication-agent >/dev/null; then
    alerte "Un autre agent d'authentification tourne aussi : les fenêtres de mot de passe peuvent se dédoubler."
fi

if pgrep -x waybar >/dev/null || pgrep -x dunst >/dev/null || pgrep -x hyprpaper >/dev/null; then
    alerte "Un programme d'une ancienne config tourne encore (waybar, dunst ou hyprpaper) : déconnecte-toi puis reconnecte-toi."
fi

# ── 5. Écrans ──────────────────────────────────────────────────────────────
etape "5/6 · Écrans"

hyprctl monitors -j 2>/dev/null | python3 -I -c '
import json, sys
for m in json.load(sys.stdin):
    print("  · {name}  {width}x{height} @ {refreshRate:.0f} Hz  position {x},{y}  échelle {scale}".format(**m))
'
if hyprctl monitors -j 2>/dev/null | grep -q '"name": "HDMI' && ! hyprctl monitors -j 2>/dev/null | grep -q '"name": "HDMI-A-1"'; then
    alerte "Ton écran HDMI ne s'appelle pas HDMI-A-1 : adapte « ecran_externe_nom » dans ~/.config/hypr/lawliet/preferences.lua"
fi
info "Placement de l'écran externe : « ecran_externe » dans ~/.config/hypr/lawliet/preferences.lua"

# ── 6. Essai ───────────────────────────────────────────────────────────────
etape "6/6 · Essai"

if command -v notify-send >/dev/null; then
    notify-send -a "Lawliet" "Tout est en place" "SUPER+F1 affiche tous les raccourcis." 2>/dev/null \
        && ok "Notification d'essai envoyée (elle s'affiche en haut au centre)"
fi

echo
if [ "$PROBLEMES" -eq 0 ]; then
    printf '%sTout fonctionne.%s\n' "$B$V" "$N"
else
    printf '%s%d point(s) à corriger ci-dessus.%s Le README (section Dépannage) explique les cas courants.\n' "$B$R" "$PROBLEMES" "$N"
fi
cat <<'AIDE'

  Pour commencer :
    SUPER (seul)      lanceur d'applications
    SUPER + F1        tous les raccourcis
    SUPER + N         réglages rapides (Wi-Fi, Bluetooth, son…) et notifications
    SUPER + Q         fermer la fenêtre       SUPER + H   réduire
    SUPER + F         agrandir                SUPER + L   verrouiller
    SUPER + MAJ + T   jour ↔ nuit
AIDE
exit "$PROBLEMES"
