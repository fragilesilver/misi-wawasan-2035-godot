# Phase 0.3 — Allwinner H700 & Godot 4 Engineering Constraints

**Approved Visual Architecture:** **Option A — 2.5D Isometric Pixel Art (`TileMapLayer` + Modular Layered Sprites) + 2.5D Side-Angle Cinematic Battle Cutaways**  
**Target Hardware:** Allwinner H700 Linux Handhelds (Anbernic RG35XX Plus / H / SP / RG40XX running muOS / Knulli / PortMaster, ARM64 Linux)

---

## 1. Hardware Profile & Runtime Envelope

| Spec | Hardware Reality (Allwinner H700) | Engineering Implication for Misi Wawasan 2035 |
|---|---|---|
| **CPU** | Quad-core ARM Cortex-A53 @ 1.5 GHz (64-bit) | Keep `_process()` idle when possible; event-driven turn state machine; avoid heavy GDScript per-frame array allocations; run AI pathfinding/scoring over AStarGrid2D / BFS in <10 ms |
| **GPU** | ARM Mali-G31 MP2 (Bifrost, OpenGL ES 3.2) | **Godot 4 Compatibility (GLES3) renderer ONLY.** Zero heavy fullscreen post-processing (no SSAO, SDFGI, MSAA, volumetric fog, or heavy bloom). Avoid overdraw > 3× screen area |
| **System RAM** | **1 GB LPDDR4** shared CPU + GPU (VRAM) | Linux/muOS (~180 MB) + Weston compositor/GPU driver (~120 MB) leave ~700 MB. **Hard Game Budget: ≤ 300 MB peak RSS + VRAM** (safe headroom ~400+ MB against OOM killer) |
| **Display** | Native **`640×480`** (4:3 aspect ratio) | Render directly at `640×480` (never 1080p downscaled). Use integer scaling + `nearest` texture filtering for razor-sharp pixel art and legible 480p fonts |
| **Controls** | D-Pad, A/B/X/Y, L1/R1/L2/R2, Start/Select | **100% gamepad-native UX.** Zero mouse cursor assumptions, zero hover tooltips, zero touch gestures; every screen has deterministic focus graphs |
| **Storage / OS** | MicroSD (FAT32/exFAT/ext4) + PortMaster Weston runtime | Keep total game package lightweight (<150–250 MB ideal); lowercase ASCII filenames everywhere (Linux case sensitivity); atomic writes for `user://saves/` |

---

## 2. Hard Memory Budget (≤ 300 MB Active Ceiling)

Because the Mali-G31 shares system LPDDR4 with the Cortex-A53 CPU, **every uncompressed RGBA8 texture in VRAM consumes system RAM directly**.

| Budget Category | Target Ceiling | Hard Limit | Enforcement Rules |
|---|---:|---:|---|
| **Godot 4 Runtime + Scripts + Scene Tree** | 120 MB | 140 MB | Minimal autoloads (max 5: `GameState`, `EventBus`, `AudioMgr`, `SaveMgr`, `SceneRouter`); strict `queue_free()` on scene swap |
| **Active Scene Textures (Tilesets, Mechs, Portraits, UI)** | 70 MB | 110 MB | Max atlas size `1024×1024` (4 MB uncompressed RGBA8) or `2048×2048` (16 MB max, rare); pack sprites per district/mode; unload inactive district tilesets immediately |
| **Cutaway VFX Atlases (`pixelfx` sheets)** | 15 MB | 25 MB | Load only VFX sheets needed for currently equipped weapons/weather on the active map; pool `AnimatedSprite2D` instances |
| **Audio (BGM Stream + Cached SFX)** | 20 MB | 40 MB | Stream all BGM from disk as OGG Vorbis (128 kbps, 44.1 kHz); keep short SFX (<2s) as mono 22.05 kHz WAV or OGG; unload unused district ambience |
| **Runtime Reserve / Pathfinding / Save Buffers** | 15 MB | 25 MB | Pre-allocate reusable `AStarGrid2D` & tactical grid arrays; zero per-frame object churn |
| **Total Active Game Footprint** | **~240 MB** | **300 MB** | Verified in Phase 3 via `Performance.get_monitor(MEMORY_STATIC)` + Linux `/proc/<pid>/status` `VmRSS` |

### Mode-Isolated Resource Streaming ("PS1 Overlay Discipline")
Inspired directly by Front Mission 3's ~105 dynamic overlays:
- **Never** keep Hub/B-NET portrait atlases, Hangar full-catalog previews, and Tactical Map tilesets resident in memory simultaneously.
- Every mode transition goes through `SceneRouter.transition_to(mode_id)` which:
  1. Fades via lightweight CanvasLayer transition (`pixelfx` wipe or solid fade).
  2. Calls `queue_free()` on the outgoing root scene.
  3. Clears temporary texture caches and awaits one frame for cleanup.
  4. Loads the next scene via `ResourceLoader.load_threaded_request()`.

---

## 3. Godot 4 Project Settings Contract (Phase 3 Baseline)

```ini
# Core project.godot invariants for Allwinner H700 (640x480 / GLES3)
[rendering]
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
textures/canvas_textures/default_texture_filter=0   # Nearest (pixel-crisp)
2d/snap/snap_2d_transforms_to_pixel=true
2d/snap/snap_2d_vertices_to_pixel=true
anti_aliasing/quality/msaa_2d=0
environment/defaults/default_clear_color=Color(0.05, 0.07, 0.11, 1.0)

[display]
window/size/viewport_width=640
window/size/viewport_height=480
window/stretch/mode="canvas_items"
window/stretch/aspect="keep"
window/stretch/scale_mode="integer"
window/vsync/vsync_mode=1
```

