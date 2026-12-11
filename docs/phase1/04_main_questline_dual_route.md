# Phase 1.4 — Main Questline & Dual-Route Campaign (Act I–III)

**Document Owner:** Narrative Director & Lead Game Designer  
**Campaign Design:** *Front Mission 3*-inspired **Dual-Route Split** — **16 Main Missions per playthrough** (**23 unique handcrafted main missions** across both routes) + **7 Optional Side Operations** + **B-NET 2035 Combat Simulator**.  
**Pacing Target:** Each tactical mission lasts **10–20 minutes**—ideal for pick-up-and-play handheld sessions on Allwinner H700 devices (with Mid-Battle Quick-Suspend always available).

```mermaid
flowchart TD
    M1["M1: Bandar Showcase (Bandar Core)"] --> M2["M2: Stilts Under Fire (Kampong Ayer)"]
    M2 --> M3["M3: Crossing the SOAS Span (SOAS Bridge)"]
    M3 --> M4["M4: The Fractured Relay (Bandar Perimeter)"]
    M4 --> SPLIT{"⚡ ROUTE SPLIT DECISION"}

    SPLIT -->|"Route A: Perisai Daulat\n(Hold the Energy Spine)"| A5["M5A: Bukit Ambog Solar Terraces"]
    A5 --> A6["M6A: Tutong Mangrove Relay"]
    A6 --> A7["M7A: Kuala Belait Shipyard (3-Way)"]
    A7 --> A8["M8A: Seria Energy Corridor"]
    A8 --> A9["M9A: Meridian Interception"]
    A9 --> A10["M10A: Champion-IX Outer Deck"]
    A10 --> A11["M11A: The Subsea Siphon (Route A Climax)"]

    SPLIT -->|"Route B: Gema Rimba\n(Trace the Quiet Tide)"| B5["M5B: Bangar River Depot"]
    B5 --> B6["M6B: Ulu Temburong Canopy Array"]
    B6 --> B7["M7B: Tasek Merimbun Mist Basin"]
    B7 --> B8["M8B: Silent Signal Ambush"]
    B8 --> B9["M9B: Monsoon Canopy Defense"]
    B9 --> B10["M10B: Bio-Dome Sector 4 Outer Ring"]
    B10 --> B11["M11B: Heart of the Choir (Route B Climax)"]

    A11 --> M12["M12: Return to Muara Port (Reconvergence)"]
    B11 --> M12
    M12 --> M13["M13: Siege of Golden Dome Relay"]
    M13 --> M14["M14: Subsea Conduit Breach"]
    M14 --> M15["M15: The Quiet Tide (Finale Part 1)"]
    M15 --> M16["M16: Dawn of 2035 (Finale Part 2 + Choice)"]
```

---

## ACT I — *FIRST SIGNAL* (Shared Opening, Missions 1–4)

### Mission 1: *Bandar Showcase* (Tutorial)
- **Location:** Bandar Core & Golden Dome Relay Plaza (Brunei-Muara) | **Weather:** Clear Tropical Sun
- **Story Beat:** During the live Wawasan 2035 Centennial readiness exercise, Hadi (`Enggang-1`) and Col. Rashid's training drones run a ceremonial calibration. Mid-broadcast, the sky fractures with *Gelombang Senyap* static; three sleek unknown *Echo-Drones* descend directly onto the Golden Dome Relay.
- **Tactical Focus:** Teaches D-Pad cursor, elevation advantage, 4-part targeting/damage, and banking AP for counter-attacks.
- **Deployable Squad:** Hadi (`Enggang-1`) + 2 Allied Defense Drones (auto-assist).

### Mission 2: *Stilts Under Fire*
- **Location:** Cyber-Kampong Ayer (Brunei-Muara) | **Weather:** Clear → Light Drizzle
- **Story Beat:** Smoke rises over the Brunei River as *Signal Lancers* jam Kampong Ayer's tidal micro-turbines. Hadi deploys to protect civilian hover-ferries and encounters **Sgt. Nura Iman (`Pelanduk-2`)**, fighting solo in her custom `Perahu-H4` hover frame to defend her neighborhood.
- **Tactical Focus:** Stilt walkway chokepoints vs. Hover-leg water flanking; introduces **Pilot Repair Packs** and **Shotgun / Melee Ejection** against a wounded enemy scout (teaches first Frame Salvage bonus!).
- **Unlocks:** **Nura joins permanently**; Mobile Hangar (`Pak Cik Latif`) & **B-NET 2035 Terminal** open after mission.

