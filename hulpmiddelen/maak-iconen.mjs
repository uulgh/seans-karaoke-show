// Maakt de iconen voor de snelkoppeling die het installatiescript neerzet:
//   installatie/iconen/seans-karaoke-show.ico   (Windows)
//   installatie/iconen/seans-karaoke-show.icns  (macOS)
//   installatie/iconen/seans-karaoke-show.png   (Linux)
//
// Gebruik:  npm.cmd run iconen
//
// Het icoon is hetzelfde als extensie/iconen/icoon.svg: een donker vlak met
// een roze microfoon en een cyaan beugel. Dit script tekent die vormen zelf,
// pixel voor pixel, zodat er geen extra programma nodig is. Verander je het
// SVG-icoon, pas dan ook de vormen hieronder aan.

import { mkdirSync, writeFileSync } from "node:fs";
import { deflateSync } from "node:zlib";

const uitmap = new URL("../installatie/iconen/", import.meta.url);

// --- De kleuren van de huisstijl ---------------------------------------------------

const ZIJBALK = [18, 14, 38]; // #120E26
const ROZE = [255, 79, 163]; // #FF4FA3
const CYAAN = [61, 220, 235]; // #3DDCEB

// --- De vormen (in de maten van icoon.svg: 96 bij 96) -------------------------------

// Afstand van punt (x, y) tot de rand van een afgeronde rechthoek; negatief = erbinnen.
function afgerondeRechthoek(x, y, links, boven, breedte, hoogte, straal) {
  const qx = Math.abs(x - (links + breedte / 2)) - (breedte / 2 - straal);
  const qy = Math.abs(y - (boven + hoogte / 2)) - (hoogte / 2 - straal);
  return Math.hypot(Math.max(qx, 0), Math.max(qy, 0)) + Math.min(Math.max(qx, qy), 0) - straal;
}

// Afstand van punt (x, y) tot een recht lijnstuk.
function lijnstuk(x, y, x1, y1, x2, y2) {
  const dx = x2 - x1;
  const dy = y2 - y1;
  const t = Math.max(0, Math.min(1, ((x - x1) * dx + (y - y1) * dy) / (dx * dx + dy * dy)));
  return Math.hypot(x - (x1 + t * dx), y - (y1 + t * dy));
}

// Afstand tot de onderste helft van een cirkel (de beugel van de microfoon).
function ondersteBoog(x, y, mx, my, straal) {
  if (y >= my) return Math.abs(Math.hypot(x - mx, y - my) - straal);
  return Math.min(Math.hypot(x - (mx - straal), y - my), Math.hypot(x - (mx + straal), y - my));
}

// Van onder naar boven: [kleur, doorzichtigheid, "zit dit punt erin?"]
const LAGEN = [
  [ZIJBALK, 1, (x, y) => afgerondeRechthoek(x, y, 0, 0, 96, 96, 20) <= 0],
  [ROZE, 0.45, (x, y) => Math.abs(afgerondeRechthoek(x, y, 2.5, 2.5, 91, 91, 17.5)) <= 1.5],
  [ROZE, 1, (x, y) => afgerondeRechthoek(x, y, 36, 14, 24, 42, 12) <= 0],
  [CYAAN, 1, (x, y) => ondersteBoog(x, y, 48, 44, 22) <= 2.5],
  [CYAAN, 1, (x, y) => lijnstuk(x, y, 48, 66, 48, 80) <= 2.5],
  [CYAAN, 1, (x, y) => lijnstuk(x, y, 36, 82, 60, 82) <= 2.5],
];

// Tekent het icoon op een bepaalde grootte. Elke pixel wordt in kleine stukjes
// verdeeld, zodat de randen zacht worden in plaats van hoekig.
function teken(grootte) {
  const stukjes = grootte <= 64 ? 8 : 4;
  const pixels = Buffer.alloc(grootte * grootte * 4);
  const schaal = 96 / grootte;

  for (let py = 0; py < grootte; py++) {
    for (let px = 0; px < grootte; px++) {
      let r = 0;
      let g = 0;
      let b = 0;
      let a = 0;
      for (let sy = 0; sy < stukjes; sy++) {
        for (let sx = 0; sx < stukjes; sx++) {
          const x = (px + (sx + 0.5) / stukjes) * schaal;
          const y = (py + (sy + 0.5) / stukjes) * schaal;
          // Lagen over elkaar heen leggen (met de kleuren alvast vermenigvuldigd met de dekking).
          let sr = 0;
          let sg = 0;
          let sb = 0;
          let sa = 0;
          for (const [kleur, dekking, erin] of LAGEN) {
            if (!erin(x, y)) continue;
            sr = sr * (1 - dekking) + kleur[0] * dekking;
            sg = sg * (1 - dekking) + kleur[1] * dekking;
            sb = sb * (1 - dekking) + kleur[2] * dekking;
            sa = sa * (1 - dekking) + dekking;
          }
          r += sr;
          g += sg;
          b += sb;
          a += sa;
        }
      }
      const n = stukjes * stukjes;
      const plek = (py * grootte + px) * 4;
      const dekking = a / n;
      pixels[plek] = dekking > 0 ? Math.round(r / n / dekking) : 0;
      pixels[plek + 1] = dekking > 0 ? Math.round(g / n / dekking) : 0;
      pixels[plek + 2] = dekking > 0 ? Math.round(b / n / dekking) : 0;
      pixels[plek + 3] = Math.round(dekking * 255);
    }
  }
  return pixels;
}

