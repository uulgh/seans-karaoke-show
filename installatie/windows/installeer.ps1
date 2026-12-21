# Installeert Sean's Karaoke Show op Windows:
#   - een eigen Firefox-profiel (los van je gewone Firefox)
#   - de juiste instellingen in dat profiel (automatisch afspelen met geluid,
#     YouTube als startpagina)
#   - de extensie Sean's Karaoke Show en de reclameblokker uBlock Origin
#   - een snelkoppeling op het bureaublad en in het Startmenu
#
# Start dit script via installeer-windows.cmd (dubbelklikken).
# Je mag het vaker draaien: het werkt dan alles bij.

param(
  # Alleen voor testen: zet alles in deze map in plaats van op de echte plekken.
  [string]$Proef = "",
  # Alleen voor testen: uBlock Origin niet downloaden.
  [switch]$ZonderUBlock
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
Add-Type -AssemblyName System.IO.Compression.FileSystem

$NAAM = "Sean's Karaoke Show"
$EXTENSIE_ID = "seans-karaoke-show@karafox"
$UBLOCK_ID = "uBlock0@raymondhill.net"
$UBLOCK_ADRES = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi"
$MINIMALE_FIREFOX = 142

$hier = Split-Path -Parent $PSCommandPath          # ...\installatie\windows
$installatiemap = Split-Path -Parent $hier         # ...\installatie

# --- Hulpjes -------------------------------------------------------------------

function Stap($tekst) {
  Write-Host ""
  Write-Host "== $tekst" -ForegroundColor Magenta
}

function Goed($tekst) {
  Write-Host "   $tekst" -ForegroundColor Green
}

function Let-Op($tekst) {
  Write-Host "   $tekst" -ForegroundColor Yellow
}

function Fout($tekst) {
  Write-Host ""
  Write-Host $tekst -ForegroundColor Red
  exit 1
}

# Zoekt firefox.exe. Eerst in het register (waar Windows bijhoudt waar
# programma's staan), daarna op de gewone plekken.
function Zoek-Firefox {
  $sleutels = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\firefox.exe",
    "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\firefox.exe",
    "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\App Paths\firefox.exe"
  )
  foreach ($sleutel in $sleutels) {
    try {
      $pad = (Get-ItemProperty -Path $sleutel -ErrorAction Stop)."(default)"
      if ($pad) {
        $pad = $pad.Trim('"')
        if (Test-Path $pad) { return $pad }
      }
    } catch {}
  }
  $plekken = @(
    (Join-Path $env:ProgramFiles "Mozilla Firefox\firefox.exe"),
    (Join-Path ${env:ProgramFiles(x86)} "Mozilla Firefox\firefox.exe"),
    (Join-Path $env:LOCALAPPDATA "Mozilla Firefox\firefox.exe")
  )
  foreach ($pad in $plekken) {
    if ($pad -and (Test-Path $pad)) { return $pad }
  }
  return $null
}

# Zoekt het ondertekende bestand van de extensie: naast dit script (in de
# download van GitHub), of in de map pakketten\ (in de projectmap).
function Zoek-Extensie {
  $naast = Join-Path $installatiemap "seans-karaoke-show.xpi"
  if (Test-Path $naast) { return $naast }
  $pakketten = Join-Path (Split-Path -Parent $installatiemap) "pakketten"
  if (Test-Path $pakketten) {
    $nieuwste = Get-ChildItem -Path $pakketten -Filter "*.xpi" |
      Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($nieuwste) { return $nieuwste.FullName }
  }
  return $null
}

# Leest uit een extensiebestand (.xpi, eigenlijk een zip) de ID, de versie en
# of Mozilla het heeft ondertekend.
function Lees-Extensie($xpi) {
  $zip = [IO.Compression.ZipFile]::OpenRead($xpi)
  try {
    $regel = $zip.GetEntry("manifest.json")
    if (-not $regel) { return $null }
    $lezer = New-Object IO.StreamReader($regel.Open())
    try { $manifest = $lezer.ReadToEnd() | ConvertFrom-Json } finally { $lezer.Dispose() }
    $ondertekend = [bool]($zip.GetEntry("META-INF/mozilla.rsa") -or $zip.GetEntry("META-INF/cose.sig"))
    return @{
      id = $manifest.browser_specific_settings.gecko.id
      versie = [string]$manifest.version
      ondertekend = $ondertekend
    }
  } finally {
    $zip.Dispose()
  }
}

