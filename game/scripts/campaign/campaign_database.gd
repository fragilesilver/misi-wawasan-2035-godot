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
		# v5.0 Endgame Crucible Legendary Relic Weapons!
		"keris_emas": WeaponData.make("keris_emas", "Keris Emas Sovereign", WeaponData.Family.MELEE, WeaponData.DamageType.IMPACT, 76, 1, 96, 3, 1, 1, 13, "arm_melee", "double_slash", "bullet_impact", "sfx_wpn_keris_slash", 0.45),
		"pelantar_nova": WeaponData.make("pelantar_nova", "Pelantar Nova Rail", WeaponData.Family.RAIL, WeaponData.DamageType.PIERCE, 96, 1, 94, 5, 2, 7, 24, "arm_railgun", "bullet_tracer", "bullet_impact", "sfx_wpn_rail_fire", 0.20),
		"temburong_storm": WeaponData.make("temburong_storm", "Temburong Storm Pod", WeaponData.Family.MISSILE, WeaponData.DamageType.THERMAL, 42, 4, 86, 6, 2, 6, 26, "arm_missile", "muzzle_shotgun", "small_explosion", "sfx_wpn_missile_launch"),
		"gema_zero": WeaponData.make("gema_zero", "Gema-Zero Disruptor", WeaponData.Family.EMP, WeaponData.DamageType.EMP, 66, 1, 96, 4, 2, 5, 15, "arm_emp", "emp_blast", "emp_blast", "sfx_wpn_emp_pulse", 0.25, 7),
	}


static func get_relic_weapon_ids() -> Array[String]:
	return ["gema_zero", "temburong_storm", "pelantar_nova", "keris_emas"]


