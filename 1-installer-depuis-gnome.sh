#!/usr/bin/env bash
# ╭──────────────────────────────────────────────────────────────────────────╮
# │ Lawliet Ultime : étape 1, à lancer depuis ta session GNOME               │
# │                                                                          │
# │   bash 1-installer-depuis-gnome.sh               installe                │
# │   bash 1-installer-depuis-gnome.sh --simulation  montre sans rien faire  │
# │                                  (ou --dry-run, c'est la même option)    │
# │   Autres options : --sans-paquets, --avec-kitty-tmux (installe aussi les │
# │   exemples de config kitty et tmux du dossier exemples/)                 │
# │                                                                          │
# │ Ce que le script fait, dans l'ordre :                                    │
# │   1. vérifie Fedora, Hyprland (>= 0.57) et la session de connexion ;     │
# │   2. installe Noctalia (barre, dock, panneaux) depuis les dépôts Fedora ;│
# │   3. sauvegarde tout ce qu'il va remplacer, avec un script de retour ;   │
# │   4. installe les configs Hyprland et Noctalia, les fonds d'écran ;      │
# │   5. reprend tes applis favorites de GNOME pour le dock ;                │
# │   6. vérifie le résultat avec les validateurs officiels.                 │
# │                                                                          │
# │ GNOME reste intact et reste disponible à la connexion.                   │
# ╰──────────────────────────────────────────────────────────────────────────╯
# Les « ~/… » entre guillemets sont du texte affiché, pas des chemins utilisés.
# shellcheck disable=SC2088,SC1091
set -euo pipefail

ICI="$(cd "$(dirname "$0")" && pwd)"
SIMULATION=false
SANS_PAQUETS=false
# Configs kitty et tmux : installées par défaut (true) ou seulement sur demande (false)
KITTY_TMUX=false
# Nom affiché de kitty dans le dock et les notifications (vide : on ne le change pas)
NOM_KITTY=""
DOSSIER_KITTY="$ICI/exemples/kitty"
DOSSIER_TMUX="$ICI/exemples/tmux"
for arg in "$@"; do
    case "$arg" in
        --simulation|--dry-run) SIMULATION=true ;;
        --sans-paquets)    SANS_PAQUETS=true ;;   # tu installes les paquets toi-même
        --avec-kitty-tmux) KITTY_TMUX=true ;;
        --sans-kitty-tmux) KITTY_TMUX=false ;;    # garde tes configs kitty et tmux
        *) echo "Option inconnue : $arg (options : --simulation ou --dry-run, --sans-paquets, --avec-kitty-tmux, --sans-kitty-tmux)" >&2; exit 2 ;;
    esac
done

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
DATE="$(date +%Y%m%d-%H%M%S)"
SAUVEGARDE="$CONFIG/lawliet-sauvegardes/$DATE"
IMAGES="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")"
FONDS="$IMAGES/Fonds-ecran"

# ── Affichage ──────────────────────────────────────────────────────────────
if [ -t 1 ]; then
    B=$'\e[1m'; V=$'\e[32m'; J=$'\e[33m'; R=$'\e[31m'; G=$'\e[2m'; N=$'\e[0m'
else
    B=""; V=""; J=""; R=""; G=""; N=""
fi
etape() { printf '\n%s━━ %s%s\n' "$B" "$1" "$N"; }
ok()    { printf '  %s✓%s %s\n' "$V" "$N" "$1"; }
info()  { printf '  %s·%s %s\n' "$G" "$N" "$1"; }
alerte(){ printf '  %s!%s %s\n' "$J" "$N" "$1"; }
erreur(){ printf '  %s✗ %s%s\n' "$R" "$1" "$N" >&2; }
stop()  { erreur "$1"; exit 1; }

# Exécute une commande, ou l'affiche seulement en simulation
faire() {
    if $SIMULATION; then
        printf '  %s[simulation]%s %s\n' "$J" "$N" "$*"
    else
        "$@"
    fi
}

