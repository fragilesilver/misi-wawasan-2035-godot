# Misi Wawasan 2035

An original **tactical mech RPG** set in eco-futuristic **Brunei Darussalam (2035)**, engineered natively for **Allwinner H700 Linux handhelds** (Anbernic RG35XX series / muOS / PortMaster) at crisp **`640×480`** resolution and **`<300 MB` RAM** (`~140 MB` total process `VmRSS` measured in 3D PS1 mode).

---

## Highlights

- **Four Bruneian Districts:** Handcrafted 2.5D isometric tactical maps across **Brunei-Muara** (Cyber-Kampong Ayer, SOAS Bridge, Bandar Core, Muara Port), **Tutong** (Tasek Merimbun Mist Basin, Bukit Ambog Solar Terraces, Mangroves), **Belait** (Seria Energy Corridor with destructible 3×3 Hydrogen Pipelines, Champion-IX Offshore Rig), and **Temburong** (Ulu Temburong Canopy Skybridges, Bio-Dome Sector 4).
- **Front Mission 3-Inspired Tactical Core (100% Clean-Room Original):**
  - **Modular 5-Part Keris Frames** (`Body`, `L-Arm`, `R-Arm`, `Legs`, and **5 Swappable Modular Backpacks**: *Standard*, *Pelantar-HV Output*, *Tamoi Nanite Repair*, *Bengkel Salvage Claw*, *Bayu Turbo EMP-Immune* + `Core Computer`) with independent part HP, destruction states, and `Weight ≤ Output` loadouts.
  - **AP & Distance-Scaled Counter Economy** (`3 AP` close, `2 AP` mid, `1 AP` long, `+2 AP` penalty under `EMP_JAM`) with transparent target & move-AP preview HUD.
  - **Five Weapon Families, Pilot Proficiency (`E → S`) & All 16 Battle Skills:** Melee / Vibro-Keris, Assault / Shotgun, Railgun, Indirect Missiles, and Tech / EMP — pilots earn live weapon XP (`+0..+15%` Accuracy, `+0..+10%` Skill Trigger rate) alongside **all 16 offensive & defensive Battle Skills** (`Double Tap`, `Arm Breaker`, `Leg Sweep`, `Core Pierce`, `Overclock`, `Shock Eject`, `EMP Surge`, `Emergency Hold`, `First Strike`, `Aegis Brace`, `Shield Bash`, `Counter Surge`, `Hex Breaker`, `Eagle Eye`, `Keris Flurry`, `AP Siphon`), **Forced Pilot Ejection**, and **Field Capture Salvage** (awarding enemy weapons directly into Hangar inventory).
  - **Dynamic Mission Mechanics & Weather Visuals:** **Convoy Escort** (`M3`, `S2`, with `+400 BND-C` intact bonus), **3-Way Faction AI** (`M7A`: Squadron Enggang vs. Meridian Dynamics vs. Hantu Isyarat), **Shifting Resonance Surges** (`M10B`, `M11B`, `M15`: `+3 AP` on Relay Pads on even turns), **Belait Destructible Hydrogen Pipelines**, **Mid-Battle Boss Dialogue Barks**, and distinct weather overlays (**Rain**, **Tutong Mist**, **Coastal Gale**, **Temburong Fireflies**).
  - **Distinct Hero & Enemy Chassis + PortMaster Box Art (`v1.9.0`):** Every Squad Enggang pilot now pilots a unique chassis silhouette (`body_keris`, `body_perahu`, `body_besi`, `body_kupu`, `body_perisai`, `body_rimba` at `48×48` & `96×96`) alongside 4 distinct enemy chassis (`body_meridian`, `body_strider`, `body_monolith`, `body_prime`), plus native `cover.png` & `screenshot.png` launcher artwork and automatic **`muOS-Keys`** controller normalization + in-game `FACE BUTTONS` swap option.
  - **Complete 14-Track OGG Soundtrack + Ambient Weather Audio:** Dedicated themes for every district, rival encounter, briefing, hangar, apex finale, victory/defeat, plus looping rain, coastal gale, and Kampong Ayer river ambience.
  - **2.5D Side-Angle Cinematic Battle Cutaways** powered by palette-swapped `pixelfx` VFX sheets, 3-layer district parallax backdrops, directional recoil & hit-stop (`FULL` / `FAST 2×` / `SKIP` options).