static func get_arena_waves(mode_id: String) -> Array[Dictionary]:
	if mode_id == "BOSS_RUSH":
		return [
			{
				"title": "STAGE 1/4: VESPERA VANCE (MERIDIAN ACE)",
				"bgm": "bgm_rival_meridian",
				"relic": "gema_zero",
				"enemies": [_e("meridian_ace", Vector2i(6, 2)), _e("meridian", Vector2i(3, 4))],
				"dialogue": [
					{"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Stage 1 of Cabaran Jaguh! Let's see if Squadron Enggang can survive full-power Valkyrie-0!"},
				],
			},
			{
				"title": "STAGE 2/4: PEMANDU CONDUCTOR",
				"bgm": "bgm_boss_conductor",
				"relic": "temburong_storm",
				"enemies": [_e("conductor", Vector2i(6, 2)), _e("strider", Vector2i(8, 3))],
				"dialogue": [
					{"s": "PEMANDU", "p": "portrait_hantu", "t": "...STAGE TWO ENGAGED... YOUR HARMONIC SIGNATURE WILL BE MEASURED..."},
				],
			},
			{
				"title": "STAGE 3/4: COL. RASHID PROTOTYPE",
				"bgm": "bgm_boss_conductor",
				"relic": "pelantar_nova",
				"enemies": [_e("meridian_ace", Vector2i(5, 2)), _e("monolith", Vector2i(8, 3))],
				"dialogue": [
					{"s": "COL. RASHID", "p": "portrait_rashid", "t": "Impressive pace, Enggang! Step up against my Perisai-Alpha command frame. No mercy!"},
				],
			},
			{
				"title": "FINAL STAGE 4/4: SUARA PERTAMA APEX",
				"bgm": "bgm_finale_apex",
				"relic": "keris_emas",
				"enemies": [_e("prime_conductor", Vector2i(6, 2)), _e("monolith", Vector2i(3, 3))],
				"dialogue": [
					{"s": "SUARA PERTAMA", "p": "portrait_hantu", "t": "...FINAL CRUCIBLE... SHOW THE ARCHIVE THE TRUE STRENGTH OF BRUNEI 2035!"},
				],
			},
		]
	# Default: OPERASI BENTENG - 10-Wave Escalating Survival Arena!
	return [
		{
			"title": "WAVE 01/10: COASTAL RECON",
			"bgm": "bgm_kampong_ayer",
			"relic": "",
			"enemies": [_e("echo", Vector2i(3, 2)), _e("echo", Vector2i(8, 2)), _e("lancer", Vector2i(6, 4))],
			"dialogue": [],
		},
		{
			"title": "WAVE 02/10: STILT VANGUARD",
			"bgm": "",
			"relic": "",
			"enemies": [_e("lancer", Vector2i(4, 2)), _e("lancer", Vector2i(8, 2)), _e("strider", Vector2i(6, 1))],
			"dialogue": [
				{"s": "SGT. NURA", "p": "portrait_nura", "t": "Wave 2 dropping in across the stilts! +35% field nanite patch applied. Stay sharp!"},
			],
		},
		{
			"title": "WAVE 03/10: MONOLITH BREACH [RELIC MILESTONE]",
			"bgm": "",
			"relic": "gema_zero",
			"enemies": [_e("monolith", Vector2i(6, 2)), _e("echo", Vector2i(3, 3)), _e("echo", Vector2i(8, 3))],
			"dialogue": [
				{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Hex-shielded Monolith inbound! Clear Wave 3 to unlock the Gema-Zero Disruptor relic!"},
			],
		},
		{
			"title": "WAVE 04/10: MERIDIAN RAIDERS",
			"bgm": "bgm_rival_meridian",
			"relic": "",
			"enemies": [_e("meridian", Vector2i(3, 2)), _e("meridian", Vector2i(8, 2)), _e("lancer", Vector2i(6, 3))],
			"dialogue": [
				{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Meridian Talon interceptors entering the crucible! Watch their burst fire!"},
			],
		},
		{
			"title": "WAVE 05/10: VALKYRIE ACE [RELIC MILESTONE]",
			"bgm": "bgm_rival_meridian",
			"relic": "temburong_storm",
			"enemies": [_e("meridian_ace", Vector2i(6, 2)), _e("monolith", Vector2i(3, 3)), _e("strider", Vector2i(8, 2))],
			"dialogue": [
				{"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Halfway through Operasi Benteng? Not on my watch. Valkyrie-0 engaging!"},
			],
		},
		{
			"title": "WAVE 06/10: IRON PHALANX",
			"bgm": "bgm_belait_industrial",
			"relic": "",
			"enemies": [_e("monolith", Vector2i(4, 2)), _e("monolith", Vector2i(8, 2)), _e("strider", Vector2i(6, 1))],
			"dialogue": [
				{"s": "LT. HADI", "p": "portrait_hadi", "t": "Twin Hex-Shield Monoliths! Focus EMP or shatter their barriers one by one!"},
			],
		},
		{
			"title": "WAVE 07/10: CONDUCTOR ECHO [RELIC MILESTONE]",
			"bgm": "bgm_boss_conductor",
			"relic": "pelantar_nova",
			"enemies": [_e("conductor", Vector2i(6, 2)), _e("lancer", Vector2i(3, 3)), _e("strider", Vector2i(8, 2))],
			"dialogue": [
				{"s": "PEMANDU", "p": "portrait_hantu", "t": "...WAVE SEVEN... RESONANCE THRESHOLD EXCEEDED..."},
			],
		},
		{
			"title": "WAVE 08/10: JOINT ASSAULT",
			"bgm": "bgm_boss_conductor",
			"relic": "",
			"enemies": [_e("conductor", Vector2i(4, 2)), _e("meridian_ace", Vector2i(8, 2)), _e("echo", Vector2i(6, 4))],
			"dialogue": [
				{"s": "LT. HADI", "p": "portrait_hadi", "t": "Conductor AND Meridian Ace together! Bank your AP and hold the high ground!"},
			],
		},
		{
			"title": "WAVE 09/10: AEGIS FORTRESS",
			"bgm": "bgm_boss_conductor",
			"relic": "",
			"enemies": [_e("monolith", Vector2i(3, 2)), _e("monolith", Vector2i(8, 2)), _e("conductor", Vector2i(6, 1))],
			"dialogue": [
				{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Wave 9, almost at the summit! Give 'em everything Pelantar's got!"},
			],
		},
		{
			"title": "FINAL WAVE 10/10: SOVEREIGN APEX [RELIC MILESTONE]",
			"bgm": "bgm_finale_apex",
			"relic": "keris_emas",
			"enemies": [_e("prime_conductor", Vector2i(6, 1)), _e("monolith", Vector2i(3, 3)), _e("meridian_ace", Vector2i(8, 3))],
			"dialogue": [
				{"s": "SUARA PERTAMA", "p": "portrait_hantu", "t": "...FINAL WAVE... CLAIM THE KERIS EMAS SOVEREIGN IF YOU CAN STAND AGAINST THE TIDE!"},
			],
		},
	]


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


static func get_chassis_catalog() -> Dictionary:
	return {
		"body_keris": {"id": "body_keris", "name": "Keris-01 Mk.II", "faction": "ITP BRUNEI", "body_hp": 145, "armor": 12, "output": 100, "weight": 42, "hex_shield": 0, "desc": "Balanced Brunei ITP Vanguard hull."},
		"body_perahu": {"id": "body_perahu", "name": "Perahu-H4 Hull", "faction": "KG. TAMOI", "body_hp": 125, "armor": 10, "output": 95, "weight": 36, "hex_shield": 0, "desc": "Featherweight coastal hull (-6 Wt for Lightweight AP bonus)."},
		"body_besi": {"id": "body_besi", "name": "Besi-IX Bastion", "faction": "SERIA YARDS", "body_hp": 165, "armor": 15, "output": 120, "weight": 46, "hex_shield": 0, "desc": "Heavy Belait artillery hull (+120 Output, high armor)."},
		"body_kupu": {"id": "body_kupu", "name": "Kupu-EW Survey", "faction": "TEMBURONG LAB", "body_hp": 118, "armor": 9, "output": 95, "weight": 37, "hex_shield": 0, "desc": "Light EW recon hull tuned for EMP & support packs."},
		"body_perisai": {"id": "body_perisai", "name": "Perisai-IV Royal", "faction": "ROYAL GUARD", "body_hp": 175, "armor": 16, "output": 125, "weight": 48, "hex_shield": 0, "desc": "Heavy Royal Coastal commander frame (175 HP, 16 Armor)."},
		"body_rimba": {"id": "body_rimba", "name": "Rimba-S2 Canopy", "faction": "RANGERS", "body_hp": 132, "armor": 11, "output": 105, "weight": 38, "hex_shield": 0, "desc": "Agile rainforest sniper hull with strong output-to-weight."},
		"body_meridian": {"id": "body_meridian", "name": "Talon-M5 Meridian", "faction": "MERIDIAN PMC", "body_hp": 154, "armor": 13, "output": 116, "weight": 40, "hex_shield": 0, "desc": "Salvaged corporate interceptor hull (116 Output at 40 Wt!)."},
		"body_hantu": {"id": "body_hantu", "name": "Gema-1 Echo Core", "faction": "HANTU SALVAGE", "body_hp": 140, "armor": 11, "output": 108, "weight": 39, "hex_shield": 35, "desc": "Salvaged Signal Ghost chassis w/ 35 HP Integrated Hex Shield!"},
		"body_strider": {"id": "body_strider", "name": "Jangkung-3 Strider", "faction": "HANTU SALVAGE", "body_hp": 136, "armor": 11, "output": 118, "weight": 38, "hex_shield": 30, "desc": "Long-range Sentinel sniper hull + 30 HP Integrated Hex Shield!"},
		"body_monolith": {"id": "body_monolith", "name": "Benteng-4 Monolith", "faction": "HANTU SALVAGE", "body_hp": 190, "armor": 17, "output": 134, "weight": 52, "hex_shield": 65, "desc": "Salvaged fortress hull (190 HP, 17 Armor, 65 HP Hex Shield!)."},
		"body_prime": {"id": "body_prime", "name": "Suara Pertama Apex", "faction": "APEX ARCHIVE", "body_hp": 215, "armor": 18, "output": 144, "weight": 50, "hex_shield": 90, "desc": "Sovereign Apex chassis (215 HP, 144 Out, 90 HP Hex Shield!)."},
	}


static func get_coating_catalog() -> Dictionary:
	return {
		"COMPOSITE": {"id": "COMPOSITE", "name": "Composite Std", "desc": "Balanced armor (IMP 1.0 | PRC 1.0 | THM 1.0 | EMP 1.0)"},
		"STEEL": {"id": "STEEL", "name": "Belait Steel", "desc": "-25% Thermal dmg (Missiles/Pipes), +25% EMP taken"},
		"CERAMIC": {"id": "CERAMIC", "name": "Meridian Ceramic", "desc": "-25% Pierce dmg (Rifles/Railguns), +25% Melee taken"},
		"OBSIDIAN_HEX": {"id": "OBSIDIAN_HEX", "name": "Obsidian Hex", "desc": "-30% Pierce & Thermal w/ Hex Shield, +50% EMP taken"},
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
		{"id": "body_perisai", "kind": "CHASSIS", "name": "[BODY] Perisai-IV Royal", "price": 1050, "desc": "175 HP, 16 Arm, 125 Out - Royal Heavy Vanguard Hull"},
		{"id": "body_rimba", "kind": "CHASSIS", "name": "[BODY] Rimba-S2 Canopy", "price": 850, "desc": "132 HP, 11 Arm, 105 Out, 38 Wt - Agile Ranger Hull"},
		{"id": "body_meridian", "kind": "CHASSIS", "name": "[BODY] Talon-M5 Meridian", "price": 1200, "desc": "154 HP, 13 Arm, 116 Out, 40 Wt - Salvaged PMC Hull"},
		{"id": "body_hantu", "kind": "CHASSIS", "name": "[BODY] Gema-1 Echo Core", "price": 1350, "desc": "140 HP, 108 Out + 35 HP Integrated Hex Shield!"},
		{"id": "body_monolith", "kind": "CHASSIS", "name": "[BODY] Benteng-4 Monolith", "price": 1750, "desc": "190 HP, 17 Arm, 134 Out + 65 HP Hex Shield Fortress!"},
		{"id": "body_prime", "kind": "CHASSIS", "name": "[BODY] Suara Pertama Apex", "price": 2400, "desc": "215 HP, 18 Arm, 144 Out + 90 HP Apex Hex Shield!"},
		{"id": "CERAMIC", "kind": "COATING", "name": "[COAT] Meridian Ceramic", "price": 650, "desc": "-25% Pierce dmg (Rifles/Railguns), +25% Melee"},
		{"id": "OBSIDIAN_HEX", "kind": "COATING", "name": "[COAT] Obsidian Hex Weave", "price": 950, "desc": "-30% Pierce & Thermal w/ Hex Shield, +50% EMP"},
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
			elif variant == 3:
				# Yayasan & Istana Waterfront Plaza (v6.0)
				return [
					"WWBBBBBBBBWW",
					"WBRRPPPPPRBW",
					"WBBCBBBBBCBW",
					"WBBBBSSBBBBW",
					"WWBRRBBBRRWW",
					"WSSBBCCBBSSW",
					"WSSBBCCBBSSW",
					"WWBRRBBBRRWW",
					"WBBBBSSBBBBW",
					"WBBCBBBBBCBW",
					"WBRRPPPPPRBW",
					"WWBBBBBBBBWW",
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
			elif variant == 2:
				# Pantai Seri Kenangan Sandspit (Twin-Water Spit, v6.0)
				return [
					"WWWWBBBBWWWW",
					"WWWBSSPPBWWW",
					"WWBBSCBBBBWW",
					"WWBSSSSSSMWW",
					"WWBBMMMBBMWW",
					"WWBSWPPWSMWW",
					"WWBSMMMMSBWW",
					"WWBBSSSSBBWW",
					"WWWBSCBSBWWW",
					"WWWBPPSSBWWW",
					"WWWBBBBBBWWW",
					"WWWWBBBBWWWW",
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
			if variant == 1:
				# Seria Billionth Barrel Seafront & KB Port (v6.0)
				return [
					"WWWBBBBBBWWW",
					"WWBDHPPDHBWW",
					"WBBDBCCBDBBW",
					"WDDDBBBBDDDW",
					"WDHDPDDPDHDW",
					"WBBBBSSBBBBW",
					"WBBBBSSBBBBW",
					"WDHDPDDPDHDW",
					"WDDDBBBBDDDW",
					"WBBDBCCBDBBW",
					"WWBDHPPDHBWW",
					"WWWBBBBBBWWW",
				]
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
			elif variant == 2:
				# Bangar Waterfront & Batang Duri River Gorge (v6.0)
				return [
					"MMSSWWWWWSSM",
					"MMSKPPWWKSSM",
					"MMSSKKKKSSMM",
					"MMMWWKKWWMMM",
					"MMKKKCCKKKMM",
					"MWWKPPKKPWWM",
					"MWWKPPKKPWWM",
					"MMKKKCCKKKMM",
					"MMMWWKKWWMMM",
					"MMSSKKKKSSMM",
					"MMSKPPWWKSSM",
					"MMSSWWWWWSSM",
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
		[{"s": "COL. RASHID", "p": "portrait_rashid", "t": "All units, red alert! Unidentified obsidian frames just dropped out of low cloud straight onto Golden Dome Plaza!"},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Enggang-1 reactor online. Wait, Colonel, look at their IFF signatures. They are echoing our own B-NET civic telemetry!"},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Pelanduk-2 locked in and hover jets hot. Half of Bandar came out for the Wawasan 2035 parade, and these tin cans pick today?"},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "Save the jokes for teh tarik, Nura. Civilian walkways sit right beneath this deck. Keep your fire tight and clean."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Copy that, bang. Remember our drill: bank spare AP after firing so we can counter-attack if they rush us."},
		 {"s": "COL. RASHID", "p": "portrait_rashid", "t": "Clear Golden Dome Plaza immediately, Squadron Enggang. Show them Brunei's Keris Frames are more than parade hardware!"}],
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "Both hostiles down! No damage to the mosque lagoon or the plaza promenade."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Hold on, my comms just spiked with static. Look across the Brunei River! Black smoke is rising over Kampong Ayer!"},
		 {"s": "COL. RASHID", "p": "portrait_rashid", "t": "National relays are jamming sector by sector. Redeploy over the water village at once!"}],
		[_e("echo", Vector2i(4, 2)), _e("echo", Vector2i(7, 2))], "")

	m["M2"] = _m("M2", "M2: Stilts Under Fire", "BRUNEI_MUARA", 1, "RAIN", "bgm_kampong_ayer", "M3", 750,
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "Cyber-Kampong Ayer is taking fire! Hold the hydrology relays and keep those frames off the timber walkways."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Pak Cik Latif's boatyard is two canals over! Nobody wrecks Kampong Tamoi while my Perahu-H4 is still floating."},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Lt. Hadi, this is Dr. Mei-Ling from Temburong Survey! Look at the heavy unit ahead: that Aegis Monolith carries a violet Obsidian Hex Shield."},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "Standard rifle rounds bounce right off that purple shell. How do we crack it?"},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Monsoon rain is rolling in! Hit the shield with my Petir-01 EMP. Wet air boosts EMP output by 20% and deals double damage to Hex Shields."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "And if any enemy pilot ejects, let me glide over the river for Field Capture or Field Hijack. Free salvage for Bengkel Ayer!"}],
		[{"s": "SGT. NURA", "p": "portrait_nura", "t": "Kampong Ayer is clear! Not a single stilt cracked near Tamoi boatyard."},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Your squad moves like clockwork, Lieutenant. Wait... I am getting a distress ping from my own research transport!"},
		 {"s": "COL. RASHID", "p": "portrait_rashid", "t": "Confirmed. Signal Striders have pinned CONVOY-01 mid-span on the SOAS Bridge. Move out!"}],
		[_e("echo", Vector2i(8, 4)), _e("lancer", Vector2i(3, 5)), _e("monolith", Vector2i(6, 3))], "nura")

	m["M3"] = _m("M3", "M3: Crossing the SOAS Span", "BRUNEI_MUARA", 2, "GALE", "bgm_map_soas", "M4", 850,
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Helang-3 locking in from the western cable pylon! Gale winds are howling across Brunei Bay."},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Two long-range Signal Striders have locked onto CONVOY-01! All of my acoustic logs from the blackout are inside that carrier."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Keep your formation tight around the transport. Remember, coastal gale gusts reduce Missile and Railgun accuracy beyond 3 tiles."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Good thing we have rifles, shotguns, and Vibro-Keris! Let's pair up and trigger Squad Link Fire whenever we close in."},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "Keep CONVOY-01 above 75% hull integrity and Command will wire us an extra Escort Bonus. Let's clear this bridge!"}],
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Thank you, Squadron Enggang. Every sensor drive survived intact."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Doc, what exactly did you find inside the Gelombang Senyap blackout signal?"},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "It is not ordinary military jamming, Hadi. Something out in the bay is mimicking our own B-NET frequency like a mirror... and a massive command unit just entered Bandar!"}],
		[_e("strider", Vector2i(4, 2)), _e("strider", Vector2i(7, 2)), _e("lancer", Vector2i(5, 5))], "surya")
	m["M3"]["escort_convoy"] = true

	m["M4"] = _m("M4", "M4: The Fractured Relay", "BRUNEI_MUARA", 0, "RAIN", "bgm_boss_conductor", "ROUTE_SPLIT", 1000,
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Reading a massive harmonic spike right on Bandar Perimeter! That command unit is transmitting on every B-NET channel at once."},
		 {"s": "COL. RASHID", "p": "portrait_rashid", "t": "Designate target 'Conductor'. If it breaches the central relay tower, all four districts lose emergency coordination!"},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Monsoon downpour is peaking. Mei-Ling, strip its Hex Shield with your Petir-01 EMP while Surya lines up a high-ground rail shot."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Leave the close-quarters cleanup to Hadi and me. Once that purple shell pops, it is Vibro-Keris time!"},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "Watch its counter-fire, squad. That thing carries heavy AP reserves. Focus fire and break its weapon arm first!"}],
		[{"s": "COL. RASHID", "p": "portrait_rashid", "t": "Conductor neutralized! Well fought, Squadron Enggang. Take a breath, because two red beacons just lit up our national board."},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "Belait's offshore energy corridor is under attack! If the Seria hydrogen spine collapses, half the country goes dark."},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "At the same time, Temburong's rainforest Canopy Array is picking up the true source of the Quiet Tide. If we lose that array, we stay blind forever."},
		 {"s": "COL. RASHID", "p": "portrait_rashid", "t": "Royal units can hold one sector while Enggang spearheads the other. It is your call back at the Hub, Lt. Hadi. West to Belait, or east to Temburong?"}],
		[_e("conductor", Vector2i(6, 2)), _e("lancer", Vector2i(3, 4)), _e("echo", Vector2i(8, 4))], "meiling")
	m["M4"]["triggers_split"] = true
	m["M4"]["boss_bark"] = "CONDUCTOR: '...SIGNAL DEGRADED... RECALIBRATING HARMONIC DEFENSE!'"

	# ACT II: ROUTE A: PERISAI DAULAT (M5A - M11A)
	m["M5A"] = _m("M5A", "M5A: High Ground of Tutong", "TUTONG", 0, "CLEAR", "bgm_map_tutong", "M6A", 900,
		[{"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Harimau-5 holding Bukit Ambog Solar Terraces! Good to see Squadron Enggang riding west with us."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "That Perisai-IV Vanguard is built like a moving fortress, Captain. What is the situation on the ridge?"},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Signal Striders climbed onto the upper solar decks and pinned down our coastal patrol."},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "If we claim the Relay Pads along the terrace, we pull +2 AP per turn and flush them right out of cover."},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Spoken like a Belait engineer. Royal Coastal Defense moves on your lead, Lieutenant. Clear the high ground!"}],
		[{"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Clean execution, Lt. Hadi. Squadron Enggang lives up to every word Col. Rashid wrote in your file."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Look down toward Pantai Seri Kenangan. Coastal warning buoys are blinking dead all along the sandspit."},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "We clear that spit next, then push straight into Kuala Belait."}],
		[_e("strider", Vector2i(5, 1)), _e("lancer", Vector2i(3, 3)), _e("echo", Vector2i(8, 3))], "iskandar")

	m["M6A"] = _m("M6A", "M6A: Roots of Iron", "TUTONG", 2, "MIST", "bgm_map_tutong", "M7A", 950,
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Sea mist is rolling straight over Pantai Seri Kenangan sandspit. Long-range accuracy drops 20% past 3 tiles."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "River water on one side, South China Sea on the other! My hover jets love this terrain. Shotguns and blades will rule this fog."},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Stay alert. An Aegis Monolith is parked right over the Tutong estuary buoy."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Keep your flanks protected and break its Hex Shield before moving across the narrow spit!"}],
		[{"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Wait a second. Look at the maintenance log pulled from this coastal buoy."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "These timestamps are from two hours BEFORE the Quiet Tide blackout. Somebody cut Tutong's early warning line manually!"},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "And the override key belongs to Meridian Dynamics. Move out to Kuala Belait Shipyard. We are getting answers."}],
		[_e("echo", Vector2i(3, 3)), _e("echo", Vector2i(8, 3)), _e("monolith", Vector2i(6, 2))], "")

	m["M7A"] = _m("M7A", "M7A: Salvage Rights (KB Shipyard)", "BELAIT", 1, "CLEAR", "bgm_rival_meridian", "M8A", 1100,
		[{"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Stand down, Bruneian defense. Meridian Dynamics claims salvage priority over this coastal carrier core."},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Meridian corporate mercenaries firing live rounds beside the Billionth Barrel seafront?! You are violating Brunei sovereignty!"},
		 {"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Your sovereignty ends where my contract begins, Captain. Talon Squadron, clear both the local guards and those Signal Ghosts!"},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Whoa, look at the radar! Meridian and the Hantu Isyarat are shooting at EACH OTHER too!"},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Play this 3-way clash smart. Use the Hydrogen Pipelines if they bunch up, and salvage a Talon frame if Vance's pilots eject!"}],
		[{"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Impressive footwork, Enggang-1. You fight like seasoned aces, not parade guards."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Why did Meridian shut down Tutong's coastal buoys before the attack, Vance? What are you hiding off Seria?"},
		 {"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Ask Marcus Cole if you survive the energy corridor. Talon Squadron, tactical withdrawal!"}],
		[_e("meridian_ace", Vector2i(4, 2)), _e("meridian", Vector2i(8, 3)), _e("lancer", Vector2i(6, 5))], "")
	m["M7A"]["three_way"] = true
	m["M7A"]["boss_bark"] = "VANCE: 'Hmph. Bruneian pilots actually have teeth! Talon Squadron, switch to live-fire protocol!'"

	m["M8A"] = _m("M8A", "M8A: Seria Burn", "BELAIT", 0, "CLEAR", "bgm_belait_industrial", "M9A", 1150,
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "My hometown, Seria Energy Corridor! Twin Monoliths are marching straight toward the clean-hydrogen substation."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Look at those pressurized cyan Hydrogen Pipelines lining the steel deck. Are those live conduits?"},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "Foreman Hj. Bakar already evacuated the crew and isolated the valve! One 3 AP shot blows a 3x3 thermal shockwave right through their Hex Shields."},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Just keep Squad Enggang clear of the blast tiles. Protect Belait's power grid!"}],
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Substation holding steady at 100%. Seria still stands!"},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Hj. Bakar just radioed from the control room. Meridian's offshore barge is anchored right at Champion-IX."},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "And Vespera Vance is waiting on the sea causeway. Reload and press forward!"}],
		[_e("monolith", Vector2i(4, 3)), _e("monolith", Vector2i(7, 3)), _e("strider", Vector2i(6, 1))], "")

	m["M9A"] = _m("M9A", "M9A: Corporate Friction", "BELAIT", 0, "GALE", "bgm_rival_meridian", "M10A", 1200,
		[{"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Meridian Security Directive 9 is live. Turn back, Enggang. You have no idea what sleeps beneath Champion-IX."},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "If your employer drilled into something dangerous in Bruneian waters, you do not get to lock us out of our own rig."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Every time we talk, Vance, you sound less like a mercenary and more like someone trying to keep a lid on a disaster."},
		 {"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Less talking, more dodging! Talon interceptors, lock onto their flanks!"}],
		[{"s": "VESPERA VANCE", "p": "portrait_vance", "t": "...Tch. Fine. If you are stubborn enough to walk into Cole's mess, take the rig deck codes. You will need them."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Whoa, she just tossed us an encrypted black-box packet! Check B-NET later, there is a vault passcode inside!"},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "Champion-IX offshore derrick is dead ahead. Let's see what Meridian woke up."}],
		[_e("meridian_ace", Vector2i(6, 2)), _e("meridian", Vector2i(3, 4)), _e("meridian", Vector2i(8, 4))], "")
	m["M9A"]["boss_bark"] = "VANCE: 'Armor breached?! Fine, Valkyrie-0 going full output!'"

	m["M10A"] = _m("M10A", "M10A: Storm Over Champion", "BELAIT", 0, "GALE", "bgm_map_soas", "M11A", 1250,
		[{"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Touchdown on Champion-IX Offshore Rig! Meridian's illegal subsea siphon is rattling the entire steel deck."},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "Gale force gusts over open sea! Expect railgun drift past 3 tiles, and use the deck pipelines to crack that Monolith."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Meridian security drones and Hantu frames are crowding the outer derrick. Push straight for the central bore-shaft!"}],
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "Outer deck clear! Wait... the bore-shaft hatch just cracked open and it is glowing violet!"},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "My sensors are screaming! That is not an oil pocket down there, it is a resonance reactor the size of a city block!"},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Brace for impact! Massive command signature surging straight up the shaft!"}],
		[_e("meridian", Vector2i(3, 2)), _e("monolith", Vector2i(6, 2)), _e("strider", Vector2i(8, 3))], "")

	m["M11A"] = _m("M11A", "M11A: The Subsea Siphon", "BELAIT", 1, "RAIN", "bgm_boss_conductor", "M12", 1500,
		[{"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Marcus Cole lied about the Sentinel's scale! A Conductor just erupted straight from Champion-IX's subsea siphon!"},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Meridian drilled into an ancient planetary archive beneath Belait's seabed to steal free energy, and now Brunei pays the price!"},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "Save the courtroom speech until we shut this bore-shaft down! Monsoon rain is here, so hit them with EMP and pipeline blasts!"},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Squadron Enggang, contain that Conductor and grab the subsea telemetry shard before it reroutes to Bandar!"}],
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "Telemetry shard secured! Wait... the subsea conduit does not stop at Belait. It runs straight under Brunei Bay to Muara Port!"},
		 {"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Cole is trying to hijack the central node from Bandar. Go! I will seal the Champion-IX siphon behind you."},
		 {"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "All units aboard the fast carrier. We are heading home to defend the capital!"}],
		[_e("conductor", Vector2i(6, 2)), _e("meridian_ace", Vector2i(3, 4)), _e("monolith", Vector2i(8, 4))], "")
	m["M11A"]["boss_bark"] = "CONDUCTOR: '...SIPHON FRACTURED... DIVERTING SUBSEA SURGE TO MUARA!'"

	# ACT II: ROUTE B: GEMA RIMBA (M5B - M11B)
	m["M5B"] = _m("M5B", "M5B: Bangar Lifeline", "TEMBURONG", 2, "RAIN", "bgm_temburong_canopy", "M6B", 900,
		[{"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Rimba-6 on overwatch! Welcome to Bangar Waterfront, Squadron Enggang. Even the hornbills went dead silent before these frames dropped."},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Zaki! Thank goodness your Rimba-S2 Canopy frame is still intact. Is the Batang Duri river crossing holding?"},
		 {"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Barely! Hostile scouts are pushing down the gorge under heavy tropical rain."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Good to have a Temburong Ranger watching our line. Let's sweep the river footbridges and reach the Ulu Canopy Array!"}],
		[{"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "The rainforest always warns you before a storm hits. Good shooting, Lieutenant."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Fighting beside emerald cliffs and hanging footbridges? Beats concrete alleys any day!"},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Follow Zaki's trail up to the 60-meter skybridges. The Canopy Dish is waiting."}],
		[_e("echo", Vector2i(3, 2)), _e("echo", Vector2i(8, 2)), _e("lancer", Vector2i(5, 4))], "zaki")

	m["M6B"] = _m("M6B", "M6B: Walk Above the Clouds", "TEMBURONG", 0, "RAIN", "bgm_temburong_canopy", "M7B", 950,
		[{"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Ulu Temburong Canopy Skybridges, 60 meters above the forest floor! Seize the high walkways for +15% accuracy and damage."},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Monsoon rain is supercharging my Petir-01 EMP. Clear the hostiles around the dish so I can triangulate the Quiet Tide."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Watch that Strider perched on the upper ridge. Advance in pairs and use Squad Link Fire!"}],
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Dish rebooted! Wait... Hadi, listen to this decoded waveform. This is not an invasion broadcast at all!"},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "What is it, Doc?"},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "It is a distress ping echoing from Tasek Merimbun in Tutong! Something is calling for a harmonic reply."}],
		[_e("lancer", Vector2i(4, 2)), _e("strider", Vector2i(7, 1)), _e("echo", Vector2i(6, 4))], "")

	m["M7B"] = _m("M7B", "M7B: Blackwater Ghosts", "TUTONG", 1, "MIST", "bgm_map_tutong", "M8B", 1100,
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Tasek Merimbun Mist Basin... Look closely at the radar! The Hantu Isyarat are not firing on the heritage lake pavilion. They are scanning the peat water."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Scanning or not, that Monolith just locked weapons on our squad! Dense mist drops accuracy past 3 tiles, so close the gap!"},
		 {"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Use Rotate Facing to guard your rear arc. In thick Tutong fog, flank attacks hurt twice as much!"}],
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "You were right, Mei-Ling. They mirrored our B-NET chatter because they are trying to answer a signal... and someone jammed the reply."},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "I traced the jamming spike right back to Temburong's ridge relay. And the encryption key belongs to Meridian Dynamics!"},
		 {"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Corporate contractors tampering with our forest relays? Let's pay them a visit."}],
		[_e("echo", Vector2i(3, 3)), _e("lancer", Vector2i(8, 3)), _e("monolith", Vector2i(6, 2))], "")

	m["M8B"] = _m("M8B", "M8B: Broken Echo", "TEMBURONG", 0, "CLEAR", "bgm_rival_meridian", "M9B", 1150,
		[{"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Caught red-handed! Meridian Dynamics black-ops bolting signal scramblers onto Brunei's ridge relay."},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "That is why the Sentinel frames turned hostile! Meridian drowned out our acoustic handshake with weaponized noise."},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "They stirred up a hornets' nest in our backyard just to cover up an offshore drill? Unbelievable."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Strip those scramblers and capture their telemetry logs! Squadron Enggang, move in!"}],
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Got the Acoustic Ghost 04 files! Meridian drilled into an ancient subsea Sentinel beneath Belait to siphon clean energy."},
		 {"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "When it woke up to check who breached its vault, Meridian jammed the skies so it saw every mech in Brunei as a threat."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "If we compile a clean Wawasan harmonic handshake, we can calm it down. Back to the ridge tower!"}],
		[_e("meridian", Vector2i(4, 2)), _e("meridian", Vector2i(7, 2)), _e("meridian_ace", Vector2i(6, 4))], "")

	m["M9B"] = _m("M9B", "M9B: Monsoon Ambush", "TEMBURONG", 2, "RAIN", "bgm_temburong_canopy", "M10B", 1200,
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Hold the Batang Duri gorge relay while my Kupu-EW compiles the peaceful Wawasan harmonic handshake!"},
		 {"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Hostile Strider and Monolith closing fast through the monsoon downpour. Rain-boosted EMP and Link Fire will melt them!"},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Keep uploading, Doc! Nothing gets past Enggang's shield wall!"}],
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Translation complete! The harmonic key is locked into our comms. Now we broadcast it inside Bio-Dome Sector 4."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Let's go speak to a giant mechanical guardian the Bruneian way: politely, with a Vibro-Keris ready just in case."}],
		[_e("lancer", Vector2i(3, 2)), _e("strider", Vector2i(8, 2)), _e("monolith", Vector2i(5, 3))], "")

	m["M10B"] = _m("M10B", "M10B: Glass & Vine", "TEMBURONG", 1, "MIST", "bgm_temburong_canopy", "M11B", 1250,
		[{"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Inside Bio-Dome Sector 4! The glass resonance spire pulses on every even turn. Stand on Relay Pads for +3 AP!"},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Twin Monoliths are guarding the sub-floor vault. Break their Hex Shields cleanly without shattering the dome glass."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Ride those even-turn Resonance Surges and clear the inner sanctuary!"}],
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Look... the sub-floor vault doors are opening on their own."},
		 {"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "A Conductor is waiting inside. And for the first time, it is not firing first. It is listening."}],
		[_e("monolith", Vector2i(4, 2)), _e("monolith", Vector2i(7, 2)), _e("strider", Vector2i(6, 4))], "")
	m["M10B"]["resonance_surge"] = true

	m["M11B"] = _m("M11B", "M11B: Heart of the Choir", "TEMBURONG", 1, "RAIN", "bgm_boss_conductor", "M12", 1500,
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Broadcasting the Brunei Harmonic Handshake! Conductor Gamma is responding. It is not mindless!"},
		 {"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "The entire Bio-Dome is humming on even turns. Use the Relay Pads for +3 AP Resonance Surges!"},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "So we have to prove Brunei is a true guardian of the forest and river... by out-dueling its champion?"},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Then let's show Conductor Gamma the heart of Wawasan 2035!"}],
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "It accepted our harmonic key! The static is clearing across the rainforest. The Sentinel was never trying to invade Brunei!"},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Wait... urgent flash from Col. Rashid! Marcus Cole just triggered a hostile override at Muara Port!"},
		 {"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Then our Rangers are riding back across the SOAS Bridge with you. All units to Brunei-Muara!"}],
		[_e("conductor", Vector2i(6, 2)), _e("strider", Vector2i(3, 3)), _e("lancer", Vector2i(8, 3))], "")
	m["M11B"]["resonance_surge"] = true
	m["M11B"]["boss_bark"] = "CONDUCTOR GAMMA: '...HARMONIC SIGNATURE RECOGNIZED... TESTING STEWARDSHIP RESOLVE!'"

	# ACT III: WAWASAN ASCENDANT (Reconvergence M12 - M16)
	m["M12"] = _m("M12", "M12: Return to Muara Port", "BRUNEI_MUARA", 1, "CLEAR", "bgm_kampong_ayer", "M13", 1300,
		[{"s": "COL. RASHID", "p": "portrait_rashid", "t": "Squadron Enggang reunited! Marcus Cole triggered a hostile override across the Sentinel grid, locking down Muara Container Port."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Meridian escorts fighting shoulder to shoulder with hijacked Hantu frames? Cole has completely lost control!"},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Reopen Muara's sea lanes and smash that blockade. Bandar needs every supply carrier we have!"}],
		[{"s": "SGT. NURA", "p": "portrait_nura", "t": "Muara Port is open! Wait... look west toward Bandar Seri Begawan!"},
		 {"s": "COL. RASHID", "p": "portrait_rashid", "t": "A full Conductor vanguard is converging on Yayasan Waterfront Plaza! All units, scramble to the capital!"}],
		[_e("meridian", Vector2i(3, 3)), _e("monolith", Vector2i(6, 2)), _e("strider", Vector2i(8, 3))], "")

	m["M13"] = _m("M13", "M13: Siege of Golden Dome Relay", "BRUNEI_MUARA", 3, "RAIN", "bgm_boss_conductor", "M14", 1400,
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "Right in front of Yayasan Waterfront and Istana's skyline! Kampong Ayer engineers routed backup power straight into the Relay Pads."},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "A Conductor, a Meridian Ace, and a Monolith in pouring rain... they are throwing everything they have left at Bandar."},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Every district is linked into our B-NET channel tonight. We are not fighting alone."},
		 {"s": "COL. RASHID", "p": "portrait_rashid", "t": "Hold Yayasan Plaza and break their siege, Squadron Enggang!"}],
		[{"s": "COL. RASHID", "p": "portrait_rashid", "t": "Bandar stands unbroken! Civic grids are green from Muara to Temburong!"},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Now we take the fight straight to Champion-IX's Subsea Tether and shut down Cole's override for good."}],
		[_e("conductor", Vector2i(6, 2)), _e("meridian_ace", Vector2i(3, 3)), _e("monolith", Vector2i(8, 3))], "")
	m["M13"]["boss_bark"] = "CONDUCTOR: '...CAPITAL RELAY HOLDING... MAXIMUM HARMONIC OUTPUT!'"

	m["M14"] = _m("M14", "M14: Subsea Conduit Breach", "BELAIT", 0, "GALE", "bgm_map_soas", "M15", 1500,
		[{"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Hold it right there, Enggang-1. Cole lost control of Suara Pertama. If you drop down that elevator unprepared, you will never surface."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Then step aside, Vance, or ride down with us! Brunei's future is waiting at the bottom of that shaft."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "She is raising her guard again, Hadi! One last test of skill, huh Vance?"},
		 {"s": "VESPERA VANCE", "p": "portrait_vance", "t": "Prove Squadron Enggang is strong enough to survive the Apex Core! Valkyrie-0 engaging!"}],
		[{"s": "VESPERA VANCE", "p": "portrait_vance", "t": "...Hmph. You really are the finest squad in Borneo."},
		 {"s": "VESPERA VANCE", "p": "portrait_vance", "t": "The Tether Core elevator is unlocked. Go finish what Meridian broke, Lieutenant."},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "Squadron Enggang descending into the Subsea Tether Core. Check your AP and stay sharp!"}],
		[_e("meridian_ace", Vector2i(5, 2)), _e("monolith", Vector2i(3, 4)), _e("strider", Vector2i(8, 4))], "")
	m["M14"]["boss_bark"] = "VANCE: 'Not bad, Enggang-1! Break through me and go stop Cole!'"

	m["M15"] = _m("M15", "M15: The Quiet Tide (Part 1)", "BELAIT", 0, "RAIN", "bgm_finale_apex", "M16", 1600,
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Inside the Subsea Tether Core! Twin Conductors are locked inside Marcus Cole's forced override loop!"},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "The floor conduits are pulsing every even turn. Stand on Relay Pads for +3 AP Resonance Surges!"},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "Shatter their Hex Shields with EMP and pipeline blasts. One last wall before the apex!"}],
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Conduit locks shattered! Wait... the prime core is ascending straight up the tether toward Bandar's skyline!"},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Dawn is breaking over Brunei Darussalam. Its corrupted shell is exposed!"},
		 {"s": "LT. HADI", "p": "portrait_hadi", "t": "All Keris Frames to full output. Back to Bandar Waterfront for the final engagement!"}],
		[_e("conductor", Vector2i(4, 2)), _e("conductor", Vector2i(7, 2)), _e("monolith", Vector2i(6, 4))], "")
	m["M15"]["resonance_surge"] = true
	m["M15"]["boss_bark"] = "CONDUCTORS: '...TETHER CORE CRITICAL... AWAKENING SUARA PERTAMA!'"

	m["M16"] = _m("M16", "M16: Dawn of 2035 (Finale)", "BRUNEI_MUARA", 3, "CLEAR", "bgm_finale_apex", "FINALE_CHOICE", 2500,
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "Golden sunrise over Bandar Seri Begawan, Istana Nurul Iman, and Kampong Ayer... Prime Conductor Suara Pertama is dead ahead."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "From river stilts to offshore rigs to the Temburong canopy. Every single battle brought Squadron Enggang right here."},
		 {"s": "CPL. SURYA", "p": "portrait_surya", "t": "Reactors green, railguns charged, and zero regrets. Let's bring Brunei's future home in one piece!"},
		 {"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "Shatter the corrupted Apex shell so we can reach the calm Sentinel Core inside."},
		 {"s": "COL. RASHID", "p": "portrait_rashid", "t": "All four districts are standing behind you, Squadron Enggang. Final engagement, move out!"}],
		[{"s": "DR. MEI-LING", "p": "portrait_meiling", "t": "The corrupted Apex shell is down! Look... the calm Sentinel Core is pulsing softly over Bandar's golden domes."},
		 {"s": "SGT. NURA", "p": "portrait_nura", "t": "We did it... the whole bay is quiet again."},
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

	m["S4"] = _m("S4", "Side Op S4: Pantai Seri Kenangan Buoy", "TUTONG", 2, "CLEAR", "bgm_map_tutong", "", 900,
		[{"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Fishing boats are straying near Tutong's jammed sandspit buoys at Pantai Seri Kenangan. Clear the sector!"}],
		[{"s": "CAPT. ISKANDAR", "p": "portrait_iskandar", "t": "Coastal warnings restored along the spit."}],
		[_e("lancer", Vector2i(4, 3)), _e("monolith", Vector2i(7, 3))], "")

	m["S5"] = _m("S5", "Side Op S5: Monument of Seria", "BELAIT", 1, "CLEAR", "bgm_rival_meridian", "", 1050,
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Meridian drones near Seria's Billionth Barrel Monument! Protect Belait's heritage!"}],
		[{"s": "CPL. SURYA", "p": "portrait_surya", "t": "Monument intact. Meridian sent packing."}],
		[_e("meridian", Vector2i(4, 3)), _e("meridian", Vector2i(7, 3)), _e("monolith", Vector2i(6, 1))], "")

	m["S6"] = _m("S6", "Side Op S6: Batang Duri Fireflies", "TEMBURONG", 2, "RAIN", "bgm_temburong_canopy", "", 1100,
		[{"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "Night rain over Batang Duri gorge. Neutralize the corrupted scouts while the fireflies guide our sensors!"}],
		[{"s": "AWANG ZAKI", "p": "portrait_zaki", "t": "The canopy and river crossing are quiet again. Good work."}],
		[_e("echo", Vector2i(4, 2)), _e("strider", Vector2i(7, 2)), _e("lancer", Vector2i(5, 4))], "")

	m["S7"] = _m("S7", "Side Op S7: Ghost of Test-Range 01", "BRUNEI_MUARA", 3, "CLEAR", "bgm_boss_conductor", "", 1800,
		[{"s": "COL. RASHID", "p": "portrait_rashid", "t": "You cracked ACE235! Face my retired Perisai-Alpha prototype at Yayasan Waterfront in a full-rules exhibition match. No holding back!"}],
		[{"s": "COL. RASHID", "p": "portrait_rashid", "t": "Ha! Brunei's future is in the finest hands I could ever ask for."}],
		[_e("meridian_ace", Vector2i(5, 2)), _e("monolith", Vector2i(3, 3)), _e("strider", Vector2i(8, 3))], "")
	m["S7"]["boss_bark"] = "COL. RASHID: 'Haha! Half armor gone already? Now let me show you old-school Perisai footwork!'"

	# 12 B-NET COMBAT SIMULATOR TRIALS (SIM1 - SIM12, Phase 1.5 Complete Roster)
	m["SIM1"] = _m("SIM1", "SIM-01: Urban Skirmish (VR)", "BRUNEI_MUARA", 0, "CLEAR", "bgm_kampong_ayer", "", 400,
		[{"s": "B-NET SIM", "p": "portrait_hadi", "t": "VR Trial 01: Bandar Plaza fundamentals. Practice AP banking and flanking!"}],
		[{"s": "B-NET SIM", "p": "portrait_hadi", "t": "Trial 01 cleared! Mod Credits awarded."}],
		[_e("echo", Vector2i(4, 3)), _e("lancer", Vector2i(7, 3))], "")
	m["SIM2"] = _m("SIM2", "SIM-02: Offshore Pipeline Drill (VR)", "BELAIT", 0, "GALE", "bgm_belait_industrial", "", 650,
		[{"s": "B-NET SIM", "p": "portrait_surya", "t": "VR Trial 02: Destructible Hydrogen Pipeline and Hex Shield shatter drill!"}],
		[{"s": "B-NET SIM", "p": "portrait_surya", "t": "Trial 02 cleared!"}],
		[_e("monolith", Vector2i(4, 3)), _e("monolith", Vector2i(7, 3))], "")
	m["SIM3"] = _m("SIM3", "SIM-03: Apex Conductor Trial (VR)", "TEMBURONG", 1, "RAIN", "bgm_boss_conductor", "", 1000,
		[{"s": "B-NET SIM", "p": "portrait_meiling", "t": "VR Trial 03: Elite Conductor stress test in Bio-Dome Sector 4!"}],
		[{"s": "B-NET SIM", "p": "portrait_meiling", "t": "Trial 03 cleared!"}],
		[_e("conductor", Vector2i(6, 2)), _e("strider", Vector2i(3, 4)), _e("lancer", Vector2i(8, 4))], "")
	m["SIM4"] = _m("SIM4", "SIM-04: Kampong Ayer Hover Run (VR)", "BRUNEI_MUARA", 1, "RAIN", "bgm_kampong_ayer", "", 700,
		[{"s": "B-NET SIM", "p": "portrait_nura", "t": "VR Trial 04: River channel mobility and Shock-Eject Field Capture drill!"}],
		[{"s": "B-NET SIM", "p": "portrait_nura", "t": "Trial 04 cleared!"}],
		[_e("echo", Vector2i(3, 3)), _e("echo", Vector2i(8, 3)), _e("lancer", Vector2i(5, 5))], "")
	m["SIM5"] = _m("SIM5", "SIM-05: SOAS Span Convoy Guard (VR)", "BRUNEI_MUARA", 2, "GALE", "bgm_map_soas", "", 850,
		[{"s": "B-NET SIM", "p": "portrait_surya", "t": "VR Trial 05: Escort CONVOY-01 across SOAS Bridge under Gale sniper fire!"}],
		[{"s": "B-NET SIM", "p": "portrait_surya", "t": "Trial 05 cleared!"}],
		[_e("strider", Vector2i(4, 2)), _e("strider", Vector2i(7, 2)), _e("echo", Vector2i(5, 4))], "")
	m["SIM5"]["escort_convoy"] = true
	m["SIM6"] = _m("SIM6", "SIM-06: Seri Kenangan Mist Ambush (VR)", "TUTONG", 2, "MIST", "bgm_map_tutong", "", 900,
		[{"s": "B-NET SIM", "p": "portrait_zaki", "t": "VR Trial 06: Low-visibility sandspit CQC and Eagle Eye drill!"}],
		[{"s": "B-NET SIM", "p": "portrait_zaki", "t": "Trial 06 cleared!"}],
		[_e("lancer", Vector2i(3, 3)), _e("lancer", Vector2i(8, 3)), _e("monolith", Vector2i(6, 2))], "")
	m["SIM7"] = _m("SIM7", "SIM-07: Meridian Talon Duel (VR)", "BELAIT", 1, "CLEAR", "bgm_rival_meridian", "", 1100,
		[{"s": "B-NET SIM", "p": "portrait_iskandar", "t": "VR Trial 07: Simulated clash vs Meridian Dynamics Talon Squadron at Seria Seafront!"}],
		[{"s": "B-NET SIM", "p": "portrait_iskandar", "t": "Trial 07 cleared!"}],
		[_e("meridian_ace", Vector2i(6, 2)), _e("meridian", Vector2i(3, 4)), _e("meridian", Vector2i(8, 4))], "")
	m["SIM8"] = _m("SIM8", "SIM-08: Three-Way Chaos Sim (VR)", "BELAIT", 0, "CLEAR", "bgm_rival_meridian", "", 1200,
		[{"s": "B-NET SIM", "p": "portrait_hadi", "t": "VR Trial 08: Three-Way Faction simulation: Enggang vs Meridian vs Hantu!"}],
		[{"s": "B-NET SIM", "p": "portrait_hadi", "t": "Trial 08 cleared!"}],
		[_e("meridian_ace", Vector2i(3, 2)), _e("meridian", Vector2i(8, 2)), _e("monolith", Vector2i(6, 4)), _e("lancer", Vector2i(4, 5))], "")
	m["SIM8"]["three_way"] = true
	m["SIM9"] = _m("SIM9", "SIM-09: Batang Duri High-Ground (VR)", "TEMBURONG", 2, "RAIN", "bgm_temburong_canopy", "", 1250,
		[{"s": "B-NET SIM", "p": "portrait_zaki", "t": "VR Trial 09: Batang Duri elevated river bridges under tropical rain!"}],
		[{"s": "B-NET SIM", "p": "portrait_zaki", "t": "Trial 09 cleared!"}],
		[_e("strider", Vector2i(3, 1)), _e("strider", Vector2i(8, 1)), _e("monolith", Vector2i(6, 3))], "")
	m["SIM10"] = _m("SIM10", "SIM-10: Resonance Surge Lab (VR)", "TEMBURONG", 1, "MIST", "bgm_temburong_canopy", "", 1350,
		[{"s": "B-NET SIM", "p": "portrait_meiling", "t": "VR Trial 10: Master even-turn +3 AP Resonance Surges against heavy armor!"}],
		[{"s": "B-NET SIM", "p": "portrait_meiling", "t": "Trial 10 cleared!"}],
		[_e("monolith", Vector2i(4, 2)), _e("monolith", Vector2i(7, 2)), _e("conductor", Vector2i(6, 4))], "")
	m["SIM10"]["resonance_surge"] = true
	m["SIM11"] = _m("SIM11", "SIM-11: Sovereign Bastion (VR)", "BRUNEI_MUARA", 0, "GALE", "bgm_boss_conductor", "", 1600,
		[{"s": "B-NET SIM", "p": "portrait_rashid", "t": "VR Trial 11: Veteran gauntlet: Vance Holo + Conductor Escort!"}],
		[{"s": "B-NET SIM", "p": "portrait_rashid", "t": "Trial 11 cleared!"}],
		[_e("conductor", Vector2i(4, 2)), _e("meridian_ace", Vector2i(7, 2)), _e("strider", Vector2i(3, 4)), _e("monolith", Vector2i(8, 4))], "")
	m["SIM12"] = _m("SIM12", "SIM-12: Apex Wawasan Gauntlet (VR)", "BRUNEI_MUARA", 0, "RAIN", "bgm_finale_apex", "", 2400,
		[{"s": "B-NET SIM", "p": "portrait_hadi", "t": "VR Trial 12 (ULTIMATE): Prime Conductor + Twin Conductors under Resonance Surge!"}],
		[{"s": "B-NET SIM", "p": "portrait_hadi", "t": "ULTIMATE TRIAL CLEARED! Squadron Enggang is unmatched!"}],
		[_e("prime_conductor", Vector2i(6, 1)), _e("conductor", Vector2i(3, 3)), _e("conductor", Vector2i(8, 3))], "")
	m["SIM12"]["resonance_surge"] = true

	# 2 ENDGAME CRUCIBLES (v5.0 DEFINITIVE EDITION)
	m["ARENA_SURVIVAL"] = _m("ARENA_SURVIVAL", "Operasi Benteng: 10-Wave Arena", "BRUNEI_MUARA", 1, "CLEAR", "bgm_kampong_ayer", "", 2500,
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "OPERASI BENTENG LIVE! Survive 10 escalating waves over Kampong Ayer. Squad auto-repairs +35% between waves. Clear W3/W5/W7/W10 for Legendary Relic Weapons!"}],
		[{"s": "LT. HADI", "p": "portrait_hadi", "t": "ALL 10 WAVES CONQUERED! Brunei's Keris Emas Sovereign belongs to Squadron Enggang!"}],
		[_e("echo", Vector2i(3, 2)), _e("echo", Vector2i(8, 2)), _e("lancer", Vector2i(6, 4))], "")
	m["ARENA_SURVIVAL"]["is_arena"] = true
	m["ARENA_SURVIVAL"]["arena_mode"] = "SURVIVAL"

	m["BOSS_RUSH"] = _m("BOSS_RUSH", "Cabaran Jaguh: Ace Boss Rush", "BELAIT", 0, "GALE", "bgm_rival_meridian", "", 3000,
		[{"s": "COL. RASHID", "p": "portrait_rashid", "t": "CABARAN JAGUH! Four back-to-back Ace Boss stages on Champion-IX: Vance, Pemandu, my Perisai-Alpha, and Suara Pertama! Conquer all 4 for legendary Relic gear!"}],
		[{"s": "COL. RASHID", "p": "portrait_rashid", "t": "UNBELIEVABLE! Four Ace Bosses defeated in a single deployment! Squadron Enggang are true Jaguh of 2035!"}],
		[_e("meridian_ace", Vector2i(6, 2)), _e("meridian", Vector2i(3, 4))], "")
	m["BOSS_RUSH"]["is_arena"] = true
	m["BOSS_RUSH"]["arena_mode"] = "BOSS_RUSH"

	return m


static func _m(id: String, title: String, district: String, variant: int, weather: String, bgm: String, next_id: String, reward: int, intro: Array, outro: Array, enemies: Array, unlock_pilot: String) -> Dictionary:
	return {
		"id": id, "title": title, "district": district, "variant": variant,
		"weather": weather, "bgm": bgm, "next_id": next_id, "reward": reward,
		"intro": intro, "outro": outro, "enemies": enemies, "unlock_pilot": unlock_pilot,
		"triggers_split": false, "triggers_finale": false,
		"escort_convoy": false, "three_way": false, "resonance_surge": false, "boss_bark": "",
		"is_arena": false, "arena_mode": "",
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
		 "body": "Pressurized cyan Hydrogen Pipelines along the Seria Corridor and Champion-IX are volatile under live fire. Rupture triggers an immediate 3x3 thermal blast radius!"},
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
		{"term": "Wawasan (2035)", "def": "Brunei Darussalam's national vision: eco-sovereign clean energy, heritage preservation & smart infrastructure."},
		{"term": "Keris Frame (URT)", "def": "Brunei's standardized 4-part modular tactical mech (Body / L-Arm / R-Arm / Legs + Backpack + Core)."},
		{"term": "Kampong Ayer", "def": "Brunei's historic Water Village, upgraded by 2035 with composite stilts, tidal turbines & solar shingles."},
		{"term": "Gelombang Senyap", "def": "'The Quiet Tide': the anomalous 2035 signal blackout that heralded the arrival of the Hantu Isyarat."},
		{"term": "Hantu Isyarat", "def": "'Signal Ghosts': mysterious obsidian-and-violet modular frames mirroring Brunei's own B-NET telemetry."},
		{"term": "Pemandu (Conductor)", "def": "Elite Sentinel command frames speaking in warped radio echoes."},
		{"term": "Enggang / Pelanduk / Helang", "def": "Hornbill (Hadi), Mousedeer (Nura), Eagle (Surya): Bornean wildlife callsigns of Squadron Enggang."},
		{"term": "Counter-AP (3 / 2 / 1)", "def": "Counter-attacking costs remaining AP by distance: 3 AP (1-2 tiles), 2 AP (3-4), 1 AP (5+). Bank AP wisely!"},
	]


