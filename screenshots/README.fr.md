# Lawliet Ultime

Un bureau pour Hyprland 0.57 qui se manie comme GNOME, configuré en Lua natif,
avec une palette crème le jour et bleu nuit le soir, qui bascule toute seule.

English version: [README.md](README.md) · Versão portuguesa: [README.pt.md](README.pt.md)

![Lawliet Ultime, mode jour](screenshots/jour.png)

## 1. Galerie

| Jour | Nuit |
|---|---|
| ![Mode jour](screenshots/jour.png) | ![Mode nuit](screenshots/nuit.png) |

| Lanceur | Fenêtres réduites, affichées par-dessus le bureau assombri (`SUPER + MAJ + H`) |
|---|---|
| ![Lanceur](screenshots/lanceur.png) | ![Fenêtres réduites](screenshots/fenetres-reduites.png) |

| Dock intelligent sur un bureau vide | Aide des raccourcis (`SUPER + F1`) |
|---|---|
| ![Dock](screenshots/dock.png) | ![Aide des raccourcis](screenshots/raccourcis.png) |

| La palette | Couleurs des dossiers (jour : bleu acier, nuit : or) |
|---|---|
| ![La palette Lawliet, jour et nuit](screenshots/palette.png) | ![Icônes de dossiers en mode jour et nuit](screenshots/dossiers.png) |

Les captures ont été prises dans une session imbriquée et isolée, avec un
dossier personnel neuf et l'exemple kitty du dossier `exemples/`. La barre du
haut reste cachée tant que la souris ne touche pas le bord haut : elle
n'apparaît donc pas. L'écran de verrouillage est celui de Noctalia et n'est
pas montré : il ne se capture pas.

## 2. Ce qui le distingue

Chaque point ci-dessous se vérifie dans le code.

- **Config Lua native et modulaire.** `hyprland.lua` ne fait que charger dix
  petits modules de `config/hypr/lawliet/`. Un seul fichier, `preferences.lua`,
  regroupe ce qu'un utilisateur est censé régler (applis, clavier, écrans,
  tailles, style).
- **Palette jour et nuit automatique.** Noctalia change de thème à 07:00 et à
  19:00 (`[location]` dans `config.toml`, sans géolocalisation). Un modèle
  réécrit `couleurs_auto.lua`, donc les contours de Hyprland suivent. GTK 3 et
  4, Qt et kitty sont recolorés par Noctalia. Un script (`scripts/mode.sh`)
  change le thème d'icônes et échange les fonds d'écran rangés par paires
  `nom-jour` / `nom-nuit`.
- **Un seul fichier de palette.** Toutes les couleurs viennent de
  `config/noctalia/palettes/Lawliet.json`. `outils/contraste.py` mesure le
  contraste WCAG de chaque couple texte et fond, et échoue si l'un est trop bas.
- **Un rebord 3D sous chaque fenêtre, sans modifier Hyprland.** C'est une ombre
  nette décalée vers le bas (`apparence.lua`).
- **Réduire, comme dans GNOME.** Hyprland ne sait pas réduire : `reduire.lua`
  range les fenêtres dans un espace à part. `SUPER + H` réduit, et une fenêtre
  ressortie revient sur le bureau d'où elle venait.
- **Barre cachée, dock intelligent.** La barre du haut apparaît quand la souris
  touche le bord haut. Le dock est visible sur un bureau vide et se cache dès
  qu'une fenêtre s'ouvre. Aucun des deux ne réserve de place à l'écran.
- **Un menu des écrans comme Windows + P.** `SUPER + P` propose : écran du
  portable seulement, dupliquer, étendre, second écran seulement
  (`ecrans.lua`). Les quatre modes ont été testés. La config rallume aussi
  l'écran du portable si on débranche l'écran externe en mode « second écran
  seulement », mais ce cas n'a pas été testé avec un vrai débranchement.
