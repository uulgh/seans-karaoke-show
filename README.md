# Sean's Karaoke Show

Een Firefox-extensie die van je laptop een **karaoke-regiepaneel** maakt en
van een tweede scherm (tv, beamer of monitor) een **karaokescherm**.

- Op YouTube zet je karaokevideo's met één klik in de wachtrij.
- In de zijbalk van Firefox regel je de avond: starten, pauzeren, overslaan,
  de volgorde aanpassen.
- Op het tweede scherm zien je gasten wie er aan de beurt is, en daarna de
  video schermvullend.
- Je laptop blijft stil; het geluid komt alleen van het karaokescherm.

> **Stand van zaken:** fase 1 tot en met 7 van de 8 zijn klaar. De extensie
> werkt en is getest, en is te installeren met één script op Windows, macOS en
> Linux (het Mac-script is nog niet op een echte Mac getest). Firefox werkt de
> extensie zelf bij. Download de nieuwste versie op de
> [releasepagina](https://github.com/uulgh/seans-karaoke-show/releases/latest).
> Wat nog komt: de proefavond. Zie [PLAN.md](PLAN.md).

## Wat je nodig hebt

- [Firefox](https://www.mozilla.org/nl/firefox/new/) (versie 142 of nieuwer)
- [Node.js](https://nodejs.org/nl) (alleen om te testen en te bouwen)
- Windows, macOS of Linux
- Een tweede scherm en een speaker

## Installeren op Windows

### Eerst: de installatiezip downloaden

Ga naar de [nieuwste release](https://github.com/uulgh/seans-karaoke-show/releases/latest)
en download onder **Assets** het bestand dat eindigt op **-installatie.zip**.
Pak het uit. De bestanden met "Source code" heb je niet nodig; dat is de
broncode, en daar zit het ondertekende extensiebestand niet in.

(Werk je in de projectmap zelf, met een ondertekend bestand in `pakketten/`,
dan kun je de scripts ook in de map `installatie` starten.)

### Wat het script doet

Het installatiescript zet alles in één keer klaar:

- een eigen Firefox-profiel voor de karaokeshow, los van je gewone Firefox;
- daarin de extensie, de reclameblokker uBlock Origin en de juiste
  instellingen (automatisch afspelen met geluid, YouTube als startpagina);
- een snelkoppeling **Sean's Karaoke Show** op het bureaublad en in het
  Startmenu.

Je gewone Firefox verandert niet. Je kunt hem gewoon tegelijk gebruiken.

1. Zorg dat Firefox op de computer staat (versie 142 of nieuwer).
2. Dubbelklik in de uitgepakte installatiezip op **installeer-windows.cmd**.
   - Krijg je een blauw venster "Windows heeft uw pc beschermd"? Klik op
     **Meer informatie** en dan op **Toch uitvoeren**. Dat komt doordat het
     script niet bij Microsoft is ondertekend.
3. Er opent een zwart venster dat laat zien wat er gebeurt. Aan het eind staat
   **Klaar!** en kun je de karaokeshow meteen starten.
4. De eerste keer vraagt YouTube in het nieuwe profiel om je cookiekeuze.
   Maak die keuze een keer.

Het script mag je vaker draaien: het werkt dan alles bij. Een nieuwere versie
van de extensie in de map zet het erin; een oudere laat het staan.

**Weghalen** doe je met **verwijder-windows.cmd**. De snelkoppelingen gaan
weg. Het script vraagt of het profiel (met de wachtrij en de instellingen)
ook weg moet; standaard blijft het bewaard.

Het script gebruikt PowerShell met `-ExecutionPolicy Bypass`. Dat is een
uitzondering voor alleen dit ene script; de instelling van je computer
verandert er niet door.

## Installeren op een Mac

Het script doet hetzelfde als op Windows. De snelkoppeling is een kleine app
**Sean's Karaoke Show**, in de map Apps in je thuismap en op het bureaublad.
Sleep hem naar het Dock, dan heb je hem altijd bij de hand.

1. Zorg dat Firefox in de map Apps staat (versie 142 of nieuwer).
2. Dubbelklik in de uitgepakte installatiezip op **installeer-macos.command**.
3. Zegt de Mac dat het bestand niet kan worden geopend omdat het van een
   onbekende ontwikkelaar komt? Dat komt doordat het script niet bij Apple is
   ondertekend. Open dan **Systeeminstellingen → Privacy en beveiliging**,
   scrol naar beneden en klik bij de melding over installeer-macos.command op
   **Open toch**. Dubbelklik daarna opnieuw.
4. Er opent een Terminal-venster dat laat zien wat er gebeurt. Aan het eind
   staat **Klaar!**

Lukt het dubbelklikken niet, open dan zelf **Terminal**, typ `bash ` (met een
spatie erachter), sleep het bestand installeer-macos.command in het venster en
druk op Enter.

Weghalen doe je op dezelfde manier met **verwijder-macos.command**.

## Installeren op Linux

Het script werkt met Firefox als gewoon pakket, als Snap (zoals op Ubuntu) en
als Flatpak. De snelkoppeling komt in het menu met programma's en op het
bureaublad.

1. Open een terminal in de uitgepakte installatiezip. In Linux Mint: klik in de
   map met de rechtermuisknop op een lege plek en kies **Openen in
   terminalvenster**.
2. Typ:

   ```bash
   bash installeer-linux.sh
   ```

3. Vraagt het bureaublad of je de snelkoppeling vertrouwt? Klik er met de
   rechtermuisknop op en kies **Starten toestaan**.

Weghalen doe je met `bash verwijder-linux.sh`.

## Zo werkt een avond

1. **Spelerscherm openen.** Klik rechtsboven in de zijbalk op "Spelerscherm
   openen". Er opent een apart venster.
2. **Naar het tweede scherm.** De eerste keer sleep je dat venster naar de tv,
   beamer of monitor en klik je op "Dit scherm gebruiken". Het venster wordt
   schermvullend en onthoudt die plek; de volgende keer gaat het vanzelf.
   Staat het op het verkeerde scherm, klik dan op "Opnieuw plaatsen".
3. **Nummers toevoegen.** Zoek op YouTube een karaokevideo en klik op de roze
   knop "+ Wachtrij" op het plaatje. Vul de naam van de zanger in en druk op
   Enter. (Rechtsklikken op een video en "Zet in de karaoke-wachtrij" kiezen
   kan ook.)
4. **Start.** Klik op de grote roze Start-knop. Op het tweede scherm telt een
   cirkel af van 5 naar 1 en dan speelt de video schermvullend.
5. **Na het nummer** komt vanzelf het wachtscherm terug met wie er daarna aan
   de beurt is.

Verder in de zijbalk:

- **Pauze / Verder, Stop, Overslaan.** Stop zet het nummer terug vooraan in de
  wachtrij. Overslaan telt het nummer als gezongen.
- **Eerlijke beurt.** Staat dit aan, dan komt iemand die al een paar keer
  heeft gezongen na iemand die nog niet is geweest. Verplaats je een nummer
  zelf (met de pijltjes of door te slepen aan de zes puntjes), dan krijgt het
  het label "zelf verplaatst" en blijft het daar staan. Een klik op dat label
  deelt het weer eerlijk in.
- **Achtergrondmuziek.** Onderin zet je hem aan of uit en regel je het volume.
  De link stel je in bij de instellingen.
- **Instellingen** (het tandwiel onderin): de naam van het feest, een eigen
  logo, de YouTube-link voor de achtergrondmuziek (een video of een
  afspeellijst) en de knop om een nieuwe avond te beginnen.

Zolang het spelerscherm open is, zijn YouTube-tabbladen op je laptop gedempt.
Wil je toch iets voorluisteren, zet dan zelf het geluid van dat tabblad aan
(het luidsprekertje op het tabblad); de extensie blijft er dan vanaf.

## Automatisch afspelen met geluid

Firefox blokkeert standaard video's die vanzelf met geluid starten. Voor de
karaokeshow moet dat wél mogen, anders blijft het wachtscherm staan en meldt
de zijbalk "Firefox blokkeert het afspelen met geluid".

In de test-Firefox van `npm start` is dit al geregeld. In een gewone Firefox
stel je het één keer in:

1. Open het menu (de drie streepjes rechtsboven) en kies **Instellingen**.
2. Klik links op **Privacy & Beveiliging**.
3. Scrol naar het kopje **Toestemmingen**.
4. Klik naast **Automatisch afspelen** op **Instellingen…**
5. Kies bovenaan bij "Standaard voor alle websites": **Audio en video
   toestaan**.
6. Klik op **Wijzigingen opslaan**.

Wil je het alleen voor YouTube toestaan? Open dan youtube.com, druk op
`Ctrl+I`, ga naar het tabblad **Toestemmingen**, haal bij "Automatisch
afspelen" het vinkje "Standaard gebruiken" weg en kies **Audio en video
toestaan**.

## Reclame van YouTube

De extensie blokkeert zelf geen reclame. Speelt YouTube vóór een nummer
reclame, dan is die op het tweede scherm te zien en meldt de zijbalk "YouTube
toont eerst reclame". Het nummer begint daarna vanzelf. Het installatiescript
zet daarom de reclameblokker uBlock Origin in het karaokeprofiel; hij komt van
de officiële add-on-site van Mozilla. YouTube probeert reclameblokkers soms
tegen te houden; meestal wordt uBlock daar snel op aangepast.

## Testen

1. Open een terminal in de projectmap.
2. De allereerste keer (haalt het testhulpmiddel `web-ext` op):

   ```bash
   npm install
   ```

3. Start de test-Firefox:

   ```bash
   npm start
   ```

**Windows PowerShell:** krijg je de melding "running scripts is disabled on
this system"? Typ dan `npm.cmd` in plaats van `npm`, dus `npm.cmd start`,
`npm.cmd test` enzovoort. Windows blokkeert daar het bestandje `npm.ps1`;
`npm.cmd` doet hetzelfde en wordt niet geblokkeerd.

Er opent een aparte test-Firefox met de extensie er al in, op een
YouTube-pagina met karaokevideo's. De zijbalk "Sean's Karaoke Show" gaat
vanzelf open. Zie je hem niet? Klik dan op het roze microfoon-icoon in de
werkbalk.

- De eerste keer vraagt YouTube om cookietoestemming. Maak je keuze; de
  test-Firefox onthoudt die. Zolang je die keuze niet hebt gemaakt, speelt er
  niets af.
- De test-Firefox heeft een eigen, vast profiel (de map `.testprofiel`). De
  wachtrij staat er dus nog als je later opnieuw `npm start` doet. Wil je
  helemaal opnieuw beginnen, gooi dan de map `.testprofiel` weg.
- Heb je geen tweede scherm bij de hand? Dan kun je het spelerscherm ook
  gewoon op je laptop vastzetten om het te bekijken.

Tip: sleep de rand van de zijbalk tot hij ongeveer 420 pixels breed is; daar
is hij voor ontworpen.

Als je een bestand aanpast, laadt de test-Firefox de extensie vanzelf opnieuw.
Stoppen doe je door de test-Firefox te sluiten of in de terminal op `Ctrl+C`
te drukken.

### Andere commando's

| Commando | Wat het doet |
| --- | --- |
| `npm test` | Draait de automatische tests (bijvoorbeeld: klopt de eerlijke beurtverdeling?) |
| `npm run controle` | Controleert de extensie op fouten |
| `npm run pakket` | Maakt een zip van de extensie in de map `pakketten/` |
| `npm run release` | Zet een release klaar: de zip met installatiescripts en `updates.json` |

## Ondertekenen bij Mozilla

Een gewone Firefox installeert alleen extensies met een handtekening van
Mozilla. Die krijg je zo. De extensie komt daarbij **niet** in de winkel van
Mozilla ("unlisted"); je krijgt alleen een ondertekend bestand terug.

### Eén keer: sleutels aanmaken

1. Ga naar [addons.mozilla.org](https://addons.mozilla.org/nl/developers/) en
   log in met een Mozilla-account (of maak er gratis een aan).
2. Ga akkoord met de overeenkomst voor ontwikkelaars als Mozilla daarom
   vraagt.
3. Open de pagina voor API-sleutels:
   <https://addons.mozilla.org/nl/developers/addon/api/key/>
   (in het menu: Hulpmiddelen → API-sleutels beheren).
4. Klik op de knop om sleutels aan te maken. Je krijgt er twee: een
   **JWT issuer** en een **JWT secret**. Laat de pagina open staan.
5. Maak in de projectmap een kopie van het bestand `.env.voorbeeld` en noem
   die `.env`.
6. Open `.env` in Kladblok en plak de twee sleutels achter de `=` tekens:

   ```
   WEB_EXT_API_KEY=user:12345678:901
   WEB_EXT_API_SECRET=eenlangerijlettersencijfers
   ```

7. Bewaar het bestand.

**Deel deze sleutels met niemand.** Het bestand `.env` komt niet op GitHub.
Is een sleutel toch ergens terechtgekomen waar hij niet hoort, maak dan op
dezelfde pagina nieuwe sleutels aan; de oude werken dan niet meer.

### Elke nieuwe versie: ondertekenen

```bash
npm.cmd run onderteken
```

(Op macOS en Linux: `npm run onderteken`.)

Het commando controleert de extensie eerst zelf, stuurt hem dan naar Mozilla
en wacht op de handtekening. Dat duurt meestal een paar minuten. Daarna staat
er in de map `pakketten/` een bestand dat eindigt op `.xpi`.

Elke inzending heeft een nieuw versienummer nodig. Dat nummer staat in
`extensie/manifest.json` (en in `package.json`).

### Installeren in je eigen Firefox

1. Heb je de extensie nog tijdelijk geladen via `about:debugging`? Sluit
   Firefox dan eerst en open hem opnieuw; de tijdelijke versie is dan weg.
2. Sleep het `.xpi`-bestand uit de map `pakketten/` in een Firefox-venster.
3. Klik op **Toevoegen**.

De extensie blijft nu staan, ook na een herstart. Een nieuwere versie
installeer je er op dezelfde manier overheen; de wachtrij en de instellingen
blijven dan bewaard.

### Automatische updates (vanaf versie 1.0.1)

Vanaf versie 1.0.1 kijkt Firefox zelf ongeveer één keer per dag of er een
nieuwe versie is, en installeert die dan. Firefox kijkt daarvoor in het
bestand `updates.json` op GitHub; dat bestand wijst naar het ondertekende
bestand in de nieuwste release.

Wil je meteen kijken? Ga naar `about:addons`, klik op het tandwiel en kies
**Controleren op updates**.

Versie 1.0.0 weet nog niets van updates. Die vervang je één keer met de hand
door 1.0.1: in het karaokeprofiel door het installatiescript opnieuw te
draaien, in een gewone Firefox door het `.xpi`-bestand erin te slepen.

Een nieuwe versie uitbrengen gaat zo:

1. Het versienummer gaat omhoog (in `extensie/manifest.json` en `package.json`).
2. Jij ondertekent: `npm.cmd run onderteken`.
3. `npm.cmd run release` zet de release klaar in `pakketten/release-<versie>/`
   (`seans-karaoke-show-<versie>-installatie.zip` en het `.xpi`-bestand)
   en werkt `updates.json` bij.
4. De release gaat op GitHub, en pas daarna `updates.json`. Andersom zou
   Firefox een bestand proberen te halen dat er nog niet is.

## Als YouTube iets verandert

YouTube past zijn pagina's geregeld aan. Verdwijnt de knop "+ Wachtrij" of
vult de video het scherm niet meer, dan staat alles wat de extensie over
YouTube's pagina's weet in één bestand:
`extensie/youtube/youtube-kiezers.js`. Daar hoeft de reparatie te gebeuren.

## Mappen

| Map | Wat erin zit |
| --- | --- |
| `extensie/` | De extensie zelf: alles wat Firefox laadt |
| `extensie/zijbalk/` | Het regiepaneel, met de instellingen |
| `extensie/pop-up/` | De pop-up "In de wachtrij zetten" op YouTube |
| `extensie/speler/` | Het spelervenster: wachtscherm, aftellen en afspelen |
| `extensie/achtergrond/` | Het achtergrondscript: beheert de wachtrij en het spelervenster |
| `extensie/gedeeld/` | De huisstijl en de regels van de wachtrij |
| `extensie/youtube/` | Alles wat met YouTube te maken heeft |
| `extensie/lettertypes/` | De lettertypes en hun licenties |
| `installatie/` | De installatiescripts en de iconen voor de snelkoppeling |
| `tests/` | Automatische tests |
| `ontwerp/` | De ontwerpafbeeldingen |

## Lettertypes

De extensie bevat drie lettertypes, zodat er niets van internet geladen hoeft
te worden. Alle drie vallen onder de SIL Open Font License 1.1; de
licentieteksten staan in `extensie/lettertypes/licenties/`.

| Lettertype | Gebruikt voor | Makers |
| --- | --- | --- |
| Monoton | Logo en het neonwoord VOLGENDE | Vernon Adams |
| Rubik | Koppen | The Rubik Project Authors |
| Inter | Overige tekst | The Inter Project Authors |

## Privacy

De extensie verzamelt niets en stuurt niets door. De wachtrij, de
instellingen en je logo blijven op je eigen computer staan. Het enige contact
met internet is met YouTube zelf: de extensie vraagt bij YouTube de titel op
van een video die je toevoegt, en speelt de video's en de achtergrondmuziek
af op YouTube's eigen pagina. Het installatiescript downloadt alleen uBlock
Origin, van addons.mozilla.org.
