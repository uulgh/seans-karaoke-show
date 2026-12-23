# Plan — Sean's Karaoke Show

Een Firefox-extensie die van de laptop een karaoke-regiepaneel maakt en van een
tweede scherm (tv, beamer of monitor) een karaokescherm.

**Zo werken we:** één fase per keer. Bij elke nieuwe fase laat Claude eerst de
aanpak zien en wacht op akkoord van Sean. Na elke werkende stap volgt een
testuitleg, een commit met Nederlandse omschrijving en een push naar GitHub.

Legenda: ✅ klaar · 🔨 mee bezig · ⬜ nog te doen

---

## Fase 1 — Basis en zijbalk in huisstijl ✅

Doel: de extensie bestaat, laadt in Firefox en de zijbalk ziet eruit zoals het
ontwerp (optie A, Neonbar). Er werkt nog niets "echt"; de zijbalk toont
voorbeeldgegevens zodat de vormgeving te beoordelen is.

- ✅ Projectmap, Git, GitHub-repository, `web-ext` als testhulpmiddel
- ✅ `manifest.json` (Manifest V3, vaste Gecko-ID, zijbalk, werkbalkknop)
- ✅ Lettertypes Monoton, Rubik en Inter in de extensie, met licentiebestanden
- ✅ Huisstijl als losse bouwsteen (kleuren, gloed, knoppen, schakelaars)
- ✅ Zijbalk: kop met logo, "NU BEZIG", "VOLGENDE", "Wachtrij", "Achtergrondmuziek"
- ✅ Icoon van de extensie

**Klaar als:** `npm start` een Firefox opent met de zijbalk in neonstijl, en
`npm run controle` geen fouten geeft.

> **Stand op 21 december 2026:** fase 1 tot en met 7 zijn klaar. De extensie
> werkt en is getest, versie 1.0.2 staat als release op GitHub, de
> installatiescripts werken op Windows en Linux, en Firefox werkt de extensie
> zelf bij. Het Mac-script is niet op een echte Mac getest. Wat nog komt:
> fase 8, de proefavond.

## Fase 2 — Wachtrij en knop ✅

Doel: nummers vanaf YouTube in een echte, bewaarde wachtrij zetten.

- ✅ **Stap 1 — Artiest en titel uit de videotitel halen**
  ("ABBA - Mamma Mia (Karaoke)" → ABBA / Mamma Mia), met automatische tests
  (`npm test`)
- ✅ **Stap 2 — De echte wachtrij**: leeft in het achtergrondscript en wordt
  bewaard (`storage.local`); de zijbalk toont de echte wachtrij en de
  voorbeeldgegevens zijn weg; het rechtsklikmenu "Zet in de
  karaoke-wachtrij" voegt een nummer toe (de titel wordt bij YouTube
  opgevraagd); verwijderen werkt al; de schakelaars onthouden hun stand;
  `npm start` heeft een vast testprofiel zodat "blijft bewaard" te testen is
- ✅ **Stap 3 — Pop-up "In de wachtrij zetten"** met Artiest, Titel en
  Aangevraagd door, plus een knop om artiest en titel om te wisselen; het
  rechtsklikmenu opent nu de pop-up; namen die al gebruikt zijn worden
  voorgesteld; staat de link niet op een YouTube-pagina, dan gaat het nummer
  meteen (zonder naam) in de wachtrij
- ✅ **Stap 4 — Knop "+ Wachtrij"** op elke YouTube-thumbnail (pil
  rechtsboven), en ook op de video die je aan het bekijken bent

Keuzes in deze fase:

- De pop-up staat in de YouTube-pagina zelf, afgeschermd van YouTube's opmaak.
- Thumbnails vinden we via de videolink, niet via YouTube's onderdeelnamen.
- Dezelfde video mag twee keer in de wachtrij (met een melding).
- Shorts, afspeellijsten en hoofdstukken binnen een video krijgen geen knop.
- Toestemmingen: opslag, menu's en toegang tot youtube.com.

**Klaar als:** een nummer toevoegen op YouTube direct in de zijbalk verschijnt
en er na het herstarten van Firefox nog staat.

