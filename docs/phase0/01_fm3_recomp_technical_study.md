# Phase 0.1 — Front Mission 3 PC Technical Study & H700 Adaptation Matrix

**Primary Technical Reference:** `https://github.com/ITSeniy/Front-Mission-3-PC` (inspected locally at `references/Front-Mission-3-PC/`)  
**Clean-Room Policy:** All findings below are strictly architectural and behavioral. Zero copyrighted assets, disc data, strings, or decompiled code from *Front Mission 3* are copied into **Misi Wawasan 2035**.

---

## 1. What `ITSeniy/Front-Mission-3-PC` Actually Is

A critical finding from inspecting the repository (`README.md`, `game.toml`, `docs/PHASE0.md`, `docs/PHASE1.md`, `docs/WORKING_STATE.md`, `docs/WIDESCREEN_FM3.md`, `docs/FMV_SKIP_RE.md`, `ISSUES.md`, and `psxrecomp-master/docs/overlay-recompilation-design.md`) is that **`Front-Mission-3-PC` is a static recompilation harness (`PSXRecomp`), NOT a high-level C/C++ game-logic rewrite.**

### 1.1 Repository & Runtime Architecture
- **Base Framework:** Vendored `PSXRecomp` snapshot (`psxrecomp-master/`) translating PlayStation 1 MIPS R3000A machine code into native C ahead-of-time, paired with a low-level PS1 hardware runtime (LLE BIOS `SCPH1001.BIN`, OpenGL GPU renderer, guest-clocked SPU audio, MDEC video decode).
- **Main Executable Profile (`SLUS-01011`, NTSC-U):**
  - PS-X EXE size: `872,448` bytes (`0x800` header + `0x000D4800` `.text` = ~850 KB code).
  - Virtual load address: `0x80010000`, entry PC: `0x8001004C`, stack base: `0x801FFFF0`.
  - Function seed inventory (`seeds/jal_seeds.txt`): **3,839** seeds (2,581 direct `JAL` targets + 3,566 post-return starts with 2,308 overlap) yielding **4,542** recompiled functions (~70 MB generated C, ~31 MB compiled executable).
- **Dynamic Overlay System (~105 Overlays):**
  - Because the PlayStation 1 had only **2 MB of main RAM**, FM3 keeps only its core kernel/dispatcher in `SLUS_010.11` and streams mode-specific code + data **overlays** from disc into shared RAM regions (`\YMV.BIN` at ~81 KB for FMV playback, separate overlays for Network/Internet, Hangar/Shop, Tactical Map, Combat Cutaway, and Mission Scripts).
  - `PSXRecomp` captures these overlays at runtime (`overlay_captures.json`) and compiles them offline into content-hashed native DLLs (`build/cache/SLUS-01011`, ~105 DLLs observed across early playthroughs), falling back to a dirty-RAM MIPS interpreter (`dirty_ram_interp.c`) for unseen functions.
- **Rendering Split & UI Density (`docs/WIDESCREEN_FM3.md`, `game.toml`):**
  - FM3 is explicitly classified in the repo as **"heavy 2D UI"**—title screens, setup, hangar menus, mail/network terminal, dialogue boxes, and tactical overlays rely heavily on untagged 2D `SPRT` GPU primitives, whereas tactical maps and combat cutaways invoke the PS1 Geometry Transformation Engine (`GTE` / `RTPS`).
  - `game.toml` defaults to `aspect_ratio = "4:3"` and `texture_filtering = "nearest"` because bilinear filtering softens 2D UI panels and non-4:3 projection distorts HUD sprites unless per-primitive Ghidra tags (`sprite_tag_funcs`) are added.
- **Audio & Frame-Pacing Findings (`ISSUES.md`):**
  - Mixing 15-bit GPU framebuffer gameplay with 24-bit MDEC FMV caused CPU readback stalls and audio underrun crackles until the runtime adopted guest-clocked SPU pacing (`1 stereo sample / 768 cycles`), an adaptive queue top-up (~50–120 ms lag cap), and skipping redundant frame re-uploads on 15 fps video over 60 Hz vblank.
  - FM3 has 26 `.STR` movies (`MOV00.STR`–`MOV26.STR`, skipping `MOV10`) played by `\YMV.BIN` ending on stream EOF rather than a static frame-count table (`docs/FMV_SKIP_RE.md`).

