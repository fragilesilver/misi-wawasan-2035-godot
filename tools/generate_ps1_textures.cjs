#!/usr/bin/env node
// v3.0.0 Gritty 1999 PS1 Low-Poly 3D Texture Generator (powered by codixel/core/pixel.js)
// Generates 12 crisp 64x64 nearest-filtered weathered PS1 textures (<30 KB total!)
// for Allwinner H700 Mali-G31 MP2 GLES3 3D maps & modular Wanzers.

const path = require("path");
const fs = require("fs");
const P = require("../references/codixel/core/pixel.js");
const { C, fillRect } = require("./art_helpers_v11.cjs");

const OUT = path.join(__dirname, "..", "game", "assets", "textures_3d");
fs.mkdirSync(OUT, { recursive: true });

function makeTex(name, fn) {
  const b = new P.Buf(64, 64);
  for (let y = 0; y < 64; y++) {
    for (let x = 0; x < 64; x++) {
      const n = P.noise(x * 0.22, y * 0.22);
      const grain = P.noise(x * 0.65 + 11, y * 0.65 + 7);
      b.pset(x, y, C(fn(x, y, n, grain)));
    }
  }
  P.save(b, path.join(OUT, `${name}.png`));
}

// 1. Weathered Brunei Kampong Ayer Composite Stilt Wood + Cyan Edge Piping
makeTex("tex_stilt_wood", (x, y, n, g) => {
  if (y < 2 || y >= 62) return "#38BDF8";
  const plank = Math.floor(y / 8);
  if (y % 8 === 0) return "#26180F";
  if ((x + plank * 17) % 32 === 0) return "#2C1C12";
  const v = 0.4 + (plank % 3) * 0.14 + (n - 0.5) * 0.22 + (g - 0.5) * 0.12;
  const ramp = ["#3E2819", "#5C3C26", "#785035", "#946646", "#AD7B56"];
  return ramp[Math.max(0, Math.min(4, Math.floor(v * 5)))];
});

// 2. Deep Night Brunei River Water with Ripples & Golden Shimmer
makeTex("tex_water_brunei", (x, y, n, g) => {
  const wave = Math.sin(x * 0.28 + y * 0.12) * 0.3 + Math.cos(y * 0.35) * 0.2;
  const v = 0.45 + wave * 0.35 + (n - 0.5) * 0.25;
  if (v > 0.80 && (x + y) % 7 === 0) return "#E6B84C";
  const ramp = ["#091726", "#0F243B", "#163554", "#1F4D73", "#2E7499"];
  return ramp[Math.max(0, Math.min(4, Math.floor(v * 5)))];
});

// 3. Gritty PS1 Urban Concrete / Cyber-Bridge Deck with Scuffs & Hazard Edges
makeTex("tex_bridge_concrete", (x, y, n, g) => {
  if (x < 3 || x >= 61) return ((x + y) % 8 < 4) ? "#C29230" : "#1F2630";
  if (x % 32 === 0 || y % 32 === 0) return "#252E3B";
  const v = 0.48 + (n - 0.5) * 0.24 + (g - 0.5) * 0.20;
  const ramp = ["#2F3845", "#434E5E", "#5A677A", "#738296", "#8E9DB2"];
  return ramp[Math.max(0, Math.min(4, Math.floor(v * 5)))];
});

// 4. Weathered Solar-Shingle Rooftop Panels
makeTex("tex_rooftop_solar", (x, y, n, g) => {
  if (x < 2 || x >= 62 || y < 2 || y >= 62) return "#C89D3C";
  if (x % 16 === 0 || y % 8 === 0) return "#0E1B2B";
  const v = 0.45 + (64 - y) / 140 + (g - 0.5) * 0.16;
  const ramp = ["#162B45", "#203E63", "#2C5587", "#3D71AD", "#5B92CC"];
  return ramp[Math.max(0, Math.min(4, Math.floor(v * 5)))];
});

// 5. Glowing Wawasan Power Relay Pad (+2/+3 AP)
makeTex("tex_relay_pad", (x, y, n, g) => {
  const dx = Math.abs(x - 32), dy = Math.abs(y - 32);
  const d = Math.max(dx, dy);
  if (d < 8) return "#E0FFFA";
  if (d < 14) return "#4CE0D2";
  if (d < 18) return "#E6B84C";
  if (x < 3 || x >= 61 || y < 3 || y >= 61) return "#E6B84C";
  if ((x % 8 === 0) || (y % 8 === 0)) return "#1D3B59";
  return (g > 0.55) ? "#162E47" : "#102338";
});

