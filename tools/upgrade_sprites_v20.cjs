#!/usr/bin/env node
// v2.0.0 High-Craft Mecha Pixel-Art Sprite Upgrade (powered by codixel/core/pixel.js)
// Rebuilds ALL 28 modular mech part families at BOTH 48x48 (tactical) & 96x96 (double-detail cutaway/hangar) = 56 PNGs!
// Keeps exact socket anchors & 5-tone indexed grayscale + trim/optic markers for mech_palette_swap.gdshader.

const path = require("path");
const fs = require("fs");
const P = require("../references/codixel/core/pixel.js");
const { C, fillRect, fillPoly } = require("./art_helpers_v11.cjs");

const ROOT = path.join(__dirname, "..");
const SPRITES_DIR = path.join(ROOT, "game", "assets", "sprites");
fs.mkdirSync(SPRITES_DIR, { recursive: true });

// Indexed 5-tone armor ramp (consumed by mech_palette_swap.gdshader)
const G0 = C("#1A1A1A"); // Deep joint / panel groove / outline
const G1 = C("#4A4A4A"); // Shadowed armor flank
const G2 = C("#828282"); // Mid armor steel
const G3 = C("#BDBDBD"); // Lit armor face
const G4 = C("#F2F2F2"); // Crisp top specular edge
const TRIM = C("#E6B84C");  // Gold / faction trim marker
const OPTIC = C("#4CE0D2"); // Glowing optic / plasma marker
const SPARK = C("#FF6B35"); // Literal spark orange (unswapped)
const CRIMSON = C("#E63946"); // Literal missile warhead crimson (unswapped)

// Sculpted directional armor plate with bevel, recessed seam, and optional 96px rivets
function plate(b, x, y, w, h, S, opts = {}) {
  if (w <= 0 || h <= 0) return;
  const x0 = Math.round(x * S), y0 = Math.round(y * S);
  const pw = Math.max(1, Math.round(w * S)), ph = Math.max(1, Math.round(h * S));
  const dark = opts.dark || false;
  fillRect(b, x0, y0, pw, ph, dark ? G1 : G2);
  // Top-left directional light bevel
  const lw = Math.max(1, Math.floor(pw * 0.34));
  const rw = Math.max(1, Math.floor(pw * 0.24));
  if (pw >= 3) {
    fillRect(b, x0, y0, lw, ph, dark ? G2 : G3);
    fillRect(b, x0 + pw - rw, y0, rw, ph, dark ? G0 : G1);
  }
  // Crisp top highlight & bottom underside shadow
  fillRect(b, x0, y0, pw, Math.max(1, S === 2 ? 2 : 1), dark ? G3 : G4);
  fillRect(b, x0, y0 + ph - 1, pw, 1, G0);
  // Subtle chamfer corners
  if (opts.chamfer && pw >= 4 * S && ph >= 4 * S) {
    b.pset(x0, y0, G0);
    b.pset(x0 + pw - 1, y0, G0);
    b.pset(x0, y0 + ph - 1, G0);
    b.pset(x0 + pw - 1, y0 + ph - 1, G0);
  }
  // Extra 96x96 micro-detail: recessed armor panel seam & rivets
  if (S === 2 && !opts.noDetail && pw >= 10 && ph >= 10) {
    fillRect(b, x0 + 2, y0 + ph - 3, pw - 4, 1, G1);
    if (opts.rivets) {
      b.pset(x0 + 2, y0 + 3, G0);
      b.pset(x0 + pw - 3, y0 + 3, G0);
      b.pset(x0 + 2, y0 + ph - 4, G0);
      b.pset(x0 + pw - 3, y0 + ph - 4, G0);
    }
  }
}

// Beveled shaded polygon (auto-scales points by S)
function poly(b, pts, S, col) {
  fillPoly(b, pts.map(([px, py]) => [Math.round(px * S), Math.round(py * S)]), col);
}

// Scaled rectangle helper
function rect(b, x, y, w, h, S, col) {
  fillRect(b, Math.round(x * S), Math.round(y * S), Math.max(1, Math.round(w * S)), Math.max(1, Math.round(h * S)), col);
}

// Mechanical vent louver slats
function vents(b, x, y, w, count, S) {
  for (let i = 0; i < count; i++) {
    rect(b, x, y + i * 2, w, 1, S, G0);
    if (S === 2) fillRect(b, Math.round(x * S), Math.round((y + i * 2) * S) + 1, Math.round(w * S), 1, G3);
  }
}

