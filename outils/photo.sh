#!/bin/bash
# photo.sh scene... : captures/scene.jpg. RENDU=mobile FINESSE=0 pour voir ce que montre un Quest 2
. "$(dirname "$0")/env.sh"; l="$J/photo_$1.log"; timeout ${LIMITE:-80} "$G" --rendering-method ${RENDU:-forward_plus} --path . --xr-mode off --audio-driver Dummy --fixed-fps 60 --windowed --resolution 1600x900 --position 40,40 --quit-after ${IMAGES:-5000} res://tools/photo.tscn -- "$@" > "$l" 2>&1
grep -E -A3 "SCRIPT ERROR|SHADER ERROR|^ERROR|PHOTO" "$l" | awk '!v[$0]++' | cut -c1-220 | head -40
