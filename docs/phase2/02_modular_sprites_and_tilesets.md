# Phase 2.2 — Modular Sprites, Portraits & Isometric Tileset Specifications

**Document Owner:** Technical Artist  
**Pipeline Engine:** `references/codixel/core/pixel.js` (`P.Buf`, `P.Rig`, `P.ruler`, `ownerMap`, `P.rimLight`, `P.selout`, `P.reflect`, `P.pack`) → Packed PNG Atlases + JSON Metadata → Godot 4 `Sprite2D` / `TileMapLayer`  
**Active Scene Texture Budget:** **≤ 110 MB total VRAM** (target **~45–70 MB** actual usage per battle scene — massive headroom on H700 1 GB RAM).

---

## 1. Modular Mech Compositing Architecture

Instead of pre-rendering thousands of static weapon/chassis combinations, **every mech is composited at runtime from 6 modular pixel sprite layers** sharing unified pixel-aligned socket coordinates!

### 1.1 Dual-Scale Mech Sprite Specs
| Context | Canvas Size | Pixel Density | Facing Directions | Compositing Draw Order (Back → Front) |
|---|---:|---|---|---|
| **Tactical Map (Isometric)** | **`48×48 px`** (Heavy bosses `64×64 px`) | ~1 px = 13 cm | **2 base facings** (`Front-Right SE` + `Back-Right NE`) mirrored horizontally via `flip_h` for all 4 isometric directions (`SE, SW, NE, NW`)! | `0: Shadow` → `1: Far Arm + Weapon` → `2: Legs` → `3: Backpack` → `4: Body` → `5: Near Arm + Weapon/Shield` → `6: Broken-Part Smoke / Status Icon` |
| **Battle Cutaway (Side-Angle)** | **`96×96 px`** (Apex Boss `128×128 px`) | ~1 px = 6.5 cm | **1 base facing** (`Right`) mirrored cleanly via `flip_h` for Defender (`Left`) | `0: Ground Shadow` → `1: Far Arm/Weapon` → `2: Far Leg` → `3: Backpack` → `4: Near Leg` → `5: Body/Torso` → `6: Near Arm/Shield/Weapon` → `7: Muzzle / Hex Shield / Sparks` |

> **H700 VRAM Win:** Mirroring `SE/NE` → `SW/NW` cuts tactical sprite sheet memory in **half**, and using `mech_palette_swap.gdshader` cuts faction variants by **4×–8×**!

### 1.2 Standardized Modular Socket Coordinates (`96×96` Cutaway Master Rig)
All chassis bodies align to a shared origin anchor at **`(48, 86)`** (bottom-center foot contact line):

| Socket Name | Anchor `(x, y)` | Attached Part | Broken State (`HP == 0`) Behavior |
|---|---:|---|---|
| `hip_socket` | `(48, 56)` | **Legs** (`Biped`, `Hover`, `Reverse-Joint`, `Heavy Strider`) | Swaps to `legs_damaged` sprite (kneeling/sparking tilt) + spawns persistent low smoke emitter |
| `torso_origin` | `(48, 44)` | **Body** (`Keris`, `Perahu`, `Besi`, `Kupu`, `Perisai`, `Talon`, `Hantu`) | Plays explosion + collapse animation at 0 HP |
| `backpack_socket` | `(34, 38)` | **Backpack** (Reactor, Repair Pack, Sensor Array, Missile Rack) | Tilts with torso bounce |
| `far_shoulder` | `(56, 36)` | **Left / Far Arm + Weapon** (recessed 1 palette step darker for depth) | Swaps to `arm_stump_spark` sprite (sparks every 1.2s) |
| `near_shoulder` | `(40, 38)` | **Right / Near Arm + Weapon / Shield** | Swaps to `arm_stump_spark` sprite; mounted shield disappears on break |
| `muzzle_socket` | Per-weapon `(dx, dy)` | Spawns `pixelfx` muzzle flash, tracer origin, or melee slash pivot | Disabled if arm broken |

