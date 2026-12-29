#!/bin/bash
# simul_vr.sh [muet] [foret] : joue avec un casque simule (code 1 si un controle rate). « muet » : sans fenetre ni photo. « foret » : cinematique et chapitre 2
. "$(dirname "$0")/env.sh"; F="--windowed --resolution 1200x1200 --position 40,40"; [[ " $* " = *" muet "* ]] && F="--headless"; l="$J/vr$(echo "$*" | tr -d ' ').log"
"$G" --headless --path . --check-only --script tools/simul_vr.gd 2>&1 | grep -A1 "Parse Error" | grep -v "Etat\|Sons" | grep -A1 "Parse Error" && exit 1
timeout ${LIMITE:-120} "$G" --path . --xr-mode off --audio-driver Dummy --rendering-method ${RENDU:-forward_plus} --fixed-fps 90 $F res://tools/simul_vr.tscn -- faux_casque $* > "$l" 2>&1
grep -E -A3 "^ok  |ECHEC|   |SCRIPT|SHADER|==|TOUT BON|^ERROR" "$l" | grep -v "leaked\|in use\|cleanup\|io/resource" | awk '!v[$0]++' | cut -c1-200 | head -60
grep -q "^TOUT BON" "$l" && ! grep -qE "SCRIPT ERROR|SHADER ERROR" "$l"
