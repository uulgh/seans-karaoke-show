# shellcheck shell=bash
# Gedeelde stukjes voor installeer.sh en verwijder.sh (macOS en Linux).
# Dit bestand start je niet los; de andere twee scripts lezen het in.
#
# Let op: macOS heeft een oude versie van bash (3.2). Gebruik hier dus geen
# nieuwere bash-dingen zoals ${tekst,,}, "declare -A" of "mapfile".

NAAM="Sean's Karaoke Show"
EXTENSIE_ID="seans-karaoke-show@karafox"
UBLOCK_ID="uBlock0@raymondhill.net"
UBLOCK_ADRES="https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi"
MINIMALE_FIREFOX=142
MAPNAAM="seans-karaoke-show"

# --- Tekst op het scherm ---------------------------------------------------------

if [ -t 1 ]; then
  KLEUR_ROZE=$'\033[35m'
  KLEUR_GROEN=$'\033[32m'
  KLEUR_GEEL=$'\033[33m'
  KLEUR_ROOD=$'\033[31m'
  KLEUR_UIT=$'\033[0m'
else
  KLEUR_ROZE=""
  KLEUR_GROEN=""
  KLEUR_GEEL=""
  KLEUR_ROOD=""
  KLEUR_UIT=""
fi

kop() { printf '\n  %s%s%s\n' "$KLEUR_ROZE" "$1" "$KLEUR_UIT"; }
stap() { printf '\n%s== %s%s\n' "$KLEUR_ROZE" "$1" "$KLEUR_UIT"; }
goed() { printf '   %s%s%s\n' "$KLEUR_GROEN" "$1" "$KLEUR_UIT"; }
let_op() { printf '   %s%s%s\n' "$KLEUR_GEEL" "$1" "$KLEUR_UIT"; }
fout() {
  printf '\n%s%s%s\n\n' "$KLEUR_ROOD" "$1" "$KLEUR_UIT"
  exit 1
}

# --- Opties (alleen nodig om te testen) ---------------------------------------------

PROEF=""            # --proef MAP: zet alles in deze map in plaats van op de echte plekken
ZONDER_UBLOCK=0     # --zonder-ublock: uBlock Origin niet downloaden
SYSTEEM=""          # --systeem macos|linux: doen alsof dit dat systeem is
FIREFOX_OPGEGEVEN="" # --firefox PAD: deze Firefox gebruiken
PROFIEL_OOK=0       # --profiel-ook: bij verwijderen ook het profiel weghalen, zonder te vragen

lees_opties() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --proef) PROEF="${2:-}"; shift 2 ;;
      --zonder-ublock) ZONDER_UBLOCK=1; shift ;;
      --systeem) SYSTEEM="${2:-}"; shift 2 ;;
      --firefox) FIREFOX_OPGEGEVEN="${2:-}"; shift 2 ;;
      --profiel-ook) PROFIEL_OOK=1; shift ;;
      *) fout "Onbekende optie: $1" ;;
    esac
  done
}

bepaal_systeem() {
  if [ -n "$SYSTEEM" ]; then return; fi
  case "$(uname -s)" in
    Darwin) SYSTEEM="macos" ;;
    Linux) SYSTEEM="linux" ;;
    *) fout "Dit script is voor macOS en Linux. Gebruik op Windows installeer-windows.cmd." ;;
  esac
}

# --- Firefox zoeken ----------------------------------------------------------------------
#
# Zet:
#   FIREFOX_SOORT   macos, gewoon, snap of flatpak
#   FIREFOX_APP     (alleen macOS) de map Firefox.app
#   FIREFOX_BIN     het programma firefox
#   FIREFOX_VERSIE  bijvoorbeeld 146.0 (kan leeg zijn als het niet te achterhalen is)
#   PROFIELBASIS    de map waarin Firefox-profielen horen

FIREFOX_SOORT=""
FIREFOX_APP=""
FIREFOX_BIN=""
FIREFOX_VERSIE=""
PROFIELBASIS=""

