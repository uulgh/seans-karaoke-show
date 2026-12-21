#!/usr/bin/env bash
# Installeert Sean's Karaoke Show op macOS of Linux:
#   - een eigen Firefox-profiel (los van je gewone Firefox)
#   - de juiste instellingen in dat profiel (automatisch afspelen met geluid,
#     YouTube als startpagina)
#   - de extensie Sean's Karaoke Show en de reclameblokker uBlock Origin
#   - een snelkoppeling: op macOS een app in "Apps" en op het bureaublad,
#     op Linux in het menu met programma's en op het bureaublad
#
# Start dit script via installeer-macos.command of installeer-linux.sh.
# Je mag het vaker draaien: het werkt dan alles bij.

set -u

HIER="$(cd "$(dirname "$0")" && pwd)"   # .../installatie/unix
INSTALLATIEMAP="$(dirname "$HIER")"     # .../installatie

# shellcheck source=gedeeld.sh
. "$HIER/gedeeld.sh"

lees_opties "$@"
bepaal_systeem

kop "Sean's Karaoke Show - installeren"
[ -n "$PROEF" ] && let_op "Proefinstallatie in $PROEF (als $SYSTEEM)"

# --- 1. Firefox ----------------------------------------------------------------

stap "Firefox zoeken"
if ! zoek_firefox; then
  fout "Firefox is niet gevonden. Installeer Firefox via https://www.mozilla.org/nl/firefox/ en start dit script daarna opnieuw."
fi
case "$FIREFOX_SOORT" in
  macos) goed "Gevonden: $FIREFOX_APP (versie ${FIREFOX_VERSIE:-onbekend})" ;;
  snap) goed "Gevonden: Firefox als Snap-pakket (versie ${FIREFOX_VERSIE:-onbekend})" ;;
  flatpak) goed "Gevonden: Firefox als Flatpak (versie ${FIREFOX_VERSIE:-onbekend})" ;;
  *) goed "Gevonden: $FIREFOX_BIN (versie ${FIREFOX_VERSIE:-onbekend})" ;;
esac
hoofdversie="${FIREFOX_VERSIE%%.*}"
hoofdversie="${hoofdversie%%[!0-9]*}"
if [ -n "$hoofdversie" ] && [ "$hoofdversie" -lt "$MINIMALE_FIREFOX" ]; then
  fout "Deze Firefox is te oud (versie $FIREFOX_VERSIE). Werk Firefox bij naar versie $MINIMALE_FIREFOX of nieuwer."
fi

bepaal_plekken

# --- 2. Het bestand van de extensie ------------------------------------------------

stap "De extensie zoeken"
xpi="$INSTALLATIEMAP/seans-karaoke-show.xpi"
if [ ! -f "$xpi" ]; then
  # In de projectmap (tijdens het ontwikkelen): het nieuwste bestand in pakketten/.
  xpi="$(ls -t "$(dirname "$INSTALLATIEMAP")/pakketten/"*.xpi 2>/dev/null | head -n 1 || true)"
fi
if [ -z "$xpi" ] || [ ! -f "$xpi" ]; then
  # Staat er naast de map installatie ook een map extensie? Dan is dit de
  # broncode van het project en niet de installatiezip.
  if [ -f "$(dirname "$INSTALLATIEMAP")/extensie/manifest.json" ]; then
    fout "Dit is de broncode van het project, niet de installatiezip.
Ga naar https://github.com/uulgh/seans-karaoke-show/releases/latest en download onder Assets
het bestand dat eindigt op -installatie.zip. Pak dat uit en start daarin het installatiescript."
  fi
  fout "Het bestand seans-karaoke-show.xpi staat niet naast dit script. Pak de hele download van GitHub uit en probeer het opnieuw."
fi
lees_extensie "$xpi" "$EXTENSIE_ID"
case $? in
  0) nieuwe_versie="$XPI_VERSIE"; goed "Versie $nieuwe_versie, ondertekend door Mozilla" ;;
  2) nieuwe_versie=""; let_op "Het bestand kon niet worden gecontroleerd (unzip ontbreekt); het wordt toch gebruikt." ;;
  *) fout "Het bestand $xpi is niet de ondertekende extensie Sean's Karaoke Show." ;;
esac

# --- 3. Het profiel ------------------------------------------------------------------