### 1.2 Direct Architectural Lessons for Misi Wawasan 2035 (H700 / Godot 4)
1. **Treat Godot Scenes Like PS1 Overlays:** FM3 achieved massive scope (dual routes, dozens of battles, full simulated internet, modular mech garage) in 2 MB RAM by strictly isolating modes and unloading inactive modules. In Godot 4 on a **1 GB RAM H700**, we will enforce hard mode boundaries (**Title ↔ Hub/Dialogue ↔ B-NET Terminal ↔ Hangar ↔ Tactical Map ↔ Cutaway Stage**) with explicit `queue_free()` + resource cache pruning so total active RAM never exceeds **300 MB**.
2. **Embrace Native 4:3 (`640×480`) + `nearest` Filtering:** FM3's crisp tactical legibility came from designing UI directly for 4:3 with pixel-sharp primitives. Our native `640×480` pixel viewport with `nearest` filtering eliminates widescreen UI compromises completely.
3. **Zero Full-Motion Video Overhead:** Unlike FM3's 26 MDEC/XA `.STR` streams (which caused the largest CPU/audio hitches in `ISSUES.md`), Misi Wawasan 2035 will stage story beats using lightweight in-engine 2.5D sprite cutscenes, parallax illustrations, and `pixelfx`/`codixel` VFX—keeping build size small and frame pacing rock-solid at 60 FPS.
4. **Data-Driven Tables Separated from Code:** Just as FM3's overlay DLLs stay code-only while data tables live cleanly in memory, our Godot 4 architecture will isolate all balance math, parts, weapons, skills, and maps into `.tres` / JSON data resources separate from GDScript state machines.

---

## 2. Clean-Room Breakdown of Front Mission 3 Tactical Systems

Since `Front-Mission-3-PC` does not ship readable C game logic, the breakdown below captures FM3's proven gameplay architecture and data structures for clean-room adaptation (with Ghidra verification procedures detailed in [02_ghidra_cleanroom_workflow.md](02_ghidra_cleanroom_workflow.md)).

### 2.1 Tactical Grid, Elevation, Line-of-Sight & Facing
- **Grid Topology:** Discrete 2D rectangular grid `(x, y)` where every tile stores `elevation: int`, `terrain_type`, `move_cost_by_leg`, `cover_bonus`, and `destructible_prop_id`.
- **Elevation & Obstruction:**
  - Climbing/descending between adjacent tiles is gated by `max_step_height` per leg type (Hover/Reverse-Joint tolerate steeper deltas than Heavy/Track legs).
  - High ground grants accuracy/range advantage for direct-fire weapons; tall obstacles block direct-fire LOS while indirect weapons (Missiles/Mortars) arc over elevation blockers.
- **Facing & Flanking:** Units store cardinal facing (`N, E, S, W`). Flanking/rear attacks apply hit/damage modifiers and interact with directional shield coverage.

### 2.2 Modular Mech ("Wanzer") Part Architecture
Every combat unit is a composite of **4 independent hit-location parts + 2 support modules**:

| Slot | Role | Destruction Consequence (0 HP) |
|---|---|---|
| **Body (Torso/Chassis)** | Core HP, Power Output (`Output`), Armor Coating | **Unit destroyed / incapacitated immediately** |
| **Left Arm** | Mounted weapon/shield + accuracy modifier | Left-hand weapon & shield disabled; cannot fire/block with L-Arm |
| **Right Arm** | Mounted weapon/shield + accuracy modifier | Right-hand weapon & shield disabled; cannot fire/block with R-Arm |
| **Legs** | Movement range (`Move`), Evasion (`Evade`), Step height, Terrain affinity | Movement crippled (reduced to 1–2 tiles), evasion severely penalized |
| **Backpack** | Auxiliary Power (`+Output`), Item storage, Ammo/Repair/EMP modules | Lost only if Body is destroyed (non-targetable) |
| **Core Computer** | Battle Skill slot capacity (`Slots`) & activation bonus | Governs equipped Battle Skills & Chain ceiling |

- **Weight vs. Output Constraint:** `TotalWeight(Body + L_Arm + R_Arm + Legs + Weapons + Backpack) <= Body.Output + Backpack.BonusOutput`. Exceeding output prevents deployment (or severely penalizes AP/evasion), forcing meaningful engineering trade-offs between heavy armor, dual weapons, and mobility.

