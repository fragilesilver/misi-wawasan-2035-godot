# Misi Wawasan 2035 — Studio Rules & Phase-Gate Governance

Adapted from `Claude-Code-Game-Studios` and `claude-code-game-development` conventions for **Misi Wawasan 2035**.

## 1. Phase-Gate Discipline (Non-Negotiable)
1. **One Phase at a Time:** Never write Phase `N+1` deliverables or game code before the User explicitly approves Phase `N`.
2. **Documentation Before Code:** Every system implemented in Phase 3 must trace back to an approved specification in `docs/phase1/` and `docs/phase2/`.
3. **Preview Before Pack:** Visual sprites, tilesets, portraits, and VFX sheets (`codixel`/`pixelfx`) must pass visual preview checks before entering `game/assets/`.

## 2. Hard Platform Invariants (Allwinner H700)
Every design, art, audio, and code decision is rejected if it violates any invariant below:
- **Native Resolution:** `640×480` (4:3, integer-scaled, `nearest` filter, legible ≥8 px bitmap/pixel fonts).
- **Memory Ceiling:** Active game runtime + VRAM **≤ 300 MB** inside the H700's 1 GB system RAM.
- **Renderer:** Godot 4 **Compatibility (GLES3)** only; zero heavy post-processing shaders.
- **Input:** **100% Gamepad / D-Pad navigable** (D-Pad, A/B/X/Y, L1/R1/L2/R2, Start/Select). No mouse or touch required.
- **Visual Direction:** Option A — 2.5D Isometric Pixel Art + 2.5D Side-Angle Cinematic Battle Cutaways.

## 3. Clean-Room & IP Hygiene
- `references/` is strictly `.gitignore`d and read-only for architectural inspiration and tooling.
- **Zero** copyrighted assets, binary dumps, strings, or decompiled code from *Front Mission 3* or any third-party game may enter `docs/`, `assets/`, or `game/`.
- Never open upstream issues/PRs against vendored or referenced repositories.

## 4. Cultural & Language Direction
- Primary UI and dialogue are in **clear, punchy English**, enriched naturally with **authentic Brunei Malay** terminology, place names, military callsigns, and cultural touches (e.g., *Wawasan, Kampong Ayer, Perisai, Keris, Enggang, Pelanduk, Helang, Awang/Dayang, Gelombang Senyap*).
- Portray Brunei Darussalam's landmarks, culture, and heritage with respect, grounded sci-fi plausibility, and local authenticity.

## 5. Directory Ownership Map
- `docs/phase0/` — Reconnaissance, RE methodology, hardware contract, studio rules, Phase 1 draft outline.
- `docs/phase1/` — Worldbuilding, Lore, Districts, Characters, Main/Side Quests, B-NET 2035, Battle System Bible.
- `docs/phase2/` — 640×480 Art Bible, Palettes, Modular Sprite/Tileset Specs, `pixelfx`/`codixel` VFX & Audio Design.
- `tools/` — Offline Python/Node asset pipelines (`pixelfx` exporters, `codixel` rig packers, SFX generators, validation scripts).
- `game/` — Godot 4 project (created ONLY in Phase 3+).
- `references/` — Gitignored local clones for offline inspection.
