#!/usr/bin/env bash
# ╭──────────────────────────────────────────────────────────────────────────╮
# │ Essayer Lawliet Ultime dans une fenêtre, depuis GNOME, sans l'installer. │
# │                                                                          │
# │   bash outils/essai-isole.sh                                             │
# │   bash outils/essai-isole.sh --noctalia DOSSIER   (Noctalia extrait d'un │
# │                                       RPM, s'il n'est pas encore installé)│
# │                                                                          │
# │ Tout le projet est installé dans ~/.cache/lawliet-essai (refait à chaque │
# │ lancement), puis Hyprland s'ouvre en fenêtre. Ta session GNOME, tes      │
# │ réglages et tes fichiers de config ne sont pas touchés.                  │
# │                                                                          │
# │ Fermer la session d'essai : Ctrl + Alt + Retour arrière.                 │
# ╰──────────────────────────────────────────────────────────────────────────╯
#
# Isolation :
#   - dossier d'exécution et bus D-Bus de session privés : la session d'essai ne
#     peut joindre ni le systemd ni les réglages de la session GNOME ;
#   - config, données, état et cache redirigés vers ~/.cache/lawliet-essai ;
#   - menu de session : déconnexion, redémarrage, veille et extinction remplacés
#     par de simples notifications ; agent de mot de passe coupé.
# Ce qui reste réel (bus système) : Wi-Fi, Bluetooth, profil d'énergie, son.
# Les interrupteurs des réglages rapides agissent donc vraiment sur la machine.
set -uo pipefail

ICI="$(cd "$(dirname "$0")/.." && pwd)"
ESSAI="${XDG_CACHE_HOME:-$HOME/.cache}/lawliet-essai"
MAISON="$ESSAI/maison"
HOTE_RUN="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
RUN="/run/user/$(id -u)/lwe"          # court : un socket Unix ne dépasse pas 108 caractères
NOCT_RACINE=""

while [ $# -gt 0 ]; do
    case "$1" in
        --noctalia) NOCT_RACINE="$(cd "${2:?dossier}" && pwd)"; shift 2 ;;
        *) echo "Option inconnue : $1" >&2; exit 2 ;;
    esac
done

stop() { echo "✗ $1" >&2; exit 1; }

