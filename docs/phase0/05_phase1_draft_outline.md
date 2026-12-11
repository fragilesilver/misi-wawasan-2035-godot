# Phase 0.5 — Draft Outline for Phase 1 (For User Review)

> **Status:** Draft Outline — Awaiting Director Approval before full expansion into `/docs/phase1/`.  
> **Approved Configuration:** Option A (2.5D Isometric Pixel Art + 2.5D Battle Cutaway) · FM3-Style Dual-Route Split · English UI with authentic Brunei Malay flavor.

Once you approve this outline (with any requested edits), **Phase 1** will produce six comprehensive design bibles inside `/docs/phase1/`:
1. `docs/phase1/01_lore_and_timeline.md`
2. `docs/phase1/02_districts_and_battlefields.md`
3. `docs/phase1/03_characters_and_factions.md`
4. `docs/phase1/04_main_questline_dual_route.md`
5. `docs/phase1/05_side_quests_and_bnet2035.md`
6. `docs/phase1/06_battle_system_design.md`

---

## 1. Lore & Timeline (`2026–2035`)

- **From *Wawasan Brunei 2035* to Sovereign High-Tech Eco-State:**
  - **2026–2029 (The Green Spine):** Belait transitions from legacy hydrocarbons to offshore **Hydrogen-Fusion Collector Rigs** linked to Bandar Seri Begawan via subsea superconducting conduits. **Kampong Ayer** is upgraded—preserving its iconic stilt-village heritage and mosques while integrating tidal micro-turbines, flood-adaptive smart walkways, and suspended mag-ferry corridors (*Cyber-Kampong Ayer*).
  - **2030–2033 (The Canopy & Orbital Relay):** Temburong's pristine rainforest becomes the **Borneo Bio-Resonance & Carbon-Capture Preserve**, crowned by a high-altitude atmospheric relay array linked to the **SOAS Bridge** energy-data backbone.
  - **2033–2035 (Project *Perisai* / Modular Frame Corps):** To replace fragile sea-wall maintenance rigs, disaster-response walkers, and coastal patrol drones, Brunei's **Institut Teknologi Pertahanan (ITP)** fields modular bipedal & hover tactical frames called **Keris Frames** (civil-defense & sovereign rapid-response mechs built on standardized Body/Arm/Leg/Backpack hardpoints).
- **The Crisis — *Gelombang Senyap* ("The Quiet Tide", 2035):**
  - On the eve of the **Wawasan 2035 Milestone Broadcast**, an anomalous deep-ocean / upper-atmosphere signal blankets Brunei's communications. Unidentified geometric carrier-craft breach coastal radar without thermal exhaust, deploying sleek, faceless autonomous/piloted hunter-mechs (**The *Silencers* / *Hantu Isyarat***).
  - Unlike conventional invaders seeking territory, they systematically target **Energy Nodes (Belait), Hydrology Relays (Brunei-Muara), Mangrove Listening Posts (Tutong), and Bio-Resonance Spires (Temburong)**—and eerily broadcast corrupted echoes of Bruneian radio traffic.
  - **The Mystery Arc (Act I → III):** Are they a rogue foreign black-ops automated fleet exploiting Brunei's clean-energy grid, an emergent rogue AI born inside the orbital relay mesh, or an anomalous signal-entity awakened by the Wawasan 2035 resonance activation? *(Dual routes reveal two complementary halves of the truth!)*

---

## 2. Locations & Four-District Tactical Theater

