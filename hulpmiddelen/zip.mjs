// Maakt een zip-bestand, zonder extra programma's.
//
// Waarom zelf? Een zip die op Windows wordt gemaakt, vergeet normaal welke
// bestanden op een Mac of Linux-computer "uitvoerbaar" moeten zijn (de
// installatiescripts). Deze zip onthoudt dat wel, zodat dubbelklikken op een
// Mac gewoon werkt.

import { crc32, deflateRawSync } from "node:zlib";

// Datum en tijd in de oude MS-DOS-vorm die zip gebruikt.
function dosTijd(datum) {
  const tijd = (datum.getHours() << 11) | (datum.getMinutes() << 5) | Math.floor(datum.getSeconds() / 2);
  const dag = ((datum.getFullYear() - 1980) << 9) | ((datum.getMonth() + 1) << 5) | datum.getDate();
  return { tijd, dag };
}

// regels: [{ naam: "map/bestand.txt", inhoud: Buffer, uitvoerbaar: true }]
// Mappen worden vanzelf toegevoegd.
export function maakZip(regels, datum = new Date()) {
  const { tijd, dag } = dosTijd(datum);

  // Alle mappen die nodig zijn, ook de tussenliggende.
  const mappen = new Set();
  for (const { naam } of regels) {
    const delen = naam.split("/");
    for (let i = 1; i < delen.length; i++) mappen.add(`${delen.slice(0, i).join("/")}/`);
  }
  const alles = [
    ...[...mappen].sort().map((naam) => ({ naam, map: true })),
    ...regels.map((regel) => ({ ...regel, map: false })),
  ];

  const lokaal = [];
  const centraal = [];
  let plek = 0;

  for (const regel of alles) {
    const naam = Buffer.from(regel.naam, "utf8");
    const inhoud = regel.map ? Buffer.alloc(0) : regel.inhoud;
    const ingepakt = regel.map ? inhoud : deflateRawSync(inhoud, { level: 9 });
    const methode = regel.map ? 0 : 8; // 0 = niet ingepakt, 8 = ingepakt (deflate)
    const controle = regel.map ? 0 : crc32(inhoud);
    // Rechten zoals op een Mac of Linux: mappen en scripts uitvoerbaar.
    const rechten = regel.map ? 0o040755 : regel.uitvoerbaar ? 0o100755 : 0o100644;
    const extern = ((rechten << 16) | (regel.map ? 0x10 : 0)) >>> 0;

    const kop = Buffer.alloc(30);
    kop.writeUInt32LE(0x04034b50, 0);
    kop.writeUInt16LE(20, 4); // nodig om uit te pakken: versie 2.0
    kop.writeUInt16LE(0x0800, 6); // de namen zijn UTF-8
    kop.writeUInt16LE(methode, 8);
    kop.writeUInt16LE(tijd, 10);
    kop.writeUInt16LE(dag, 12);
    kop.writeUInt32LE(controle, 14);
    kop.writeUInt32LE(ingepakt.length, 18);
    kop.writeUInt32LE(inhoud.length, 22);
    kop.writeUInt16LE(naam.length, 26);
    kop.writeUInt16LE(0, 28);
    lokaal.push(kop, naam, ingepakt);

    const inhoudsopgave = Buffer.alloc(46);
    inhoudsopgave.writeUInt32LE(0x02014b50, 0);
    inhoudsopgave.writeUInt16LE((3 << 8) | 20, 4); // gemaakt "op Unix", zodat de rechten meetellen
    inhoudsopgave.writeUInt16LE(20, 6);
    inhoudsopgave.writeUInt16LE(0x0800, 8);
    inhoudsopgave.writeUInt16LE(methode, 10);
    inhoudsopgave.writeUInt16LE(tijd, 12);
    inhoudsopgave.writeUInt16LE(dag, 14);
    inhoudsopgave.writeUInt32LE(controle, 16);
    inhoudsopgave.writeUInt32LE(ingepakt.length, 20);
    inhoudsopgave.writeUInt32LE(inhoud.length, 24);
    inhoudsopgave.writeUInt16LE(naam.length, 28);
    inhoudsopgave.writeUInt32LE(extern, 38);
    inhoudsopgave.writeUInt32LE(plek, 42);
    centraal.push(inhoudsopgave, naam);

    plek += kop.length + naam.length + ingepakt.length;
  }

  const opgave = Buffer.concat(centraal);
  const slot = Buffer.alloc(22);
  slot.writeUInt32LE(0x06054b50, 0);
  slot.writeUInt16LE(alles.length, 8);
  slot.writeUInt16LE(alles.length, 10);
  slot.writeUInt32LE(opgave.length, 12);
  slot.writeUInt32LE(plek, 16);

  return Buffer.concat([...lokaal, opgave, slot]);
}
