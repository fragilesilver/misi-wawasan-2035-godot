// Generates v7.2 procedural 3D weapon VFX textures into game/assets/textures_3d/:
// 1. vfx_muzzle_side.png    (256x128) - Organic fiery side muzzle flame plume (white->yellow->orange->red)
// 2. vfx_muzzle_front.png   (128x128) - Ragged multi-pronged starburst muzzle flash (front view)
// 3. vfx_muzzle_energy.png  (256x128) - Grayscale/white-core energy muzzle flare (tintable cyan/violet/emerald)
// 4. vfx_fireball.png       (128x128) - Turbulent incandescent explosion fireball puff
// 5. vfx_smoke_plume.png    (128x128) - Billowing multi-lobed volumetric smoke cloud (tintable white/soot)
// 6. vfx_lightning_beam.png (256x64)  - Crackling jagged electric lightning & branching plasma ribbon
// 7. vfx_trail_comet.png    (256x64)  - Glowing comet/tracer projectile streak with spark wake
// 8. vfx_spark_streak.png   (128x64)  - Sharp incandescent flying spark / ember streak
// 9. vfx_slash_crescent.png (256x128) - Sweeping curved Vibro-Keris plasma crescent slash
// 10. vfx_shockwave_ring.png (128x128) - Radial energy shockwave ring with plasma noise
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

function hash2(ix, iy, seed = 101) {
  let n = Math.imul(ix + seed * 17, 374761393) + Math.imul(iy - seed * 31, 668265263);
  n = (n ^ (n >>> 13)) >>> 0;
  n = Math.imul(n, 1274126177) >>> 0;
  return ((n ^ (n >>> 16)) >>> 0) / 4294967295;
}
function smoothstep(t) { return t * t * (3 - 2 * t); }
function vnoise(x, y, seed = 101) {
  const ix = Math.floor(x), iy = Math.floor(y);
  const fx = smoothstep(x - ix), fy = smoothstep(y - iy);
  const a = hash2(ix, iy, seed), b = hash2(ix + 1, iy, seed);
  const c = hash2(ix, iy + 1, seed), d = hash2(ix + 1, iy + 1, seed);
  return (a + (b - a) * fx) * (1 - fy) + (c + (d - c) * fx) * fy;
}
function fbm(x, y, oct = 4, seed = 101) {
  let sum = 0, amp = 0.5, freq = 1, norm = 0;
  for (let i = 0; i < oct; i++) {
    sum += vnoise(x * freq, y * freq, seed + i * 29) * amp;
    norm += amp;
    amp *= 0.5;
    freq *= 2.07;
  }
  return sum / norm;
}
function clamp01(v) { return Math.max(0, Math.min(1, v)); }
function setPx(buf, w, x, y, r, g, b, a) {
  const i = (y * w + x) * 4;
  buf[i] = Math.round(clamp01(r) * 255);
  buf[i + 1] = Math.round(clamp01(g) * 255);
  buf[i + 2] = Math.round(clamp01(b) * 255);
  buf[i + 3] = Math.round(clamp01(a) * 255);
}
function fireRamp(t) {
  // Multi-stop incandescent fire color ramp (deep red -> fiery orange -> hot gold -> blinding white)
  t = clamp01(t);
  if (t < 0.28) {
    const k = t / 0.28;
    return [0.45 + 0.50 * k, 0.06 + 0.14 * k, 0.01 + 0.02 * k];
  } else if (t < 0.58) {
    const k = (t - 0.28) / 0.30;
    return [0.95 + 0.05 * k, 0.20 + 0.44 * k, 0.03 + 0.07 * k];
  } else if (t < 0.82) {
    const k = (t - 0.58) / 0.24;
    return [1.0, 0.64 + 0.30 * k, 0.10 + 0.46 * k];
  } else {
    const k = (t - 0.82) / 0.18;
    return [1.0, 0.94 + 0.06 * k, 0.56 + 0.44 * k];
  }
}

