#!/usr/bin/env node
// Phase 4 Full-Campaign Asset Expansion powered by references/codixel/core/pixel.js
// Fixed C(hex) color conversion and fillRect(x,y,w,h) coordinates for crisp 640x480 visuals.

const path = require("path");
const P = require("../references/codixel/core/pixel.js");
const { drawPortraitV11 } = require("./art_helpers_v11.cjs");

const GAME_ASSETS = path.join(__dirname, "..", "game", "assets");
const TILES_DIR = path.join(GAME_ASSETS, "tilesets");
const SPRITES_DIR = path.join(GAME_ASSETS, "sprites");
const BACKDROPS_DIR = path.join(GAME_ASSETS, "backdrops");
const PORTRAITS_DIR = path.join(GAME_ASSETS, "portraits");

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
function fillRect(buf, x, y, w, h, col) {
  if (w <= 0 || h <= 0) return;
  buf.rect(x, y, x + w, y + h, C(col));
}
function fillBlob(buf, cx, cy, r, col) {
  buf.blob(cx, cy, r, C(col));
}
function fillRing(buf, cx, cy, r, w, col) {
  buf.ring(cx, cy, r, w, C(col));
}

const G0 = C("#1A1A1A"), G1 = C("#4A4A4A"), G2 = C("#828282"), G3 = C("#BDBDBD"), G4 = C("#F2F2F2");
const ACCENT_TRIM = C("#E6B84C"), ACCENT_OPTIC = C("#4CE0D2");