### 2.3 Battle Flow: AP Economy, Turns, Counters, Skills & Ejection
- **Phase-Based Turn Loop:** `Player Phase` (free unit order) → `Enemy Phase` → `Neutral/Hazard Phase` → `Turn End`.
- **Action Points (AP) Economy:**
  - Every mech starts each turn with a base AP pool (**12 AP**, expandable via Core upgrades/skills up to **24–30 AP** max).
  - **Movement** spends AP per tile (modified by leg type & terrain).
  - **Attacking** spends weapon-specific AP (light melee/SMG cheap; heavy railgun/missile expensive).
  - **Counter-Attacking** during the enemy phase consumes the defender's **remaining AP** scaled by engagement range:
    - Close (`1–2` tiles): **3 AP**
    - Mid (`3–4` tiles): **2 AP**
    - Long (`5+` tiles): **1 AP**
    - If remaining AP is below the threshold, the unit **cannot counter**—creating FM3's signature tactical tension between over-extending on offense vs. banking AP for counter-defense.
- **Damage Types & Mitigation:**
  - Weapons deal typed damage (`Impact`, `Pierce`, `Fire/Thermal`, plus Misi Wawasan's `EMP/Tech` layer) checked against each part's armor rating and coating resistance.
  - **Shields** route incoming hits to the shield-bearing arm while applying flat/percentage mitigation and preserving Body HP.
  - Hits distribute across intact parts (Body/Arms/Legs) unless overridden by a targeted Battle Skill (`Arm Smash`, `Leg Smash`, `Body Smash`).
- **Battle Skills & Skill Chains:**
  - Parts teach specific skills organically through combat usage; learned skills are slotted into the mech's Core Computer (limited by slot budget).
  - During an attack/defense exchange, equipped skills roll sequentially (~10–20% base trigger rate modified by computer/pilot rank). Multiple successful rolls link into a dramatic **Skill Chain** (e.g., *Zoom → Double Burst → Armor Break*) with distinct UI callouts.
- **Pilot Ejection & Mech Capture:**
  - Forced ejection (via status/shock skills, morale break, or critical part loss) ejects an enemy pilot onto an adjacent tile as a fragile foot unit.
  - Leaving an enemy chassis intact after neutralizing or forcing out its pilot allows **Capture / Salvage**—either boarding mid-battle or claiming rare parts at mission end, rewarding tactical surgical play over brute-force destruction.

### 2.4 Camera Transitions & Cutaway Combat
FM3's signature pacing alternates between two tightly linked views:
1. **Tactical Overview:** Clean grid cursor, movement/threat range highlights, and compact target preview (Hit %, Damage range, Counter AP cost, Shield/Skill icons).
2. **Cinematic Combat Cutaway:** Smooth camera zoom/wipe into a dramatic side/three-quarter framing where attacker and defender execute weapon recoil, tracer/missile arcs, shield blocks, skill-chain flash banners, and part-break explosions, before snapping cleanly back to the grid.

### 2.5 In-Game Network / Terminal UI & Dialogue System
- Between missions, FM3 lets players browse a simulated intranet: threaded emails, public forums/BBS, military/corporate databases, password-locked schematics, and a virtual **Combat Simulator** for risk-free training and skill grinding.
- Dialogue pairs crisp anime/tactical **bust portraits** (neutral, tense, determined, comms-static variants) with compact typewriter text boxes.

### 2.6 Save Data & State Machine Architecture
- FM3 uses a deterministic **Hierarchical Finite State Machine** (Boot → Title → Campaign Hub [Briefing / Garage / Network / Shop / Sim / Save] → Battle Loader → Battle Loop [PhaseInit → UnitSelect → MovePreview → ActionTarget → CutawayResolve → Victory/Defeat] → Post-Battle Salvage).
- Compact save state holds: campaign version, route branch ID, mission index, global story flags, squad roster (pilots, XP, learned skills), garage inventory (parts/weapons/items), mech loadouts, credits, and network inbox/read/unlock bitflags—easily fitting in **<32 KB JSON/binary** with instant saves on handheld SD cards.

---

## 3. Adapt vs. Simplify Matrix (Allwinner H700 / 640×480 / 1 GB RAM / Godot 4)

Aligned with **Option A (2.5D Isometric Pixel Art + 2.5D Side-Angle Battle Cutaway)** and our H700 hardware ceiling:

| System | Front Mission 3 (PS1) | Misi Wawasan 2035 (Godot 4 on H700) | Rationale (H700 / 640×480 / Fun) |
|---|---|---|---|
| **Tactical Map Rendering** | Rotating 3D GTE low-poly terrain with affine texture warp | **2.5D Isometric Pixel Art (`TileMapLayer`)** with multi-elevation cliffs/stilts + crisp 4-way/static high-readability angle (optional 90° snap or fixed optimal angle) | Locked 60 FPS on Mali-G31; zero camera-occlusion frustration on D-Pad; razor-sharp 480p tile readability; leverages `codixel` tilesets |
| **Mech Sprites** | Low-poly 3D articulated limbs | **Modular 2.5D Layered Pixel Sprites** (Legs + Body + L-Arm + R-Arm + Backpack) with palette swaps & visible broken-part smoke/sparks | Instant visual swap in Hangar & Battle; tiny VRAM footprint via packed atlases; direct `codixel` bone-rigging pipeline |
| **Combat Cutaway** | Full 3D camera choreography with dynamic scene reload | **2.5D Side-Angle Parallax Combat Stage** (foreground/midground/district backdrop) with `pixelfx` hit-stop, screen shake, tracers, beams & skill-chain cut-ins | Delivers maximum PS1-era tactical drama in <20 MB VRAM with zero 3D shader stalls; supports Fast/Skip toggle (`L2`/`Hold A`) |
| **AP & Counter Economy** | Base 12 AP (max 30), hidden/semi-opaque counter math | **Faithfully Adapted** (12 AP base, 24–30 cap, 3/2/1 distance counter AP) **+ Transparent 480p Tactical Preview** (shows post-move AP, counter icon, hit %, part HP) | Preserves FM3's deepest tactical tension while removing trial-and-error friction on a handheld screen |
| **Modular 4-Part HP & Weight** | Body / L-Arm / R-Arm / Legs + Backpack + Weight/Output | **Faithfully Adapted** with clean color-coded 4-part silhouette paper-doll on HUD | Instant damage-state readability at 640×480 without digging into submenus |
| **Battle Skills & Chains** | Part-learned, Core-slotted, sequential random chains | **Faithfully Adapted** + clear chain meter & skill trigger cut-in banners; slightly tighter RNG variance for fair tactics | Preserves exhilarating combo spikes while keeping skill builds intentional |
| **Pilot Ejection & Capture** | Forced ejection + pilot foot combat + mid-battle boarding | **Adapted & Streamlined:** Forced ejection spawns vulnerable pilot marker (can be neutralized or made to surrender); intact unmanned frames auto-register for **Salvage/Capture** (optional mid-battle field-capture action by adjacent ally) | Keeps the high-stakes salvage reward loop without bogging down map pacing with tedious 1-HP pixel-hunting |
| **In-Game Network / Terminal** | Full simulated internet (cursor-driven pseudo-browser) | **Adapted as "B-NET 2035"**: D-Pad-native tabbed terminal (Inbox, Local Feeds, Intel DB, Encrypted Vault, Combat Sim) | Retains FM3's unmatched worldbuilding & secret blueprints while being effortless on a D-Pad + L1/R1 shoulders |
| **Cutscenes / FMVs** | 26 MDEC `.STR` videos via `\YMV.BIN` | **Simplified:** In-engine pixel-art briefings, animated portrait comms, parallax CG stills + `pixelfx` overlays | Eliminates video codec CPU spikes, audio desyncs, and hundreds of MB of storage |
| **Audio Engine** | Hardware PS1 SPU + XA streaming | **Lightweight Godot AudioServer:** 1 streaming OGG BGM channel + pooled mono 22.05 kHz WAV/OGG SFX (max 16 simultaneous voices) | Zero crackle on Cortex-A53; <40 MB total audio RAM |
| **Save System** | PS1 Memory Card blocks (limited slots) | **10 Instant JSON/Binary Slots + Mid-Battle Quick-Suspend Auto-Save** (`user://saves/`) | Essential for pick-up-and-play handheld sessions on RG35XX devices |
