class_name CampaignDatabase
extends RefCounted
## Master Data Catalog for Misi Wawasan 2035 (Phase 4 Full Campaign):
## - Weapons, Leg Modules, Skills, Shop & Vault Parts
## - All 23 Dual-Route Main Missions (Act I M1-M4, Route A M5A-M11A, Route B M5B-M11B, Act III M12-M16)
## - 7 Side Operations (S1-S7) & 3 Combat Simulator Trials (SIM1-SIM3)
## - B-NET 2035 Mail, Public Feeds, Passcode Vaults, and Brunei Malay Glossary.


static func get_weapons() -> Dictionary:
	return {
		"itp35": WeaponData.make("itp35", "ITP-35 Rifle", WeaponData.Family.ASSAULT, WeaponData.DamageType.PIERCE, 22, 4, 80, 4, 1, 3, 18, "arm_rifle", "muzzle_smg", "bullet_impact", "sfx_wpn_rifle_shot"),
		"vkeris": WeaponData.make("vkeris", "Vibro-Keris", WeaponData.Family.MELEE, WeaponData.DamageType.IMPACT, 46, 1, 88, 3, 1, 1, 12, "arm_melee", "double_slash", "bullet_impact", "sfx_wpn_keris_slash", 0.25),
		"vkeris3": WeaponData.make("vkeris3", "Vibro-Keris Mk.III", WeaponData.Family.MELEE, WeaponData.DamageType.IMPACT, 64, 1, 92, 3, 1, 1, 14, "arm_melee", "double_slash", "bullet_impact", "sfx_wpn_keris_slash", 0.35),
		"sg12": WeaponData.make("sg12", "Ayer-SG12", WeaponData.Family.ASSAULT, WeaponData.DamageType.PIERCE, 18, 5, 84, 3, 1, 2, 16, "arm_shotgun", "muzzle_shotgun", "bullet_impact", "sfx_wpn_shotgun", 0.20),
		"shockk": WeaponData.make("shockk", "Shock Knuckle", WeaponData.Family.MELEE, WeaponData.DamageType.IMPACT, 42, 1, 86, 2, 1, 1, 10, "arm_melee", "double_slash", "bullet_impact", "sfx_wpn_keris_slash", 0.42),
		"helang_r35": WeaponData.make("helang_r35", "Helang-R35 Rail", WeaponData.Family.RAIL, WeaponData.DamageType.PIERCE, 74, 1, 86, 5, 2, 6, 26, "arm_railgun", "bullet_tracer", "bullet_impact", "sfx_wpn_rail_fire"),
		"rimba_rail": WeaponData.make("rimba_rail", "Rimba-Zero Rail", WeaponData.Family.RAIL, WeaponData.DamageType.PIERCE, 82, 1, 92, 5, 2, 6, 22, "arm_railgun", "bullet_tracer", "bullet_impact", "sfx_wpn_rail_fire", 0.15),
		"missile_pod": WeaponData.make("missile_pod", "Seria Missile Pod", WeaponData.Family.MISSILE, WeaponData.DamageType.THERMAL, 34, 3, 78, 6, 2, 6, 28, "arm_missile", "muzzle_shotgun", "small_explosion", "sfx_wpn_missile_launch"),
		"petir01": WeaponData.make("petir01", "Petir-01 EMP", WeaponData.Family.EMP, WeaponData.DamageType.EMP, 38, 1, 90, 4, 2, 4, 14, "arm_emp", "emp_blast", "emp_blast", "sfx_wpn_emp_pulse", 0.15, 4),
		"petir_ex": WeaponData.make("petir_ex", "Petir-EX Arc", WeaponData.Family.EMP, WeaponData.DamageType.EMP, 54, 1, 94, 4, 2, 5, 16, "arm_emp", "emp_blast", "emp_blast", "sfx_wpn_emp_pulse", 0.25, 6),
		"bayusmg": WeaponData.make("bayusmg", "Bayu-SMG", WeaponData.Family.ASSAULT, WeaponData.DamageType.PIERCE, 16, 4, 82, 3, 1, 2, 11, "arm_rifle", "muzzle_smg", "bullet_impact", "sfx_wpn_rifle_shot"),
		"perisai_ac": WeaponData.make("perisai_ac", "Perisai-IV TwinAC", WeaponData.Family.ASSAULT, WeaponData.DamageType.PIERCE, 28, 4, 82, 4, 1, 3, 22, "arm_rifle", "muzzle_smg", "bullet_impact", "sfx_wpn_rifle_shot"),
		"hpulse": WeaponData.make("hpulse", "Echo Pulse", WeaponData.Family.ASSAULT, WeaponData.DamageType.PIERCE, 18, 3, 76, 4, 1, 3, 14, "arm_rifle", "plasma_shot", "bullet_impact", "sfx_wpn_plasma_invader", 0.0, 2),
		"hlance": WeaponData.make("hlance", "Arc Lance", WeaponData.Family.MELEE, WeaponData.DamageType.IMPACT, 42, 1, 82, 3, 1, 1, 14, "arm_melee", "double_slash", "bullet_impact", "sfx_wpn_plasma_invader"),
		"hrail": WeaponData.make("hrail", "Harmonic Beam", WeaponData.Family.RAIL, WeaponData.DamageType.PIERCE, 62, 1, 82, 5, 2, 6, 22, "arm_railgun", "plasma_shot", "bullet_impact", "sfx_wpn_plasma_invader", 0.0, 3),
		"talon_rifle": WeaponData.make("talon_rifle", "Talon-M7 Burst", WeaponData.Family.ASSAULT, WeaponData.DamageType.PIERCE, 26, 4, 84, 4, 1, 4, 18, "arm_rifle", "muzzle_smg", "bullet_impact", "sfx_wpn_rifle_shot"),
	}


