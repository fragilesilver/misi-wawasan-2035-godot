#!/usr/bin/env node
// v1.9.0 Asset Generator powered by references/codixel/core/pixel.js
// Generates 5 distinct Hero Keris Frame chassis silhouettes (48x48 tactical + 96x96 cutaway = 10 PNGs):
//   body_perahu  (Sgt. Nura — Perahu-H4 Custom Hover Recon/Salvager)
//   body_besi    (Cpl. Surya — Besi-IX Bastion Heavy Artillery/Rail)
//   body_kupu    (Dr. Mei-Ling — Kupu-EW Survey Radar/EMP Core)
//   body_perisai (Capt. Iskandar — Perisai-IV Royal Command Vanguard)
//   body_rimba   (Awang Zaki — Rimba-S2 Canopy Ranger Sniper)

const path = require("path");
const fs = require("fs");
const P = require("../references/codixel/core/pixel.js");
const { C, fillRect, fillPoly } = require("./art_helpers_v11.cjs");

const ROOT = path.join(__dirname, "..");
const SPRITES_DIR = path.join(ROOT, "game", "assets", "sprites");
fs.mkdirSync(SPRITES_DIR, { recursive: true });

// 5-tone indexed grayscale armor ramp (consumed by mech_palette_swap.gdshader)
const G0 = C("#1A1A1A");
const G1 = C("#4A4A4A");
const G2 = C("#828282");
const G3 = C("#BDBDBD");
const G4 = C("#F2F2F2");
const ACCENT_TRIM = C("#E6B84C");
const ACCENT_OPTIC = C("#4CE0D2");

function drawBox(b, x, y, w, h, lightLeft = true) {
  fillRect(b, x, y, w, h, G2);
  if (w >= 4) {
    const lw = Math.max(1, Math.floor(w * 0.36));
    const rw = Math.max(1, Math.floor(w * 0.26));
    fillRect(b, x, y, lw, h, lightLeft ? G3 : G1);
    fillRect(b, x + w - rw, y, rw, h, lightLeft ? G1 : G3);
  }
  fillRect(b, x, y, w, Math.max(1, Math.floor(h * 0.22)), G4);
  fillRect(b, x, y + h - 1, w, 1, G0);
}