function fillIsoTop(buf, fnColor, yOff = 0) {
  for (let y = 0; y < 32; y++) {
    const half = y < 16 ? (y + 1) * 2 : (32 - y) * 2;
    const x0 = 32 - half, x1 = 32 + half - 1;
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

function drawBox(b, x, y, w, h) {
  fillRect(b, x, y, w, h, G2);
  if (w >= 4) {
    fillRect(b, x, y, Math.max(1, Math.floor(w * 0.35)), h, G3);
    fillRect(b, x + w - Math.max(1, Math.floor(w * 0.25)), y, Math.max(1, Math.floor(w * 0.25)), h, G1);
  }
  fillRect(b, x, y, w, Math.max(1, Math.floor(h * 0.2)), G4);
  fillRect(b, x, y + h - 1, w, 1, G0);
}

// 1. EXTRA DISTRICT TILES
function buildExtraTiles() {
  {
    const b = new P.Buf(64, 64);
    const cols = ["#21382E", "#2F5243", "#40705B", "#589177", "#7AB397"].map(C);
    fillIsoTop(b, (x, y) => {
      const n = P.noise(x * 0.2, y * 0.2);
      if ((x * 3 + y * 5) % 17 === 0) return "#59483B";
      return cols[P.band(Math.max(0, Math.min(1, n)), cols.length, x, y, 0.1)];
    });
    fillIsoSkirt(b, 18, () => "#264034", () => "#192B23");
    P.save(b, path.join(TILES_DIR, "tile_mangrove.png"));
  }

  {
    const b = new P.Buf(64, 64);
    fillIsoTop(b, (x, y, x0, x1) => {
      if (x <= x0 + 1 || x >= x1 - 1) return ((x + y) % 8 < 4) ? "#E88D2A" : "#1E242E";
      if ((x + y) % 4 === 0) return "#364354";
      return "#5A6B80";
    });
    fillIsoSkirt(b, 20,
      (dx, row) => row < 4 ? "#A85032" : "#364354",
      (dx, row) => row < 4 ? "#753520" : "#1E2733"
    );
    P.save(b, path.join(TILES_DIR, "tile_steel.png"));
  }

  {
    const b = new P.Buf(64, 64);
    fillIsoTop(b, () => "#364354", 32);
    fillRect(b, 14, 14, 36, 18, "#5A6B80");
    fillRect(b, 16, 16, 32, 6, "#5EEAD4");
    fillRect(b, 16, 17, 32, 2, "#FFFFFF");
    fillRect(b, 14, 24, 36, 8, "#364354");
    fillRect(b, 12, 12, 6, 22, "#E88D2A");
    fillRect(b, 46, 12, 6, 22, "#E88D2A");
    const out = P.selout(b, C("#5EEAD4"), C("#1A202C"));
    const dst = new P.Buf(64, 64);
    dst.sprite(out, -1, -1);
    P.save(dst, path.join(TILES_DIR, "tile_pipeline.png"));
  }

  {
    const b = new P.Buf(64, 64);
    const cols = ["#5C422E", "#7D5A3E", "#996E4C", "#B5855E"].map(C);
    fillIsoTop(b, (x, y, x0, x1) => {
      if (x === x0 || x === x1) return "#80FFDB";
      if (y % 4 === 0) return "#2D6A4F";
      return cols[Math.abs(x + y) % cols.length];
    });
    fillIsoSkirt(b, 20,
      (dx, row) => row < 3 ? "#996E4C" : (dx % 12 === 0 ? "#40916C" : null),
      (dx, row) => row < 3 ? "#6E4D34" : (dx % 12 === 0 ? "#2D6A4F" : null)
    );
    P.save(b, path.join(TILES_DIR, "tile_canopy.png"));
  }

  {
    const b = new P.Buf(64, 64);
    fillIsoTop(b, (x, y, x0, x1) => {
      if (x === x0 || x === x1) return "#80FFDB";
      if ((x - y) % 8 === 0 || (x + y) % 8 === 0) return "#52B788";
      return "#245741";
    });
    fillIsoSkirt(b, 18, () => "#40916C", () => "#1B4332");
    P.save(b, path.join(TILES_DIR, "tile_biodome.png"));
  }
}

// 2. EXTRA WEAPON ARMS
function buildExtraWeapons(scale, suffix) {
  const S = scale, W = 48 * S, H = 48 * S;
  const savePart = (buf, name) => {
    const out = P.selout(buf, G3, G0);
    const dst = new P.Buf(W, H);
    dst.sprite(out, -1, -1);
    P.save(dst, path.join(SPRITES_DIR, `${name}_${suffix}.png`));
  };

  {
    const b = new P.Buf(W, H);
    drawBox(b, 12 * S, 13 * S, 8 * S, 11 * S);
    fillRect(b, 18 * S, 18 * S, 26 * S, 5 * S, G1);
    fillRect(b, 20 * S, 18 * S, 22 * S, 2 * S, G4);
    fillRect(b, 22 * S, 20 * S, 18 * S, 2 * S, ACCENT_OPTIC);
    fillRect(b, 42 * S, 17 * S, 3 * S, 7 * S, ACCENT_TRIM);
    savePart(b, "arm_railgun");
  }

  {
    const b = new P.Buf(W, H);
    drawBox(b, 12 * S, 13 * S, 8 * S, 11 * S);
    drawBox(b, 14 * S, 6 * S, 15 * S, 10 * S);
    fillRect(b, 26 * S, 8 * S, 3 * S, 3 * S, ACCENT_TRIM);
    fillRect(b, 26 * S, 12 * S, 3 * S, 3 * S, ACCENT_TRIM);
    savePart(b, "arm_missile");
  }
}

// 3. THREE ADDITIONAL DISTRICT CUTAWAY BACKDROPS
function buildDistrictBackdrops() {
  // TUTONG
  {
    const sky = new P.Buf(320, 194);
    P.sky(sky, { cols: ["#1A242F", "#2B3C4D", "#4A6173", "#6E8596", "#9DB0BD"].map(hexRgb), y0: 0, y1: 120 });
    P.clouds(sky, { base: 92, h: 28, t: 0, T: 1, cols: ["#4A6173", "#6E8596", "#9DB0BD", "#C5D4DE"].map(hexRgb), seed: 101, amount: 0.6 });
    for (let y = 120; y < 194; y++) for (let x = 0; x < 320; x++) sky.pset(x, y, C(y % 3 === 0 ? "#1C242E" : "#141B24"));
    P.save(sky, path.join(BACKDROPS_DIR, "tutong_sky.png"));

    const mid = new P.Buf(320, 194);
    for (let x = 0; x < 320; x++) {
      const h = Math.floor(24 + Math.sin(x * 0.03) * 14 + Math.cos(x * 0.07) * 8);
      fillRect(mid, x, 120 - h, 1, h, "#2D5243");
    }
    fillRect(mid, 126, 94, 68, 26, "#5C4D42");
    fillRect(mid, 120, 88, 80, 6, "#7A6658");
    fillRect(mid, 144, 102, 32, 10, "#80FFDB");
    P.reflect(mid, { y0: 120, y1: 156, t: 0.2, T: 1, cols: ["#1B242E", "#141B24", "#0D121A"].map(hexRgb), keep: 0.5, falloff: 0.75, squash: 0.7 });
    P.save(mid, path.join(BACKDROPS_DIR, "tutong_mid.png"));

    const grd = new P.Buf(320, 48);
    for (let y = 0; y < 48; y++) for (let x = 0; x < 320; x++) {
      grd.pset(x, y, C(y < 2 ? "#80FFDB" : (y < 24 ? (x % 12 === 0 ? "#382F27" : "#5C4D42") : "#161B22")));
    }
    P.save(grd, path.join(BACKDROPS_DIR, "tutong_ground.png"));
  }

  // BELAIT
  {
    const sky = new P.Buf(320, 194);
    P.sky(sky, { cols: ["#0B1524", "#13263E", "#1F3B5C", "#3A5A78", "#8C5A3C"].map(hexRgb), y0: 0, y1: 120 });
    P.clouds(sky, { base: 80, h: 30, t: 0, T: 1, cols: ["#1F3B5C", "#3A5A78", "#8C5A3C", "#E88D2A"].map(hexRgb), seed: 777, amount: 0.55 });
    for (let y = 120; y < 194; y++) for (let x = 0; x < 320; x++) sky.pset(x, y, C((x + y) % 7 === 0 ? "#24476E" : "#122B42"));
    P.save(sky, path.join(BACKDROPS_DIR, "belait_sky.png"));

    const mid = new P.Buf(320, 194);
    fillRect(mid, 40, 44, 18, 76, "#3D4B5E");
    fillRect(mid, 240, 36, 22, 84, "#3D4B5E");
    fillBlob(mid, 145, 94, 24, "#5A6B80");
    fillBlob(mid, 140, 88, 12, "#8EA1B8");
    fillRect(mid, 20, 102, 280, 6, "#5EEAD4");
    fillRect(mid, 46, 36, 6, 10, "#FF6B35");
    fillRect(mid, 248, 28, 6, 10, "#FF6B35");
    P.reflect(mid, { y0: 120, y1: 162, t: 0.4, T: 1, cols: ["#142D45", "#0E2033", "#091521"].map(hexRgb), keep: 0.6, falloff: 0.65, squash: 0.8 });
    P.save(mid, path.join(BACKDROPS_DIR, "belait_mid.png"));

    const grd = new P.Buf(320, 48);
    for (let y = 0; y < 48; y++) for (let x = 0; x < 320; x++) {
      if (y < 3) grd.pset(x, y, C(((x % 16) < 8) ? "#E88D2A" : "#1A202C"));
      else grd.pset(x, y, C(y < 26 ? ((x + y) % 4 === 0 ? "#364354" : "#5A6B80") : "#1A202C"));
    }
    P.save(grd, path.join(BACKDROPS_DIR, "belait_ground.png"));
  }

  // TEMBURONG
  {
    const sky = new P.Buf(320, 194);
    P.sky(sky, { cols: ["#091A14", "#123326", "#1D4D3A", "#2D6A4F", "#52B788"].map(hexRgb), y0: 0, y1: 130 });
    P.clouds(sky, { base: 88, h: 30, t: 0, T: 1, cols: ["#1D4D3A", "#2D6A4F", "#74C69D", "#A8DADC"].map(hexRgb), seed: 404, amount: 0.5 });
    for (let y = 130; y < 194; y++) for (let x = 0; x < 320; x++) sky.pset(x, y, C("#0F291E"));
    P.save(sky, path.join(BACKDROPS_DIR, "temburong_sky.png"));

    const mid = new P.Buf(320, 194);
    fillBlob(mid, 160, 118, 46, "#2D6A4F");
    fillRing(mid, 160, 118, 46, 2, "#80FFDB");
    fillRing(mid, 160, 118, 34, 2, "#52B788");
    for (let cx = 24; cx < 300; cx += 48) {
      if (Math.abs(cx - 160) < 55) continue;
      fillRect(mid, cx - 4, 96, 8, 44, "#4A3323");
      fillBlob(mid, cx, 88, 22, "#1F4F3A");
      fillBlob(mid, cx - 5, 84, 14, "#40916C");
    }
    P.save(mid, path.join(BACKDROPS_DIR, "temburong_mid.png"));

    const grd = new P.Buf(320, 48);
    for (let y = 0; y < 48; y++) for (let x = 0; x < 320; x++) {
      grd.pset(x, y, C(y < 2 ? "#80FFDB" : (y < 24 ? (x % 14 === 0 ? "#2D6A4F" : "#8A5E3E") : "#0F261C")));
    }
    P.save(grd, path.join(BACKDROPS_DIR, "temburong_ground.png"));
  }
}

// 4. REMAINING CAST PORTRAITS
function buildPortrait(filename, cfg) {
  P.save(drawPortraitV11(cfg), path.join(PORTRAITS_DIR, filename));
}

buildExtraTiles();
buildExtraWeapons(1, "48");
buildExtraWeapons(2, "96");
buildDistrictBackdrops();

buildPortrait("portrait_surya.png", {
  suit: "#46433E", suitLit: "#736E65", suitDark: "#1E1D1B", inner: "#0F172A",
  accent: "#E88D2A", skin: "#C88E65", skinLit: "#DBA37B", skinDark: "#946240",
  hair: "#1A1818", hairDark: "#0F0E0E", eyes: "#1F2937", beard: true
});
buildPortrait("portrait_iskandar.png", {
  suit: "#1B3668", suitLit: "#2E589E", suitDark: "#0D1B36", inner: "#091224",
  accent: "#E6B84C", skin: "#D49B72", skinLit: "#E6B38E", skinDark: "#9E6D4B",
  hair: "#24242C", hairDark: "#14141A", eyes: "#1F2937", beard: true
});
buildPortrait("portrait_zaki.png", {
  suit: "#27422E", suitLit: "#436B49", suitDark: "#142218", inner: "#0D1710",
  accent: "#D4A359", skin: "#CC9268", skinLit: "#DEA67D", skinDark: "#996744",
  hair: "#1B1A17", hairDark: "#0E0D0B", eyes: "#1F2937", beard: false
});
buildPortrait("portrait_rashid.png", {
  suit: "#223045", suitLit: "#3B4F6B", suitDark: "#111A26", inner: "#0B1220",
  accent: "#E6B84C", skin: "#CE966E", skinLit: "#E0AA84", skinDark: "#9A6947",
  hair: "#8A94A3", hairDark: "#5A6370", eyes: "#1F2937", beard: true
});
buildPortrait("portrait_vance.png", {
  suit: "#272732", suitLit: "#474759", suitDark: "#111116", inner: "#0A0A0E",
  accent: "#E63946", skin: "#EBC5AA", skinLit: "#F7DBC6", skinDark: "#BE967B",
  hair: "#B8303E", hairDark: "#7A1B26", eyes: "#E63946", visor: true
});

console.log("FIXED Phase 4 assets generated successfully!");
