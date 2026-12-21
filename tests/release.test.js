// Tests voor updates.json en voor het zelfgemaakte zip-bestand.
// Draaien met:  npm test

import { test } from "node:test";
import assert from "node:assert/strict";
import { releaseLink, voegVersieToe } from "../hulpmiddelen/updates.mjs";
import { unzipSync } from "../hulpmiddelen/unzip.mjs";
import { maakZip } from "../hulpmiddelen/zip.mjs";

const ID = "seans-karaoke-show@karafox";
const hash = (teken) => `sha256:${teken.repeat(64)}`;

test("releaseLink wijst naar het bestand in de GitHub-release", () => {
  assert.equal(
    releaseLink("1.0.1"),
    "https://github.com/uulgh/seans-karaoke-show/releases/download/v1.0.1/seans-karaoke-show-1.0.1.xpi",
  );
});

test("voegVersieToe maakt een nieuw updates.json", () => {
  const uit = voegVersieToe({ addons: {} }, { id: ID, versie: "1.0.1", hash: hash("a") });
  assert.deepEqual(uit, {
    addons: {
      [ID]: {
        updates: [{ version: "1.0.1", update_link: releaseLink("1.0.1"), update_hash: hash("a") }],
      },
    },
  });
});

test("voegVersieToe houdt oude versies, op volgorde, en vervangt een versie die er al stond", () => {
  let uit = voegVersieToe(undefined, { id: ID, versie: "1.0.10", hash: hash("a") });
  uit = voegVersieToe(uit, { id: ID, versie: "1.0.2", hash: hash("b") });
  uit = voegVersieToe(uit, { id: ID, versie: "1.0.10", hash: hash("c") });
  assert.deepEqual(
    uit.addons[ID].updates.map((regel) => [regel.version, regel.update_hash]),
    [
      ["1.0.2", hash("b")],
      ["1.0.10", hash("c")],
    ],
  );
});

test("voegVersieToe weigert een fout versienummer of een foute hash", () => {
  assert.throws(() => voegVersieToe({}, { id: ID, versie: "1.0.x", hash: hash("a") }));
  assert.throws(() => voegVersieToe({}, { id: ID, versie: "1.0.1", hash: "md5:abc" }));
});

test("een zelfgemaakte zip is weer uit te pakken, met dezelfde inhoud", () => {
  const groot = Buffer.alloc(100_000, "karaoke ");
  const zip = maakZip([
    { naam: "map/leesmij.txt", inhoud: Buffer.from("Hallo Sean\r\n"), uitvoerbaar: false },
    { naam: "map/sub/start.sh", inhoud: Buffer.from("#!/bin/sh\necho hoi\n"), uitvoerbaar: true },
    { naam: "map/groot.bin", inhoud: groot, uitvoerbaar: false },
  ]);
  const uit = unzipSync(zip);
  assert.deepEqual([...uit.keys()].sort(), ["map/groot.bin", "map/leesmij.txt", "map/sub/start.sh"]);
  assert.equal(uit.get("map/leesmij.txt").toString(), "Hallo Sean\r\n");
  assert.equal(uit.get("map/sub/start.sh").toString(), "#!/bin/sh\necho hoi\n");
  assert.ok(uit.get("map/groot.bin").equals(groot));
  assert.ok(zip.length < 10_000, "het grote bestand is ingepakt");
});

test("in de zip zijn scripts uitvoerbaar en gewone bestanden niet", () => {
  const zip = maakZip([
    { naam: "a/start.sh", inhoud: Buffer.from("x"), uitvoerbaar: true },
    { naam: "a/tekst.txt", inhoud: Buffer.from("y"), uitvoerbaar: false },
  ]);
  // Lees de rechten uit de inhoudsopgave van de zip.
  const rechten = new Map();
  let plek = zip.indexOf(Buffer.from([0x50, 0x4b, 0x01, 0x02]));
  while (plek >= 0 && zip.readUInt32LE(plek) === 0x02014b50) {
    const naamLengte = zip.readUInt16LE(plek + 28);
    const naam = zip.toString("utf8", plek + 46, plek + 46 + naamLengte);
    rechten.set(naam, (zip.readUInt32LE(plek + 38) >>> 16) & 0o777);
    plek += 46 + naamLengte;
  }
  assert.equal(rechten.get("a/"), 0o755);
  assert.equal(rechten.get("a/start.sh"), 0o755);
  assert.equal(rechten.get("a/tekst.txt"), 0o644);
});
