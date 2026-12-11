# Phase 1.2 — Four-District Locations & Tactical Battlefields

**Document Owner:** Worldbuilder & Level Designer  
**Rendering Baseline:** Option A — 2.5D Isometric Pixel Art (`TileMapLayer`, `64×32 px` diamond tiles, `12–16 px` vertical step per elevation tier, `12×12` to `20×20` grid bounds for crisp `640×480` readability and ≤110 MB scene VRAM).

Every district of Brunei Darussalam (**Brunei-Muara**, **Tutong**, **Belait**, **Temburong**) serves as a distinct visual biome with its own tileset atlas, color palette ramp, weather profile, and signature tactical rules.

---

## 1. Master Terrain & Weather Mechanics Reference

### 1.1 Universal Tile Archetypes
| Tile Type | Move Cost (Biped / Hover / Heavy) | Cover (Def / Eva) | Special Tactical Rule |
|---|---:|---:|---|
| **Paved / Composite Deck** | 1 / 1 / 1 | 0% / 0% | Standard high-speed footing |
| **Composite Stilt Walkway** | 1 / 1 / 2 | 0% / +5% | Elevated over Water; knockback/heavy explosions can collapse cracked stilt tiles (`Fragile`) |
| **Shallow Water / Tidal Channel** | 2 / 1 / 3 | 0% / -10% | Hover legs glide at cost 1; Thermal weapons deal -15% damage; EMP arcs gain +15% damage |
| **Deep Open Sea / Abyss** | Impassable / 1* / Impassable | — | *Only Hover frames can cross deep sea (at 2 AP/tile) on Offshore Rig maps; falling off causes instant forced ejection/loss |
| **Reinforced Barrier / Golden Pillar** | Impassable (Height +2) | +20% / +15% (adjacent) | Blocks direct-fire LOS; Missiles arc over |
| **Mangrove Mud / Jungle Floor** | 2 / 1 / 3 | +10% / +10% | Slows Heavy legs; grants ambush cover |
| **Solar Panel / Relay Conduit** | 1 / 1 / 2 | 0% / 0% | Standing on active **Relay Tile** restores **+2 AP** at turn start (contested tactical objectives) |
| **Hydrogen Pipeline (Belait)** | Impassable (Destructible, 80 HP) | +15% / 0% | Destroying triggers a `3×3` cross **Thermal Blast** (60 Thermal dmg + armor scorch) |
| **Canopy Bridge (Temburong)** | 1 / 1 / 2 | 0% / +10% | High elevation (`+3` to `+4` over jungle floor); grants +15% Rail/Sniper accuracy downward |

### 1.2 Dynamic Brunei Weather States
| Weather | Primary Districts | Tactical Modifiers | Visual Cue (`pixelfx`) |
|---|---|---|---|
| **Clear Tropical Sun** | All | Baseline stats; sharp elevation sightlines | Warm golden rim light, drifting cloud shadows |
| **Tropical Downpour (*Hujan Lebat*)** | Temburong, Brunei-Muara | **EMP/Tech +20% dmg & +1 AP drain**; **Thermal/Missile -15% dmg**; Vision/Long-range accuracy `-10%` beyond 5 tiles | `weather/rain` + `weather/storm` + stilt puddles |
| **Mist / Peat Haze (*Kabus*)** | Tutong (Tasek Merimbun) | Direct-fire accuracy `-20%` beyond 4 tiles unless target is **Sensor-Locked**; boosts melee/shotgun ambush value | `weather/fog` scrolling bands |
| **Coastal Gale (*Angin Kencang*)** | SOAS Bridge, Belait Offshore | Missile/Rocket accuracy `-15%` & Railgun accuracy `-10%` at long range; Hover legs suffer +1 AP move cost against wind | Diagonal rain/spray streaks + swaying cables |

---

## 2. District 1 — Brunei-Muara (Urban Heritage, Water Village & Capital Core)

**Visual Identity:** Warm sandstone & white civic marble, Wawasan gold dome highlights (`#E6B84C`), luminous cyan transit rails (`#4CE0D2`), deep river indigo (`#132238`) with animated water reflections (`codixel P.reflect`).  
**Tileset Atlas Budget:** 1 shared `1024×1024` Urban/Water-Village atlas + 1 `512×512` Bridge/Port prop sheet (~5 MB VRAM).

### Named Tactical Battlefields
1. **Bandar Core & Golden Dome Relay Plaza** *(Missions 1 & 13)*
   - **Grid:** `14×14` (M1 Tutorial) / `18×18` (M13 Urban Siege) | **Elevation:** Tiers `0`–`3`
   - **Layout:** Ceremonial central courtyard crowned by a gleaming golden-domed civic relay hub, flanked by stepped arcades, pedestrian sky-bridges, and civilian evacuation shelters.
   - **Tactical Signature:** Clean elevation tiers teach high-ground accuracy in M1; in M13, players must defend three power relays simultaneously from north/south pincer drops while avoiding collateral damage to shelter zones.
