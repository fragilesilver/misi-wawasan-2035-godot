# Phase 1.6 — Tactical Battle System Design Bible

**Document Owner:** Systems & Combat Designer  
**Engine Target:** Godot 4 (GDScript static-typed data-driven `Resource` architecture, deterministic RNG, <10 ms AI evaluation on Allwinner H700 Cortex-A53).  
**Design Pillar:** Clean-room evolution of *Front Mission 3*'s legendary modular mech combat—preserving **4-Part Destruction**, **AP & Distance-Scaled Counter Economy**, **Battle Skill Chains**, and **Pilot Ejection / Frame Salvage**, while adding transparent `640×480` tactical telemetry and a fifth **Tech/EMP** tactical layer.

---

## 1. Exact Turn Flow & Hierarchical State Machine

Combat runs in clean, deterministic phases with zero real-time twitch stress:

```mermaid
stateDiagram-v2
    [*] --> MissionInit
    MissionInit --> PlayerPhaseStart : Apply Weather & Turn-Start AP (+Relay Bonuses)
    PlayerPhaseStart --> CursorFree : Select any Player Mech with AP > 0
    CursorFree --> MovePreview : Press A on Mech (BFS reachable tiles by AP)
    MovePreview --> ActionMenu : Confirm Move Tile (B cancels & refunds Move AP)
    ActionMenu --> TargetSelect : Attack / Item / Field Capture / Wait
    TargetSelect --> CombatPreview : Show Hit%, Dmg Range, Counter AP, Skill Odds
    CombatPreview --> CutawaySequence : Press A (Confirm Attack)
    CutawaySequence --> CursorFree : Return to Map (Update HP/Parts/Eject/Victory)
    CursorFree --> EnemyPhaseStart : All Units Done or Start -> End Phase
    EnemyPhaseStart --> AIUnitLoop : Evaluate Utility Score -> Move -> Cutaway
    AIUnitLoop --> HazardWeatherTick : All Enemies Acted
    HazardWeatherTick --> PlayerPhaseStart : Increment Turn Counter
    CutawaySequence --> MissionEnd : Victory / Defeat Triggered
    AIUnitLoop --> MissionEnd : Victory / Defeat Triggered
```

### Turn Start Refresh Rules
1. At the start of a faction's phase, every active mech refreshes its **AP Pool** to `MaxAP` (base **12 AP**, scaling up to **24–30 AP** via Core Computer / Pilot Rank / Backpack bonuses).
2. Mechs standing on an active **Relay Tile** gain `+2 Bonus AP` (capped at `MaxAP + 4`).
3. Status timers decrement (`EMP_JAM`, `STUN`, `SENSOR_LOCK`, `CHAF_ACTIVE`); broken legs/arms remain crippled until repaired by a **Field Repair Pack**.

---

## 2. Action Point (AP) Economy & Distance-Scaled Counters

AP is the single unifying currency for **movement**, **offense**, and **counter-defense**—creating deep risk/reward decisions every turn:

### 2.1 AP Costs
| Action | AP Cost | Notes |
|---|---:|---|
| **Move 1 Tile (Standard Deck)** | `1 AP` (Hover/Light), `1–2 AP` (Biped), `2 AP` (Heavy) | Modified by terrain cost (`Mangrove/Water +1` for non-Hover; `Elevation climb +1` per step > 1) |
| **Melee Strike** *(Vibro-Keris / Pile-Bunker / Knuckle)* | `2–3 AP` | Cheap, reliable, high part-break & forced-eject chance |
| **Assault / Shotgun / SMG** | `3–4 AP` | Mid-range burst; hits spread across intact parts |
| **Tech / EMP Emitter** | `4 AP` | Strips Hex Shields, drains target AP (`-3` to `-5 AP`), boosted in Rain |
| **Railgun / Heavy Sniper** | `5–6 AP` | High single-part precision damage; demands stationary positioning or AP banking |
| **Shoulder Missile / Rocket Salvo** | `6–7 AP` | Indirect fire (arcs over walls/elevation); countered by Chaff |
| **Backpack Item** *(Repair / Chaff / Sensor Ping)* | `3 AP` | Usable before or after moving |
| **Field Capture** *(Adjacent unmanned enemy frame)* | `4 AP` | Instantly secures intact chassis for Salvage & converts/removes it from danger |