- **Armor Bullet Ricochet VFX & Metallic Ping SFX (`v7.4.0`):**
  - **Directional Metallic Needle Spark Cones (`Vfx3DLib.spawn_armor_ricochet`):** Added procedural `vfx_ricochet_needle.png` + synthesized metallic ping-whine SFX (`sfx_hit_ricochet.wav`, `15 KB`). Shield deflections, kinetic ballistic armor hits (`ASSAULT` / `RAIL` / `STEEL` coating), and ballistic `MISS` grazes now burst into blinding white-hot pinpoint contact flashes, 16-to-24 razor-thin arcing white-gold/amber spark needles reflected off angled armor plates, high-velocity bouncing ricochet tracer bolts, and crisp metallic dust wisps!
- **Upgraded Mech Thruster VFX, Dynamic Random Battle Camera Angles & Live Zoom (`v7.3.0`):**
  - **Dual-Class Textured Afterburner Thrusters (`MechRig3D` + `Vfx3DLib`):** Hover, Turbo, Recon, and Alien Hantu Wanzers fire **4-jet Electric Plasma/Ion thrusters** (`vfx_thruster_plasma.png` with violet Mach diamonds, cyan outer cones, glowing nozzle cores, and idle hover shimmer); Vanguard Bipeds and Heavy Bastions fire **twin/triple-nozzle Chemical Fire Afterburners** (`vfx_thruster_fire.png` with Mach-diamond flame jets) whenever moving across tiles or boost-dashing, trailing real 3D thruster wake sparks and vapor puffs!
  - **6 Dynamic Random Combat Camera Angles & Live Cutaway Zoom:** Every combat exchange automatically rotates through 6 cinematic FM3 angles (`OVER-SHOULDER L`, `OVER-SHOULDER R`, `LOW HERO`, `HIGH TACTICAL`, `SIDE DUEL`, `REVERSE IMPACT`), plus live mid-combat **`[X]` Angle Switch** and **`[L2]/[R2]` Zoom In/Out** (`0.68x` to `1.36x`)!
  - **Persistent Camera & Zoom Preferences:** Toggle **`BATTLE CAM: DYNAMIC / CLASSIC`** and **`CAM ZOOM: CLOSE / NORMAL / WIDE`** (scaling both the 3D tactical map and combat cutaways) from CampaignHub Options or the in-battle Pause Menu.
- **Textured 3D Weapon VFX Overhaul (`v7.2.0`):**
  - **10 Procedural 3D VFX Textures (`tools/generate_v72_vfx_textures.cjs`):** FBM-noise fiery side muzzle plumes (`vfx_muzzle_side.png`), 5-prong front starburst flashes (`vfx_muzzle_front.png`), tintable energy muzzle bursts (`vfx_muzzle_energy.png`), turbulent fireballs (`vfx_fireball.png`), billowing volumetric smoke clouds (`vfx_smoke_plume.png`), twin-filament jagged lightning ribbons (`vfx_lightning_beam.png`), glowing comet/tracer streaks (`vfx_trail_comet.png`), elongated spark streaks (`vfx_spark_streak.png`), sweeping curved plasma blade slashes (`vfx_slash_crescent.png`), and radial shockwave rings (`vfx_shockwave_ring.png`).
  - **Cached Crossed-Quad & Billboard 3D VFX Engine (`Vfx3DLib`):** Replaced untextured boxes/spheres across all 5 weapon families with additive crossed-quad directional flames, 4-pellet shotgun comet spreads, full-length crackling Railgun lightning beams + concentric Mach shockwave rings + fiery-electric hybrid impact bursts, 3-chain EMP lightning discharges, 3-warhead fanning curved Bezier missile salvos with fiery rocket exhausts, glowing contrail ribbons & billowing smoke trails, sweeping twin-layer cyan/gold Vibro-Keris plasma crescent slashes, and multi-layered fireball + rising dark soot artillery plumes!
