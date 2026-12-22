// Generates v7.0 nearest-filtered PS1 3D textures:
// 1. tex_mech_armor_v7.png (128x128) - weathered panel lines, rivets, vents, edge-wear silver chipping
// 2. tex_mech_joint.png (64x64) - dark gunmetal pistons, ribbed hydraulics & carbon weave
// 3. 4 panoramic 512x256 PS1 skybox domes for Brunei-Muara, Belait, Tutong, Temburong!
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const OUT = path.join(__dirname, '..', 'game', 'assets', 'textures_3d');
fs.mkdirSync(OUT, { recursive: true });

function crc32(buf) {
  let c = 0xffffffff;
  for (let i = 0; i < buf.length; i++) {
    c ^= buf[i];
    for (let k = 0; k < 8; k++) c = (c >>> 1) ^ (c & 1 ? 0xedb88320 : 0);
  }
  return (c ^ 0xffffffff) >>> 0;
}
function chunk(type, data) {
  const len = Buffer.alloc(4); len.writeUInt32BE(data.length, 0);
  const t = Buffer.from(type, 'ascii');
  const crc = Buffer.alloc(4); crc.writeUInt32BE(crc32(Buffer.concat([t, data])), 0);
  return Buffer.concat([len, t, data, crc]);
}
function writePng(file, w, h, rgba) {
  const sig = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(w, 0); ihdr.writeUInt32BE(h, 4);
  ihdr[8] = 8; ihdr[9] = 6;
  const rows = Buffer.alloc((w * 4 + 1) * h);
  for (let y = 0; y < h; y++) {
    rows[y * (w * 4 + 1)] = 0;
    rgba.copy(rows, y * (w * 4 + 1) + 1, y * w * 4, (y + 1) * w * 4);
  }
  const png = Buffer.concat([sig, chunk('IHDR', ihdr), chunk('IDAT', zlib.deflateSync(rows)), chunk('IEND', Buffer.alloc(0))]);
  fs.writeFileSync(path.join(OUT, file), png);
}
function hash(x, y, s = 1337) {
  let n = Math.imul(x + s, 374761393) + Math.imul(y - s, 668265263);
  n = (n ^ (n >>> 13)) >>> 0;
  n = Math.imul(n, 1274126177) >>> 0;
  return ((n ^ (n >>> 16)) >>> 0) / 4294967295;
}
function clamp(v, lo = 0, hi = 255) { return Math.max(lo, Math.min(hi, Math.round(v))); }
function lerp(a, b, t) { return a + (b - a) * t; }
function lerpCol(c1, c2, t) {
  return [lerp(c1[0], c2[0], t), lerp(c1[1], c2[1], t), lerp(c1[2], c2[2], t)];
}
function setPx(buf, w, x, y, r, g, b, a = 255) {
  const i = (y * w + x) * 4;
  buf[i] = clamp(r); buf[i + 1] = clamp(g); buf[i + 2] = clamp(b); buf[i + 3] = clamp(a);
}

// 1. tex_mech_armor_v7.png (128x128) - Neutral light-gray weathered military plate so albedo_color tints crisply!
{
  const W = 128, H = 128, buf = Buffer.alloc(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      // Base brushed metal grain + subtle grime mottling
      let v = 210 + (hash(x, y, 7) - 0.5) * 18 + (hash(x >> 2, y >> 2, 19) - 0.5) * 22;
      // Subtle vertical directional wear streaks
      v += (hash(x >> 1, y >> 4, 91) - 0.5) * 12;

      // Crisp 64x64 armor panel borders with dark seam + bright silver edge chipping!
      const lx = x % 64, ly = y % 64;
      const onSeam = (lx === 0 || ly === 0 || lx === 63 || ly === 63);
      const onBevelHi = (lx === 1 || ly === 1 || lx === 62 || ly === 62);
      const onInnerGroove = (lx === 18 && ly > 10 && ly < 54) || (ly === 42 && lx > 10 && lx < 54);
      if (onSeam) {
        v = 92;
      } else if (onBevelHi) {
        // Worn metallic edge highlights (exact Ref 5 & 8 look!)
        v = hash(x, y, 31) > 0.35 ? 248 : 226;
      } else if (onInnerGroove) {
        v -= 58;
      }

      // Corner rivets inside each 64x64 armor panel
      const rivets = [[6, 6], [57, 6], [6, 57], [57, 57], [32, 6], [32, 57]];
      for (const [rx, ry] of rivets) {
        const d2 = (lx - rx) * (lx - rx) + (ly - ry) * (ly - ry);
        if (d2 <= 1) v = 104;
        else if (d2 <= 3 && lx >= rx && ly >= ry) v = 244;
      }

      // Louvered exhaust vent slats in upper-right quadrant of panel
      if (lx >= 36 && lx <= 54 && ly >= 14 && ly <= 32) {
        if ((ly - 14) % 4 === 0) v = 86;
        else if ((ly - 14) % 4 === 1) v = 132;
      }

      // Subtle diagonal tactical warning chevron strip near bottom edge
      if (ly >= 48 && ly <= 53 && lx >= 8 && lx <= 30) {
        if (((lx + ly) >> 2) % 2 === 0) v -= 34;
      }

      // Occasional crisp battle-wear scratch marks
      if (hash(x >> 1, y, 404) > 0.992) v = 246;
      setPx(buf, W, x, y, v, v, Math.min(255, v + 3), 255);
    }
  }
  writePng('tex_mech_armor_v7.png', W, H, buf);
}

