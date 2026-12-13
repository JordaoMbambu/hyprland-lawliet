#!/usr/bin/env python3
"""Crée un thème d'icônes qui reprend Papirus avec des dossiers recolorés.

Le thème est un « enfant » de Papirus : il ne contient que les icônes de
dossiers (dossier, Documents, Téléchargements, dossier personnel…), recolorées,
et hérite de Papirus pour tout le reste. Rien n'est modifié dans /usr/share.

--appli NOM=FICHIER (répétable) ajoute une icône d'application sous ce nom.
Ce qui cherche l'icône par son nom (notifications, Alt+Tab) la trouve alors,
et pas seulement ce qui passe par le lanceur .desktop (le dock).

Usage :
    python3 dossiers.py --nom Lawliet-Nuit --herite Papirus-Dark \\
        --face DDBD8E --dos B39468 --symbole 4A3A28 [--papier F4F0DF] \\
        [--appli kitty=icones/kitty-lawliet.png] --sortie ~/.local/share/icons

Les dossiers de Papirus utilisent cinq couleurs, toujours les mêmes :
face #5294e2, dos et onglet #4877b1, symbole #1d344f, papier #e4e4e4, reflet #ffffff.
On part de la variante bleue et on remplace les trois premières (et le papier
si demandé).
"""
import argparse
import re
import shutil
import subprocess
import sys
from pathlib import Path

PAPIRUS = Path("/usr/share/icons/Papirus")
TAILLES = ["16x16", "22x22", "24x24", "32x32", "48x48", "64x64"]
BLEU = {"face": "#5294e2", "dos": "#4877b1", "symbole": "#1d344f", "papier": "#e4e4e4"}

# folder-blue.svg        -> folder.svg
# folder-blue-music.svg  -> folder-music.svg
# user-blue-home.svg     -> user-home.svg
MOTIF = re.compile(r"^(folder|user)-blue(-.+)?\.svg$")


def couleur(valeur: str) -> str:
    v = valeur.strip().lstrip("#").lower()
    if not re.fullmatch(r"[0-9a-f]{6}", v):
        raise argparse.ArgumentTypeError(f"couleur invalide : {valeur} (attendu : RRGGBB)")
    return "#" + v


def appli(valeur: str) -> tuple:
    nom, _, fichier = valeur.partition("=")
    chemin = Path(fichier).expanduser()
    if not nom or not chemin.is_file() or chemin.suffix.lower() not in (".png", ".svg"):
        raise argparse.ArgumentTypeError(f"attendu NOM=FICHIER.png ou .svg existant : {valeur}")
    return nom, chemin


def recolorer(svg: str, couleurs: dict) -> str:
    for role, origine in BLEU.items():
        cible = couleurs.get(role)
        if cible:
            svg = re.sub(re.escape(origine), cible, svg, flags=re.IGNORECASE)
    return svg


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--nom", required=True, help="nom du thème créé, ex. Lawliet-Nuit")
    p.add_argument("--herite", required=True, help="thème parent, ex. Papirus-Dark")
    p.add_argument("--face", required=True, type=couleur)
    p.add_argument("--dos", required=True, type=couleur)
    p.add_argument("--symbole", required=True, type=couleur)
    p.add_argument("--papier", type=couleur, default=None)
    p.add_argument("--appli", type=appli, action="append", default=[], metavar="NOM=FICHIER",
                   help="icône d'application à ajouter, ex. kitty=icones/kitty-lawliet.png")
    p.add_argument("--sortie", required=True, type=Path, help="dossier des thèmes, ex. ~/.local/share/icons")
    a = p.parse_args()

    if not PAPIRUS.is_dir():
        print(f"Papirus introuvable dans {PAPIRUS} (paquet papirus-icon-theme).", file=sys.stderr)
        return 1

    couleurs = {"face": a.face, "dos": a.dos, "symbole": a.symbole, "papier": a.papier}
    theme = a.sortie.expanduser() / a.nom
    if theme.exists():
        shutil.rmtree(theme)

    dossiers, total = [], 0
    for taille in TAILLES:
        source = PAPIRUS / taille / "places"
        if not source.is_dir():
            continue
        cible = theme / taille / "places"
        n = 0
        for f in sorted(source.iterdir()):
            m = MOTIF.match(f.name)
            if not m:
                continue
            generique = f"{m.group(1)}{m.group(2) or ''}.svg"
            try:
                contenu = f.resolve(strict=True).read_text(encoding="utf-8")
            except (OSError, UnicodeDecodeError):
                continue
            cible.mkdir(parents=True, exist_ok=True)
            (cible / generique).write_text(recolorer(contenu, couleurs), encoding="utf-8")
            n += 1
        if n:
            dossiers.append(taille)
            total += n
            # Écrans haute densité : mêmes fichiers (ce sont des SVG)
            (theme / f"{taille}@2x").symlink_to(taille)

    if not total:
        print("Aucune icône de dossier bleue trouvée dans Papirus.", file=sys.stderr)
        return 1

    # Icônes d'applications : un seul fichier, déclaré « Scalable » pour servir
    # à toutes les tailles
    APPS = "256x256/apps"
    for nom, chemin in a.appli:
        (theme / APPS).mkdir(parents=True, exist_ok=True)
        shutil.copyfile(chemin, theme / APPS / (nom + chemin.suffix.lower()))

    entrees = []
    for t in dossiers:
        cote = t.split("x")[0]
        entrees.append((f"{t}/places", cote, None))
        entrees.append((f"{t}@2x/places", cote, 2))
    lignes = [
        "[Icon Theme]",
        f"Name={a.nom}",
        f"Comment=Papirus, dossiers aux couleurs Lawliet (généré par dossiers.py)",
        f"Inherits={a.herite},Papirus,hicolor",
        "Example=folder",
        "",
        "Directories=" + ",".join([d for d, _, _ in entrees] + ([APPS] if a.appli else [])),
        "",
    ]
    for d, cote, echelle in entrees:
        lignes += [f"[{d}]", "Context=Places", f"Size={cote}"]
        if echelle:
            lignes.append(f"Scale={echelle}")
        lignes += ["Type=Fixed", ""]
    if a.appli:
        lignes += [f"[{APPS}]", "Context=Applications", "Size=256", "MinSize=16", "MaxSize=512", "Type=Scalable", ""]
    (theme / "index.theme").write_text("\n".join(lignes), encoding="utf-8")

    # Cache d'icônes : accélère l'ouverture des applis GTK (facultatif)
    for outil in ("gtk-update-icon-cache", "gtk4-update-icon-cache"):
        if shutil.which(outil):
            subprocess.run([outil, "-q", "-f", "-t", str(theme)], check=False)
            break

    print(f"{a.nom} : {total} icônes de dossiers, {len(a.appli)} d'applications, dans {theme}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