static func get_bgm_jukebox() -> Array[Dictionary]:
	return [
		{"track": "bgm_title", "title": "01. Wawasan Overture", "zone": "Title Screen", "desc": "Golden anthem blending Nusantara gong harmonics with futuristic synth brass."},
		{"track": "bgm_hub_bnet", "title": "02. B-NET 2035 Pulse", "zone": "Command Deck / B-NET", "desc": "Cool midnight-indigo sovereign intranet groove for mission planning."},
		{"track": "bgm_hangar", "title": "03. Bengkel Ayer Garage", "zone": "Mobile Hangar", "desc": "Hydraulic servo rhythms and warm electric piano for mech tuning."},
		{"track": "bgm_briefing", "title": "04. Sovereign Alert", "zone": "Route Split / Briefings", "desc": "Tense tactical pulse before critical Brunei defense decisions."},
		{"track": "bgm_kampong_ayer", "title": "05. Stilts & Neon Tide", "zone": "Brunei-Muara / Kampong Ayer", "desc": "122 BPM signature water-village tactical theme with bright synth leads."},
		{"track": "bgm_map_soas", "title": "06. Crossing the SOAS Span", "zone": "SOAS Bridge / Offshore", "desc": "High-tempo coastal gale march across Borneo's longest sea bridge."},
		{"track": "bgm_map_tutong", "title": "07. Tasek Merimbun Mist", "zone": "Tutong Heritage Lake", "desc": "Atmospheric pentatonic mystery theme echoing over blackwater peat mist."},
		{"track": "bgm_belait_industrial", "title": "08. Seria Energy Corridor", "zone": "Belait Industrial Spine", "desc": "Driving heavy-metal bassline for Belait's hydrogen refineries and rigs."},
		{"track": "bgm_temburong_canopy", "title": "09. Emerald Canopy Array", "zone": "Ulu Temburong Rainforest", "desc": "Shimmering rainforest arpeggios suspended 60m above the treetops."},
		{"track": "bgm_rival_meridian", "title": "10. Talon Directive 9", "zone": "Meridian Dynamics Clash", "desc": "Aggressive razor-sharp corporate ace theme for Vespera Vance."},
		{"track": "bgm_boss_conductor", "title": "11. Choir of the Quiet Tide", "zone": "Conductor Boss Encounters", "desc": "Haunting dissonant synth choir pulsing alongside Hex Shield surges."},
		{"track": "bgm_finale_apex", "title": "12. Dawn of 2035 (Apex)", "zone": "M15-M16 Final Confrontation", "desc": "Full-throttle climax rallying all four districts of Brunei Darussalam."},
		{"track": "bgm_victory", "title": "13. Wawasan Readiness Clear", "zone": "Mission Victory", "desc": "Triumphant royal brass fanfare celebrating Squadron Enggang's triumph."},
		{"track": "bgm_defeat", "title": "14. Signal Lost", "zone": "Mission Failure", "desc": "Somber low-pass static fade when Keris Frames fall offline."},
	]