## Fase 3 — Spelervenster, wachtscherm, aftellen en stille laptop ✅

Doel: het tweede scherm werkt.

- ✅ Knop "Spelerscherm openen": apart venster zonder adresbalk
- ✅ De eerste keer opent het venster klein. Sean sleept het naar het tweede
  scherm en klikt op "Dit scherm gebruiken" (in het venster) of "Hier
  vastzetten" (in de zijbalk). De plek wordt onthouden en het venster gaat op
  volledig scherm. De volgende keer gaat dat vanzelf: eerst de plek, dan
  volledig scherm (Firefox kan dat niet in één keer).
- ✅ Knop "Opnieuw plaatsen" voor als het scherm verandert
- ✅ Wachtscherm: VOLGENDE, artiest, titel, "Gevraagd door", lijst "Daarna",
  feestnaam, "maak je klaar!". Lange titels en namen worden kleiner.
- ✅ Start → (optioneel) aftellen 5-4-3-2-1 → video schermvullend, zonder
  YouTube-knoppen eromheen
- ✅ Na afloop automatisch terug naar het wachtscherm; YouTube start zelf niets
- ✅ YouTube-tabbladen in het laptopvenster worden gedempt zolang het
  spelervenster open is
- ✅ Meldingen in de zijbalk als het misgaat: afspelen geblokkeerd, YouTube
  vraagt om cookies, de video start niet, YouTube toont reclame

Keuzes in deze fase:

- **Het wachtscherm is een laag over de YouTube-pagina** in het spelervenster.
  Alles zit zo in één tabblad en het aftellen loopt door terwijl de video al
  laadt.
- **Het spelervenster staat altijd op een pagina van YouTube**: de pagina van
  het nummer, de pagina van de achtergrondmuziek, of een lege "rustpagina"
  (`youtube.com/robots.txt`, alleen wat tekst). Achter het `#` in het adres
  staat welke rol de pagina heeft.
- **De video wordt schermvullend gemaakt met opmaak**, niet met YouTube's eigen
  volledig-scherm-knop: de video en elk vak eromheen vullen het venster, de
  rest is onzichtbaar.
- **Dempen gebeurt alleen zolang het spelervenster open is.** Zet Sean zelf het
  geluid van een tabblad aan, dan blijft dat zo.
- **Reclame van YouTube blokkeren we niet zelf.** Speelt YouTube reclame, dan
  is die op het tweede scherm te zien en meldt de zijbalk het. uBlock Origin
  komt in fase 7.

**Klaar als:** een hele ronde werkt: toevoegen → Start → aftellen → video op
het tweede scherm → wachtscherm met het volgende nummer.

## Fase 4 — Bediening en eerlijke beurt ✅

- ✅ "Nu bezig" met echte voortgangsbalk en tijd; Pauze/Verder, Stop en Overslaan
- ✅ Wachtrij: pijltjes, slepen en verwijderen
- ✅ Eerlijke beurtverdeling aan/uit, met rondenummers per aanvrager
- ✅ Label "zelf verplaatst" voor nummers die Sean met de hand verzet; een
  klik op het label deelt het nummer weer eerlijk in
- ✅ Automatische test: Lisa vraagt 3 nummers aan, daarna Tom 1 →
  volgorde Lisa, Tom, Lisa, Lisa

Keuzes in deze fase:

- **Stop** zet het nummer terug vooraan in de wachtrij; het telt niet als
  gezongen. **Overslaan** telt wel als gezongen.
- Het label "zelf verplaatst" is alleen te zien als de eerlijke beurt aan staat.
- Start kan niet terwijl er een nummer bezig is.

## Fase 5 — Achtergrondmuziek en feestnaam ✅

- ✅ Instelbare YouTube-link (video of afspeellijst) als achtergrondmuziek
- ✅ Speelt zacht op het wachtscherm, stopt bij Start, gaat daarna verder waar
  hij was
- ✅ Volumeregelaar en schakelaar onderin de zijbalk
- ✅ Instellingen (het tandwiel onderin de zijbalk): feestnaam (standaard
  "Karaoke-avond"), eigen logo, muzieklink
