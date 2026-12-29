#!/bin/bash
# portraits.sh : photographie les visages des dialogues
. "$(dirname "$0")/env.sh"; timeout 50 "$G" --path . --xr-mode off --audio-driver Dummy --windowed --resolution 400x300 res://tools/portraits.tscn 2>&1 | grep "PHOTO\|ERROR"; "$G" --headless --path . -s res://tools/masque.gd | grep MASQUE; "$G" --headless --path . --import 2>&1 | grep -i " error"; true
