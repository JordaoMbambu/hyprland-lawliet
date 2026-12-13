#!/usr/bin/env python3
"""Mesure les contrastes (WCAG 2.x) de la palette Lawliet.

Usage : python3 contraste.py [chemin/vers/Lawliet.json]

Seuils : texte courant >= 4.5, gros texte et éléments d'interface >= 3.0.
Le script sort avec le code 1 si une paire obligatoire est sous son seuil.
"""
import json
import sys
from pathlib import Path


def luminance(hexa: str) -> float:
    hexa = hexa.lstrip("#")
    canaux = [int(hexa[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in canaux]
    return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]


def contraste(a: str, b: str) -> float:
    la, lb = sorted((luminance(a), luminance(b)), reverse=True)
    return (la + 0.05) / (lb + 0.05)


# (texte, fond, seuil, libellé)
PAIRES = [
    ("mOnSurface", "mSurface", 4.5, "texte sur fond"),
    ("mOnSurface", "mSurfaceVariant", 4.5, "texte sur carte"),
    ("mOnSurfaceVariant", "mSurface", 4.5, "texte secondaire sur fond"),
    ("mOnSurfaceVariant", "mSurfaceVariant", 3.0, "texte secondaire sur carte"),
    ("mOnPrimary", "mPrimary", 4.5, "texte sur accent principal"),
    ("mOnSecondary", "mSecondary", 4.5, "texte sur accent secondaire"),
    ("mOnTertiary", "mTertiary", 4.5, "texte sur accent tertiaire"),
    ("mOnError", "mError", 4.5, "texte sur erreur"),
    ("mOnHover", "mHover", 4.5, "texte sur survol"),
    ("mPrimary", "mSurface", 3.0, "accent principal sur fond"),
    ("mSecondary", "mSurface", 3.0, "accent secondaire sur fond"),
    ("mTertiary", "mSurface", 3.0, "accent tertiaire sur fond"),
    ("mError", "mSurface", 3.0, "erreur sur fond"),
]


def main() -> int:
    defaut = Path(__file__).resolve().parent.parent / "config/noctalia/palettes/Lawliet.json"
    chemin = Path(sys.argv[1]) if len(sys.argv) > 1 else defaut
    palette = json.loads(chemin.read_text(encoding="utf-8"))
    echecs = 0
    for mode, nom in (("light", "JOUR"), ("dark", "NUIT")):
        p = palette[mode]
        print(f"\n== {nom} ==")
        for texte, fond, seuil, libelle in PAIRES:
            r = contraste(p[texte], p[fond])
            ok = r >= seuil
            echecs += not ok
            print(f"  {'ok ' if ok else 'BAS'} {r:5.2f} (min {seuil})  {libelle:32s} {p[texte]} / {p[fond]}")
        t = p["terminal"]
        print("  -- terminal : couleurs ANSI sur le fond (min 3.0 ; 4.5 pour le texte) --")
        r = contraste(t["foreground"], t["background"])
        ok = r >= 4.5
        echecs += not ok
        print(f"  {'ok ' if ok else 'BAS'} {r:5.2f} (min 4.5)  texte du terminal")
        for groupe in ("normal", "bright"):
            for couleur, val in t[groupe].items():
                # le « noir » en mode nuit (et son équivalent) sert de fond, pas de texte
                if couleur == "black" and groupe == "normal" and mode == "dark":
                    continue
                r = contraste(val, t["background"])
                ok = r >= 3.0
                echecs += not ok
                print(f"  {'ok ' if ok else 'BAS'} {r:5.2f} (min 3.0)  {groupe:6s} {couleur:8s} {val}")
    print(f"\n{'Tout est au-dessus des seuils.' if not echecs else str(echecs) + ' paire(s) sous le seuil.'}")
    return 1 if echecs else 0


if __name__ == "__main__":
    sys.exit(main())
