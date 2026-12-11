# Phase 2.1 — 640×480 Art Bible, Color Palettes & UI Wireframes

**Document Owner:** Art Director & Technical Artist  
**Approved Visual Architecture:** **Option A — 2.5D Isometric Pixel Art (`TileMapLayer` + Modular Layered Sprites) + 2.5D Side-Angle Cinematic Battle Cutaways**  
**Native Resolution:** `640×480` (4:3, integer-scaled, `nearest` filter, zero subpixel blur, Mali-G31 Compatibility GLES3)

---

## 1. Visual Pillar — "Equatorial Retro-Tactical Futurism"

**Misi Wawasan 2035** marries the crisp, utilitarian 32-bit military-mech clarity of late-90s PlayStation tactical RPGs (*Front Mission 3*, *Vanguard Bandits*, *Front Mission Alternative*) with the luminous, heritage-rich atmosphere of **Brunei Darussalam in 2035**:

1. **Readable Silhouettes First (3.5-inch Handheld Rule):** At `640×480` on an Anbernic RG35XX display, visual noise kills tactics. Every mech class (Biped, Hover, Heavy Strider, Reverse-Joint, *Hantu Isyarat* Tripod/Monolith) is instantly distinguishable by silhouette and lighting accent within 0.2 seconds.
2. **Global Light Direction & `codixel` Shading Grammar:**
   - Primary light vector: **`[-1, -1]` (Upper-Left Sun/Sky)** across all isometric tiles, mech parts, and portraits.
   - **Hue-Shifted Ramps (`P.hueRamp`):** Shadows shift cool toward deep indigo/slate; midtones hold crisp saturation; highlights shift warm toward golden ivory or luminous cyan.
   - **Selective Colored Outlines (`P.selout` + `P.rimLight`):** Never wrap sprites in heavy pitch-black `#000000` outlines. Use darkest ramp tone on shadow edges and mid-ramp tone on sunlit edges so sprites sit naturally on isometric tiles while popping cleanly against backgrounds.
   - **Band-Edge Dithering Only (`P.band`):** Clean flat color bands with thin 1–2 px ordered dither transitions strictly where bands meet (avoids muddy salt-and-pepper noise at 480p).
3. **Material Contrast (Grounded Tech vs. Anomalous Signal):**
   - **Brunei Keris Frames:** Brushed matte composites, industrial rivets, weathered steel, warm Wawasan gold trim (`#E6B84C`), and clear teal status optics (`#4CE0D2`).
   - **Meridian Dynamics:** Sharp faceted dark carbon plates, crisp crimson optics (`#E63946`), cold silver bevels.
   - ***Hantu Isyarat* (Invaders):** Smooth seam-free obsidian shells, floating magnetic gaps, pulsing violet-cyan hex lines (`#9D4EDD` → `#6FFFE9`).

---

## 2. Master Color Palettes (Exact Hex Ramps)

All palettes are designed for **shared 1D Palette-Swap LUT shaders** on Mali-G31 (allowing a single modular chassis sprite sheet to recolor cleanly across Squad, Allied, Rival, and Boss variants with zero extra VRAM).

### 2.1 UI & B-NET 2035 System Palette
| Role | Hex | Usage |
|---|---|---|
| **Void Slate BG** | `#0B1220` | Primary HUD panels, B-NET background (`90%` alpha over tactical map) |
| **Panel Mid-Navy** | `#162238` | Inactive list rows, card fills, map minimap backdrop |
| **Wawasan Gold** | `#E6B84C` | Active focus border, headers, Skill Chain banners, S-Rank badges |
| **Wawasan Gold Hi** | `#FFF0B3` | Specular rim on gold buttons & cursor corners |
| **Sovereign Cyan** | `#4CE0D2` | AP bars, healthy part indicators, B-NET active links, EMP telemetry |
| **Alert Amber** | `#F4A261` | Damaged part (25%–60% HP), Counter-Attack warning (`COUNTER: YES`) |
| **Critical Crimson** | `#E63946` | Critical part (<25% HP), Destroyed `X` badge, enemy threat overlay |
| **Pure Read White** | `#F1F5F9` | Primary dialogue & stat numbers (high contrast > 12:1 on `#0B1220`) |
| **Muted Slate Text** | `#94A3B8` | Secondary hints, flavor metadata, dimmed unavailable actions |