// 2. tex_mech_joint.png (64x64) - Dark gunmetal hydraulic ribbing & carbon mesh
{
  const W = 64, H = 64, buf = Buffer.alloc(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      let v = 128 + (hash(x, y, 77) - 0.5) * 16;
      // Horizontal ribbed hydraulic hose rings
      if (y % 6 === 0) v = 64;
      else if (y % 6 === 1) v = 172;
      // Subtle cross-hatch carbon mesh
      if ((x + y) % 8 === 0) v -= 22;
      setPx(buf, W, x, y, v, v + 2, v + 6, 255);
    }
  }
  writePng('tex_mech_joint.png', W, H, buf);
}

// 3. Panoramic 512x256 PS1 Skybox Domes (4 Brunei Districts!)
function makeSky(file, cfg) {
  const W = 512, H = 256, buf = Buffer.alloc(W * H * 4);
  const bayer = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]];
  for (let y = 0; y < H; y++) {
    const v = y / (H - 1); // 0 = zenith, 0.5 = horizon, 1 = nadir
    for (let x = 0; x < W; x++) {
      const u = x / W;
      let col;
      if (v < 0.48) {
        const t = Math.pow(v / 0.48, 1.35);
        col = lerpCol(cfg.zenith, cfg.mid, t);
        if (v > 0.30) {
          const ht = (v - 0.30) / 0.18;
          col = lerpCol(col, cfg.horizon, ht * ht);
        }
      } else if (v < 0.55) {
        const t = (v - 0.48) / 0.07;
        col = lerpCol(cfg.horizon, cfg.sea, t);
      } else {
        const t = Math.min(1, (v - 0.55) / 0.45);
        col = lerpCol(cfg.sea, cfg.nadir, t);
      }

      // Layered dramatic PS1 equatorial cloud bands above horizon
      if (v > 0.12 && v < 0.47) {
        const ang = u * Math.PI * 2;
        const w1 = Math.sin(ang * 3 + cfg.seed) * 0.5 + Math.cos(ang * 7 - cfg.seed * 1.4) * 0.3 + Math.sin(ang * 13 + y * 0.08) * 0.2;
        const band = Math.exp(-Math.pow((v - 0.34 - w1 * 0.05) / 0.065, 2));
        const puff = hash(Math.floor(x / 6), Math.floor(y / 4), cfg.seed * 11);
        const cmix = Math.max(0, Math.min(1, band * (0.45 + puff * 0.55)));
        col = lerpCol(col, cfg.cloud, cmix * 0.65);
      }

      // Distant silhouetted Borneo ridge / skyline along horizon (v = 0.45..0.50)
      const ridgeH = 0.495 - (Math.sin(u * Math.PI * 6 + cfg.seed) * 0.015 + Math.cos(u * Math.PI * 14) * 0.008 + (cfg.hills || 0) * Math.abs(Math.sin(u * Math.PI * 4)));
      if (v >= ridgeH && v <= 0.515) {
        col = lerpCol(col, cfg.ridge, 0.85);
      }

      // Subtle warm sun/moon glow in one azimuth quadrant
      const du = Math.min(Math.abs(u - cfg.sunU), 1 - Math.abs(u - cfg.sunU));
      const dv = v - 0.40;
      const sd = Math.sqrt(du * du * 4.0 + dv * dv * 2.5);
      if (sd < 0.36) {
        const glow = Math.pow(1 - sd / 0.36, 2.2);
        col = lerpCol(col, cfg.sunCol, glow * 0.72);
      }

      // Authentic PS1 subtle 4x4 ordered Bayer dithering for crisp retro sky gradients!
      const d = (bayer[y & 3][x & 3] / 16 - 0.5) * 6.0;
      setPx(buf, W, x, y, col[0] + d, col[1] + d, col[2] + d, 255);
    }
  }
  writePng(file, W, H, buf);
}

makeSky('tex_sky_brunei_muara.png', {
  seed: 1, sunU: 0.28, hills: 0.012,
  zenith: [14, 24, 48], mid: [34, 58, 92], horizon: [196, 134, 88],
  cloud: [232, 178, 128], sunCol: [255, 224, 156],
  ridge: [24, 34, 52], sea: [26, 48, 72], nadir: [10, 18, 30]
});
makeSky('tex_sky_belait.png', {
  seed: 5, sunU: 0.72, hills: 0.008,
  zenith: [18, 20, 36], mid: [48, 38, 56], horizon: [198, 102, 54],
  cloud: [152, 92, 74], sunCol: [255, 176, 92],
  ridge: [28, 22, 32], sea: [24, 28, 42], nadir: [12, 14, 22]
});
makeSky('tex_sky_tutong.png', {
  seed: 9, sunU: 0.42, hills: 0.018,
  zenith: [20, 38, 46], mid: [44, 78, 82], horizon: [142, 182, 174],
  cloud: [186, 214, 206], sunCol: [224, 244, 232],
  ridge: [26, 52, 52], sea: [24, 46, 54], nadir: [12, 24, 30]
});
makeSky('tex_sky_temburong.png', {
  seed: 13, sunU: 0.60, hills: 0.032,
  zenith: [12, 30, 28], mid: [26, 66, 52], horizon: [104, 168, 130],
  cloud: [154, 208, 176], sunCol: [204, 246, 212],
  ridge: [16, 44, 32], sea: [14, 34, 28], nadir: [8, 18, 16]
});

console.log('Generated v7.0 PS1 3D armor, joint & 4 district skybox textures in', OUT);