stap "Het Firefox-profiel voor de karaokeshow klaarzetten"
while profiel_open; do
  [ -n "$PROEF" ] && fout "Het proefprofiel is open in Firefox."
  let_op "De karaoke-Firefox is nog open. Sluit dat venster (je gewone Firefox mag open blijven)."
  read -r -p "   Druk daarna op Enter " _
done
extensiemap="$PROFIELMAP/extensions"
mkdir -p "$extensiemap" || fout "De map $extensiemap kon niet worden gemaakt."
goed "Profielmap: $PROFIELMAP"

cat > "$PROFIELMAP/user.js" <<'EINDE'
// Instellingen voor het Firefox-profiel van Sean's Karaoke Show.
// Dit bestand maakt het installatiescript; bij elke installatie wordt het
// opnieuw geschreven. Firefox leest het bij elke start.

// Video's mogen vanzelf afspelen met geluid (nodig voor het spelerscherm).
user_pref("media.autoplay.default", 0);

// Extensies die het installatiescript in dit profiel zet, meteen aanzetten.
user_pref("extensions.autoDisableScopes", 0);

// YouTube als startpagina.
user_pref("browser.startup.page", 1);
user_pref("browser.startup.homepage", "https://www.youtube.com/");

// Geen vragen en welkomstpagina's bij het starten.
user_pref("browser.shell.checkDefaultBrowser", false);
user_pref("browser.aboutwelcome.enabled", false);
user_pref("browser.startup.homepage_override.mstone", "ignore");
EINDE
goed "Automatisch afspelen met geluid staat aan, YouTube is de startpagina"

# --- 4. De extensie --------------------------------------------------------------------

stap "Sean's Karaoke Show in het profiel zetten"
doel="$extensiemap/$EXTENSIE_ID.xpi"
kopieer=1
if [ -f "$doel" ] && [ -n "$nieuwe_versie" ] && lees_extensie "$doel" "$EXTENSIE_ID"; then
  if versie_minstens "$XPI_VERSIE" "$nieuwe_versie"; then
    kopieer=0
    goed "Versie $XPI_VERSIE staat er al; die blijft staan"
  fi
fi
if [ "$kopieer" = 1 ]; then
  cp -f "$xpi" "$doel" || fout "De extensie kon niet in het profiel worden gezet."
  goed "Versie ${nieuwe_versie:-?} staat erin"
fi

# --- 5. uBlock Origin --------------------------------------------------------------------

stap "Reclameblokker uBlock Origin"
ublock="$extensiemap/$UBLOCK_ID.xpi"
if [ "$ZONDER_UBLOCK" = 1 ]; then
  let_op "Overgeslagen (proefinstallatie)"
elif [ -f "$ublock" ]; then
  goed "Staat er al (Firefox werkt hem zelf bij)"
else
  tijdelijk="$(mktemp "${TMPDIR:-/tmp}/ublock-origin.XXXXXX")"
  if download "$UBLOCK_ADRES" "$tijdelijk" && lees_extensie "$tijdelijk" "$UBLOCK_ID"; then
    mv -f "$tijdelijk" "$ublock"
    goed "Gedownload van addons.mozilla.org (versie $XPI_VERSIE)"
  else
    rm -f "$tijdelijk"
    let_op "uBlock Origin kon niet worden gedownload."
    let_op "De karaokeshow werkt ook zonder, maar YouTube kan dan reclame tonen."
    let_op "Draai dit script later nog een keer om het opnieuw te proberen."
  fi
fi

# --- 6. Snelkoppeling --------------------------------------------------------------------

# Zet een tekst tussen enkele aanhalingstekens voor een shellscript.
sh_aanhalen() {
  printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"
}

# Zet een tekst tussen dubbele aanhalingstekens voor een .desktop-bestand.
desktop_aanhalen() {
  local tekst="$1"
  tekst="${tekst//\\/\\\\}"
  tekst="${tekst//\"/\\\"}"
  tekst="${tekst//\`/\\\`}"
  tekst="${tekst//\$/\\\$}"
  printf '"%s"' "$tekst"
}

