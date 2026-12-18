#!/usr/bin/env node
// v1.6.0 Modular Backpack Sprite Generator powered by references/codixel/core/pixel.js
// Generates 4 distinct indexed backpack sprites (48x48 tactical + 96x96 cutaway = 8 PNGs):
//   backpack_reactor, backpack_repair, backpack_salvage, backpack_turbo

const path = require("path");
const fs = require("fs");
const P = require("../references/codixel/core/pixel.js");
const { C, fillRect, fillPoly } = require("./art_helpers_v11.cjs");

const SPRITES_DIR = path.join(__dirname, "..", "game", "assets", "sprites");
fs.mkdirSync(SPRITES_DIR, { recursive: true });

const G0 = C("#1A1A1A");
const G1 = C("#4A4A4A");
const G2 = C("#828282");
const G3 = C("#BDBDBD");
const G4 = C("#F2F2F2");
const ACCENT_TRIM = C("#E6B84C");
const ACCENT_OPTIC = C("#4CE0D2");

function drawBox(b, x, y, w, h) {
  fillRect(b, x, y, w, h, G2);
  if (w >= 4) {
    fillRect(b, x, y, Math.max(1, Math.floor(w * 0.35)), h, G3);
    fillRect(b, x + w - Math.max(1, Math.floor(w * 0.25)), y, Math.max(1, Math.floor(w * 0.25)), h, G1);
  }
  fillRect(b, x, y, w, Math.max(1, Math.floor(h * 0.2)), G4);
  fillRect(b, x, y + h - 1, w, 1, G0);
}

function buildBackpacks(scale, suffix) {
  const S = scale;
  const W = 48 * S, H = 48 * S;
  const savePart = (buf, name) => {
    const out = P.selout(buf, G3, G0);
    const dst = new P.Buf(W, H);
    dst.sprite(out, -1, -1);
    P.save(dst, path.join(SPRITES_DIR, `${name}_${suffix}.png`));
  };

  // 1. Pelantar-HV Reactor Pack (twin heavy cylindrical capacitor pods behind shoulders)
  {
    const b = new P.Buf(W, H);
    drawBox(b, 7 * S, 8 * S, 9 * S, 16 * S);
    drawBox(b, 32 * S, 8 * S, 9 * S, 16 * S);
    fillRect(b, 9 * S, 11 * S, 5 * S, 4 * S, ACCENT_OPTIC);
    fillRect(b, 34 * S, 11 * S, 5 * S, 4 * S, ACCENT_OPTIC);
    fillRect(b, 8 * S, 18 * S, 7 * S, 2 * S, ACCENT_TRIM);
    fillRect(b, 33 * S, 18 * S, 7 * S, 2 * S, ACCENT_TRIM);
    fillRect(b, 14 * S, 13 * S, 20 * S, 6 * S, G1);
    savePart(b, "backpack_reactor");
  }

  // 2. Tamoi Nanite Med-Pack (tall medical canister rack with bright optic cross)
  {
    const b = new P.Buf(W, H);
    drawBox(b, 9 * S, 6 * S, 11 * S, 18 * S);
    fillRect(b, 13 * S, 9 * S, 3 * S, 9 * S, ACCENT_OPTIC);
    fillRect(b, 10 * S, 12 * S, 9 * S, 3 * S, ACCENT_OPTIC);
    fillRect(b, 11 * S, 4 * S, 2 * S, 3 * S, ACCENT_TRIM);
    fillRect(b, 16 * S, 4 * S, 2 * S, 3 * S, ACCENT_TRIM);
    drawBox(b, 28 * S, 10 * S, 7 * S, 13 * S);
    fillRect(b, 30 * S, 13 * S, 3 * S, 6 * S, ACCENT_OPTIC);
    savePart(b, "backpack_repair");
  }

  // 3. Bengkel Salvage Claw Pack (articulated dorsal grapple crane arm & gold winch)
  {
    const b = new P.Buf(W, H);
    drawBox(b, 8 * S, 11 * S, 10 * S, 14 * S);
    fillRect(b, 10 * S, 15 * S, 6 * S, 4 * S, ACCENT_TRIM);
    // Articulated crane boom rising above shoulder
    fillPoly(b, [[10 * S, 11 * S], [4 * S, 4 * S], [8 * S, 2 * S], [14 * S, 10 * S]], G3);
    fillPoly(b, [[4 * S, 4 * S], [14 * S, 2 * S], [15 * S, 5 * S], [7 * S, 6 * S]], ACCENT_TRIM);
    // Grapple claw tip
    fillRect(b, 14 * S, 1 * S, 4 * S, 2 * S, ACCENT_OPTIC);
    fillRect(b, 14 * S, 5 * S, 4 * S, 2 * S, ACCENT_OPTIC);
    savePart(b, "backpack_salvage");
  }

  // 4. Bayu Turbo Overdrive Pack (swept aerodynamic thruster wings + cyan exhaust jets)
  {
    const b = new P.Buf(W, H);
    fillPoly(b, [[14 * S, 12 * S], [2 * S, 5 * S], [4 * S, 16 * S], [14 * S, 20 * S]], G3);
    fillPoly(b, [[34 * S, 12 * S], [46 * S, 5 * S], [44 * S, 16 * S], [34 * S, 20 * S]], G1);
    fillRect(b, 5 * S, 9 * S, 7 * S, 2 * S, ACCENT_TRIM);
    fillRect(b, 36 * S, 9 * S, 7 * S, 2 * S, ACCENT_TRIM);
    // Bright cyan exhaust nozzles
    fillRect(b, 4 * S, 15 * S, 6 * S, 4 * S, ACCENT_OPTIC);
    fillRect(b, 38 * S, 15 * S, 6 * S, 4 * S, ACCENT_OPTIC);
    savePart(b, "backpack_turbo");
  }
}

buildBackpacks(1, "48");
buildBackpacks(2, "96");
console.log("v1.6.0 modular backpack sprites (8 PNGs) generated cleanly.");