### 1.3 `codixel` Rigging & Export Workflow (Per Chassis Set)
Following `references/codixel/SKILL.md`:
1. **Silhouette Concept / Reference:** Establish clean proportions for each chassis family (`Keris-01`, `Perahu-H4`, `Besi-IX`, `Kupu-EW`, `Perisai-IV`, `Rimba-S2`, `Talon-M7`, and 7 *Hantu Isyarat* frames).
2. **Quantize & Clean:** Run `P.resize` → `P.quantize({ palette: grayscaleRamp5, dither: true })` → `P.cleanup({ tol: 20 })` → `P.smoothEdge`.
3. **Bone Rigging (`P.Rig`):** Rig `legs`, `body`, `arm_l`, `arm_r`, `backpack` using `P.ruler` to read exact pixel joint coords; inspect via `rig.ownerMap()` + `rig.legend()` before rendering frames.
4. **Edge Polish & Packing:** Apply `P.rimLight` + `P.selout` on completed frames, inspect on a preview sheet (`P.sheet`), and upon sign-off pack clean production atlases with `P.pack(frames, { cols, pad: 1 })`.

### 1.4 Modular Part Asset Inventory (Full Campaign Target)
| Category | Unique Visual Models | Atlas Size (`96×96` Cutaway + `48×48` Tactical) | Est. Uncompressed VRAM |
|---|---:|---|---:|
| **Brunei & Rival Chassis Sets** (Body+Arms+Legs) | 8 base families (recolored for variants) | `1024×1024` × 2 atlases (streamed by squad load) | ~8 MB |
| **Invader *Hantu Isyarat* Sets** | 7 archetypes (incl. *Conductor* & *Prime*) | `1024×1024` × 2 atlases (only active map enemies loaded) | ~8 MB |
| **Weapons & Shields** (5 Families) | 18 distinct silhouettes (Rifle, SG, SMG, Vibro-Keris, Pile-Bunker, Railgun, Missile Pod, EMP Emitter, 3 Shields, Invader Lances) | `512×512` × 2 shared atlases | ~2 MB |
| **Backpacks** | 6 visual profiles | Packed into shared weapon atlas | (included) |
| **Foot Pilots & Civilian NPCs** | 6 sprites (`24×24 px`, 4-frame idle/surrender) | `256×256` × 1 atlas | ~0.25 MB |

---

## 2. Pilot Portraits & Dialogue Sprites

- **Dimensions:** **`96×112 px`** per portrait frame (PS1 tactical anime head-and-shoulders framing).
- **Expression Sheet per Major Character:** `4` frames packed horizontally (`384×112 px`):
  1. `Neutral` (briefings, B-NET mail header)
  2. `Tense / Alert` (ambush, low part HP warning, incoming Boss)
  3. `Determined / Battle` (Skill Chain cut-in strip, counter-attack bark)
  4. `Warm / Relieved` (victory, *teh tarik* hangar banter)
- **Character Portrait Count:** 6 Playable Pilots (*Hadi, Nura, Surya, Mei-Ling, Iskandar, Zaki*) + 4 Major NPCs (*Col. Rashid, Pak Cik Latif, Vespera Vance, Marcus Cole*) + 2 Generic/Masked (*Allied Soldier, Distorted Conductor Static*) = **12 sheets** (~2 MB total VRAM; loaded on demand per scene).
- **Skill Chain Cut-In Strip:** Crops the upper eye-band (`96×32 px`) from the `Determined` portrait frame—zero extra artwork needed!

---

## 3. Futuristic Brunei Isometric Tilesets & Environments

### 3.1 Isometric Grid Geometry (`TileMapLayer`)
- **Base Diamond Footprint:** **`64×32 px`** (`2:1` crisp pixel-art isometric ratio: clean 2-horizontal-to-1-vertical stairsteps with zero jagged aliasing).
- **Elevation Tier Step:** **`16 px`** vertical rise per height unit (`Tier 0` to `Tier 4` = up to `64 px` vertical relief, clearly readable without hiding units behind tall cliffs).
- **Tile Sprite Cell:** **`64×64 px`** (top `32 px` holds diamond cap + props; lower `32 px` holds cliff/stilt/steel skirt extending cleanly to lower elevation).
- **Occlusion Handling:** Elevated foreground structures (canopy trusses, container stacks, golden arches) sit on an upper `TileMapLayer` with automatic `modulate.a = 0.45` fade when the tactical cursor or a mech occupies tiles behind them.