zoek_firefox() {
  if [ -n "$FIREFOX_OPGEGEVEN" ]; then
    FIREFOX_SOORT="gewoon"
    FIREFOX_BIN="$FIREFOX_OPGEGEVEN"
    PROFIELBASIS="$HOME/.mozilla/firefox"
    return 0
  fi

  if [ "$SYSTEEM" = "macos" ]; then
    local app
    for app in "/Applications/Firefox.app" "$HOME/Applications/Firefox.app" \
      "$(mdfind 'kMDItemCFBundleIdentifier == "org.mozilla.firefox"' 2>/dev/null | head -n 1)"; do
      if [ -n "$app" ] && [ -x "$app/Contents/MacOS/firefox" ]; then
        FIREFOX_SOORT="macos"
        FIREFOX_APP="$app"
        FIREFOX_BIN="$app/Contents/MacOS/firefox"
        FIREFOX_VERSIE="$(/usr/bin/defaults read "$app/Contents/Info" CFBundleShortVersionString 2>/dev/null)"
        PROFIELBASIS="$HOME/Library/Application Support/Firefox/Profiles"
        return 0
      fi
    done
    return 1
  fi

  # Linux. Op Ubuntu is Firefox een "Snap"-pakket; /usr/bin/firefox verwijst
  # daar alleen door. Daarom eerst op Snap controleren.
  if command -v snap >/dev/null 2>&1 && snap list firefox >/dev/null 2>&1; then
    FIREFOX_SOORT="snap"
    FIREFOX_BIN="/snap/bin/firefox"
    FIREFOX_VERSIE="$(snap list firefox 2>/dev/null | awk 'NR == 2 { print $2 }')"
    PROFIELBASIS="$HOME/snap/firefox/common/.mozilla/firefox"
    return 0
  fi
  if command -v flatpak >/dev/null 2>&1 && flatpak info org.mozilla.firefox >/dev/null 2>&1; then
    FIREFOX_SOORT="flatpak"
    FIREFOX_BIN="flatpak"
    FIREFOX_VERSIE="$(flatpak info org.mozilla.firefox 2>/dev/null | awk -F': *' 'tolower($1) ~ /(version|versie)$/ { print $2; exit }')"
    PROFIELBASIS="$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox"
    return 0
  fi
  local bin
  bin="$(command -v firefox 2>/dev/null || true)"
  if [ -n "$bin" ]; then
    FIREFOX_SOORT="gewoon"
    FIREFOX_BIN="$bin"
    FIREFOX_VERSIE="$("$bin" --version 2>/dev/null | awk '{ print $NF }')"
    PROFIELBASIS="$HOME/.mozilla/firefox"
    return 0
  fi
  return 1
}

# Start Firefox met de gegeven argumenten, los van dit venster.
start_firefox() {
  case "$FIREFOX_SOORT" in
    macos) /usr/bin/open -n -a "$FIREFOX_APP" --args "$@" ;;
    flatpak) (nohup flatpak run org.mozilla.firefox "$@" >/dev/null 2>&1 &) ;;
    *) (nohup "$FIREFOX_BIN" "$@" >/dev/null 2>&1 &) ;;
  esac
}

# --- Waar alles komt ---------------------------------------------------------------------
#
# Zet:
#   PROFIELMAP    het Firefox-profiel van de karaokeshow
#   PROGRAMMAMAP  macOS: waar de app komt (~/Applications)
#                 Linux: de map met applications/ en icons/ (~/.local/share)
#   BUREAUBLAD    het bureaublad