### 2.2 Faction Armor Ramps (5-Tone Dark → Bright)
| Faction / Unit | Shadow (`0`) | Dark (`1`) | Base (`2`) | Lit (`3`) | Highlight (`4`) | Accent / Optic |
|---|---|---|---|---|---|---|
| **ITP-Perisai (Hadi / Std)** | `#1A2230` | `#3B4B61` | `#7A8EA3` | `#CBD5E1` | `#F8FAFC` | `#E6B84C` (Gold) / `#4CE0D2` |
| **Bengkel Ayer (Nura)** | `#0D2B33` | `#165A66` | `#249399` | `#64D2D6` | `#D7F9F8` | `#FF7B54` (Coral) |
| **Seria Heavy (Surya)** | `#1E1D1B` | `#46433E` | `#736E65` | `#A8A297` | `#DFDCD5` | `#E88D2A` (Hazard Amber) |
| **Temburong EW (Mei-Ling)** | `#1A2A28` | `#3A5A53` | `#739B8F` | `#B7D3C6` | `#EDF7F2` | `#5EEAD4` (Bio-Cyan) |
| **Royal Vanguard (Iskandar)** | `#0D1B36` | `#1B3668` | `#2E589E` | `#5E8CD4` | `#BBD6FA` | `#E6B84C` (Royal Gold) |
| **Canopy Ranger (Zaki)** | `#142218` | `#27422E` | `#436B49` | `#749C6E` | `#BDD6AE` | `#D4A359` (Bark Bronze) |
| **Meridian Dynamics (Rival)** | `#111116` | `#272732` | `#474759` | `#7A7A91` | `#B8B8CC` | `#E63946` (Crimson) |
| **Hantu Isyarat (Invader)** | `#0C0818` | `#21153B` | `#3D2466` | `#7B4BB8` | `#C79EFF` | `#6FFFE9` (Signal Cyan) |

### 2.3 Four-District Environment Palettes (6-Color Atmospheric Anchors)
- **Brunei-Muara (Cyber-Kampong Ayer & Bandar Core):** Deep River Indigo `#132238` · Wet Composite Timber `#6B4C35` · Civic Sandstone `#D6C7B2` · Wawasan Gold Dome `#E6B84C` · Neon Transit Teal `#38D9C5` · Equatorial Sky `#4C86C6`.
- **Tutong (Tasek Merimbun & Solar Terraces):** Tannin Blackwater `#161B22` · Mangrove Bark `#3D352E` · Misty Canopy `#3A6351` · Peat Haze Mist `#8EA3B0` · Photovoltaic Deep Blue `#1E3A5F` · Sunlit Terrace Amber `#D9A05B`.
- **Belait (Seria Energy Corridor & Champion Offshore):** Storm Sea `#0F2436` · Industrial Steel `#4A5568` · Weathered Rust `#8C4227` · Hazard Stripe `#E88D2A` · Hydrogen Conduit Glow `#5EEAD4` · Flare Orange `#FF6B35`.
- **Temburong (Rainforest Bio-Domes & Canopy Array):** Deep Canopy Shadow `#0F261C` · Dipterocarp Emerald `#2D6A4F` · Sunlit Moss `#74C69D` · Bio-Dome Glass `#A8DADC` · Rain-Slick Bronze `#7F5539` · Bioluminescent Spore `#80FFDB`.

---

## 3. `640×480` Screen Layout & HUD Wireframes

Every UI layout enforces an **`8 px` outer safe margin**, crisp `1 px` borders, and zero overlapping text.