### Mali-G31 Shader Rules
- Allowed canvas shaders (1–2 lightweight passes max):
  - **Palette swap / faction recolor** (1D LUT lookup on indexed/grayscale channel — lets 1 mech chassis sprite sheet represent Squad, Allied, Rival, and Invader factions with zero extra VRAM).
  - **Hit flash / EMP glitch / damaged smoke tint** (uniform `flash_amount` + simple UV offset).
  - **Kampong Ayer water ripple** (cheap sin-wave UV scroll on water tile layer).
- **Forbidden on H700:** Multi-pass Gaussian blur, screen-space reflection, dynamic `PointLight2D` shadow casters with soft shadows (use baked light sprites / additive `CanvasItemMaterial` glow sprites instead), and >2 stacked `BackBufferCopy` nodes.

---

## 4. 640×480 UI Readability & Typography Standard

At `640×480` on a 3.5-inch handheld screen (RG35XX series ~228 PPI), tiny PC fonts become unreadable immediately.

- **Grid & Tile Scale:**
  - Isometric tile diamond: **`64×32` px** footprint (elevation step: `12` or `16` px vertical rise per height level). Shows ~9×11 visible tactical tiles around the cursor while leaving room for crisp corner HUD cards.
  - Tactical mech sprite canvas: **`48×48` px** or **`64×64` px** anchored to tile center.
  - Side-angle Battle Cutaway mech canvas: **`96×96` px** or **`128×128` px** (2× tactical scale for dramatic part-destruction readability).
  - Dialogue bust portraits: **`96×112` px** (clean PS1 anime/tactical framing inside bottom dialogue band).
- **Font Hierarchy (Bitmap / Crisp Pixel TTF, hinting = `None` or `Mono`, subpixel positioning = `Disabled`):**
  - **HUD Micro / Stat Tags:** `8 px` bitmap pixel font (all-caps labels like `AP`, `HP`, `EVA`, `RNG`).
  - **Body / Dialogue / B-NET Terminal:** `10 px`–`12 px` crisp pixel font (max 3 lines per dialogue box, ≤44 chars/line for effortless handheld reading).
  - **Headers / Skill Chain Callouts / Turn Banners:** `16 px` bold pixel display font.
- **Safe Margins & Contrast:**
  - `8 px` outer screen safe margin on all edges.
  - High-contrast dark navy/slate tactical panels (`#0B1220` @ 90% alpha) with crisp `1 px` Wawasan gold (`#E6B84C`) / cyan (`#4CE0D2`) borders.
  - Modular 4-part mech paper-doll uses unmistakable traffic-light + pattern states: **Cyan/Green (>60%)**, **Amber (25–60%)**, **Crimson (<25%)**, **Dark Red `X` (0 HP / Destroyed)**.

---

## 5. D-Pad & Handheld Control Mapping

Zero mouse or touch input is required anywhere in the game.

| Button | Tactical Map | Cutaway Battle | Hangar / B-NET Terminal |
|---|---|---|---|
| **D-Pad** | Move cursor / select move tile / switch targets | — | Navigate lists, tabs, menus, grid slots |
| **A (Confirm / South)** | Select unit / confirm move / open action menu / fire | Hold = 2× Fast-Forward | Confirm / equip / open thread |
| **B (Cancel / East)** | Undo move (before action) / close menu / inspect terrain | — | Back / close panel |
| **X (North)** | Toggle full unit status / part breakdown & skill card | Toggle HUD telemetry | Compare part stats / sort inventory |
| **Y (West)** | Toggle enemy threat range overlay / quick end-unit | Skip cutaway animation (optional) | Quick-equip / mark read / filter |
| **L1 / R1** | Cycle active squad units (only units with remaining AP) | — | Switch top-level tabs / squad members |
| **L2 / R2** | Snap tactical overview zoom (1× / 0.75× tactical view) or cycle targets | Toggle fast camera | Page Up / Page Down in B-NET logs |
| **Start** | Tactical Pause Menu (Objectives, Quick-Save, End Phase, Options) | Pause / Skip | System Menu / Save |
| **Select** | Toggle mini-map / terrain & weather legend | — | Context help / glossary (Brunei terms) |

---

## 6. PortMaster & ARM64 Linux Packaging Pipeline (Phase 4 Target)

1. **Export Target:** Godot 4 Linux/X11 + Wayland **ARM64 (`arm64`)** official export template (Compatibility renderer, `.pck` bundled cleanly).
2. **PortMaster Bundle Layout:**
   ```text
   ports/
   ├── Misi Wawasan 2035.sh          # PortMaster launch script (Weston + Godot 4 runtime + gptokeyb)
   └── misiwawasan2035/
       ├── game.pck                  # Packed Godot 4 project (<200 MB target)
       ├── gamecontrollerdb.txt      # SDL2 controller mappings for RG35XX / H700 devices
       └── saves/                    # Portable save directory symlinked to user://saves/
   ```
3. **Verification Gate (Phase 3 & 4):**
   - Desktop Linux test at locked `640×480` window + gamepad-only navigation.
   - Performance assertions: **60 FPS sustained**, **<100 draw calls/frame**, **<300 MB VmRSS**, **0 orphan nodes** on scene transitions.
   - Final ARM64 PortMaster smoke test on H700 hardware (or ARM64 Linux target).