static func get_skills() -> Dictionary:
	return {
		"dtap": SkillData.make("dtap", "DOUBLE TAP", SkillData.Kind.DOUBLE_TAP, 0.25, 0.85, true, [WeaponData.Family.ASSAULT], "Fires 2x Assault burst at 85% dmg/hit."),
		"armb": SkillData.make("armb", "ARM BREAKER", SkillData.Kind.TARGET_ARM, 0.22, 1.25, true, [WeaponData.Family.MELEE, WeaponData.Family.ASSAULT, WeaponData.Family.RAIL], "Guaranteed hit to enemy weapon arm (+25% dmg)."),
		"legsw": SkillData.make("legsw", "LEG SWEEP", SkillData.Kind.TARGET_LEG, 0.22, 1.25, true, [WeaponData.Family.MELEE, WeaponData.Family.ASSAULT, WeaponData.Family.RAIL], "Guaranteed hit to enemy legs (+25% dmg)."),
		"corep": SkillData.make("corep", "CORE PIERCE", SkillData.Kind.TARGET_BODY, 0.18, 1.30, true, [WeaponData.Family.RAIL, WeaponData.Family.MELEE], "Guaranteed hit straight to Body core (+30% dmg)."),
		"over": SkillData.make("over", "OVERCLOCK", SkillData.Kind.OVERCLOCK, 0.20, 1.0, true, [], "Refunds +3 AP immediately after firing."),
		"seject": SkillData.make("seject", "SHOCK EJECT", SkillData.Kind.SHOCK_EJECT, 0.30, 1.15, true, [WeaponData.Family.MELEE, WeaponData.Family.ASSAULT], "+65% Forced Pilot Ejection on damaged foes."),
		"empsurge": SkillData.make("empsurge", "EMP SURGE", SkillData.Kind.EMP_SURGE, 0.28, 1.20, true, [WeaponData.Family.EMP], "Doubles EMP AP drain (+20% EMP damage)."),
		"ehold": SkillData.make("ehold", "EMERGENCY HOLD", SkillData.Kind.EMERGENCY_HOLD, 0.30, 1.0, false, [], "Survive a lethal Body blow with 1 HP (once/battle)."),
		"salvo": SkillData.make("salvo", "FIRST STRIKE", SkillData.Kind.FIRST_STRIKE, 0.24, 1.25, true, [], "+20% Hit & +25% dmg when initiating with 4+ AP left."),
		"brace": SkillData.make("brace", "AEGIS BRACE", SkillData.Kind.AEGIS_BRACE, 0.26, 1.0, false, [], "Defensive: reduces incoming attack damage by 35%."),
		"guard": SkillData.make("guard", "SHIELD BASH", SkillData.Kind.SHIELD_BRACE, 0.30, 1.0, false, [], "Defensive: guaranteed Buckler Shield block (+25% mit)."),
		"revenge": SkillData.make("revenge", "COUNTER SURGE", SkillData.Kind.COUNTER_SURGE, 0.32, 1.0, false, [], "Defensive: refunds +2 AP when executing a counter."),
		"shatter": SkillData.make("shatter", "HEX BREAKER", SkillData.Kind.HEX_BREAKER, 0.26, 1.15, true, [], "Deals 2.2x damage to Obsidian Hex Shields with any weapon."),
		"snipe": SkillData.make("snipe", "EAGLE EYE", SkillData.Kind.EAGLE_EYE, 0.24, 1.15, true, [WeaponData.Family.RAIL, WeaponData.Family.MISSILE], "Guaranteed hit ignoring mist/gale/cover (+15% dmg)."),
		"rush": SkillData.make("rush", "KERIS FLURRY", SkillData.Kind.KERIS_FLURRY, 0.25, 0.78, true, [WeaponData.Family.MELEE], "Strikes twice with Melee (+20% Pilot Eject chance)."),
		"siphon": SkillData.make("siphon", "AP SIPHON", SkillData.Kind.AP_SIPHON, 0.22, 1.05, true, [], "Steals 2 AP from target on hit and restores +2 AP."),
	}


static func get_backpacks() -> Dictionary:
	return {
		"bp_standard": {"id": "bp_standard", "name": "ITP Standard Pack", "sprite_key": "backpack_std", "weight": 8, "output_bonus": 10, "ap_bonus": 0, "repair": 1, "salvage_range": 1, "emp_resist": false, "desc": "+10 Output, 1 Repair Pack, Rng 1 Salvage"},
		"bp_reactor": {"id": "bp_reactor", "name": "Pelantar-HV Reactor", "sprite_key": "backpack_reactor", "weight": 10, "output_bonus": 25, "ap_bonus": 0, "repair": 1, "salvage_range": 1, "emp_resist": false, "desc": "+25 Output for heavy Rail/Missile builds, 1 Repair"},
		"bp_repair": {"id": "bp_repair", "name": "Tamoi Nanite Med-Pack", "sprite_key": "backpack_repair", "weight": 8, "output_bonus": 8, "ap_bonus": 0, "repair": 3, "salvage_range": 1, "emp_resist": false, "desc": "3x Repair Packs (+40% part heal + cures EMP Jam)"},
		"bp_salvage": {"id": "bp_salvage", "name": "Bengkel Salvage Claw", "sprite_key": "backpack_salvage", "weight": 9, "output_bonus": 10, "ap_bonus": 0, "repair": 1, "salvage_range": 2, "emp_resist": false, "desc": "Extended Range 2 Field Capture & Core Scavenge"},
		"bp_turbo": {"id": "bp_turbo", "name": "Bayu Turbo Overdrive", "sprite_key": "backpack_turbo", "weight": 14, "output_bonus": 12, "ap_bonus": 2, "repair": 0, "salvage_range": 1, "emp_resist": true, "desc": "+2 Max AP & EMP Jam Immunity (0 Repair Packs)"},
	}


static func get_shop_catalog() -> Array[Dictionary]:
	return [
		{"id": "vkeris", "kind": "WEAPON", "name": "Vibro-Keris Blade", "price": 450, "desc": "Melee Impact 46x1, High Eject"},
		{"id": "sg12", "kind": "WEAPON", "name": "Ayer-SG12 Scattergun", "price": 500, "desc": "CQC Pierce 18x5, 3 AP"},
		{"id": "helang_r35", "kind": "WEAPON", "name": "Helang-R35 Railgun", "price": 850, "desc": "Long-Range Pierce 74x1, Rng 2-6"},
		{"id": "missile_pod", "kind": "WEAPON", "name": "Seria Missile Pod", "price": 900, "desc": "Indirect Thermal 34x3, Rng 2-6"},
		{"id": "petir01", "kind": "WEAPON", "name": "Petir-01 EMP Emitter", "price": 650, "desc": "EMP 38x1, 2x vs Hex Shield, -4 AP"},
		{"id": "perisai_ac", "kind": "WEAPON", "name": "Perisai-IV TwinAC", "price": 950, "desc": "Heavy Assault 28x4, 4 AP"},
		{"id": "bp_reactor", "kind": "BACKPACK", "name": "Pelantar-HV Pack (+25 Out)", "price": 700, "desc": "Heavy Belait Capacitor Pack (+25 Output, 1 Repair)"},
		{"id": "bp_turbo", "kind": "BACKPACK", "name": "Bayu Turbo Pack (+2AP/EMP)", "price": 950, "desc": "+2 Max AP & EMP Jam Immunity (0 Repair)"},
		{"id": "legs_hover", "kind": "LEGS", "name": "Perahu-H4 Hover Legs", "price": 600, "desc": "Glides Water/Mud 1AP, +22 Evade"},
		{"id": "legs_heavy", "kind": "LEGS", "name": "Besi-IX Heavy Strider", "price": 750, "desc": "+40 Leg HP, +4 Armor, Heavy Output"},
		{"id": "legs_biped", "kind": "LEGS", "name": "Keris-Std Biped Legs", "price": 400, "desc": "Balanced 1AP Deck, +14 Evade"},
		{"id": "upg_output", "kind": "UPGRADE", "name": "ITP Reactor Tune (+15 Out)", "price": 700, "desc": "Raises Pilot Mech Output by +15"},
		{"id": "upg_ap", "kind": "UPGRADE", "name": "Core AP Overclock (+2 MaxAP)", "price": 1100, "desc": "Raises Pilot Max AP by +2 (cap 24)"},
		{"id": "upg_hull", "kind": "UPGRADE", "name": "Composite Hull (+20HP +2Arm)", "price": 800, "desc": "Raises Pilot Body HP +20 & Armor +2"},
		{"id": "upg_limbs", "kind": "UPGRADE", "name": "Servo Reinforce (+15 Arm/Leg)", "price": 650, "desc": "Raises Pilot Arm & Leg HP by +15"},
	]


