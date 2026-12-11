# Phase 2.5 — Audio, SFX & BGM Design Manifest

**Document Owner:** Audio Director & Sound Designer  
**Hardware Audio Constraints (Allwinner H700):**
- Total Audio RAM Budget: **≤ 40 MB** (target **~16–22 MB** resident).
- **BGM Format:** Streaming **OGG Vorbis** (`44.1 kHz`, stereo, `128 kbps`, seamless loop points via `loop_offset` metadata — streamed from SD card with `< 2 MB` decode buffer!).
- **SFX Format:** Pre-cached **mono `22.05 kHz` 16-bit WAV** for ultra-short sub-1-second impacts/UI blips (instant zero-decode latency) and **mono OGG** (`96 kbps`) for 1.5–4s explosions & ambient weather loops.
- **Handheld Speaker Mix Rule:** Small 1 W handheld speakers roll off below `140 Hz`. Every mech servo, explosion, and kick drum pairs its sub-bass with a crisp `250–900 Hz` mid-punch harmonic so impacts feel weighty even without headphones!

---

## 1. Musical Identity — "PS1 Tactical Synth meets Nusantara Harmonics"

Inspired by the tense, hypnotic late-90s tactical synth-jazz/industrial scores of *Front Mission 3* (Kohei Tanaka / Hayato Matsuo), fused subtly with authentic Bornean acoustic timbres:
- **Core Palette:** Driving analog synth basslines, crisp breakbeat/industrial percussion, Rhodes/FM electric piano chords (for Hangar & B-NET), paired with metallic **gulintangan / gamelan** ostinatos, breathy bamboo **seruling** pads (Temburong/Tutong), and urgent brass swells (Bandar Siege & Finale).
- **Dynamic Battle Flow:** Tactical map tracks stay focused and hypnotic (non-fatiguing across 15-minute missions), while **Combat Cutaways** either duck BGM by `-3 dB` to spotlight punchy SFX or crossfade a short high-intensity percussion stem on Boss/Conductor encounters.

### 1.1 Complete BGM Tracklist (14 Seamless Looping Tracks, ~24 MB Total on Disk)

| Track ID | Title | Context / Usage | Tempo & Mood | Loop Len | Est. OGG Size |
|---|---|---|---|---:|---:|
| `bgm_title` | ***Wawasan 2035 (Main Theme)*** | Title Screen & Credits | 104 BPM · Hopeful synth-brass + gulintangan motif | 1:50 | 1.8 MB |
| `bgm_hangar` | ***Bengkel Ayer & Teh Tarik*** | Mobile Hangar / Garage / Squad Talk | 94 BPM · Warm PS1 Rhodes chill-hop + soft wrench/rain pulse | 1:40 | 1.6 MB |
| `bgm_bnet` | ***B-NET 2035 (Packet Drift)*** | In-Game B-NET Terminal & Briefing | 112 BPM · Crisp minimal techno-ambient, clean modem arps | 1:35 | 1.5 MB |
| `bgm_briefing` | ***Joint Ops Command*** | Pre-Mission Strategy & Route Split | 108 BPM · Tense pulsing bass + radar ping accents | 1:30 | 1.4 MB |
| `bgm_map_bandar` | ***Golden Dome Grid*** | Brunei-Muara (Bandar Core, Kampong Ayer, Muara Port) | 122 BPM · Urgent urban tactical synth-funk + sharp percussion | 2:00 | 1.9 MB |
| `bgm_map_soas` | ***Span Over Brunei Bay*** | SOAS Bridge & Coastal Assaults | 128 BPM · Driving forward-momentum industrial rhythm | 1:50 | 1.8 MB |
| `bgm_map_tutong` | ***Mist on Tasek Merimbun*** | Tutong (Mist Basin, Mangroves, Solar Terraces) | 106 BPM · Atmospheric stealth bass + haunting bamboo/synth pad | 1:55 | 1.8 MB |
| `bgm_map_belait` | ***Seria Iron & Fire*** | Belait (Energy Corridor, KB Shipyard, Offshore Rigs) | 130 BPM · Heavy metallic industrial groove + distorted synth brass | 2:00 | 1.9 MB |
| `bgm_map_temburong` | ***Canopy Echo*** | Temburong (Canopy Array, Bio-Dome, Monsoon) | 116 BPM · Liquid DnB-lite rain rhythm + resonant gamelan chimes | 2:00 | 1.9 MB |
| `bgm_rival_meridian` | ***Corporate Sovereign*** | Rival Clashes vs. Vespera Vance / Meridian Dynamics | 134 BPM · Sharp aggressive synth-rock + staccato strings | 1:50 | 1.8 MB |
| `bgm_boss_conductor` | ***Gelombang Senyap (Conductor)*** | Boss Battles vs. *Pemandu* Units | 138 BPM · Odd-meter eerie choir-synth + sub-bass distortion | 2:00 | 1.9 MB |
| `bgm_finale_apex` | ***Dawn of 2035 (Suara Pertama)*** | Mission 15–16 Two-Part Climax | 142 BPM · Heroic orchestral-synth fusion reprising Main Theme | 2:20 | 2.2 MB |
| `bgm_victory` | ***Sovereign Clear (Rank Screen)*** | Mission Complete / Salvage Tally | 118 BPM · Crisp triumphant 45s loop | 0:45 | 0.7 MB |
| `bgm_defeat` | ***Signal Lost*** | Mission Failed / Game Over | 76 BPM · Somber fading radar drone + quiet minor chords | 0:40 | 0.6 MB |

