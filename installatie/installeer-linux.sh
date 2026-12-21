#!/usr/bin/env bash
# Installeert Sean's Karaoke Show op Linux.
# Open een terminal in deze map en typ:  bash installeer-linux.sh
# Het eigenlijke werk doet unix/installeer.sh.

bash "$(cd "$(dirname "$0")" && pwd)/unix/installeer.sh" "$@"
uitkomst=$?

# Het venster open houden, zodat je kunt lezen wat er is gebeurd. Dat is
# vooral nodig als je dit script met een dubbelklik hebt gestart.
if [ -t 0 ]; then
  echo
  read -r -p "Druk op Enter om dit venster te sluiten. " _
fi
exit "$uitkomst"
