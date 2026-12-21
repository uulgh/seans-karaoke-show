// Stuurt de extensie naar Mozilla om te laten ondertekenen ("unlisted":
// hij komt niet in de winkel). Het ondertekende bestand (.xpi) komt daarna in
// de map pakketten/.
//
// Gebruik:  npm.cmd run onderteken        (op macOS en Linux: npm run onderteken)
//
// De twee sleutels van Mozilla leest dit script uit het bestand .env. Ze
// worden nergens getoond en komen niet op GitHub.

import { spawnSync } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

const projectmap = fileURLToPath(new URL("..", import.meta.url));
const envBestand = fileURLToPath(new URL("../.env", import.meta.url));
const webExt = fileURLToPath(new URL("../node_modules/web-ext/bin/web-ext.js", import.meta.url));
const manifest = JSON.parse(readFileSync(new URL("../extensie/manifest.json", import.meta.url), "utf8"));

function stop(tekst) {
  console.error(`\n${tekst}\n`);
  process.exit(1);
}

// --- 1. Zijn de sleutels er? ----------------------------------------------------

if (!existsSync(envBestand)) {
  stop(
    "Het bestand .env ontbreekt.\n" +
      "Maak een kopie van .env.voorbeeld, noem die .env en vul je twee sleutels van Mozilla in.\n" +
      'De uitleg staat in README.md onder "Ondertekenen bij Mozilla".',
  );
}

process.loadEnvFile(envBestand);

for (const [naam, uitleg] of [
  ["WEB_EXT_API_KEY", "de JWT issuer"],
  ["WEB_EXT_API_SECRET", "de JWT secret"],
]) {
  if (!process.env[naam]?.trim()) {
    stop(`In .env is ${naam} (${uitleg}) nog leeg. Vul hem in en probeer het opnieuw.`);
  }
}

// --- 2. Eerst zelf controleren --------------------------------------------------

function draaiWebExt(argumenten) {
  return spawnSync(process.execPath, [webExt, ...argumenten], { cwd: projectmap, stdio: "inherit" });
}

console.log(`\nSean's Karaoke Show, versie ${manifest.version}`);

// Mozilla weigert een inzending als de klok van de computer niet gelijk loopt
// (de melding is dan "JWT iat (issued at time) is invalid"). Daarom eerst de
// klok vergelijken met die van Mozilla.
try {
  const voor = Date.now();
  const antwoord = await fetch("https://addons.mozilla.org/api/v5/", {
    method: "HEAD",
    signal: AbortSignal.timeout(8000),
  });
  const na = Date.now();
  const tijdMozilla = Date.parse(antwoord.headers.get("date") ?? "");
  if (Number.isFinite(tijdMozilla)) {
    // Mozilla geeft hele seconden; we vergelijken met het midden van de vraag.
    const verschil = Math.round(((voor + na) / 2 - tijdMozilla) / 1000);
    if (Math.abs(verschil) > 5) {
      stop(
        `De klok van deze computer loopt ${Math.abs(verschil)} seconden ${verschil > 0 ? "voor" : "achter"}.\n` +
          "Mozilla weigert de inzending dan. Er is niets naar Mozilla gestuurd.\n\n" +
          "Zet de klok gelijk:\n" +
          "  Windows: Instellingen > Tijd en taal > Datum en tijd > zet 'Tijd automatisch instellen' aan\n" +
          "           en klik op 'Nu synchroniseren'.\n" +
          "  Mac:     Systeeminstellingen > Algemeen > Datum en tijd > 'Stel tijd en datum automatisch in'.\n" +
          "Probeer het daarna opnieuw.",
      );
    }
  }
} catch {
  // Geen antwoord van Mozilla: dan merken we het bij het insturen vanzelf.
}

console.log("Stap 1 van 2: de extensie controleren op fouten...\n");

if (draaiWebExt(["lint", "--self-hosted"]).status !== 0) {
  stop("De controle geeft fouten. Er is niets naar Mozilla gestuurd. Los de fouten eerst op.");
}

// --- 3. Naar Mozilla sturen ------------------------------------------------------

console.log("\nStap 2 van 2: de extensie naar Mozilla sturen en wachten op de handtekening.");
console.log("Dit duurt meestal een paar minuten. Laat dit venster open staan.\n");

const uitkomst = draaiWebExt(["sign", "--channel", "unlisted"]);

if (uitkomst.status !== 0) {
  stop(
    "Het ondertekenen is niet gelukt. Lees de melding hierboven.\n" +
      "Veelvoorkomende oorzaken:\n" +
      `  - Versie ${manifest.version} is al eens ingestuurd. Elke inzending heeft een nieuw versienummer nodig.\n` +
      "  - Een sleutel in .env klopt niet (let op spaties en ontbrekende tekens).\n" +
      '  - "Please read and accept our Firefox Add-on Distribution Agreement": Mozilla heeft zijn\n' +
      "    voorwaarden veranderd. Log in op addons.mozilla.org, open de pagina met API-sleutels\n" +
      "    en ga daar akkoord met de nieuwe voorwaarden.\n" +
      '  - "JWT iat ... is invalid": de klok van deze computer loopt niet gelijk. Zet hem gelijk\n' +
      "    (Windows: Instellingen > Tijd en taal > Datum en tijd > Nu synchroniseren).\n" +
      "  - Mozilla is nog bezig. Kijk dan later op addons.mozilla.org bij je extensies;\n" +
      "    daar kun je het ondertekende bestand ook downloaden.",
  );
}

console.log("\nGelukt! Het ondertekende bestand (.xpi) staat in de map pakketten.");
console.log("Sleep dat bestand in Firefox en klik op Toevoegen.\n");