---

## 2. Complete SFX Manifest (46 Sounds Across 7 Categories, ~6 MB Total RAM)

### 2.1 UI, Tactical Cursor & B-NET 2035 (11 SFX)
| SFX ID | Description | Target Len | Format |
|---|---|---:|---|
| `sfx_ui_cursor` | Crisp tactical grid tile tick (subtle pitch variance `±4%`) | 0.05s | WAV 22k mono |
| `sfx_ui_confirm` | Clean two-tone digital military confirm chime | 0.12s | WAV 22k mono |
| `sfx_ui_cancel` | Soft muted low-beep back/undo sound | 0.10s | WAV 22k mono |
| `sfx_ui_error` | Short dull buzz (Insufficient AP / Weight Over Output) | 0.16s | WAV 22k mono |
| `sfx_ui_tab` | Snappy metallic relay click (`L1/R1` tab & mech cycle) | 0.08s | WAV 22k mono |
| `sfx_ui_phase_banner` | Dramatic low whoosh + metallic gong chime on Phase Change | 0.65s | WAV 22k mono |
| `sfx_ui_skill_chain` | High-energy ascending synth-lock chime (`+2` semitones per chain link!) | 0.35s | WAV 22k mono |
| `sfx_ui_typewriter` | Soft radio key-blip during dialogue text crawl (throttled every 3 chars) | 0.03s | WAV 22k mono |
| `sfx_bnet_boot` | Authentic crisp 2035 sovereign terminal handshake chime | 0.70s | WAV 22k mono |
| `sfx_bnet_unlock` | Vault passcode accepted — harmonic triad + latch unlock | 0.45s | WAV 22k mono |
| `sfx_hangar_equip` | Heavy pneumatic socket clunk when swapping mech parts | 0.30s | WAV 22k mono |