// 1. vfx_muzzle_side.png (256x128) - Fiery side muzzle plume (barrel on left, tongues shooting right)
{
  const W = 256, H = 128, buf = Buffer.alloc(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const u = x / (W - 1);          // 0 at barrel, 1 at tip
      const v = (y / (H - 1)) * 2 - 1; // -1..1 vertically
      // Teardrop / expanding jet envelope that tapers sharply at tip
      const width = 0.16 + 0.58 * Math.pow(u, 0.42) * Math.pow(1 - u, 0.65) * 2.1;
      const n1 = fbm(u * 6.5 - 0.4, v * 4.5 + 3.2, 5, 17);
      const n2 = fbm(u * 14.0, v * 9.0 + n1 * 2.2, 4, 53);
      const turb = (n1 * 0.65 + n2 * 0.35);
      // Lick tongues flaring slightly up/down near mid-plume
      const dist = Math.abs(v + (n1 - 0.5) * 0.32 * u) / Math.max(0.06, width);
      const base = clamp01(1.0 - Math.pow(dist, 1.45) - u * 0.28 + (turb - 0.44) * 0.95);
      // Blinding hot core right at barrel mouth (u < 0.35)
      const core = Math.exp(-Math.pow(u / 0.30, 1.7) - Math.pow(v / 0.24, 2.0));
      // Fade cleanly to zero at image edges
      const edgeFade = clamp01(Math.min(u / 0.04, (1 - u) / 0.10, (1 - Math.abs(v)) / 0.12));
      const energy = clamp01((base * 0.82 + core * 0.95) * edgeFade);
      // Scattered micro-sparks around flame tip
      const sp = (u > 0.35 && u < 0.95 && hash2(x >> 1, y >> 1, 409) > 0.9965 && Math.abs(v) < 0.72) ? 0.85 : 0.0;
      const eTot = clamp01(energy + sp);
      const [r, g, b] = fireRamp(Math.pow(eTot, 0.82));
      const a = clamp01(Math.pow(eTot, 0.78) * 1.15);
      setPx(buf, W, x, y, r, g, b, a);
    }
  }
  writePng('vfx_muzzle_side.png', W, H, buf);
}

// 2. vfx_muzzle_front.png (128x128) - Ragged 5-prong starburst muzzle flash (front view)
{
  const W = 128, H = 128, buf = Buffer.alloc(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const dx = (x / (W - 1)) * 2 - 1;
      const dy = (y / (H - 1)) * 2 - 1;
      const r = Math.hypot(dx, dy);
      const ang = Math.atan2(dy, dx);
      // 5 irregular spiky flame prongs + high-frequency turbulence
      const spikes = 0.55 + 0.45 * Math.pow(0.5 + 0.5 * Math.cos(ang * 5.0 + 0.4), 1.6)
                   + 0.22 * Math.pow(0.5 + 0.5 * Math.cos(ang * 3.0 - 1.1), 2.0);
      const n = fbm(dx * 5.2 + 4.1, dy * 5.2 + 7.3, 5, 89);
      const reach = spikes * (0.62 + n * 0.42);
      const body = clamp01(1.0 - r / Math.max(0.15, reach));
      const core = Math.exp(-r * r * 11.5);
      const edgeFade = clamp01((0.98 - r) / 0.14);
      const energy = clamp01((Math.pow(body, 1.15) * (0.55 + n * 0.75) + core * 1.15) * edgeFade);
      const [cr, cg, cb] = fireRamp(Math.pow(energy, 0.80));
      setPx(buf, W, x, y, cr, cg, cb, clamp01(Math.pow(energy, 0.72) * 1.18));
    }
  }
  writePng('vfx_muzzle_front.png', W, H, buf);
}

// 3. vfx_muzzle_energy.png (256x128) - Tintable energy plasma muzzle burst (white core, smooth cyan-ready alpha)
{
  const W = 256, H = 128, buf = Buffer.alloc(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const u = x / (W - 1);
      const v = (y / (H - 1)) * 2 - 1;
      const wEnv = 0.14 + 0.62 * Math.pow(u, 0.35) * Math.pow(1 - u, 0.78) * 1.9;
      const n = fbm(u * 8.0, v * 6.5, 5, 131);
      const rays = 0.68 + 0.32 * Math.cos(v * 14.0 + n * 4.0);
      const dist = Math.abs(v) / Math.max(0.05, wEnv);
      const edgeFade = clamp01(Math.min(u / 0.03, (1 - u) / 0.08, (1 - Math.abs(v)) / 0.10));
      const core = Math.exp(-Math.pow(u / 0.28, 1.5) - Math.pow(v / 0.22, 2.0));
      const e = clamp01((clamp01(1 - dist * 0.92 + (n - 0.45) * 0.72) * rays + core * 1.1) * edgeFade);
      // Pure white with alpha carrying the flame energy so albedo_color tints to any sci-fi hue!
      const c = 0.72 + 0.28 * Math.pow(e, 0.6);
      setPx(buf, W, x, y, c, c, c, clamp01(Math.pow(e, 0.85) * 1.15));
    }
  }
  writePng('vfx_muzzle_energy.png', W, H, buf);
}