2. **Cyber-Kampong Ayer (Water Village)** *(Mission 2 & Side Op 1)*
   - **Grid:** `16×16` | **Elevation:** Water (`0`), Stilt Walkways (`1`), Rooftop Solar Platforms (`2`)
   - **Layout:** Interlocking elevated timber-composite walkways and stilt houses spanning shimmering river channels, dotted with hover-boat docks and glowing teal hydrology pylons.
   - **Tactical Signature:** Tight bridge chokepoints favor Shield/Melee blockers while **Nura's Hover Frame** flanks freely across open river channels to snipe enemy backs and rescue trapped boats.
3. **SOAS Bridge Cyber-Causeway** *(Mission 3)*
   - **Grid:** `20×10` (elongated corridor) | **Elevation:** Main Deck (`1`), Support Pylon Towers (`3`), Emergency Lay-Bys (`1`)
   - **Layout:** Iconic twin-cable-stayed sea bridge stretching over Brunei Bay; damaged cargo pods act as staggered cover islands along a relentless forward push.
   - **Tactical Signature:** **Coastal Gale** weather + enemy long-range *Resonance Striders* perched on elevated cable pylons force leapfrogging from cover-to-cover and AP banking for counter-fire.
4. **Muara Deepwater Container Port** *(Mission 12 — Act III Reconvergence)*
   - **Grid:** `18×18` | **Elevation:** Dock (`0`), Stacked Smart-Containers (`1`–`3`), Crane Gantries (`3`)
   - **Layout:** Automated shipping yard with movable container lanes, cargo cranes, and sea-wall berths where Route A & Route B squads reunite.
   - **Tactical Signature:** Dense vertical urban labyrinth rewarding Indirect Missiles, Jetpack/Hover verticality, and flanking shots down container alleys.

---

## 3. District 2 — Tutong (Mist Basins, Coastal Mangroves & Solar Terraces)

**Visual Identity:** Muted emerald-teal canopy shadows, misty slate-lavender horizon (`#6E7F91`), dark tannin lake waters (Tasek Merimbun), warm amber solar glass terraces.  
**Tileset Atlas Budget:** 1 `1024×1024` Wetland/Terrace atlas (~4 MB VRAM).

### Named Tactical Battlefields
1. **Tasek Merimbun Mist Basin** *(Mission 7B & Side Op 3)*
   - **Grid:** `16×16` | **Elevation:** Blackwater Lake (`0`), Boardwalk Islands (`1`), Ancient Research Pavilion (`2`)
   - **Layout:** Brunei's iconic dark-water heritage lake linked by narrow floating sensor boardwalks and forested islets shrouded in dense **Mist/Haze**.
   - **Tactical Signature:** Low visibility turns battle into a **Sensor-Lock & Electronic Warfare** duel; Dr. Mei-Ling's *Scanner* reveals cloaked *Echo-Drones* before they ambush isolated legs.
2. **Bukit Ambog Solar Terraces** *(Mission 5A)*
   - **Grid:** `16×14` | **Elevation:** Tiers `0`–`4` (steep terraced hillside)
   - **Layout:** Cascading photovoltaic hillside farms overlooking the South China Sea, connected by zigzag maintenance ramps and energy capacitor pads (+2 AP Relay Tiles).
   - **Tactical Signature:** Classic uphill/downhill tactical climb where holding the upper terrace capacitor pads lets Surya's Railgun dominate the valley.
3. **Tutong Coastal Mangrove Relay** *(Mission 6A / Side Op 4)*
   - **Grid:** `16×16` | **Elevation:** Tidal Mudflats (`0`), Elevated Relay Causeway (`2`)
   - **Layout:** Intertwined mangrove root networks surrounding a coastal communications tower; heavy enemy frames bog down in the mud while amphibious/hover units maneuver through the roots.

---

## 4. District 3 — Belait (Industrial Energy Corridor & Offshore Fortresses)

**Visual Identity:** Brushed industrial steel, hazard-amber & rust accents (`#D97724`), glowing blue-white hydrogen-fusion plasma pipes (`#5EEAD4`), storm-dark South China Sea swells.  
**Tileset Atlas Budget:** 1 `1024×1024` Industrial/Offshore Rig atlas (~4 MB VRAM).