# Sauvegarde un fichier ou dossier (en le copiant) avant de le toucher
sauver() {
    local cible="$1"
    [ -e "$cible" ] || return 0
    local rel="${cible#"$HOME"/}"
    faire mkdir -p "$SAUVEGARDE/$(dirname "$rel")"
    faire cp -a "$cible" "$SAUVEGARDE/$rel"
    info "sauvegardé : ~/$rel"
}

printf '%s\nLawliet Ultime : installation depuis GNOME%s\n' "$B" "$N"
$SIMULATION && alerte "Mode simulation : rien ne sera modifié."

# ── 1. Vérifications ───────────────────────────────────────────────────────
etape "1/6 · Vérifications"

[ "$(id -u)" -ne 0 ] || stop "Ne lance pas ce script avec sudo : il demandera le mot de passe lui-même."
grep -q '^ID=fedora' /etc/os-release || stop "Ce script est prévu pour Fedora."
ok "Fedora $(. /etc/os-release && echo "$VERSION_ID")"

for f in config/hypr/hyprland.lua config/noctalia/config.toml config/noctalia/palettes/Lawliet.json fonds/lawliet-jour.png outils/dossiers.py; do
    [ -e "$ICI/$f" ] || stop "Fichier manquant dans le dossier du script : $f"
done
if $KITTY_TMUX; then
    for f in "$ICI/icones/kitty-lawliet.png" "$DOSSIER_KITTY/kitty.conf" "$DOSSIER_KITTY/fond-lawliet.jpg" "$DOSSIER_TMUX/tmux.conf"; do
        [ -e "$f" ] || stop "Fichier manquant dans le dossier du script : ${f#"$ICI"/}"
    done
fi
ok "Fichiers du projet présents"

command -v Hyprland >/dev/null || stop "Hyprland n'est pas installé. Installe-le d'abord : sudo dnf copr enable lionheartp/Hyprland && sudo dnf install hyprland hyprland-uwsm"
VERSION_HYPR="$(Hyprland --version 2>/dev/null | sed -n 's/^Hyprland \([0-9.]*\).*/\1/p' | head -n 1)"
if [ "$(printf '%s\n0.57.0\n' "$VERSION_HYPR" | sort -V | head -n 1)" != "0.57.0" ]; then
    stop "Hyprland $VERSION_HYPR est trop ancien : cette config utilise le format Lua de la 0.57. Mets à jour : sudo dnf upgrade hyprland"
fi
ok "Hyprland $VERSION_HYPR"

if [ -f /usr/share/wayland-sessions/hyprland-uwsm.desktop ]; then
    ok "Session « Hyprland (uwsm-managed) » disponible à la connexion"
else
    alerte "Session uwsm absente : tu pourras choisir « Hyprland » à la connexion (ou installer hyprland-uwsm)."
fi

if [ "${XDG_CURRENT_DESKTOP:-}" != "GNOME" ]; then
    alerte "Tu n'es pas dans GNOME (XDG_CURRENT_DESKTOP=${XDG_CURRENT_DESKTOP:-?}). Le script fonctionne quand même."
fi

# ── 2. Paquets ─────────────────────────────────────────────────────────────
etape "2/6 · Paquets"

# noctalia            barre, dock, lanceur, notifications, verrouillage, fond d'écran
# adw-gtk3-theme      thème GTK 3 que Noctalia recolore
# papirus-icon-theme  icônes, en version claire et sombre
# qt6ct               applique les couleurs aux applications Qt
# playerctl           touches lecture / pause du portable
# hyprpicker          pipette (SUPER+MAJ+C)
# hyprlauncher        lanceur de secours si Noctalia ne démarre pas
# flameshot           capture avec annotations (SUPER+S)
PAQUETS=(noctalia adw-gtk3-theme papirus-icon-theme qt6ct playerctl hyprpicker hyprlauncher flameshot)
MANQUANTS=()
for p in "${PAQUETS[@]}"; do
    if rpm -q "$p" >/dev/null 2>&1; then
        ok "$p déjà installé"
    else
        MANQUANTS+=("$p")
    fi