// --- Bestandsformaten -------------------------------------------------------------------

const CRC_TABEL = Array.from({ length: 256 }, (_, n) => {
  let c = n;
  for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
  return c >>> 0;
});

function crc32(buffer) {
  let c = 0xffffffff;
  for (const byte of buffer) c = CRC_TABEL[(c ^ byte) & 0xff] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
}

function pngBlok(soort, inhoud) {
  const lengte = Buffer.alloc(4);
  lengte.writeUInt32BE(inhoud.length);
  const soortEnInhoud = Buffer.concat([Buffer.from(soort, "ascii"), inhoud]);
  const controle = Buffer.alloc(4);
  controle.writeUInt32BE(crc32(soortEnInhoud));
  return Buffer.concat([lengte, soortEnInhoud, controle]);
}

// Maakt een PNG-bestand (met doorzichtigheid) van de getekende pixels.
function png(grootte) {
  const pixels = teken(grootte);
  const regels = Buffer.alloc(grootte * (grootte * 4 + 1));
  for (let y = 0; y < grootte; y++) {
    pixels.copy(regels, y * (grootte * 4 + 1) + 1, y * grootte * 4, (y + 1) * grootte * 4);
  }
  const kop = Buffer.alloc(13);
  kop.writeUInt32BE(grootte, 0);
  kop.writeUInt32BE(grootte, 4);
  kop[8] = 8; // 8 bits per kleur
  kop[9] = 6; // rood, groen, blauw en doorzichtigheid
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    pngBlok("IHDR", kop),
    pngBlok("IDAT", deflateSync(regels, { level: 9 })),
    pngBlok("IEND", Buffer.alloc(0)),
  ]);
}

// Windows (.ico): een lijst met PNG-plaatjes in verschillende groottes.
function ico(groottes, plaatjes) {
  const kop = Buffer.alloc(6);
  kop.writeUInt16LE(1, 2); // soort: icoon
  kop.writeUInt16LE(groottes.length, 4);
  let plek = 6 + groottes.length * 16;
  const regels = groottes.map((grootte, i) => {
    const regel = Buffer.alloc(16);
    regel[0] = grootte >= 256 ? 0 : grootte; // 0 betekent 256
    regel[1] = grootte >= 256 ? 0 : grootte;
    regel.writeUInt16LE(1, 4); // vlakken
    regel.writeUInt16LE(32, 6); // bits per pixel
    regel.writeUInt32LE(plaatjes[i].length, 8);
    regel.writeUInt32LE(plek, 12);
    plek += plaatjes[i].length;
    return regel;
  });
  return Buffer.concat([kop, ...regels, ...plaatjes]);
}

// macOS (.icns): ook een lijst met PNG-plaatjes, elk met een eigen code.
function icns(stukken) {
  const delen = stukken.map(([code, plaatje]) => {
    const kop = Buffer.alloc(8);
    kop.write(code, 0, "ascii");
    kop.writeUInt32BE(plaatje.length + 8, 4);
    return Buffer.concat([kop, plaatje]);
  });
  const totaal = delen.reduce((som, deel) => som + deel.length, 8);
  const kop = Buffer.alloc(8);
  kop.write("icns", 0, "ascii");
  kop.writeUInt32BE(totaal, 4);
  return Buffer.concat([kop, ...delen]);
}

// --- Maken -----------------------------------------------------------------------------

const groottes = [16, 24, 32, 48, 64, 128, 256, 512, 1024];
const plaatje = Object.fromEntries(groottes.map((grootte) => [grootte, png(grootte)]));

mkdirSync(uitmap, { recursive: true });

const windows = [16, 24, 32, 48, 64, 128, 256];
writeFileSync(new URL("seans-karaoke-show.ico", uitmap), ico(windows, windows.map((g) => plaatje[g])));

writeFileSync(
  new URL("seans-karaoke-show.icns", uitmap),
  icns([
    ["icp4", plaatje[16]],
    ["icp5", plaatje[32]],
    ["icp6", plaatje[64]],
    ["ic07", plaatje[128]],
    ["ic08", plaatje[256]],
    ["ic09", plaatje[512]],
    ["ic10", plaatje[1024]],
    ["ic11", plaatje[32]],
    ["ic12", plaatje[64]],
    ["ic13", plaatje[256]],
    ["ic14", plaatje[512]],
  ]),
);

writeFileSync(new URL("seans-karaoke-show.png", uitmap), plaatje[512]);

console.log("Klaar: de iconen staan in installatie/iconen/.");
