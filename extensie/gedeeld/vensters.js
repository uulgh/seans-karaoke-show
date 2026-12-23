// Rekenen met vensters. Dit bestand gebruikt niets van Firefox en is dus los
// te testen (tests/vensters.test.js).

// Liggen twee vensters (deels) over elkaar heen? Een randje telt niet mee: een
// gemaximaliseerd venster steekt op Windows een paar pixels buiten zijn scherm.
export function overlappen(a, b, randje = 50) {
  const breedte = Math.min(a.left + a.width, b.left + b.width) - Math.max(a.left, b.left);
  const hoogte = Math.min(a.top + a.height, b.top + b.height) - Math.max(a.top, b.top);
  return breedte > randje && hoogte > randje;
}