### Mission 3: *Crossing the SOAS Span*
- **Location:** SOAS Bridge Cyber-Causeway (Brunei-Muara → Temburong Link) | **Weather:** Coastal Gale
- **Story Beat:** An emergency data convoy carrying **Dr. Mei-Ling Tan** and Temburong sensor logs is pinned down halfway across the 30 km SOAS Bridge by long-range *Resonance Striders*. **Cpl. Farid "Surya" Hakim (`Helang-3`)** arrives from the western pylon in his heavy `Besi-IX` to break the blockade.
- **Tactical Focus:** Escorting an armored transport across cover islands under long-range sniper lanes; introduces **Railguns**, **Shoulder Missiles**, **Tower Shields**, and **Coastal Gale** penalties.
- **Unlocks:** **Surya joins permanently**; Dr. Mei-Ling joins as Tactical Intel / EW pilot candidate.

### Mission 4: *The Fractured Relay* (**Act I Climax & Route Split**)
- **Location:** Bandar Command Perimeter (Brunei-Muara) | **Weather:** Tropical Downpour
- **Story Beat:** An elite **Conductor (*Pemandu-Alpha*)** leads an assault on Bandar's national relay hub while repeating eerie, warped fragments of Wawasan 2035 broadcast speech. **Dr. Mei-Ling (`Bayu-4`)** deploys in her `Kupu-EW` frame to break the Conductor's Hex Shield with EMP bursts. The Conductor retreats once damaged—just as simultaneous distress beacons light up across **Belait's Energy Spine** (west) and **Temburong's Bio-Resonance Array** (east).
- **Tactical Focus:** First Boss-class **Hex Shield + EMP disruption** encounter; Tropical Downpour amplifies EMP while weakening fire/missiles.
- **Unlocks:** **Dr. Mei-Ling joins permanently** (all 4 core pilots active).

### ⚡ THE CRITICAL ROUTE SPLIT DECISION (Post-M4 Briefing)
Col. Rashid orders Skuadron Enggang west to secure **Belait's fusion-hydrogen power grid** before Meridian Dynamics claims emergency control—while Dr. Mei-Ling begs Hadi to escort her east into **Temburong**, convinced the source of *Gelombang Senyap* is pulsing directly beneath the Canopy Array.

- **Choice A — *"Brunei can't survive if the power grid falls. We secure Belait."*** → **Route A: *Perisai Daulat (Sovereign Shield)***
- **Choice B — *"If we don't stop the signal at its source, we'll fight ghosts forever. We go to Temburong."*** → **Route B: *Gema Rimba (Canopy Echo)***

*(Gameplay note: All 4 core pilots stay with Hadi on BOTH routes—keeping your customized squad investments intact—while the theaters, story revelations, rival encounters, 5th squadmate, and B-NET secrets diverge dramatically!)*

---

## ACT II — ROUTE A: *PERISAI DAULAT (SOVEREIGN SHIELD)* (Missions 5A–11A)

*Theme: Sovereign defense, industrial warfare, geopolitical espionage against Meridian Dynamics.*

| Mission | Battlefield & Weather | Objective & Story Beat | Tactical Hook / Reward |
|---|---|---|---|
| **M5A: *High Ground of Tutong*** | Bukit Ambog Solar Terraces · *Clear* | Push invaders off Tutong's hillside capacitor farms to restore power routing to Belait. Meet **Capt. Iskandar Shah (`Harimau-5`)** holding the summit alone. | Steep uphill climb (`Tier 0→4`); capturing Solar Relay tiles grants `+2 AP/turn`. **Capt. Iskandar joins permanently.** |
| **M6A: *Roots of Iron*** | Tutong Coastal Mangrove Relay · *Mist/Haze* | Prevent *Swarm Weavers* from hijacking the coastal listening station. Intercepted packets reveal Meridian Dynamics shut off early-warning buoys deliberately. | Mudflat movement penalties vs. elevated relay boardwalk; first Mist + Sensor-Lock mission. |
| **M7A: *Salvage Rights*** | Kuala Belait Automated Shipyard · *Clear* | A downed *Hantu Isyarat* carrier lies in drydock—and **Vespera Vance** (`Meridian Dynamics`) arrives with corporate mercenaries to seize its core by force. | **3-Way Tactical Battle** (Enggang vs. Meridian vs. Hantu). High salvage opportunity for Meridian *Talon* parts! |
| **M8A: *Seria Burn*** | Seria Energy Corridor · *Clear* | Invader *Aegis Monoliths* march down the hydrogen pipeline corridor toward the main Seria substation. Surya leads the defense of his hometown. | Destructible **Hydrogen Pipelines** trigger 3×3 Thermal chain blasts—use them against Monoliths without blowing up civilian junction nodes. |
| **M9A: *Corporate Friction*** | Kuala Belait Coastal Causeway · *Coastal Gale* | Vespera Vance attempts to detain Squad Enggang under "emergency asset protection." Intense tactical duel against Meridian's elite squad. | Fight disciplined human pilots who use **Shield Brace**, **Counter-AP banking**, and **Battle Skill Chains** just like the player. |
| **M10A: *Storm Over Champion*** | Champion-IX Offshore Rig (Outer Deck) · *Coastal Gale* | Assault the sea-swept offshore fortress after discovering Meridian's illegal subsea siphon is drawing *Hantu Isyarat* straight toward Brunei. | Narrow catwalks over deep sea; knockback melee & Hover flanks shine. |
| **M11A: *The Subsea Siphon*** *(Route A Climax)* | Champion-IX Core & Bore-Shaft · *Storm* | Confront Vespera Vance and Marcus Cole's automated defenses while a furious **Conductor (*Pemandu-Beta*)** erupts from the subsea bore-shaft. Vespera realizes Cole lied about the Sentinel's scale and withdraws; Hadi captures an intact Conductor telemetry shard pointing back to Bandar & the Subsea Tether. | Dual-boss climax (Meridian Heavy Guard + Conductor). Unlocks **Route A Prototype Frame (*Perisai-V*)** & B-NET Meridian Black-Box files. |