// 4. vfx_fireball.png (128x128) - Billowing incandescent explosion fireball puff
{
  const W = 128, H = 128, buf = Buffer.alloc(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const dx = (x / (W - 1)) * 2 - 1;
      const dy = (y / (H - 1)) * 2 - 1;
      const r = Math.hypot(dx, dy);
      const n1 = fbm(dx * 3.4 + 2.7, dy * 3.4 + 5.1, 5, 211);
      const n2 = fbm(dx * 7.5 + n1 * 1.8, dy * 7.5 - n1 * 1.5, 4, 239);
      const cloud = clamp01(1.0 - r * 1.04 + (n1 * 0.65 + n2 * 0.35 - 0.48) * 0.85);
      const edgeFade = clamp01((0.98 - r) / 0.16);
      const density = clamp01(cloud * edgeFade);
      // Hot incandescent core inside billowing turbulent outer fire lobes
      const heat = clamp01(density * 0.78 + Math.exp(-r * r * 5.2) * 0.55 + (n2 - 0.5) * 0.32);
      const [cr, cg, cb] = fireRamp(heat);
      const a = clamp01(Math.pow(density, 0.72) * 1.15);
      setPx(buf, W, x, y, cr, cg, cb, a);
    }
  }
  writePng('vfx_fireball.png', W, H, buf);
}

// 5. vfx_smoke_plume.png (128x128) - Volumetric billowing smoke cloud (soft lit grayscale + alpha)
{
  const W = 128, H = 128, buf = Buffer.alloc(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const dx = (x / (W - 1)) * 2 - 1;
      const dy = (y / (H - 1)) * 2 - 1;
      const r = Math.hypot(dx, dy);
      const n1 = fbm(dx * 3.0 + 9.2, dy * 3.0 + 1.4, 5, 307);
      const n2 = fbm(dx * 6.2 + n1 * 1.4, dy * 6.2 + 4.0, 4, 331);
      const puff = clamp01(1.0 - r * 1.06 + (n1 * 0.7 + n2 * 0.3 - 0.5) * 0.72);
      const edgeFade = clamp01((0.97 - r) / 0.18);
      const a = clamp01(Math.pow(puff * edgeFade, 0.95) * 1.05);
      // Soft top-left directional shading for true volumetric smoke look!
      const shade = clamp01(0.58 + (-dx * 0.18 - dy * 0.24) + (n1 - 0.5) * 0.36);
      setPx(buf, W, x, y, shade, shade, shade * 1.02, a);
    }
  }
  writePng('vfx_smoke_plume.png', W, H, buf);
}

// 6. vfx_lightning_beam.png (256x64) - Jagged crackling electric lightning & plasma ribbon
{
  const W = 256, H = 64, buf = Buffer.alloc(W * H * 4);
  // Precompute two jagged bolt centerlines along X
  const boltA = new Float32Array(W);
  const boltB = new Float32Array(W);
  for (let x = 0; x < W; x++) {
    const u = x / (W - 1);
    const pin = Math.sin(u * Math.PI); // pinned near 0 at both ends
    const j1 = (vnoise(u * 14.0, 1.3, 419) - 0.5) * 0.58 + (vnoise(u * 34.0, 3.7, 431) - 0.5) * 0.24;
    const j2 = (vnoise(u * 11.0, 7.1, 443) - 0.5) * 0.82 + (vnoise(u * 28.0, 5.2, 457) - 0.5) * 0.28;
    boltA[x] = j1 * pin;
    boltB[x] = j2 * pin;
  }
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const u = x / (W - 1);
      const v = (y / (H - 1)) * 2 - 1;
      const dA = Math.abs(v - boltA[x]);
      const dB = Math.abs(v - boltB[x]);
      const coreA = Math.exp(-dA * dA * 95.0);
      const glowA = Math.exp(-dA * 5.8) * 0.72;
      const coreB = Math.exp(-dB * dB * 140.0) * 0.72;
      const glowB = Math.exp(-dB * 7.5) * 0.42;
      const endFade = clamp01(Math.min(u / 0.04, (1 - u) / 0.04));
      const vFade = clamp01((0.98 - Math.abs(v)) / 0.14);
      const core = clamp01((coreA + coreB) * endFade * vFade);
      const glow = clamp01((glowA + glowB) * endFade * vFade);
      // White-hot electric core with cool plasma tintable glow
      const r = clamp01(0.62 * glow + 1.0 * core);
      const g = clamp01(0.88 * glow + 1.0 * core);
      const b = clamp01(1.0 * glow + 1.0 * core);
      const a = clamp01(Math.max(core, glow * 0.95));
      setPx(buf, W, x, y, r, g, b, a);
    }
  }
  writePng('vfx_lightning_beam.png', W, H, buf);
}