[ -n "${WAYLAND_DISPLAY:-}" ] || stop "Lance ce script depuis ta session graphique (GNOME)."
[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && stop "Tu es déjà dans Hyprland : ce script sert à essayer depuis GNOME."
command -v Hyprland >/dev/null || stop "Hyprland n'est pas installé."
if [ -n "$NOCT_RACINE" ]; then
    [ -x "$NOCT_RACINE/usr/bin/noctalia" ] || stop "Pas de usr/bin/noctalia dans $NOCT_RACINE"
    CHEMIN_NOCT="$NOCT_RACINE/usr/bin:"
    DONNEES_NOCT="$NOCT_RACINE/usr/share:"
else
    command -v noctalia >/dev/null || stop "Noctalia n'est pas installé (sudo dnf install noctalia), ou passe --noctalia DOSSIER."
    CHEMIN_NOCT=""
    DONNEES_NOCT=""
fi
if [ -S "$RUN/bus" ] && DBUS_SESSION_BUS_ADDRESS="unix:path=$RUN/bus" \
        dbus-send --session --dest=org.freedesktop.DBus --print-reply / org.freedesktop.DBus.GetId >/dev/null 2>&1; then
    stop "Une session d'essai tourne déjà (fenêtre ouverte ?). Ferme-la avec Ctrl+Alt+Retour arrière."
fi

echo "── Préparation de la session d'essai dans ${ESSAI/#$HOME/\~}"
rm -rf "$MAISON"
mkdir -p "$MAISON/.config/dconf" "$MAISON/.local/share/applications" "$ESSAI/bin" "$RUN"
chmod 700 "$RUN"

# Copies (jamais modifiées à l'original) : réglages GNOME pour reprendre tes
# favoris du dock, lanceur kitty avec ton icône ; polices partagées en lecture.
[ -f "$HOME/.config/dconf/user" ] && cp "$HOME/.config/dconf/user" "$MAISON/.config/dconf/user"
[ -f "$HOME/.local/share/applications/kitty.desktop" ] && cp "$HOME/.local/share/applications/kitty.desktop" "$MAISON/.local/share/applications/"
[ -d "$HOME/.local/share/fonts" ] && ln -sfn "$HOME/.local/share/fonts" "$MAISON/.local/share/fonts"

# Installation du projet dans la maison d'essai (même script que la vraie installation)
if ! env -u XDG_CONFIG_HOME -u XDG_DATA_HOME -u XDG_STATE_HOME -u XDG_CACHE_HOME \
        HOME="$MAISON" XDG_RUNTIME_DIR="$RUN" DBUS_SESSION_BUS_ADDRESS="unix:path=$RUN/inexistant" \
        PATH="$CHEMIN_NOCT$PATH" XDG_DATA_DIRS="$DONNEES_NOCT${XDG_DATA_DIRS:-/usr/local/share:/usr/share}" \
        bash "$ICI/1-installer-depuis-gnome.sh" --sans-paquets --avec-kitty-tmux > "$ESSAI/installation.log" 2>&1; then
    tail -n 15 "$ESSAI/installation.log" >&2
    stop "L'installation d'essai a échoué (journal complet : ${ESSAI/#$HOME/\~}/installation.log)"
fi
echo "   projet installé (journal : ${ESSAI/#$HOME/\~}/installation.log)"

# Réglages propres à l'essai, appliqués à la COPIE dans la maison d'essai
# (les fichiers du projet ne sont jamais modifiés) :
#  - raccourcis sur Alt au lieu de Super, que GNOME intercepte ;
#  - script jour/nuit appelé à l'emplacement de la copie.
sed -i -e 's/"SUPER + /"ALT + /g' -e 's/"Super + /"Alt + /g' "$MAISON/.config/hypr/lawliet/raccourcis.lua"
sed -i 's/super_seul_ouvre_lanceur = true/super_seul_ouvre_lanceur = false/' "$MAISON/.config/hypr/lawliet/preferences.lua"
sed -i "s|\"~/.config/noctalia/scripts/mode.sh\"|\"$MAISON/.config/noctalia/scripts/mode.sh\"|" "$MAISON/.config/noctalia/config.toml"
cat >> "$MAISON/.config/hypr/lawliet/entrees.lua" <<'LUA'

-- Session d'essai : la fenêtre ouverte dans GNOME
hl.monitor({ output = "WAYLAND-1", mode = "1600x900", position = "0x0", scale = 1 })
LUA
cat > "$MAISON/.config/noctalia/zz-essai.toml" <<TOML
# Session d'essai uniquement (chargé en dernier)
[shell]
polkit_agent = false          # ne pas concurrencer l'agent de la session GNOME

[storage]
key_source = "file"           # pas de trousseau GNOME pour le presse-papiers
key_file   = "$ESSAI/presse-papiers.key"

[shell.session.power]
suspend  = "notify-send 'Session d essai' 'Mise en veille désactivée'"
reboot   = "notify-send 'Session d essai' 'Redémarrage désactivé'"
shutdown = "notify-send 'Session d essai' 'Extinction désactivée'"

[[shell.session.actions]]
action = "lock"

[[shell.session.actions]]
action  = "command"
label   = "Déconnexion (essai : désactivé)"
glyph   = "logout"
command = "notify-send 'Session d essai' 'Pour fermer : Ctrl+Alt+Retour arrière'"

[[shell.session.actions]]
action  = "command"
label   = "Redémarrer (essai : désactivé)"
glyph   = "refresh"
command = "notify-send 'Session d essai' 'Redémarrage désactivé'"

[[shell.session.actions]]
action  = "command"
label   = "Éteindre (essai : désactivé)"
glyph   = "power"
variant = "destructive"
command = "notify-send 'Session d essai' 'Extinction désactivée'"
TOML

# tmux : serveur séparé, avec la config Lawliet installée dans la maison d'essai
cat > "$ESSAI/bin/tmux" <<SH
#!/bin/sh
exec /usr/bin/tmux -f "$MAISON/.tmux.conf" "\$@"
SH
chmod +x "$ESSAI/bin/tmux"

# Son : on branche la session d'essai sur le serveur audio réel
for s in pipewire-0 pipewire-0-manager pulse; do
    [ -e "$HOTE_RUN/$s" ] && ln -sfn "$HOTE_RUN/$s" "$RUN/$s"
done

# ── Environnement isolé ──
unset NOTIFY_SOCKET DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP XDG_SESSION_DESKTOP \
      DESKTOP_SESSION XDG_SESSION_ID XDG_SEAT XDG_VTNR GNOME_SETUP_DISPLAY
export XDG_CONFIG_HOME="$MAISON/.config"
export XDG_DATA_HOME="$MAISON/.local/share"
export XDG_STATE_HOME="$MAISON/.local/state"
export XDG_CACHE_HOME="$MAISON/.cache"
export XDG_DATA_DIRS="$DONNEES_NOCT$HOME/.local/share:/var/lib/flatpak/exports/share:$HOME/.local/share/flatpak/exports/share:/usr/local/share:/usr/share"
export XDG_RUNTIME_DIR="$RUN"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$RUN/bus"
export TMUX_TMPDIR="$RUN"
export PATH="$ESSAI/bin:$CHEMIN_NOCT$PATH"

DBUS_PID="$(dbus-daemon --session --address="$DBUS_SESSION_BUS_ADDRESS" --fork --print-pid)"
nettoyer() { [ -n "${DBUS_PID:-}" ] && kill "$DBUS_PID" 2>/dev/null; }
trap nettoyer EXIT

# Une fois Hyprland prêt : lui présenter les services D-Bus (portail, réglages…)
(
    ecran=""; inst=""
    for _ in $(seq 1 80); do
        for s in "$RUN"/wayland-[0-9]*; do
            [ -S "$s" ] && ecran="${s##*/}"
        done
        for d in "$RUN"/hypr/*/; do
            [ -d "$d" ] && inst="$(basename "$d")"
        done
        [ -n "$ecran" ] && [ -n "$inst" ] && break
        sleep 0.25
    done
    WAYLAND_DISPLAY="$ecran" HYPRLAND_INSTANCE_SIGNATURE="$inst" XDG_CURRENT_DESKTOP=Hyprland \
        dbus-update-activation-environment WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP \
        XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_CACHE_HOME XDG_DATA_DIRS PATH
) &

cat <<'AIDE'

── Session d'essai : la touche principale est Alt (et non Super)
   GNOME garde pour lui la plupart des raccourcis Super. Dans la vraie session,
   remplace « Alt » par « Super » dans tout ce qui suit.

   Alt + A           lanceur d'applications      Alt + F1    tous les raccourcis
   Alt + Entrée      terminal                     Alt + N     réglages rapides
   Alt + Maj + T     JOUR ↔ NUIT                  Alt + Ctrl + T   retour à l'automatique
   Alt + F / H / Q   agrandir / réduire / fermer  Alt + W     flottante ↔ mosaïque
   Alt + & é " …     bureaux 1, 2, 3…             Alt + F3    mode économie

   Pris par GNOME pendant l'essai (normal) : Alt+Tab, Alt+Espace, Alt+Échap,
   Alt+F2 (style plat ↔ verre), Alt+Impr, Ctrl+Alt+flèches. ⚠ N'utilise PAS Alt+F4 ni Ctrl+Alt+Suppr : GNOME les
   intercepte (Alt+F4 fermerait toute la fenêtre d'essai, Ctrl+Alt+Suppr
   ouvrirait la déconnexion de GNOME).

   Fermer l'essai : Ctrl + Alt + Retour arrière.
   Wi-Fi, Bluetooth et son agissent sur la vraie machine.

AIDE

export WAYLAND_DISPLAY="$HOTE_RUN/wayland-0"
Hyprland -c "$XDG_CONFIG_HOME/hypr/hyprland.lua" > "$ESSAI/hyprland.log" 2>&1
echo "Session d'essai fermée. Journaux : ${ESSAI/#$HOME/\~}/hyprland.log et ${MAISON/#$HOME/\~}/.cache/noctalia/noctalia.log"