- **Des dossiers dont la couleur suit le mode.** `outils/dossiers.py` fabrique
  deux petits thèmes d'icônes qui héritent de Papirus et ne recolorent que les
  dossiers. Rien n'est écrit dans `/usr/share`.
- **Des raccourcis qui se documentent seuls.** Chaque raccourci est déclaré
  avec sa description, et `SUPER + F1` affiche la liste fabriquée à partir de
  ces déclarations.
- **Des touches de bureaux indépendantes de la disposition.** Les bureaux 1 à
  10 sont liés à la position des touches (`code:10` à `code:19`) : ils marchent
  en AZERTY sans Maj.
- **Deux styles et un mode batterie.** `SUPER + F2` bascule entre plat (rebord
  3D) et verre (flou, ombres douces). `SUPER + F3` coupe les animations, le
  flou et l'ondulation. Les deux choix tiennent jusqu'à la fin de la session,
  même si la config est rechargée.
- **Hors ligne par défaut.** Noctalia tourne avec `offline_mode = true`, sans
  télémétrie, sans greffons et sans sources de greffons.
- **Une installation qu'on peut défaire.** Simulation, sauvegarde datée de
  tout ce qui est remplacé, liste de tout ce qui est créé, et un script de
  désinstallation.

## 3. Prérequis

| | |
|---|---|
| Hyprland | **0.57 ou plus récent**. La config est en Lua uniquement, et l'installeur refuse les versions plus anciennes. Testé avec la 0.57.2. |
| Distribution | **Fedora 44**. C'est la seule testée, et l'installeur ne tourne que sur Fedora (il utilise `dnf` et `rpm`). |
| Interface | Noctalia 5.4.1, depuis les dépôts de Fedora. |
| Session | Lancée depuis GDM sous le nom « Hyprland (uwsm-managed) ». GNOME reste installé et utilisable. |

Installe d'abord Hyprland (sur la machine de test, il vient de ce dépôt COPR) :

```bash
sudo dnf copr enable lionheartp/Hyprland
sudo dnf install hyprland hyprland-uwsm
```

L'installeur installe ensuite lui-même ces paquets, avec un seul
`sudo dnf install` :

```bash
sudo dnf install noctalia adw-gtk3-theme papirus-icon-theme qt6ct playerctl hyprpicker hyprlauncher flameshot
```

Supposés déjà présents : `python3`, `gsettings`, la police « Adwaita Sans », et
les trois applis par défaut de `preferences.lua` (kitty, nautilus, firefox),
que tu peux changer. Facultatifs : `python3-pillow` pour
`outils/avatar-rond.py`, la police « JetBrains Mono » et `tmux` pour les
exemples.

## 4. Installation

**Avant de commencer**, ouvre `config/hypr/lawliet/preferences.lua` et vérifie
la disposition du clavier (français AZERTY par défaut), les applis et les noms
des écrans.

1. Depuis ta session GNOME, regarde ce qui va se passer, puis installe :

   ```bash
   bash 1-installer-depuis-gnome.sh --dry-run
   bash 1-installer-depuis-gnome.sh
   ```

2. Déconnecte-toi. Sur l'écran de connexion, clique sur ton nom, puis sur la
   roue dentée, et choisis **Hyprland (uwsm-managed)**.

3. Dans Hyprland, ouvre un terminal (`SUPER + Entrée`) et lance la
   vérification :

   ```bash
   bash 2-configurer-dans-hyprland.sh
   ```

Pour essayer sans installer, depuis GNOME : `bash outils/essai-isole.sh`. Tout
est installé dans `~/.cache/lawliet-essai` et Hyprland s'ouvre dans une
fenêtre. Dans cet essai, la touche principale est Alt au lieu de Super.

### Ce que fait chaque script

`1-installer-depuis-gnome.sh` :

