# Phase 0.4 — Studio Role Orchestration & Asset Production Toolkit

**Integrated Ecosystems (inspected locally under `references/`):**
- `references/Claude-Code-Game-Studios/` — Multi-role studio hierarchy, coordination rules, director gates, and Godot specialist standards.
- `references/claude-code-game-development/` — Structured game-dev workflow plugins (`godot-development`, `game-architecture`, `ai-game-behavior`, `asset-pipelines`, `audio-systems`, `save-systems`, `ui-game-design`, `playtesting`).
- `references/pixelfx/` — 244 procedural JS pixel-art effects with palette swapping, acting/hit-stop timing, and sprite-sheet + JSON atlas export.
- `references/codixel/` — Reference-driven pixel-art & skeletal bone-rigging engine (`core/pixel.js`) for modular sprites, portraits, tiles, and water reflections.

---

## 1. Studio Role Hierarchy (Adapted for Misi Wawasan 2035)

We adopt the disciplined separation of concerns from `Claude-Code-Game-Studios` (`.claude/docs/coordination-rules.md` & `.claude/agents/`) scaled to a focused indie tactical RPG production:

| Role | Primary Ownership | Active Phases | Gate Sign-Off Responsibility |
|---|---|---|---|
| **Lead Game / Creative Director** | Vision, scope control, phase gates, Brunei authenticity, fun-factor & pacing | Phase 0–4 | Approves every phase transition; arbitrates design vs. scope trade-offs |
| **Narrative Director & Worldbuilder** | 2026–2035 Brunei lore, 4-district settings, characters, dual-route plot, B-NET terminal writing & Brunei Malay glossary | Phase 1, 4 | Ensures cultural respect, continuity across Route A/B, and concise 480p dialogue length |
| **Systems & Combat Designer** | Modular mech math, AP/counter economy, Battle Skills/Chains, Ejection/Capture, terrain/weather, mission economy & balance tables | Phase 1, 3, 4 | Validates formulas, prevents dominant-strategy exploits, signs off `.tres` balance sheets |
| **Art Director & Technical Artist** | 640×480 Art Bible, district palettes, `codixel` modular mech rigs, `pixelfx` VFX sheets, isometric tilesets, Mali-G31 shaders | Phase 2, 3, 4 | Enforces pixel density consistency, palette discipline, and VRAM atlas budgets |
| **Godot 4 Specialist (GDScript & Shaders)** | Scene architecture, static-typed GDScript, `TileMapLayer`, `AStarGrid2D`, `Resource` schemas, Compatibility GLES3 shaders, SaveMgr | Phase 3, 4 | Enforces Godot 4 standards (`call down, signal up`, zero orphan nodes, <100 draw calls) |
| **Audio Designer** | Procedural/synthesized SFX (servos, footsteps, weapons, radar, UI), OGG BGM budgeting, AudioServer voice pooling | Phase 2, 3, 4 | Enforces <40 MB audio RAM cap and clean mix readability on handheld speakers |
| **QA Lead & H700 Performance Analyst** | Gamepad-only UX audit, 640×480 legibility check, RAM/FPS profiling (<300 MB / 60 FPS), PortMaster packaging tests | Phase 3, 4 | Blocks phase completion if RAM > 300 MB, FPS < 60, or any flow requires a mouse |

---

## 2. Visual & VFX Asset Generation Pipelines

Because **Option A (2.5D Isometric Pixel Art + 2.5D Battle Cutaway)** is approved, **`pixelfx`** and **`codixel`** fit natively into our production pipeline with zero runtime JS overhead—all assets compile offline into packed PNG sprite sheets + JSON metadata imported directly by Godot 4.

### 2.1 `pixelfx` Procedural VFX Pipeline (`references/pixelfx/`)
`pixelfx` exports transparent PNG sprite sheets + Aseprite-compatible JSON (`meta.pixelfx` with fps, loop, pivot, and acting `hits`/`freeze`/`shake` timing) via Node CLI:

```bash
# Example Phase 2 export command (with custom Misi Wawasan palette ramp)
node references/pixelfx/tools/render.mjs scifi/emp-blast --sheet \
  --opts '{"palette":["#0a1828","#164b60","#24a19c","#6fffe9","#e0fbfc","#ffffff"]}'
```

**Directly Reusable `pixelfx` Effect Modules Mapped to Misi Wawasan 2035:**