- **Unified FM3 UI Consistency Overhaul & Interactive 4-District Brunei Tactical Map (`v7.1.0`):**
  - **Shared Brushed-Silver FM3 Table Chrome (`UiTheme`):** Unified `CampaignHub` (Command Deck, Side Ops, Replay, Endgame Arena, Ribbons, Archive, Banter, Options, Save Slots, Route Split, Finale Choice, Ending View) onto the crisp `v6.0` FM3 brushed-silver table design with teal selection bar, left-edge metallic scrollbar, structured briefing header, and persistent `Money` footer.
  - **Interactive 4-District Brunei Tactical Map (`[X]` on Command Deck):** Browse `BELAIT`, `TUTONG`, `BRUNEI_MUARA`, and `TEMBURONG` with `[Left/Right]` or `[L1/R1]`, animated radar sweep rings on the active district, and launch any Main, Side, Arena, Replay, or VR operation in that district directly.
  - **Unified B-NET 2035 Tabbed Terminal & 6 Illuminated Passcode Tumblers:** Rebuilt `BNetTerminal` with a brushed-silver `[L1]/[R1]` tabbed header, active teal pill, directory table, structured document header, and **6 illuminated mechanical character tumbler boxes** on `ARKIB PERISAI`.
  - **Battle Unit Inspection Coating Badges & Victory Rank Stamp:** Upgraded `BattleScene` Unit Inspection and After-Action Report overlays to unified FM3 brushed-silver frames with color-coded **Armor Coating multiplier badges (`IMP / PRC / THM / EMP`)** and a gold-framed **Readiness Rank stamp (`S / A / B`)**.
- **Sculpted Low-Poly 3D Mechs, Weapons, Pilots & Panoramic Skyboxes (`v7.0.0`):**
  - **Cached Beveled & Tapered 3D Armor Geometry (`MechMeshLib`):** Rebuilt `MechRig3D` from flat cubes into taller, athletic, faceted low-poly Wanzers using chamfered chest plates, sloped collar cages, narrow dark hydraulic waist spines, glowing optic vent strips, twin back exhaust turbines, flared shin greaves, and 3-toe mechanical clawed feet across 4 distinct role silhouettes (Athletic Vanguard/Sniper, Broad-Collared Heavy Bastion, Sleek Hover Recon, and Faceted Alien Sentinel with hovering Apex wing-fins).
  - **128x128 Weathered Armor & Hydraulic Joint Textures:** Nearest-filtered riveted panel seams, silver edge chipping, exhaust louvers, and ribbed dark gunmetal actuators.
  - **Redesigned 3D Weapons, Shields & Articulated Stranded Pilots:** Industrial reinforced **Vibro-Keris Cleaver Sword** with glowing plasma cutting edge, split-rail **Accelerator Railgun**, forearm **Scatter/Plasma Cannon** with white side ammo canister, angled **4-Tube Shoulder Missile Pod**, **Petir Tesla EMP Coils**, layered chamfered **Tower Buckler Shield** with visor slit, articulated 3-finger claw hands, and an articulated flight-suit **3D Stranded Pilot** aiming an emergency flare pistol beside a distress beacon tripod!
  - **4 Painted Panoramic PS1 Brunei Skybox Domes:** Replaced flat void backgrounds with dithered panoramic equatorial skies for **Brunei-Muara** (Golden Dawn), **Belait** (Industrial Twilight), **Tutong** (Misty Lake Overcast), and **Temburong** (Emerald Rainforest Horizon), paired with boosted key/rim lighting.
