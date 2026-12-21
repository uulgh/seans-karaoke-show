#!/usr/bin/env bash
# Haalt Sean's Karaoke Show weer weg van macOS of Linux:
#   - de snelkoppelingen (en op macOS de kleine app)
#   - als je dat wilt: het Firefox-profiel, met de wachtrij en de instellingen
#
# Je gewone Firefox blijft zoals hij is.
# Start dit script via verwijder-macos.command of verwijder-linux.sh.

set -u

HIER="$(cd "$(dirname "$0")" && pwd)"

# shellcheck source=gedeeld.sh
. "$HIER/gedeeld.sh"

lees_opties "$@"
bepaal_systeem

kop "Sean's Karaoke Show - verwijderen"
echo

# Waar het profiel staat hangt af van hoe Firefox is geïnstalleerd. Lukt het
# zoeken niet, dan kijken we op alle bekende plekken.
if zoek_firefox; then
  bepaal_plekken
  profielen="$PROFIELMAP"
else
  PROFIELBASIS="$HOME/.mozilla/firefox"
  bepaal_plekken
  profielen="$PROFIELMAP
$HOME/Library/Application Support/Firefox/Profiles/$MAPNAAM
$HOME/snap/firefox/common/.mozilla/firefox/$MAPNAAM
$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox/$MAPNAAM"
fi

if [ "$SYSTEEM" = "macos" ]; then
  if [ -d "$PROGRAMMAMAP/$NAAM.app" ]; then
    rm -rf "$PROGRAMMAMAP/$NAAM.app"
    goed "De app is weggehaald"
  fi
  if [ -L "$BUREAUBLAD/$NAAM" ]; then
    rm -f "$BUREAUBLAD/$NAAM"
    goed "De snelkoppeling op het bureaublad is weggehaald"
  fi
else
  for bestand in "$PROGRAMMAMAP/applications/seans-karaoke-show.desktop" \
    "$BUREAUBLAD/seans-karaoke-show.desktop" \
    "$PROGRAMMAMAP/icons/hicolor/512x512/apps/seans-karaoke-show.png"; do
    if [ -f "$bestand" ]; then
      rm -f "$bestand"
      goed "Weggehaald: $bestand"
    fi
  done
  update-desktop-database "$PROGRAMMAMAP/applications" >/dev/null 2>&1 || true
fi

gevonden=0
while IFS= read -r map; do
  [ -n "$map" ] && [ -d "$map" ] || continue
  gevonden=1
  PROFIELMAP="$map"
  echo
  echo "   Het Firefox-profiel van de karaokeshow staat nog in:"
  echo "   $map"
  echo "   Daarin staan de wachtrij, de instellingen en je logo. Weghalen kan niet ongedaan worden gemaakt."
  if [ "$PROFIEL_OOK" = 1 ]; then
    antwoord="JA"
  else
    read -r -p "   Typ JA om het profiel ook weg te halen, of druk op Enter om het te bewaren: " antwoord < /dev/tty
  fi
  if [ "$antwoord" != "JA" ]; then
    goed "Het profiel blijft bewaard. Installeer je later opnieuw, dan staat alles er nog."
  elif profiel_open; then
    let_op "De karaoke-Firefox is nog open. Sluit dat venster en draai dit script opnieuw."
  else
    rm -rf "$map"
    goed "Het profiel is weggehaald."
  fi
done <<EINDE
$profielen
EINDE

[ "$gevonden" = 1 ] || goed "Er is geen karaokeprofiel (meer)."

printf '\n  %sKlaar. Je gewone Firefox is niet veranderd.%s\n\n' "$KLEUR_GROEN" "$KLEUR_UIT"