| Misi Wawasan VFX Need | Local `pixelfx` Module(s) | Palette / Customization |
|---|---|---|
| **EMP Pulses & Sensor Disrupt** | `scifi/emp-blast`, `scifi/glitch`, `scifi/scanner` | Wawasan Cyan/Teal ramp (`#0A1828` → `#6FFFE9` → `#FFFFFF`) |
| **Shield Hexagons & Energy Barriers** | `scifi/force-field`, `scifi/energy-core`, `scifi/hologram` | Gold/Emerald defense tint for Brunei frames; Violet/Crimson for Invaders |
| **Plasma Beams & Railgun Trails** | `projectiles/laser-bolt`, `projectiles/plasma-shot`, `projectiles/bullet-tracer`, `scifi/laser-grid` | High-contrast white-core streaks legible at 480p |
| **Weapon Muzzles & Ballistics** | `projectiles/muzzle-smg`, `projectiles/muzzle-shotgun`, `projectiles/muzzle-pistol`, `projectiles/rocket`, `projectiles/homing-missile` | Paired with `pixelfx` hit-stop (`freeze` + screen `shake` timing) |
| **Part Destruction, Sparks & Explosions** | `explosions/small-explosion`, `explosions/big-explosion`, `explosions/plasma-explosion`, `explosions/smoke-bomb`, `explosions/barrel-explosion` | Layered smoke/spark emitter attached to broken Arm/Leg sockets |
| **Melee Strikes (Pile-Bunker / Vibro-Keris)** | `melee/*`, `impacts/*`, `moves/*` | Reuses `act` wind-up / contact-freeze / recovery metadata in Cutaway Stage |
| **Brunei Weather & Atmosphere** | `weather/rain`, `weather/storm`, `weather/fog`, `weather/clouds`, `weather/fireflies` | Tropical downpour (Temburong), mist haze (Tasek Merimbun), fireflies/bio-spores |
| **Invader Warp / Anomalous Tech** | `scifi/warp-in`, `scifi/warp-out`, `scifi/tractor-beam`, `transitions/glitch-wipe` | Signature alien/anomalous visual contrast against grounded industrial Brunei mechs |

### 2.2 `codixel` Modular Sprite, Portrait & Tileset Pipeline (`references/codixel/`)
From `references/codixel/SKILL.md`, we adopt `codixel`'s core rules and `core/pixel.js` engine:
1. **No Blind From-Scratch Complex Art:** Complex subjects (modular mech chassis, pilot portraits, landmark props) begin from clean silhouette/reference concepts, then go through `P.resize` → `P.quantize({ dither: true })` → `P.cleanup({ tol: 20 })` → `P.smoothEdge` → `P.rimLight` + `P.selout` (selective colored outline using the sprite's own ramp—never muddy pure black everywhere).
2. **Skeletal Rigging (`P.Rig`) for Modular Mech Animations:**
   - Every mech frame is rigged cleanly into separable bone groups (`legs`, `body`, `arm_l`, `arm_r`, `backpack`, `weapon_l`, `weapon_r`), inspected via `P.ruler` + `rig.ownerMap()` before animating, then exported per-part using `P.pack(frames)` so Godot can composite arbitrary player-customized mech loadouts at runtime!
3. **Hue-Shifted Palettes & Band-Edge Dithering:**
   - Use `P.hueRamp` (shadows shift cool/blue, highlights shift warm/gold) and `P.band` (flat bands with dither only at transitions) to achieve crisp, authentic 32-bit PS1/GBA-era pixel clarity at `640×480`.
4. **Built-In Environment Helpers for Brunei Districts:**
   - `P.reflect` → Animated water reflections under **Cyber-Kampong Ayer** stilts and **Seria Offshore Rigs**.
   - `P.branchTree` + `P.leafFlicker` → Layered rainforest canopy tiles for **Temburong Bio-Domes**.
   - `P.sky` + `P.clouds` + `P.mist` → Cutaway battle parallax backdrops across all four districts.
5. **Preview-First Gate:** Every new sprite/tileset asset is reviewed on a labeled preview sheet (`P.sheet`) before packing production game sprite sheets (`P.pack`).

### 2.3 Audio & SFX Production Pipeline
- **SFX (Procedural / Synthesized + Lightweight Post-Processing):** Python/WebAudio synthesis scripts (or curated CC0/royalty-free base layers refined via `ffmpeg`/Python DSP) producing crisp, punchy retro-tactical SFX:
  - Heavy hydraulic servos, metallic footsteps (wood stilt vs. concrete vs. wet steel vs. hover hum), autocannon bursts, shotgun thumps, railgun charge+crack, missile whoosh, EMP bass-drop warp, shield clang, part-break crunch, ejection hiss, B-NET modem/terminal clicks, tactical cursor blips.
  - Exported as **mono 22.05 kHz 16-bit WAV** (for sub-1-second ultra-low-latency SFX) or **OGG** (for longer explosions/ambience).
- **BGM (Tactical Synth / Orchestral-Electronic Hybrid):** Seamless looping OGG Vorbis (128 kbps) tracks inspired by late-90s PS1 tactical synth-jazz/industrial scores fused with subtle Nusantara percussive motifs (gulintangan/gamelan metallic harmonics blended with tense synth bass).

---

## 3. Godot 4 Coding & Quality Standards (Adopted from `godot-specialist.md`)

When Phase 3 coding begins, all GDScript adheres strictly to:
- **Static typing everywhere** (`var ap: int = 12`, `func calc_hit(attacker: MechUnit, target: MechUnit) -> int:`).
- **Composition over inheritance** (attach `PartHealthComponent`, `APComponent`, `SkillComputerComponent`, `StatusEffectComponent` to `MechUnit`).
- **Call down, signal up** (`EventBus` autoload for global UI/audio hooks; direct signals for parent-child).
- **Data-driven `Resource` classes** (`.tres` files for every Mech Part, Weapon, Battle Skill, Pilot, Map, and Mission—never hardcoded stat tables).
- **Zero per-frame polling** (`set_process(false)` on idle tactical units; `Tween` for cursor/camera/cutaway movement).