- ✅ "Nieuwe avond": wist de wachtrij en begint de beurtentelling opnieuw

Keuzes in deze fase:

- De instellingen staan in de zijbalk zelf, niet op een aparte pagina.
- Een losse video als muziek wordt steeds herhaald; in een afspeellijst gaat
  YouTube zelf door naar de volgende video.
- Een logo mag hooguit 2 MB zijn.

## Fase 6 — Ondertekenen bij Mozilla (unlisted) ✅

- ✅ Commando `npm.cmd run onderteken` (`hulpmiddelen/onderteken.mjs`): leest
  de sleutels uit `.env`, controleert de extensie en stuurt hem naar Mozilla
- ✅ `.env.voorbeeld` als voorbeeld; `.env` zelf blijft buiten Git
- ✅ Versie 1.0.0 voor de eerste ondertekende versie
- ✅ Uitleg in de README: sleutels aanmaken, ondertekenen, installeren
- ✅ Sean: account bij addons.mozilla.org, sleutels aanmaken en in `.env` zetten
- ✅ Sean: `npm.cmd run onderteken` uitvoeren → een ondertekend `.xpi`-bestand
  (versie 1.0.0, 16 november 2026)
- ✅ Sean: het bestand installeren in zijn eigen Firefox en testen dat de
  extensie en de wachtrij er na een herstart nog staan

Keuzes in deze fase:

- Nog geen automatische updates: een nieuwe versie onderteken je opnieuw en
  installeer je er zelf overheen. Automatisch bijwerken hoort bij fase 7.
- Het ondertekende bestand komt niet in Git, maar in de release van fase 7.
- Sean stuurt de extensie zelf in; Claude ziet de sleutels niet.

## Fase 7 — Installatiescripts en GitHub-release ✅

- ✅ **Stap 1 — Iconen** voor de snelkoppeling (`npm.cmd run iconen`):
  `.ico` (Windows), `.icns` (macOS) en `.png` (Linux) in `installatie/iconen/`
- ✅ **Stap 2 — Windows-script** `installeer-windows.cmd`: profiel "Karaoke",
  instellingen, de extensie, uBlock Origin, snelkoppeling; plus
  `verwijder-windows.cmd` om alles weer weg te halen. Getest door Claude op
  een proefplek en door Sean op zijn laptop (21 december 2026).
  - Het profiel staat in `%APPDATA%\Mozilla\Firefox\Profiles\seans-karaoke-show`
    en wordt gestart met `firefox.exe -profile "<map>"`. Het staat niet in de
    profielenlijst van Firefox (`about:profiles`).
  - De extensies komen als `<id>.xpi` in de map `extensions` van het profiel;
    `extensions.autoDisableScopes = 0` in `user.js` zorgt dat Firefox ze meteen
    aanzet (getest met Firefox 162).
  - Bij opnieuw installeren wordt een nieuwere extensie erin gezet en een
    oudere niet, zodat een automatische update niet wordt teruggedraaid.
- ✅ **Stap 3 — Scripts voor macOS en Linux** (Linux getest; Mac niet getest,
  want er is geen Mac. Sean koos ervoor dat zo te laten, 21 december 2026.): `installeer-macos.command`,
  `installeer-linux.sh` en de bijbehorende verwijderscripts. Het eigenlijke
  werk doen `unix/installeer.sh` en `unix/verwijder.sh`, met gedeelde stukjes
  in `unix/gedeeld.sh`. Door Claude nagebootst in Git Bash op Windows.
  **Linux:** getest door Sean op Linux Mint 22.2 met de download van release
  v1.0.1 (21 december 2026). **Mac:** nog niet getest.
  - macOS: een kleine app in `~/Applications` die
    `open -n -a Firefox --args -profile <map>` start; het profiel staat in
    `~/Library/Application Support/Firefox/Profiles/seans-karaoke-show`.
  - Linux: een `.desktop`-bestand in het menu en op het bureaublad. Het profiel
    staat in de map die bij de soort Firefox hoort: gewoon
    (`~/.mozilla/firefox`), Snap (`~/snap/firefox/common/.mozilla/firefox`) of
    Flatpak (`~/.var/app/org.mozilla.firefox/.mozilla/firefox`).
  - De scripts werken met de oude bash 3.2 van macOS.
