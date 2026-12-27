# Misi Wawasan 2035 — Production Documentation Index

**Project:** Misi Wawasan 2035 — Original Tactical Mech RPG  
**Target Platform:** Allwinner H700 Linux Handhelds (Anbernic RG35XX series, muOS / PortMaster, ARM64 Linux)  
**Display & Controls:** Native `640×480` (4:3, integer-scaled crisp pixel UI), D-Pad + A/B/X/Y + L1/R1/L2/R2 + Start/Select (no mouse/touch)  
**Memory Budget:** `1 GB` total system RAM (**<300 MB** active game runtime + assets ceiling)  
**Engine & Visual Style:** Godot 4 (Compatibility / OpenGL ES 3.0 renderer) — **Option A: 2.5D Isometric Pixel Art + 2.5D Side-Angle Cinematic Battle Cutaways**  
**Campaign Structure:** FM3-inspired Dual-Route Split (Act I → Route A / Route B → Act III Convergence)  
**Language Flavor:** English UI & dialogue enriched with authentic Brunei Malay terminology, callsigns, and landmarks

---

## Phase-Gate Status Tracker

| Phase | Scope | Output Folder | Status |
|---|---|---|---|
| **Phase 0** | Reconnaissance, `Front-Mission-3-PC` Study, Ghidra Clean-Room Workflow, H700 Godot 4 Constraints, Studio Setup & Phase 1 Draft Outline | [docs/phase0/](phase0/) | **Approved & Complete** |
| **Phase 1** | Full Worldbuilding, Lore, Brunei Districts, Cast, Main/Side Quests, B-NET Terminal & Battle System Bible | [docs/phase1/](phase1/) | **Approved & Complete** |
| **Phase 2** | 640×480 Art Bible, Palettes, Modular Sprite/Tileset Specs, `pixelfx`/`codixel` VFX Pipelines & Audio Design | [docs/phase2/](phase2/) | **Approved & Complete** |
| **Phase 3** | Godot 4 Architecture & 1-Map Tactical Vertical Slice (<300 MB RAM, 60 FPS on H700) | [game/](../game/) & [tools/](../tools/) | **Approved & Complete** |
| **Phase 4** | Full Campaign Production, Polish, Save System & PortMaster ARM64 Packaging | [game/](../game/) & [packaging/portmaster/](../packaging/portmaster/) | **Complete & Verified** |

---

## Phase 0 Deliverables

1. [01_fm3_recomp_technical_study.md](phase0/01_fm3_recomp_technical_study.md) — Architecture analysis of `ITSeniy/Front-Mission-3-PC`, clean-room breakdown of Front Mission 3's tactical systems, and the **Adapt vs. Simplify Matrix** for H700 Godot 4.
2. [02_ghidra_cleanroom_workflow.md](phase0/02_ghidra_cleanroom_workflow.md) — Clean-room Ghidra MIPS R3000A analysis workflow for verifying formulas and AI behavior without copying copyrighted assets or code.
3. [03_h700_godot4_constraints.md](phase0/03_h700_godot4_constraints.md) — Engineering contract for Allwinner H700 (Mali-G31 MP2, 640×480, 1 GB RAM, D-Pad-only UX, PortMaster/Weston export).
4. [04_studio_roles_and_toolkit.md](phase0/04_studio_roles_and_toolkit.md) — Adapted studio hierarchy (`Claude-Code-Game-Studios` + `claude-code-game-development`) and asset/VFX/audio pipelines (`pixelfx`, `codixel`, lightweight SFX).
5. [05_phase1_draft_outline.md](phase0/05_phase1_draft_outline.md) — Draft outline for **Phase 1** (Lore, Four Brunei Districts, Squad & Cast, Dual-Route Campaign, Side Quests / B-NET 2035, and Battle System) — approved.

## Phase 1 Deliverables

1. [01_lore_and_timeline.md](phase1/01_lore_and_timeline.md) — Brunei 2026–2035 timeline, Wawasan 2035 society & Keris Frame defense program, *Gelombang Senyap* / *Hantu Isyarat* mystery truth bible, and authentic Brunei Malay glossary.
2. [02_districts_and_battlefields.md](phase1/02_districts_and_battlefields.md) — Terrain/weather rules and named tactical maps across **Brunei-Muara**, **Tutong**, **Belait**, and **Temburong**.
3. [03_characters_and_factions.md](phase1/03_characters_and_factions.md) — Playable squad (*Hadi, Nura, Surya, Mei-Ling*), route-exclusive allies (*Iskandar, Zaki*), commanders, Meridian Dynamics rivals, and 7 *Hantu Isyarat* archetypes.
4. [04_main_questline_dual_route.md](phase1/04_main_questline_dual_route.md) — Mission-by-mission Act I–III campaign with FM3-style dual-route split (*Route A: Perisai Daulat* vs. *Route B: Gema Rimba*), 23 unique main missions, and dual endings.
5. [05_side_quests_and_bnet2035.md](phase1/05_side_quests_and_bnet2035.md) — 7 optional side operations, local Brunei cultural touches, and the D-Pad-native **B-NET 2035** terminal (Mail, Public Feeds, Passcode Vault, Combat Simulator, Glossary).
6. [06_battle_system_design.md](phase1/06_battle_system_design.md) — Complete tactical combat bible: turn FSM, AP/counter economy, modular 4-part mechs, 5 weapon families, exact clean-room hit/damage/shield formulas, 16 Battle Skills & Chains, Ejection/Salvage, and H700 AI utility scoring.

## Phase 2 Deliverables