// 6. Bruneian Golden Civic Pillar & Weathered Limestone Wall
makeTex("tex_pillar_gold", (x, y, n, g) => {
  if (y < 10 || y > 54) return (g > 0.5) ? "#E6B84C" : "#BA8C2A";
  if (x > 29 && x < 35) return "#4CE0D2";
  const v = 0.5 + (n - 0.5) * 0.25 + (g - 0.5) * 0.15;
  const ramp = ["#736759", "#948674", "#B5A692", "#CFC2B0", "#E6DCCD"];
  return ramp[Math.max(0, Math.min(4, Math.floor(v * 5)))];
});

// 7. Tutong Mangrove Peat Mud & Roots
makeTex("tex_mangrove_mud", (x, y, n, g) => {
  const root = Math.sin(x * 0.18 + n * 4.0) * Math.cos(y * 0.18);
  if (root > 0.58) return "#3B573A";
  const v = 0.42 + (n - 0.5) * 0.35 + (g - 0.5) * 0.18;
  const ramp = ["#16241B", "#243627", "#364A34", "#4D5C40", "#636B49"];
  return ramp[Math.max(0, Math.min(4, Math.floor(v * 5)))];
});

// 8. Belait Offshore Industrial Diamond-Plate Steel (Rust-Streaked PS1 Grit!)
makeTex("tex_steel_offshore", (x, y, n, g) => {
  if (x % 16 === 0 || y % 16 === 0) return "#1B2129";
  const tread = ((x + y) % 8 === 0 && (x - y + 64) % 8 < 3);
  if (tread) return "#758291";
  if (n > 0.72) return "#6B442A"; // Authentic offshore sea-salt rust patch!
  const v = 0.45 + (n - 0.5) * 0.22 + (g - 0.5) * 0.18;
  const ramp = ["#262E38", "#38424F", "#4B5766", "#5E6C7D", "#788699"];
  return ramp[Math.max(0, Math.min(4, Math.floor(v * 5)))];
});

// 9. Belait Pressurized Hydrogen Pipeline (Hazard Stripes + Cyan Core Band)
makeTex("tex_pipeline_h2", (x, y, n, g) => {
  if (y > 22 && y < 42) return (g > 0.5) ? "#38BDF8" : "#0EA5E9";
  if (y < 10 || y > 54) return ((x + y) % 10 < 5) ? "#F97316" : "#18181B";
  return (g > 0.5) ? "#52525B" : "#3F3F46";
});

// 10. Ulu Temburong Canopy Skybridge Decking
makeTex("tex_canopy_bridge", (x, y, n, g) => {
  if (x < 3 || x >= 61) return "#80FFDB";
  if (y % 6 === 0) return "#1E3828";
  const v = 0.48 + (n - 0.5) * 0.25 + (g - 0.5) * 0.15;
  const ramp = ["#274230", "#3B5E42", "#527550", "#736348", "#8F7755"];
  return ramp[Math.max(0, Math.min(4, Math.floor(v * 5)))];
});

// 11. Temburong Bio-Dome Hex Conservatory Glass Floor
makeTex("tex_biodome_glass", (x, y, n, g) => {
  if (x % 16 === 0 || y % 16 === 0 || (x + y) % 32 === 0) return "#6FFFE9";
  const v = 0.48 + (n - 0.5) * 0.22 + (g - 0.5) * 0.14;
  const ramp = ["#10332C", "#184A40", "#226658", "#2E8573", "#40A894"];
  return ramp[Math.max(0, Math.min(4, Math.floor(v * 5)))];
});

// 12. Gritty PS1 Weathered Riveted Mech Armor (multiplied by FactionPalette albedo!)
makeTex("tex_mech_armor", (x, y, n, g) => {
  if (x === 0 || y === 0 || x === 31 || y === 31) return "#4A4A4A"; // Panel seam
  if (x === 1 || y === 1 || x === 32 || y === 32) return "#E6E6E6"; // Bevel highlight
  // Corner rivets
  if ((x % 32 === 4 || x % 32 === 28) && (y % 32 === 4 || y % 32 === 28)) return "#363636";
  // Subtle grime & oil-streak dithering
  const v = 0.72 + (n - 0.5) * 0.22 + (g - 0.5) * 0.16;
  const ramp = ["#7A7A7A", "#9E9E9E", "#BDBDBD", "#D6D6D6", "#ECECEC"];
  return ramp[Math.max(0, Math.min(4, Math.floor(v * 5)))];
});

console.log("Generated 12 gritty 1999 PS1 64x64 3D textures cleanly!");
