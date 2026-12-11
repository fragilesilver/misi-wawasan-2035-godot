#!/usr/bin/env node
// Offline pixel-art asset generator powered by references/codixel/core/pixel.js
// Generates crisp, vibrant Cyber-Kampong Ayer 64x64 isometric tiles, 48x48/96x96 modular mech parts
// (indexed 5-tone grayscale + gold/cyan accent markers for Mali-G31 palette-swap shader),
// 3-layer 320x194 cutaway backdrop, and 96x112 tactical pilot portraits.

const path = require("path");
const fs = require("fs");
const P = require("../references/codixel/core/pixel.js");
const { drawPortraitV11, fillPoly } = require("./art_helpers_v11.cjs");

const GAME_ASSETS = path.join(__dirname, "..", "game", "assets");
const TILES_DIR = path.join(GAME_ASSETS, "tilesets");
const SPRITES_DIR = path.join(GAME_ASSETS, "sprites");
const BACKDROPS_DIR = path.join(GAME_ASSETS, "backdrops");
const PORTRAITS_DIR = path.join(GAME_ASSETS, "portraits");

for (const d of [TILES_DIR, SPRITES_DIR, BACKDROPS_DIR, PORTRAITS_DIR]) {
  fs.mkdirSync(d, { recursive: true });
}

// Color helpers: codixel P.col() expects [r,g,b] or packed P.rgb(r,g,b) — NEVER raw hex strings!
function hexRgb(h) {
  const n = parseInt(h.slice(1), 16);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
}
function C(h) {
  if (typeof h === "number") return h;
  if (Array.isArray(h)) return P.rgb(h[0], h[1], h[2]);
  const [r, g, b] = hexRgb(h);
  return P.rgb(r, g, b);
}

// Geometry helpers: codixel Buf.rect takes (x0, y0, x1, y1, color), NOT (x, y, w, h)!
function fillRect(buf, x, y, w, h, col) {
  if (w <= 0 || h <= 0) return;
  buf.rect(x, y, x + w, y + h, C(col));
}
function fillBlob(buf, cx, cy, r, col) {
  buf.blob(cx, cy, r, C(col));
}

// 5-tone indexed grayscale armor ramp (consumed by mech_palette_swap.gdshader)
const G0 = C("#1A1A1A"); // Shadow
const G1 = C("#4A4A4A"); // Dark
const G2 = C("#828282"); // Base
const G3 = C("#BDBDBD"); // Lit
const G4 = C("#F2F2F2"); // Highlight
const ACCENT_TRIM = C("#E6B84C");  // Gold/Trim marker
const ACCENT_OPTIC = C("#4CE0D2"); // Cyan/Optic marker
const SPARK_ORANGE = C("#FF6B35");
const PURE_WHITE = C("#FFFFFF");

function fillIsoTop(buf, fnColor, yOff = 0) {
  for (let y = 0; y < 32; y++) {
    const half = y < 16 ? (y + 1) * 2 : (32 - y) * 2;
    const x0 = 32 - half;
    const x1 = 32 + half - 1;
    for (let x = x0; x <= x1; x++) {
      const col = fnColor(x, y, x0, x1);
      if (col != null) buf.pset(x, y + yOff, C(col));
    }
  }
}

function fillIsoSkirt(buf, h, fnLeft, fnRight, yOff = 0) {
  for (let row = 0; row < h; row++) {
    for (let dx = 0; dx < 32; dx++) {
      const topY = 16 + Math.floor(dx / 2);
      const y = topY + row + yOff;
      const cL = fnLeft(dx, row);
      if (cL != null) buf.pset(dx, y, C(cL));
      const cR = fnRight(dx, row);
      if (cR != null) buf.pset(63 - dx, y, C(cR));
    }
  }
}

