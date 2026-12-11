# Phase 2.4 — Animation State Charts & Combat Choreography

**Document Owner:** Technical Artist & Gameplay Programmer  
**Frame Pacing Target:** `60 FPS` display refresh on Allwinner H700; pixel sprite animations authored at crisp **`8–15 FPS`** (`4–7` display ticks per sprite frame) to capture authentic 32-bit PS1/GBA snappy timing while keeping sprite sheets ultra-compact.

---

## 1. Tactical Map Mech Animation State Chart (`48×48` Isometric)

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Selected : Player Cursor Confirms Unit
    Selected --> MoveLoop : Execute Path (AStarGrid2D)
    MoveLoop --> Idle : Reach Tile (No Action)
    MoveLoop --> AimFacing : Confirm Target (Snap to 4-Way Isometric)
    AimFacing --> MapQuickFire : If Cutaway Skipped / Fast Mode
    AimFacing --> CutawayHandOff : Standard Mode
    MapQuickFire --> Idle : Resolve Damage Numbers
    CutawayHandOff --> Idle : Return from Cutaway
    Idle --> DamagedIdle : Any Limb HP == 0 (Attach Smoke Emitter)
    Idle --> StunnedEmp : Status == EMP_JAM / STUN
    Idle --> EjectedEmpty : Pilot Forced Out (Lights Off + Salvage Beacon)
    Idle --> Destroyed : Body HP == 0 (Explode + Wreck Tile)
```

### Tactical Sprite Frame Budgets (Per Modular Chassis)
| State | Frames | FPS | Loop? | Visual Detail |
|---|---:|---:|---|---|
| `idle` (Biped / Heavy / Reverse) | 4 | 6 | Yes | Subtle 1 px torso hydraulic breath + pulsing optic LED |
| `idle` (Hover — Nura / Echo-Drone) | 4 | 8 | Yes | Smooth ±2 px vertical float bob + skirt thruster glow |
| `move_walk` (Biped / Heavy / Reverse) | 6 | 12 | Yes | Crisp weight-shifted 2-step stride (synced to surface footstep SFX) |
| `move_hover` (Hover) | 4 | 12 | Yes | Forward lean (`10°`) + bright rear hover jet |
| `damaged_idle` | 4 | 6 | Yes | Asymmetric limp tilt (broken legs) + intermittent `vfx_damaged_smoke` |
| `ejected_empty` | 2 | 4 | Yes | Cockpit hatch open, optics dim `#1E293B`, pulsing gold Salvage icon |
| `map_quick_hit` | 3 | 15 | No | 1-frame white flash + 2-frame knockback recoil (used when Cutaway Skip is ON) |

---

## 2. Side-Angle Cinematic Battle Cutaway State Chart (`96×96`)

Every combat exchange follows a tight, punchy **2.8-to-4.5 second** choreography (compressed to **1.4–2.2s** when holding `A` for `2×` Fast-Forward, or **0.6s** on-map summary when `Y` Skip is toggled):

```mermaid
sequenceDiagram
    participant Cam as CutawayCamera
    participant Atk as Attacker (Left/Right)
    participant VFX as VfxPool (pixelfx)
    participant Def as Defender (Opposite)

    Cam->>Cam: 0.20s Glitch/Iris Wipe + Parallax Slide-In
    opt Battle Skill Chain Triggered
        Cam->>Atk: 0.35s Gold Cut-In Banner + Eye Strip + Skill Chime
    end
    Atk->>Atk: 0.25s Weapon Raise / Wind-Up Pose
    Atk->>VFX: Fire Weapon (Muzzle + Tracer / Rail / EMP / Missile)
    Atk->>Atk: 0.15s Recoil Kick + Shell/Vent Puff
    alt Defender Shield Intercepts
        Def->>Def: 0.10s Raise Shield Arm
        VFX->>Def: Shield Clang + Sparks + 0.08s Hit-Stop
    else Direct / Skill Hit
        VFX->>Def: Impact Sparks + 0.06-0.14s Hit-Stop + Camera Shake
        Def->>Def: 0.20s Stagger Recoil + Floating Part Damage Popups
    end
    opt Part Reaches 0 HP
        VFX->>Def: vfx_part_break (0.14s Freeze) + Detach Limb Sprite + Smoke
    end
    opt Pilot Forced Ejection
        VFX->>Def: vfx_eject_boost + Pilot Parachute Arc + "PILOT EJECTED!" Banner
    end
    opt Defender Can Counter (Alive & Remaining AP >= Band Cost)
        Cam->>Def: 0.20s "COUNTER (-X AP)" Flash
        Def->>Atk: Execute Counter Exchange (Same Compact Loop)
    end
    Cam->>Cam: 0.20s Clean Wipe Back to Tactical Map
```

### Cutaway Mech Animation Frame Sheets (`96×96` Layered Parts)
| Animation Key | Frames | FPS | Trigger & Timing Notes |
|---|---:|---:|---|
| `stance_ready` | 4 | 6 | Looping combat breathing stance; weapon poised |
| `aim_windup` | 3 | 12 | Snaps to aiming pose (`0.25s`); Railgun/EMP charges optic core |
| `fire_burst` | 4 | 15 | Cycles arm recoil (`-2 px` X kick) synced per Assault/Shotgun bullet |
| `fire_heavy` | 5 | 12 | Deep torso brace + heavy Railgun/Missile kickback + vent recovery |
| `melee_lunge` | 6 | 15 | 2-frame dash forward → 1-frame snap strike (holds during `0.14s` hit-stop) → 3-frame follow-through & back-hop |
| `shield_guard` | 3 | 15 | Snaps Shield Arm across torso + subtle knockback brace |
| `hit_stagger` | 4 | 15 | 1-frame white `hit_flash` uniform → 2-frame rock back → 1-frame recover |
| `part_break_react` | 5 | 12 | Violent recoil + flying armor debris + permanent swap to `arm_stump_spark` or `legs_damaged` |
| `eject_sequence` | 6 | 12 | Hatch blasts open → white/gold thruster arc launches pilot sprite upward out of frame → mech slumps powered-down |
| `defeat_collapse` | 8 | 12 | `3` staggered small explosions → `vfx_mech_destroy` center blast → knees buckle & silhouette fades into smoke |

---

## 3. UI & Tactical Map Micro-Animations (Zero-Lag Tweens)

All UI motion uses Godot `Tween` (never per-frame `_process` math) snapped to integer pixels:
- **Tactical Cursor (`64×32` isometric diamond):** Crisp 4-corner Wawasan gold brackets pulsing `±1 px` at `2 Hz`, gliding between tiles in `0.06s` (`TRANS_QUAD`).
- **Turn Phase Banner (`PLAYER PHASE` / `ENEMY PHASE`):** Horizontal `48 px` translucent navy ribbon wipes left-to-right across screen center (`0.18s`), holds `0.55s` with crisp gold text, exits right (`0.18s`).
- **Skill Chain Cut-In Banner:** Slides from attacker's screen edge in `0.12s` showing the `96×32` `Determined` eye strip + `OVERCLOCK -> ARM BREAKER (CHAIN x2!)`, flashes white 1 frame on lock-in, exits cleanly before weapon fire.
- **Floating Damage & Status Popups:** Crisp `10 px` outlined pixel digits (`-42`, `BLOCKED`, `-4 AP`, `ARM BREAK!`, `EJECT!`) pop upward `16 px` with `TRANS_BACK` over `0.55s`.
- **Dialogue Typewriter:** `45 chars/sec` (press `A` once to instant-complete line, press `A` again to advance; subtle lip/comms flicker on portrait frame).