### 2.2 Mech Servos & Surface-Specific Footsteps (7 SFX)
| SFX ID | Description | Target Len | Format |
|---|---|---:|---|
| `sfx_mech_servo_short` | Crisp hydraulic whine on aim / weapon raise / turn | 0.25s | WAV 22k mono |
| `sfx_mech_step_concrete` | Heavy weighted bipedal thud (Bandar / Port / Solar) | 0.20s | WAV 22k mono |
| `sfx_mech_step_wood` | Hollow resonant composite-timber stomp (Kampong Ayer stilts!) | 0.22s | WAV 22k mono |
| `sfx_mech_step_steel` | Metallic clank with subtle grate ring (SOAS Bridge / Offshore Rig / Canopy) | 0.22s | WAV 22k mono |
| `sfx_mech_step_water` | Heavy mechanical splash + hydraulic hiss (Shallow water / Mangrove) | 0.28s | WAV 22k mono |
| `sfx_mech_hover_loop` | Smooth turbine-skirt hum (Nura's `Perahu-H4` / *Echo-Drone*) | 0.80s | OGG loop |
| `sfx_mech_heavy_stomp` | Deep double-weight industrial stride (Surya's `Besi-IX` / *Monolith*) | 0.28s | WAV 22k mono |

### 2.3 Five Weapon Families (12 SFX)
| SFX ID | Weapon Family | Description | Target Len | Format |
|---|---|---|---:|---|
| `sfx_wpn_rifle_shot` | Assault | Punchy mechanical autocannon crack (looped per burst hit) | 0.14s | WAV 22k mono |
| `sfx_wpn_smg_shot` | Assault | Rapid tight tactical burst pop | 0.10s | WAV 22k mono |
| `sfx_wpn_shotgun` | CQC | Booming wide scattergun blast + shell rack | 0.35s | WAV 22k mono |
| `sfx_wpn_keris_slash` | Melee | High-frequency resonant Vibro-Keris blade sweep | 0.30s | WAV 22k mono |
| `sfx_wpn_bunker_punch` | Melee | Hydraulic charge + deafening Pile-Bunker piston slam | 0.38s | WAV 22k mono |
| `sfx_wpn_rail_charge` | Rail/Sniper | Rising electromagnetic capacitor whine (`0.35s` wind-up) | 0.35s | WAV 22k mono |
| `sfx_wpn_rail_fire` | Rail/Sniper | Supersonic electromagnetic whip-crack + thunder echo | 0.55s | WAV 22k mono |
| `sfx_wpn_missile_launch` | Ordnance | Pneumatic pod pop + twin rocket ignition whoosh | 0.45s | WAV 22k mono |
| `sfx_wpn_emp_pulse` | Tech/EMP | Sub-harmonic bass drop + crisp electric static snap | 0.50s | WAV 22k mono |
| `sfx_wpn_plasma_invader` | Invader | Eerie resonant harmonic beam sweep (*Hantu Isyarat*) | 0.40s | WAV 22k mono |
| `sfx_wpn_chaff_pop` | Support | Crackle-pop canister burst + metallic static fizz | 0.45s | WAV 22k mono |
| `sfx_wpn_sensor_ping` | Support | Clean sonar/radar telemetry lock sweep | 0.40s | WAV 22k mono |

### 2.4 Impacts, Shields, Part Destruction & Ejection (10 SFX)
| SFX ID | Description | Target Len | Format |
|---|---|---:|---|
| `sfx_hit_armor` | Sharp ballistic metallic ricochet/impact crunch | 0.18s | WAV 22k mono |
| `sfx_hit_shield_metal` | Heavy resonant steel clang (physical Tower/Buckler Shield block) | 0.32s | WAV 22k mono |
| `sfx_hit_shield_hex` | Crystalline energy deflection hum (*Hantu* Hex Shield block) | 0.35s | WAV 22k mono |
| `sfx_hit_shield_shatter` | Dramatic glass-electric collapse when EMP shatters Hex Shield | 0.55s | WAV 22k mono |
| `sfx_hit_miss_whiz` | Fast projectile pass-by zip on evaded shot | 0.15s | WAV 22k mono |
| `sfx_part_break` | Loud structural shear + short secondary explosion + spark crackle | 0.70s | WAV 22k mono |
| `sfx_mech_explode` | Multi-stage heavy detonation + tumbling metal debris (Body 0 HP / Pipeline) | 1.40s | OGG 96k mono |
| `sfx_pilot_eject` | Explosive canopy bolts + quick ascending thruster hiss | 0.65s | WAV 22k mono |
| `sfx_field_capture` | Electronic beacon lock + hydraulic clamp seal (Salvage secured!) | 0.50s | WAV 22k mono |
| `sfx_repair_nanite` | Warm shimmering hydraulic-seal & weld chime | 0.55s | WAV 22k mono |

### 2.5 Weather & Invader Ambience Loops (6 SFX)
| SFX ID | Description | Target Len | Format |
|---|---|---:|---|
| `sfx_amb_rain` | Equatorial tropical rain patter on leaves & metal (low-volume loop) | 4.0s | OGG 96k mono |
| `sfx_amb_gale` | Coastal wind & bridge cable whistle (SOAS / Offshore Rig) | 4.0s | OGG 96k mono |
| `sfx_amb_river` | Soft Brunei River water lap beneath Kampong Ayer stilts | 4.0s | OGG 96k mono |
| `sfx_amb_thunder` | Occasional distant tropical storm roll (triggered cleanly) | 2.2s | OGG 96k mono |
| `sfx_fx_warp_in` | Eerie reverse-harmonic phase drop when *Hantu Isyarat* materialize | 0.80s | WAV 22k mono |
| `sfx_fx_emp_jam_tick` | Subtle electric crackle cue on `EMP_JAM` turn start | 0.30s | WAV 22k mono |

---

## 3. Procedural & Offline Audio Generation Pipeline

To achieve 100% original, royalty-free, compact assets in Phase 3–4 without bloating repo size:
1. **Procedural SFX Synthesizer (`tools/sfx_gen.py` — Phase 3):** Pure Python (`numpy` / `wave` + subtractive/FM synthesis, filtered noise bursts, resonant metallic Karplus-Strong/comb filters, and envelope shapers) generating all 46 crisp retro-tactical SFX deterministically from a JSON preset recipe (`tools/sfx_recipes.json`), with automatic `-1 dBTP` normalization and `22.05 kHz` mono export.
2. **BGM Production Pipeline:** Sequenced tracker/MIDI-to-OGG pipeline (using lightweight GM/FM/chiptune-hybrid soundfonts or custom stems) exported with exact sample-accurate loop markers (`oggenc` / `ffmpeg`) at `128 kbps`.

---

## 4. Godot 4 `AudioServer` Architecture (H700 Zero-Crackle Contract)

```text
Master Bus (Soft Limiter @ -0.5 dB — prevents handheld speaker clipping)
├── BGM Bus (-4 dB default, 2 crossfading AudioStreamPlayer nodes)
├── Ambience Bus (-10 dB default, 1 looping AudioStreamPlayer for weather/river)
└── SFX Bus (0 dB default, fixed pool of 12 AudioStreamPlayer nodes)
```

- **Strict Voice Cap:** Maximum **`16` simultaneous audio streams** (`2` BGM + `1` Ambience + `12` SFX pool + `1` UI dedicated voice so menu clicks never drop!).
- **Pitch Micro-Variance:** Rapid burst shots (`sfx_wpn_rifle_shot`, `sfx_hit_armor`, `sfx_ui_cursor`) apply `pitch_scale = randf_range(0.95, 1.05)` to eliminate machine-gun phasing fatigue while reusing a single tiny WAV sample in RAM.
- **Audio RAM Footprint:** `~6 MB` pre-cached SFX + `~2 MB` active BGM/Ambience decode buffers = **`~8 MB` active audio RAM** (5× under our 40 MB budget!).
