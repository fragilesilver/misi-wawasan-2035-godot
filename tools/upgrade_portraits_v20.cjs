#!/usr/bin/env node
// v2.0.0 Portrait Upgrade Script — regenerates all 9 PS1-anime 96x112 portraits cleanly.

const path = require("path");
const fs = require("fs");
const P = require("../references/codixel/core/pixel.js");
const { drawPortraitV11 } = require("./art_helpers_v11.cjs");

const PORTRAITS_DIR = path.join(__dirname, "..", "game", "assets", "portraits");
fs.mkdirSync(PORTRAITS_DIR, { recursive: true });

const CAST = [
  ["portrait_hadi.png", {
    suit: "#3B4B61", suitLit: "#64748B", suitDark: "#1E293B", inner: "#0F172A",
    accent: "#E6B84C", skin: "#D9A077", skinLit: "#E8B792", skinDark: "#A87451",
    hair: "#1B1B22", hairLit: "#475569", hairDark: "#0F0F14", eyes: "#1F2937"
  }],
  ["portrait_nura.png", {
    suit: "#165A66", suitLit: "#249399", suitDark: "#0D2B33", inner: "#091826",
    accent: "#FF7B54", skin: "#D49B72", skinLit: "#E6B38E", skinDark: "#9E6D4B",
    hair: "#1E3A5F", hairLit: "#3B659C", hairDark: "#102138", eyes: "#1F2937", hijab: true
  }],
  ["portrait_surya.png", {
    suit: "#46433E", suitLit: "#736E65", suitDark: "#1E1D1B", inner: "#0F172A",
    accent: "#E88D2A", skin: "#C88E65", skinLit: "#DBA37B", skinDark: "#946240",
    hair: "#1A1818", hairLit: "#3F3B3A", hairDark: "#0F0E0E", eyes: "#1F2937", beard: true
  }],
  ["portrait_meiling.png", {
    suit: "#5B857A", suitLit: "#9AC2B5", suitDark: "#2E4A44", inner: "#162624",
    accent: "#5EEAD4", skin: "#F0C9AC", skinLit: "#FAE0CC", skinDark: "#C79E80",
    hair: "#1B1A24", hairLit: "#4C4766", hairDark: "#0D0C14", eyes: "#1E293B", glasses: true, longHair: true
  }],
  ["portrait_iskandar.png", {
    suit: "#1B3668", suitLit: "#2E589E", suitDark: "#0D1B36", inner: "#091224",
    accent: "#E6B84C", skin: "#D49B72", skinLit: "#E6B38E", skinDark: "#9E6D4B",
    hair: "#24242C", hairLit: "#4E4E63", hairDark: "#14141A", eyes: "#1F2937", beard: true
  }],
  ["portrait_zaki.png", {
    suit: "#27422E", suitLit: "#436B49", suitDark: "#142218", inner: "#0D1710",
    accent: "#D4A359", skin: "#CC9268", skinLit: "#DEA67D", skinDark: "#996744",
    hair: "#1B1A17", hairLit: "#45423A", hairDark: "#0E0D0B", eyes: "#1F2937"
  }],
  ["portrait_rashid.png", {
    suit: "#223045", suitLit: "#3B4F6B", suitDark: "#111A26", inner: "#0B1220",
    accent: "#E6B84C", skin: "#CE966E", skinLit: "#E0AA84", skinDark: "#9A6947",
    hair: "#8A94A3", hairLit: "#CBD5E1", hairDark: "#5A6370", eyes: "#1F2937", beard: true
  }],
  ["portrait_vance.png", {
    suit: "#272732", suitLit: "#474759", suitDark: "#111116", inner: "#0A0A0E",
    accent: "#E63946", skin: "#EBC5AA", skinLit: "#F7DBC6", skinDark: "#BE967B",
    hair: "#B8303E", hairLit: "#EF4444", hairDark: "#7A1B26", eyes: "#E63946", visor: true
  }],
  ["portrait_hantu.png", {
    suit: "#21153B", suitLit: "#3D2466", suitDark: "#0C0818", inner: "#0C0818",
    accent: "#6FFFE9", skin: "#21153B", skinLit: "#3D2466", skinDark: "#0C0818",
    hair: "#0C0818", hairDark: "#0C0818", eyes: "#6FFFE9", isHantu: true
  }],
];

for (const [file, cfg] of CAST) {
  P.save(drawPortraitV11(cfg), path.join(PORTRAITS_DIR, file));
}
console.log(`v2.0.0 Portraits Upgrade COMPLETE: rebuilt ${CAST.length} PS1-anime 96x112 portraits!`);