1. [01_art_bible_and_palettes.md](phase2/01_art_bible_and_palettes.md) — `640×480` Option A Art Bible, exact hex palettes (UI, 8 faction ramps, 4 Brunei districts), HUD/Cutaway/Dialogue wireframes, and 4 lightweight Mali-G31 shaders.
2. [02_modular_sprites_and_tilesets.md](phase2/02_modular_sprites_and_tilesets.md) — Dual-scale (`48×48` / `96×96`) modular mech compositing stack & sockets, `codixel` rig workflow, `96×112` portraits, `64×32` 4-district isometric tilesets, parallax cutaway packs, and ~41 MB active VRAM budget.
3. [03_pixelfx_codixel_vfx_pipeline.md](phase2/03_pixelfx_codixel_vfx_pipeline.md) — Offline Node CLI `pixelfx` & `codixel` export specs (`--sheet --no-actor --bg none`), 7 custom palette ramps, 26 mapped VFX/weather/transition modules, and hit-stop/screen-shake pooling.
4. [04_animation_state_charts.md](phase2/04_animation_state_charts.md) — Frame-by-frame animation timing sheets & state charts for Tactical Map, Side-Angle Cutaway choreography, Skill Chain cut-ins, and UI tweens.
5. [05_audio_sfx_bgm_design.md](phase2/05_audio_sfx_bgm_design.md) — 14 looping OGG BGM tracks, 46 categorized SFX assets, Python/DSP synthesis pipeline, and Godot `AudioServer` 16-voice bus architecture (~8 MB active audio RAM).

## Phase 3 Deliverables (Playable Vertical Slice)

- **Godot 4.4 Project:** [game/project.godot](../game/project.godot) — Native `640×480` (4:3 integer scale), Compatibility GLES3, `nearest` filter, and full D-Pad/Gamepad + Keyboard mirror controls.
- **Playable Showcase:** **Mission 2 — Cyber-Kampong Ayer** ([main_battle.tscn](../game/scenes/main_battle.tscn)) featuring 3 Squad Enggang pilots (*Hadi, Nura, Mei-Ling*) vs. 3 *Hantu Isyarat* enemies (*Echo-Drone, Signal Lancer, Aegis Monolith* with Hex Shield), 2.5D side-angle cutaway stage, Skill Chains, Pilot Ejection & Field Capture, and live RAM/FPS monitor (`Select` / `Tab`).
- **Offline Asset Pipelines:** [export_pixelfx.sh](../tools/export_pixelfx.sh), [compact_vfx_sheets.cjs](../tools/compact_vfx_sheets.cjs), [generate_codixel_assets.cjs](../tools/generate_codixel_assets.cjs), and [generate_audio.py](../tools/generate_audio.py).
- **Automated Verification:** [test_vertical_slice.tscn](../game/tests/test_vertical_slice.tscn) — 18/18 checks passing (`39.2 MB` Godot static mem, `119.9 MB` total Linux `VmRSS`).

## Phase 4 Deliverables (Full Campaign & H700 PortMaster Packaging)

- **Complete Campaign Loop:** [title_screen.tscn](../game/scenes/title_screen.tscn) → [campaign_hub.tscn](../game/scenes/campaign_hub.tscn) (Route Split A/B, Finale Choice + New Game+, 10-Slot Save/Load) → [hangar_screen.tscn](../game/scenes/hangar_screen.tscn) (Live 96×96 Modular Garage & Shop with Weight ≤ Output enforcement) → [bnet_terminal.tscn](../game/scenes/bnet_terminal.tscn) (5-tab B-NET 2035 Intranet + Passcode Vault + VR Combat Simulator) → [main_battle.tscn](../game/scenes/main_battle.tscn) (All 4 Brunei Districts, 23 Main Missions + 7 Side Ops + 3 VR Trials, Belait Hydrogen Pipeline 3×3 blasts, Mid-Battle Quick-Suspend).
- **Expanded 4-District Art & Full 14-Track Audio (`5.0 MB` total `game/assets/`):** [generate_phase4_assets.cjs](../tools/generate_phase4_assets.cjs), [generate_v13_assets.cjs](../tools/generate_v13_assets.cjs), [generate_phase4_audio.py](../tools/generate_phase4_audio.py), and [generate_v12_audio.py](../tools/generate_v12_audio.py) (all 14 Phase 2.5 BGM tracks, 3 weather ambience loops, distinct enemy chassis sprites, and PortMaster box art).
- **Allwinner H700 / PortMaster Packaging & CI:** [export_presets.cfg](../game/export_presets.cfg), [Misi Wawasan 2035.sh](../packaging/portmaster/Misi%20Wawasan%202035.sh), [port.json](../packaging/portmaster/misiwawasan2035/port.json), [build_portmaster.sh](../tools/build_portmaster.sh), and [.github/workflows/ci.yml](../.github/workflows/ci.yml).
- **Full Campaign & v7.5.0 Live 3D Damage + Living Brunei Diorama Verification:** [test_full_campaign.tscn](../game/tests/test_full_campaign.tscn) - **106/106** checks passing (`165.7 MB` total Linux `VmRSS`; **124/124** total across both suites covering all **44 missions**, **12 Brunei maps**, Live 3D Severed Limbs/Limp/Damage Smoke, Living Brunei Ambient Life & Victory Orbit, 14-Livery Hangar Paint Shop, B-NET `[Y]` Mail Quick-Fill, `Vfx3DLib`, and 6-angle Dynamic Battle Camera + Zoom).

## Studio Governance

- [.studio/STUDIO_RULES.md](../.studio/STUDIO_RULES.md) — Role boundaries, vertical delegation, phase-gate checklists, and clean-room IP hygiene rules.
- `references/` *(gitignored local clones)* — Local read-only inspection copies of `Front-Mission-3-PC`, `Claude-Code-Game-Studios`, `claude-code-game-development`, `pixelfx`, and `codixel`.