- ✅ **Stap 4 — Automatische updates**: versie 1.0.1 met `update_url` naar
  `updates.json` op GitHub. `npm run release` zet de release klaar (zip met
  installatiescripts + extensie, en `updates.json` met link en hash).
  Getest door Claude met versie 1.0.0 op een proefplek. Versie 1.0.1 is door
  Sean ondertekend (21 december 2026).
- ✅ **Stap 5 — GitHub-release** v1.0.1 met de zip en het `.xpi`-bestand
  (gepubliceerd 21 december 2026); daarna `updates.json` op GitHub. Een echte automatische update is pas te zien bij
  de eerstvolgende versie (1.0.2).

Verbeteringen voor versie 1.0.2 (gevonden bij het testen op Linux):

- ✅ De installatiezip een eigen naam geven (`seans-karaoke-show-<versie>-installatie.zip`).
  Nu heet hij hetzelfde als de broncode-zip die GitHub zelf maakt, en dan pak
  je makkelijk de verkeerde.
- ✅ Start je het script vanuit de broncode (de map `installatie`), dan zegt het
  welk bestand je onder Assets moet downloaden.
- ✅ Het Linux-script wacht aan het eind op Enter, zodat het venster niet
  dichtgaat voordat je een foutmelding kunt lezen.
- ✅ Release v1.0.2 gepubliceerd (21 december 2026).
- ✅ De automatische update werkt: Firefox op Linux Mint ging met
  "Controleren op updates" vanzelf van 1.0.1 naar 1.0.2 (getest door Sean,
  21 december 2026).

Afgesproken keuzes (Sean, 21 december 2026):

- **Alleen in het profiel "Karaoke", niet via `policies.json`.** Een
  `policies.json` geldt voor de hele Firefox op die computer (ook het gewone
  profiel) en vraagt beheerdersrechten. Daarom komen de extensie en uBlock
  Origin alleen in het profiel "Karaoke".
- **Automatische updates: ja.**
- Sean test op zijn Windows-laptop en op een Linux-computer (Linux Mint 22.2).
  Een Mac heeft hij niet; het Mac-script is daarom nog niet op een echte Mac getest.
- Het Windows-script start via een `.cmd`-bestand met
  `-ExecutionPolicy Bypass`, alleen voor dat ene script; de instelling van de
  computer verandert niet.

## Fase 8 — Proefavond ⬜

Gevonden door Sean op Linux Mint (23 december 2026), opgelost in versie 1.0.3:

- 🔨 Het spelerscherm ging op Linux niet op volledig scherm. Oorzaak: een popup
  is daar een dialoogvenster, en Linux Mint laat die niet op volledig scherm.
  Op Linux is het spelerscherm nu een gewoon venster.
- 🔨 "Hij doet niks tot ik in het scherm klik": de video speelde wel, maar achter
  een ander venster. Bij Start komt het spelerscherm nu naar voren als het over
  een ander venster ligt.
- Getest door Claude op Windows, waarbij de extensie dacht dat hij op Linux
  draaide. ⬜ Nog te testen op Linux Mint zelf, vóór het ondertekenen.


- Generale repetitie met tv of beamer en de losse speaker
- Checklist voor de avond zelf (kabels, geluid, autoplay, wachtrij leeg)
- Gevonden problemen oplossen

---

## Technische keuzes (en waarom)