// Glowing armored optic lens with dark bezel and specular pip
function opticVisor(b, x, y, w, h, S) {
  rect(b, x - 0.5, y - 0.5, w + 1, h + 1, S, G0);
  rect(b, x, y, w, h, S, OPTIC);
  if (S === 2 && w >= 3) {
    fillRect(b, Math.round(x * S) + 1, Math.round(y * S), Math.max(2, Math.round(w * S * 0.4)), 1, G4);
  }
}

function buildAllParts(S, suffix) {
  const W = 48 * S, H = 48 * S;
  const save = (buf, name) => {
    const out = P.selout(buf, G3, G0);
    const dst = new P.Buf(W, H);
    dst.sprite(out, -1, -1);
    P.save(dst, path.join(SPRITES_DIR, `${name}_${suffix}.png`));
  };

  // =========================================================================
  // 1. LEGS (4 ASSEMBLIES)
  // =========================================================================

  // legs_biped: Articulated mecha thighs, knee shields, hydraulic shin pistons, split-toe boots
  {
    const b = new P.Buf(W, H);
    // Pelvis / waist skirt armor + central thruster block
    plate(b, 17, 23, 14, 5, S, { chamfer: true, rivets: true });
    rect(b, 22, 24, 4, 3, S, TRIM);
    // Rear leg (left): hip joint -> thigh -> knee shield -> piston shin -> split foot
    rect(b, 15, 27, 4, 3, S, G0);
    plate(b, 14, 27, 7, 6, S, { dark: true });
    plate(b, 13, 32, 6, 4, S, { chamfer: true }); // Knee guard
    rect(b, 14, 33, 3, 2, S, TRIM);
    rect(b, 17, 35, 2, 4, S, G4); // Hydraulic shin rod
    plate(b, 14, 35, 6, 5, S, { dark: true });
    poly(b, [[11, 41], [13, 38], [22, 38], [23, 41]], S, G2);
    poly(b, [[11, 41], [13, 38], [17, 38], [16, 41]], S, G3);
    rect(b, 11, 41, 12, 1, S, G0);
    // Front leg (right): muscular articulated mecha leg
    rect(b, 26, 27, 4, 3, S, G0);
    plate(b, 25, 27, 8, 6, S, { rivets: true });
    plate(b, 26, 32, 7, 4, S, { chamfer: true }); // Knee armor
    rect(b, 27, 33, 4, 2, S, TRIM);
    rect(b, 26, 36, 2, 4, S, G4); // Exposed chrome hydraulic piston
    plate(b, 27, 35, 6, 6, S, { rivets: true });
    poly(b, [[24, 43], [26, 39], [36, 39], [37, 43]], S, G2);
    poly(b, [[24, 43], [26, 39], [31, 39], [30, 43]], S, G3);
    rect(b, 24, 42, 13, 1.5, S, G0);
    if (S === 2) {
      fillRect(b, 56, 80, 6, 2, G4); // Toe bevel glint
      fillRect(b, 52, 66, 2, 8, G0); // Knee joint groove
    }
    save(b, "legs_biped");
  }

  // legs_hover: Sculpted hydro-hover skirt + twin vector thruster bells + cyan plasma cushion
  {
    const b = new P.Buf(W, H);
    plate(b, 16, 23, 16, 4, S, { chamfer: true });
    // Swept aerodynamic hover skirt
    poly(b, [[13, 26], [35, 26], [40, 35], [8, 35]], S, G2);
    poly(b, [[13, 26], [24, 26], [22, 35], [8, 35]], S, G3);
    poly(b, [[30, 26], [35, 26], [40, 35], [33, 35]], S, G1);
    rect(b, 13, 26, 22, 1.5, S, G4);
    // Gold hydro-trim & intake louver vents
    rect(b, 12, 29, 24, 2, S, TRIM);
    vents(b, 15, 31.5, 5, 2, S);
    vents(b, 28, 31.5, 5, 2, S);
    // Twin thruster bells & glowing plasma hover ring
    plate(b, 11, 35, 9, 3.5, S, { dark: true });
    plate(b, 28, 35, 9, 3.5, S, { dark: true });
    rect(b, 12, 38.5, 7, 2.5, S, OPTIC);
    rect(b, 29, 38.5, 7, 2.5, S, OPTIC);
    rect(b, 18, 38, 12, 2, S, OPTIC);
    if (S === 2) {
      fillRect(b, 26, 78, 10, 2, G4);
      fillRect(b, 60, 78, 10, 2, G4);
    }
    save(b, "legs_hover");
  }

  // legs_heavy: Fortress siege legs with sloped knee shields, ankle pistons & armored treads
  {
    const b = new P.Buf(W, H);
    plate(b, 15, 23, 18, 6, S, { chamfer: true, rivets: true });
    rect(b, 21, 24, 6, 4, S, TRIM);
    // Left heavy leg
    plate(b, 10, 26, 10, 12, S, { dark: true, rivets: true });
    poly(b, [[9, 29], [19, 29], [18, 34], [10, 34]], S, G3);
    rect(b, 11, 30, 7, 2.5, S, TRIM);
    plate(b, 8, 37, 14, 6, S, { chamfer: true, rivets: true });
    vents(b, 10, 39, 10, 2, S);
    // Right heavy leg
    plate(b, 26, 26, 11, 13, S, { rivets: true });
    poly(b, [[25, 29], [37, 29], [36, 35], [26, 35]], S, G3);
    rect(b, 27, 30.5, 8, 2.5, S, TRIM);
    plate(b, 24, 38, 15, 6, S, { chamfer: true, rivets: true });
    vents(b, 26, 40, 11, 2, S);
    if (S === 2) {
      fillRect(b, 48, 72, 4, 8, G4); // Heavy ankle hydraulic cylinder
      fillRect(b, 20, 70, 3, 7, G4);
    }
    save(b, "legs_heavy");
  }

  // legs_broken: Buckled armor, exposed twisted frame & sparking short-circuits
  {
    const b = new P.Buf(W, H);
    plate(b, 17, 27, 13, 5, S, { dark: true });
    plate(b, 12, 31, 9, 8, S, { dark: true });
    poly(b, [[24, 32], [35, 34], [33, 41], [23, 40]], S, G1);
    rect(b, 18, 30, 10, 3, S, G0);
    rect(b, 24, 31, 4, 2.5, S, SPARK);
    rect(b, 15, 35, 2.5, 2, S, SPARK);
    if (S === 2) {
      fillRect(b, 50, 62, 3, 3, G4);
      fillRect(b, 32, 70, 2, 2, G4);
    }
    save(b, "legs_broken");
  }

  // =========================================================================
  // 2. HERO CHASSIS BODIES (6 DISTINCT SILHOUETTES)
  // =========================================================================

  // body_keris (Lt. Hadi — Keris-01 Mk.II: Crown-crest Brunei Wanzer flagship)
  {
    const b = new P.Buf(W, H);
    // Waist hydraulic core
    plate(b, 19, 22, 10, 4, S, { dark: true });
    // Sculpted hexagonal chest torso with angled breastplate
    poly(b, [[14, 12], [34, 12], [32, 23], [16, 23]], S, G2);
    poly(b, [[14, 12], [24, 12], [22, 23], [16, 23]], S, G3);
    poly(b, [[29, 12], [34, 12], [32, 23], [28, 23]], S, G1);
    rect(b, 14, 12, 20, 1.5, S, G4);
    // Collar gorget + golden Wawasan chevron collar
    plate(b, 17, 10, 14, 3, S, { chamfer: true });
    poly(b, [[16, 14], [32, 14], [29, 17], [19, 17]], S, TRIM);
    // Armored cockpit hatch + glowing cyan sensor core
    plate(b, 20, 17, 8, 5.5, S, { dark: true });
    opticVisor(b, 22, 18.5, 4, 2, S);
    vents(b, 16.5, 18, 2.5, 2, S);
    vents(b, 29, 18, 2.5, 2, S);
    // Iconic Malay tanjak-inspired crown sensor head + tall gold antenna
    poly(b, [[18, 6], [24, 4.5], [30, 6], [30, 11.5], [18, 11.5]], S, G3);
    poly(b, [[25, 5], [30, 6], [30, 11.5], [25, 11.5]], S, G2);
    rect(b, 23, 2, 2, 4, S, TRIM);
    rect(b, 18, 3.5, 2, 4, S, TRIM);
    opticVisor(b, 20.5, 7.5, 7, 2.5, S);
    save(b, "body_keris");
  }

  // body_perahu (Sgt. Nura — Perahu-H4 Custom: Sleek hydrodynamic fast-recon hull)
  {
    const b = new P.Buf(W, H);
    // Swept aerodynamic twin intake cowls
    poly(b, [[8, 13], [17, 9.5], [17, 19], [10, 20]], S, G3);
    poly(b, [[8, 13], [17, 9.5], [17, 12], [9, 15]], S, G4);
    poly(b, [[31, 9.5], [40, 13], [38, 20], [31, 19]], S, G1);
    vents(b, 11, 15, 4, 2, S);
    // Tapered sleek speedster hull
    poly(b, [[16, 11], [32, 11], [29, 25], [19, 25]], S, G2);
    poly(b, [[16, 11], [24, 11], [22, 25], [19, 25]], S, G3);
    rect(b, 16, 11, 16, 1.5, S, G4);
    // Swept gold trim & streamlined racing visor head
    poly(b, [[18, 5.5], [24, 4], [30, 5.5], [31, 11], [17, 11]], S, G4);
    poly(b, [[25, 4.5], [30, 5.5], [31, 11], [25, 11]], S, G2);
    rect(b, 23, 1.5, 2, 3.5, S, TRIM);
    opticVisor(b, 19.5, 7, 9, 2, S);
    rect(b, 17, 14, 14, 2, S, TRIM);
    opticVisor(b, 21.5, 18, 5, 3.5, S);
    save(b, "body_perahu");
  }

  // body_besi (Cpl. Surya — Besi-IX Bastion: Heavy dreadnought reactive-armor torso)
  {
    const b = new P.Buf(W, H);
    // Massive sloped reactive-armor shoulder shields
    plate(b, 6, 9.5, 10, 12, S, { chamfer: true, rivets: true });
    plate(b, 32, 9.5, 10, 12, S, { dark: true, chamfer: true, rivets: true });
    rect(b, 8, 11.5, 6, 2, S, TRIM);
    rect(b, 34, 11.5, 6, 2, S, TRIM);
    vents(b, 8, 15, 6, 3, S);
    vents(b, 34, 15, 6, 3, S);
    // Thick armored bunker torso
    plate(b, 14, 10.5, 20, 15.5, S, { chamfer: true, rivets: true });
    // Armored turret bunker head with twin target-acquisition optics
    plate(b, 18, 5.5, 12, 6, S, { chamfer: true });
    opticVisor(b, 19.5, 7.5, 3.5, 2, S);
    opticVisor(b, 25, 7.5, 3.5, 2, S);
    // Heavy ballistic radiator chest + reactor window
    plate(b, 17, 14, 14, 5, S, { dark: true });
    rect(b, 18, 15.5, 12, 2, S, TRIM);
    opticVisor(b, 21, 21, 6, 2.5, S);
    save(b, "body_besi");
  }

  // body_kupu (Dr. Mei-Ling — Kupu-EW Survey: AWACS radar dish & EW telemetry core)
  {
    const b = new P.Buf(W, H);
    // Left angled AWACS radar radome dish
    poly(b, [[6, 6], [16, 8], [16, 18], [8, 15]], S, G4);
    poly(b, [[6, 6], [11, 7], [11, 16], [8, 15]], S, G3);
    opticVisor(b, 9.5, 9.5, 4, 4, S);
    // Right sensor antenna pod
    plate(b, 32, 9, 6, 9, S, { dark: true, chamfer: true });
    rect(b, 34, 2.5, 2, 7, S, TRIM);
    rect(b, 33.5, 2, 3, 1.5, S, OPTIC);
    // Clean research torso
    plate(b, 16, 11, 16, 14.5, S, { chamfer: true, rivets: true });
    // Rounded sensor dome head
    poly(b, [[18, 6], [24, 4.5], [30, 6], [31, 11], [17, 11]], S, G4);
    opticVisor(b, 19.5, 7.5, 9, 2.5, S);
    // Diamond EMP telemetry core
    poly(b, [[24, 14], [29.5, 19], [24, 24], [18.5, 19]], S, G0);
    poly(b, [[24, 15.5], [27.5, 19], [24, 22.5], [20.5, 19]], S, OPTIC);
    rect(b, 18, 12.5, 12, 1.5, S, TRIM);
    save(b, "body_kupu");
  }

  // body_perisai (Capt. Iskandar — Perisai-IV Vanguard: Royal V-crest command knight)
  {
    const b = new P.Buf(W, H);
    // Ceremonial gold V-fin royal horns
    poly(b, [[13, 1.5], [21, 7], [19, 9], [12, 4.5]], S, TRIM);
    poly(b, [[35, 1.5], [27, 7], [29, 9], [36, 4.5]], S, TRIM);
    // Layered knight pauldrons
    poly(b, [[7, 11], [16, 8.5], [16, 20], [8, 18.5]], S, G3);
    poly(b, [[7, 11], [16, 8.5], [16, 11.5], [8, 13.5]], S, G4);
    poly(b, [[32, 8.5], [41, 11], [40, 18.5], [32, 20]], S, G1);
    rect(b, 9, 14, 5, 2, S, TRIM);
    rect(b, 34, 14, 5, 2, S, TRIM);
    // Heroic royal command torso & knight helm
    plate(b, 15, 10.5, 18, 15.5, S, { chamfer: true, rivets: true });
    plate(b, 19, 4.5, 10, 7, S, { chamfer: true });
    opticVisor(b, 20.5, 7.5, 7, 2, S);
    // Gold breastplate shield crest
    poly(b, [[17, 13], [31, 13], [24, 19.5]], S, TRIM);
    opticVisor(b, 21.5, 20, 5, 3, S);
    save(b, "body_perisai");
  }

  // body_rimba (Awang Zaki — Rimba-S2 Canopy: Ranger sniper hood & tall optical mast)
  {
    const b = new P.Buf(W, H);
    // Tall right-shoulder optical sniper rangefinder mast
    plate(b, 31, 2.5, 6, 14, S, { dark: true, chamfer: true });
    opticVisor(b, 32, 4.5, 4, 3.5, S);
    rect(b, 33, 0.5, 2, 2.5, S, TRIM);
    // Sloped camo-cloak shoulder guard
    poly(b, [[8, 12], [17, 9], [18, 21], [9, 21]], S, G3);
    poly(b, [[8, 12], [17, 9], [17, 12], [9, 14.5]], S, G4);
    rect(b, 10, 15, 6, 2, S, TRIM);
    // Agile ranger torso
    poly(b, [[16, 11], [32, 11], [30, 25.5], [18, 25.5]], S, G2);
    poly(b, [[16, 11], [24, 11], [22, 25.5], [18, 25.5]], S, G3);
    rect(b, 16, 11, 16, 1.5, S, G4);
    // Hooded ranger sensor cowl
    poly(b, [[17, 6.5], [24, 3.5], [31, 6.5], [30, 11.5], [18, 11.5]], S, G3);
    opticVisor(b, 20, 7.5, 7.5, 2, S);
    rect(b, 18, 14, 12, 2, S, TRIM);
    opticVisor(b, 22, 18, 4.5, 3.5, S);
    save(b, "body_rimba");
  }

  // =========================================================================
  // 3. ENEMY CHASSIS BODIES (5 DISTINCT SILHOUETTES)
  // =========================================================================

  // body_hantu (Echo-Drone / Signal Lancer: Floating halo fins + vertical Sentinel eye)
  {
    const b = new P.Buf(W, H);
    // Floating geometric resonance halo fins
    poly(b, [[6, 7], [13, 6], [13, 12], [8, 13]], S, TRIM);
    poly(b, [[42, 7], [35, 6], [35, 12], [40, 13]], S, TRIM);
    // Faceted diamond obsidian torso
    poly(b, [[14, 11], [34, 11], [30, 25.5], [18, 25.5]], S, G2);
    poly(b, [[14, 11], [24, 11], [22, 25.5], [18, 25.5]], S, G3);
    rect(b, 14, 11, 20, 1.5, S, G4);
    // Spire Sentinel head with glowing vertical slit
    poly(b, [[19, 11], [24, 3], [29, 11]], S, G3);
    opticVisor(b, 22.5, 5.5, 3, 5, S);
    rect(b, 16, 15, 16, 2, S, OPTIC);
    opticVisor(b, 22, 18, 4, 5.5, S);
    save(b, "body_hantu");
  }

  // body_meridian (Talon-M5 / Valkyrie-0: Sleek swept corporate aero-interceptor)
  {
    const b = new P.Buf(W, H);
    // Swept aero wing-cowls
    poly(b, [[7, 10], [18, 9.5], [18, 18], [10, 17]], S, G3);
    poly(b, [[7, 10], [18, 9.5], [18, 12], [9, 12.5]], S, G4);
    poly(b, [[30, 9.5], [41, 10], [38, 17], [30, 18]], S, G1);
    // V-tapered PMC ace torso
    poly(b, [[14, 11.5], [34, 11.5], [30, 25.5], [18, 25.5]], S, G2);
    poly(b, [[14, 11.5], [23, 11.5], [21, 25.5], [18, 25.5]], S, G3);
    // Dual swept antennae + wedge visor head
    poly(b, [[18, 5.5], [30, 5.5], [32, 11.5], [16, 11.5]], S, G3);
    rect(b, 16.5, 2, 2, 5, S, TRIM);
    rect(b, 29.5, 2, 2, 5, S, TRIM);
    opticVisor(b, 19.5, 7.5, 9, 2, S);
    poly(b, [[16, 14.5], [32, 14.5], [29, 17], [19, 17]], S, TRIM);
    opticVisor(b, 21.5, 19.5, 5, 3, S);
    save(b, "body_meridian");
  }

  // body_strider (Signal Strider: Asymmetric sniper frame with towering rangefinder mast)
  {
    const b = new P.Buf(W, H);
    plate(b, 11, 2.5, 6.5, 14.5, S, { chamfer: true });
    opticVisor(b, 12.5, 4.5, 3.5, 4, S);
    rect(b, 13.5, 0.5, 2, 2.5, S, TRIM);
    plate(b, 17, 11, 15, 14.5, S, { chamfer: true, rivets: true });
    plate(b, 21, 5.5, 9, 6, S, { chamfer: true });
    opticVisor(b, 22.5, 7.5, 6, 2, S);
    poly(b, [[32, 10], [38, 6.5], [36, 18.5], [32, 18.5]], S, G1);
    rect(b, 19, 14.5, 11, 2, S, TRIM);
    opticVisor(b, 22, 19, 4.5, 3.5, S);
    save(b, "body_strider");
  }

  // body_monolith (Aegis Monolith: Broad fortress hull + massive pauldrons + Hex core)
  {
    const b = new P.Buf(W, H);
    plate(b, 6.5, 9.5, 9.5, 12.5, S, { chamfer: true, rivets: true });
    plate(b, 32, 9.5, 9.5, 12.5, S, { dark: true, chamfer: true, rivets: true });
    rect(b, 8.5, 12.5, 5.5, 2.5, S, TRIM);
    rect(b, 34, 12.5, 5.5, 2.5, S, TRIM);
    plate(b, 13, 10.5, 22, 16, S, { chamfer: true, rivets: true });
    plate(b, 18, 5.5, 12, 6, S, { chamfer: true });
    opticVisor(b, 20, 7.5, 8, 2, S);
    // Glowing hexagonal Obsidian Shield core emitter
    poly(b, [[20, 14.5], [28, 14.5], [30.5, 19], [28, 23.5], [20, 23.5], [17.5, 19]], S, G0);
    poly(b, [[21, 15.5], [27, 15.5], [29, 19], [27, 22.5], [21, 22.5], [19, 19]], S, OPTIC);
    save(b, "body_monolith");
  }

  // body_prime (Suara Pertama: Crowned Apex Sentinel Boss + floating harmonic wing-fins)
  {
    const b = new P.Buf(W, H);
    // Floating harmonic wing-halos
    poly(b, [[3, 4], [12, 8.5], [13, 21], [6, 17]], S, G3);
    poly(b, [[3, 4], [12, 8.5], [11, 11], [4, 7]], S, G4);
    poly(b, [[45, 4], [36, 8.5], [35, 21], [42, 17]], S, G1);
    rect(b, 6.5, 8, 3, 9, S, OPTIC);
    rect(b, 38.5, 8, 3, 9, S, OPTIC);
    // Regal tapered apex torso
    poly(b, [[14, 11], [34, 11], [31, 26], [17, 26]], S, G2);
    poly(b, [[14, 11], [24, 11], [22.5, 26], [17, 26]], S, G3);
    // Tall spire crown head
    poly(b, [[18, 11], [24, 0.5], [30, 11]], S, G4);
    poly(b, [[24, 0.5], [30, 11], [24, 11]], S, G2);
    opticVisor(b, 22.5, 4.5, 3, 6, S);
    rect(b, 15, 12.5, 18, 2, S, TRIM);
    opticVisor(b, 20.5, 17, 7, 6, S);
    save(b, "body_prime");
  }

  // =========================================================================
  // 4. ARMS & WEAPONS (8 ASSEMBLIES)
  // =========================================================================

  // Helper: Articulated sculpted mecha shoulder pauldron + elbow + forearm
  const drawMechArmBase = (b) => {
    plate(b, 11, 12, 8.5, 6.5, S, { chamfer: true, rivets: true }); // Shoulder pauldron
    rect(b, 12.5, 13.5, 5, 1.5, S, TRIM);
    rect(b, 13, 18, 4.5, 2.5, S, G0); // Articulated elbow joint
    plate(b, 12, 19.5, 7.5, 5, S, { chamfer: true }); // Armored forearm gauntlet
  };

  // arm_rifle: ITP-35 Tactical Bullpup Rifle with scope, magazine & muzzle brake
  {
    const b = new P.Buf(W, H);
    drawMechArmBase(b);
    plate(b, 18, 19, 17, 4.5, S, { dark: true }); // Receiver body
    rect(b, 20, 19, 14, 1.5, S, G3); // Top rail
    plate(b, 22, 16.5, 7, 2.5, S, { dark: true }); // Optical scope
    rect(b, 27.5, 17, 1.5, 1.5, S, OPTIC); // Scope lens
    rect(b, 21, 23.5, 4, 3, S, G0); // Magazine
    rect(b, 35, 20, 6.5, 2, S, G2); // Barrel
    rect(b, 40, 19.5, 3.5, 3, S, TRIM); // Compensator muzzle brake
    save(b, "arm_rifle");
  }

  // arm_shotgun: Heavy CQC Scattergun with ventilated heat-shield barrel
  {
    const b = new P.Buf(W, H);
    drawMechArmBase(b);
    plate(b, 18, 18, 17, 6.5, S, { dark: true, chamfer: true });
    rect(b, 20, 18.5, 13, 2, S, G3);
    vents(b, 23, 21, 8, 2, S);
    rect(b, 34, 18, 5, 6, S, TRIM); // Heavy choke muzzle
    rect(b, 38, 19.5, 1.5, 3, S, G0); // Bore hole
    save(b, "arm_shotgun");
  }

  // arm_melee: Wavy Malay Vibro-Keris plasma blade with golden pamur hilt!
  {
    const b = new P.Buf(W, H);
    drawMechArmBase(b);
    plate(b, 18.5, 17.5, 4.5, 7, S, { chamfer: true }); // Sculpted hilt guard
    rect(b, 20, 18.5, 2, 5, S, TRIM);
    // Authentic wavy luk Vibro-Keris blade silhouette
    poly(b, [
      [23, 18], [28, 15.5], [34, 19.5], [40, 16.5], [45.5, 18.5],
      [40.5, 21], [34, 23], [28, 19.5], [23, 22.5]
    ], S, TRIM);
    // Razor white plasma spine + glowing cyan vibro-edge
    poly(b, [
      [24, 19], [28.5, 17], [34.5, 20.5], [40.5, 18], [44.5, 19],
      [40, 19.5], [34.5, 21.5], [28.5, 18.5]
    ], S, G4);
    rect(b, 41, 18, 4.5, 2, S, OPTIC);
    save(b, "arm_melee");
  }

  // arm_railgun: Long twin-rail electromagnetic accelerator with glowing capacitor coils
  {
    const b = new P.Buf(W, H);
    drawMechArmBase(b);
    plate(b, 18, 17, 13, 6.5, S, { dark: true, chamfer: true });
    // Upper & lower parallel accelerator rails
    plate(b, 29, 17, 17, 2.2, S);
    plate(b, 29, 21.3, 17, 2.2, S, { dark: true });
    // Glowing cyan electromagnetic coil channel between rails
    rect(b, 24, 19.2, 21, 2, S, OPTIC);
    for (let cx = 29; cx <= 42; cx += 4) {
      rect(b, cx, 16.5, 1.5, 7.5, S, TRIM);
    }
    save(b, "arm_railgun");
  }

  // arm_missile: 6-Tube armored micro-missile pod with visible crimson warhead tips
  {
    const b = new P.Buf(W, H);
    drawMechArmBase(b);
    plate(b, 19, 13, 16, 12, S, { chamfer: true, rivets: true });
    rect(b, 21, 14.5, 12, 9, S, G0);
    // 2 rows x 3 missile warhead tubes
    for (let r = 0; r < 2; r++) {
      for (let c = 0; c < 3; c++) {
        rect(b, 22 + c * 3.8, 15.5 + r * 4, 2.6, 2.8, S, CRIMSON);
        if (S === 2) fillRect(b, Math.round((22 + c * 3.8) * 2), Math.round((15.5 + r * 4) * 2), 2, 2, G4);
      }
    }
    rect(b, 19, 12.5, 16, 1.5, S, TRIM);
    save(b, "arm_missile");
  }

  // arm_emp: Petir-01 Twin-Prong Tesla Arc Emitter with suspended plasma sphere
  {
    const b = new P.Buf(W, H);
    drawMechArmBase(b);
    plate(b, 18, 16.5, 14, 8, S, { chamfer: true, rivets: true });
    rect(b, 20, 18, 10, 1.5, S, TRIM);
    rect(b, 20, 21.5, 10, 1.5, S, TRIM);
    // Twin copper/gold arc prongs
    plate(b, 31, 15, 10, 2.5, S);
    plate(b, 31, 23, 10, 2.5, S, { dark: true });
    rect(b, 39, 15, 2.5, 2.5, S, TRIM);
    rect(b, 39, 23, 2.5, 2.5, S, TRIM);
    // Glowing suspended EMP plasma core between prongs
    rect(b, 33, 18, 7, 4.5, S, OPTIC);
    if (S === 2) fillRect(b, 70, 38, 6, 4, G4);
    save(b, "arm_emp");
  }

  // arm_shield: Angled hexagonal royal Brunei tower shield with reactive boss
  {
    const b = new P.Buf(W, H);
    poly(b, [[29, 12], [38, 11], [41, 16], [40, 28], [34, 33], [29, 29]], S, G2);
    poly(b, [[29, 12], [35, 11.5], [34, 32], [29, 29]], S, G3);
    poly(b, [[35, 11.5], [38, 11], [41, 16], [40, 28], [34, 33]], S, G1);
    // Gold royal shield trim & glowing cyan reactive emblem
    rect(b, 31.5, 14, 6.5, 15, S, TRIM);
    opticVisor(b, 33, 17, 3.5, 8.5, S);
    save(b, "arm_shield");
  }

  // arm_broken: Sheared sparking shoulder stump
  {
    const b = new P.Buf(W, H);
    plate(b, 12, 13, 7, 7, S, { dark: true });
    rect(b, 17, 16, 4, 3, S, G0);
    rect(b, 18.5, 15, 3, 2.5, S, SPARK);
    rect(b, 16, 19.5, 2.5, 2, S, SPARK);
    save(b, "arm_broken");
  }

  // =========================================================================
  // 5. MODULAR BACKPACKS (5 ASSEMBLIES)
  // =========================================================================

  // backpack_std: Standard ITP thruster & comms whip pack
  {
    const b = new P.Buf(W, H);
    plate(b, 7, 11.5, 8.5, 13, S, { chamfer: true, rivets: true });
    rect(b, 9.5, 5.5, 1.5, 6.5, S, OPTIC);
    vents(b, 8.5, 14, 5.5, 3, S);
    rect(b, 8, 22, 6.5, 3, S, TRIM);
    save(b, "backpack_std");
  }

  // backpack_reactor: Pelantar-HV Twin-Core Fusion Reactor (+25 Output)
  {
    const b = new P.Buf(W, H);
    plate(b, 5, 9, 11, 16, S, { chamfer: true, rivets: true });
    rect(b, 6.5, 5, 2.5, 5, S, TRIM);
    rect(b, 11.5, 5, 2.5, 5, S, TRIM);
    opticVisor(b, 7, 11.5, 7, 4, S);
    opticVisor(b, 7, 17.5, 7, 4, S);
    save(b, "backpack_reactor");
  }

  // backpack_repair: Tamoi Nanite Med-Pack (3x Repair Charges)
  {
    const b = new P.Buf(W, H);
    plate(b, 6, 11, 10, 14, S, { chamfer: true, rivets: true });
    rect(b, 8.5, 7.5, 5, 4, S, G4);
    // Iconic glowing nanite medical cross emblem
    rect(b, 10, 13.5, 2, 8, S, OPTIC);
    rect(b, 7.5, 16.5, 7, 2, S, OPTIC);
    rect(b, 7, 23, 8, 2, S, TRIM);
    save(b, "backpack_repair");
  }

  // backpack_salvage: Bengkel Salvage Claw Arm (Range 2 Capture/Hijack)
  {
    const b = new P.Buf(W, H);
    plate(b, 6, 12, 9.5, 13, S, { chamfer: true, rivets: true });
    // Articulated overhead mechanical grappler crane claw
    poly(b, [[7, 12], [5, 5], [12, 4], [14, 7], [9, 8], [10, 12]], S, TRIM);
    rect(b, 11, 5.5, 3.5, 2, S, OPTIC);
    vents(b, 7.5, 15, 6, 3, S);
    save(b, "backpack_salvage");
  }

  // backpack_turbo: Bayu Turbo Thruster Wings (+2 Max AP & EMP-Jam Immune)
  {
    const b = new P.Buf(W, H);
    // Swept aerodynamic twin booster winglet
    poly(b, [[2, 7], [11, 10], [12, 22], [4, 18]], S, G3);
    poly(b, [[2, 7], [11, 10], [11, 12.5], [3, 9.5]], S, G4);
    plate(b, 7.5, 11, 8, 13, S, { chamfer: true });
    rect(b, 5, 12, 4, 2, S, TRIM);
    rect(b, 5, 22, 4, 3.5, S, OPTIC);
    rect(b, 10, 23, 4, 3.5, S, OPTIC);
    save(b, "backpack_turbo");
  }
}

buildAllParts(1, "48");
buildAllParts(2, "96");
console.log("v2.0.0 Sprites Upgrade COMPLETE: 28 modular mech parts rebuilt at 48x48 & 96x96 (56 PNGs)!");