### Named Tactical Battlefields
1. **Kuala Belait Automated Shipyard** *(Mission 7A)*
   - **Grid:** `16×16` | **Elevation:** Drydock Floor (`0`), Ship Hull Scaffolding (`2`), Control Deck (`3`)
   - **Layout:** Massive coastal drydock where Meridian Dynamics security frames clash with both Invaders and Skuadron Enggang over salvage rights to a downed carrier hull.
   - **Tactical Signature:** **Three-Way Battle** (Squad Enggang vs. Meridian Dynamics vs. Hantu Isyarat)—players can bait rivals into exhausting each other's AP before sweeping in to capture intact parts!
2. **Seria Energy Corridor** *(Mission 8A & Side Op 5)*
   - **Grid:** `18×14` | **Elevation:** Ground Conduit Bed (`0`), Maintenance Overpasses (`2`)
   - **Layout:** Historic Nodding Donkey monument preserved beside gleaming 2035 hydrogen-fusion pipelines, pressurized storage spheres, and armored substation gates.
   - **Tactical Signature:** Packed with **Destructible Hydrogen Pipelines**—clever positioning lets players detonate chain reactions to strip Aegis Monolith hex shields, while protecting critical civilian power junctions.
3. **Champion-IX Offshore Rig Fortress** *(Missions 10A–11A & Mission 14 Subsea Tether)*
   - **Grid:** `16×16` (Rig Deck) / `18×18` (Orbital Tether Core) | **Elevation:** Sea (`-1` Abyss), Lower Rig (`1`), Helipad & Derrick (`3`)
   - **Layout:** Towering steel island above foaming waves (`P.reflect`), joined by grated catwalks, crane arms, and a central subsea bore-shaft glowing with anomalous violet resonance light.
   - **Tactical Signature:** **Coastal Gale** + hazardous catwalk edges where knockback melee hits or leg destruction trap enemies in exposed kill zones; hosts Route A's climax and the Act III orbital-tether assault.

---

## 5. District 4 — Temburong (Rainforest Bio-Domes & High Canopy Arrays)

**Visual Identity:** Lush deep Bornean rainforest greens (`#1B4332` → `#52B788`), crystalline geodesic Bio-Dome glass, rain-slicked bronze suspension catwalks, glowing bioluminescent spores & lightning arcs.  
**Tileset Atlas Budget:** 1 `1024×1024` Rainforest/Bio-Dome atlas (~4 MB VRAM).

### Named Tactical Battlefields
1. **Bangar River Logistics Depot** *(Mission 5B)*
   - **Grid:** `14×14` | **Elevation:** Riverbank (`0`), Supply Wharf (`1`), Cliffside Helipad (`2`)
   - **Layout:** Quiet riverside gateway into Temburong turned forward supply base; players defend medical & drone shipments arriving by hover-barge while recruiting Ranger **Awang Zaki**.
2. **Ulu Temburong Canopy Array** *(Mission 6B & Mission 9B)*
   - **Grid:** `18×14` | **Elevation:** Forest Floor (`0`), Mid-Tree Platforms (`2`), Iconic Steel Canopy Sky-Walkways (`4`)
   - **Layout:** Inspired by Brunei's famous Ulu Temburong Canopy Walk—dramatic steel-and-cable skybridges suspended above ancient dipterocarp trees, drenched in **Tropical Downpour**.
   - **Tactical Signature:** Extreme verticality (`+4` elevation) + heavy rain boosting **EMP** weapons while damping missiles; Zaki's stealth sniper perches shine on upper towers while melee fighters guard narrow skybridge rungs.
3. **Rainforest Bio-Dome Sector 4** *(Missions 10B–11B)*
   - **Grid:** `16×16` | **Elevation:** Sub-Floor Resonance Chamber (`0`), Botanical Atrium (`1`), Geodesic Catwalk Ring (`2`)
   - **Layout:** Shattered glass eco-dome overgrown with misty tropical flora, illuminated by crackling violet telemetry arcs pouring out of an ancient subterranean resonance conduit.
   - **Tactical Signature:** Dynamic **Resonance Surge Tiles** shift every 2 turns (granting +3 AP or inflicting EMP jam), framing Route B's climactic revelation about the *Conductors*.

---

## 6. District Progression & Asset Reuse Efficiency (H700 Compliance)

Because only **one district tileset atlas (`~4–5 MB` VRAM)** is loaded per mission:
- Every map stays well under **100 draw calls** (`TileMapLayer` chunks batched cleanly by Godot 4 Compatibility renderer).
- Cutaway combat backdrops reuse modular 3-layer parallax strips (`Sky/Weather`, `Midground Landmark`, `Ground Strip`) per district—just **4 lightweight backdrop packs** cover the entire 23-mission dual-route campaign!