| Keuze | Waarom |
| --- | --- |
| **Manifest V3 met vaste Gecko-ID** (`seans-karaoke-show@karafox`) | Zonder vaste ID ziet Firefox elke installatie als een nieuwe extensie en raak je bewaarde gegevens kwijt. Voor ondertekenen is hij verplicht. |
| **Minimaal Firefox 142** | Alles wat we nodig hebben zit erin, en elke Firefox die nu nog updates krijgt is nieuwer. |
| **Geen bouwstap** | De extensie is gewone HTML, CSS en JavaScript. Wat in de map `extensie/` staat, is precies wat Firefox laadt. Minder dat stuk kan. |
| **Eén "waarheid" in het achtergrondscript** | Wachtrij en instellingen staan op één plek en worden bewaard met `storage.local`. Zijbalk en spelervenster tonen alleen wat het achtergrondscript zegt. Zo kunnen ze nooit uit elkaar lopen. |
| **YouTube-code apart** (map `extensie/youtube/`, vanaf fase 2) | YouTube verandert geregeld zijn pagina's. Alle "waar staat de video, waar staat de titel" staat straks in één bestand, zodat een reparatie maar één plek raakt. |
| **Gewone YouTube-kijkpagina in het spelervenster** | Sommige video's mogen niet ingesloten worden afgespeeld. De gewone kijkpagina werkt altijd. |
| **Wachtscherm als laag over de YouTube-pagina** | Dan zit alles in één tabblad: de achtergrondmuziek speelt op dezelfde gewone YouTube-pagina, het venster blijft op volledig scherm en de autoplay-toestemming geldt maar voor één site. |
| **Lettertypes in de extensie** | Niets wordt van internet geladen; het werkt dus ook als de wifi hapert en het is privacyvriendelijk. |
| **Rechten pas vragen als ze nodig zijn** | Fase 1 vraagt geen enkele toestemming. Elke fase voegt alleen toe wat die fase nodig heeft. |

## Regel voor eerlijke beurtverdeling (fase 4)

1. Elk verzoek krijgt een **rondenummer**: het hoeveelste nummer van die
   aanvrager het is (al gezongen + nog wachtend).
2. De wachtrij staat op volgorde van ronde, en binnen een ronde op volgorde
   van aanvragen.
3. Namen worden vergeleken zonder op hoofdletters te letten. Geen naam telt
   als aanvrager "Iedereen".
4. Een nummer dat Sean zelf verplaatst, krijgt het label "zelf verplaatst" en
   blijft op die plek.

---

## Testverslag (15 en 16 november 2026)

Fase 2 tot en met 5 zijn in één keer gebouwd en daarna samen met Sean stap
voor stap getest. Alle punten werkten:

1. ✅ Knop "+ Wachtrij" op de zoekpagina, bij het scrollen en op een video
2. ✅ Pop-up: naam typen, Enter, Escape, omwisselen, dubbele video, namen
   voorstellen
3. ✅ Spelerscherm openen, naar het tweede scherm slepen, vastzetten, en de
   plek onthouden
4. ✅ Wachtscherm op het tweede scherm, ook met een lange titel
5. ✅ Start: aftellen, video schermvullend, geluid uit de speaker
6. ✅ Pauze, Verder, Stop, Overslaan en de voortgangsbalk
7. ✅ Vanzelf terug naar het wachtscherm als het nummer is afgelopen
8. ✅ Stille laptop
9. ✅ Eerlijke beurt: Lisa 3 nummers, daarna Tom 1 → Lisa, Tom, Lisa, Lisa
10. ✅ Pijltjes, slepen en het label "zelf verplaatst"
11. ✅ Achtergrondmuziek: link, aan/uit, volume, stopt bij Start en gaat verder
12. ✅ Feestnaam en logo op het wachtscherm
13. ✅ Firefox sluiten en weer openen: wachtrij en instellingen staan er nog
    (getest in de test-Firefox)
14. ✅ Automatisch afspelen toestaan in een gewone Firefox

Stap 1 tot en met 12 zijn getest in Seans eigen Firefox, met de extensie
tijdelijk geladen via `about:debugging`. Stap 13 in de test-Firefox, omdat een
tijdelijk geladen extensie zijn gegevens kwijtraakt als Firefox sluit.

Nog na te vragen bij Sean: of stap 3 tot en met 5 op een echte tv, beamer of
monitor zijn gedaan, of op het laptopscherm.

Nog niet vergeleken: de ontwerpafbeeldingen. De map `ontwerp/` was leeg; de
vormgeving volgt de beschrijving uit de opdracht.
