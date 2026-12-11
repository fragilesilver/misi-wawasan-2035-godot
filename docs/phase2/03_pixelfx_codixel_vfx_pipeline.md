# Phase 2.3 — `pixelfx` & `codixel` Procedural VFX Pipeline

**Document Owner:** Technical Artist & Shader Specialist  
**Reference Toolkits:** `references/pixelfx/` (Node CLI exporter `tools/render.mjs`) · `references/codixel/` (`core/pixel.js` smoke/beams/reflections)  
**Active VFX VRAM Budget:** **≤ 25 MB** (target **~12 MB** active per mission via pooled `AnimatedSprite2D` + per-map preloading)

---

## 1. Zero-Overhead Offline Export Pipeline

All procedural JavaScript VFX run **offline at build/asset-prep time**—never inside the H700 handheld runtime! Every effect compiles into a transparent pixel-crisp PNG sprite sheet + Aseprite-style JSON metadata (`frames`, `durations`, `meta.pixelfx.{fps, loop, cols, pivot, act}`), imported by a lightweight Godot 4 `SpriteFrames` builder script in Phase 3.

### Verified Export Command Pattern (`references/pixelfx/tools/render.mjs`)
```bash
node references/pixelfx/tools/render.mjs <category>/<effect_id> \
  --sheet --no-actor --bg none --fps 15 \
  --opts '{"palette":["#0a1828","#164b60","#24a19c","#6fffe9","#e0fbfc","#ffffff"]}' \
  --out assets/vfx_sheets/
```

- `--no-actor`: Strips `pixelfx`'s default dummy figure so the VFX layers cleanly over our modular Brunei Keris Frames.
- `--sheet --bg none`: Emits transparent `<name>.png` + `<name>.json` ready for Godot `AtlasTexture` slicing.
- `--fps 15` (or `12`–`20` depending on punchiness): Keeps sprite sheets compact (`8`–`18` frames per effect) while feeling ultra-snappy at 60 FPS display refresh (`4` display ticks per VFX frame).
- **Preview-First Gate:** Always inspect the auto-generated `contact.png` (and optional `--gif`) before promoting a sheet into `game/assets/vfx/`.

---

## 2. Custom Palette Ramps for Misi Wawasan VFX

| Ramp ID | Dark → Core Hex Sequence (`6` stops) | Gameplay Meaning |
|---|---|---|
| `RAMP_WAWASAN_EMP` | `["#091826","#124559","#249EA0","#6FFFE9","#D8FFF9","#FFFFFF"]` | Brunei Tech/EMP pulses, Sensor Locks, Relay AP surges |
| `RAMP_WAWASAN_GOLD` | `["#2B1C08","#7A4E12","#C98A2B","#E6B84C","#FFF0B3","#FFFFFF"]` | Skill Chain flashes, Wawasan Shields, Golden Dome beams |
| `RAMP_THERMAL_FIRE` | `["#240A0A","#6E1911","#C23B1A","#F27F24","#FFD166","#FFFFFF"]` | Missile blasts, Hydrogen Pipeline detonations, muzzle flashes |
| `RAMP_RAIL_WHITE` | `["#101D33","#24497A","#4E8BD6","#9BD0FF","#E0F2FE","#FFFFFF"]` | High-velocity Railgun slugs & kinetic shockcones |
| `RAMP_SENTINEL_HEX` | `["#120824","#331461","#6B2FB3","#A855F7","#6FFFE9","#FFFFFF"]` | *Hantu Isyarat* Hex Shields, Warp-In/Out, Conductor Resonance |
| `RAMP_MERIDIAN_RED` | `["#1F060A","#5C0E18","#A81C2C","#E63946","#FF9E9E","#FFFFFF"]` | Meridian Dynamics plasma edges & hostile laser sights |
| `RAMP_SMOKE_METAL` | `["#0F172A","#1E293B","#475569","#94A3B8","#CBD5E1","#F8FAFC"]` | Broken-limb smoke plumes, chaff clouds, concrete dust |