// 7. vfx_trail_comet.png (256x64) - High-energy glowing comet/tracer streak (head right, turbulent spark wake left)
{
  const W = 256, H = 64, buf = Buffer.alloc(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const u = x / (W - 1); // 0 tail -> 1 bright head
      const v = (y / (H - 1)) * 2 - 1;
      const n = fbm(u * 12.0, v * 5.0 + 2.0, 4, 509);
      const head = Math.exp(-Math.pow((u - 0.88) / 0.11, 2.0) - Math.pow(v / 0.36, 2.0));
      const tailLen = u < 0.90 ? Math.pow(u / 0.90, 1.35) : clamp01((1 - u) / 0.10);
      const tailW = 0.16 + 0.34 * tailLen;
      const tailBody = Math.exp(-Math.pow((v + (n - 0.5) * 0.25 * (1 - u)) / Math.max(0.06, tailW), 2.0)) * tailLen;
      const sparkNoise = (u < 0.82 && Math.abs(v) < 0.72 && hash2(x >> 1, y >> 1, 541) > 0.985) ? tailLen * 0.95 : 0.0;
      const energy = clamp01((head * 1.25 + tailBody * (0.68 + n * 0.55) + sparkNoise) * clamp01((0.96 - Math.abs(v)) / 0.12));
      const c = 0.76 + 0.24 * Math.pow(energy, 0.5);
      setPx(buf, W, x, y, c, c, c, clamp01(Math.pow(energy, 0.78) * 1.15));
    }
  }
  writePng('vfx_trail_comet.png', W, H, buf);
}

// 8. vfx_spark_streak.png (128x64) - Sharp elongated incandescent spark / ember streak
{
  const W = 128, H = 64, buf = Buffer.alloc(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const u = (x / (W - 1)) * 2 - 1;
      const v = (y / (H - 1)) * 2 - 1;
      const core = Math.exp(-u * u * 3.8 - v * v * 28.0);
      const halo = Math.exp(-u * u * 2.2 - v * v * 8.0) * 0.55;
      const e = clamp01((core + halo) * clamp01((0.98 - Math.abs(u)) / 0.12) * clamp01((0.98 - Math.abs(v)) / 0.15));
      setPx(buf, W, x, y, 1.0, 0.96, 0.88, clamp01(e * 1.2));
    }
  }
  writePng('vfx_spark_streak.png', W, H, buf);
}

// 9. vfx_slash_crescent.png (256x128) - Sweeping tapered curved plasma blade slash arc
{
  const W = 256, H = 128, buf = Buffer.alloc(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const u = (x / (W - 1)) * 2 - 1; // -1..1
      const v = (y / (H - 1)) * 2 - 1; // -1..1
      // Center below canvas so a bold crescent sweeps across the middle of the texture
      const cy = 1.08;
      const rad = Math.hypot(u * 1.06, v - cy);
      const ang = Math.atan2(v - cy, u * 1.06); // -PI/2 at top center
      const arcSpan = clamp01(1.0 - Math.abs(ang + Math.PI / 2) / 0.88);
      const outerR = 1.72;
      const d = rad - outerR; // >0 outside blade, <0 trailing wake inside
      const wakeWidth = 0.14 + 0.56 * Math.pow(arcSpan, 0.75);
      let val = 0.0;
      if (d > 0) {
        val = Math.exp(-Math.pow(d / 0.075, 2.0));
      } else {
        val = Math.exp(-Math.pow(-d / Math.max(0.05, wakeWidth), 1.35));
      }
      const n = fbm(u * 7.5 + 3.0, v * 9.0, 4, 613);
      const streak = 0.65 + 0.45 * Math.sin((rad - outerR) * 28.0 + n * 4.0) * 0.5 + 0.28 * n;
      const edgeCore = Math.exp(-Math.pow(d / 0.052, 2.0)) * Math.pow(arcSpan, 0.45);
      const edgeFade = clamp01((0.97 - Math.abs(u)) / 0.08) * clamp01((0.97 - Math.abs(v)) / 0.08);
      const e = clamp01((val * Math.pow(arcSpan, 0.55) * streak + edgeCore * 0.95) * edgeFade);
      const c = clamp01(0.70 * e + 0.55 * edgeCore);
      setPx(buf, W, x, y, c, clamp01(c * 1.04), 1.0, clamp01(e * 1.25));
    }
  }
  writePng('vfx_slash_crescent.png', W, H, buf);
}

