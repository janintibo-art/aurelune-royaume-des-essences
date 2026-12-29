#!/bin/bash
# exporter.sh : fabrique livraison/Aurelune.exe (ecran et casque) et LICENCES.txt. Sous Windows, lance aussi le .exe pour le verifier (code 1 si une etape rate)
. "$(dirname "$0")/env.sh"; V=$(sed -n 's/^config\/version="\([0-9.]*\)".*/\1/p' project.godot); l="$J/export.log"; E="$R/livraison/Aurelune.exe"; mkdir -p "$R/livraison"; [ -n "$V" ] || { echo "ECHEC : config/version absente de project.godot"; exit 1; }
sed -i -E "s/^application\/(file|product)_version=.*/application\/\1_version=\"$V.0\"/" export_presets.cfg; rm -f "$E"
timeout 60 "$G" --headless --xr-mode off --path . --quit-after 300 -s res://tools/licences.gd > "$J/licences.log" 2>&1; grep -q "^LICENCES" "$J/licences.log" || { echo "ECHEC des licences"; tail "$J/licences.log"; exit 1; }
timeout ${LIMITE:-110} "$G" --headless --path . --export-release PC "$(cygpath -m "$E" 2>/dev/null || echo "$E")" > "$l" 2>&1; c=$?; grep -E "ERROR|WARN" "$l" | sort | uniq -c | head -5
[ $c = 0 ] && [ "$(stat -c %s "$E" 2>/dev/null || echo 0)" -gt 90000000 ] || { echo "ECHEC de l'export, code $c"; tail -15 "$l"; exit 1; }; echo "VERSION $V"; ls -la "$E"
command -v cygpath > /dev/null || exit 0   # sous Linux on ne peut pas lancer le .exe
T=$(cygpath -m "$J"); rm -f "$J"/exe_*.jpg "$J"/exe_*.log; rate=0
for m in "off" "on"; do timeout 40 "$E" --xr-mode $m --audio-driver Dummy --windowed --resolution 1280x720 --log-file "$T/exe_$m.log" -- controle "$T" > /dev/null 2>&1; c=$?; grep -E "CONTROLE|SCRIPT ERROR|SHADER ERROR" "$J/exe_$m.log"; [ $c = 0 ] && grep -q "^CONTROLE BON" "$J/exe_$m.log" && ! grep -qE "SCRIPT ERROR|SHADER ERROR" "$J/exe_$m.log" || { echo "ECHEC du lancement $m, code $c"; rate=1; }; done; exit $rate
