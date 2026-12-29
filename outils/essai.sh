#!/bin/bash
# essai.sh [nom...] : parties jouees par un robot, sans image (code 1 si une partie rate). « tout » : toutes. ENSEMBLE=4 : quatre a la fois. IPS=60 : comme un ecran ordinaire
. "$(dirname "$0")/env.sh"; L=("$@"); [ ${#L[@]} = 0 ] && L=(histoire temple accidents triche); [ "$1" = tout ] && L=($(grep -oE '^func e_[a-z]+' tools/essai.gd | sed 's/.*e_//'))
"$G" --headless --path . --check-only --script tools/essai.gd 2>&1 | grep -A1 "Parse Error" | grep -v "Etat\|Sons" | grep -A1 "Parse Error" && exit 1
joue() { n=$1; l="$J/essai_$n$GRAINE.log"; s="$J/res_$n$GRAINE.txt"; timeout ${LIMITE:-110} "$G" --headless --path . --xr-mode off --audio-driver Dummy --fixed-fps ${IPS:-90} res://tools/essai.tscn -- $n > "$l" 2>&1; c=$?
	{ echo "== $n (sortie $c)"; grep -E -A4 "SCRIPT ERROR|^ERROR|FAUTE|BILAN|  ok|   " "$l" | grep -v "leaked\|still in use\|cleanup\|core/io/resource" | awk '!v[$0]++' | cut -c1-200 | head -${LIGNES:-60}; } > "$s"
	if [ $c != 0 ] || ! grep -qE "^BILAN $n bons [1-9][0-9]* fautes 0 " "$l" || grep -qE "SCRIPT ERROR|SHADER ERROR" "$l"; then echo "PARTIE RATEE : $n" >> "$s"; fi; }
export -f joue; export G J; rm -f $(printf "$J/res_%s$GRAINE.txt " "${L[@]}"); printf '%s\n' "${L[@]}" | xargs -P ${ENSEMBLE:-12} -I{} bash -c 'joue {}'
rate=0; for n in "${L[@]}"; do cat "$J/res_$n$GRAINE.txt" || rate=1; grep -q "PARTIE RATEE" "$J/res_$n$GRAINE.txt" && rate=1; done; [ $rate = 0 ] && echo "${#L[@]} PARTIES REUSSIES"; exit $rate
