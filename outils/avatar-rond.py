#!/usr/bin/env python3
"""Fabrique la photo ronde de l'écran de verrouillage.

Noctalia ne sait pas arrondir une image : on découpe donc la photo de profil
en rond (coins transparents) et on l'entoure d'un anneau doré Lawliet, cerné
d'un fin trait bleu nuit pour rester lisible sur un fond clair comme sombre.

Usage : avatar-rond.py [SOURCE] [DESTINATION]
  SOURCE      par défaut la photo de profil GNOME de l'utilisateur
  DESTINATION par défaut ~/.config/noctalia/avatar-rond.png
"""
import getpass
import pathlib
import sys

try:
    from PIL import Image, ImageDraw
except ImportError:
    sys.exit("Il manque la bibliothèque d'images Pillow : sudo dnf install python3-pillow")

TAILLE = 512
ANNEAU = 16          # épaisseur de l'anneau doré
CERNE = 4            # trait bleu nuit autour de l'anneau
OR = "#DDBD8E"       # mPrimary de la palette nuit
NUIT = "#1B252F"     # mSurface de la palette nuit

source = sys.argv[1] if len(sys.argv) > 1 else f"/var/lib/AccountsService/icons/{getpass.getuser()}"
dest = pathlib.Path(sys.argv[2] if len(sys.argv) > 2 else pathlib.Path.home() / ".config/noctalia/avatar-rond.png")

# On dessine 4 fois plus grand puis on réduit : les bords du rond sont lisses.
G = TAILLE * 4
try:
    photo = Image.open(source).convert("RGBA")
except OSError:
    sys.exit(f"Photo introuvable ou illisible : {source}\n"
             "Donne le chemin d'une image : avatar-rond.py ~/Images/ma-photo.png")
cote = min(photo.size)
photo = photo.crop(((photo.width - cote) // 2, (photo.height - cote) // 2,
                    (photo.width + cote) // 2, (photo.height + cote) // 2))

marge = (CERNE + ANNEAU) * 4
interieur = G - 2 * marge
photo = photo.resize((interieur, interieur), Image.LANCZOS)

masque = Image.new("L", (interieur, interieur), 0)
ImageDraw.Draw(masque).ellipse((0, 0, interieur - 1, interieur - 1), fill=255)

image = Image.new("RGBA", (G, G), (0, 0, 0, 0))
dessin = ImageDraw.Draw(image)
dessin.ellipse((0, 0, G - 1, G - 1), fill=NUIT)
dessin.ellipse((CERNE * 4, CERNE * 4, G - 1 - CERNE * 4, G - 1 - CERNE * 4), fill=OR)
image.paste(photo, (marge, marge), masque)

dest.parent.mkdir(parents=True, exist_ok=True)
image.resize((TAILLE, TAILLE), Image.LANCZOS).save(dest)
print(dest)
