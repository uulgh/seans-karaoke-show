#!/bin/bash
# Haalt Sean's Karaoke Show weer weg van een Mac. Dubbelklik op dit bestand.
# Je gewone Firefox blijft zoals hij is.

cd "$(dirname "$0")" || exit 1
bash ./unix/verwijder.sh "$@"
echo
read -r -p "Druk op Enter om dit venster te sluiten. " _