---

## 3. Complete VFX Asset Manifest (Mapped to Exact Modules)

### 3.1 Weapons, Projectiles & Melee Impacts
| Game FX ID | Source Tool & Module | Palette Ramp | Target Frames / Size | Usage Context |
|---|---|---|---|---|
| `vfx_muzzle_rifle` | `pixelfx`: `projectiles/muzzle-smg` | `RAMP_THERMAL_FIRE` | 6 fr · `32×32` | Assault rifles & SMGs (played per burst shot) |
| `vfx_muzzle_shotgun` | `pixelfx`: `projectiles/muzzle-shotgun` | `RAMP_THERMAL_FIRE` | 8 fr · `48×48` | Scattergun CQC cone (Nura's `Ayer-SG12`) |
| `vfx_bullet_tracer` | `pixelfx`: `projectiles/bullet-tracer` | `RAMP_WAWASAN_GOLD` | 6 fr · `64×16` | High-speed cutaway gunfire streaks |
| `vfx_railgun_beam` | `pixelfx`: `projectiles/laser-bolt` + `codixel P.beams` | `RAMP_RAIL_WHITE` | 10 fr · `160×32` | Full-screen cutaway Railgun tracer + recoil shock ring |
| `vfx_missile_trail` | `pixelfx`: `projectiles/homing-missile` | `RAMP_THERMAL_FIRE` | 10 fr · `48×32` | Arcing indirect-fire warhead trails (Tactical & Cutaway) |
| `vfx_plasma_bolt` | `pixelfx`: `projectiles/plasma-shot` | `RAMP_SENTINEL_HEX` | 8 fr · `48×32` | *Hantu Isyarat* & Meridian plasma fire |
| `vfx_melee_keris` | `pixelfx`: `melee/double-slash` (or `sword-slash`) | `RAMP_WAWASAN_GOLD` | 10 fr · `80×64` | Vibro-Keris blade cleave (`+ act` hit-stop timing) |
| `vfx_melee_bunker` | `pixelfx`: `impacts/blunt-hit` + `impacts/critical-hit` | `RAMP_RAIL_WHITE` | 9 fr · `64×64` | Pile-Bunker / Shock Knuckle kinetic punch |
| `vfx_bullet_hit` | `pixelfx`: `impacts/bullet-impact` | `RAMP_THERMAL_FIRE` | 6 fr · `32×32` | Armor sparks on each landed burst pellet |

### 3.2 Tech, EMP, Shields & Skill Chains
| Game FX ID | Source Tool & Module | Palette Ramp | Target Frames / Size | Usage Context |
|---|---|---|---|---|
| `vfx_emp_pulse` | `pixelfx`: `scifi/emp-blast` | `RAMP_WAWASAN_EMP` | 14 fr · `96×96` | Petir EMP Emitter blast & *EMP Surge* AoE |
| `vfx_emp_glitch` | `pixelfx`: `scifi/glitch` | `RAMP_WAWASAN_EMP` | 8 fr · `48×48` | Looping status overlay on `EMP_JAM` units |
| `vfx_hex_shield` | `pixelfx`: `scifi/force-field` | `RAMP_SENTINEL_HEX` | 12 fr · `96×96` | *Aegis Monolith* / *Conductor* barrier block & shatter |
| `vfx_sensor_lock` | `pixelfx`: `scifi/scanner` | `RAMP_WAWASAN_EMP` | 12 fr · `64×64` | Dr. Mei-Ling's Sensor Lock revealing Mist targets |
| `vfx_repair_nanite` | `pixelfx`: `holy/healing-ring` (recolored sci-fi!) | `RAMP_WAWASAN_EMP` | 12 fr · `64×64` | Field Repair Pack & *Quick Patch* restoration |
| `vfx_skill_flash` | `pixelfx`: `scifi/energy-core` + `ui/crit-number` | `RAMP_WAWASAN_GOLD` | 10 fr · `64×64` | Battle Skill & Skill Chain activation flash behind portrait |
| `vfx_warp_arrival` | `pixelfx`: `scifi/warp-in` / `scifi/warp-out` | `RAMP_SENTINEL_HEX` | 12 fr · `64×96` | *Hantu Isyarat* reinforcement drop / Conductor vanish |

### 3.3 Part Destruction, Ejection & Environment Hazards
| Game FX ID | Source Tool & Module | Palette Ramp | Target Frames / Size | Usage Context |
|---|---|---|---|---|
| `vfx_part_break` | `pixelfx`: `explosions/small-explosion` | `RAMP_THERMAL_FIRE` | 12 fr · `64×64` | Arm/Leg reaching `0 HP` (detaches part, starts smoke) |
| `vfx_mech_destroy` | `pixelfx`: `explosions/big-explosion` + `codixel P.novaSmoke` | `RAMP_THERMAL_FIRE` | 16 fr · `128×128` | Body reaching `0 HP` / Hydrogen Pipeline `3×3` blast |
| `vfx_damaged_smoke` | `codixel`: `new P.Smoke({ height: 32, width: 12 })` | `RAMP_SMOKE_METAL` | 8 fr loop · `24×36` | Looping smoke trail on broken Arm/Leg sockets on Tactical Map |
| `vfx_eject_boost` | `pixelfx`: `scifi/jetpack` + `explosions/smoke-bomb` | `RAMP_WAWASAN_GOLD` | 10 fr · `48×64` | Pilot cockpit hatch blow-off + ejection booster arc |
| `vfx_chaff_cloud` | `pixelfx`: `explosions/smoke-bomb` | `RAMP_SMOKE_METAL` | 10 fr · `64×64` | *Chaff Screen* missile interception burst |

### 3.4 Weather & Screen Transitions (640×480 Overlay Layers)
| Game FX ID | Source Tool & Module | Usage | H700 Performance Note |
|---|---|---|---|
| `vfx_weather_rain` | `pixelfx`: `weather/rain` (tiled `160×120` loop) | Temburong / Bandar Tropical Downpour | 1 tiled `TextureRect` (`4×` repeat), `1` draw call! |
| `vfx_weather_fog` | `pixelfx`: `weather/fog` (scrolled strip) | Tasek Merimbun Mist Basin | 1 alpha-blended scrolling layer (`alpha = 0.35`) |
| `vfx_weather_storm` | `pixelfx`: `weather/storm` | Champion-IX Offshore & Monsoon Canopy | Occasional lightning flash tween (`0` shaders) |
| `vfx_weather_spores` | `pixelfx`: `weather/fireflies` | Temburong Bio-Dome / Side Op S6 | Lightweight 6-frame loop (`RAMP_WAWASAN_EMP`) |
| `vfx_trans_glitch` | `pixelfx`: `transitions/glitch-wipe` | Map ↔ Cutaway & B-NET mode transitions | Instant 0.25s scene-unload mask |

---

## 4. `pixelfx` Acting & Hit-Stop Integration in Godot 4

Every heavy impact or melee VFX reads timing directly from its exported JSON (`meta.pixelfx.act.hits` or our standardized `CutawayCue.tres`):
- **Hit-Stop (`freeze`):** `0.06s` (Assault crit), `0.10s` (Railgun / EMP shatter), `0.14s` (Vibro-Keris / Pile-Bunker / Part Destruction). During freeze, cutaway unit animations pause cleanly while sparks flash!
- **Pixel-Snapped Screen Shake (`amp`):** Integer pixel offsets (`±2 px` light, `±4 px` heavy, `±6 px` Body destruction) applied to the `CutawayCamera2D` so pixels stay razor-crisp with zero subpixel swimming.
- **Pooling Rule:** `VfxPool.gd` pre-allocates `16` reusable `AnimatedSprite2D` nodes at battle init—**zero runtime `instantiate()` / `queue_free()` GC spikes** during multi-hit Skill Chains!
