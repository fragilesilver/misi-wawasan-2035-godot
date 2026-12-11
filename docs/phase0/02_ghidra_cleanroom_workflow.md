# Phase 0.2 — Ghidra Static Analysis & Clean-Room Verification Workflow

**Purpose:** Define the exact reverse-engineering methodology for inspecting *Front Mission 3* (USA, `SLUS-01011`) in **Ghidra** whenever we want to verify authentic PS1-era tactical *feel* (hit/evasion curves, damage mitigation ratios, AP counter thresholds, Battle Skill trigger rolls, or AI priority heuristics), while maintaining **100% clean-room intellectual property separation** for **Misi Wawasan 2035**.

---

## 1. Strict Clean-Room Engineering Boundary

To guarantee **Misi Wawasan 2035** is a completely original commercial/indie work:
1. **No Raw Code Copying:** Never copy MIPS disassembly, Ghidra pseudocode, or recompiled C snippets from `SLUS_010.11` or `Front-Mission-3-PC/generated/` into our Godot project.
2. **No Asset or Table Extraction:** Never extract sprites, 3D models, TIM textures, VAB/SEQ audio, dialogue strings, or raw binary stat tables from a PlayStation disc.
3. **Behavioral Specification Only:** Any Ghidra inspection produces **abstract mathematical/behavioral notes** (e.g., *"counter AP scales in 3 distance bands: 1–2, 3–4, 5+ tiles; shield deflection multiplies incoming damage before armor subtraction; AI scores lowest-HP body parts higher when lethal"*), from which our Systems Designer authors original, freshly balanced formulas and `.tres` data tables for Misi Wawasan 2035.
4. **Local-Only Analysis Files:** Ghidra projects (`*.gpr`, `*.rep/`) and any user-supplied legally owned disc dumps (`fm3/`, `*.bin`, `*.cue`) are strictly `.gitignore`d and never committed.

---

## 2. Ghidra Project Setup for `SLUS-01011` (MIPS R3000A)

Data verified directly from `references/Front-Mission-3-PC/game.toml`, `docs/PHASE1.md`, and `seeds/jal_seeds.txt`.

### 2.1 Binary Memory Map
When loading a legally obtained `SLUS_010.11` PS-X EXE into Ghidra (either with the `ghidra_psx_ldr` extension or raw binary import):

| Parameter | Exact Value (`SLUS-01011`) | Notes |
|---|---|---|
| **Processor / Language** | `MIPS:LE:32:default` (or `PSX` via `ghidra_psx_ldr`) | PlayStation 1 R3000A little-endian + GTE COP2 |
| **PS-X Header Skip** | `0x00000800` bytes | Standard 2 KB PS-X EXE header (`t_size` at `+0x1C`) |
| **Code Load Address (`.text`)** | `0x80010000` | KSEG0 cached main RAM |
| **Code Size (`text_size`)** | `0x000D4800` (~850 KB) | Covers `0x80010000` – `0x800E47FF` |
| **Entry Point (`entry_pc`)** | `0x8001004C` | Initial execution start |
| **Stack Base (`stack_base`)** | `0x801FFFF0` | Top of 2 MB main RAM |
| **Scratchpad (D-Cache RAM)** | `0x1F800000` – `0x1F8003FF` | 1 KB fast scratchpad used heavily for hot battle/GTE structs |
| **Hardware I/O (MMIO)** | `0x1F801000` – `0x1F802FFF` | DMA, GPU (`0x1F801810`), SPU (`0x1F801C00`), Controller SIO |

### 2.2 Importing `Front-Mission-3-PC` Function Seeds
`references/Front-Mission-3-PC/seeds/jal_seeds.txt` already provides **3,839 verified function-start addresses** (`2,581` JAL targets + `3,566` post-return boundaries). Importing these into Ghidra eliminates hours of cold disassembly:

```python
# Clean-room Ghidra helper snippet (run inside Ghidra Script Manager on SLUS_010.11)
# Reads addresses from references/Front-Mission-3-PC/seeds/jal_seeds.txt
# and defines disassembly/function entry points without touching game assets.
from ghidra.program.model.address import AddressSet

space = currentProgram.getAddressFactory().getDefaultAddressSpace()
with open("seeds/jal_seeds.txt", "r") as f:
    for line in f:
        s = line.strip()
        if not s or s.startswith("#"):
            continue
        addr = space.getAddress(int(s, 16))
        if getFunctionAt(addr) is None:
            disassemble(addr)
            createFunction(addr, None)
```

---

## 3. Handling FM3's Dynamic Battle & AI Overlays