---

## ACT II — ROUTE B: *GEMA RIMBA (CANOPY ECHO)* (Missions 5B–11B)

*Theme: Sci-fi mystery, asymmetric rainforest guerrilla warfare, uncovering the true nature of the Sentinels.*

| Mission | Battlefield & Weather | Objective & Story Beat | Tactical Hook / Reward |
|---|---|---|---|
| **M5B: *Bangar Lifeline*** | Bangar River Logistics Depot · *Tropical Downpour* | Secure the Temburong river wharf so medical/sensor supplies survive an *Echo-Drone* raid. Meet forest ranger **Awang Zaki (`Rimba-6`)**. | Defend cargo barges over flooded riverbank; **Awang Zaki joins permanently.** |
| **M6B: *Walk Above the Clouds*** | Ulu Temburong Canopy Array · *Tropical Downpour* | Ascend the towering sky-walkways to reboot Dr. Mei-Ling's atmospheric resonance dishes while *Signal Lancers* ambush from tree-line perches. | Extreme verticality (`+4` height) + rain boosting EMP weapons & damping missiles. |
| **M7B: *Blackwater Ghosts*** | Tasek Merimbun Mist Basin · *Dense Mist/Haze* | Trace a faint harmonic echo across Brunei's ancient dark-water lake; discover that the *Hantu Isyarat* aren't firing on civilians unless provoked—they are scanning for a stolen power frequency. | Stealth & Sensor-Lock thriller; cloaked *Echo-Drones* require Mei-Ling's Scanner or Zaki's traps. |
| **M8B: *Broken Echo*** | Temburong Ridge Relay · *Clear* | A rogue Meridian recon team secretly plants a signal scrambler to frame the Sentinels as mindless alien invaders; Squad Enggang catches them red-handed. | First clash with Meridian black-ops scouts; recovers encrypted **Acoustic Ghost 04** logs. |
| **M9B: *Monsoon Ambush*** | Ulu Temburong Canopy Array (Night) · *Heavy Storm* | Hold the central canopy tower for 8 turns (or defeat enemy commander) while Mei-Ling completes a full harmonic translation of *Hantu Isyarat* transmissions. | Survival/defense tactical puzzle under shifting storm lighting & EMP lightning arcs. |
| **M10B: *Glass & Vine*** | Rainforest Bio-Dome Sector 4 (Atrium) · *Mist* | Breach the shattered geodesic eco-dome where a massive resonance spire has emerged from bedrock, guarded by *Aegis Monoliths* and *Swarm Weavers*. | Shifting **Resonance Surge Tiles** alter AP economy every 2 turns. |
| **M11B: *Heart of the Choir*** *(Route B Climax)* | Bio-Dome Sub-Floor Chamber · *Resonance Static* | Duel **Conductor (*Pemandu-Gamma*)** while Mei-Ling broadcasts a peaceful Bruneian harmonic handshake. The Conductor pauses—revealing the truth: the Sentinels are an ancient planetary guardian network awakened by Meridian's subsea siphon beneath Belait, mirroring Brunei's own B-NET to defend the biosphere. | Dramatic narrative boss fight with optional **Non-Lethal EMP Subdue** bonus condition! Unlocks **Route B Prototype Frame (*Keris-Zero Resonance*)** & Sentinel Archive logs. |