1. vérifie Fedora, Hyprland 0.57 ou plus récent, et la session uwsm ;
2. installe les paquets manquants (seul usage de `sudo`) ;
3. sauvegarde ce qu'il va remplacer dans
   `~/.config/lawliet-sauvegardes/<date>/`, y écrit `restaurer.sh`, et y écrit
   `crees.txt`, la liste des fichiers qu'il crée et qui n'existaient pas ;
4. remplace `~/.config/hypr`, copie la config Noctalia dans
   `~/.config/noctalia`, remet à zéro les deux `gtk.css` et fait pointer
   `qt6ct` vers les couleurs de Noctalia ;
5. copie les fonds d'écran dans `Fonds-ecran`, dans ton dossier Images,
   fabrique les deux thèmes d'icônes de dossiers, reprend tes favoris GNOME
   pour le dock, et neutralise le service utilisateur `dunst` s'il existe ;
6. valide le résultat avec `Hyprland --verify-config` et
   `noctalia config validate`.

Il n'écrit jamais dans `/etc` ni dans `/usr`. Tes configs kitty et tmux ne sont
pas touchées, sauf si tu ajoutes `--avec-kitty-tmux`, qui installe les exemples
du dossier `exemples/`. Autre option : `--sans-paquets` (tu installes les
paquets toi-même). On peut le relancer sans risque : le résultat est le même,
et chaque lancement ajoute une sauvegarde.

`2-configurer-dans-hyprland.sh` ne change presque rien. Il contrôle que chaque
pièce tourne (config, Noctalia, couleurs, notifications, portail, écrans),
applique les couleurs une première fois, et dit ce qui cloche s'il y a un
problème.

## 5. Désinstallation

```bash
bash 3-desinstaller.sh --dry-run
bash 3-desinstaller.sh
```

Le script rétablit la **plus ancienne** sauvegarde, c'est-à-dire l'état d'avant
la première installation : fichiers de config, thème GTK, thème d'icônes,
préférence clair ou sombre, et le service `dunst`. Il retire les thèmes
d'icônes de dossiers et tous les fichiers listés dans `crees.txt`. La config
Lawliet n'est pas détruite : elle est mise de côté dans
`~/.config/hypr.lawliet-retire-*` et `~/.config/noctalia.lawliet-retire-*`. Les
paquets ne sont pas retirés.

Pour revenir à une sauvegarde précise :
`bash ~/.config/lawliet-sauvegardes/<date>/restaurer.sh`.

## 6. Raccourcis principaux

`SUPER` est la touche Windows. La liste complète est dans
[RACCOURCIS.md](RACCOURCIS.md), et à l'écran avec `SUPER + F1`. La version
courte, avec les pièges à connaître : [ESSENTIEL.md](ESSENTIEL.md).

| Touches | Action |
|---|---|
| `SUPER` (seul) | Lanceur d'applications |
| `SUPER + Entrée` | Terminal |
| `SUPER + E` / `SUPER + B` | Fichiers / navigateur |
| `SUPER + Q` | Fermer la fenêtre |
| `SUPER + F` / `SUPER + MAJ + F` | Agrandir / plein écran |
| `SUPER + H` / `SUPER + MAJ + H` | Réduire ou ressortir / voir les fenêtres réduites |
| `SUPER + W` | Flottante ou en mosaïque |
| `SUPER + flèches` | Aller à la fenêtre voisine |
| `SUPER + MAJ + flèches` | Déplacer la fenêtre |
| `SUPER + CTRL + flèches` | Redimensionner |
| `SUPER + & é " ' (` … | Bureau 1 à 10 |
| `SUPER + MAJ +` la même touche | Envoyer la fenêtre sur ce bureau |
| `ALT + Tab` | Passer d'une fenêtre à l'autre |
| `SUPER + N` | Réglages rapides et notifications |
| `SUPER + V` | Historique du presse-papiers |
| `SUPER + P` | Menu des écrans : dupliquer, étendre, un seul écran |
| `SUPER + L` | Verrouiller |
| `Impr. écran` / `SUPER + MAJ + S` | Capture d'une zone |
| `SUPER + MAJ + T` / `SUPER + CTRL + T` | Jour ou nuit maintenant / retour à l'automatique |
| `SUPER + F2` / `SUPER + F3` | Style plat ou verre / mode batterie |
| `CTRL + ALT + Suppr` | Menu éteindre, redémarrer, déconnecter |