Every district brings distinct visual palettes (for Phase 2's 640×480 pixel art), elevation layouts, and tactical terrain rules:

| District | Named Tactical Battlefields (Draft) | Signature Visual & Gameplay Mechanics |
|---|---|---|
| **Brunei-Muara** | • **Cyber-Kampong Ayer (Water Village)**<br>• **SOAS Bridge Cyber-Causeway**<br>• **Bandar Core & Golden Dome Relay Plaza**<br>• **Muara Deepwater Container Port** | Elevated wooden-composite stilt walkways over animated water (`P.reflect`); hover legs cross water channels while bipeds hold choke bridges; SOAS Bridge features narrow sniper lanes & high crosswind accuracy penalties; Golden Dome Plaza introduces civilian shelter defense objectives |
| **Tutong** | • **Tasek Merimbun Mist Basin**<br>• **Tutong Coastal Mangrove Relay**<br>• **Bukit Ambog Solar Terraces** | Persistent **Mist/Haze** caps direct-fire range & boosts ambush/sensor-lock value; mangrove roots penalize heavy legs while favoring light bipeds/hover; stepped solar terraces create dramatic elevation fights |
| **Belait** | • **Seria Energy Corridor**<br>• **Champion-IX Offshore Rig Fortress**<br>• **Kuala Belait Automated Shipyard** | Multi-tier steel industrial gantries over open sea; volatile **Hydrogen Conduits** (destructible hazard tiles that trigger AoE thermal blasts); narrow rig catwalks reward knockback & forced ejection |
| **Temburong** | • **Ulu Temburong Canopy Array**<br>• **Rainforest Bio-Dome Sector 4**<br>• **Bangar River Logistics Depot** | Multi-level suspension walkways high above rainforest canopy; **Tropical Downpour** weather weakens Thermal/Fire weapons while amplifying **EMP/Tech** arcs and boosting weapon heat dissipation |

---

## 3. Characters, Squad & Factions (Draft Cast)

### Playable Core Squad — **Skuadron Enggang ("Hornbill Squadron")**
1. **Lt. Hadi bin Azman** *(Callsign: `Enggang-1`)* — **Protagonist.** Former ITP test-pilot who expected a ceremonial Wawasan 2035 parade, thrust into field command when Bandar goes dark. Calm, resourceful, deeply protective of home.
   - *Specialty:* Balanced Mid-Weight Biped (**Keris-01 Mk.II**), Assault Rifles & Vibro-Keris / Pile-Bunker Melee.
2. **Sgt. Dayang Nurul "Nura" Iman** *(Callsign: `Pelanduk-2`)* — Born and raised in Kampong Ayer; brilliant civil-robotics technician who modified water-village maintenance frames for combat. Sharp-tongued, fearless, improvisational.
   - *Specialty:* High-Mobility Hover Frame (**Perahu-H4**), Shotguns, Field Repair Packs & Close-Range Ejection/Disruptor skills.
3. **Cpl. Farid "Surya" Hakim** *(Callsign: `Helang-3`)* — Veteran offshore rig heavy-frame operator from Seria. Stoic, dry humor, obsessed with armor margins and weight/output ratios.
   - *Specialty:* Heavy Fire-Support Frame (**Besi-IX**), Long-Range Railguns, Shoulder Missile Pods & Heavy Shields.
4. **Dr. Mei-Ling Tan** *(Callsign: `Bayu-4`)* — Chief Resonance Architect from the Temburong Bio-Dome project. Suspects the invaders are reacting to an undocumented signal embedded inside the Wawasan 2035 relay grid.
   - *Specialty:* Light Recon / Electronic Warfare Frame (**Kupu-EW**), EMP Emitters, Sensor Lock, B-NET Decryption & Target Painting.

### Route-Exclusive Recruits, Commanders & Foils
- **Route A Exclusive Ally:** **Capt. Iskandar Shah** *(Callsign: `Harimau-5`)* — Royal Coastal Defense ace piloting a heavy shield-brawler frame; joins during the Belait Offshore defense.
- **Route B Exclusive Ally:** **Awang Zaki "Rimba" Salleh** *(Callsign: `Rimba-6`)* — Temburong ecological ranger & scout-frame sniper specializing in stealth canopy ambushes and terrain traps.
- **Commander:** **Col. Rashid bin Omar** — Pragmatic head of Joint Frame Defense Command; balances defending Bandar's population with classified state directives.
- **Rival Foil:** **Vespera Vance** — Commander of *Meridian Dynamics*, a foreign private security consortium hired to maintain Belait's fusion turbines whose real agenda clashes with Brunei's sovereignty.
- **Invader Archetypes (*Hantu Isyarat*):**
  - *Echo-Drones* (agile hover skirmishers)
  - *Resonance Striders* (tall tripod rail-snipers that drain AP)
  - *Aegis Monoliths* (heavy hex-shielded siege frames)
  - *The Conductors (Pemandu)* — Mysterious elite frames speaking in fragmented, distorted Bruneian telemetry, hinting at an intelligence that learned directly from Brunei's own Wawasan network.

---

## 4. Main Questline — Dual-Route Structure (Act I–III, ~20 Missions)

Inspired directly by *Front Mission 3*'s famous early decision fork, where **one pivotal choice splits the campaign into two distinct 7-mission middle arcs** with different locations, allies, B-NET secrets, and perspectives before converging for the climax:

### Act I — *First Signal* (Shared Opening, Missions 1–4)
- **M1: Bandar Showcase (Tutorial):** Live-fire Wawasan 2035 readiness drill at Bandar Plaza turns real when the sky fractures with signal static and unknown Recon Frames descend.
- **M2: Stilts Under Fire (Cyber-Kampong Ayer):** Evacuate residents across elevated stilt walkways while defending the Kampong Ayer hydrology hub; Nura joins with her custom hover frame.
- **M3: Crossing the SOAS Span (SOAS Bridge):** High-tension convoy escort across the 30 km cyber-causeway under long-range Invader railgun fire; Surya reinforces from the eastern pylon.
- **M4: The Fractured Relay (Bandar Command Perimeter):** Invaders jam national comms simultaneously across **Belait's Offshore Energy Spine** and **Temburong's Bio-Resonance Array**.
- **⚡ THE ROUTE SPLIT DECISION (End of M4):**
  - **Choice A — "Hold the Energy Spine" → Route A (*Perisai Daulat / Sovereign Shield*):** Follow Col. Rashid west through **Tutong & Belait** to stop the invaders (and Meridian Dynamics opportunists) from seizing the Seria Fusion Grid and Champion Offshore Fortress.
  - **Choice B — "Trace the Quiet Tide" → Route B (*Gema Rimba / Canopy Echo*):** Escort Dr. Mei-Ling Tan east into **Temburong & Tasek Merimbun** to investigate the anomalous resonance signal and uncover the true origin of the *Conductors*.

### Act II — *Two Horizons* (Missions 5A–11A **OR** 5B–11B)
- **Route A (7 Missions — Military Defense & Geopolitical Intrigue):**
  - Tutong Solar Terraces → Kuala Belait Shipyard → Seria Energy Corridor (pipeline hazard battle) → Rival showdown vs. Meridian Dynamics → Champion-IX Offshore Rig multi-stage siege → Capture of an intact *Conductor* core revealing an underground orbital uplink beneath Bandar.
- **Route B (7 Missions — Sci-Fi Mystery & Asymmetric Guerrilla Tactics):**
  - Bangar River Depot → Ulu Temburong Canopy Array (monsoon EMP storm) → Tasek Merimbun Mist Basin (ambush/sensor warfare) → Bio-Dome Sector 4 containment breach → Deciphering the *Conductors'* true nature (an autonomous orbital/deep-resonance sentinel network hijacked via a backdoor in the Wawasan 2035 clean-energy relay) → Deep-jungle infiltration back toward Brunei-Muara.

### Act III — *Wawasan Ascendant* (Reconvergence, Missions 12–16)
- **M12: Return to Muara Port:** Both perspectives reunite (with route-specific dialogue and bonus intel); combined defense of the deepwater port.
- **M13: Siege of Golden Dome Relay:** Urban multi-elevation defense of Bandar's central spire against dual waves of Invaders and rogue Meridian frames.
- **M14: Subsea Conduit Breach:** Assault on the offshore orbital tether platform uniting Belait's power grid and Temburong's resonance beam.
- **M15–M16: Two-Part Finale (*The Quiet Tide* & *Dawn of 2035*):** Confrontation with the Prime *Conductor* apex frame and final tactical/narrative decision on whether to **Purge the Resonance Grid** (pure sovereign independence) or **Harmonize & Reclaim It** (unlocking a new era for Brunei 2035)—determining ending variations and post-game unlocks.

---

## 5. Side Quests & "B-NET 2035" In-Game Terminal

Accessible between missions via a crisp, D-Pad-native `640×480` retro-futuristic terminal (**B-NET 2035**):
- **Mail & Comms (`Surat-E`):** Personal messages from squadmates' families in Kampong Ayer/Seria, ITP engineers, and cryptic anonymous tips containing **access passcodes**.
- **Public Feeds (`Suara Brunei`):** Local news bulletins, civilian forum threads reacting dynamically to your mission outcomes and collateral damage, and district weather advisories.
- **Intel & Blueprints (`Arkib Perisai`):** Password-gated corporate/defense archives unlocking **prototype Brunei mech parts** (e.g., *Keris-Zero* chassis, *Gasing* hover legs, *Petir* EMP cannon) and lore entries.
- **Combat Simulator (`Simulasi Tempur`):** Optional zero-loss VR tactical trials (classic FM3 Simulator homage) for testing loadouts, mastering Battle Skills, and earning credits/part drops.
- **Optional Side Operations (6–8 Missions):**
  - Protecting a heritage boatyard in Kampong Ayer, rescuing trapped researchers in Tasek Merimbun, clearing a rogue mining rig in Seria, and an optional secret duel against a legendary test-pilot frame.

---

## 6. Battle System Blueprint (Clean-Room FM3 Evolution)

1. **Modular 4-Part Mechs + Support Hardpoints:**
   - `Body` (Core HP, Output, fatal at 0 HP), `Left Arm` (Weapon/Shield, disabled at 0 HP), `Right Arm` (Weapon/Shield, disabled at 0 HP), `Legs` (Move/Evade/Step Height, crippled at 0 HP), `Backpack` (Bonus Output, Repair/Ammo/EMP/Sensor Packs), `Core Computer` (Battle Skill slots & Chain rating).
   - Hard constraint: `Total Weight ≤ Total Output`.
2. **AP Economy & Distance-Scaled Counters:**
   - Base **12 AP** per turn (upgradeable up to **24–30 AP** via Core/Pilot progression).
   - Moving costs `1–3 AP/tile` depending on leg type & terrain; attacking costs `2–7 AP` depending on weapon class.
   - **Counter-Attack AP Cost:** `3 AP` (1–2 tiles), `2 AP` (3–4 tiles), `1 AP` (5+ tiles). Units with insufficient remaining AP cannot counter—displayed clearly on the tactical target preview.
3. **Five Weapon Families & Four Damage Types:**
   - **Melee** (Vibro-Keris, Pile-Bunker, Hydraulic Fist) → `Impact` (high part-break & eject chance, low AP).
   - **Assault / CQC** (Autocannons, Shotguns, SMGs) → `Pierce` (multi-hit bursts spread across parts, shreds ejected pilots).
   - **Rail / Sniper** (Long-Barrel Railguns) → `Pierce` (high single-part precision, elevation bonus, high AP).
   - **Ordnance / Artillery** (Shoulder Missiles, Micro-Rockets) → `Thermal/Explosive` (ignores direct LOS walls, countered by Chaff/Point-Defense).
   - **Tech / EMP** (Pulse Emitters, Arc Disruptors) → `EMP` (drains enemy AP, scrambles sensors, disables hex shields, amplified in rain).
4. **Battle Skills & Skill Chains:**
   - Learned organically by equipping specific parts in combat, then slotted into the Core Computer.
   - Categories: **Targeted Strikes** (*Arm Breaker*, *Leg Sweep*, *Core Pierce*), **Multi-Hit Chains** (*Double Tap*, *Salvo Link*, *Overclock*), **Control/Eject** (*Shock Eject*, *EMP Surge*, *Panic Burst*), and **Defensive** (*Shield Brace*, *Chaff Screen*, *Emergency Hold [1 HP survive]*).
   - Sequential chain triggers during cutaway combat with dramatic 480p cut-in banners and `pixelfx` hit-stop.
5. **Pilot Ejection & Frame Salvage/Capture:**
   - High shock/part-break attacks or *Shock Eject* skills force enemy pilots out of their cockpit.
   - Neutralizing or convincing an ejected pilot to surrender leaves their **intact mech frame** on the field—granting high-value **Salvage / Capture** rewards (rare enemy weapons, coatings, or chassis parts) at mission end, or allowing an adjacent ally to secure it mid-battle.
6. **Terrain, Elevation & Brunei Weather Matrix:**
   - Elevation delta (`±1`, `±2+`) modifies direct-fire hit % and effective range.
   - Dynamic map weather (**Clear**, **Tropical Downpour**, **Mist/Haze**, **Coastal Gale**) meaningfully reshapes tactics each mission.

---

## Director Review Checklist (Before Proceeding to Phase 1)

Please confirm or request adjustments to any item below before I write the full `/docs/phase1/` design bibles:
- [ ] **Lore & Mystery Direction:** Happy with the Wawasan 2035 eco-futuristic Brunei tone and the *Gelombang Senyap* / *Hantu Isyarat* invader mystery?
- [ ] **Four-District Map List:** Any specific Bruneian landmarks you definitely want added or highlighted?
- [ ] **Squad & Characters:** Satisfied with the 4 core pilots (*Hadi, Nura, Surya, Mei-Ling*) + 2 route-exclusive allies (*Iskandar, Zaki*)?
- [ ] **Dual-Route Structure & Mission Count:** ~16 main missions per playthrough (~23 unique missions across both routes) + 6–8 side ops + Combat Simulator?
- [ ] **Battle System Scope:** Confirm the 5 weapon families (adding **Tech/EMP** alongside FM3's Melee/Assault/Rail/Missile) and streamlined Ejection/Capture salvage rules.
