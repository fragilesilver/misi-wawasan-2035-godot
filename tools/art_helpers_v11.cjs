#!/usr/bin/env node
// Shared v2.0 high-craft PS1 tactical anime portrait & detailed modular mech helper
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

  // 1. Tactical holographic codec backdrop with soft radial spotlight & scanlines
  for (let y = 0; y < 112; y++) {
    for (let x = 0; x < 96; x++) {
      const dx = (x - 48) / 48, dy = (y - 44) / 56;
      const dist = Math.sqrt(dx * dx + dy * dy);
      let col = dist < 0.55 ? "#1E3A5F" : (dist < 0.92 ? "#132540" : "#0A1424");
      if (cfg.isHantu) {
        col = dist < 0.55 ? "#2B184E" : (dist < 0.92 ? "#1A0E33" : "#0B0617");
      } else if (cfg.visor) {
        col = dist < 0.55 ? "#3E1B28" : (dist < 0.92 ? "#241019" : "#11080D");
      }
      if (y % 3 === 0) col = cfg.isHantu ? "#120924" : (cfg.visor ? "#1B0C13" : "#0F1E33");
      if ((x === 12 || x === 84) && y > 10 && y < 74 && y % 6 < 3) col = cfg.accent;
      b.pset(x, y, C(col));
    }
  }
  // Subtle HUD telemetry ticks behind head
  fillRect(b, 6, 8, 12, 1, cfg.accent);
  fillRect(b, 78, 8, 12, 1, cfg.accent);

  // 2. Pilot Flight Jacket / Armor Harness (crisp dark outline + cel-shaded shoulders + straps)
  fillPoly(b, [[5, 112], [12, 79], [31, 72], [65, 72], [84, 79], [91, 112]], "#0A101D"); // Ink outline
  fillPoly(b, [[7, 112], [14, 80], [32, 74], [64, 74], [82, 80], [89, 112]], cfg.suit);
  fillPoly(b, [[7, 112], [14, 80], [32, 74], [38, 112]], cfg.suitLit);
  fillPoly(b, [[58, 112], [64, 74], [82, 80], [89, 112]], cfg.suitDark);
  // Tactical shoulder straps & chest harness buckles
  fillRect(b, 23, 77, 5, 35, cfg.suitDark);
  fillRect(b, 68, 77, 5, 35, cfg.suitDark);
  fillRect(b, 24, 96, 3, 5, cfg.accent);
  fillRect(b, 69, 96, 3, 5, cfg.accent);
  // Crisp high-tech collar lapels + inner flight suit zip
  fillPoly(b, [[31, 74], [48, 95], [65, 74]], cfg.inner);
  fillRect(b, 47, 86, 2, 26, "#334155");
  fillPoly(b, [[27, 76], [43, 94], [37, 97], [22, 81]], cfg.accent);
  fillPoly(b, [[69, 76], [53, 94], [59, 97], [74, 81]], cfg.accent);
  // Gold shoulder epaulettes + glowing comm pip
  fillRect(b, 14, 84, 11, 3, "#E6B84C");
  fillRect(b, 14, 89, 8, 2, "#FFF0B3");
  fillRect(b, 71, 84, 10, 3, "#E6B84C");
  fillRect(b, 35, 102, 6, 3, "#4CE0D2");

  // 3. Neck + sharp anime chin cast shadow
  fillRect(b, 40, 60, 16, 18, "#0A101D");
  fillRect(b, 41, 61, 14, 17, cfg.skin);
  fillRect(b, 50, 61, 5, 17, cfg.skinDark);
  fillPoly(b, [[41, 61], [55, 61], [54, 67], [42, 66]], cfg.skinDark);

  if (cfg.isHantu) {
    // Faceless obsidian Sentinel helm with geometric violet crest & glowing vertical eye
    fillPoly(b, [[28, 30], [48, 14], [68, 30], [66, 60], [48, 70], [30, 60]], "#090412");
    fillPoly(b, [[30, 30], [48, 16], [66, 30], [64, 58], [48, 68], [32, 58]], "#241642");
    fillPoly(b, [[30, 30], [48, 16], [48, 68], [32, 58]], "#4C2B85");
    fillPoly(b, [[48, 16], [66, 30], [64, 58], [48, 68]], "#140B26");
    fillRect(b, 44, 24, 8, 37, "#0B1220");
    fillRect(b, 45, 25, 6, 35, "#6FFFE9");
    fillRect(b, 47, 27, 2, 31, "#FFFFFF");
    fillRect(b, 31, 42, 34, 2, "#A855F7");
    fillRect(b, 24, 24, 5, 17, "#A855F7");
    fillRect(b, 67, 24, 5, 17, "#A855F7");
    fillRect(b, 25, 26, 2, 13, "#E9D5FF");
  } else {
    // 4. Back hair / Hijab drape with dark ink outline
    if (cfg.hijab) {
      fillPoly(b, [[20, 27], [31, 12], [65, 12], [76, 27], [78, 84], [18, 84]], "#0A101D");
      fillPoly(b, [[22, 28], [32, 14], [64, 14], [74, 28], [76, 82], [20, 82]], cfg.hair);
      fillPoly(b, [[22, 28], [32, 14], [48, 14], [32, 82], [20, 82]], cfg.hairLit || cfg.hair);
      fillPoly(b, [[56, 16], [74, 28], [76, 82], [58, 82]], cfg.hairDark);
      fillRect(b, 24, 67, 48, 15, cfg.hair);
      fillRect(b, 24, 78, 48, 3, cfg.accent);
      fillRect(b, 32, 70, 32, 2, cfg.hairDark);
    } else {
      fillPoly(b, [[24, 24], [35, 11], [61, 11], [72, 24], [72, 50], [24, 50]], "#0A101D");
      fillPoly(b, [[26, 24], [36, 13], [60, 13], [70, 24], [70, 48], [26, 48]], cfg.hair);
    }

    // 5. Crisp PS1-anime jawline & multi-tone cel-shaded face
    fillPoly(b, [[29, 27], [67, 27], [65, 52], [55, 64], [41, 64], [31, 52]], "#141018");
    fillPoly(b, [[30, 28], [66, 28], [64, 51], [54, 63], [42, 63], [32, 51]], cfg.skin);
    fillPoly(b, [[30, 28], [49, 28], [45, 62], [32, 51]], cfg.skinLit);
    fillPoly(b, [[57, 28], [66, 28], [64, 51], [54, 63], [55, 48]], cfg.skinDark);
    // Cheekbone rim light
    fillRect(b, 33, 47, 5, 2, cfg.skinLit);
    if (!cfg.hijab) {
      fillRect(b, 27, 42, 4, 9, cfg.skin);
      fillRect(b, 65, 42, 4, 9, cfg.skinDark);
    }

    // 6. Expressive hair bangs + curved anime specular halo
    if (cfg.hijab) {
      fillPoly(b, [[28, 24], [48, 17], [68, 24], [68, 31], [48, 25], [28, 31]], cfg.hair);
      fillRect(b, 34, 19, 14, 2, cfg.hairLit || cfg.accent);
      fillRect(b, 50, 20, 8, 2, cfg.hairLit || cfg.accent);
    } else {
      fillPoly(b, [[25, 28], [31, 13], [48, 11], [65, 13], [71, 28], [63, 33], [57, 25], [49, 34], [41, 26], [33, 34]], cfg.hair);
      fillRect(b, 33, 17, 11, 2, cfg.hairLit || "#64748B");
      fillRect(b, 47, 16, 9, 2, cfg.hairLit || "#64748B");
      fillRect(b, 58, 18, 6, 2, cfg.hairLit || "#64748B");
      if (cfg.longHair) {
        fillRect(b, 22, 30, 7, 46, cfg.hair);
        fillRect(b, 23, 34, 2, 36, cfg.hairLit || "#423E59");
        fillRect(b, 67, 30, 7, 46, cfg.hairDark);
      }
    }

    // 7. Expressive PS1-anime eyes (bold upper lashes, colored iris, dual catchlights, brow ridge)
    fillRect(b, 35, 41, 9, 5, "#FFFFFF");
    fillRect(b, 52, 41, 9, 5, "#FFFFFF");
    fillRect(b, 37, 41, 5, 5, cfg.eyes);
    fillRect(b, 54, 41, 5, 5, cfg.eyes);
    fillRect(b, 39, 43, 2, 2, "#0B1220"); // Pupil
    fillRect(b, 56, 43, 2, 2, "#0B1220");
    fillRect(b, 37, 41, 2, 2, "#FFFFFF"); // Catchlight
    fillRect(b, 54, 41, 2, 2, "#FFFFFF");
    fillRect(b, 34, 39, 10, 2, "#0F172A"); // Crisp upper lash
    fillRect(b, 52, 39, 10, 2, "#0F172A");
    fillRect(b, 34, 36, 10, 2, cfg.hairDark); // Expressive eyebrows
    fillRect(b, 52, 36, 10, 2, cfg.hairDark);

    // Optional tactical glasses / crimson ace visor
    if (cfg.glasses) {
      fillRect(b, 33, 38, 13, 1, "#6FFFE9");
      fillRect(b, 33, 47, 13, 1, "#6FFFE9");
      fillRect(b, 33, 38, 1, 10, "#6FFFE9");
      fillRect(b, 45, 38, 1, 10, "#6FFFE9");
      fillRect(b, 50, 38, 13, 1, "#6FFFE9");
      fillRect(b, 50, 47, 13, 1, "#6FFFE9");
      fillRect(b, 50, 38, 1, 10, "#6FFFE9");
      fillRect(b, 62, 38, 1, 10, "#6FFFE9");
      fillRect(b, 46, 42, 4, 1, "#6FFFE9");
    }
    if (cfg.visor) {
      fillPoly(b, [[28, 37], [68, 37], [66, 47], [48, 45], [30, 47]], "#0F080D");
      fillPoly(b, [[29, 38], [67, 38], [65, 46], [48, 44], [31, 46]], cfg.accent);
      fillRect(b, 33, 39, 26, 2, "#FFFFFF");
    }

    // 8. Nose shadow & determined mouth / veteran beard
    fillRect(b, 47, 48, 2, 4, cfg.skinDark);
    fillRect(b, 46, 51, 2, 1, cfg.skinLit);
    if (cfg.beard) {
      fillPoly(b, [[36, 54], [60, 54], [54, 63], [42, 63]], cfg.hairDark);
      fillRect(b, 43, 56, 10, 2, cfg.skinDark);
    } else {
      fillRect(b, 43, 56, 10, 2, cfg.skinDark);
      fillRect(b, 45, 58, 6, 1, cfg.skinLit);
    }

    // 9. Tactical headset & glowing comms mic boom
    fillRect(b, 22, 40, 6, 12, "#1E293B");
    fillRect(b, 23, 41, 4, 10, "#334155");
    fillRect(b, 24, 44, 3, 4, "#6FFFE9");
    fillRect(b, 26, 51, 13, 2, "#0F172A");
    fillRect(b, 38, 51, 2, 2, "#4CE0D2");
  }

  // 10. Crisp double-bevel tactical corner-bracket portrait frame
  fillRect(b, 0, 0, 96, 1, "#E6B84C");
  fillRect(b, 0, 111, 96, 1, "#E6B84C");
  fillRect(b, 0, 0, 1, 112, "#E6B84C");
  fillRect(b, 95, 0, 1, 112, "#E6B84C");
  // Bright gold L-brackets on all 4 corners
  fillRect(b, 1, 1, 8, 2, "#FFF0B3");
  fillRect(b, 1, 1, 2, 8, "#FFF0B3");
  fillRect(b, 87, 1, 8, 2, "#FFF0B3");
  fillRect(b, 93, 1, 2, 8, "#FFF0B3");
  fillRect(b, 1, 109, 8, 2, "#4CE0D2");
  fillRect(b, 87, 109, 8, 2, "#4CE0D2");
  return b;
}

module.exports = { C, hexRgb, fillRect, fillBlob, fillPoly, drawPortraitV11 };
