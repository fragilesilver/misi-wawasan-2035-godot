# Phase 1.5 — Side Quests, Brunei Cultural Touches & B-NET 2035 Terminal

**Document Owner:** Narrative Director & UX/Systems Designer  
**UX Target:** 100% D-Pad + L1/R1/A/B/X/Y navigable at native `640×480` (inspired by *Front Mission 3*'s legendary in-game Network, streamlined for crisp handheld controls without mouse-cursor hunting).

---

## 1. B-NET 2035 — The In-Game Sovereign Terminal

Accessible from the **Mobile Hangar / Campaign Hub** after Mission 2, **B-NET 2035** is Brunei's retro-futuristic, air-gapped national intranet rendered in high-contrast deep slate (`#0A1320`), Wawasan gold (`#E6B84C`), and crisp teal (`#4CE0D2`).

### 1.1 D-Pad-Native Layout (`640×480`)
- **Top Tab Bar (`L1` / `R1` to cycle):**
  1. **`SURAT-E` (Inbox / Mail)** — Personal emails from squadmates, Col. Rashid, Pak Cik Latif, family members in Kampong Ayer & Seria, and encrypted anonymous whistleblowers.
  2. **`SUARA BRUNEI` (Public Feeds & Forums)** — Citizen bulletin boards, *Tamu Kianggeh* vendor posts, weather alerts, and local reactions that **dynamically reflect your mission performance** (e.g., praising zero civilian shelter damage or gossiping about Nura's hover-frame stunts!).
  3. **`ARKIB PERISAI` (Intel & Blueprint Vault)** — Locked corporate/ITP/ecological databases. Entering **4-to-6-character passcodes** (discovered by reading `SURAT-E` and `SUARA BRUNEI` clues via a crisp D-Pad character wheel) unlocks **secret mech blueprints, rare paint liveries, and deep lore logs**.
  4. **`SIMULASI TEMPUR` (Combat Simulator)** — Zero-risk VR tactical arena (classic FM3 homage) with 12 escalating training/challenge maps to test custom builds, level up weapon proficiency, learn Battle Skills safely, and earn Mod Credits.
  5. **`GLOSARI` (Brunei & Tech Field Guide)** — Quick reference for Brunei Malay terms, Keris Frame specs, and captured *Hantu Isyarat* intel entries.
- **Controls:** `D-Pad` scrolls thread list & article text (`L2`/`R2` page jump), `A` opens/selects, `B` goes back, `Y` filters Unread/Locked, `X` copies spotted passcodes directly into your quick-fill clipboard (quality-of-life upgrade over pen-and-paper FM3 codes while preserving the joy of detective discovery!).

### 1.2 Signature B-NET 2035 Passcode Secrets & Unlocks

| Vault Node | Route Availability | Clue Source | Passcode | Unlock Reward |
|---|---|---|---|---|
| **ITP Prototype Lab 00** | Both (Act I+) | Pak Cik Latif's mail + Bandar technician forum post | `KERIS0` | **Vibro-Keris Mk.III** (High-crit Melee blade + *Arm Breaker* skill) |
| **Bengkel Ayer Hydro-Spec** | Both (Act I+) | Nura's cousin post on *Suara Brunei* about Tamoi boat races | `TAMOI4` | **Gasing-H7 Hover Legs** (Move 6, ultra-high Evade on Water/Mud) |
| **Seria Deep-Drill Manifest** | Route A (Act II) | Surya's old foreman mail + Meridian cargo manifest | `RIG09X` | **Pelantar-HV Reactor Backpack** (+45 Output, +2 Starting AP) |
| **Acoustic Ghost 04 File** | Route B (Act II) | Dr. Mei-Ling's locked lab journal from 2031 | `GEMA04` | **Petir-EX Arc Cannon** (Long-range EMP rifle + *EMP Surge* skill) |
| **Meridian Black-Box (`Vance`)** | Route A (Act II–III) | Intercepted packet after Mission 9A | `VALK77` | Unlocks **Route A Truce Dialogue** with Vespera Vance in M14 + *Talon-M7* black/crimson livery |
| **Choir Harmonic Key** | Route B (Act II–III) | Decrypted from Tasek Merimbun buoy telemetry | `WAWAS5` | Enhances **Ending 2 (*Harmonic Wawasan*)** + unlocks **Sentinel Hex-Core Computer** (6 Skill Slots!) |

---

## 2. Optional Side Operations (7 Handcrafted Missions)

Side Ops unlock organically via **`SURAT-E` distress pings** or **`SUARA BRUNEI` urgent local threads**. Completing them awards unique parts, extra credits, pilot camaraderie scenes, and positive civilian news updates.

| # | Side Op Name | Unlock Window | District / Map | Story & Authentic Cultural Touch | Signature Reward |
|---|---|---|---|---|---|
| **S1** | ***Boatyard of Tamoi*** | After M2 | Brunei-Muara (Kampong Ayer) | Rogue *Echo-Drones* threaten Pak Cik Latif's heritage boatyard and wooden *perahu* workshop while neighbors evacuate by river taxi. | **Ayer-Custom Scattergun** + Kampong Ayer Cobalt/Gold paint scheme |
| **S2** | ***Tamu Dawn Supply Run*** | After M3 | Brunei-Muara (Bandar Outskirts) | Protect an autonomous food-and-medicine convoy routed past *Tamu Kianggeh* before morning curfew; squad shares warm *teh tarik* & *kuih* afterward in a beloved quiet dialogue scene. | **3× Emergency Field Repair Packs** + Early **Tactical Rally** Computer Chip |
| **S3** | ***Lanterns on Tasek Merimbun*** | Route B (After M6B) / Act III | Tutong (Tasek Merimbun) | Rescue stranded wildlife & hydrology students trapped on the dark-water island pavilion during heavy mist using non-destructive EMP & Sensor Lock. | **Merimbun Stealth Coating** (+15% Evade in Mist/Rain) + lore on Brunei's heritage lake |
| **S4** | ***Mangrove Signal Relay*** | Route A (After M6A) / Act III | Tutong (Coastal Mangroves) | Clear jammed automated buoys along the Tutong mangrove belt before coastal fishing boats stray into invader drop zones. | **Kupu-Light Sensor Backpack** (+15% Accuracy vs. Evading targets) |
| **S5** | ***Monument of Seria*** | Route A (After M8A) | Belait (Seria Energy Corridor) | Defend the historic **Billionth Barrel Monument** & solar museum plaza from Meridian demolition drones trying to cover up subsea cable survey markers. | **Seria-IX Heavy Armor Body** (Massive Thermal resistance + *Shield Brace*) |
| **S6** | ***Canopy Fireflies*** | Route B (After M8B) | Temburong (Ulu Temburong) | Escort Ranger Zaki's bio-drone swarm through nocturnal rainforest storm clouds to tag an uncorrupted Sentinel scout without destroying it (**Zero-Kill / EMP-Only Bonus Objective**). | **Rimba-Zero Suppressor Railgun** + Hidden Sentinel sympathy flag |
| **S7** | ***Ghost of Test-Range 01*** *(Secret Ace Duel)* | Act III (After M12 + B-NET Passcode `ACE235`) | Brunei-Muara (ITP Proving Ground) | Challenge **Col. Rashid** piloting his legendary retired prototype **Perisai-Alpha** in a full-rules 5-vs-5 live-sim exhibition match with zero holds barred. | **Keris-Royal Sovereign Chassis Set** (Top-tier balanced endgame frame) |

---

## 3. Authentic Local Cultural Touches (Grounded, Never Caricatured)

- **Between-Mission Squad Banter:** Short, warm 3–5 line conversations in the Mobile Hangar (optional `Talk` prompts like FM3's bar/hangar chats)—debating the best *ambuyat* dipping sauce (*cacah tempoyak* vs. *binjai*), Nura teaching Mei-Ling Kampong Ayer slang, Surya brewing thick *kopi O* for night maintenance shifts, and Zaki describing the dawn chorus of hornbills (*enggang*) over Temburong.
- **Visual Details (Phase 2 Art Reference):** Jawi-inspired geometric lattice motifs subtly etched onto golden civic relay pillars, stilt houses with corrugated roofs upgraded with sleek solar-shingle tiles, iconic SOAS Bridge twin towers silhouetted against equatorial sunsets, and *B-NET* timestamps displayed in **`BNT (UTC+8)`**.
- **Respectful Civic Identity:** Protecting civilians, heritage landmarks, and the rainforest isn't just background flavor—missions reward **Zero Civilian Collateral** with higher **Wawasan Readiness Rank (`S / A / B / C`)**, directly boosting post-mission Salvage & Mod Credit payouts!