done
if [ ${#MANQUANTS[@]} -gt 0 ]; then
    if $SANS_PAQUETS; then
        alerte "Non installés (--sans-paquets) : ${MANQUANTS[*]}"
    else
        info "À installer : ${MANQUANTS[*]}"
        faire sudo dnf install -y "${MANQUANTS[@]}"
        $SIMULATION || ok "Paquets installés"
    fi
fi
if ! $SIMULATION; then
    command -v noctalia >/dev/null || stop "Noctalia n'a pas pu être installé (sudo dnf install noctalia)."
    ok "$(noctalia --version 2>/dev/null | head -n 1)"
fi

# ── 3. Sauvegarde ──────────────────────────────────────────────────────────
etape "3/6 · Sauvegarde de l'existant → ${SAUVEGARDE/#$HOME/\~}"

faire mkdir -p "$SAUVEGARDE"
sauver "$CONFIG/hypr"
sauver "$CONFIG/noctalia"
sauver "$CONFIG/gtk-3.0/gtk.css"
sauver "$CONFIG/gtk-4.0/gtk.css"
sauver "$CONFIG/kitty/kitty.conf"
sauver "$CONFIG/qt6ct/qt6ct.conf"
sauver "$HOME/.tmux.conf"

# Ce que l'installation va créer et qui n'existait pas : on en garde la liste
# (crees.txt), pour que le retour arrière le retire. Les fichiers qui existent
# déjà n'y figurent pas : eux sont sauvegardés ci-dessus et seront rétablis.
DONNEES="${XDG_DATA_HOME:-$HOME/.local/share}"
ETAT="${XDG_STATE_HOME:-$HOME/.local/state}"
A_CREER=(
    "$CONFIG/gtk-3.0/gtk.css" "$CONFIG/gtk-3.0/noctalia.css" "$CONFIG/gtk-3.0/noctalia-extensions.css"
    "$CONFIG/gtk-4.0/gtk.css" "$CONFIG/gtk-4.0/noctalia.css" "$CONFIG/gtk-4.0/noctalia-extensions.css"
    "$CONFIG/qt6ct/qt6ct.conf" "$CONFIG/qt6ct/colors/noctalia.conf"
    "$CONFIG/kitty/themes/noctalia.conf"
    "$ETAT/lawliet/bienvenue"
)
for f in "$ICI"/fonds/*; do
    [ -f "$f" ] && A_CREER+=("$FONDS/$(basename "$f")")
done
if $KITTY_TMUX; then
    A_CREER+=(
        "$CONFIG/kitty/kitty.conf" "$CONFIG/kitty/fond-lawliet.jpg" "$CONFIG/kitty/kitty.app.png"
        "$HOME/.tmux.conf" "$DONNEES/lawliet/kitty-lawliet.png" "$DONNEES/applications/kitty.desktop"
    )
fi
CREES=()
for f in "${A_CREER[@]}"; do
    [ -e "$f" ] || CREES+=("${f#"$HOME"/}")
done
if ! $SIMULATION; then
    printf '%s\n' "${CREES[@]}" > "$SAUVEGARDE/crees.txt"
fi
info "${#CREES[@]} fichier(s) nouveau(x) : le retour arrière les retirera"

# Réglages GNOME que Noctalia modifiera (partagés entre GNOME et Hyprland)
lire() { gsettings get org.gnome.desktop.interface "$1" 2>/dev/null || echo "''"; }
if ! $SIMULATION; then
    cat > "$SAUVEGARDE/restaurer.sh" <<RESTAURER
#!/usr/bin/env bash
# Remet les fichiers et réglages tels qu'ils étaient le $DATE.
# À lancer depuis GNOME :  bash "$SAUVEGARDE/restaurer.sh"
set -u
ICI="\$(cd "\$(dirname "\$0")" && pwd)"
echo "Restauration de la sauvegarde \$ICI"
for chemin in .config/hypr .config/noctalia; do
    if [ -e "\$ICI/\$chemin" ]; then
        rm -rf "\$HOME/\$chemin" && cp -a "\$ICI/\$chemin" "\$HOME/\$chemin" && echo "  rétabli : ~/\$chemin"
    elif [ -e "\$HOME/\$chemin" ]; then
        mv "\$HOME/\$chemin" "\$HOME/\$chemin.lawliet-retire-\$(date +%s)" && echo "  mis de côté : ~/\$chemin (n'existait pas avant)"
    fi
done
for fichier in .config/gtk-3.0/gtk.css .config/gtk-4.0/gtk.css .config/kitty/kitty.conf .config/qt6ct/qt6ct.conf .local/share/applications/kitty.desktop .tmux.conf; do
    [ -e "\$ICI/\$fichier" ] && cp -a "\$ICI/\$fichier" "\$HOME/\$fichier" && echo "  rétabli : ~/\$fichier"
done
for theme in Lawliet-Jour Lawliet-Nuit; do
    d="\${XDG_DATA_HOME:-\$HOME/.local/share}/icons/\$theme"
    [ -d "\$d" ] && rm -rf "\$d" && echo "  retiré : thème d'icônes \$theme"
done
# Fichiers que l'installation avait créés (ils n'existaient pas avant)
if [ -f "\$ICI/crees.txt" ]; then
    while IFS= read -r rel; do
        case "\$rel" in ""|/*|*..*) continue ;; esac
        if [ -f "\$HOME/\$rel" ] || [ -L "\$HOME/\$rel" ]; then
            rm -f "\$HOME/\$rel" && echo "  retiré : ~/\$rel (créé par l'installation)"
            rmdir "\$(dirname "\$HOME/\$rel")" 2>/dev/null
        fi
    done < "\$ICI/crees.txt"
fi
gsettings set org.gnome.desktop.interface gtk-theme $(lire gtk-theme)
gsettings set org.gnome.desktop.interface icon-theme $(lire icon-theme)
gsettings set org.gnome.desktop.interface color-scheme $(lire color-scheme)
systemctl --user unmask dunst.service 2>/dev/null
echo "Terminé. Déconnecte-toi puis reconnecte-toi pour tout recharger."
RESTAURER
    chmod +x "$SAUVEGARDE/restaurer.sh"
fi
ok "Script de retour arrière : ${SAUVEGARDE/#$HOME/\~}/restaurer.sh"

# ── 4. Installation des configs ────────────────────────────────────────────
etape "4/6 · Installation des configurations"

# Hyprland : on remplace tout le dossier, une fois sa copie de sauvegarde vérifiée
if [ -e "$CONFIG/hypr" ]; then
    if ! $SIMULATION && [ ! -d "$SAUVEGARDE/.config/hypr" ]; then
        stop "La sauvegarde de ~/.config/hypr est introuvable : arrêt sans rien remplacer."
    fi
    faire rm -rf "$CONFIG/hypr"
fi
faire mkdir -p "$CONFIG/hypr"
faire cp -a "$ICI/config/hypr/." "$CONFIG/hypr/"
# couleurs_auto.lua est écrit par Noctalia, pas par le projet. On le remet, sinon
# les contours suivraient l'heure au lieu du vrai mode jusqu'à la prochaine bascule.
if [ -f "$SAUVEGARDE/.config/hypr/lawliet/couleurs_auto.lua" ]; then
    faire cp -a "$SAUVEGARDE/.config/hypr/lawliet/couleurs_auto.lua" "$CONFIG/hypr/lawliet/"
fi
ok "~/.config/hypr (hyprland.lua + modules lawliet/)"

# Noctalia : on ajoute nos fichiers sans effacer un éventuel réglage existant
faire mkdir -p "$CONFIG/noctalia"
faire cp -a "$ICI/config/noctalia/." "$CONFIG/noctalia/"
faire chmod +x "$CONFIG/noctalia/scripts/mode.sh"
ok "~/.config/noctalia (config, palette Lawliet, modèles, script jour/nuit)"

# GTK : on retire les surcharges de couleurs laissées par les essais précédents.
# Noctalia y ajoutera lui-même la ligne @import vers ses couleurs.
for v in gtk-3.0 gtk-4.0; do
    # Déjà fait lors d'une installation précédente : on n'y retouche pas, pour
    # garder la ligne @import que Noctalia y a ajoutée.
    if grep -q 'Couleurs gérées par Noctalia' "$CONFIG/$v/gtk.css" 2>/dev/null; then
        continue
    fi
    if ! $SIMULATION; then
        mkdir -p "$CONFIG/$v"
        printf '/* Couleurs gérées par Noctalia (thème Lawliet). Ancien contenu : %s */\n' \
            "${SAUVEGARDE/#$HOME/\~}/.config/$v/gtk.css" > "$CONFIG/$v/gtk.css"
    else
        faire "réinitialiser $CONFIG/$v/gtk.css"
    fi
done
ok "gtk.css nettoyés (les anciennes couleurs écrasaient le thème)"

# Qt : qt6ct doit lire la palette écrite par Noctalia
QT="$CONFIG/qt6ct/qt6ct.conf"
if [ -f "$QT" ]; then
    faire sed -i \
        -e "s|^color_scheme_path=.*|color_scheme_path=$CONFIG/qt6ct/colors/noctalia.conf|" \
        -e 's|^custom_palette=.*|custom_palette=true|' "$QT"
    # Lignes absentes : on les ajoute sous [Appearance]
    if ! $SIMULATION && ! grep -q '^color_scheme_path=' "$QT"; then
        sed -i "/^\[Appearance\]/a color_scheme_path=$CONFIG/qt6ct/colors/noctalia.conf" "$QT"
    fi
    if ! $SIMULATION && ! grep -q '^custom_palette=' "$QT"; then
        sed -i '/^\[Appearance\]/a custom_palette=true' "$QT"
    fi
else
    if ! $SIMULATION; then
        mkdir -p "$CONFIG/qt6ct"
        printf '[Appearance]\ncolor_scheme_path=%s\ncustom_palette=true\nicon_theme=Papirus-Dark\nstyle=Fusion\n' \
            "$CONFIG/qt6ct/colors/noctalia.conf" > "$QT"
    else
        faire "créer $QT"
    fi
fi
ok "qt6ct pointe vers les couleurs Noctalia"

if $KITTY_TMUX; then
    # kitty : la config, avec son image de fond rangée à côté et les couleurs Lawliet
    faire mkdir -p "$CONFIG/kitty"
    faire cp "$DOSSIER_KITTY/kitty.conf" "$CONFIG/kitty/kitty.conf"
    faire cp "$DOSSIER_KITTY/fond-lawliet.jpg" "$CONFIG/kitty/fond-lawliet.jpg"
    # kitty.app.png : kitty prend cette icône à la place de son logo, pour ses
    # notifications et ses fenêtres (il joint le chemin de l'image à chaque notification)
    faire cp "$ICI/icones/kitty-lawliet.png" "$CONFIG/kitty/kitty.app.png"
    ok "kitty : config (police, fond Lawliet, splits) + couleurs jour/nuit + icône Lawliet"

    # tmux : la config + une barre qui suit les couleurs du terminal
    faire cp "$DOSSIER_TMUX/tmux.conf" "$HOME/.tmux.conf"
    ok "tmux : config + thème Lawliet (suit le jour/nuit tout seul)"
    if [ -d "$HOME/.tmux/plugins/tpm" ] && [ ! -d "$HOME/.tmux/plugins/tmux-yank" ]; then
        alerte "Plugin tmux-yank déclaré mais pas installé : dans tmux, fais Ctrl+A puis I (i majuscule)."
    fi
else
    info "kitty et tmux : tes configs ne sont pas touchées (--avec-kitty-tmux pour installer les exemples)"
    if ! grep -q 'themes/noctalia.conf' "$CONFIG/kitty/kitty.conf" 2>/dev/null; then
        info "Pour que kitty suive le jour/nuit, ajoute à la fin de ~/.config/kitty/kitty.conf :"
        info "    include themes/noctalia.conf"
    fi
fi

# ── 5. Fonds d'écran et dock ───────────────────────────────────────────────
etape "5/6 · Fonds d'écran, icônes et applications du dock"

faire mkdir -p "$FONDS"
# Tous les fonds du dossier fonds/. Ajoute les tiens par paires : nom-jour.png
# et nom-nuit.png (voir le README).
for f in "$ICI"/fonds/*; do
    [ -f "$f" ] || continue
    faire cp --update=none "$f" "$FONDS/$(basename "$f")"
done
ok "Fonds copiés dans ${FONDS/#$HOME/\~} (paires jour/nuit)"

# Icônes : Papirus avec des dossiers aux couleurs de la palette, dans ton dossier
# personnel (rien n'est modifié dans /usr/share). Jour : bleu acier. Nuit : or.
ICONES="${XDG_DATA_HOME:-$HOME/.local/share}/icons"
# L'icône Lawliet de kitty ne va dans les thèmes qu'avec la config kitty
APPLI_KITTY=()
if $KITTY_TMUX; then
    APPLI_KITTY=(--appli "kitty=$ICI/icones/kitty-lawliet.png")
fi
if [ -d /usr/share/icons/Papirus ] || $SIMULATION; then
    faire python3 -I "$ICI/outils/dossiers.py" --nom Lawliet-Jour --herite Papirus-Light \
        --face 45708C --dos 2F5066 --symbole E6E1CB --papier F4F0DF \
        "${APPLI_KITTY[@]}" --sortie "$ICONES"
    faire python3 -I "$ICI/outils/dossiers.py" --nom Lawliet-Nuit --herite Papirus-Dark \
        --face DDBD8E --dos B39468 --symbole 5A4530 --papier F4F0DF \
        "${APPLI_KITTY[@]}" --sortie "$ICONES"
    ok "Icônes Lawliet-Jour et Lawliet-Nuit (dossiers acier / or)"
else
    alerte "Papirus absent : dossiers aux couleurs Lawliet non créés (sudo dnf install papirus-icon-theme, puis relance)"
fi

# Icône Lawliet de kitty : on garde ton lanceur s'il est valide, sinon on le recrée
# avec l'icône copiée dans un endroit stable (elle ne dépend plus de ~/Pictures).
APPS="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
LANCEUR="$APPS/kitty.desktop"
# (sur une machine neuve le lanceur n'existe pas : on ne le lit que s'il est là,
# sinon l'échec de sed arrêterait tout le script sans message)
ICONE_ACTUELLE=""
if [ -f "$LANCEUR" ]; then
    ICONE_ACTUELLE="$(sed -n 's/^Icon=//p' "$LANCEUR" | head -n 1)"
fi
if ! $KITTY_TMUX; then
    :   # le lanceur de kitty n'est pas touché
elif [ -n "$ICONE_ACTUELLE" ] && [ "${ICONE_ACTUELLE#/}" != "$ICONE_ACTUELLE" ] && [ -f "$ICONE_ACTUELLE" ]; then
    ok "Icône Lawliet de kitty conservée (${ICONE_ACTUELLE/#$HOME/\~})"
elif [ -f /usr/share/applications/kitty.desktop ]; then
    ICONE_STABLE="${XDG_DATA_HOME:-$HOME/.local/share}/lawliet/kitty-lawliet.png"
    sauver "$LANCEUR"
    faire mkdir -p "$(dirname "$ICONE_STABLE")" "$APPS"
    faire cp "$ICI/icones/kitty-lawliet.png" "$ICONE_STABLE"
    if ! $SIMULATION; then
        # Copie du lanceur officiel. Changent : l'icône (toutes les lignes Icon=,
        # y compris celles des actions comme « Nouvelle fenêtre ») et, si NOM_KITTY
        # est rempli, le nom affiché, que Noctalia montre en tête des notifications
        sed -e "s|^Icon=.*|Icon=$ICONE_STABLE|" ${NOM_KITTY:+-e "s|^Name=kitty\$|Name=$NOM_KITTY|"} \
            /usr/share/applications/kitty.desktop > "$LANCEUR"
    else
        faire "créer $LANCEUR avec Icon=$ICONE_STABLE"
    fi
    ok "Icône Lawliet de kitty installée"
fi

# Favoris du dock GNOME → dock Noctalia (seulement ceux qui existent vraiment)
FAVORIS=()
mapfile -t BRUTS < <(gsettings get org.gnome.shell favorite-apps 2>/dev/null | tr -d "[]'," | tr ' ' '\n' | sed '/^$/d')
DOSSIERS_APPS=("$HOME/.local/share/applications" /usr/share/applications /var/lib/flatpak/exports/share/applications "$HOME/.local/share/flatpak/exports/share/applications")
for entree in "${BRUTS[@]}"; do
    # Les Paramètres GNOME refusent de s'ouvrir hors de GNOME : on met à la
    # place la fenêtre de réglages de Noctalia.
    [ "$entree" = "org.gnome.Settings.desktop" ] && entree="dev.noctalia.Noctalia.desktop"
    for d in "${DOSSIERS_APPS[@]}"; do
        if [ -f "$d/$entree" ]; then
            FAVORIS+=("${entree%.desktop}")
            break
        fi
    done
done
[ ${#FAVORIS[@]} -eq 0 ] && FAVORIS=(org.gnome.Nautilus kitty org.mozilla.firefox)
LISTE="$(printf '"%s", ' "${FAVORIS[@]}")"
LISTE="[${LISTE%, }]"

if ! $SIMULATION; then
    cat > "$CONFIG/noctalia/chemins.toml" <<CHEMINS
# Écrit par 1-installer-depuis-gnome.sh le $DATE : chemins propres à cette machine.

[wallpaper]
directory = "$FONDS"

[wallpaper.default]
path = "$FONDS/lawliet-nuit.png"

[dock]
# Repris de tes favoris GNOME. Identifiants = noms des fichiers .desktop, sans l'extension.
pinned = $LISTE
CHEMINS
fi
ok "Dock : ${FAVORIS[*]}"

# dunst (installé par une tentative précédente) peut être réveillé par D-Bus et
# voler les notifications à Noctalia. On le neutralise pour ton utilisateur
# seulement ; GNOME n'est pas concerné. Le script de retour arrière le rétablit.
if systemctl --user cat dunst.service >/dev/null 2>&1; then
    if faire systemctl --user mask dunst.service; then
        ok "dunst neutralisé (les notifications passent par Noctalia)"
    else
        alerte "Impossible de neutraliser dunst ; si les notifications ne s'affichent pas : systemctl --user mask dunst.service"
    fi
fi

# ── 6. Vérification ────────────────────────────────────────────────────────
etape "6/6 · Vérification"

if $SIMULATION; then
    info "Vérifications sautées en simulation."
else
    # « || true » : si Hyprland rend un code d'erreur, on continue pour afficher
    # son message ci-dessous au lieu de s'arrêter sans rien dire
    SORTIE="$(Hyprland --verify-config -c "$CONFIG/hypr/hyprland.lua" 2>&1 | sed -n '/Config parsing result/,$p' | tail -n +3 || true)"
    if [ "$(printf '%s' "$SORTIE" | tr -d '[:space:]')" = "configok" ]; then
        ok "Config Hyprland valide (vérifiée par Hyprland lui-même)"
    else
        erreur "Hyprland signale un problème :"
        printf '%s\n' "$SORTIE" | sed 's/^/      /' >&2
        exit 1
    fi
    if noctalia config validate >/dev/null 2>&1; then
        ok "Config Noctalia valide"
    else
        erreur "Noctalia signale un problème :"
        noctalia config validate 2>&1 | sed 's/^/      /' >&2
        exit 1
    fi
fi

cat <<FIN

${B}Installation terminée.${N}

  1. Déconnecte-toi de GNOME.
  2. À l'écran de connexion, clique sur ton nom, puis sur la roue dentée
     en bas à droite et choisis ${B}Hyprland (uwsm-managed)${N}.
  3. Connecte-toi, ouvre un terminal (${B}SUPER + Entrée${N}) et lance :
         bash "$ICI/2-configurer-dans-hyprland.sh"

  Raccourcis : ${B}SUPER + F1${N} les affiche tous.
  En cas de souci, la roue dentée permet de revenir à GNOME, et
  ${SAUVEGARDE/#$HOME/\~}/restaurer.sh remet tout comme avant.
FIN
