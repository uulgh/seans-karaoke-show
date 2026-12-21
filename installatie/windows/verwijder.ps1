# Haalt Sean's Karaoke Show weer weg van Windows:
#   - de snelkoppelingen op het bureaublad en in het Startmenu
#   - het icoon
#   - als je dat wilt: het Firefox-profiel, met de wachtrij en de instellingen
#
# Je gewone Firefox blijft zoals hij is.
# Start dit script via verwijder-windows.cmd (dubbelklikken).

param(
  # Alleen voor testen: werk in deze map in plaats van op de echte plekken.
  [string]$Proef = "",
  # Alleen voor testen: het profiel weghalen zonder het te vragen.
  [switch]$ProfielOok
)

$ErrorActionPreference = "Stop"

$NAAM = "Sean's Karaoke Show"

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

function Goed($tekst) { Write-Host "   $tekst" -ForegroundColor Green }
function Let-Op($tekst) { Write-Host "   $tekst" -ForegroundColor Yellow }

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

Write-Host ""
Write-Host "  Sean's Karaoke Show - verwijderen" -ForegroundColor Magenta
Write-Host ""

foreach ($map in @($bureaublad, $startmenu)) {
  $koppeling = Join-Path $map "$NAAM.lnk"
  if (Test-Path $koppeling) {
    Remove-Item $koppeling -Force
    Goed "Snelkoppeling weggehaald: $koppeling"
  }
}

if (Test-Path $eigenmap) {
  Remove-Item $eigenmap -Recurse -Force
  Goed "Icoon weggehaald"
}

if (-not (Test-Path $profielmap)) {
  Goed "Er is geen karaokeprofiel (meer)."
} else {
  Write-Host ""
  Write-Host "   Het Firefox-profiel van de karaokeshow staat nog in:"
  Write-Host "   $profielmap"
  Write-Host "   Daarin staan de wachtrij, de instellingen en je logo. Weghalen kan niet ongedaan worden gemaakt."
  if ($ProfielOok) {
    $weg = $true
  } else {
    $antwoord = Read-Host "   Typ JA om het profiel ook weg te halen, of druk op Enter om het te bewaren"
    $weg = ($antwoord -ceq "JA")
  }
  if (-not $weg) {
    Goed "Het profiel blijft bewaard. Installeer je later opnieuw, dan staat alles er nog."
  } elseif (Profiel-Open $profielmap) {
    Let-Op "De karaoke-Firefox is nog open. Sluit dat venster en draai dit script opnieuw."
  } else {
    Remove-Item $profielmap -Recurse -Force
    Goed "Het profiel is weggehaald."
  }
}

Write-Host ""
Write-Host "  Klaar. Je gewone Firefox is niet veranderd." -ForegroundColor Green
Write-Host ""
