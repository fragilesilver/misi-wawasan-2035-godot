#!/usr/bin/env node
// Shared v1.1 high-craft PS1 tactical anime portrait & detailed modular mech helper
// powered by references/codixel/core/pixel.js.

const P = require("../references/codixel/core/pixel.js");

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
function fillPoly(buf, pts, col) {
  buf.poly(pts, C(col));
}

function drawPortraitV11(cfg) {
  const b = new P.Buf(96, 112);

  // Subtle diagonal tactical tech grid backdrop
  for (let y = 0; y < 112; y++) {
    for (let x = 0; x < 96; x++) {
      let col = y < 52 ? "#162A45" : "#0D192B";
      if (y % 4 === 0) col = "#1D3657";
      if ((x + y) % 24 === 0 && y < 74) col = "#244369";
      b.pset(x, y, C(col));
    }
  }

  // Shoulders & Pilot Flight Jacket (tapered anime silhouette with collar & gold rank pips)
  fillPoly(b, [[8, 112], [14, 80], [32, 74], [64, 74], [82, 80], [88, 112]], cfg.suit);
  fillPoly(b, [[8, 112], [14, 80], [32, 74], [36, 112]], cfg.suitLit);
  fillPoly(b, [[60, 112], [64, 74], [82, 80], [88, 112]], cfg.suitDark);
  // Crisp tactical collar lapels
  fillPoly(b, [[31, 74], [48, 92], [65, 74]], cfg.inner);
  fillPoly(b, [[28, 76], [42, 92], [36, 94], [24, 80]], cfg.accent);
  fillPoly(b, [[68, 76], [54, 92], [60, 94], [72, 80]], cfg.accent);
  // Shoulder rank bars
  fillRect(b, 16, 86, 10, 3, "#E6B84C");
  fillRect(b, 16, 91, 8, 2, "#FFF0B3");

  // Neck + chin cast shadow
  fillRect(b, 41, 61, 14, 17, cfg.skin);
  fillRect(b, 50, 61, 5, 17, cfg.skinDark);
  fillRect(b, 41, 61, 14, 4, cfg.skinDark);

  if (cfg.isHantu) {
    // Faceless obsidian Sentinel helm with geometric violet crest & glowing cyan slit
    fillPoly(b, [[30, 30], [48, 16], [66, 30], [64, 58], [48, 68], [32, 58]], "#241642");
    fillPoly(b, [[30, 30], [48, 16], [48, 68], [32, 58]], "#3E236E");
    fillPoly(b, [[48, 16], [66, 30], [64, 58], [48, 68]], "#140B26");
    fillRect(b, 45, 25, 6, 35, "#6FFFE9");
    fillRect(b, 47, 27, 2, 31, "#FFFFFF");
    fillRect(b, 32, 42, 32, 2, "#A855F7");
    fillRect(b, 26, 26, 4, 14, "#A855F7");
    fillRect(b, 66, 26, 4, 14, "#A855F7");
  } else {
    // Back hair / Hijab drape behind head
    if (cfg.hijab) {
      fillPoly(b, [[22, 28], [32, 14], [64, 14], [74, 28], [76, 82], [20, 82]], cfg.hair);
      fillPoly(b, [[56, 16], [74, 28], [76, 82], [58, 82]], cfg.hairDark);
      fillRect(b, 24, 68, 48, 14, cfg.hair);
      fillRect(b, 24, 78, 48, 3, cfg.accent);
    } else {
      fillPoly(b, [[26, 24], [36, 13], [60, 13], [70, 24], [70, 48], [26, 48]], cfg.hair);
    }

    // Angled PS1 anime jawline & face shading
    fillPoly(b, [[30, 28], [66, 28], [64, 51], [54, 63], [42, 63], [32, 51]], cfg.skin);
    fillPoly(b, [[30, 28], [48, 28], [44, 62], [32, 51]], cfg.skinLit);
    fillPoly(b, [[58, 28], [66, 28], [64, 51], [54, 63], [56, 48]], cfg.skinDark);
    // Ears
    if (!cfg.hijab) {
      fillRect(b, 27, 42, 4, 9, cfg.skin);
      fillRect(b, 65, 42, 4, 9, cfg.skinDark);
    }

    // Stylized hair bangs & highlights (clean forehead, expressive spiky/parted silhouette)
    if (cfg.hijab) {
      fillPoly(b, [[28, 24], [48, 18], [68, 24], [68, 30], [48, 26], [28, 30]], cfg.hair);
      fillRect(b, 34, 20, 14, 2, cfg.hairLit || cfg.accent);
    } else {
      fillPoly(b, [[26, 28], [32, 14], [48, 12], [64, 14], [70, 28], [62, 32], [56, 25], [48, 33], [40, 26], [33, 33]], cfg.hair);
      // Hair highlight sheen
      fillRect(b, 35, 18, 12, 2, cfg.hairLit || "#475569");
      fillRect(b, 50, 19, 8, 2, cfg.hairLit || "#475569");
      if (cfg.longHair) {
        fillRect(b, 23, 30, 6, 44, cfg.hair);
        fillRect(b, 67, 30, 6, 44, cfg.hairDark);
      }
    }

    // Expressive PS1 tactical eyes (sclera + dark iris + white catchlight + crisp brows)
    fillRect(b, 35, 41, 9, 5, "#FFFFFF");
    fillRect(b, 52, 41, 9, 5, "#FFFFFF");
    fillRect(b, 38, 41, 4, 5, cfg.eyes);
    fillRect(b, 55, 41, 4, 5, cfg.eyes);
    fillRect(b, 38, 41, 2, 2, "#FFFFFF"); // Eye highlight
    fillRect(b, 55, 41, 2, 2, "#FFFFFF");
    fillRect(b, 34, 40, 10, 1, "#111827"); // Upper lash line
    fillRect(b, 52, 40, 10, 1, "#111827");
    fillRect(b, 34, 37, 10, 2, cfg.hairDark); // Eyebrows
    fillRect(b, 52, 37, 10, 2, cfg.hairDark);

    // Optional tactical glasses / rival crimson visor
    if (cfg.glasses) {
      fillRect(b, 33, 39, 13, 1, "#4CE0D2");
      fillRect(b, 33, 47, 13, 1, "#4CE0D2");
      fillRect(b, 33, 39, 1, 9, "#4CE0D2");
      fillRect(b, 45, 39, 1, 9, "#4CE0D2");
      fillRect(b, 50, 39, 13, 1, "#4CE0D2");
      fillRect(b, 50, 47, 13, 1, "#4CE0D2");
      fillRect(b, 50, 39, 1, 9, "#4CE0D2");
      fillRect(b, 62, 39, 1, 9, "#4CE0D2");
      fillRect(b, 46, 42, 4, 1, "#4CE0D2");
    }
    if (cfg.visor) {
      fillPoly(b, [[29, 38], [67, 38], [65, 47], [48, 45], [31, 47]], cfg.accent);
      fillRect(b, 33, 40, 28, 2, "#FFFFFF");
    }

    // Nose shadow & determined mouth / optional veteran beard
    fillRect(b, 47, 48, 2, 4, cfg.skinDark);
    if (cfg.beard) {
      fillPoly(b, [[37, 54], [59, 54], [54, 63], [42, 63]], cfg.hairDark);
      fillRect(b, 43, 56, 10, 2, cfg.skinDark);
    } else {
      fillRect(b, 43, 56, 10, 2, cfg.skinDark);
      fillRect(b, 45, 58, 6, 1, cfg.skinLit);
    }

    // Tactical headset & comms mic boom
    fillRect(b, 23, 41, 5, 11, "#334155");
    fillRect(b, 24, 44, 3, 4, "#4CE0D2");
    fillRect(b, 26, 51, 12, 2, "#1E293B");
  }

  // Crisp gold HUD frame border with corner accents
  fillRect(b, 0, 0, 96, 1, "#E6B84C");
  fillRect(b, 0, 111, 96, 1, "#E6B84C");
  fillRect(b, 0, 0, 1, 112, "#E6B84C");
  fillRect(b, 95, 0, 1, 112, "#E6B84C");
  fillRect(b, 1, 1, 6, 2, "#FFF0B3");
  fillRect(b, 89, 1, 6, 2, "#FFF0B3");
  return b;
}

module.exports = { C, hexRgb, fillRect, fillBlob, fillPoly, drawPortraitV11 };