As documented in `references/Front-Mission-3-PC/psxrecomp-master/docs/overlay-recompilation-design.md`, **main-EXE analysis alone will NOT expose all combat formulas**, because Front Mission 3 streams mode-specific code overlays from disc into RAM (`~105` overlays total, e.g., `\YMV.BIN` loaded by name from the file table at `0x800D56ED`).

### Overlay Analysis Procedure
1. **Identify Overlay Regions:** Inspect the CD file-loader dispatcher in `SLUS_010.11` (around the file list near `0x800D56ED`) or inspect runtime captures (`overlay_captures.json` from a local `Front-Mission-3-PC` run) to determine the exact load address of the **Tactical Map Overlay** and **Combat Resolution Overlay**.
2. **Add Overlay Memory Block in Ghidra:** Use Ghidra's *Memory Map → Add Block (Overlay)* at the target KSEG0 address so cross-references (`XREF`) from main-EXE helper functions (RNG, math, controller input, sound triggers) resolve automatically into the battle overlay.
3. **Follow Evidence-Driven Discovery:** Follow the exact precision-first tier hierarchy from `overlay-recompilation-design.md`:
   - Tier 1: Known entry / dispatcher jump tables
   - Tier 2: Executed PCs observed in a debug session
   - Tier 3: Direct `JAL` callers
   - Tier 4: Resolved switch jump tables (never blind whole-byte sweeps over data pools)

---

## 4. Target Subsystems for Formula & Feel Verification

When verifying specific gameplay feel questions during Phase 1 or Phase 3 balancing, focus Ghidra inspection on five self-contained questions:

| Subsystem | How to Locate in Ghidra / Live RAM | Behavioral Question to Answer | How We Use It in Misi Wawasan 2035 |
|---|---|---|---|
| **1. RNG & Seed Sequence** | Find small LCG/shift-register utility called from combat & skill loops (look for constants like `0x41C64E6D` or table lookups) | Is combat RNG rolled per-shot, per-burst, or pre-rolled per engagement? | Design deterministic Godot `RandomNumberGenerator` streams so quick-save/reload behaves cleanly |
| **2. Hit / Evasion Curve** | Trace read of unit accuracy & leg evasion fields before combat hit-check branch | How steeply does leg evasion scale vs. weapon accuracy and distance/elevation? | Calibrate our hit-% curve so high-mobility Hover legs feel distinct without causing frustrating 5% miss loops |
| **3. Damage & Coating Mitigation** | Trace write-breakpoint on target part HP (`Body`/`L_Arm`/`R_Arm`/`Legs`) during cutaway | Order of operations: `WeaponPower × SkillMult → Armor/TypeResistance → ShieldDeflect → Clamp(min 1)`? | Author clean, readable damage preview math in `CombatCalculator.gd` that matches intuitive player expectations |
| **4. Battle Skill & Chain Rolls** | Trace loop iterating over equipped Computer skill slots (`0..N-1`) during attack init | Are chain triggers independent per slot, capped per exchange, or damped after each successive trigger? | Implement fair, exciting Skill Chains with deterministic slot priority and transparent UI odds |
| **5. Tactical AI Scoring** | Locate Enemy Phase unit-selection loop & candidate-tile evaluation function | How does AI weigh: kill-confirmation (low Body HP), counter-AP avoidance (attacking units with 0 AP), flanking, and terrain cover? | Build a modular utility-scoring AI (`TacticalAI.gd`) fast enough to execute in <10 ms on H700 Cortex-A53 |

---

## 5. Clean-Room Handoff into Godot 4 Resources

Every verified insight passes through a **two-step abstraction gate** before touching Phase 3 code:

```text
[Ghidra / Behavioral Study]
        │  (English math notes & curve targets ONLY — zero code/data copied)
        ▼
[docs/phase1/06_battle_system.md]  ──► Reviewed & approved by Lead Director
        │
        ▼
[Godot 4 Original Resources]
  ├── CombatConfig.tres    (AP costs, elevation bonuses, counter bands, chain caps)
  ├── DamageMatrix.tres    (Impact / Pierce / Thermal / EMP vs. Armor coatings)
  ├── MechPartData.tres    (Brunei-original frames: Keris, Perisai, Helang, etc.)
  └── TacticalAIProfile.tres (Aggressive / Flanker / Artillery / Disruptor weights)
```

> **Note for Current Environment:** Ghidra is not currently installed on this machine, and no PS1 binary is present in the workspace. Phase 0–2 proceed smoothly using clean-room behavioral design; if you later provide a local Ghidra installation and legally owned binary for fine-tuning feel in Phase 3, this workflow is ready to execute immediately.
