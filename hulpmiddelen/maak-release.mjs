// Zet een release klaar voor GitHub:
//   pakketten/release-<versie>/seans-karaoke-show-<versie>.xpi   (het ondertekende bestand)
//   pakketten/release-<versie>/seans-karaoke-show-<versie>-installatie.zip   (de installatiescripts + de extensie)
//   updates.json                                                  (bijgewerkt met deze versie)
//
// Gebruik:  npm.cmd run release
//
// Eerst moet de versie uit extensie/manifest.json ondertekend zijn
// (npm.cmd run onderteken). Dit script zet niets op GitHub; dat gebeurt
// daarna met "gh release create" (zie CLAUDE.md, "Een nieuwe versie uitbrengen").
//
// Alleen voor testen:  --proef MAP --xpi BESTAND
//   gebruikt dat extensiebestand (ook als de versie niet klopt) en schrijft
//   alles in MAP, zonder updates.json in het project aan te raken.

import { createHash } from "node:crypto";
import { existsSync, mkdirSync, readdirSync, readFileSync, statSync, writeFileSync } from "node:fs";
import { join, relative, sep } from "node:path";
import { fileURLToPath } from "node:url";
import { parseArgs } from "node:util";
import { unzipSync } from "./unzip.mjs";
import { voegVersieToe } from "./updates.mjs";
import { maakZip } from "./zip.mjs";

const project = fileURLToPath(new URL("..", import.meta.url));
const manifest = JSON.parse(readFileSync(join(project, "extensie", "manifest.json"), "utf8"));
const id = manifest.browser_specific_settings.gecko.id;

const { values: opties } = parseArgs({
  options: { proef: { type: "string" }, xpi: { type: "string" } },
});

function stop(tekst) {
  console.error(`\n${tekst}\n`);
  process.exit(1);
}

// Leest uit een .xpi de ID, de versie en of Mozilla het heeft ondertekend.
function leesXpi(pad) {
  try {
    const bestanden = unzipSync(readFileSync(pad));
    const inhoud = JSON.parse(bestanden.get("manifest.json").toString("utf8"));
    return {
      id: inhoud.browser_specific_settings?.gecko?.id,
      versie: inhoud.version,
      updateUrl: inhoud.browser_specific_settings?.gecko?.update_url,
      ondertekend: bestanden.has("META-INF/cose.sig") || bestanden.has("META-INF/mozilla.rsa"),
    };
  } catch {
    return null;
  }
}

// --- 1. Het ondertekende bestand zoeken ------------------------------------------

let xpi = opties.xpi;
let versie = manifest.version;

if (!xpi) {
  const pakketten = join(project, "pakketten");
  const kandidaten = existsSync(pakketten) ? readdirSync(pakketten).filter((naam) => naam.endsWith(".xpi")) : [];
  xpi = kandidaten
    .map((naam) => join(pakketten, naam))
    .find((pad) => {
      const gelezen = leesXpi(pad);
      return gelezen && gelezen.id === id && gelezen.versie === versie && gelezen.ondertekend;
    });
  if (!xpi) {
    stop(
      `Er is geen ondertekend bestand van versie ${versie} gevonden in de map pakketten.\n` +
        "Onderteken eerst met:  npm.cmd run onderteken",
    );
  }
}

const gelezen = leesXpi(xpi);
if (!gelezen || gelezen.id !== id || !gelezen.ondertekend) {
  stop(`${xpi} is niet de ondertekende extensie ${id}.`);
}
if (opties.proef) {
  versie = gelezen.versie;
} else if (!gelezen.updateUrl) {
  stop(`Versie ${versie} heeft geen update_url in het manifest. Dan krijgt Firefox nooit een update.`);
}

console.log(`\nRelease van Sean's Karaoke Show, versie ${versie}`);
console.log(`Extensie: ${relative(project, xpi)}`);

const uitmap = opties.proef ?? join(project, "pakketten", `release-${versie}`);
mkdirSync(uitmap, { recursive: true });

// --- 2. Het extensiebestand ------------------------------------------------------

const xpiInhoud = readFileSync(xpi);
const hash = `sha256:${createHash("sha256").update(xpiInhoud).digest("hex")}`;
const xpiNaam = `seans-karaoke-show-${versie}.xpi`;
writeFileSync(join(uitmap, xpiNaam), xpiInhoud);
console.log(`  ${xpiNaam}`);

// --- 3. De zip met de installatiescripts -------------------------------------------

const installatie = join(project, "installatie");
// Een eigen naam, zodat hij niet lijkt op de broncode-zip die GitHub zelf maakt
// (die heet seans-karaoke-show-<versie>.zip en pakt uit naar een map met die naam).
const map = `seans-karaoke-show-${versie}-installatie`;

function alleBestanden(basis) {
  return readdirSync(basis).flatMap((naam) => {
    const pad = join(basis, naam);
    return statSync(pad).isDirectory() ? alleBestanden(pad) : [pad];
  });
}

const regels = alleBestanden(installatie).map((pad) => {
  const naam = relative(installatie, pad).split(sep).join("/");
  let inhoud = readFileSync(pad);
  const tekst = /\.(sh|command|cmd|ps1|txt)$/.test(naam);
  if (tekst) {
    // De juiste regeleinden, wat er ook in de werkmap staat:
    // Windows-bestanden met CRLF, Mac- en Linux-scripts met alleen LF.
    let t = inhoud.toString("utf8").replace(/\r\n/g, "\n");
    if (/\.(cmd|ps1|txt)$/.test(naam)) t = t.replace(/\n/g, "\r\n");
    inhoud = Buffer.from(t, "utf8");
  }
  const uitvoerbaar = /\.(sh|command)$/.test(naam) && !naam.endsWith("gedeeld.sh");
  return { naam: `${map}/${naam}`, inhoud, uitvoerbaar };
});
regels.push({ naam: `${map}/seans-karaoke-show.xpi`, inhoud: xpiInhoud, uitvoerbaar: false });
regels.sort((a, b) => a.naam.localeCompare(b.naam));

const zipNaam = `${map}.zip`;
writeFileSync(join(uitmap, zipNaam), maakZip(regels));
console.log(`  ${zipNaam} (${regels.length} bestanden)`);

// --- 4. updates.json --------------------------------------------------------------

const updatesPad = opties.proef ? join(uitmap, "updates.json") : join(project, "updates.json");
const bestaand = existsSync(join(project, "updates.json"))
  ? JSON.parse(readFileSync(join(project, "updates.json"), "utf8"))
  : { addons: {} };
writeFileSync(updatesPad, `${JSON.stringify(voegVersieToe(bestaand, { id, versie, hash }), null, 2)}\n`);
console.log(`  ${relative(project, updatesPad) || updatesPad} bijgewerkt`);

console.log(`\nKlaar. De bestanden staan in ${relative(project, uitmap) || uitmap}.\n`);
