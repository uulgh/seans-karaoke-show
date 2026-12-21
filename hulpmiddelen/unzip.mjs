// Leest een zip-bestand (zoals een .xpi), zonder extra programma's.
// Geeft een Map terug van bestandsnaam naar inhoud.

import { inflateRawSync } from "node:zlib";

export function unzipSync(zip) {
  // Het slot van de zip zoeken (staat aan het eind).
  let slot = zip.length - 22;
  while (slot >= 0 && zip.readUInt32LE(slot) !== 0x06054b50) slot--;
  if (slot < 0) throw new Error("Dit is geen zip-bestand.");

  const aantal = zip.readUInt16LE(slot + 10);
  let plek = zip.readUInt32LE(slot + 16);
  const bestanden = new Map();

  for (let i = 0; i < aantal; i++) {
    if (zip.readUInt32LE(plek) !== 0x02014b50) throw new Error("De zip is beschadigd.");
    const methode = zip.readUInt16LE(plek + 10);
    const ingepakt = zip.readUInt32LE(plek + 20);
    const naamLengte = zip.readUInt16LE(plek + 28);
    const extraLengte = zip.readUInt16LE(plek + 30);
    const opmerkingLengte = zip.readUInt16LE(plek + 32);
    const begin = zip.readUInt32LE(plek + 42);
    const naam = zip.toString("utf8", plek + 46, plek + 46 + naamLengte);

    const lokaleNaam = zip.readUInt16LE(begin + 26);
    const lokaleExtra = zip.readUInt16LE(begin + 28);
    const data = zip.subarray(begin + 30 + lokaleNaam + lokaleExtra, begin + 30 + lokaleNaam + lokaleExtra + ingepakt);
    if (!naam.endsWith("/")) {
      bestanden.set(naam, methode === 8 ? inflateRawSync(data) : Buffer.from(data));
    }
    plek += 46 + naamLengte + extraLengte + opmerkingLengte;
  }
  return bestanden;
}