stap "Snelkoppeling maken"
if [ "$SYSTEEM" = "macos" ]; then
  # Een kleine app die Firefox start met het karaokeprofiel.
  app="$PROGRAMMAMAP/$NAAM.app"
  rm -rf "$app"
  mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
  cp -f "$INSTALLATIEMAP/iconen/seans-karaoke-show.icns" "$app/Contents/Resources/seans-karaoke-show.icns"
  cat > "$app/Contents/Info.plist" <<EINDE
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key>
  <string>$NAAM</string>
  <key>CFBundleDisplayName</key>
  <string>$NAAM</string>
  <key>CFBundleIdentifier</key>
  <string>nl.karafox.seans-karaoke-show</string>
  <key>CFBundleExecutable</key>
  <string>start</string>
  <key>CFBundleIconFile</key>
  <string>seans-karaoke-show</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>1.0</string>
  <key>LSUIElement</key>
  <true/>
</dict>
</plist>
EINDE
  {
    printf '#!/bin/sh\n'
    printf '# Start Firefox met het profiel van de karaokeshow.\n'
    printf 'exec /usr/bin/open -n -a %s --args -profile %s\n' "$(sh_aanhalen "$FIREFOX_APP")" "$(sh_aanhalen "$PROFIELMAP")"
  } > "$app/Contents/MacOS/start"
  chmod +x "$app/Contents/MacOS/start"
  touch "$app"
  mkdir -p "$BUREAUBLAD"
  ln -sfn "$app" "$BUREAUBLAD/$NAAM"
  goed "In Apps (in je thuismap) en op het bureaublad: $NAAM"
  goed "Tip: sleep de app naar het Dock, dan heb je hem altijd bij de hand."
else
  iconenmap="$PROGRAMMAMAP/icons/hicolor/512x512/apps"
  appsmap="$PROGRAMMAMAP/applications"
  mkdir -p "$iconenmap" "$appsmap"
  cp -f "$INSTALLATIEMAP/iconen/seans-karaoke-show.png" "$iconenmap/seans-karaoke-show.png"
  if [ "$FIREFOX_SOORT" = "flatpak" ]; then
    opdracht="flatpak run org.mozilla.firefox"
  else
    opdracht="$(desktop_aanhalen "$FIREFOX_BIN")"
  fi
  koppeling="$appsmap/seans-karaoke-show.desktop"
  cat > "$koppeling" <<EINDE
[Desktop Entry]
Type=Application
Version=1.0
Name=$NAAM
Comment=Start Firefox met $NAAM
Exec=$opdracht -profile $(desktop_aanhalen "$PROFIELMAP")
Icon=$iconenmap/seans-karaoke-show.png
Terminal=false
Categories=AudioVideo;
EINDE
  chmod +x "$koppeling"
  update-desktop-database "$appsmap" >/dev/null 2>&1 || true
  goed "In het menu met programma's: $NAAM"
  if [ -d "$BUREAUBLAD" ] || [ -n "$PROEF" ]; then
    mkdir -p "$BUREAUBLAD"
    cp -f "$koppeling" "$BUREAUBLAD/seans-karaoke-show.desktop"
    chmod +x "$BUREAUBLAD/seans-karaoke-show.desktop"
    # GNOME wil dat je een snelkoppeling op het bureaublad eerst vertrouwt.
    gio set "$BUREAUBLAD/seans-karaoke-show.desktop" metadata::trusted true >/dev/null 2>&1 || true
    goed "Op het bureaublad: $NAAM"
  fi
fi

# --- Klaar ------------------------------------------------------------------------------------

printf '\n  %sKlaar!%s\n\n' "$KLEUR_GROEN" "$KLEUR_UIT"
if [ "$SYSTEEM" = "macos" ]; then
  printf "  Dubbelklik op '%s' op je bureaublad.\n" "$NAAM"
else
  printf "  Start '%s' vanuit het menu met programma's of vanaf je bureaublad.\n" "$NAAM"
  printf "  Vraagt het bureaublad of je de snelkoppeling vertrouwt? Klik dan met de\n"
  printf "  rechtermuisknop erop en kies \"Starten toestaan\".\n"
fi
printf '  De eerste keer vraagt YouTube om je cookiekeuze. Maak die keuze een keer;\n'
printf '  daarna speelt alles vanzelf.\n\n'

if [ -z "$PROEF" ]; then
  read -r -p "  Wil je de karaokeshow nu starten? (j/n) " antwoord
  case "$antwoord" in
    j* | J* | y* | Y*) start_firefox -profile "$PROFIELMAP" ;;
  esac
fi