static func get_map_template(district: String, variant: int = 0) -> Array[String]:
	# Legend: W=Water, S=Stilt, B=Bridge, R=Rooftop, P=Relay(+2AP), C=Pillar,
	#         M=Mangrove, D=SteelDeck, H=HydrogenPipeline(Destructible 3x3 blast!), K=Canopy, G=BioDome
	match district:
		"BRUNEI_MUARA":
			if variant == 0:
				# Bandar Core & Golden Dome Plaza
				return [
					"BBBBBBBBBBBB",
					"BRRBBPPBBRRB",
					"BSSBCCCCBSSB",
					"BSBBBBBBBBBB",
					"BBBCBBBBBCBB",
					"BPPBBSSBBPPB",
					"BPPBBSSBBPPB",
					"BBBCBBBBBCBB",
					"BSBBBBBBBBBB",
					"BSSBCCCCBSSB",
					"BRRBBPPBBRRB",
					"BBBBBBBBBBBB",
				]
			elif variant == 2:
				# SOAS Bridge Cyber-Causeway
				return [
					"WWWBBBBBBWWW",
					"WWWBBCBBBWWW",
					"WWWBBPPBBWWW",
					"WWWBBRRBBWWW",
					"WWWBBBBBBWWW",
					"WWWBBCBBBWWW",
					"WWWBBBBBBWWW",
					"WWWBBRRBBWWW",
					"WWWBBPPBBWWW",
					"WWWBBCBBBWWW",
					"WWWBBBBBBWWW",
					"WWWBBBBBBWWW",
				]
			else:
				# Cyber-Kampong Ayer
				return [
					"WWWWSSBBSSWW",
					"WWWRSSSSSRWW",
					"WWSSSWWSSSWW",
					"WSSCWPPWCSSW",
					"WSBWWWWWWBSW",
					"WSSWWSSWWSSW",
					"WSSWSCBSWSSW",
					"WSBWWWWWWBSW",
					"WSSCWPPWCSSW",
					"WWSSSWWSSSWW",
					"WWWRSSSSSRWW",
					"WWWWSSBBSSWW",
				]
		"TUTONG":
			if variant == 0:
				# Bukit Ambog Solar Terraces
				return [
					"RRRRRPPPRRRR",
					"RRBBBRRBBBRR",
					"MMBSSSSSSBMM",
					"MMBSMCCMSBMM",
					"MMBBMMMMBBMM",
					"MMMMPPPPMMMM",
					"MMBSMMMMSBMM",
					"MMBSSCCSSBMM",
					"MMBBMMMMBBMM",
					"SSSMMMMMMSSS",
					"SSBBSSSSBBSS",
					"SSSSSSSSSSSS",
				]
			else:
				# Tasek Merimbun Mist Basin & Mangrove Relay
				return [
					"WWWWMMBBMMWW",
					"WWMMMSSSMMMW",
					"WMMWWSSWWMMW",
					"WMMSWPPWSMMW",
					"WMBWWWWWWBMW",
					"WMMWWSSWWMMW",
					"WMMWSCCWSMMW",
					"WMBWWWWWWBMW",
					"WMMSWPPWSMMW",
					"WMMWWSSWWMMW",
					"WWMMMSSSMMMW",
					"WWWWMMBBMMWW",
				]
		"BELAIT":
			# Seria Energy Corridor & Champion-IX Offshore Rig (Destructible 'H' Hydrogen Pipelines!)
			return [
				"WWDDDDDDDDWW",
				"WDDDHPPDHDDW",
				"WDDBDDDDDBDW",
				"WDDHDDDDHDDW",
				"WWDDDDDDDDWW",
				"WWDDHBBHDDWW",
				"WWDDPDDPDDWW",
				"WWDDDDDDDDWW",
				"WDDHDDDDHDDW",
				"WDDBDDDDDBDW",
				"WDDDHPPDHDDW",
				"WWDDDDDDDDWW",
			]
		"TEMBURONG":
			if variant == 0:
				# Ulu Temburong Canopy Skybridges
				return [
					"MMKKKKKKKMMM",
					"MMKMMKKMMKMM",
					"MMKKKPPKKKMM",
					"MMKMMMMMMKMM",
					"MMKKKKKKKMMM",
					"MMMMKPPKMMMM",
					"MMKKKKKKKMMM",
					"MMKMMMMMMKMM",
					"MMKKKPPKKKMM",
					"MMKMMKKMMKMM",
					"MMKKKKKKKMMM",
					"MMMMMMMMMMMM",
				]
			else:
				# Rainforest Bio-Dome Sector 4
				return [
					"MMGGGGGGGGMM",
					"MGGGPGGPGGGM",
					"MGGKGGGGKGGM",
					"MGGGCGGCGGGM",
					"MGGGGPPGGGGM",
					"MGGKGGGGKGGM",
					"MGGKGGGGKGGM",
					"MGGGGPPGGGGM",
					"MGGGCGGCGGGM",
					"MGGKGGGGKGGM",
					"MGGGPGGPGGGM",
					"MMGGGGGGGGMM",
				]
	return get_map_template("BRUNEI_MUARA", 1)


static func get_mission(mission_id: String) -> Dictionary:
	var all := get_all_missions()
	if all.has(mission_id):
		return all[mission_id]
	return all["M2"]


