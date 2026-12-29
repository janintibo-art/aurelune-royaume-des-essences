#!/bin/bash
# visages.sh : refait Haru, Nilwen et leurs dessins, puis deux images de controle
cd "$(dirname "$0")/.."; "/c/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" outils/images.py jeu/images & bash outils/blender.sh persos haru nilwen & wait
. outils/env.sh; timeout 100 "$G" --headless --path . --import 2>&1 | grep -i "error" | head; cd "$R"
TAILLE=1400x800 bash outils/vitrine.sh vis1 haru nilwen dist=1.9 haut=1.28 & TAILLE=1400x800 bash outils/vitrine.sh vis2 haru:parle:0:2 nilwen:parle:0:3 dist=1.9 haut=1.28 tourne=-40 & wait
