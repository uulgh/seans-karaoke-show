#!/bin/bash
# Installeert Sean's Karaoke Show op een Mac. Dubbelklik op dit bestand.
# Het eigenlijke werk doet unix/installeer.sh.

cd "$(dirname "$0")" || exit 1
bash ./unix/installeer.sh "$@"
echo
read -r -p "Druk op Enter om dit venster te sluiten. " _
