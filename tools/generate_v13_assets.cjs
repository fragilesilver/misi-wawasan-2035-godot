#!/usr/bin/env node
// v1.3.0 Asset Generator powered by references/codixel/core/pixel.js
// Generates:
//  1) 4 distinct enemy chassis silhouettes (48x48 tactical + 96x96 cutaway = 8 PNGs):
//     body_meridian, body_strider, body_monolith, body_prime
//  2) PortMaster / muOS launcher storefront art:
//     packaging/portmaster/misiwawasan2035/cover.png (320x420)
//     packaging/portmaster/misiwawasan2035/screenshot.png (640x480)

const path = require("path");
const fs = require("fs");
const P = require("../references/codixel/core/pixel.js");
const { C, fillRect, fillBlob, fillPoly } = require("./art_helpers_v11.cjs");

const ROOT = path.join(__dirname, "..");
const SPRITES_DIR = path.join(ROOT, "game", "assets", "sprites");
const PM_DIR = path.join(ROOT, "packaging", "portmaster", "misiwawasan2035");

fs.mkdirSync(SPRITES_DIR, { recursive: true });
fs.mkdirSync(PM_DIR, { recursive: true });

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

function buildEnemyChassis(scale, suffix) {
  const S = scale;
  const W = 48 * S, H = 48 * S;
  const savePart = (buf, name) => {
    const out = P.selout(buf, G3, G0);
    const dst = new P.Buf(W, H);
    dst.sprite(out, -1, -1);
    P.save(dst, path.join(SPRITES_DIR, `${name}_${suffix}.png`));
  };

  // 1. BODY: Meridian Dynamics Talon-M5/M7 (Sleek angular aero-chassis + swept shoulder wings)
  {
    const b = new P.Buf(W, H);
    // Swept shoulder aero-cowls
    fillPoly(b, [[9 * S, 11 * S], [18 * S, 10 * S], [18 * S, 18 * S], [12 * S, 17 * S]], G3);
    fillPoly(b, [[30 * S, 10 * S], [39 * S, 11 * S], [36 * S, 17 * S], [30 * S, 18 * S]], G1);
    // Narrow V-tapered corporate interceptor torso
    fillPoly(b, [[14 * S, 12 * S], [34 * S, 12 * S], [30 * S, 26 * S], [18 * S, 26 * S]], G2);
    fillPoly(b, [[14 * S, 12 * S], [23 * S, 12 * S], [21 * S, 25 * S], [18 * S, 25 * S]], G3);
    // Aggressive wedge head & sweeping visor
    fillPoly(b, [[18 * S, 6 * S], [30 * S, 6 * S], [32 * S, 12 * S], [16 * S, 12 * S]], G3);
    fillRect(b, 20 * S, 8 * S, 10 * S, 2 * S, ACCENT_OPTIC);
    // Dual blade antennae + diagonal gold trim chevron
    fillRect(b, 17 * S, 3 * S, 2 * S, 5 * S, ACCENT_TRIM);
    fillRect(b, 29 * S, 3 * S, 2 * S, 5 * S, ACCENT_TRIM);
    fillRect(b, 17 * S, 15 * S, 14 * S, 2 * S, ACCENT_TRIM);
    fillRect(b, 20 * S, 19 * S, 8 * S, 4 * S, G1);
    fillRect(b, 22 * S, 20 * S, 4 * S, 2 * S, ACCENT_OPTIC);
    savePart(b, "body_meridian");
  }

  // 2. BODY: Signal Strider (Asymmetric sniper frame with tall rangefinder mast)
  {
    const b = new P.Buf(W, H);
    // Tall left-shoulder optical rangefinder mast
    drawBox(b, 12 * S, 3 * S, 6 * S, 14 * S);
    fillRect(b, 13 * S, 5 * S, 4 * S, 4 * S, ACCENT_OPTIC);
    fillRect(b, 14 * S, 1 * S, 2 * S, 3 * S, ACCENT_TRIM);
    // Slim high-mobility sniper torso
    drawBox(b, 17 * S, 11 * S, 15 * S, 15 * S);
    // Compact asymmetric sensor head
    drawBox(b, 21 * S, 6 * S, 9 * S, 6 * S);
    fillRect(b, 23 * S, 8 * S, 6 * S, 2 * S, ACCENT_OPTIC);
    // Stabilizer fin + gold calibration stripes
    fillPoly(b, [[32 * S, 10 * S], [37 * S, 7 * S], [35 * S, 18 * S], [32 * S, 18 * S]], G1);
    fillRect(b, 19 * S, 15 * S, 11 * S, 2 * S, ACCENT_TRIM);
    fillRect(b, 22 * S, 19 * S, 5 * S, 4 * S, G0);
    fillRect(b, 23 * S, 20 * S, 3 * S, 2 * S, ACCENT_OPTIC);
    savePart(b, "body_strider");
  }

  // 3. BODY: Aegis Monolith (Wide armored fortress torso + massive pauldrons + hex core)
  {
    const b = new P.Buf(W, H);
    // Heavy fortress pauldrons
    drawBox(b, 8 * S, 10 * S, 9 * S, 12 * S);
    drawBox(b, 31 * S, 10 * S, 9 * S, 12 * S);
    // Massive broad bastion torso
    drawBox(b, 13 * S, 11 * S, 22 * S, 16 * S);
    // Recessed dome sensor head
    drawBox(b, 18 * S, 6 * S, 12 * S, 6 * S);
    fillRect(b, 20 * S, 8 * S, 8 * S, 2 * S, ACCENT_OPTIC);
    // Hexagonal shield core emitter on chest
    fillPoly(b, [[20 * S, 15 * S], [28 * S, 15 * S], [30 * S, 19 * S], [28 * S, 23 * S], [20 * S, 23 * S], [18 * S, 19 * S]], G0);
    fillPoly(b, [[21 * S, 16 * S], [27 * S, 16 * S], [28 * S, 19 * S], [27 * S, 22 * S], [21 * S, 22 * S], [20 * S, 19 * S]], ACCENT_OPTIC);
    fillRect(b, 10 * S, 13 * S, 5 * S, 3 * S, ACCENT_TRIM);
    fillRect(b, 33 * S, 13 * S, 5 * S, 3 * S, ACCENT_TRIM);
    savePart(b, "body_monolith");
  }

  // 4. BODY: Prime Conductor Suara Pertama (Crowned apex chassis + floating harmonic fins)
  {
    const b = new P.Buf(W, H);
    // Floating harmonic dorsal resonance fins (left & right wing halo)
    fillPoly(b, [[5 * S, 5 * S], [12 * S, 9 * S], [13 * S, 20 * S], [7 * S, 16 * S]], G3);
    fillPoly(b, [[43 * S, 5 * S], [36 * S, 9 * S], [35 * S, 20 * S], [41 * S, 16 * S]], G1);
    fillRect(b, 7 * S, 8 * S, 3 * S, 8 * S, ACCENT_OPTIC);
    fillRect(b, 38 * S, 8 * S, 3 * S, 8 * S, ACCENT_OPTIC);
    // Regal armored spire torso
    fillPoly(b, [[14 * S, 11 * S], [34 * S, 11 * S], [31 * S, 26 * S], [17 * S, 26 * S]], G2);
    fillPoly(b, [[14 * S, 11 * S], [24 * S, 11 * S], [23 * S, 26 * S], [17 * S, 26 * S]], G3);
    // Crowned apex sentinel spire head
    fillPoly(b, [[19 * S, 11 * S], [24 * S, 1 * S], [29 * S, 11 * S]], G4);
    fillRect(b, 22 * S, 5 * S, 4 * S, 6 * S, ACCENT_OPTIC);
    // Gold filigree collar & glowing harmonic resonator core
    fillRect(b, 15 * S, 13 * S, 18 * S, 2 * S, ACCENT_TRIM);
    fillRect(b, 20 * S, 17 * S, 8 * S, 7 * S, G0);
    fillRect(b, 21 * S, 18 * S, 6 * S, 5 * S, ACCENT_OPTIC);
    fillRect(b, 23 * S, 19 * S, 2 * S, 3 * S, G4);
    savePart(b, "body_prime");
  }
}