- **Authentic FM3 Hangar/Shop UI, 12 Brunei Maps & Typewriter Story (`v6.0.0`):**
  - **Front Mission 3 Hangar & Wanzer Shop Overhaul:** `[L1]/[R1]` category table (`Equip Loadout` / `Core Skills` / `Product List`) with teal highlight row, scrollbar, `Money` footer, pilot portrait beside the `[L2]/[R2]` rotatable 3D Wanzer turntable, bold `Remaining Output` bar, bottom **4-column Stat Comparison Table** with live green `▲` / red `▼` stat-delta arrows, and an FM3 **`Buy and equip` / `Buy and stock`** confirmation modal!
  - **12 Unique Brunei Tactical Maps & 18 Famous 3D Brunei POIs:** Added **4 new district maps** (Yayasan & Istana Waterfront Plaza, Pantai Seri Kenangan Sandspit, Seria Billionth Barrel Seafront, Bangar & Batang Duri River Gorge) and **8 new 3D landmarks**: **Istana Nurul Iman**, **Jame' Asr Hassanil Bolkiah Mosque**, **Mercu Dirgahayu 60**, **Seria Billionth Barrel Monument**, **Kuala Belait Port Crane**, **Pantai Seri Kenangan Lighthouse**, **Tamu Tutong Market Hall**, **Batang Duri Suspension Footbridge**, and **Bangar Waterfront Arch**!
  - **Expanded Story Cutscenes & FM3 Typewriter Dialogue Box:** Expanded Main Mission intros & outros into richer 5-to-6-line dramatic character exchanges with **0 em-dashes** across all scripts, rendered in a framed `13px` FM3 typewriter speech box synced to character-pitched comms voice blips with a bouncing `▼` prompt.
- **Endgame Crucibles (`v5.0.0`):**
  - **Operasi Benteng (10-Wave Survival Arena):** Hold Cyber-Kampong Ayer against 10 escalating waves of Hantu Isyarat, Meridian Aces, Conductors, and Suara Pertama with inter-wave **+35% Field Nanite Repair**, partial survival payouts (`+200 BND-C`/wave even on defeat), and persistent `BEST WAVE: X/10` records!
  - **Cabaran Jaguh (4-Stage Ace Boss Rush):** Four back-to-back Ace Boss duels on Belait's Champion-IX Offshore Rig (Vespera Vance → Pemandu Conductor → Col. Rashid Prototype → Suara Pertama Apex) with inter-stage repairs and `3000 BND-C` champion payout!
  - **4 Forgeable Legendary Relic Weapons & 2 Endgame Ribbons:** Unlock **`Keris Emas Sovereign`** (`76×1` Melee, 45% Eject), **`Pelantar Nova Rail`** (`96×1` Railgun, Rng 2–7), **`Temburong Storm Pod`** (`42×4` Thermal Missiles), and **`Gema-Zero Disruptor`** (`66×1` EMP, `-7 AP` Drain), plus **12 Service Ribbons** persisted across saves & New Game+.
  - **Dynamic Multi-Angle 3D Cutaway Cameras & Visible 3D Stranded Pilots:** Tailored weapon-specific camera framing (low-angle Railgun hero shot, high wide Missile salvo tracking, tight side-on Melee cleave, plus a **0.55s orbital KO camera sweep** around collapsing Wanzers!), animated **3D Stranded Pilot figures** waving beside glowing distress beacons on ejection, **character-pitched Dialogue Voice Blips**, **Boss Phase-2 Music Shifts**, and Pause Menu **`RESTART MISSION`** QoL.
- **Dual-Route Campaign (44 Total Missions) + Full Story Script, Mech Dossier & 14-Track BGM Jukebox:** Act I shared opening (`M1–M4`) → **Route Split** (*Route A: Perisai Daulat* `M5A–M11A` vs. *Route B: Gema Rimba* `M5B–M11B`) → Act III convergence (`M12–M16`) with expanded multi-speaker dialogues across all **23 Main Missions**, Dual Endings, New Game+, live procedural Brunei 4-District map + progress tracker, per-mission **S-Rank Medal Tracking**, **Mission Replay Board**, **Endgame Arena Board**, **11-Chassis Mech Encyclopedia**, **14-Track Sound Test / Jukebox**, **7 Side Operations (`S1–S7`)**, **12 VR Combat Simulator Trials (`SIM1–SIM12`)**, and **2 Endgame Crucibles**.
- **True FM3 Wanzer Shop — Salvageable 11-Chassis Hulls & 4 Armor Coatings (`v4.0.0`):**
  - **Field Capture / Field Hijack Enemy Hulls:** Capturing or hijacking enemy Wanzers now salvages their **Body Chassis** (`Talon-M5 Meridian`, `Gema-1 Echo Core`, `Jangkung-3 Strider`, `Benteng-4 Monolith`, `Suara Pertama Apex`) and **Armor Coating** directly into your Mobile Hangar inventory alongside their weapons!
  - **Full Modular Body & Coating Swapping in Hangar:** Mount any of the **11 distinct 3D Body Chassis** (with unique HP, Armor, Output, Weight, and **Integrated Hex Shields** up to `90 HP` projected live on the 3D Hangar turntable and deployed in battle!) and any of the **4 Armor Coatings** (`Composite Std`, `Belait Steel`, `Meridian Ceramic`, `Obsidian Hex Weave`) while preserving paid Reactor/Hull tuning upgrades.
  - **Expanded 23-Item Bengkel Ayer Shop & NG+ Carryover:** Buy unlocked chassis hulls, coatings, weapons, backpacks, legs, and upgrades; all unlocked hulls & coatings persist in 10-slot saves and carry over into New Game+.