// =========================================================================
// 1. CYBER-KAMPONG AYER ISOMETRIC TILES (64x64)
// =========================================================================
function buildTiles() {
  // 1a. Composite Stilt Walkway
  {
    const b = new P.Buf(64, 64);
    const wood = ["#4A3121", "#69462E", "#8A5E3E", "#AB7952", "#CC9A70"].map(C);
    fillIsoTop(b, (x, y, x0, x1) => {
      const plank = Math.floor((x + y * 2) / 7) % 3;
      const seam = (x + y * 2) % 7 === 0;
      if (x === x0 || x === x1) return "#4CE0D2";
      if (seam) return wood[0];
      const v = 0.45 + plank * 0.18 + (P.noise(x * 0.25, y * 0.25) - 0.5) * 0.16;
      return wood[P.band(Math.max(0, Math.min(1, v)), wood.length, x, y, 0.08)];
    });
    fillIsoSkirt(b, 20,
      (dx, row) => {
        if (row < 4) return row === 0 ? "#AB7952" : "#5A3B26";
        if (dx % 10 === 2 || dx % 10 === 3) return "#3B2618";
        if (row === 10 && dx > 4 && dx < 28) return "#4A3121";
        return null;
      },
      (dx, row) => {
        if (row < 4) return row === 0 ? "#8A5E3E" : "#3E2819";
        if (dx % 10 === 2 || dx % 10 === 3) return "#26180F";
        if (row === 10 && dx > 4 && dx < 28) return "#332014";
        return null;
      }
    );
    P.save(b, path.join(TILES_DIR, "tile_stilt.png"));
  }

  // 1b. Animated Brunei River Water (4-frame 256x64 strip)
  {
    const frames = [];
    const wcols = ["#12263A", "#193854", "#224F73", "#2E6D96", "#4CE0D2"].map(C);
    for (let f = 0; f < 4; f++) {
      const b = new P.Buf(64, 64);
      const phase = (f / 4) * Math.PI * 2;
      fillIsoTop(b, (x, y) => {
        const wave = Math.sin(x * 0.22 + phase) * 0.35 + Math.cos(y * 0.35 - phase) * 0.25;
        const n = P.noise(x * 0.15 + f * 0.5, y * 0.15);
        const v = Math.max(0, Math.min(1, 0.42 + wave * 0.34 + (n - 0.5) * 0.22));
        if (v > 0.78 && (x + f * 3) % 5 === 0) return "#E6B84C";
        return wcols[P.band(v, wcols.length, x, y, 0.12)];
      });
      fillIsoSkirt(b, 16,
        (dx, row) => row < 2 ? "#224F73" : "#0D1D2E",
        (dx, row) => row < 2 ? "#193854" : "#091421"
      );
      frames.push(b);
    }
    P.save(P.pack(frames, { cols: 4, pad: 0 }), path.join(TILES_DIR, "tile_water_sheet.png"));
  }

  // 1c. Elevated Solar-Shingle Rooftop Platform
  {
    const b = new P.Buf(64, 64);
    const roof = ["#1C3352", "#284B78", "#3767A3", "#4F87C7", "#7FB4E8"].map(C);
    fillIsoTop(b, (x, y, x0, x1) => {
      if (x === x0 || x === x1 || y === 0 || y === 31) return "#E6B84C";
      if ((x % 8 === 0) || (y % 4 === 0)) return "#122136";
      const v = 0.45 + (32 - y) / 64 * 0.45;
      return roof[P.band(Math.min(1, v), roof.length, x, y, 0.08)];
    });
    fillIsoSkirt(b, 20,
      (dx, row) => row < 3 ? "#E6B84C" : (dx % 8 < 2 ? "#334155" : "#64748B"),
      (dx, row) => row < 3 ? "#B88424" : (dx % 8 < 2 ? "#1E293B" : "#475569")
    );
    P.save(b, path.join(TILES_DIR, "tile_rooftop.png"));
  }

  // 1d. Hydrology Power Relay Tile (+2 AP Pad)
  {
    const b = new P.Buf(64, 64);
    fillIsoTop(b, (x, y, x0, x1) => {
      const dx = Math.abs(x - 32) / 2;
      const dy = Math.abs(y - 16);
      const dist = dx + dy;
      if (dist < 4) return "#FFFFFF";
      if (dist < 7) return "#6FFFE9";
      if (dist < 9) return "#E6B84C";
      if (dist < 13) return "#224F73";
      if (x === x0 || x === x1) return "#E6B84C";
      return "#142B42";
    });
    fillIsoSkirt(b, 20,
      (dx, row) => row < 3 ? "#4CE0D2" : "#223A57",
      (dx, row) => row < 3 ? "#249EA0" : "#152538"
    );
    P.save(b, path.join(TILES_DIR, "tile_relay.png"));
  }

  // 1e. Reinforced Cyber-Bridge / Bandar Plaza Deck
  {
    const b = new P.Buf(64, 64);
    const steel = ["#313E4F", "#475970", "#647A96", "#8BA1BD", "#B8CBE0"].map(C);
    fillIsoTop(b, (x, y, x0, x1) => {
      if (x <= x0 + 1 || x >= x1 - 1) return ((x + y) % 6 < 3) ? "#E6B84C" : "#232D3B";
      const v = 0.42 + ((x + y) % 4 === 0 ? 0.16 : 0) + (32 - y) / 80;
      return steel[P.band(Math.min(1, v), steel.length, x, y, 0.06)];
    });
    fillIsoSkirt(b, 20,
      (dx, row) => row < 4 ? "#647A96" : "#313E4F",
      (dx, row) => row < 4 ? "#475970" : "#1F2836"
    );
    P.save(b, path.join(TILES_DIR, "tile_bridge.png"));
  }

  // 1f. Golden Civic Pillar Cover Prop (64x64)
  {
    const b = new P.Buf(64, 64);
    fillIsoTop(b, () => "#273447", 32);
    fillRect(b, 22, 12, 20, 34, "#D6C7B2");
    fillRect(b, 22, 12, 8, 34, "#F2E9DC");
    fillRect(b, 35, 12, 7, 34, "#9E8D78");
    fillRect(b, 20, 10, 24, 4, "#E6B84C");
    fillRect(b, 20, 42, 24, 4, "#E6B84C");
    fillBlob(b, 32, 9, 9, "#E6B84C");
    fillBlob(b, 30, 7, 5, "#FFF0B3");
    fillRect(b, 31, 18, 2, 20, "#4CE0D2");
    const out = P.selout(b, C("#FFF0B3"), C("#2A241E"));
    const dst = new P.Buf(64, 64);
    dst.sprite(out, -1, -1);
    P.save(dst, path.join(TILES_DIR, "tile_pillar.png"));
  }
}