// Crisp 5x7 pixel bitmap font for PortMaster cover.png title lettering
const FONT_5X7 = {
  A: ["01110","10001","10001","11111","10001","10001","10001"],
  B: ["11110","10001","10001","11110","10001","10001","11110"],
  C: ["01111","10000","10000","10000","10000","10000","01111"],
  D: ["11110","10001","10001","10001","10001","10001","11110"],
  E: ["11111","10000","10000","11110","10000","10000","11111"],
  F: ["11111","10000","10000","11110","10000","10000","10000"],
  G: ["01111","10000","10000","10111","10001","10001","01110"],
  H: ["10001","10001","10001","11111","10001","10001","10001"],
  I: ["11111","00100","00100","00100","00100","00100","11111"],
  L: ["10000","10000","10000","10000","10000","10000","11111"],
  M: ["10001","11011","10101","10101","10001","10001","10001"],
  N: ["10001","11001","10101","10011","10001","10001","10001"],
  O: ["01110","10001","10001","10001","10001","10001","01110"],
  P: ["11110","10001","10001","11110","10000","10000","10000"],
  R: ["11110","10001","10001","11110","10100","10010","10001"],
  S: ["01111","10000","10000","01110","00001","00001","11110"],
  T: ["11111","00100","00100","00100","00100","00100","00100"],
  U: ["10001","10001","10001","10001","10001","10001","01110"],
  V: ["10001","10001","10001","10001","01010","01010","00100"],
  W: ["10001","10001","10001","10101","10101","11011","10001"],
  "0": ["01110","10011","10101","10101","11001","10001","01110"],
  "2": ["01110","10001","00001","00110","01000","10000","11111"],
  "3": ["11110","00001","00001","01110","00001","00001","11110"],
  "5": ["11111","10000","11110","00001","00001","10001","01110"],
  " ": ["00000","00000","00000","00000","00000","00000","00000"],
  "-": ["00000","00000","00000","11111","00000","00000","00000"],
};