static func get_mech_encyclopedia() -> Array[Dictionary]:
	return [
		{"id": "keris", "name": "Keris-01 Mk.II", "pilot": "Lt. Hadi (ENGGANG-1)", "faction": "SQUADRON ENGGANG",
		 "body": "body_keris", "legs": "legs_biped", "bp": "backpack_std", "r_arm": "arm_rifle", "l_arm": "arm_melee", "pal": "hadi",
		 "role": "Balanced Command Vanguard (Biped)", "lore": "Brunei ITP's flagship Keris Frame. Crown-crest sensor dome paired with a wavy Vibro-Keris blade and ITP-35 assault rifle."},
		{"id": "perahu", "name": "Perahu-H4 Custom", "pilot": "Sgt. Nura (PELANDUK-2)", "faction": "SQUADRON ENGGANG",
		 "body": "body_perahu", "legs": "legs_hover", "bp": "backpack_salvage", "r_arm": "arm_shotgun", "l_arm": "arm_melee", "pal": "nura",
		 "role": "High-Speed Hover Salvager (Hover)", "lore": "Tuned at Kg. Tamoi boatyards with twin hydro-intakes. Glides over Brunei River water for 1 AP and excels at Shock-Eject Field Capture."},
		{"id": "besi", "name": "Besi-IX Bastion", "pilot": "Cpl. Surya (HELANG-3)", "faction": "SQUADRON ENGGANG",
		 "body": "body_besi", "legs": "legs_heavy", "bp": "backpack_reactor", "r_arm": "arm_railgun", "l_arm": "arm_missile", "pal": "surya",
		 "role": "Heavy Rail & Missile Fortress (Heavy)", "lore": "Engineered in Seria's industrial yards with massive reactive shoulder blocks and high-output Pelantar reactor cores."},
		{"id": "kupu", "name": "Kupu-EW Survey", "pilot": "Dr. Mei-Ling (BAYU-4)", "faction": "SQUADRON ENGGANG",
		 "body": "body_kupu", "legs": "legs_biped", "bp": "backpack_repair", "r_arm": "arm_emp", "l_arm": "arm_rifle", "pal": "meiling",
		 "role": "Electronic Warfare & EMP Medic (Biped)", "lore": "Temburong research chassis fitted with a dorsal AWACS radome and Petir-01 EMP Emitter capable of shattering Obsidian Hex Shields."},
		{"id": "perisai", "name": "Perisai-IV Vanguard", "pilot": "Capt. Iskandar (HARIMAU-5)", "faction": "ROYAL COASTAL DEFENSE",
		 "body": "body_perisai", "legs": "legs_heavy", "bp": "backpack_reactor", "r_arm": "arm_rifle", "l_arm": "arm_melee", "pal": "iskandar",
		 "role": "Route A Heavy Royal Commander (Heavy)", "lore": "Ceremonial gold V-crest heavy frame guarding Tutong and Belait. Combines Perisai autocannon suppression with unyielding armor."},
		{"id": "rimba", "name": "Rimba-S2 Canopy", "pilot": "Awang Zaki (RIMBA-6)", "faction": "TEMBURONG RANGERS",
		 "body": "body_rimba", "legs": "legs_biped", "bp": "backpack_turbo", "r_arm": "arm_railgun", "l_arm": "arm_rifle", "pal": "zaki",
		 "role": "Route B Stealth Canopy Sniper (Biped)", "lore": "Agile rainforest ranger frame with a hooded optical cowl and tall sniper rangefinder mast built for 60m skybridge overwatch."},
		{"id": "hantu", "name": "Echo-Drone / Signal Lancer", "pilot": "Autonomous / Mirrored", "faction": "HANTU ISYARAT",
		 "body": "body_hantu", "legs": "legs_hover", "bp": "backpack_std", "r_arm": "arm_rifle", "l_arm": "arm_melee", "pal": "hantu_drone",
		 "role": "Fast Recon & Skirmisher (Hover/Biped)", "lore": "Obsidian-and-violet modular frames that emerged during Gelombang Senyap, echoing Brunei's own B-NET radio chatter."},
		{"id": "strider", "name": "Signal Strider", "pilot": "Sentinel Recon Core", "faction": "HANTU ISYARAT",
		 "body": "body_strider", "legs": "legs_biped", "bp": "backpack_turbo", "r_arm": "arm_railgun", "l_arm": "arm_rifle", "pal": "hantu_drone",
		 "role": "Long-Range Precision Sniper (Biped)", "lore": "Asymmetric high-ground hunter mounting a towering optical rangefinder mast and Phase Railgun."},
		{"id": "monolith", "name": "Aegis Monolith", "pilot": "Sentinel Bastion Core", "faction": "HANTU ISYARAT",
		 "body": "body_monolith", "legs": "legs_heavy", "bp": "backpack_reactor", "r_arm": "arm_missile", "l_arm": "arm_shield", "pal": "hantu_elite",
		 "role": "Hex-Shielded Heavy Bastion (Heavy)", "lore": "Armored fortress chassis projecting a 70 HP Obsidian Hex Shield from its chest emitter. Vulnerable to rain-boosted EMP & pipelines."},
		{"id": "meridian", "name": "Talon-M5 / Valkyrie-0", "pilot": "Vespera Vance & Contractors", "faction": "MERIDIAN DYNAMICS",
		 "body": "body_meridian", "legs": "legs_biped", "bp": "backpack_turbo", "r_arm": "arm_rifle", "l_arm": "arm_melee", "pal": "meridian",
		 "role": "Corporate Aero-Interceptor (Biped)", "lore": "Sleek angular PMC frames deployed by Meridian Dynamics to seize the Belait subsea siphon. High evasion and burst fire."},
		{"id": "prime", "name": "Suara Pertama (Prime)", "pilot": "Apex Sentinel Core", "faction": "SENTINEL ARCHIVE",
		 "body": "body_prime", "legs": "legs_hover", "bp": "backpack_reactor", "r_arm": "arm_railgun", "l_arm": "arm_emp", "pal": "hantu_boss",
		 "role": "Crowned Apex Resonance Boss (Hover)", "lore": "The sovereign guardian beneath Borneo's seabed, crowned with floating harmonic dorsal fins and a 120 HP Obsidian Hex Shield."},
	]