- **Tactical Clarity & FM3 Depth:** Isometric **Facing Direction Chevrons** (`ROTATE FACING (0AP)` + auto-face on Hold), high-contrast **Weapon Range & Valid Target Highlighting** (plus red pipeline, gold salvage, and movement-reach previews), **FM3 Squad Link Fire Support** (nearby ready allies with `≥3 AP` coordinate an automatic `-2 AP` follow-up volley), ejected-mech **`FIELD HIJACK (3AP)`** (convert enemy frame into a live mid-battle ally!), **`SCAVENGE CORE (2AP)`**, **`FIELD CAPTURE (4AP)`**, **Stranded Pilot 2-Turn Re-Board Threat**, flank-seeking & hazard-aware AI with Boss Emergency Repair, **In-Battle Combat Log / Intel**, custom visual sprites for all 5 Backpacks, and 2.5D cutaway parallax camera panning.
- **Gritty 1999 PS1 Low-Poly 3D Tactical Engine & Live 3D Cutaways (`v3.0.0`):**
  - **3D Brunei Landmark Remaster, Persistent Scorch Craters & True 3D Weather (`v4.1.0`):** Iconic low-poly 3D landmarks framing every district — pure ivory-and-gold **Omar Ali Saifuddien Mosque & Mahligai Royal Barge** + **SOAS Suspension Bridge cable towers** + Kampong Ayer stilt houses (**Brunei-Muara**), animated bobbing **Seria "Nodding Donkey" Oil Pumpjacks** & flickering **Offshore Flare Stack** (**Belait**), **Tasek Merimbun Malay Lake Pavilion** & **Bukit Ambog Solar Terraces** (**Tutong**), and **Ulu Temburong 60m Steel Canopy Observation Tower** & translucent emerald **Geodesic Bio-Dome** (**Temburong**). Paired with **persistent charred scorch craters** after pipeline/mech explosions, **water splash ripples** on Water/Mangrove footsteps, and **true 3D Rain / Feathered Mist / Coastal Gale / Temburong Fireflies** inside the 3D scene!
  - **Upgraded 6-Family 3D Combat VFX & Dynamic FX Lighting (`v3.2.0`):** Pooled dynamic combat `OmniLight3D` illuminating nearby mechs and stilts on impact, full-length dual-core **Railgun** charge & Mach-ring laser beams, jagged crackling **EMP** lightning bolts, multi-warhead smoke-trailed **Missile** salvos, sweeping cyan-gold **Vibro-Keris** crescent blade arcs, pulsing **Invader Plasma** orbs, and multi-petal **Assault** muzzle flares with spinning ejected brass shell casings.
  - **Articulated Low-Poly 3D Modular Wanzers (`MechRig3D`):** Distinct procedural low-poly silhouettes for all **11 chassis bodies**, 4 leg classes (`Biped`, `Hover`, `Heavy`, `Broken`), 5 backpacks, and 8 weapons/shields (including glowing Vibro-Keris blades, twin railguns, missile pods, and Hex Shield energy cages).
  - **90° Isometric 3D Camera Rotation (`L2` / `R2`):** Smooth 4-quadrant tactical camera orbiting with automatic D-Pad directional remapping so navigation always feels natural.
  - **Heavy Wanzer Combat Choreography & Readable Mid-Battle Dialogues (`v3.1.0`):** Authentic FM3 ~3.5–5s cinematic combat pacing with pre-shot hydraulic crouch aiming stances, boost-dash melee charges with rear thruster flares + overhead backswing windups, arched missile trajectories, heavy arm/torso recoil kickback, defender shield-brace & knockback skids, tumbling 3D armor debris chunks, dramatic 2-stage collapse KO explosions, and **press-`[A]` FM3 portrait dialogue boxes** for all mid-battle Boss/Ace barks & first rival clashes (never auto-skipping mid-sentence!).
  - **Live 3D Rotating Turntable Bays & Cohesive FM3 Chrome:** Rotating 3D Wanzer turntables (`MechTurntable3D`) in the **Title Screen**, **Mobile Hangar** (live part/paint swap), and **11-Chassis Mech Encyclopedia**, paired with `fm3_mono.ttf` military monospace typography, FM3 brushed-silver hardware panels across every screen, and an instant **`GRAPHICS ENGINE: 3D_PS1 / 2D_PIXEL`** switch in Options & Pause Menu!