## 7. Personnalisation

- **Les réglages courants** : `~/.config/hypr/lawliet/preferences.lua`.
  Enregistre le fichier, Hyprland recharge tout seul.
- **Le fond d'écran** : mets deux images dans `Fonds-ecran`, dans ton dossier
  Images, nommées `quelquechose-jour.png` et `quelquechose-nuit.png` (la même
  extension pour les deux). Choisis-en une avec `SUPER + MAJ + W`. L'autre
  prend le relais à la bascule.
- **Les couleurs** : modifie `~/.config/noctalia/palettes/Lawliet.json`, puis
  contrôle les contrastes avec `python3 outils/contraste.py`. Pour les
  dossiers, relance `outils/dossiers.py` avec d'autres couleurs (`--help`
  donne les options).
- **Les heures de bascule** : `sunrise` et `sunset` dans la section
  `[location]` de `~/.config/noctalia/config.toml`.
- **Les raccourcis** : dans `raccourcis.lua`, ajoute une ligne comme
  `lier("SUPER + G", "Super + G", "Ouvrir GIMP", cmd("gimp"))`. Elle apparaît
  aussi dans l'aide `SUPER + F1`. Tes ajouts personnels peuvent aller dans
  `lawliet/perso.lua`, chargé en dernier s'il existe.
- **Les écrans** : dans `preferences.lua`, règle `ecran_portable` et
  `ecran_externe_nom` (noms donnés par `hyprctl monitors all`),
  `ecran_externe` (`"droite"`, `"gauche"`, `"dessus"`, `"miroir"`) et
  `frequence_externe` (`"preferred"` ou `"highrr"`). Pour un changement
  temporaire, utilise `SUPER + P`.
- **La barre et le dock** : `~/.config/noctalia/config.toml`, ou la fenêtre de
  réglages (`SUPER + I`). Ce qu'on change dans cette fenêtre est rangé dans
  `~/.local/state/noctalia/settings.toml` et passe avant `config.toml`.
- **kitty et tmux** : des exemples de config sont dans `exemples/`. Pour que
  ton kitty suive le jour et la nuit, ajoute `include themes/noctalia.conf` à
  la fin de `~/.config/kitty/kitty.conf`.

## 8. Dépannage

1. **Noctalia a son aspect d'origine et affiche un assistant « Welcome to
   Noctalia ».** Une seule erreur de syntaxe dans un fichier `.toml` fait
   ignorer toute la config. Lance `noctalia config validate` : il donne le
   fichier et la ligne.
2. **Pas de notifications, ou des notifications avec un autre style.** Un
   ancien programme de notifications a pris la place. Lance
   `systemctl --user mask dunst.service`, puis déconnecte-toi et reconnecte-toi.
3. **Les contours des fenêtres ne changent pas de couleur à la bascule.**
   Vérifie que `~/.config/hypr/lawliet/couleurs_auto.lua` existe. Relancer
   `bash 2-configurer-dans-hyprland.sh` le réécrit.
4. **Mauvaise disposition du clavier, ou écran externe ignoré ou instable.**
   Les deux se règlent dans `preferences.lua`. `hyprctl monitors all` donne les
   noms des écrans. Si l'image devient noire avec
   `frequence_externe = "highrr"`, reviens à `"preferred"`.
