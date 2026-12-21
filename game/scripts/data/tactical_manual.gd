class_name TacticalManual
extends RefCounted
## 5-Page 640x480 D-Pad-Native Tactical Field Manual for Misi Wawasan 2035.
## Shared by TitleScreen and BattleScene Pause Menu.

static func get_pages() -> Array[Dictionary]:
	return [
		{
			"title": "PAGE 1/5 - H700 HANDHELD CONTROLS",
			"body":
				"• [D-Pad / Arrows]: Move Cursor, Menus & Aim Targets\n" +
				"• [A / Z]: Confirm, Select Mech, Swap Deploy Tile\n" +
				"           (HOLD [A] for 2x Cutaways & Fast Enemy Phase!)\n" +
				"• [B / X]: Cancel Menu, Undo Move Before Attacking\n" +
				"• [X / C]: Full Unit Inspection (Coating, Skills, Ranks)\n" +
				"• [Y / V]: Toggle Enemy Threat Range / Lock Deploy\n" +
				"• [L1 / R1]: Cycle Ready Squad Mechs / Terminal Tabs\n" +
				"• [Start]: Tactical Pause, End Phase, Quick-Suspend\n" +
				"• [Select]: Swap Top-Right Minimap <-> RAM/FPS Monitor\n\n" +
				"TIP: Swap South/East face buttons anytime in Hub Options."
		},
		{
			"title": "PAGE 2/5 - KERIS FRAMES, AP & COUNTERS",
			"body":
				"• MODULAR PARTS: Body (HP=0 destroys mech), L/R Arms\n" +
				"  (broken arm disables its weapon), Legs (broken = 1-step).\n" +
				"• WEIGHT <= OUTPUT: Customize Weapons, Armor & 5 Backpacks\n" +
				"  in Mobile Hangar. Press [X] for Quick-Role Presets!\n" +
				"• BANK AP FOR COUNTERS (FM3 DISTANCE BANDS):\n" +
				"   Close (1-2 tiles): 3 AP  |  Mid (3-4): 2 AP  |  Long (5+): 1 AP\n" +
				"   EMP_JAM penalty adds +2 AP to all counter costs!\n" +
				"• RELAY PADS (Cyan Grid): Grant +2 AP on turn refresh\n" +
				"  (+3 AP during Even-Turn Resonance Surges!)."
		},
		{
			"title": "PAGE 3/5 - REACH, FLANKING & LINK FIRE",
			"body":
				"• WEAPON REACH HIGHLIGHTING: Highlighting a weapon in\n" +
				"  Action Menu paints Orange reach tiles + Gold targets!\n" +
				"• FACING & ELEVATION: Rotate Facing (0AP) to guard your\n" +
				"  rear! Side attacks get +10% Acc/Dmg, Rear gets +20%.\n" +
				"  High ground grants +15% Accuracy & Damage.\n" +
				"• SQUAD LINK FIRE SUPPORT: Attack an enemy inside range\n" +
				"  of another ready ally (>=3 AP) to preview LINK:+CALLSIGN\n" +
				"  and trigger an automatic -2 AP coordinated follow-up!\n" +
				"• WEAPON PROFICIENCY: Using a weapon builds Rank E -> S."
		},
		{
			"title": "PAGE 4/5 - EJECTION, HIJACK & SALVAGE",
			"body":
				"• FORCED EJECTION: Heavy hits or Shock Eject can eject an\n" +
				"  enemy pilot, leaving their intact frame unmanned!\n" +
				"• RE-BOARD THREAT: Stranded enemy pilots countdown 2 turns\n" +
				"  then RE-BOARD their mech if left alone!\n" +
				"• FIELD HIJACK (3AP): Remote-override an ejected enemy\n" +
				"  mech into a live Player ally for the rest of battle!\n" +
				"• FIELD CAPTURE (4AP): Secure the frame for bonus BND-C\n" +
				"  and salvage its weapons straight into Hangar inventory!\n" +
				"• SCAVENGE CORE (2AP): Strip core for +4 AP & +30 Body HP."
		},
		{
			"title": "PAGE 5/5 - WEATHER, HAZARDS & MEDALS",
			"body":
				"• TROPICAL RAIN: +20% EMP dmg, -15% Thermal, -10% Acc >4.\n" +
				"• TUTONG MIST: -20% Accuracy beyond 3 tiles.\n" +
				"• COASTAL GALE: -15% Missile / -10% Rail accuracy >3 tiles.\n" +
				"• BELAIT HYDROGEN PIPELINES: Blast (3AP) for a 3x3\n" +
				"  55-dmg Thermal explosion that shreds Obsidian Hex Shields!\n" +
				"• S-RANK READINESS: Clear in <=6 Turns & <140 Damage Taken.\n" +
				"• DIFFICULTY & RIBBONS: Try ACE (+25% Credits) or VETERAN\n" +
				"  (+50% Credits) & collect all 10 Wawasan Service Ribbons!"
		},
	]