// =========================================================================
// 2. MODULAR MECH SPRITE PARTS (48x48 TACTICAL & 96x96 CUTAWAY)
// =========================================================================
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

function buildModularParts(scale, suffix) {
  const S = scale; // 1 for 48x48, 2 for 96x96
  const W = 48 * S, H = 48 * S;
  const savePart = (buf, name) => {
    const out = P.selout(buf, G3, G0);
    const dst = new P.Buf(W, H);
    dst.sprite(out, -1, -1);
    P.save(dst, path.join(SPRITES_DIR, `${name}_${suffix}.png`));
  };

  // LEGS: Biped (Armored thighs, knee guards, shin struts, wide tactical feet)
  {
    const b = new P.Buf(W, H);
    drawBox(b, 15 * S, 26 * S, 7 * S, 11 * S); // Rear leg
    drawBox(b, 13 * S, 36 * S, 10 * S, 5 * S); // Rear foot
    drawBox(b, 25 * S, 27 * S, 8 * S, 12 * S); // Front leg
    drawBox(b, 24 * S, 38 * S, 11 * S, 5 * S); // Front foot
    drawBox(b, 18 * S, 24 * S, 12 * S, 5 * S); // Pelvis armor
    fillRect(b, 27 * S, 31 * S, 4 * S, 3 * S, ACCENT_TRIM); // Knee gold plate
    fillRect(b, 16 * S, 30 * S, 3 * S, 2 * S, ACCENT_TRIM);
    savePart(b, "legs_biped");
  }

  // LEGS: Hover (Perahu-H4 / Echo-Drone wide skirt + bright cyan thruster band)
  {
    const b = new P.Buf(W, H);
    drawBox(b, 12 * S, 26 * S, 24 * S, 9 * S);
    fillRect(b, 10 * S, 33 * S, 28 * S, 5 * S, G1);
    fillRect(b, 13 * S, 38 * S, 22 * S, 3 * S, ACCENT_OPTIC);
    fillRect(b, 15 * S, 29 * S, 18 * S, 2 * S, ACCENT_TRIM);
    savePart(b, "legs_hover");
  }

  // LEGS: Heavy Strider (Besi-IX / Aegis Monolith massive treads & armor plates)
  {
    const b = new P.Buf(W, H);
    drawBox(b, 11 * S, 25 * S, 10 * S, 14 * S);
    drawBox(b, 26 * S, 25 * S, 11 * S, 15 * S);
    drawBox(b, 9 * S, 37 * S, 13 * S, 6 * S);
    drawBox(b, 25 * S, 38 * S, 14 * S, 6 * S);
    drawBox(b, 17 * S, 24 * S, 14 * S, 6 * S);
    fillRect(b, 12 * S, 29 * S, 7 * S, 3 * S, ACCENT_TRIM);
    fillRect(b, 28 * S, 29 * S, 7 * S, 3 * S, ACCENT_TRIM);
    savePart(b, "legs_heavy");
  }

  // LEGS: Broken / Crippled
  {
    const b = new P.Buf(W, H);
    drawBox(b, 14 * S, 30 * S, 9 * S, 8 * S);
    drawBox(b, 24 * S, 33 * S, 10 * S, 7 * S);
    fillRect(b, 18 * S, 29 * S, 11 * S, 4 * S, G0);
    fillRect(b, 25 * S, 31 * S, 4 * S, 3 * S, SPARK_ORANGE);
    savePart(b, "legs_broken");
  }

  // BODY: Keris-01 (Distinct Brunei Wanzer torso, angular cockpit, sensor head & gold crest)
  {
    const b = new P.Buf(W, H);
    drawBox(b, 15 * S, 12 * S, 18 * S, 14 * S); // Broad chest torso
    drawBox(b, 19 * S, 6 * S, 10 * S, 7 * S);   // Armored head turret
    fillRect(b, 22 * S, 8 * S, 6 * S, 3 * S, ACCENT_OPTIC); // Glowing visor
    fillRect(b, 19 * S, 4 * S, 2 * S, 4 * S, ACCENT_TRIM);  // Head antenna
    fillRect(b, 17 * S, 14 * S, 14 * S, 3 * S, ACCENT_TRIM); // Chest Wawasan gold band
    fillRect(b, 20 * S, 19 * S, 8 * S, 5 * S, G1); // Cockpit hatch
    fillRect(b, 22 * S, 20 * S, 4 * S, 2 * S, ACCENT_OPTIC); // Chest core indicator
    savePart(b, "body_keris");
  }

  // BODY: Hantu Isyarat (Alien Obsidian diamond torso + floating halo fins + vertical cyan eye)
  {
    const b = new P.Buf(W, H);
    drawBox(b, 14 * S, 11 * S, 20 * S, 15 * S);
    drawBox(b, 19 * S, 4 * S, 10 * S, 8 * S);
    fillRect(b, 22 * S, 6 * S, 5 * S, 5 * S, ACCENT_OPTIC); // Sentinel optic eye
    fillRect(b, 16 * S, 15 * S, 16 * S, 2 * S, ACCENT_OPTIC);
    fillRect(b, 22 * S, 18 * S, 4 * S, 6 * S, ACCENT_OPTIC);
    fillRect(b, 9 * S, 7 * S, 5 * S, 4 * S, ACCENT_TRIM);  // Floating halo fin L
    fillRect(b, 34 * S, 7 * S, 5 * S, 4 * S, ACCENT_TRIM); // Floating halo fin R
    savePart(b, "body_hantu");
  }

  // BACKPACK: Power / Repair / Sensor
  {
    const b = new P.Buf(W, H);
    drawBox(b, 8 * S, 12 * S, 8 * S, 13 * S);
    fillRect(b, 10 * S, 7 * S, 2 * S, 6 * S, ACCENT_OPTIC);
    fillRect(b, 9 * S, 22 * S, 6 * S, 3 * S, ACCENT_TRIM);
    savePart(b, "backpack_std");
  }

  // RIGHT/NEAR ARM: Assault Rifle
  {
    const b = new P.Buf(W, H);
    drawBox(b, 12 * S, 13 * S, 8 * S, 11 * S); // Shoulder pauldron + forearm
    fillRect(b, 18 * S, 19 * S, 22 * S, 5 * S, G1); // Rifle body + barrel
    fillRect(b, 20 * S, 19 * S, 16 * S, 2 * S, G3);
    fillRect(b, 37 * S, 19 * S, 4 * S, 3 * S, ACCENT_TRIM); // Muzzle tip
    savePart(b, "arm_rifle");
  }

  // RIGHT/NEAR ARM: Scattergun / Shotgun
  {
    const b = new P.Buf(W, H);
    drawBox(b, 12 * S, 13 * S, 8 * S, 11 * S);
    fillRect(b, 18 * S, 18 * S, 18 * S, 7 * S, G1);
    fillRect(b, 20 * S, 19 * S, 12 * S, 2 * S, G3);
    fillRect(b, 33 * S, 18 * S, 4 * S, 6 * S, ACCENT_TRIM);
    savePart(b, "arm_shotgun");
  }

  // RIGHT/NEAR ARM: Vibro-Keris Melee Blade (authentic wavy Malay Keris silhouette!)
  {
    const b = new P.Buf(W, H);
    drawBox(b, 12 * S, 13 * S, 8 * S, 11 * S);
    fillRect(b, 19 * S, 18 * S, 4 * S, 6 * S, G1); // Hilt guard
    fillPoly(b, [
      [23 * S, 18 * S], [29 * S, 16 * S], [35 * S, 20 * S], [43 * S, 17 * S],
      [45 * S, 19 * S], [35 * S, 23 * S], [29 * S, 19 * S], [23 * S, 22 * S]
    ], ACCENT_TRIM);
    fillRect(b, 25 * S, 18 * S, 14 * S, 1 * S, PURE_WHITE);
    fillRect(b, 41 * S, 18 * S, 4 * S, 2 * S, ACCENT_OPTIC);
    savePart(b, "arm_melee");
  }

  // RIGHT/NEAR ARM: Petir EMP Emitter
  {
    const b = new P.Buf(W, H);
    drawBox(b, 12 * S, 13 * S, 8 * S, 11 * S);
    drawBox(b, 18 * S, 17 * S, 16 * S, 8 * S);
    fillRect(b, 22 * S, 19 * S, 14 * S, 4 * S, ACCENT_OPTIC);
    fillRect(b, 34 * S, 16 * S, 4 * S, 9 * S, ACCENT_OPTIC);
    savePart(b, "arm_emp");
  }

  // LEFT/FAR ARM: Shield
  {
    const b = new P.Buf(W, H);
    drawBox(b, 30 * S, 13 * S, 9 * S, 18 * S);
    fillRect(b, 32 * S, 15 * S, 5 * S, 14 * S, ACCENT_TRIM);
    fillRect(b, 33 * S, 18 * S, 3 * S, 8 * S, ACCENT_OPTIC);
    savePart(b, "arm_shield");
  }

  // BROKEN ARM STUMP
  {
    const b = new P.Buf(W, H);
    drawBox(b, 14 * S, 14 * S, 6 * S, 6 * S);
    fillRect(b, 18 * S, 18 * S, 4 * S, 3 * S, SPARK_ORANGE);
    savePart(b, "arm_broken");
  }
}