---

## ACT III — *WAWASAN ASCENDANT* (Reconvergence, Missions 12–16)

Both routes converge with tailored dialogue reflecting who joined (`Capt. Iskandar` on Route A or `Awang Zaki` on Route B) and which half of the mystery Hadi witnessed firsthand (the other half is shared via urgent B-NET debrief!).

### Mission 12: *Return to Muara Port*
- **Location:** Muara Deepwater Container Port (Brunei-Muara) | **Weather:** Clear → Dusk
- **Story Beat:** Marcus Cole activates Meridian's hijacked **Conductor Override** from the offshore tether, driving *Hantu Isyarat* frames into an indiscriminate rampage across Muara Port. Col. Rashid authorizes full joint counter-offensive; Squad Enggang fights through stacked container mazes to reopen Brunei's maritime supply line.
- **Tactical Focus:** High-density vertical container alleys; reintroduces both Meridian & Corrupted Sentinel enemies together.

### Mission 13: *Siege of Golden Dome Relay*
- **Location:** Bandar Core & Golden Dome Relay Plaza (Brunei-Muara) | **Weather:** Night + Neon Rain
- **Story Beat:** The capital itself is threatened as corrupted Sentinels and Meridian drop-pods converge on the Golden Dome Relay—the exact plaza from Mission 1, now transformed into a desperate nocturnal stand. Civilians from Kampong Ayer assist by routing emergency power to the squad's Relay Tiles.
- **Tactical Focus:** Full 5-pilot defense of 3 golden relay nodes; emotional callback to Mission 1 with full late-game builds & Skill Chains.

### Mission 14: *Subsea Conduit Breach*
- **Location:** Champion-IX Orbital Tether Platform (Belait Offshore) | **Weather:** Coastal Gale
- **Story Beat:** Squad Enggang launches a daring hover-drop onto the supercharged subsea tether where Marcus Cole is draining the Sentinel Archive. **Vespera Vance** confronts Hadi one final time—on Route A (if specific B-NET/dialogue flags were met), she can be convinced to stand down or even turn her guns on Cole's drones; otherwise, she fights an honorable rival duel.
- **Tactical Focus:** Multi-tier offshore deck assault leading directly into the Tether Core elevator.

### Mission 15: *The Quiet Tide (Finale Part 1)*
- **Location:** Subsea Tether Core Chamber | **Weather:** Resonance Surge
- **Story Beat:** Marcus Cole's override shatters—unleashing the corrupted **Prime Conductor (*Suara Pertama*)**, which merges Meridian's weapons array with the ancient Sentinel Core. Squad Enggang must disable the four outer Resonance Pylons while surviving coordinated Conductor escorts.
- **Tactical Focus:** Multi-objective tactical endurance test; encourages smart use of Repair Packs, AP banking, and EMP shield-stripping.

### Mission 16: *Dawn of 2035 (Finale Part 2 & Ending Choice)*
- **Location:** Orbital Relay Spire Summit (Overlooking Bandar & Kampong Ayer at Sunrise) | **Weather:** Clearing Storm → Golden Dawn
- **Story Beat:** In the climactic showdown atop the glowing relay spire, Squad Enggang defeats the corrupted shell of *Suara Pertama*, exposing the calm, undamaged Sentinel Archive core beneath. With the sun rising over Bandar Seri Begawan's golden domes, Hadi must make the final defining choice of **Wawasan 2035**:
  - **Ending 1 — *Sovereign Silence (Purge & Seal)*:** Sever the subsea resonance tether permanently so neither foreign corporations nor alien/ancient intelligences can ever threaten Brunei's independence. *Tone: Triumphant, grounded human resilience—Brunei builds its 2035 future strictly by its own hands.*
  - **Ending 2 — *Harmonic Wawasan (Stewardship Accord)*:** *(Enhanced "True Ending" dialogue if player completed Route B or unlocked the Sentinel Archive via B-NET 2035)* — Use Dr. Mei-Ling's handshake protocol to calm the Sentinel Archive, placing the subsea clean-energy network under Brunei's peaceful ecological guardianship. *Tone: Hopeful eco-futurist wonder—golden domes and bioluminescent rainforest canopies shine in quiet harmony.*
- **Post-Game Unlock:** **New Game+ (Alternate Route)** carrying over learned Battle Skills, B-NET archive unlocks, and a **Hardcore / Ace Tactician** difficulty mode so players naturally experience both Route A and Route B!
