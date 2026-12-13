# Tous les raccourcis

`SUPER` = touche Windows. Cette liste s'affiche aussi à l'écran avec
**`SUPER + F1`** : elle est fabriquée à partir de
`config/hypr/lawliet/raccourcis.lua`, donc un raccourci ajouté y apparaît tout
seul.

Pour une version courte, avec les pièges à connaître : [ESSENTIEL.md](ESSENTIEL.md).

## Applications

| Touches | Action |
|---|---|
| `SUPER` (seul) | Lanceur d'applications |
| `SUPER + A`, `SUPER + Espace` | Lanceur d'applications |
| Souris dans le coin en haut à gauche | Lanceur d'applications |
| `SUPER + Entrée`, `CTRL + ALT + T` | Terminal |
| `SUPER + E` | Fichiers |
| `SUPER + B` | Navigateur web |
| `SUPER + R` | Lanceur de secours (hyprlauncher) |

## Panneaux

| Touches | Action |
|---|---|
| `SUPER + N` | Réglages rapides (Wi-Fi, son, Bluetooth) et notifications |
| `SUPER + V` | Historique du presse-papiers |
| `SUPER + ;` | Émojis |
| `SUPER + I` | Réglages du bureau |
| `SUPER + MAJ + W` | Choisir le fond d'écran |
| `SUPER + P` | Écrans : dupliquer, étendre, un seul écran |
| `SUPER + F1` | Afficher l'aide des raccourcis |
| Souris sur le bord haut de l'écran | Faire apparaître la barre |

## Session

| Touches | Action |
|---|---|
| `SUPER + L` | Verrouiller l'écran |
| `CTRL + ALT + Suppr`, `SUPER + Échap` | Menu éteindre, redémarrer, déconnecter |
| `CTRL + ALT + Retour arrière` | Quitter Hyprland (secours) |

## Fenêtres

| Touches | Action |
|---|---|
| `SUPER + Q`, `ALT + F4` | Fermer la fenêtre |
| `SUPER + F` | Agrandir ou restaurer (reste en grand quand on change de fenêtre) |
| `SUPER + MAJ + F` | Plein écran |
| `SUPER + H` | Réduire la fenêtre, ou la ressortir si elle est réduite |
| `SUPER + MAJ + H` | Voir les fenêtres réduites |
| `SUPER + W` | Fenêtre flottante ou en mosaïque |
| `SUPER + J` | Partage gauche/droite ou haut/bas |
| `SUPER + =` | Remettre la fenêtre en 50/50 avec sa voisine |
| `ALT + Tab`, `SUPER + Tab` | Passer d'une fenêtre à l'autre |
| `SUPER + flèches` | Donner le clavier à la fenêtre voisine |
| `SUPER + MAJ + flèches` | Déplacer la fenêtre |
| `SUPER + CTRL + flèches` | Redimensionner la fenêtre |
| `SUPER + clic gauche` (glisser) | Déplacer la fenêtre à la souris |
| `SUPER + clic droit` (glisser) | Redimensionner la fenêtre à la souris |

Le bouton « réduire » des barres de titre ne marche pas sous Hyprland 0.57 :
utilise `SUPER + H`.

## Bureaux

| Touches | Action |
|---|---|
| `SUPER + & é " ' ( - è _ ç à` | Aller au bureau 1 à 10 (la rangée de chiffres, sans Maj) |
| `SUPER + MAJ +` la même touche | Envoyer la fenêtre sur ce bureau |
| `SUPER + Page suivante / précédente` | Bureau suivant / précédent |
| `CTRL + ALT + → / ←` | Bureau suivant / précédent |
| `SUPER + MAJ + Page suivante / précédente` | Emmener la fenêtre sur le bureau suivant / précédent |
| `SUPER + molette` | Faire défiler les bureaux |
| 3 doigts à l'horizontale | Changer de bureau (pavé tactile) |

Les touches de bureaux sont liées à leur position sur le clavier : elles
marchent quelle que soit la disposition (AZERTY, QWERTY…). Un bureau est créé
quand on y va, et un bureau vide disparaît quand on le quitte.

## Captures d'écran

| Touches | Action |
|---|---|
| `Impr. écran` | Capturer une zone |
| `MAJ + Impr. écran` | Capturer tout l'écran |
| `ALT + Impr. écran` | Capturer la fenêtre |
| `SUPER + Impr. écran` | Capturer puis annoter |
| `SUPER + MAJ + S` | Capturer une zone (claviers sans touche Impr.) |
| `SUPER + S` | Capturer avec Flameshot (zone, flèches, texte) |
| `SUPER + MAJ + C` | Pipette : copier la couleur d'un pixel |

## Apparence

| Touches | Action |
|---|---|
| `SUPER + MAJ + T` | Basculer jour / nuit maintenant |
| `SUPER + CTRL + T` | Revenir au jour / nuit automatique |
| `SUPER + F2` | Changer de style : plat ou verre |
| `SUPER + F3` | Mode économie : couper animations, flou et ondulation |

## Touches du portable

Volume, micro, luminosité, lecture / pause / suivant / précédent : elles
marchent aussi quand l'écran est verrouillé.

## Si la config est cassée

Hyprland garde trois raccourcis de secours : `SUPER + Q` ouvre un terminal,
`SUPER + R` un lanceur, `SUPER + M` quitte Hyprland.