function drawPixelText(b, text, cx, y, scale, col, shadowCol) {
  const s = text.toUpperCase();
  const totalW = s.length * 6 * scale - scale;
  let x = Math.floor(cx - totalW / 2);
  for (const ch of s) {
    const g = FONT_5X7[ch] || FONT_5X7[" "];
    for (let r = 0; r < 7; r++) {
      for (let c = 0; c < 5; c++) {
        if (g[r][c] === "1") {
          if (shadowCol) fillRect(b, x + c * scale + scale, y + r * scale + scale, scale, scale, shadowCol);
          fillRect(b, x + c * scale, y + r * scale, scale, scale, col);
        }
      }
    }
    x += 6 * scale;
  }
}

function buildPortMasterArt() {
  // 1. cover.png (320x420 PortMaster / muOS box art)
  {
    const W = 320, H = 420;
    const b = new P.Buf(W, H);

    // Equatorial dawn sky gradient (deep royal navy -> teal horizon -> warm amber sunrise)
    for (let y = 0; y < H; y++) {
      let col = "#0B1220";
      if (y < 90) col = "#0B162C";
      else if (y < 150) col = "#122645";
      else if (y < 210) col = "#1A3B5C";
      else if (y < 255) col = "#255B73";
      else if (y < 285) col = "#C48A3B";
      else if (y < 305) col = "#E6B84C";
      else col = y % 6 < 2 ? "#16334D" : "#0F2438"; // Brunei river reflection
      fillRect(b, 0, y, W, 1, col);
    }

    // Distant Bandar Seri Begawan cyber-towers & Golden Domes silhouette
    fillRect(b, 14, 195, 28, 110, "#102038");
    fillRect(b, 48, 175, 24, 130, "#132642");
    fillRect(b, 248, 180, 26, 125, "#132642");
    fillRect(b, 278, 200, 30, 105, "#102038");
    // Golden mosque domes left & right
    fillBlob(b, 62, 242, 22, "#E6B84C");
    fillBlob(b, 58, 236, 12, "#FFF0B3");
    fillRect(b, 40, 242, 44, 62, "#1A2E47");
    fillBlob(b, 258, 248, 18, "#E6B84C");
    fillBlob(b, 254, 244, 9, "#FFF0B3");
    fillRect(b, 240, 248, 36, 56, "#1A2E47");

    // Kampong Ayer stilt village foreground band
    fillRect(b, 0, 296, W, 8, "#5A3B26");
    for (let sx = 10; sx < W; sx += 22) {
      fillRect(b, sx, 304, 4, 34, "#3B2618");
    }
    // Glowing cyan water reflections
    for (let ry = 315; ry < 410; ry += 10) {
      fillRect(b, 28 + ((ry * 7) % 60), ry, 42, 2, "#4CE0D2");
      fillRect(b, 190 + ((ry * 5) % 50), ry + 4, 52, 2, "#E6B84C");
    }

    // Heroic Keris-01 Tactical Mech centerpiece silhouette (Teal / White / Wawasan Gold)
    // Broad shoulders & torso
    fillPoly(b, [[96, 200], [224, 200], [206, 306], [114, 306]], "#245C73");
    fillPoly(b, [[96, 200], [160, 200], [156, 306], [114, 306]], "#3B8EA5");
    fillPoly(b, [[160, 200], [224, 200], [206, 306], [156, 306]], "#183C4F");
    // Shoulder pauldrons
    fillRect(b, 68, 190, 40, 52, "#E2E8F0");
    fillRect(b, 68, 190, 16, 52, "#FFFFFF");
    fillRect(b, 72, 202, 32, 8, "#E6B84C");
    fillRect(b, 212, 190, 40, 52, "#94A3B8");
    fillRect(b, 216, 202, 32, 8, "#E6B84C");
    // Armored head turret & glowing cyan visor
    fillRect(b, 126, 146, 68, 54, "#CBD5E1");
    fillRect(b, 126, 146, 26, 54, "#F8FAFC");
    fillRect(b, 134, 164, 52, 14, "#0B1220");
    fillRect(b, 138, 167, 44, 8, "#4CE0D2");
    fillRect(b, 142, 168, 22, 4, "#FFFFFF");
    // Wawasan gold crest & dual antennae
    fillPoly(b, [[146, 146], [160, 124], [174, 146]], "#E6B84C");
    fillRect(b, 126, 118, 6, 32, "#E6B84C");
    // Chest gold chevron & glowing cyan core
    fillPoly(b, [[116, 222], [204, 222], [190, 240], [130, 240]], "#E6B84C");
    fillRect(b, 142, 252, 36, 28, "#0F172A");
    fillRect(b, 148, 258, 24, 16, "#4CE0D2");
    fillRect(b, 154, 261, 12, 6, "#FFFFFF");
    // Glowing Wavy Vibro-Keris blade held diagonally across lower right
    fillPoly(b, [[210, 290], [278, 152], [292, 158], [228, 304]], "#4CE0D2");
    fillPoly(b, [[216, 290], [280, 158], [286, 161], [224, 296]], "#FFFFFF");
    fillRect(b, 204, 288, 32, 10, "#E6B84C");

    // Framed Title Banner at Top & Tagline at Bottom
    fillRect(b, 12, 16, W - 24, 90, "#0B1220");
    fillRect(b, 12, 16, W - 24, 3, "#E6B84C");
    fillRect(b, 12, 103, W - 24, 3, "#E6B84C");
    fillRect(b, 12, 16, 3, 90, "#E6B84C");
    fillRect(b, W - 15, 16, 3, 90, "#E6B84C");

    drawPixelText(b, "MISI", W / 2, 28, 3, "#FFF0B3", "#7C4D00");
    drawPixelText(b, "WAWASAN", W / 2, 54, 3, "#E6B84C", "#5C3700");
    drawPixelText(b, "2035", W / 2, 82, 2, "#4CE0D2", "#0D3B4C");

    fillRect(b, 16, 358, W - 32, 44, "#0B1220");
    fillRect(b, 16, 358, W - 32, 2, "#4CE0D2");
    fillRect(b, 16, 400, W - 32, 2, "#4CE0D2");
    drawPixelText(b, "BRUNEI TACTICAL", W / 2, 366, 2, "#F1F5F9", "#08101C");
    drawPixelText(b, "MECH RPG", W / 2, 384, 2, "#E6B84C", "#08101C");

    P.save(b, path.join(PM_DIR, "cover.png"));
  }

  // 2. screenshot.png (640x480 tactical battle preview card for PortMaster)
  {
    const W = 640, H = 480;
    const b = new P.Buf(W, H);
    fillRect(b, 0, 0, W, H, "#0B1220");
    // Top HUD bar
    fillRect(b, 0, 0, W, 28, "#162238");
    fillRect(b, 0, 27, W, 2, "#E6B84C");
    drawPixelText(b, "MISI WAWASAN 2035 - KAMPONG AYER", 320, 8, 2, "#E6B84C", "#080D17");

    // Isometric tactical diamond arena
    for (let gy = 0; gy < 8; gy++) {
      for (let gx = 0; gx < 8; gx++) {
        const cx = 320 + (gx - gy) * 32;
        const cy = 96 + (gx + gy) * 16;
        const isWater = (gx === 0 || gy === 0 || gx === 7 || gy === 7);
        const isRelay = (gx === 3 && gy === 3) || (gx === 4 && gy === 4);
        const col = isRelay ? "#4CE0D2" : (isWater ? "#193854" : ((gx + gy) % 2 === 0 ? "#8A5E3E" : "#69462E"));
        fillPoly(b, [[cx, cy], [cx + 30, cy + 15], [cx, cy + 30], [cx - 30, cy + 15]], col);
        if (isRelay) {
          fillPoly(b, [[cx, cy + 5], [cx + 18, cy + 15], [cx, cy + 25], [cx - 18, cy + 15]], "#E6B84C");
        }
      }
    }
    // Squad mechs (teal/gold) vs Hantu mechs (violet/crimson)
    for (const [mx, my, col, visor] of [
      [256, 226, "#3B8EA5", "#4CE0D2"],
      [288, 242, "#22C55E", "#4CE0D2"],
      [352, 162, "#6D28D9", "#FF4D5A"],
      [384, 178, "#581C87", "#A855F7"],
    ]) {
      fillRect(b, mx - 10, my - 26, 20, 22, col);
      fillRect(b, mx - 6, my - 34, 12, 9, "#E2E8F0");
      fillRect(b, mx - 4, my - 31, 8, 3, visor);
      fillRect(b, mx - 12, my + 2, 24, 4, visor);
    }

    // Bottom dual tactical HUD panels
    fillRect(b, 12, 356, 296, 108, "#0F1A2E");
    fillRect(b, 12, 356, 296, 2, "#E6B84C");
    fillRect(b, 332, 356, 296, 108, "#0F1A2E");
    fillRect(b, 332, 356, 296, 2, "#4CE0D2");
    drawPixelText(b, "ENGGANG-1", 160, 376, 2, "#4CE0D2", "#080D17");
    drawPixelText(b, "KERIS-01 MK2", 160, 404, 2, "#F1F5F9", "#080D17");
    drawPixelText(b, "4-PART MECH", 480, 376, 2, "#E6B84C", "#080D17");
    drawPixelText(b, "640X480 H700", 480, 404, 2, "#4CE0D2", "#080D17");

    P.save(b, path.join(PM_DIR, "screenshot.png"));
  }
}

buildEnemyChassis(1, "48");
buildEnemyChassis(2, "96");
buildPortMasterArt();
console.log("v1.3.0 enemy chassis sprites (8 PNGs) + PortMaster storefront art (cover.png, screenshot.png) generated cleanly.");
