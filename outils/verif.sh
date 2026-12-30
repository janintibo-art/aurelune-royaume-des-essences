#!/bin/bash
# importe, puis relit chaque script seul : montre les erreurs (code 1)
. "$(dirname "$0")/env.sh"; rate=0; timeout ${LIMITE:-90} "$G" --headless --path . --import > "$J/import.log" 2>&1 || { echo "code d'import $?"; rate=1; }
if grep -qE "SCRIPT ERROR|SHADER ERROR|Parse Error" "$J/import.log"; then rate=1; fi
v() { timeout ${UNITE:-40} "$G" --headless --path . --check-only -s "res://$1" 2>&1 | grep -E -A1 "Parse Error|Compile Error" | grep -v "^--" | paste - - | grep "$(basename $1)" | grep -vE "not found: (Sons|Etat)|depended scripts" | cut -c1-260 | sort -u; c=${PIPESTATUS[0]}; if [ $c = 124 ] || [ $c -gt 125 ]; then echo "NON VERIFIE (code $c) : $1"; fi; }; export -f v; export G
r=$(find scripts tools -name '*.gd' | xargs -P 8 -I{} bash -c 'v {}'); [ -n "$r" ] && { echo "$r" | head -${1:-30}; rate=1; }
[ $rate = 1 ] && grep -E -A1 "SCRIPT ERROR|SHADER ERROR" "$J/import.log" | head -8
m=$(for f in $(find scripts tools -name '*.gd'); do awk '{ match($0, /^\t*/); n = RLENGTH; s = substr($0, n + 1) } s ~ /^(else:|elif )/ && av[n] ~ /(^|; ?)(if|elif) .*[:;] ?(if|for|while) .*:/ { print "SINON MAL PLACE : " FILENAME ":" NR } s != "" { av[n] = s }' $f; done); [ -n "$m" ] && { echo "$m"; rate=1; }
for s in $(grep -rohE 'Sons\.jouer\([^,)]*' scripts | grep -oE '"[a-z_0-9]+"' | tr -d '"' | grep -vE "gros|souchard" | sort -u) epee1 epee2; do [ -f sons/$s.wav ] || { echo "SON ABSENT : $s"; rate=1; }; done
for s in $( (grep -rohE 'Sons\.musique\("[a-z_]+' scripts | grep -oE '[a-z_]+$'; grep -hE -A3 '^func (air|_air|_lutte)\(' scripts/*.gd | grep -E 'return' | sed 's/Etat.fait("[a-z_]*")//g; s/Regions[^)]*)//g' | grep -oE '"[a-z_]+"' | tr -d '"') | sort -u); do [ -f sons/m_$s.ogg ] || { echo "MUSIQUE ABSENTE : $s"; rate=1; }; done
exit $rate
