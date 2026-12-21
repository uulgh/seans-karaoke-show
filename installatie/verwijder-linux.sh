#!/usr/bin/env bash
# Haalt Sean's Karaoke Show weer weg van Linux.
# Open een terminal in deze map en typ:  bash verwijder-linux.sh
# Je gewone Firefox blijft zoals hij is.

bash "$(cd "$(dirname "$0")" && pwd)/unix/verwijder.sh" "$@"
uitkomst=$?

# Het venster open houden, zodat je kunt lezen wat er is gebeurd.
if [ -t 0 ]; then
  echo
  read -r -p "Druk op Enter om dit venster te sluiten. " _
fi
exit "$uitkomst"