### 2.2 Counter-Attack AP Rules (FM3 Signature Mechanic)
When attacked during the enemy phase, a defender automatically **counter-attacks** if:
1. Defender is not `STUNNED` or `EJECTED`,
2. Defender has an intact weapon whose valid range includes the attacker's tile (and has direct LOS if direct-fire), AND
3. Defender's **remaining AP** meets the **Distance-Tiered Counter Cost**:

| Distance (Manhattan Tiles) | Counter AP Cost | Tactical Consequence |
|---|---:|---|
| **1–2 tiles (Close)** | **`3 AP`** | Risky to burn all AP in melee range—leaves you defenseless to counters |
| **3–4 tiles (Mid)** | **`2 AP`** | Standard assault firefight band |
| **5+ tiles (Long)** | **`1 AP`** | Snipers/Missiles can counter cheaply if they hold just 1–2 AP |

- **Counter-AP Deduction:** Executing a counter consumes that AP immediately. If multiple enemies focus-fire one mech, its AP drains until it can no longer counter—rewarding coordinated squad focus-fire!
- **Status Penalty:** `EMP_JAM` adds **`+2 AP`** to all counter costs (and drains AP directly), making Dr. Mei-Ling's EMP weapons lethal anti-counter openers.
- **480p HUD Clarity:** Before confirming any attack, the **Combat Preview Box** explicitly displays: `COUNTER: YES (3 AP)` in amber or `NO COUNTER (LOW AP / OUT OF RANGE)` in green!

---

## 3. Modular Mech Architecture (4 Parts + 2 Support Modules)

Every mech is assembled from 6 `.tres` Resource slots:

| Slot | Core Stats | Destruction Penalty (0 HP) |
|---|---|---|
| **Body** | `MaxHP`, `Armor`, `Coating (Impact/Pierce/Thermal/EMP)`, `Weight`, `Output` | **Mech Destroyed** (pilot forced-ejects if survival skill triggers, else mission KO) |
| **Left Arm** | `MaxHP`, `Armor`, `AccuracyMod`, `Weight`, `TaughtSkill`, `MountSlot (Weapon/Shield)` | **Left Weapon & Shield Disabled**; loses L-Arm accuracy bonus |
| **Right Arm** | `MaxHP`, `Armor`, `AccuracyMod`, `Weight`, `TaughtSkill`, `MountSlot (Weapon/Shield)` | **Right Weapon & Shield Disabled**; loses R-Arm accuracy bonus |
| **Legs** | `MaxHP`, `Armor`, `MoveRange`, `StepHeight`, `EvadeRating`, `LegClass (Biped/Hover/Reverse/Heavy)`, `Weight`, `TaughtSkill` | **Movement Crippled** (`MoveRange = 1`, `StepHeight = 1`, `EvadeRating = 0%`, Hover loses water-glide) |
| **Backpack** | `BonusOutput`, `BonusAP`, `Weight`, `UtilityCharges` (Repair / Chaff / Sensor / Ammo) | Cannot be targeted independently; intact while Body survives |
| **Core Computer** | `SkillSlots (2–6)`, `ChainBonus (%)`, `MaxAPBonus` | Governs equipped Battle Skills & Chain ceiling |