// =========================================================================
// 3. CYBER-KAMPONG AYER 3-LAYER CUTAWAY BACKDROP (320x194)
// =========================================================================
function buildCutawayBackdrop() {
  {
    const b = new P.Buf(320, 194);
    P.sky(b, { cols: ["#0C1829", "#162C47", "#23476B", "#3B6C8F", "#6FA0B8", "#D4A359"].map(hexRgb), y0: 0, y1: 120 });
    P.clouds(b, { base: 85, h: 32, t: 0, T: 1, cols: ["#23476B", "#4B7A99", "#C9A56E", "#F5DFA6"].map(hexRgb), seed: 2035, amount: 0.52, haze: 0.2, hazeCol: hexRgb("#6FA0B8") });
    for (let y = 120; y < 194; y++) {
      for (let x = 0; x < 320; x++) {
        const w = Math.sin(x * 0.1 + y * 0.4) * 0.25;
        b.pset(x, y, C(w > 0.1 ? "#1B3B5A" : "#10253B"));
      }
    }
    P.save(b, path.join(BACKDROPS_DIR, "kampong_ayer_sky.png"));
  }

  {
    const b = new P.Buf(320, 194);
    // Distant Golden Dome Mosque landmark
    fillBlob(b, 95, 92, 18, "#C98A2B");
    fillBlob(b, 91, 88, 10, "#F5D06B");
    fillRect(b, 74, 96, 42, 24, "#33475E");
    fillRect(b, 70, 78, 5, 42, "#465F7D");
    fillRect(b, 118, 78, 5, 42, "#465F7D");
    fillBlob(b, 72, 77, 4, "#E6B84C");
    fillBlob(b, 120, 77, 4, "#E6B84C");

    // Cyber-Kampong Ayer stilt houses across horizon
    const houses = [
      [12, 98, 28, 18], [44, 102, 24, 14], [134, 96, 32, 20],
      [172, 100, 26, 16], [206, 94, 34, 22], [248, 99, 28, 17], [282, 97, 30, 19]
    ];
    for (const [hx, hy, hw, hh] of houses) {
      fillRect(b, hx, hy, hw, hh, "#24374F");
      fillRect(b, hx - 2, hy - 3, hw + 4, 4, "#365780");
      fillRect(b, hx, hy - 5, hw, 2, "#E6B84C");
      for (let wx = hx + 4; wx < hx + hw - 5; wx += 7) {
        fillRect(b, wx, hy + 5, 4, 5, (wx % 2 === 0) ? "#FFD166" : "#4CE0D2");
      }
      fillRect(b, hx, hy + hh - 2, hw, 1, "#4CE0D2");
      for (let sx = hx + 2; sx < hx + hw; sx += 7) {
        fillRect(b, sx, hy + hh, 2, 14, "#162436");
      }
    }
    P.reflect(b, { y0: 120, y1: 158, t: 0.3, T: 1, cols: ["#193452", "#11253B", "#0B1929"].map(hexRgb), keep: 0.62, falloff: 0.7, squash: 0.75 });
    P.save(b, path.join(BACKDROPS_DIR, "kampong_ayer_mid.png"));
  }

  {
    const b = new P.Buf(320, 48);
    for (let y = 0; y < 48; y++) {
      for (let x = 0; x < 320; x++) {
        if (y < 2) b.pset(x, y, C("#4CE0D2"));
        else if (y < 4) b.pset(x, y, C("#E6B84C"));
        else if (y < 26) {
          const plank = (x % 16 === 0) || (y === 14);
          b.pset(x, y, C(plank ? "#3E281A" : ((x + y) % 5 === 0 ? "#8A5E3E" : "#6E4930")));
        } else {
          b.pset(x, y, C((x % 24 < 4) ? "#2E1D12" : "#0F1E30"));
        }
      }
    }
    P.save(b, path.join(BACKDROPS_DIR, "kampong_ayer_ground.png"));
  }
}