function buildHeroChassis(scale, suffix) {
  const S = scale;
  const W = 48 * S, H = 48 * S;
  const savePart = (buf, name) => {
    const out = P.selout(buf, G3, G0);
    const dst = new P.Buf(W, H);
    dst.sprite(out, -1, -1);
    P.save(dst, path.join(SPRITES_DIR, `${name}_${suffix}.png`));
  };

  // 1. BODY: Perahu-H4 Custom (Nura — sleek hydrodynamic hover-recon hull + twin swept intakes)
  {
    const b = new P.Buf(W, H);
    // Swept bow-prow intake wings
    fillPoly(b, [[9 * S, 13 * S], [17 * S, 10 * S], [17 * S, 19 * S], [11 * S, 20 * S]], G3);
    fillPoly(b, [[31 * S, 10 * S], [39 * S, 13 * S], [37 * S, 20 * S], [31 * S, 19 * S]], G1);
    // Streamlined light torso
    fillPoly(b, [[16 * S, 11 * S], [32 * S, 11 * S], [29 * S, 26 * S], [19 * S, 26 * S]], G2);
    fillPoly(b, [[16 * S, 11 * S], [24 * S, 11 * S], [22 * S, 25 * S], [19 * S, 25 * S]], G3);
    // Low-profile speedster visor head + swept crest fin
    fillPoly(b, [[19 * S, 5 * S], [29 * S, 5 * S], [31 * S, 11 * S], [17 * S, 11 * S]], G4);
    fillRect(b, 20 * S, 7 * S, 9 * S, 2 * S, ACCENT_OPTIC);
    fillRect(b, 23 * S, 2 * S, 2 * S, 4 * S, ACCENT_TRIM);
    // Hydro-vent trim & turquoise core stripe
    fillRect(b, 17 * S, 14 * S, 14 * S, 2 * S, ACCENT_TRIM);
    fillRect(b, 21 * S, 18 * S, 6 * S, 5 * S, G0);
    fillRect(b, 22 * S, 19 * S, 4 * S, 3 * S, ACCENT_OPTIC);
    savePart(b, "body_perahu");
  }

  // 2. BODY: Besi-IX Bastion (Surya — heavy industrial artillery hull + reactive shoulder blocks)
  {
    const b = new P.Buf(W, H);
    // Massive sloped reactive-armor shoulder blocks
    drawBox(b, 7 * S, 10 * S, 10 * S, 12 * S);
    drawBox(b, 31 * S, 10 * S, 10 * S, 12 * S);
    fillRect(b, 9 * S, 12 * S, 6 * S, 2 * S, ACCENT_TRIM);
    fillRect(b, 33 * S, 12 * S, 6 * S, 2 * S, ACCENT_TRIM);
    // Thick armored dreadnought chest
    drawBox(b, 14 * S, 11 * S, 20 * S, 16 * S);
    // Armored low-slung bunker turret head with dual optics
    drawBox(b, 18 * S, 6 * S, 12 * S, 6 * S);
    fillRect(b, 20 * S, 8 * S, 3 * S, 2 * S, ACCENT_OPTIC);
    fillRect(b, 25 * S, 8 * S, 3 * S, 2 * S, ACCENT_OPTIC);
    // Chest ballistic grill + reactor vent
    fillRect(b, 17 * S, 15 * S, 14 * S, 4 * S, G1);
    fillRect(b, 19 * S, 16 * S, 10 * S, 2 * S, ACCENT_TRIM);
    fillRect(b, 20 * S, 21 * S, 8 * S, 4 * S, G0);
    fillRect(b, 22 * S, 22 * S, 4 * S, 2 * S, ACCENT_OPTIC);
    savePart(b, "body_besi");
  }

  // 3. BODY: Kupu-EW Survey (Dr. Mei-Ling — twin radar radome shoulders + dome EW head)
  {
    const b = new P.Buf(W, H);
    // Left dorsal AWACS radar dish + right comm-fin
    fillPoly(b, [[8 * S, 6 * S], [16 * S, 8 * S], [16 * S, 17 * S], [9 * S, 14 * S]], G4);
    fillRect(b, 10 * S, 9 * S, 4 * S, 4 * S, ACCENT_OPTIC);
    drawBox(b, 32 * S, 9 * S, 6 * S, 9 * S);
    fillRect(b, 34 * S, 4 * S, 2 * S, 6 * S, ACCENT_TRIM);
    // Clean eco-tech research torso
    drawBox(b, 16 * S, 11 * S, 16 * S, 15 * S);
    // Rounded sensor dome head
    fillPoly(b, [[19 * S, 6 * S], [29 * S, 6 * S], [31 * S, 11 * S], [17 * S, 11 * S]], G4);
    fillRect(b, 19 * S, 8 * S, 10 * S, 2 * S, ACCENT_OPTIC);
    // Glowing diamond EW telemetry core
    fillPoly(b, [[24 * S, 14 * S], [29 * S, 19 * S], [24 * S, 24 * S], [19 * S, 19 * S]], G0);
    fillPoly(b, [[24 * S, 16 * S], [27 * S, 19 * S], [24 * S, 22 * S], [21 * S, 19 * S]], ACCENT_OPTIC);
    fillRect(b, 18 * S, 13 * S, 12 * S, 1 * S, ACCENT_TRIM);
    savePart(b, "body_kupu");
  }

  // 4. BODY: Perisai-IV Vanguard (Capt. Iskandar — royal command vanguard with V-crest & knight pauldrons)
  {
    const b = new P.Buf(W, H);
    // Tall ceremonial golden V-crest horns
    fillPoly(b, [[15 * S, 2 * S], [21 * S, 7 * S], [19 * S, 9 * S], [14 * S, 5 * S]], ACCENT_TRIM);
    fillPoly(b, [[33 * S, 2 * S], [27 * S, 7 * S], [29 * S, 9 * S], [34 * S, 5 * S]], ACCENT_TRIM);
    // Angled knight-guard pauldrons
    fillPoly(b, [[8 * S, 11 * S], [16 * S, 9 * S], [16 * S, 20 * S], [9 * S, 18 * S]], G3);
    fillPoly(b, [[32 * S, 9 * S], [40 * S, 11 * S], [39 * S, 18 * S], [32 * S, 20 * S]], G1);
    // Broad heroic command torso
    drawBox(b, 15 * S, 11 * S, 18 * S, 16 * S);
    // Regal commander helmet head
    drawBox(b, 19 * S, 5 * S, 10 * S, 7 * S);
    fillRect(b, 20 * S, 8 * S, 8 * S, 2 * S, ACCENT_OPTIC);
    // Gold royal breastplate crest & cockpit core
    fillPoly(b, [[17 * S, 13 * S], [31 * S, 13 * S], [24 * S, 19 * S]], ACCENT_TRIM);
    fillRect(b, 21 * S, 20 * S, 6 * S, 5 * S, G0);
    fillRect(b, 22 * S, 21 * S, 4 * S, 3 * S, ACCENT_OPTIC);
    savePart(b, "body_perisai");
  }

  // 5. BODY: Rimba-S2 Canopy (Awang Zaki — Temburong ranger sniper frame with hood cowl & tall rangefinder)
  {
    const b = new P.Buf(W, H);
    // Tall right-shoulder optical sniper mast
    drawBox(b, 31 * S, 3 * S, 6 * S, 13 * S);
    fillRect(b, 32 * S, 5 * S, 4 * S, 3 * S, ACCENT_OPTIC);
    fillRect(b, 33 * S, 1 * S, 2 * S, 3 * S, ACCENT_TRIM);
    // Asymmetric sloped forest-cloak left shoulder guard
    fillPoly(b, [[9 * S, 12 * S], [17 * S, 9 * S], [18 * S, 21 * S], [10 * S, 21 * S]], G3);
    fillRect(b, 11 * S, 15 * S, 5 * S, 2 * S, ACCENT_TRIM);
    // Agile ranger torso
    fillPoly(b, [[16 * S, 11 * S], [32 * S, 11 * S], [30 * S, 26 * S], [18 * S, 26 * S]], G2);
    // Hooded ranger sensor cowl head
    fillPoly(b, [[18 * S, 6 * S], [24 * S, 4 * S], [30 * S, 6 * S], [30 * S, 11 * S], [18 * S, 11 * S]], G3);
    fillRect(b, 20 * S, 8 * S, 7 * S, 2 * S, ACCENT_OPTIC);
    // Chest range-harness & emerald optic core
    fillRect(b, 18 * S, 14 * S, 12 * S, 2 * S, ACCENT_TRIM);
    fillRect(b, 22 * S, 18 * S, 5 * S, 5 * S, G0);
    fillRect(b, 23 * S, 19 * S, 3 * S, 3 * S, ACCENT_OPTIC);
    savePart(b, "body_rimba");
  }
}

buildHeroChassis(1, "48");
buildHeroChassis(2, "96");
console.log("Generated 5 distinct Hero Keris Frame chassis sprites (10 PNGs at 48x48 & 96x96).");
