// Het bestand updates.json: hier kijkt Firefox af en toe of er een nieuwe
// versie van de extensie is. Het adres staat in extensie/manifest.json
// (update_url). Dit bestand gebruikt niets van Firefox en heeft tests in
// tests/updates.test.js.
//
// Zo ziet updates.json eruit:
//
//   {
//     "addons": {
//       "seans-karaoke-show@karafox": {
//         "updates": [
//           { "version": "1.0.1", "update_link": "https://...xpi", "update_hash": "sha256:..." }
//         ]
//       }
//     }
//   }

export const GITHUB = "uulgh/seans-karaoke-show";

// Het adres van het extensiebestand in de GitHub-release van een versie.
export function releaseLink(versie) {
  return `https://github.com/${GITHUB}/releases/download/v${versie}/seans-karaoke-show-${versie}.xpi`;
}

function vergelijkVersies(a, b) {
  const delen = (versie) => versie.split(".").map((deel) => Number.parseInt(deel, 10) || 0);
  const [x, y] = [delen(a), delen(b)];
  for (let i = 0; i < Math.max(x.length, y.length); i++) {
    const verschil = (x[i] ?? 0) - (y[i] ?? 0);
    if (verschil !== 0) return verschil;
  }
  return 0;
}

// Zet een versie in updates.json (of vervangt hem als hij er al in stond).
// Geeft de nieuwe inhoud terug; de oude blijft ongewijzigd.
export function voegVersieToe(bestaand, { id, versie, hash }) {
  if (!/^\d+(\.\d+){0,3}$/.test(versie)) throw new Error(`Ongeldig versienummer: ${versie}`);
  if (!/^sha256:[0-9a-f]{64}$/.test(hash)) throw new Error("De hash moet de vorm sha256:... hebben.");

  const oudeLijst = bestaand?.addons?.[id]?.updates;
  const lijst = (Array.isArray(oudeLijst) ? oudeLijst : []).filter((regel) => regel?.version !== versie);
  lijst.push({ version: versie, update_link: releaseLink(versie), update_hash: hash });
  lijst.sort((a, b) => vergelijkVersies(a.version, b.version));

  return {
    ...bestaand,
    addons: { ...bestaand?.addons, [id]: { ...bestaand?.addons?.[id], updates: lijst } },
  };
}
