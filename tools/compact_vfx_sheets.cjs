#!/usr/bin/env node
// Compacts oversized pixelfx PNG+JSON sheets so every atlas stays <= 1024x1024 (<= 4 MB VRAM)
// for Allwinner H700 (1 GB RAM / Mali-G31). Uses nearest-neighbor downscaling to keep crisp pixels.

const fs = require("fs");
const path = require("path");
const P = require("../references/codixel/core/pixel.js");

const VFX_ROOT = path.join(__dirname, "..", "game", "assets", "vfx");
const MAX_ATLAS_DIM = 1024;
const MAX_FRAMES = 16;
const MAX_FRAME_DIM = 128;

function nearestResize(src, nw, nh) {
  const dst = new P.Buf(nw, nh);
  for (let y = 0; y < nh; y++) {
    const sy = Math.min(src.h - 1, Math.floor((y * src.h) / nh));
    for (let x = 0; x < nw; x++) {
      const sx = Math.min(src.w - 1, Math.floor((x * src.w) / nw));
      dst.px[y * nw + x] = src.px[sy * src.w + sx];
    }
  }
  return dst;
}

function processSheet(jsonPath) {
  const pngPath = jsonPath.replace(/\.json$/, ".png");
  if (!fs.existsSync(pngPath)) return;

  const rawPng = fs.readFileSync(pngPath);
  const w = rawPng.readUInt32BE(16);
  const h = rawPng.readUInt32BE(20);
  const metaJson = JSON.parse(fs.readFileSync(jsonPath, "utf8"));
  const frames = Array.isArray(metaJson.frames) ? metaJson.frames : Object.values(metaJson.frames);

  if (w <= MAX_ATLAS_DIM && h <= MAX_ATLAS_DIM && frames.length <= 24) {
    console.log(`KEEP     (${w}x${h}, ${frames.length}f)  ${path.relative(VFX_ROOT, pngPath)}`);
    return;
  }

  const sheetBuf = P.load(pngPath);
  const targetCount = Math.min(MAX_FRAMES, frames.length);
  const picked = [];
  for (let i = 0; i < targetCount; i++) {
    const idx = Math.min(frames.length - 1, Math.floor((i * frames.length) / targetCount));
    const fr = frames[idx].frame;
    let cell = P.crop(sheetBuf, fr.x, fr.y, fr.w, fr.h);
    if (cell.w > MAX_FRAME_DIM || cell.h > MAX_FRAME_DIM) {
      const scale = Math.min(MAX_FRAME_DIM / cell.w, MAX_FRAME_DIM / cell.h);
      const nw = Math.max(16, Math.round(cell.w * scale));
      const nh = Math.max(16, Math.round(cell.h * scale));
      cell = nearestResize(cell, nw, nh);
    }
    picked.push(cell);
  }

  const fw = picked[0].w;
  const fh = picked[0].h;
  const cols = Math.max(1, Math.min(picked.length, Math.floor(MAX_ATLAS_DIM / fw)));
  const rows = Math.ceil(picked.length / cols);
  const outBuf = new P.Buf(cols * fw, rows * fh);

  const newFrames = [];
  for (let i = 0; i < picked.length; i++) {
    const cx = (i % cols) * fw;
    const cy = Math.floor(i / cols) * fh;
    outBuf.sprite(picked[i], cx, cy);
    newFrames.push({
      filename: `${path.basename(pngPath, ".png")} ${i}`,
      frame: { x: cx, y: cy, w: fw, h: fh },
      rotated: false,
      trimmed: false,
      spriteSourceSize: { x: 0, y: 0, w: fw, h: fh },
      sourceSize: { w: fw, h: fh },
      duration: 67,
    });
  }

  P.save(outBuf, pngPath);
  metaJson.frames = newFrames;
  if (metaJson.meta && metaJson.meta.pixelfx) {
    metaJson.meta.pixelfx.fps = 14;
    metaJson.meta.pixelfx.columns = cols;
  }
  fs.writeFileSync(jsonPath, JSON.stringify(metaJson, null, 1));
  const mbBefore = ((w * h * 4) / 1048576).toFixed(2);
  const mbAfter = ((outBuf.w * outBuf.h * 4) / 1048576).toFixed(2);
  console.log(`COMPACT  ${mbBefore}MB (${w}x${h}) -> ${mbAfter}MB (${outBuf.w}x${outBuf.h}, ${picked.length}f)  ${path.relative(VFX_ROOT, pngPath)}`);
}

function walk(dir) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) walk(p);
    else if (p.endsWith(".json")) processSheet(p);
  }
}

walk(VFX_ROOT);
console.log("VFX compaction complete.");