- **Authentic Front Mission 3 Tactical UI & Painterly PS1 Portraits (`v2.2.0`):** Full-bleed battlefield with brushed-silver translucent top info & action bars (`Select Action`), **slanted parallelogram Blue-Cyan vs. Red-Gold gradient HP bars** (`Body`, split `Arm L | R`, `Leg`, `Hex / AP`), floating over-unit **`AP 12 -4`** map ribbon with emerald cursor, luminous cyan/orange tactical grid tiles, **FM3 top dialogue bar**, **9 painterly 1999 PS1-era illustrated cast portraits (`96×112`)**, real color-coded **console button glyphs** (`PromptBar`), **18 pixel-art tactical icons**, true geographic **Brunei Darussalam 4-District Map**, and **56 rebuilt modular mech sprites**.

---

## Download & Install (Allwinner H700 / PortMaster)

1. Download **`Misi_Wawasan_2035_PortMaster.zip`** from the [Releases](../../releases) tab.
2. Extract it into your PortMaster `ports/` directory (e.g., `/roms/ports/` or `/mnt/mmc/ports/` on muOS) so `Misi Wawasan 2035.sh` and `misiwawasan2035/` sit side-by-side.
3. On first launch (with Wi-Fi on), PortMaster automatically downloads **`godot_4.4.squashfs`** and **`weston_pkg_0.2.squashfs`** via `harbourmaster` (or install them manually in PortMaster Runtime Manager).

---

## Run Locally (Desktop Linux / Godot 4.4)

```bash
# Run from source:
godot4 --path game

# Or run the packed archive directly:
godot4 --main-pack path/to/game.pck
```

### Controls (Gamepad / Keyboard Mirror)
| Action | Gamepad | Keyboard |
|---|---|---|
| Move Cursor / Menus | D-Pad | Arrow Keys / `WASD` |
| Confirm / Select / Hold 2× Cutaway | `A` (South) | `Z` / `Enter` |
| Cancel / Undo Move | `B` (East) | `X` / `Esc` |
| Full Unit Inspection (Coating & Skills) | `X` (North) | `C` |
| Enemy Threat Overlay / Skip Cutaway / Hangar Tab | `Y` (West) | `V` |
| Cycle Ready Units / Tabs | `L1` / `R1` | `Q` / `E` |
| Rotate 3D Isometric Camera 90° | `L2` / `R2` | `[` / `]` |
| Tactical Command / Quick-Suspend / Skip Briefing | `Start` | `Space` |
| Toggle Live RAM/FPS Telemetry vs. Minimap | `Select` | `Tab` |

---

## Documentation & Build Scripts

- Master production documentation (Phases 0–4): [docs/README.md](docs/README.md)
- Reproducible PortMaster build script: `bash tools/build_portmaster.sh`
- Automated GitHub Actions CI & Tag Release pipeline: [.github/workflows/ci.yml](.github/workflows/ci.yml)
- Automated headless Godot 4.4 verification suites (`123/123` checks passing):
  - `godot4 --headless --path game res://tests/test_vertical_slice.tscn`
  - `godot4 --headless --path game res://tests/test_full_campaign.tscn`