// =========================================================================
// 4. TACTICAL PILOT PORTRAITS (96x112 PS1 ANIME-TACTICAL BUSTS)
// =========================================================================
function buildPortrait(filename, cfg) {
  P.save(drawPortraitV11(cfg), path.join(PORTRAITS_DIR, filename));
}

buildTiles();
buildModularParts(1, "48");
buildModularParts(2, "96");
buildCutawayBackdrop();

buildPortrait("portrait_hadi.png", {
  suit: "#3B4B61", suitLit: "#64748B", suitDark: "#1E293B", inner: "#0F172A",
  accent: "#E6B84C", skin: "#D9A077", skinLit: "#E8B792", skinDark: "#A87451",
  hair: "#1B1B22", hairLit: "#3F4657", hairDark: "#0F0F14", eyes: "#1F2937", hijab: false, glasses: false
});
buildPortrait("portrait_nura.png", {
  suit: "#165A66", suitLit: "#249399", suitDark: "#0D2B33", inner: "#091826",
  accent: "#FF7B54", skin: "#D49B72", skinLit: "#E6B38E", skinDark: "#9E6D4B",
  hair: "#1E3A5F", hairLit: "#3B659C", hairDark: "#102138", eyes: "#1F2937", hijab: true, glasses: false
});
buildPortrait("portrait_meiling.png", {
  suit: "#739B8F", suitLit: "#B7D3C6", suitDark: "#3A5A53", inner: "#1A2A28",
  accent: "#5EEAD4", skin: "#F0C9AC", skinLit: "#FAE0CC", skinDark: "#C79E80",
  hair: "#1B1A24", hairLit: "#423E59", hairDark: "#0D0C14", eyes: "#1E293B", hijab: false, glasses: true, longHair: true
});
buildPortrait("portrait_hantu.png", {
  suit: "#21153B", suitLit: "#3D2466", suitDark: "#0C0818", inner: "#0C0818",
  accent: "#6FFFE9", skin: "#21153B", skinLit: "#3D2466", skinDark: "#0C0818",
  hair: "#0C0818", hairDark: "#0C0818", eyes: "#6FFFE9", isHantu: true
});

console.log("FIXED codixel base assets generated successfully!");
