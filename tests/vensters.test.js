// Tests voor het rekenen met vensters.  Draaien met:  npm test

import { test } from "node:test";
import assert from "node:assert/strict";
import { overlappen } from "../extensie/gedeeld/vensters.js";

const laptop = { left: -8, top: -8, width: 1936, height: 1096 }; // gemaximaliseerd op Windows

test("een spelerscherm op het tweede scherm ligt niet over de laptop heen", () => {
  assert.equal(overlappen(laptop, { left: 1920, top: 0, width: 1920, height: 1080 }), false); // rechts
  assert.equal(overlappen(laptop, { left: -1920, top: 0, width: 1920, height: 1080 }), false); // links
  assert.equal(overlappen(laptop, { left: 0, top: -1080, width: 1920, height: 1080 }), false); // erboven
});

test("een spelerscherm op de laptop zelf wel", () => {
  assert.equal(overlappen(laptop, { left: 0, top: 0, width: 1920, height: 1080 }), true);
  assert.equal(overlappen(laptop, { left: 400, top: 200, width: 1000, height: 620 }), true);
});