static func get_all_missions() -> Dictionary:
	var m: Dictionary = {}
	# ACT I (Shared M1-M4)
	m["M1"] = _m("M1", "M1: Bandar Showcase", "BRUNEI_MUARA", 0, "CLEAR", "bgm_kampong_ayer", "M2", 600,
		[{"s": "COL. RASHID", "p": "portrait_rashid", "t": "Wawasan 2035 Civic Showcase interrupted! Unidentified obsidian frames just dropped straight onto Golden Dome Plaza!"},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Enggang-1 online! They're mirroring our B-NET telemetry—civilian walkways are right below us!"},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Pelanduk-2 locked in. Let's box them in between the pillars and keep the plaza clean!"},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "Helang-3 holding flank. Remember your Counter-AP banking—don't burn all 12 AP in the open!"}],
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "Hostiles down—but national relays are jamming across the river! Smoke is rising over Kampong Ayer!"},
		 {"s": "COL. RASHID", "p": "portrait_rashid", "t": "All units redeploy across the Brunei River immediately. Protect the stilt walkways!"}],
		[_e("echo", Vector2i(4, 2)), _e("echo", Vector2i(7, 2))], "")

	m["M2"] = _m("M2", "M2: Stilts Under Fire", "BRUNEI_MUARA", 1, "RAIN", "bgm_kampong_ayer", "M3", 750,
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "Cyber-Kampong Ayer is under fire! Hold the hydrology relays and protect the stilt walkways!"},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "My Perahu-H4 glides straight across the river channels. Shock-Eject them so we can Field Capture their chassis!"}],
		[{"s": "SGT. NURA", "p": "portrait_nura", "t": "Kampong Ayer is safe! Next stop: SOAS Bridge—Dr. Mei-Ling's convoy is pinned down!"}],
		[_e("echo", Vector2i(8, 4)), _e("lancer", Vector2i(3, 5)), _e("monolith", Vector2i(6, 3))], "nura")

	m["M3"] = _m("M3", "M3: Crossing the SOAS Span", "BRUNEI_MUARA", 2, "GALE", "bgm_map_soas", "M4", 850,
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Helang-3 arriving from the western pylon! Coastal Gale is heavy—protect Dr. Mei-Ling's CONVOY-01 while my Railgun clears the Striders!"}],
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Thank you, Squadron Enggang. The signal behind Gelombang Senyap isn't ordinary jamming—let's get back to Bandar Command."}],
		[_e("strider", Vector2i(4, 2)), _e("strider", Vector2i(7, 2)), _e("lancer", Vector2i(5, 5))], "surya")
	m["M3"]["escort_convoy"] = true

	m["M4"] = _m("M4", "M4: The Fractured Relay", "BRUNEI_MUARA", 0, "RAIN", "bgm_boss_conductor", "ROUTE_SPLIT", 1000,
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "An elite Conductor frame is breaching Bandar Perimeter! Its Hex Shield is absorbing ballistic rounds!"},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Monsoon downpour is rolling in—Mei-Ling, doesn't rain boost your Petir-01 EMP?"},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Affirmative! +20% EMP conductivity AND double damage into Hex Shields! Crack its shell and finish it!"},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Copy that! You pop the purple bubble, Hadi and I bring the Vibro-Keris!"}],
		[{"s": "COL. RASHID", "p": "portrait_rashid", "t": "Conductor neutralized—but emergency beacons just lit up from BOTH Belait's Fusion Spine and Temburong's Canopy Array!"},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "If we go to Temburong, we can decode the Quiet Tide at its source before the rainforest array collapses."},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "And if Belait's offshore grid falls, the whole sultanate goes dark. It's your call, Lt. Hadi—which theater does Enggang lead?"}],
		[_e("conductor", Vector2i(6, 2)), _e("lancer", Vector2i(3, 4)), _e("echo", Vector2i(8, 4))], "meiling")
	m["M4"]["triggers_split"] = true
	m["M4"]["boss_bark"] = "CONDUCTOR: '...SIGNAL DEGRADED... RECALIBRATING HARMONIC DEFENSE!'"

	# ACT II — ROUTE A: PERISAI DAULAT (M5A - M11A)
	m["M5A"] = _m("M5A", "M5A: High Ground of Tutong", "TUTONG", 0, "CLEAR", "bgm_map_tutong", "M6A", 900,
		[{"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Harimau-5 holding Bukit Ambog Solar Terraces! Seize the upper Relay Pads for +2 AP and push these ghosts back!"}],
		[{"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Well fought, Lt. Hadi. Royal Coastal Defense is with Squadron Enggang—onward to Belait!"}],
		[_e("strider", Vector2i(5, 1)), _e("lancer", Vector2i(3, 3)), _e("echo", Vector2i(8, 3))], "iskandar")

	m["M6A"] = _m("M6A", "M6A: Roots of Iron", "TUTONG", 1, "MIST", "bgm_map_tutong", "M7A", 950,
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Dense peat mist over the Tutong mangroves. Watch long-range accuracy and flush them out up close!"}],
		[{"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Buoy logs show Meridian Dynamics cut the coastal alarm grid deliberately... what are they hiding in Kuala Belait?"}],
		[_e("echo", Vector2i(3, 3)), _e("echo", Vector2i(8, 3)), _e("monolith", Vector2i(6, 2))], "")

	m["M7A"] = _m("M7A", "M7A: Salvage Rights (KB Shipyard)", "BELAIT", 0, "CLEAR", "bgm_rival_meridian", "M8A", 1100,
		[{"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Stand down, Bruneian defense! Meridian Dynamics claims salvage priority over this carrier core—and we'll cut through BOTH your squad and these Signal Ghosts!"},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Meridian contractors firing live rounds inside Kuala Belait Shipyard?! You're violating Brunei sovereignty!"},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Hey—look at the radar! Meridian and the Hantu Isyarat are targeting EACH OTHER too! Let's play the 3-way clash smart!"},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Watch the Hydrogen Pipelines and try to Field Capture a Talon frame if Vance's troopers eject!"}],
		[{"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Impressive tactics, Enggang-1. You fight like veterans, not showcase guards. We'll meet again before this grid settles."},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Meridian is falling back toward Seria Energy Corridor. Reload and pursue!"}],
		[_e("meridian_ace", Vector2i(4, 2)), _e("meridian", Vector2i(8, 3)), _e("lancer", Vector2i(6, 5))], "")
	m["M7A"]["three_way"] = true
	m["M7A"]["boss_bark"] = "VANCE: 'Hmph—Bruneian pilots have teeth! Talon Squadron, switch to live-fire protocol!'"

	m["M8A"] = _m("M8A", "M8A: Seria Burn", "BELAIT", 0, "CLEAR", "bgm_belait_industrial", "M9A", 1150,
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "My hometown—Seria Energy Corridor! Shoot the glowing Hydrogen Pipelines when hostiles cluster near them for a 3x3 thermal blast!"}],
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Substation is intact. Seria still stands!"}],
		[_e("monolith", Vector2i(4, 3)), _e("monolith", Vector2i(7, 3)), _e("strider", Vector2i(6, 1))], "")

	m["M9A"] = _m("M9A", "M9A: Corporate Friction", "BELAIT", 0, "GALE", "bgm_rival_meridian", "M10A", 1200,
		[{"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Meridian Security Directive 9 is active. Surrender your frames or face Talon Squadron!"}],
		[{"s": "SGT. NURA", "p": "portrait_nura", "t": "Grabbed a Meridian packet drop! Check B-NET—there's a passcode clue linking to Champion-IX!"}],
		[_e("meridian_ace", Vector2i(6, 2)), _e("meridian", Vector2i(3, 4)), _e("meridian", Vector2i(8, 4))], "")
	m["M9A"]["boss_bark"] = "VANCE: 'Armor breached?! Fine—Valkyrie-0 going full output!'"

	m["M10A"] = _m("M10A", "M10A: Storm Over Champion", "BELAIT", 0, "GALE", "bgm_map_soas", "M11A", 1250,
		[{"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Breaching Champion-IX Offshore Rig! Meridian's illegal subsea siphon is right below this derrick!"}],
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "Outer deck clear! Massive resonance spike surging up the central bore-shaft!"}],
		[_e("meridian", Vector2i(3, 2)), _e("monolith", Vector2i(6, 2)), _e("strider", Vector2i(8, 3))], "")

	m["M11A"] = _m("M11A", "M11A: The Subsea Siphon", "BELAIT", 0, "RAIN", "bgm_boss_conductor", "M12", 1500,
		[{"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Marcus Cole lied about the Sentinel's scale! A Conductor just erupted straight from Champion-IX's bore-shaft!"},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Meridian drilled into an ancient subsea resonance core and tried to siphon it! Now all of Belait pays the price!"},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "Save the lectures until after we shut this bore-shaft down! Use the pipelines and rain-boosted EMP!"},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Enggang Squadron—contain the Conductor and recover the subsea telemetry shard!"}],
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "Got the telemetry shard! The subsea conduit runs straight back to Muara Port and Bandar Seri Begawan!"},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "All units board the fast carrier—we're reuniting with the capital defense!"}],
		[_e("conductor", Vector2i(6, 2)), _e("meridian_ace", Vector2i(3, 4)), _e("monolith", Vector2i(8, 4))], "")
	m["M11A"]["boss_bark"] = "CONDUCTOR: '...SIPHON FRACTURED... DIVERTING SUBSEA SURGE TO MUARA!'"

	# ACT II — ROUTE B: GEMA RIMBA (M5B - M11B)
	m["M5B"] = _m("M5B", "M5B: Bangar Lifeline", "TEMBURONG", 0, "RAIN", "bgm_temburong_canopy", "M6B", 900,
		[{"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Rimba-6 on overwatch! Welcome to Temburong, Squadron Enggang. Let's keep Bangar's river wharf standing!"}],
		[{"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "The rainforest always warns you when something's off. I'll guide you up to the Ulu Canopy Array."}],
		[_e("echo", Vector2i(3, 2)), _e("echo", Vector2i(8, 2)), _e("lancer", Vector2i(5, 4))], "zaki")

	m["M6B"] = _m("M6B", "M6B: Walk Above the Clouds", "TEMBURONG", 0, "RAIN", "bgm_temburong_canopy", "M7B", 950,
		[{"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Ulu Temburong Canopy Skybridges! Hold the high walkways and let the monsoon supercharge Mei-Ling's EMP!"}],
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Dish rebooted! The harmonic signature isn't alien attack code—it's echoing from Tasek Merimbun!"}],
		[_e("lancer", Vector2i(4, 2)), _e("strider", Vector2i(7, 1)), _e("echo", Vector2i(6, 4))], "")

	m["M7B"] = _m("M7B", "M7B: Blackwater Ghosts", "TUTONG", 1, "MIST", "bgm_map_tutong", "M8B", 1100,
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Tasek Merimbun Mist Basin... Look! The Hantu Isyarat aren't harming civilian buoys—they're searching for a stolen frequency!"}],
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "They mirrored our B-NET radio chatter because they're trying to communicate... and someone jammed the reply!"}],
		[_e("echo", Vector2i(3, 3)), _e("lancer", Vector2i(8, 3)), _e("monolith", Vector2i(6, 2))], "")

	m["M8B"] = _m("M8B", "M8B: Broken Echo", "TEMBURONG", 0, "CLEAR", "bgm_rival_meridian", "M9B", 1150,
		[{"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Caught red-handed! Meridian Dynamics black-ops planting signal scramblers on our ridge relay!"}],
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Recovered Acoustic Ghost 04 logs—Meridian tapped an ancient planetary Sentinel beneath Belait's seabed!"}],
		[_e("meridian", Vector2i(4, 2)), _e("meridian", Vector2i(7, 2)), _e("meridian_ace", Vector2i(6, 4))], "")

	m["M9B"] = _m("M9B", "M9B: Monsoon Ambush", "TEMBURONG", 0, "RAIN", "bgm_temburong_canopy", "M10B", 1200,
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Hold the canopy tower while I compile the peaceful Wawasan harmonic handshake!"}],
		[{"s": "SGT. NURA", "p": "portrait_nura", "t": "Translation finished! Now we head straight into Bio-Dome Sector 4!"}],
		[_e("lancer", Vector2i(3, 2)), _e("strider", Vector2i(8, 2)), _e("monolith", Vector2i(5, 3))], "")

	m["M10B"] = _m("M10B", "M10B: Glass & Vine", "TEMBURONG", 1, "MIST", "bgm_temburong_canopy", "M11B", 1250,
		[{"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Bio-Dome Sector 4's resonance spire is surging every even turn—stand on Relay Pads during Resonance Surge for +3 AP!"}],
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "The sub-floor chamber is open. The Conductor waiting inside is listening."}],
		[_e("monolith", Vector2i(4, 2)), _e("monolith", Vector2i(7, 2)), _e("strider", Vector2i(6, 4))], "")
	m["M10B"]["resonance_surge"] = true

	m["M11B"] = _m("M11B", "M11B: Heart of the Choir", "TEMBURONG", 1, "RAIN", "bgm_boss_conductor", "M12", 1500,
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Broadcasting the Brunei Harmonic Handshake! Conductor Gamma is listening—it isn't mindless!"},
		 {"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "The entire Bio-Dome is humming on even turns—ride the Resonance Surge on the Relay Pads for +3 AP!"},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "So we have to prove Brunei is a true guardian of the forest and water... by out-dueling its champion?"},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Then let's show Conductor Gamma the heart of Wawasan 2035!"}],
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "It recognized our harmonic key! The static is clearing—the Sentinel was never trying to invade Brunei!"},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Wait—alert from Col. Rashid! Marcus Cole just triggered a hostile override at Muara Port! All units, race back to Brunei-Muara!"}],
		[_e("conductor", Vector2i(6, 2)), _e("strider", Vector2i(3, 3)), _e("lancer", Vector2i(8, 3))], "")
	m["M11B"]["resonance_surge"] = true
	m["M11B"]["boss_bark"] = "CONDUCTOR GAMMA: '...HARMONIC SIGNATURE RECOGNIZED... TESTING STEWARDSHIP RESOLVE!'"

	# ACT III — WAWASAN ASCENDANT (Reconvergence M12 - M16)
	m["M12"] = _m("M12", "M12: Return to Muara Port", "BRUNEI_MUARA", 1, "CLEAR", "bgm_kampong_ayer", "M13", 1300,
		[{"s": "COL. RASHID", "p": "portrait_rashid", "t": "Squadron Enggang reunited! Marcus Cole hijacked the Sentinel grid—clear Muara Container Port and reopen our lifeline!"}],
		[{"s": "SGT. NURA", "p": "portrait_nura", "t": "Port secured—look toward Bandar! They're converging on Golden Dome Relay!"}],
		[_e("meridian", Vector2i(3, 3)), _e("monolith", Vector2i(6, 2)), _e("strider", Vector2i(8, 3))], "")

	m["M13"] = _m("M13", "M13: Siege of Golden Dome Relay", "BRUNEI_MUARA", 0, "RAIN", "bgm_boss_conductor", "M14", 1400,
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "Right back where this began—Golden Dome Plaza! Kampong Ayer volunteers routed emergency power to the Relay Pads. Hold the capital!"}],
		[{"s": "COL. RASHID", "p": "portrait_rashid", "t": "Bandar stands unbroken! Launch the assault on Champion-IX's Subsea Tether and finish this!"}],
		[_e("conductor", Vector2i(6, 2)), _e("meridian_ace", Vector2i(3, 3)), _e("monolith", Vector2i(8, 3))], "")
	m["M13"]["boss_bark"] = "CONDUCTOR: '...CAPITAL RELAY HOLDING... MAXIMUM HARMONIC OUTPUT!'"

	m["M14"] = _m("M14", "M14: Subsea Conduit Breach", "BELAIT", 0, "GALE", "bgm_map_soas", "M15", 1500,
		[{"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Cole lost control of Suara Pertama. Show me Squadron Enggang has the resolve to finish what Meridian started!"}],
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "The Tether Core elevator is unlocked. One last push into the heart of the Quiet Tide!"}],
		[_e("meridian_ace", Vector2i(5, 2)), _e("monolith", Vector2i(3, 4)), _e("strider", Vector2i(8, 4))], "")
	m["M14"]["boss_bark"] = "VANCE: 'Not bad, Enggang-1! Break through me and go stop Cole!'"

	m["M15"] = _m("M15", "M15: The Quiet Tide (Part 1)", "BELAIT", 0, "RAIN", "bgm_finale_apex", "M16", 1600,
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Inside the Subsea Tether Core! Ride the even-turn Resonance Surges on the Relay Pads and break the Conductor vanguard!"}],
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Conduit shields are down! Dawn is breaking above Bandar—to the summit!"}],
		[_e("conductor", Vector2i(4, 2)), _e("conductor", Vector2i(7, 2)), _e("monolith", Vector2i(6, 4))], "")
	m["M15"]["resonance_surge"] = true
	m["M15"]["boss_bark"] = "CONDUCTORS: '...TETHER CORE CRITICAL... AWAKENING SUARA PERTAMA!'"

	m["M16"] = _m("M16", "M16: Dawn of 2035 (Finale)", "BRUNEI_MUARA", 0, "CLEAR", "bgm_finale_apex", "FINALE_CHOICE", 2500,
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "Sunrise over Bandar Seri Begawan and Kampong Ayer... Prime Conductor Suara Pertama is dead ahead."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "From river stilts to offshore rigs to the Temburong canopy—every mission brought Squadron Enggang right here."},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "Reactors green, railguns charged. Let's bring Brunei's future home in one piece!"},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Shatter the corrupted Apex shell so we can reach the calm Sentinel Core inside—Enggang Squadron, final engagement!"}],
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "The corrupted Apex shell is down! The calm Sentinel Core is pulsing softly across Bandar's golden domes..."},
		 {"s": "COL. RASHID", "p": "portrait_rashid", "t": "Brunei Darussalam is listening, Lt. Hadi. Make the final call for Wawasan 2035."}],
		[_e("prime_conductor", Vector2i(6, 2)), _e("monolith", Vector2i(3, 4)), _e("strider", Vector2i(8, 4))], "")
	m["M16"]["triggers_finale"] = true
	m["M16"]["boss_bark"] = "SUARA PERTAMA: '...CORRUPTION PURGING... SHOW ME THE WILL OF WAWASAN 2035!'"

	# 7 OPTIONAL SIDE OPERATIONS (S1 - S7)
	m["S1"] = _m("S1", "Side Op S1: Boatyard of Tamoi", "BRUNEI_MUARA", 1, "CLEAR", "bgm_kampong_ayer", "", 700,
		[{"s": "SGT. NURA", "p": "portrait_nura", "t": "Echo-Drones are hovering right over Pak Cik Latif's Tamoi boatyard! Nobody touches my uncle's perahu workshop!"}],
		[{"s": "SGT. NURA", "p": "portrait_nura", "t": "Boatyard saved! Pak Cik left us extra credits and salvage parts!"}],
		[_e("echo", Vector2i(4, 3)), _e("echo", Vector2i(7, 3)), _e("lancer", Vector2i(6, 5))], "")

	m["S2"] = _m("S2", "Side Op S2: Tamu Dawn Supply Run", "BRUNEI_MUARA", 0, "CLEAR", "bgm_kampong_ayer", "", 750,
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "Protect CONVOY-01's morning medicine & food delivery past Tamu Kianggeh. Keep it above 75% HP for an Escort Bonus!"}],
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Zero civilian damage. Best teh tarik in Bandar earned!"}],
		[_e("lancer", Vector2i(4, 2)), _e("echo", Vector2i(8, 3))], "")
	m["S2"]["escort_convoy"] = true

	m["S3"] = _m("S3", "Side Op S3: Lanterns on Tasek Merimbun", "TUTONG", 1, "MIST", "bgm_map_tutong", "", 900,
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Hydrology students are sheltered in the Tasek Merimbun pavilion. Clear the hostiles without wrecking the heritage lake!"}],
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Every student accounted for!"}],
		[_e("echo", Vector2i(3, 3)), _e("strider", Vector2i(8, 2))], "")

	m["S4"] = _m("S4", "Side Op S4: Mangrove Signal Relay", "TUTONG", 1, "CLEAR", "bgm_map_tutong", "", 900,
		[{"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Fishing boats are straying near Tutong's jammed mangrove buoys. Clear the sector!"}],
		[{"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Coastal warnings restored."}],
		[_e("lancer", Vector2i(4, 3)), _e("monolith", Vector2i(7, 3))], "")

	m["S5"] = _m("S5", "Side Op S5: Monument of Seria", "BELAIT", 0, "CLEAR", "bgm_rival_meridian", "", 1050,
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Meridian drones near Seria's Billionth Barrel Monument! Protect Belait's heritage!"}],
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Monument intact—Meridian sent packing."}],
		[_e("meridian", Vector2i(4, 3)), _e("meridian", Vector2i(7, 3)), _e("monolith", Vector2i(6, 1))], "")

	m["S6"] = _m("S6", "Side Op S6: Canopy Fireflies", "TEMBURONG", 0, "RAIN", "bgm_temburong_canopy", "", 1100,
		[{"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Night rain in Ulu Temburong—neutralize the corrupted scouts while the fireflies guide our sensors!"}],
		[{"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "The canopy is quiet again. Good work."}],
		[_e("echo", Vector2i(4, 2)), _e("strider", Vector2i(7, 2)), _e("lancer", Vector2i(5, 4))], "")

	m["S7"] = _m("S7", "Side Op S7: Ghost of Test-Range 01", "BRUNEI_MUARA", 0, "CLEAR", "bgm_boss_conductor", "", 1800,
		[{"s": "COL. RASHID", "p": "portrait_rashid", "t": "You cracked ACE235! Face my retired Perisai-Alpha prototype in a full-rules exhibition match—no holding back!"}],
		[{"s": "COL. RASHID", "p": "portrait_rashid", "t": "Ha! Brunei's future is in the finest hands I could ever ask for."}],
		[_e("meridian_ace", Vector2i(5, 2)), _e("monolith", Vector2i(3, 3)), _e("strider", Vector2i(8, 3))], "")
	m["S7"]["boss_bark"] = "COL. RASHID: 'Haha! Half armor gone already? Now let me show you old-school Perisai footwork!'"

	# 12 B-NET COMBAT SIMULATOR TRIALS (SIM1 - SIM12, Phase 1.5 Complete Roster)
	m["SIM1"] = _m("SIM1", "SIM-01: Urban Skirmish (VR)", "BRUNEI_MUARA", 0, "CLEAR", "bgm_kampong_ayer", "", 400,
		[{"s": "B-NET SIM", "p": "portrait_hadi", "t": "VR Trial 01: Bandar Plaza fundamentals—practice AP banking & flanking!"}],
		[{"s": "B-NET SIM", "p": "portrait_hadi", "t": "Trial 01 cleared! Mod Credits awarded."}],
		[_e("echo", Vector2i(4, 3)), _e("lancer", Vector2i(7, 3))], "")
	m["SIM2"] = _m("SIM2", "SIM-02: Offshore Pipeline Drill (VR)", "BELAIT", 0, "GALE", "bgm_belait_industrial", "", 650,
		[{"s": "B-NET SIM", "p": "portrait_surya", "t": "VR Trial 02: Destructible Hydrogen Pipeline & Hex Shield shatter drill!"}],
		[{"s": "B-NET SIM", "p": "portrait_surya", "t": "Trial 02 cleared!"}],
		[_e("monolith", Vector2i(4, 3)), _e("monolith", Vector2i(7, 3))], "")
	m["SIM3"] = _m("SIM3", "SIM-03: Apex Conductor Trial (VR)", "TEMBURONG", 1, "RAIN", "bgm_boss_conductor", "", 1000,
		[{"s": "B-NET SIM", "p": "portrait_meiling", "t": "VR Trial 03: Elite Conductor stress test in Bio-Dome Sector 4!"}],
		[{"s": "B-NET SIM", "p": "portrait_meiling", "t": "Trial 03 cleared!"}],
		[_e("conductor", Vector2i(6, 2)), _e("strider", Vector2i(3, 4)), _e("lancer", Vector2i(8, 4))], "")
	m["SIM4"] = _m("SIM4", "SIM-04: Kampong Ayer Hover Run (VR)", "BRUNEI_MUARA", 1, "RAIN", "bgm_kampong_ayer", "", 700,
		[{"s": "B-NET SIM", "p": "portrait_nura", "t": "VR Trial 04: River channel mobility & Shock-Eject Field Capture drill!"}],
		[{"s": "B-NET SIM", "p": "portrait_nura", "t": "Trial 04 cleared!"}],
		[_e("echo", Vector2i(3, 3)), _e("echo", Vector2i(8, 3)), _e("lancer", Vector2i(5, 5))], "")
	m["SIM5"] = _m("SIM5", "SIM-05: SOAS Span Convoy Guard (VR)", "BRUNEI_MUARA", 2, "GALE", "bgm_map_soas", "", 850,
		[{"s": "B-NET SIM", "p": "portrait_surya", "t": "VR Trial 05: Escort CONVOY-01 across SOAS Bridge under Gale sniper fire!"}],
		[{"s": "B-NET SIM", "p": "portrait_surya", "t": "Trial 05 cleared!"}],
		[_e("strider", Vector2i(4, 2)), _e("strider", Vector2i(7, 2)), _e("echo", Vector2i(5, 4))], "")
	m["SIM5"]["escort_convoy"] = true
	m["SIM6"] = _m("SIM6", "SIM-06: Tutong Mist Ambush (VR)", "TUTONG", 1, "MIST", "bgm_map_tutong", "", 900,
		[{"s": "B-NET SIM", "p": "portrait_zaki", "t": "VR Trial 06: Zero-visibility Tasek Merimbun CQC & Eagle Eye drill!"}],
		[{"s": "B-NET SIM", "p": "portrait_zaki", "t": "Trial 06 cleared!"}],
		[_e("lancer", Vector2i(3, 3)), _e("lancer", Vector2i(8, 3)), _e("monolith", Vector2i(6, 2))], "")
	m["SIM7"] = _m("SIM7", "SIM-07: Meridian Talon Duel (VR)", "BELAIT", 0, "CLEAR", "bgm_rival_meridian", "", 1100,
		[{"s": "B-NET SIM", "p": "portrait_iskandar", "t": "VR Trial 07: Simulated clash vs Meridian Dynamics Talon Squadron!"}],
		[{"s": "B-NET SIM", "p": "portrait_iskandar", "t": "Trial 07 cleared!"}],
		[_e("meridian_ace", Vector2i(6, 2)), _e("meridian", Vector2i(3, 4)), _e("meridian", Vector2i(8, 4))], "")
	m["SIM8"] = _m("SIM8", "SIM-08: Three-Way Chaos Sim (VR)", "BELAIT", 0, "CLEAR", "bgm_rival_meridian", "", 1200,
		[{"s": "B-NET SIM", "p": "portrait_hadi", "t": "VR Trial 08: Three-Way Faction simulation—Enggang vs Meridian vs Hantu!"}],
		[{"s": "B-NET SIM", "p": "portrait_hadi", "t": "Trial 08 cleared!"}],
		[_e("meridian_ace", Vector2i(3, 2)), _e("meridian", Vector2i(8, 2)), _e("monolith", Vector2i(6, 4)), _e("lancer", Vector2i(4, 5))], "")
	m["SIM8"]["three_way"] = true
	m["SIM9"] = _m("SIM9", "SIM-09: Canopy High-Ground (VR)", "TEMBURONG", 0, "RAIN", "bgm_temburong_canopy", "", 1250,
		[{"s": "B-NET SIM", "p": "portrait_zaki", "t": "VR Trial 09: Ulu Temburong elevated skybridges under tropical rain!"}],
		[{"s": "B-NET SIM", "p": "portrait_zaki", "t": "Trial 09 cleared!"}],
		[_e("strider", Vector2i(3, 1)), _e("strider", Vector2i(8, 1)), _e("monolith", Vector2i(6, 3))], "")
	m["SIM10"] = _m("SIM10", "SIM-10: Resonance Surge Lab (VR)", "TEMBURONG", 1, "MIST", "bgm_temburong_canopy", "", 1350,
		[{"s": "B-NET SIM", "p": "portrait_meiling", "t": "VR Trial 10: Master even-turn +3 AP Resonance Surges against heavy armor!"}],
		[{"s": "B-NET SIM", "p": "portrait_meiling", "t": "Trial 10 cleared!"}],
		[_e("monolith", Vector2i(4, 2)), _e("monolith", Vector2i(7, 2)), _e("conductor", Vector2i(6, 4))], "")
	m["SIM10"]["resonance_surge"] = true
	m["SIM11"] = _m("SIM11", "SIM-11: Sovereign Bastion (VR)", "BRUNEI_MUARA", 0, "GALE", "bgm_boss_conductor", "", 1600,
		[{"s": "B-NET SIM", "p": "portrait_rashid", "t": "VR Trial 11: Veteran gauntlet—Vance Holo + Conductor Escort!"}],
		[{"s": "B-NET SIM", "p": "portrait_rashid", "t": "Trial 11 cleared!"}],
		[_e("conductor", Vector2i(4, 2)), _e("meridian_ace", Vector2i(7, 2)), _e("strider", Vector2i(3, 4)), _e("monolith", Vector2i(8, 4))], "")
	m["SIM12"] = _m("SIM12", "SIM-12: Apex Wawasan Gauntlet (VR)", "BRUNEI_MUARA", 0, "RAIN", "bgm_finale_apex", "", 2400,
		[{"s": "B-NET SIM", "p": "portrait_hadi", "t": "VR Trial 12 (ULTIMATE): Prime Conductor + Twin Conductors under Resonance Surge!"}],
		[{"s": "B-NET SIM", "p": "portrait_hadi", "t": "ULTIMATE TRIAL CLEARED! Squadron Enggang is unmatched!"}],
		[_e("prime_conductor", Vector2i(6, 1)), _e("conductor", Vector2i(3, 3)), _e("conductor", Vector2i(8, 3))], "")
	m["SIM12"]["resonance_surge"] = true

	return m


static func _m(id: String, title: String, district: String, variant: int, weather: String, bgm: String, next_id: String, reward: int, intro: Array, outro: Array, enemies: Array, unlock_pilot: String) -> Dictionary:
	return {
		"id": id, "title": title, "district": district, "variant": variant,
		"weather": weather, "bgm": bgm, "next_id": next_id, "reward": reward,
		"intro": intro, "outro": outro, "enemies": enemies, "unlock_pilot": unlock_pilot,
		"triggers_split": false, "triggers_finale": false,
		"escort_convoy": false, "three_way": false, "resonance_surge": false, "boss_bark": "",
	}


static func _e(arch: String, pos: Vector2i) -> Dictionary:
	return {"arch": arch, "pos": pos}


static func get_bnet_mail() -> Array[Dictionary]:
	return [
		{"id": "mail_latif", "unlock_after": "", "from": "Pak Cik Latif (Bengkel Ayer)", "subj": "RE: Prototype Blade Specs",
		 "body": "Hadi! Tell Nura I left the old ITP prototype Vibro-Keris Mk.III locked inside Arkib Perisai.\n\nPasscode is our first frame's name with a zero at the end:  KERIS0\n\nStay safe and bring back intact salvage!"},
		{"id": "mail_tamoi", "unlock_after": "M1", "from": "Dayang Amalina (Kg. Tamoi)", "subj": "Boat Race Hover Blueprint",
		 "body": "Kak Nura! Our Tamoi river-taxi crew uploaded the Gasing-H7 Hover specs to Arkib Perisai so Enggang can use them.\n\nCode: TAMOI4  (remember our 4th annual regatta win!)"},
		{"id": "mail_seria", "unlock_after": "M3", "from": "Foreman Hj. Bakar (Seria)", "subj": "Champion-IX Cargo Manifest",
		 "body": "Surya, Meridian's deep-drill cargo logs are weird. I backed up the heavy Pelantar-HV Reactor blueprint on Arkib Perisai.\n\nVault code: RIG09X. Don't let Meridian walk over Belait."},
		{"id": "mail_ghost", "unlock_after": "M4", "from": "Dr. Mei-Ling Tan (Temburong)", "subj": "Acoustic Ghost 04 Backup",
		 "body": "Lt. Hadi, I unlocked my 2031 Temburong resonance lab folder in case comms fail. Inside is the Petir-EX Arc Cannon schematic.\n\nPasscode: GEMA04"},
		{"id": "mail_rashid", "unlock_after": "M8A|M8B", "from": "Col. Rashid (Joint Command)", "subj": "Classified: Test-Range 01",
		 "body": "If Squadron Enggang reaches Act III and wants a true veteran sparring challenge, enter ACE235 in Arkib Perisai. Let's see what you've learned."},
		{"id": "mail_choir", "unlock_after": "M11A|M11B", "from": "UNKNOWN // B-NET ECHO", "subj": "0100-WAWASAN-HARMONIC",
		 "body": "...SIGNAL MIRROR DETECTED... STEWARDSHIP KEY: WAWAS5 ... MERIDIAN BLACK-BOX: VALK77 ..."},
	]


static func get_unlocked_bnet_mail(completed: Array[String], ng_plus: int = 0, show_all: bool = false) -> Array[Dictionary]:
	var all := get_bnet_mail()
	if show_all or ng_plus > 0:
		return all
	var out: Array[Dictionary] = []
	for item in all:
		if _is_bnet_unlocked(String(item.get("unlock_after", "")), completed):
			out.append(item)
	return out


static func get_bnet_feeds() -> Array[Dictionary]:
	return [
		{"id": "feed_1", "unlock_after": "", "source": "SUARA BRUNEI // BANDAR", "title": "Citizens Rally Behind Squadron Enggang!",
		 "body": "Following the Golden Dome & Kampong Ayer engagements, neighborhood coordinators praised the Keris Frame pilots for keeping zero collateral damage on stilt walkways. Free teh tarik awaits the squad at Tamu Kianggeh!"},
		{"id": "feed_2", "unlock_after": "", "source": "METEO BRUNEI 2035", "title": "Equatorial Weather Advisory (BNT UTC+8)",
		 "body": "Heavy Tropical Downpour over Temburong & Brunei-Muara (+20% EMP conductivity, -15% Thermal output). Dense Mist over Tasek Merimbun. Coastal Gales along SOAS Bridge & Champion-IX Offshore."},
		{"id": "feed_3", "unlock_after": "M3", "source": "BELAIT ENERGY WATCH", "title": "Hydrogen Conduit Safety Notice",
		 "body": "Pressurized cyan Hydrogen Pipelines along the Seria Corridor and Champion-IX are volatile under live fire—rupture triggers an immediate 3x3 thermal blast radius!"},
		{"id": "feed_4", "unlock_after": "M1", "source": "BENGKEL AYER FORUM", "title": "Tip: Forced Ejection & Intact Salvage",
		 "body": "Pilot tip from Kg. Tamoi: Breaking enemy arms/legs with Melee or Shotguns triggers Shock Ejection. Move adjacent and use Field Capture (4 AP) to claim enemy weapons & massive Salvage bonuses!"},
	]


static func get_unlocked_bnet_feeds(completed: Array[String], ng_plus: int = 0, show_all: bool = false) -> Array[Dictionary]:
	var all := get_bnet_feeds()
	if show_all or ng_plus > 0:
		return all
	var out: Array[Dictionary] = []
	for item in all:
		if _is_bnet_unlocked(String(item.get("unlock_after", "")), completed):
			out.append(item)
	return out


static func _is_bnet_unlocked(req: String, completed: Array[String]) -> bool:
	if req.is_empty():
		return true
	for opt in req.split("|"):
		if opt in completed:
			return true
	return false


static func get_bnet_vaults() -> Array[Dictionary]:
	return [
		{"code": "KERIS0", "name": "ITP Prototype Lab 00", "reward_type": "WEAPON", "reward_id": "vkeris3", "desc": "Unlocks Vibro-Keris Mk.III (64 Impact Melee)!"},
		{"code": "TAMOI4", "name": "Bengkel Ayer Hydro-Spec", "reward_type": "CREDITS", "reward_id": "900", "desc": "Unlocks Tamoi Salvage Grant (+900 BND-C) & Hover Tuning!"},
		{"code": "RIG09X", "name": "Seria Deep-Drill Manifest", "reward_type": "OUTPUT", "reward_id": "20", "desc": "Unlocks Pelantar-HV Reactor (+20 Output to all Squad Mechs)!"},
		{"code": "GEMA04", "name": "Acoustic Ghost 04 File", "reward_type": "WEAPON", "reward_id": "petir_ex", "desc": "Unlocks Petir-EX Arc Cannon (54 EMP, -6 AP Drain)!"},
		{"code": "VALK77", "name": "Meridian Black-Box (Vance)", "reward_type": "FLAG", "reward_id": "vance_truce", "desc": "Decrypts Meridian's illegal siphon logs + +800 BND-C!"},
		{"code": "WAWAS5", "name": "Choir Harmonic Key", "reward_type": "FLAG", "reward_id": "choir_handshake", "desc": "Unlocks Enhanced Harmonic Wawasan True Ending + +2 Max AP to Squad!"},
		{"code": "ACE235", "name": "Proving Ground 01 Pass", "reward_type": "SIDEOP", "reward_id": "S7", "desc": "Unlocks Secret Ace Duel Side Op S7 vs Col. Rashid!"},
	]


static func get_glossary() -> Array[Dictionary]:
	return [
		{"term": "Wawasan (2035)", "def": "Brunei Darussalam's national vision—eco-sovereign clean energy, heritage preservation & smart infrastructure."},
		{"term": "Keris Frame (URT)", "def": "Brunei's standardized 4-part modular tactical mech (Body / L-Arm / R-Arm / Legs + Backpack + Core)."},
		{"term": "Kampong Ayer", "def": "Brunei's historic Water Village—upgraded by 2035 with composite stilts, tidal turbines & solar shingles."},
		{"term": "Gelombang Senyap", "def": "'The Quiet Tide'—the anomalous 2035 signal blackout that heralded the arrival of the Hantu Isyarat."},
		{"term": "Hantu Isyarat", "def": "'Signal Ghosts'—mysterious obsidian-and-violet modular frames mirroring Brunei's own B-NET telemetry."},
		{"term": "Pemandu (Conductor)", "def": "Elite Sentinel command frames speaking in warped radio echoes."},
		{"term": "Enggang / Pelanduk / Helang", "def": "Hornbill (Hadi), Mousedeer (Nura), Eagle (Surya)—Bornean wildlife callsigns of Squadron Enggang."},
		{"term": "Counter-AP (3 / 2 / 1)", "def": "Counter-attacking costs remaining AP by distance: 3 AP (1-2 tiles), 2 AP (3-4), 1 AP (5+). Bank AP wisely!"},
	]