### Weight vs. Power Output Equation
$$\text{TotalWeight} = W_{\text{Body}} + W_{\text{LArm}} + W_{\text{RArm}} + W_{\text{Legs}} + W_{\text{Weapons}} + W_{\text{Shield}} + W_{\text{Backpack}}$$
$$\text{TotalOutput} = \text{Body.Output} + \text{Backpack.BonusOutput}$$
- **Legal Loadout:** `TotalWeight <= TotalOutput` (enforced cleanly in Mobile Hangar with real-time bar).
- **Light-Weight Agility Bonus:** If `TotalWeight <= 0.85 * TotalOutput`, the mech gains **`+5% Evade`** and **`+1 Starting AP`** (rewarding sleek agile builds like Nura's `Perahu-H4`).

---

## 4. Weapon Families, Damage Types & Coating Matrix

### 4.1 The Five Weapon Families
| Family | Typical Range | Damage Type | Shots / Burst | Special Behavior |
|---|---:|---|---:|---|
| **Melee** *(Vibro-Keris, Pile-Bunker, Shock Baton)* | `1` | `Impact` | `1` heavy hit | High part-break multiplier (`×1.25` vs. damaged parts); elevated Eject/Stun chance; ignores Shields at `50%` efficiency |
| **Assault / CQC** *(Rifles, SMGs, Shotguns)* | `1–3` (SG `1–2`) | `Pierce` | `4–8` rapid hits | Multi-hit bullets distribute across intact parts; **2× accuracy & lethal vs. Ejected Pilots** |
| **Rail / Sniper** *(Helang-R35, Suppressor Rail)* | `3–6` (min 2) | `Pierce` | `1` precision slug | High single-part alpha strike; gains `+5% Hit` per `+1` Elevation advantage; weak (`-30% Hit`) vs. Ejected Pilots |
| **Ordnance / Artillery** *(Micro-Missiles, Rockets)* | `3–6` (min 2) | `Thermal` | `2–4` warheads | **Indirect Fire** (ignores elevation/wall LOS); cannot counter at Range 1; interceptable by **Chaff Screen** |
| **Tech / EMP** *(Petir Emitter, Arc Cannon)* | `2–4` | `EMP` | `1–2` pulses | Deals **`×2.0` damage to Hex Energy Shields**, drains `3–5 AP`, inflicts `EMP_JAM` (1 turn); **+20% dmg in Tropical Downpour** |

### 4.2 Armor Coating Resistance Multipliers
Every chassis/part carries a **Coating Profile** (`Weak = 1.25×`, `Neutral = 1.00×`, `Resistant = 0.75×`, `Hardened = 0.60×`) across the 4 damage types:
- **Industrial Steel (Belait / Heavy):** Resistant to `Thermal` (`0.75×`), Neutral to `Impact/Pierce`, Weak to `EMP` (`1.25×`).
- **Composite Polymer (Brunei-Muara / Balanced):** Neutral across all 4 types (dependable all-rounder).
- **Reactive Ceramic (Meridian / Agile):** Resistant to `Pierce` (`0.75×`), Weak to `Impact` (`1.25×`).
- **Sentinel Obsidian-Hex (*Hantu Isyarat*):** Hardened vs. `Pierce`/`Thermal` (`0.70×`) while Hex Shield is active; **Vulnerable (`1.50×`) to `EMP`**!

---

## 5. Exact Clean-Room Combat Formulas (Phase 3 Spec)

All combat math is integer-clamped, deterministic per seeded `RandomNumberGenerator`, and previewable before committing.

### 5.1 Hit Rate Calculation
$$\text{Hit\%} = \text{Clamp}\Big(\text{Weapon.BaseAcc} + \text{Pilot.WeaponRankBonus} + \text{Arm.AccMod} + \text{ElevMod} + \text{FlankMod} + \text{WeatherMod} + \text{SensorBonus} - \text{Target.EffectiveEvade},\; 5,\; 99\Big)$$
- **Elevation Modifier (`ElevMod`):** `+5%` per elevation tier above target (capped at `+15%`); `-5%` per tier below target (capped at `-15%`) for direct fire.
- **Flanking Modifier (`FlankMod`):** Front arc `0%`, Side arc `+10%`, Rear arc `+20%` (and bypasses directional shields!).
- **Sensor Lock (`SensorBonus`):** `+20%` accuracy and completely negates `Mist/Haze` range penalties.
- **Target Effective Evade:** `Target.Legs.EvadeRating + Terrain.EvadeBonus + LightWeightBonus` (drops to `0%` if `Legs HP == 0` or `Target` is `STUNNED`).
- **Guaranteed Skill Override:** If an offensive **Targeted Battle Skill** (*Arm Breaker*, *Leg Sweep*, *Core Pierce*) triggers, that hit **cannot miss** (authentic FM3 feel!).

### 5.2 Damage & Shield Mitigation Formula
For each hit landing on a selected intact target part (`Part`):

1. **Raw Power:**
   $$\text{RawDmg} = \text{Weapon.PowerPerHit} \times \text{SkillMult} \times \text{WeatherMult} \times \text{CoatingMult}$$
2. **Shield Intercept Check:**
   If the target has an intact Shield on an arm facing the attack arc (Front or Shield-Side) and is not `STUNNED`:
   - Shield triggers automatically (`Base 55%`, or `100%` if *Shield Brace* triggers) and **redirects the hit to the Shield Arm** while applying shield reduction:
   $$\text{PostShieldDmg} = \text{RawDmg} \times (1.0 - \text{Shield.Mitigation})$$
   *(Standard shields mitigate `30%–50%`; Melee Impact halves shield mitigation.)*
3. **Armor & Terrain Cover Reduction:**
   $$\text{Defense} = \text{Part.Armor} \times (1.0 + \text{Terrain.DefBonus})$$
   $$\text{FinalDmg} = \max\Big(1,\; \lfloor \text{PostShieldDmg} - \text{Defense} \rfloor\Big)$$
   *(Preserves FM3's classic **"Minimum 1 Damage"** floor so grazed hits always chip cleanly.)*
4. **Overdamage & Part-Break Rule:**
   - When a Limb (`L-Arm`, `R-Arm`, `Legs`) reaches `0 HP`, it breaks immediately (playing `pixelfx` spark/explosion + updating the mech's modular sprite to damaged/smoking state).
   - **30% of excess overdamage** beyond a limb's break threshold bleeds into `Body HP` (prevents total wasted sniper alpha while still keeping surgical targeting superior).
   - Subsequent shots in a multi-hit burst automatically retarget remaining intact parts (`Body` probability rises as limbs break).

### 5.3 Hit-Location Distribution (Unmodified Attacks)
When no targeted Battle Skill overrides location, each hit rolls weighted across **currently intact** parts:
- `Body`: **40%** · `L-Arm`: **20%** · `R-Arm`: **20%** · `Legs`: **20%**
- Destroyed limbs are removed from the pool and their weights renormalize onto remaining intact parts (so crippling both arms & legs guarantees 100% hits straight to the Body!).

---

## 6. Battle Skills & Skill Chain System

### 6.1 Organic Part-Based Learning
- Every Mech Part (`Arm`, `Leg`, `Body`) teaches **1 Signature Skill**.
- Whenever a pilot attacks or defends using that part, they gain **Skill Mastery EXP** (tracked clearly on the Hangar card, e.g., `Mastery 3/5`, or instant spark chance on crits/counters). Once mastered, the skill is **permanently learned by that pilot** and can be slotted into any mech's **Core Computer** (up to `2–6` slots).

### 6.2 Skill Catalog (16 Core Skills Across 4 Categories)

| Category | Skill Name | Trigger Condition | Base Rate | Effect |
|---|---|---|---:|---|
| **Targeted Strike** | **Arm Breaker** | Melee / Rail / Assault | 18% | Guaranteed hit to target's weapon Arm (`1.25×` dmg) |
| **Targeted Strike** | **Leg Sweep** | Melee / Shotgun / Sniper | 18% | Guaranteed hit to target's Legs (`1.25×` dmg) |
| **Targeted Strike** | **Core Pierce** | Rail / Melee | 14% | Guaranteed hit straight to target's Body (`1.30×` dmg, ignores 25% armor) |
| **Multi-Hit Chain** | **Double Tap** | Assault / Shotgun | 20% | Fires a second free burst immediately (`0.85×` power, `0 AP`) |
| **Multi-Hit Chain** | **Salvo Link** | Missile / Rail | 16% | Fires paired arm + shoulder weapon in one sequence |
| **Multi-Hit Chain** | **Overclock** | Any Attack | 15% | Refunds `3 AP` immediately after attack resolves |
| **Control & Eject** | **Shock Eject** | Melee / Shotgun | 15% | High chance to **Force-Eject** enemy pilot if hit breaks a part or target Body < 50% |
| **Control & Eject** | **EMP Surge** | Tech / EMP | 22% | Doubles AP drain (`-6 AP`) and splashes `EMP_JAM` to adjacent enemies |
| **Control & Eject** | **Panic Burst** | Assault / Missile | 18% | Inflicts `CONFUSED` (`+3 AP` counter cost for 1 turn) |
| **Control & Eject** | **Canopy Ambush** | High Ground / Mist | 25% | `+30%` damage when attacking from Elevation `+2` or while undetected in Mist |
| **Defensive** | **Shield Brace** | When Attacked (Shield) | 25% | Guarantees Shield block and boosts mitigation by `+20%` |
| **Defensive** | **Chaff Screen** | When Targeted by Missiles | 28% | Intercepts and nullifies `75%` of incoming missile warheads |
| **Defensive** | **Emergency Hold** | Lethal Body Hit | 20% | Body survives lethal blow at `1 HP` (once per battle) |
| **Defensive** | **Counter Overdrive** | Counter-Attack | 20% | Reduces Counter AP cost to `0` and grants `+20%` counter damage |
| **Support** | **Quick Patch** | Repair Pack Use | 25% | Restores an extra `+35%` HP and clears `EMP_JAM` |
| **Support** | **Tactical Rally** | Kill / Capture | 25% | Grants `+2 AP` to all allies within 2 tiles |

### 6.3 Sequential Skill Chain Resolution
During any offensive exchange, the engine iterates sequentially across the pilot's equipped Core Computer slots (`0..N-1`):
1. Each eligible skill rolls `randf() < (BaseRate + CoreComputer.ChainBonus + Pilot.ProficiencyBonus)`.
2. Up to **3 skills can chain** in a single exchange (damping `-5%` per consecutive link to keep balance fair while preserving exhilarating FM3 jackpot moments!).
3. Example Chain: **`Overclock` → `Arm Breaker` → `Double Tap`** displays snappy `640×480` gold/cyan cut-in banners (`CHAIN x3!`) with `pixelfx` hit-stop & screen shake!

---

## 7. Pilot Ejection & Frame Salvage / Capture Mechanics

Faithful to FM3's high-stakes salvage loop, streamlined so handheld battles stay snappy:

1. **Triggering Forced Ejection:**
   - Triggered by **Shock Eject** skill, breaking **2+ parts** in a single exchange, or dropping an enemy's **Body below 25%** with an Impact/EMP critical.
   - The enemy pilot ejects onto an adjacent walkable tile as a **15 HP Foot Pilot** marker; the **Mech Frame remains standing on the map as an Unmanned Salvageable Chassis** (preserving its exact intact parts!).
2. **Resolving the Unmanned Frame & Pilot:**
   - **Neutralize / Surrender Pilot:** An ejected pilot has minimal offense (signal pistol, low damage) and surrenders automatically if surrounded or hit by a Shotgun/Assault burst.
   - **Field Capture (Mid-Battle):** Any adjacent ally (or Nura within 2 tiles via her *Salvage Pack*) can spend **`4 AP`** to **Tag & Secure** the unmanned frame, removing it safely from crossfire and locking in **100% Salvage**.
   - **End-of-Mission Salvage:** Any intact unmanned enemy frame remaining on the field when the mission ends is automatically recovered by Pak Cik Latif's salvage team!
3. **Why Players Love This:**
   - Destroying an enemy's Body yields standard Mod Credits (`100%` credits, `0` intact parts).
   - **Capturing an intact frame** yields **1–2 intact rare parts** (e.g., Meridian *Talon* arms or *Hantu Isyarat* Hex-Shield modules) straight into the Mobile Hangar—rewarding clever EMP + Melee/Shotgun surgical tactics!

---

## 8. Tactical AI Utility Scoring (H700-Optimized)

Each enemy unit runs an `AStarGrid2D` / BFS reachable-tile pass (`≤120` candidate tiles) paired with a fast, deterministic **Utility Scorer** (`TacticalAI.gd`, target `<8 ms` per unit on ARM Cortex-A53) parameterized by `TacticalAIProfile.tres`:

$$\text{Score}(tile, target, weapon) = w_{\text{kill}} \cdot P_{\text{kill}} + w_{\text{dmg}} \cdot \text{ExpectedDmg} + w_{\text{part}} \cdot P_{\text{break}} + w_{\text{safe}} \cdot \text{TerrainCover} - w_{\text{counter}} \cdot \text{ExpectedCounterDmg} + w_{\text{obj}} \cdot \text{ObjDist}$$

- **Aggressive Striker (*Signal Lancer*):** High `w_kill` & `w_part`; actively targets low-AP units that cannot counter.
- **Tactical Sniper (*Resonance Strider*):** High `w_safe` & elevation bonus; retreats if player closes within 2 tiles.
- **Bastion (*Aegis Monolith*):** Prioritizes holding choke points/relays and facing its Hex Shield toward the highest-damage threat.
- **Disruptor (*Swarm Weaver* / *Conductor*):** Prioritizes repairing wounded allies or EMP-jamming the player unit with the highest remaining AP.

---

## 9. Progression, Economy & Mission Ranking

- **Weapon Proficiency (`E → D → C → B → A → S`):** Pilots gain proficiency ranks by using weapon families, granting up to `+15%` Accuracy and `+10%` Skill Trigger Rate in their specialties.
- **Post-Mission Wawasan Readiness Rank (`S / A / B / C`):**
  - Scored on: **Turns Taken**, **Average Squad Damage Taken**, **Intact Frames Captured**, and **Zero Civilian Collateral**.
  - Higher ranks award bonus **Mod Credits (BND-C)** and rare **Core Computer Chips**—mirroring FM3's beloved Platinum/Gold medal loop!