### 3.1 Tactical Map Screen (`640×480`)
```text
+----------------------------------------------------------------------+  0 px
| [TURN 04 | PLAYER PHASE]   [WEATHER: RAIN (+EMP)]    [OBJ: 3/3 LEFT] | 24 px (Top Bar)
|                                                                      |
|                     2.5D ISOMETRIC TACTICAL GRID                     |
|                    (64x32 tiles, 16px height steps)                  |
|                                                                      |
|   (Move/Attack highlights: Cyan=Move, Red=Range, Gold=Relay +2AP)    |
|                                                                      |
+---------------------------+  +---------------------------------------+ 368 px
| [48x48]  ENGGANG-1 (Hadi) |  | [TARGET PREVIEW — WHEN AIMING]        |
|  PAPER   AP: [██████░░] 9 |  | WEAPON: ITP-35 Rifle (4 AP)           |
|  DOLL    BDY: 140/140     |  | HIT: 84%   DMG: 18x4   ELEV: +5%      |
|  (4-pt)  LA:75 RA:80 LG:90|  | COUNTER: YES (2 AP)  SHIELD: 55%      |
+---------------------------+  +---------------------------------------+ 472 px
| [A] Select  [B] Cancel  [X] Stats  [Y] Threat  [L1/R1] Next Mech     | 480 px (Prompt Strip)
+----------------------------------------------------------------------+
```

### 3.2 2.5D Side-Angle Cinematic Battle Cutaway (`640×480`)
```text
+----------------------------------------------------------------------+  0 px
| [ENGGANG-1]  BDY 140 | LA 75 | RA 80 | LG 90    ||   [ECHO-DRONE]   | 48 px (Dual Telemetry Bar)
+----------------------------------------------------------------------+
|   [SKILL CHAIN BANNER: >> OVERCLOCK -> ARM BREAKER (CHAIN x2!) <<]   | 76 px (Dynamic Cut-In)
|                                                                      |
|             3-LAYER PARALLAX DISTRICT BACKDROP + WEATHER             |
|                                                                      |
|        [ATTACKER 96x96]     === pixelfx TRACER/EMP ===>   [DEFENDER] |
|                                                                      |
| ===================== GROUND / DECK / STILT STRIP ================== | 436 px
+----------------------------------------------------------------------+
| [HOLD A] 2x Fast-Forward     [Y] Skip Cutaway     [X] Toggle HUD     | 480 px
+----------------------------------------------------------------------+
```

### 3.3 Dialogue / Narrative Overlay (`640×480`)
- Bottom band height: `128 px` (`y = 344..472`).
- Left or Right Speaker Portrait: **`96×112 px`** crisp bust frame with subtle `1 px` Wawasan gold border + speaker callsign nameplate (`LT. HADI // ENGGANG-1`).
- Text box width: `508 px`, **`12 px` pixel font**, max **3 lines × 44 characters** (guaranteed instant legibility on 3.5" handheld screens without eye strain).

---

## 4. Mali-G31 Lightweight Shader Catalog (Phase 3 Contract)

All shaders run in single-pass Godot 4 Compatibility (`canvas_item` GLES3) with zero `SCREEN_TEXTURE` blur loops:
1. **`mech_palette_swap.gdshader`:** Maps 5-value grayscale index channels to a `5×1` faction palette uniform + separate accent color uniform + `hit_flash` float (`0.0..1.0`) + `emp_glitch` UV jitter (`0.0..1.0`).
2. **`water_ripple_iso.gdshader`:** Subtle horizontal sine displacement (`amp = 1.0 px`) + shimmer band on Kampong Ayer & Offshore water tiles (`codixel P.reflect` baked reflections).
3. **`hex_shield_shimmer.gdshader`:** Scrolling alpha-masked hexagonal Fresnel rim over *Aegis Monolith* / *Conductor* cutaway sprites; shatters cleanly via `pixelfx` `scifi/force-field` + `scifi/emp-blast`.
4. **`comms_scanline.gdshader`:** Lightweight `2 px` horizontal scanline tint applied only to radio-call portrait frames (zero fullscreen fill cost).