bepaal_plekken() {
  if [ -n "$PROEF" ]; then
    mkdir -p "$PROEF"
    PROEF="$(cd "$PROEF" && pwd)"
    PROFIELMAP="$PROEF/profiel"
    PROGRAMMAMAP="$PROEF/programma"
    BUREAUBLAD="$PROEF/bureaublad"
    return
  fi
  PROFIELMAP="$PROFIELBASIS/$MAPNAAM"
  if [ "$SYSTEEM" = "macos" ]; then
    PROGRAMMAMAP="$HOME/Applications"
    BUREAUBLAD="$HOME/Desktop"
  else
    PROGRAMMAMAP="${XDG_DATA_HOME:-$HOME/.local/share}"
    BUREAUBLAD="$(xdg-user-dir DESKTOP 2>/dev/null || true)"
    [ -n "$BUREAUBLAD" ] || BUREAUBLAD="$HOME/Desktop"
  fi
}

# Is het profiel nu open in Firefox?
profiel_open() {
  [ -d "$PROFIELMAP" ] || return 1
  # Firefox wordt altijd gestart met de map van het profiel in de opdracht.
  if command -v pgrep >/dev/null 2>&1 && pgrep -f -- "$PROFIELMAP" >/dev/null 2>&1; then
    return 0
  fi
  # Op Linux maakt Firefox een verwijzing "lock" naar "adres:+procesnummer".
  local slot procesnummer
  slot="$(readlink "$PROFIELMAP/lock" 2>/dev/null || true)"
  procesnummer="${slot##*+}"
  if [ -n "$slot" ] && [ -n "$procesnummer" ] && kill -0 "$procesnummer" 2>/dev/null; then
    return 0
  fi
  return 1
}

# --- Extensiebestanden (.xpi, eigenlijk een zip) -------------------------------------------

kan_zip_lezen() {
  command -v unzip >/dev/null 2>&1 || command -v python3 >/dev/null 2>&1
}

zip_lees() { # bestand naam-in-de-zip
  if command -v unzip >/dev/null 2>&1; then
    unzip -p "$1" "$2" 2>/dev/null
  else
    python3 -c 'import sys, zipfile; sys.stdout.write(zipfile.ZipFile(sys.argv[1]).read(sys.argv[2]).decode("utf-8", "replace"))' "$1" "$2" 2>/dev/null
  fi
}

zip_namen() { # bestand
  if command -v unzip >/dev/null 2>&1; then
    unzip -Z1 "$1" 2>/dev/null
  else
    python3 -c 'import sys, zipfile; print("\n".join(zipfile.ZipFile(sys.argv[1]).namelist()))' "$1" 2>/dev/null
  fi
}

# Controleert een extensiebestand: is het de verwachte extensie en heeft
# Mozilla het ondertekend? Zet XPI_VERSIE.
# Uitkomst: 0 = klopt, 1 = klopt niet, 2 = kan niet worden gecontroleerd.
XPI_VERSIE=""
lees_extensie() { # bestand verwachte-id
  XPI_VERSIE=""
  kan_zip_lezen || return 2
  local manifest
  manifest="$(zip_lees "$1" manifest.json)"
  [ -n "$manifest" ] || return 1
  printf '%s' "$manifest" | grep -q "\"$2\"" || return 1
  zip_namen "$1" | grep -qE '^META-INF/(cose\.sig|mozilla\.rsa)$' || return 1
  XPI_VERSIE="$(printf '%s' "$manifest" | tr -d '\r\n' |
    sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')"
  return 0
}

# Is versie $1 gelijk aan of nieuwer dan versie $2? (bijvoorbeeld 1.0.10 en 1.0.9)
versie_minstens() {
  local -a a b
  local i x y
  IFS=. read -r -a a <<< "$1"
  IFS=. read -r -a b <<< "$2"
  for i in 0 1 2 3; do
    x="${a[i]:-0}"
    y="${b[i]:-0}"
    x="${x%%[!0-9]*}"
    y="${y%%[!0-9]*}"
    x="${x:-0}"
    y="${y:-0}"
    if [ "$x" -gt "$y" ]; then return 0; fi
    if [ "$x" -lt "$y" ]; then return 1; fi
  done
  return 0
}

download() { # adres bestand
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --retry 2 -o "$2" "$1"
  elif command -v wget >/dev/null 2>&1; then
    wget -q -O "$2" "$1"
  else
    return 1
  fi
}
