#!/usr/bin/env bash
# ╭──────────────────────────────────────────────────────────────────────────╮
# │ Lawliet Ultime : désinstallation. À lancer de préférence depuis GNOME.   │
# │                                                                          │
# │   bash 3-desinstaller.sh               remet tout comme avant            │
# │   bash 3-desinstaller.sh --simulation  montre sans rien faire            │
# │                                  (ou --dry-run, c'est la même option)    │
# │   bash 3-desinstaller.sh --oui         ne demande pas de confirmation    │
# │                                                                          │
# │ Chaque installation a rangé ce qu'elle remplaçait dans                   │
# │ ~/.config/lawliet-sauvegardes/<date>/, avec un script restaurer.sh.      │
# │ La plus ancienne sauvegarde est l'état d'avant la première installation :│
# │ c'est elle que ce script rétablit. Il retire ensuite les fichiers que    │
# │ les installations suivantes avaient créés.                               │
# │                                                                          │
# │ Les paquets installés (noctalia, flameshot…) ne sont pas retirés.        │
# ╰──────────────────────────────────────────────────────────────────────────╯
# Les « ~/… » entre guillemets sont du texte affiché, pas des chemins utilisés.
# shellcheck disable=SC2088
set -uo pipefail

SIMULATION=false
CONFIRME=false
for arg in "$@"; do
    case "$arg" in
        --simulation|--dry-run) SIMULATION=true ;;
        --oui) CONFIRME=true ;;
        *) echo "Option inconnue : $arg (options : --simulation ou --dry-run, --oui)" >&2; exit 2 ;;
    esac
done

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
SAUVEGARDES="$CONFIG/lawliet-sauvegardes"

[ "$(id -u)" -ne 0 ] || { echo "Ne lance pas ce script avec sudo." >&2; exit 1; }

# Les dossiers portent la date de l'installation (AAAAMMJJ-HHMMSS) : l'ordre
# alphabétique est donc l'ordre du temps.
mapfile -t LISTE < <(find "$SAUVEGARDES" -mindepth 1 -maxdepth 1 -type d -name '[0-9]*' 2>/dev/null | sort)
if [ ${#LISTE[@]} -eq 0 ]; then
    echo "Aucune sauvegarde dans ${SAUVEGARDES/#$HOME/\~} : rien à désinstaller." >&2
    exit 1
fi
PREMIERE="${LISTE[0]}"
if [ ! -f "$PREMIERE/restaurer.sh" ]; then
    echo "Pas de restaurer.sh dans ${PREMIERE/#$HOME/\~} : arrêt sans rien toucher." >&2
    exit 1
fi

echo "Désinstallation de Lawliet Ultime"
echo "  Sauvegarde rétablie : ${PREMIERE/#$HOME/\~} (la plus ancienne des ${#LISTE[@]})"
if [ "${XDG_CURRENT_DESKTOP:-}" = "Hyprland" ]; then
    echo "  ! Tu es dans Hyprland : la config va changer sous tes pieds. Mieux vaut le faire depuis GNOME."
fi

if $SIMULATION; then
    echo "  [simulation] bash ${PREMIERE/#$HOME/\~}/restaurer.sh"
elif ! $CONFIRME; then
    printf '  Continuer ? Tape « oui » puis Entrée : '
    read -r reponse
    [ "$reponse" = "oui" ] || { echo "Annulé, rien n'a été modifié."; exit 0; }
fi

if ! $SIMULATION; then
    bash "$PREMIERE/restaurer.sh"
fi

# Fichiers créés par les installations suivantes. Ils n'existaient pas à ce
# moment-là : s'ils figurent dans la première sauvegarde, c'est qu'ils viennent
# d'être rétablis, et on les garde.
for s in "${LISTE[@]:1}"; do
    [ -f "$s/crees.txt" ] || continue
    while IFS= read -r rel; do
        case "$rel" in ""|/*|*..*) continue ;; esac
        [ -e "$PREMIERE/$rel" ] && continue
        if [ -f "$HOME/$rel" ] || [ -L "$HOME/$rel" ]; then
            if $SIMULATION; then
                echo "  [simulation] retirer ~/$rel"
            else
                rm -f "$HOME/$rel" && echo "  retiré : ~/$rel (créé par une installation)"
                rmdir "$(dirname "$HOME/$rel")" 2>/dev/null
            fi
        fi
    done < "$s/crees.txt"
done

if $SIMULATION; then
    echo "Simulation terminée : rien n'a été modifié."
else
    echo "La config Lawliet n'est pas détruite : elle est mise de côté dans ~/.config/hypr.lawliet-retire-* et"
    echo "~/.config/noctalia.lawliet-retire-* (au cas où tu y aurais fait des réglages). Supprime ces dossiers,"
    echo "et ${SAUVEGARDES/#$HOME/\~}, quand tu n'en as plus besoin."
fi