5. **Sur un portable avec lecteur d'empreintes, l'écran de verrouillage
   n'accepte le mot de passe qu'après environ 25 secondes.** Sur Fedora avec
   le profil « empreinte », le service PAM utilisé par l'écran de verrouillage
   (`login`) attend le lecteur avant de vérifier le mot de passe. Cette config
   règle déjà `[lockscreen] fingerprint = false`. Le reste du correctif est en
   dehors du projet et touche un fichier du système : sur la machine de test,
   `auth substack system-auth` a été remplacé par
   `auth substack password-auth` dans `/etc/pam.d/login`. Sauvegarde le fichier
   avant, et ne le fais que si tu connais PAM.

Si la config elle-même est cassée, Hyprland garde trois raccourcis de secours :
`SUPER + Q` ouvre un terminal, `SUPER + R` un lanceur, `SUPER + M` quitte.

## 9. Structure des fichiers

```
1-installer-depuis-gnome.sh     installation, depuis GNOME (accepte --dry-run)
2-configurer-dans-hyprland.sh   vérification, depuis Hyprland
3-desinstaller.sh               désinstallation, rétablit la sauvegarde
config/
  hypr/
    hyprland.lua                charge les modules ci-dessous, rien d'autre
    lawliet/
      preferences.lua           tes réglages
      palette.lua               couleurs des contours, lues dans couleurs_auto.lua
      entrees.lua               clavier, souris, pavé tactile, environnement
      ecrans.lua                disposition des écrans et menu SUPER + P
      apparence.lua             contours, rebord 3D, flou, styles plat et verre
      animations.lua            courbes et animations
      regles.lua                règles de fenêtres et de calques
      reduire.lua               réduire et ressortir
      raccourcis.lua            tous les raccourcis et l'aide SUPER + F1
      demarrage.lua             lance Noctalia, message de bienvenue
      perso.lua                 tes ajouts personnels, chargés en dernier
  noctalia/
    config.toml                 barre, dock, panneaux, thème, horaires
    palettes/Lawliet.json       la palette
    templates/                  modèle des couleurs pour Hyprland
    scripts/mode.sh             icônes et fond qui suivent le jour et la nuit
exemples/
  kitty/                        exemple de config kitty et son image de fond
  tmux/                         exemple de config tmux
fonds/                          fonds d'écran (une paire jour et nuit)
icones/                         icône de kitty utilisée par l'exemple kitty
outils/
  contraste.py                  contrôle des contrastes WCAG de la palette
  dossiers.py                   fabrique les thèmes d'icônes de dossiers
  avatar-rond.py                photo ronde pour l'écran de verrouillage
  essai-isole.sh                essayer dans une fenêtre, depuis GNOME
screenshots/
RACCOURCIS.md                   tous les raccourcis
ESSENTIEL.md                    le guide en deux minutes
```

## 10. Crédits et licence

- [Hyprland](https://hypr.land/), par l'équipe hyprwm : le gestionnaire de
  fenêtres.
- [Noctalia](https://docs.noctalia.dev/) : barre, dock, lanceur,
  notifications, verrouillage, fond d'écran, thème.
- [Thème d'icônes Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme)
  (GPL-3.0) : les icônes de dossiers sont recolorées sur ta machine à partir du
  paquet installé, et l'aperçu des dossiers ci-dessus montre des icônes qui en
  dérivent.
- [summer-day-and-night](https://github.com/MathisP75/summer-day-and-night),
  par MathisP75 : la config qui a inspiré le contour épais, le rebord 3D et
  l'idée du jour et de la nuit. Ses fonds d'écran ne sont pas fournis ici :
  prends-les dans ce dépôt si tu veux la paire assortie.
- adw-gtk3, qt6ct, kitty, tmux, Flameshot, hyprpicker, hyprlauncher.

Le code, les scripts et les fichiers de config sont sous **licence MIT**,
copyright 2026 Lawliet06 : voir [LICENSE](LICENSE). Garde cette mention dans
toute copie.

Les images de `fonds/`, `icones/` et `exemples/kitty/` montrent le personnage
L de Death Note. Elles sont fournies telles quelles, elles ne sont pas
couvertes par la licence MIT, et Death Note appartient à ses ayants droit.
