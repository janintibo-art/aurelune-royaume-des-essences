# a lire par les autres scripts : moteur et dossiers
R="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; O="${OUTILS:-/d/aurelune_outils}"; G="${GODOT:-$O/godot/Godot_v4.8-stable_win64_console.exe}"; J="$R/outils/journaux"; mkdir -p "$J"; cd "$R/jeu"