// 10. vfx_shockwave_ring.png (128x128) - Crisp radial plasma shockwave ring
{
  const W = 128, H = 128, buf = Buffer.alloc(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const dx = (x / (W - 1)) * 2 - 1;
      const dy = (y / (H - 1)) * 2 - 1;
      const r = Math.hypot(dx, dy);
      const n = fbm(dx * 5.5 + 1.7, dy * 5.5 + 8.3, 4, 709);
      const d = Math.abs(r - 0.74);
      const ring = Math.exp(-Math.pow(d / 0.085, 2.0));
      const inner = (r < 0.74) ? Math.exp(-Math.pow((0.74 - r) / 0.22, 1.5)) * 0.42 * (0.5 + n) : 0.0;
      const edgeFade = clamp01((0.98 - r) / 0.08);
      const e = clamp01((ring * (0.78 + n * 0.35) + inner) * edgeFade);
      setPx(buf, W, x, y, 0.92, 0.98, 1.0, clamp01(e * 1.15));
    }
  }
  writePng('vfx_shockwave_ring.png', W, H, buf);
}

// 11. vfx_thruster_plasma.png (256x128) - Electric ion/plasma jet with violet Mach diamonds & cyan outer cone (Ref 1 & 2!)
{
  const W = 256, H = 128, buf = Buffer.alloc(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const u = x / (W - 1);          // 0 nozzle mouth -> 1 trailing tip
      const v = (y / (H - 1)) * 2 - 1; // -1..1 across jet width
      const jetW = 0.56 * Math.pow(1.0 - u * 0.65, 0.75) + 0.08;
      const n = fbm(u * 10.0, v * 6.0 + 1.9, 4, 811);
      const streak = 0.72 + 0.36 * fbm(u * 18.0, v * 12.0, 3, 823);
      const radDist = Math.abs(v) / Math.max(0.06, jetW);
      // Concentric Mach shock diamonds pulsing along the jet axis
      const diamond = 0.5 + 0.5 * Math.cos(u * Math.PI * 6.5 - 0.5);
      const machCore = Math.exp(-Math.pow(v / (0.20 * (1.0 - u * 0.55) + 0.04), 2.0)) * (0.45 + 0.55 * diamond) * Math.pow(1.0 - u, 0.75);
      // Blinding white nozzle mouth glow
      const nozzle = Math.exp(-Math.pow(u / 0.16, 1.5) - Math.pow(v / 0.36, 2.0));
      // Smooth cyan outer ionized exhaust cone
      const outer = Math.exp(-Math.pow(radDist, 1.85)) * Math.pow(1.0 - u, 0.58) * (0.68 + n * 0.45) * streak;
      const edgeFade = clamp01(Math.min(u / 0.025, (1.0 - u) / 0.12, (1.0 - Math.abs(v)) / 0.10));
      const sp = (u > 0.45 && u < 0.96 && Math.abs(v) < 0.55 && hash2(x >> 1, y >> 1, 853) > 0.994) ? 0.90 : 0.0;
      const eCore = clamp01((nozzle * 1.35 + machCore * 0.95) * edgeFade);
      const eOuter = clamp01((outer * 0.95 + sp) * edgeFade);
      // Violet inner Mach band transitioning to electric cyan outer cone and blinding white nozzle
      const violetBand = Math.exp(-Math.pow((Math.abs(v) - 0.18 * (1.0 - u * 0.5)) / 0.14, 2.0)) * Math.pow(1.0 - u, 0.9) * edgeFade;
      const r = clamp01(0.18 * eOuter + 0.72 * violetBand + 1.0 * eCore);
      const g = clamp01(0.84 * eOuter + 0.34 * violetBand + 0.98 * eCore);
      const b = clamp01(1.00 * eOuter + 0.98 * violetBand + 1.0 * eCore);
      const a = clamp01(Math.max(eCore, eOuter * 0.92, violetBand * 0.85) * 1.15);
      setPx(buf, W, x, y, r, g, b, a);
    }
  }
  writePng('vfx_thruster_plasma.png', W, H, buf);
}

