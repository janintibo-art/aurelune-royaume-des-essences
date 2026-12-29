#!/bin/bash
# blender.sh persos|decor [noms] : refabrique les modeles
cd "$(dirname "$0")/.."; s=$1; shift
timeout 110 "/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b --factory-startup -P source_3d/$s.py -- jeu/modeles "$@" 2>&1 | grep -E "MODELE|Error|error|line [0-9]|Traceback" | head -60