# Is het karaokeprofiel nu open in Firefox? Firefox houdt dan het bestand
# parent.lock vast, zodat niemand anders het kan openen.
function Profiel-Open($map) {
  $slot = Join-Path $map "parent.lock"
  if (-not (Test-Path $slot)) { return $false }
  try {
    $stroom = [IO.File]::Open($slot, "Open", "ReadWrite", "None")
    $stroom.Close()
    return $false
  } catch {
    return $true
  }
}

function Schrijf-Tekst($pad, $tekst) {
  # UTF-8 zonder BOM: zo leest Firefox het graag.
  [IO.File]::WriteAllText($pad, $tekst, (New-Object Text.UTF8Encoding($false)))
}

# --- Waar alles komt -----------------------------------------------------------

if ($Proef) {
  $basis = [IO.Path]::GetFullPath($Proef)
  $profielmap = Join-Path $basis "profiel"
  $eigenmap = Join-Path $basis "programma"
  $bureaublad = Join-Path $basis "bureaublad"
  $startmenu = Join-Path $basis "startmenu"
} else {
  $profielmap = Join-Path $env:APPDATA "Mozilla\Firefox\Profiles\seans-karaoke-show"
  $eigenmap = Join-Path $env:LOCALAPPDATA "SeansKaraokeShow"
  $bureaublad = [Environment]::GetFolderPath("Desktop")
  $startmenu = [Environment]::GetFolderPath("Programs")
}

Write-Host ""
Write-Host "  Sean's Karaoke Show - installeren" -ForegroundColor Magenta
if ($Proef) { Let-Op "Proefinstallatie in $basis" }

# --- 1. Firefox ----------------------------------------------------------------

Stap "Firefox zoeken"
$firefox = Zoek-Firefox
if (-not $firefox) {
  Fout "Firefox is niet gevonden. Installeer Firefox via https://www.mozilla.org/nl/firefox/ en start dit script daarna opnieuw."
}
$firefoxVersie = (Get-Item $firefox).VersionInfo.ProductVersion
Goed "Gevonden: $firefox (versie $firefoxVersie)"
$hoofdversie = 0
[void][int]::TryParse(($firefoxVersie -split "\.")[0], [ref]$hoofdversie)
if ($hoofdversie -gt 0 -and $hoofdversie -lt $MINIMALE_FIREFOX) {
  Fout "Deze Firefox is te oud (versie $firefoxVersie). Werk Firefox bij naar versie $MINIMALE_FIREFOX of nieuwer: menu, Help, Over Firefox."
}

# --- 2. Het bestand van de extensie ------------------------------------------------

Stap "De extensie zoeken"
$xpi = Zoek-Extensie
if (-not $xpi) {
  # Staat er naast de map installatie ook een map extensie? Dan is dit de
  # broncode van het project en niet de installatiezip.
  if (Test-Path (Join-Path (Split-Path -Parent $installatiemap) "extensie\manifest.json")) {
    Fout ("Dit is de broncode van het project, niet de installatiezip.`n" +
      "Ga naar https://github.com/uulgh/seans-karaoke-show/releases/latest en download onder Assets`n" +
      "het bestand dat eindigt op -installatie.zip. Pak dat uit en start daarin installeer-windows.cmd.")
  }
  Fout "Het bestand seans-karaoke-show.xpi staat niet naast dit script. Pak de hele download van GitHub uit en probeer het opnieuw."
}
$nieuw = Lees-Extensie $xpi
if (-not $nieuw -or $nieuw.id -ne $EXTENSIE_ID) {
  Fout "Het bestand $xpi is niet de extensie Sean's Karaoke Show."
}
if (-not $nieuw.ondertekend) {
  Fout "Het bestand $xpi is niet ondertekend door Mozilla. Firefox zou het weigeren."
}
Goed "Versie $($nieuw.versie), ondertekend door Mozilla"

# --- 3. Het profiel ------------------------------------------------------------------

Stap "Het Firefox-profiel voor de karaokeshow klaarzetten"
while (Profiel-Open $profielmap) {
  if ($Proef) { Fout "Het proefprofiel is open in Firefox." }
  Let-Op "De karaoke-Firefox is nog open. Sluit dat venster (je gewone Firefox mag open blijven)."
  Read-Host "   Druk daarna op Enter" | Out-Null
}
$extensiemap = Join-Path $profielmap "extensions"
New-Item -ItemType Directory -Force -Path $extensiemap | Out-Null
Goed "Profielmap: $profielmap"