// 12. vfx_thruster_fire.png (256x128) - Roaring multi-diamond chemical afterburner jet flame (Ref 3!)
{
  const W = 256, H = 128, buf = Buffer.alloc(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const u = x / (W - 1);
      const v = (y / (H - 1)) * 2 - 1;
      const n1 = fbm(u * 9.0, v * 7.5 + 4.1, 5, 907);
      const n2 = fbm(u * 18.0, v * 11.0 + n1 * 2.0, 4, 929);
      const turb = n1 * 0.6 + n2 * 0.4;
      const jetW = 0.50 * Math.pow(1.0 - u * 0.52, 0.65) + 0.12 * turb;
      const d = Math.abs(v + (n1 - 0.5) * 0.24 * u) / Math.max(0.06, jetW);
      const diamond = 0.55 + 0.45 * Math.cos(u * Math.PI * 8.0);
      const body = clamp01((1.0 - Math.pow(d, 1.45) + (turb - 0.42) * 0.78) * Math.pow(1.0 - u * 0.75, 0.75));
      const core = Math.exp(-Math.pow(v / 0.22, 2.0)) * Math.pow(1.0 - u, 0.85) * diamond;
      const nozzle = Math.exp(-Math.pow(u / 0.18, 1.5) - Math.pow(v / 0.32, 2.0));
      const edgeFade = clamp01(Math.min(u / 0.025, (1.0 - u) / 0.10, (1.0 - Math.abs(v)) / 0.10));
      const heat = clamp01((body * 0.72 + core * 0.68 + nozzle * 0.95) * edgeFade);
      const [r, g, b] = fireRamp(Math.pow(heat, 0.84));
      const a = clamp01(Math.pow(clamp01((body + nozzle) * edgeFade), 0.76) * 1.18);
      setPx(buf, W, x, y, r, g, b, a);
    }
  }
  writePng('vfx_thruster_fire.png', W, H, buf);
}

// 13. vfx_ricochet_needle.png (128x32) - Razor-sharp white-hot metallic ricochet spark needle streak
{
  const W = 128, H = 32, buf = Buffer.alloc(W * H * 4);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const u = x / (W - 1);          // 0 trailing amber tail -> 1 white-hot leading tip
      const v = (y / (H - 1)) * 2 - 1; // -1..1 vertically
      // Taper sharply toward tail and crisp pin-point at leading tip
      const lenEnv = u < 0.86 ? Math.pow(u / 0.86, 0.72) : clamp01((1.0 - u) / 0.14);
      const thick = 0.11 + 0.16 * lenEnv;
      const core = Math.exp(-Math.pow(v / Math.max(0.05, thick * 0.55), 2.0)) * lenEnv;
      const halo = Math.exp(-Math.pow(v / Math.max(0.10, thick * 1.45), 2.0)) * lenEnv * 0.52;
      const tipHot = Math.exp(-Math.pow((u - 0.86) / 0.12, 2.0) - Math.pow(v / 0.24, 2.0));
      const vFade = clamp01((0.96 - Math.abs(v)) / 0.12);
      const e = clamp01((core * 1.15 + halo + tipHot * 0.85) * vFade);
      // Incandescent white-gold head cooling to warm orange-amber tail (exact ref sheet look!)
      const r = clamp01(1.0);
      const g = clamp01(0.46 + 0.54 * Math.pow(clamp01(u * 0.85 + core * 0.35), 0.75));
      const b = clamp01(0.10 + 0.88 * Math.pow(clamp01(u * core + tipHot * 0.6), 1.25));
      const a = clamp01(e * 1.25);
      setPx(buf, W, x, y, r, g, b, a);
    }
  }
  writePng('vfx_ricochet_needle.png', W, H, buf);
}

console.log('Generated 13 v7.2/v7.4 procedural 3D weapon, thruster & ricochet VFX textures in', OUT);