### 3.2 Four-District Tileset Atlas Manifest (1 Active Atlas Loaded Per Mission)

| District Atlas | File Target | Signature Tiles & Props | `codixel` Helper Notes |
|---|---|---|---|
| **1. Brunei-Muara** (`tiles_brunei_muara.png`, `1024×1024`) | Cyber-Kampong Ayer, Bandar Core, SOAS Bridge, Muara Port | Composite wooden-stilt walkways (intact + cracked/fragile), animated Brunei River water (`4 frames`), golden dome relay base, Jawi-lattice cover pillars, SOAS bridge cables & decks, smart shipping containers, solar-shingled stilt rooftops | Use `P.reflect` for animated water reflection tiles under stilts; `P.selout` on golden pillars |
| **2. Tutong** (`tiles_tutong.png`, `1024×1024`) | Tasek Merimbun, Bukit Ambog Solar Terraces, Mangrove Relay | Dark tannin blackwater lake tiles, floating sensor boardwalks, mangrove root mudflats, inclined blue photovoltaic solar terraces, capacitor relay pads (`+2 AP` glow), heritage wooden pavilion roofs | Use `P.surface` + `P.rockHeight` for terraced slopes; `P.mist` for lakeside fog edges |
| **3. Belait** (`tiles_belait.png`, `1024×1024`) | Seria Energy Corridor, Champion-IX Offshore Rig, KB Shipyard | Riveted offshore steel grating, dark South China Sea abyss swells (`4 frames`), destructible glowing **Hydrogen Pipelines** (intact + scorched crater), hazard-striped crane gantries, Nodding Donkey heritage prop, subsea violet bore-shaft | Use `P.reflect` on storm sea swells; glowing cyan pipeline overlay pixels |
| **4. Temburong** (`tiles_temburong.png`, `1024×1024`) | Ulu Temburong Canopy Array, Bio-Dome Sector 4, Bangar Depot | Suspended steel-and-cable canopy skybridges, giant dipterocarp tree crowns (`P.branchTree` + `P.leafFlicker`), shattered geodesic Bio-Dome glass arches, muddy river wharf planks, violet **Resonance Surge** floor conduits | Use `P.branchTree` + `P.leafFlicker` for subtle wind-blown canopy edges |

### 3.3 Side-Angle Battle Cutaway Parallax Backdrops
Each district gets **1 lightweight 3-layer parallax pack** (`640×388 px` cutaway viewport):
- **Layer 0 (Sky / Horizon, `320×160` scaled `2×` nearest):** Equatorial clouds, night storm, or sunrise gradient (`codixel P.sky` + `P.clouds`).
- **Layer 1 (Midground Landmarks, `640×200`):** Silhouette of Kampong Ayer & Golden Domes (Brunei-Muara), Tasek Merimbun mist hills (Tutong), Offshore derricks & hydrogen spheres (Belait), or Canopy towers & Bio-Dome spires (Temburong).
- **Layer 2 (Foreground Ground Strip, `640×96`):** Tile-matched stilt planks, paved marble, steel rig grating, or wet canopy walkway.
- **Total Memory per District Cutaway Pack:** `< 2 MB` VRAM!

---

## 4. Phase 2 → Phase 3 VRAM Summary (Single Active Battle Map)

| Loaded Asset Group | Est. VRAM |
|---|---:|
| Active District Isometric Tileset + Props (`1024×1024` + `512×512`) | 5.0 MB |
| Active District Cutaway 3-Layer Backdrop | 2.0 MB |
| Squad + Active Enemy Modular Mech Atlases (4 × `1024×1024` + Weapons) | 18.0 MB |
| Dialogue Portraits (Active Mission Cast) | 2.0 MB |
| HUD / B-NET UI Atlas + Bitmap Fonts | 2.0 MB |
| Active `pixelfx` VFX & Weather Atlases (see Doc 03) | 12.0 MB |
| **Total Visual VRAM per Mission** | **~41.0 MB** *(well under the 110 MB ceiling!)* |