$instellingen = @'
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
'@
Schrijf-Tekst (Join-Path $profielmap "user.js") $instellingen
Goed "Automatisch afspelen met geluid staat aan, YouTube is de startpagina"

# --- 4. De extensie --------------------------------------------------------------------

Stap "Sean's Karaoke Show in het profiel zetten"
$doel = Join-Path $extensiemap "$EXTENSIE_ID.xpi"
$kopieer = $true
if (Test-Path $doel) {
  try {
    $oud = Lees-Extensie $doel
    if ($oud -and ([version]$oud.versie -ge [version]$nieuw.versie)) {
      $kopieer = $false
      Goed "Versie $($oud.versie) staat er al; die blijft staan"
    }
  } catch {}
}
if ($kopieer) {
  Copy-Item -Path $xpi -Destination $doel -Force
  Goed "Versie $($nieuw.versie) staat erin"
}

# --- 5. uBlock Origin --------------------------------------------------------------------

Stap "Reclameblokker uBlock Origin"
$ublock = Join-Path $extensiemap "$UBLOCK_ID.xpi"
if ($ZonderUBlock) {
  Let-Op "Overgeslagen (proefinstallatie)"
} elseif (Test-Path $ublock) {
  Goed "Staat er al (Firefox werkt hem zelf bij)"
} else {
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $tijdelijk = Join-Path $env:TEMP "ublock-origin-$([guid]::NewGuid()).xpi"
    Invoke-WebRequest -UseBasicParsing -Uri $UBLOCK_ADRES -OutFile $tijdelijk
    $kop = [IO.File]::ReadAllBytes($tijdelijk)[0..1]
    if ((Get-Item $tijdelijk).Length -lt 100000 -or $kop[0] -ne 0x50 -or $kop[1] -ne 0x4B) {
      throw "geen geldig extensiebestand"
    }
    $gelezen = Lees-Extensie $tijdelijk
    if (-not $gelezen -or $gelezen.id -ne $UBLOCK_ID -or -not $gelezen.ondertekend) {
      throw "onverwacht bestand"
    }
    Move-Item -Path $tijdelijk -Destination $ublock -Force
    Goed "Gedownload van addons.mozilla.org (versie $($gelezen.versie))"
  } catch {
    if ($tijdelijk -and (Test-Path $tijdelijk)) { Remove-Item $tijdelijk -Force }
    Let-Op "uBlock Origin kon niet worden gedownload ($($_.Exception.Message))."
    Let-Op "De karaokeshow werkt ook zonder, maar YouTube kan dan reclame tonen."
    Let-Op "Draai dit script later nog een keer om het opnieuw te proberen."
  }
}

# --- 6. Snelkoppelingen ---------------------------------------------------------------------

Stap "Snelkoppelingen maken"
New-Item -ItemType Directory -Force -Path $eigenmap | Out-Null
$icoon = Join-Path $eigenmap "seans-karaoke-show.ico"
Copy-Item -Path (Join-Path $installatiemap "iconen\seans-karaoke-show.ico") -Destination $icoon -Force

$shell = New-Object -ComObject WScript.Shell
foreach ($map in @($bureaublad, $startmenu)) {
  New-Item -ItemType Directory -Force -Path $map | Out-Null
  $koppeling = $shell.CreateShortcut((Join-Path $map "$NAAM.lnk"))
  $koppeling.TargetPath = $firefox
  $koppeling.Arguments = "-profile `"$profielmap`""
  $koppeling.WorkingDirectory = Split-Path -Parent $firefox
  $koppeling.IconLocation = "$icoon,0"
  $koppeling.Description = "Start Firefox met Sean's Karaoke Show"
  $koppeling.Save()
}
Goed "Op het bureaublad en in het Startmenu: $NAAM"

# --- Klaar ------------------------------------------------------------------------------------

Write-Host ""
Write-Host "  Klaar!" -ForegroundColor Green
Write-Host ""
Write-Host "  Dubbelklik op '$NAAM' op je bureaublad."
Write-Host "  De eerste keer vraagt YouTube om je cookiekeuze. Maak die keuze een keer;"
Write-Host "  daarna speelt alles vanzelf."
Write-Host ""

if (-not $Proef) {
  $antwoord = Read-Host "  Wil je de karaokeshow nu starten? (j/n)"
  if ($antwoord -match "^[jJyY]") {
    Start-Process -FilePath $firefox -ArgumentList @("-profile", "`"$profielmap`"")
  }
}
