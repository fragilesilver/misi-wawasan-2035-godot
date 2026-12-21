extends Node
## Global persistent Campaign State autoload (Squad Roster, Route A/B, Credits,
## Inventory, B-NET Vaults, Active Mission, Mid-Battle Quick-Suspend).

var route: String = "SHARED"          # SHARED / ROUTE_A / ROUTE_B
var current_mission_id: String = "M1"
var active_mission_id: String = "M1"
var is_side_or_sim: bool = false
var completed_missions: Array[String] = []
var mission_ranks: Dictionary = {}   # mission_id -> "S" / "A" / "B" (best earned rank)
var unlocked_side_ops: Array[String] = ["S1", "S2"]
var credits: int = 1200
var total_salvaged: int = 0
var ng_plus_count: int = 0
var ending_achieved: String = ""
var arena_best_wave: int = 0
var boss_rush_cleared: bool = false

var story_flags: Dictionary = {}
var unlocked_ribbons: Array[String] = []
var bnet_unlocked_vaults: Array[String] = []
var weapon_inventory: Array[String] = ["itp35", "vkeris", "sg12", "shockk", "petir01", "bayusmg"]
var leg_inventory: Array[String] = ["legs_biped", "legs_hover", "legs_heavy"]
var backpack_inventory: Array[String] = ["bp_standard", "bp_repair", "bp_salvage"]
var body_inventory: Array[String] = ["body_keris", "body_perahu", "body_besi", "body_kupu"]
var coating_inventory: Array[String] = ["COMPOSITE", "STEEL"]

# Persistent customizable Squad Roster (Dict of pilot_id -> config dict)
var squad_roster: Dictionary = {}
var unlocked_pilots: Array[String] = ["hadi", "nura", "surya", "meiling"]

# Optional mid-battle quick-suspend state loaded into BattleScene
var pending_quick_state: Dictionary = {}


func _ready() -> void:
	reset_new_campaign(false)


func reset_new_campaign(keep_ng_plus: bool = false) -> void:
	if not keep_ng_plus:
		ng_plus_count = 0
		bnet_unlocked_vaults.clear()
		unlocked_ribbons.clear()
		weapon_inventory = ["itp35", "vkeris", "sg12", "shockk", "petir01", "bayusmg", "helang_r35", "missile_pod"]
		leg_inventory = ["legs_biped", "legs_hover", "legs_heavy"]
		backpack_inventory = ["bp_standard", "bp_repair", "bp_salvage"]
		body_inventory = ["body_keris", "body_perahu", "body_besi", "body_kupu"]
		coating_inventory = ["COMPOSITE", "STEEL"]
		mission_ranks.clear()
		arena_best_wave = 0
		boss_rush_cleared = false
		credits = 1200
	else:
		ng_plus_count += 1
		credits += 1500
		for bp in ["bp_reactor", "bp_turbo"]:
			if not (bp in backpack_inventory):
				backpack_inventory.append(bp)
		for bk in ["body_perisai", "body_rimba", "body_meridian", "body_prime"]:
			if not (bk in body_inventory):
				body_inventory.append(bk)
		for ck in ["CERAMIC", "OBSIDIAN_HEX"]:
			if not (ck in coating_inventory):
				coating_inventory.append(ck)
		evaluate_ribbons()

	route = "SHARED"
	current_mission_id = "M1"
	active_mission_id = "M1"
	is_side_or_sim = false
	completed_missions.clear()
	unlocked_side_ops = ["S1", "S2"]
	total_salvaged = 0
	ending_achieved = ""
	story_flags.clear()
	pending_quick_state.clear()
	unlocked_pilots = ["hadi", "nura", "surya", "meiling"]
	_init_default_roster()


func _init_default_roster() -> void:
	squad_roster = {
		"hadi": {
			"id": "hadi", "pilot": "Lt. Hadi", "callsign": "ENGGANG-1", "mech": "Keris-01 Mk.II",
			"palette": "hadi", "portrait": "res://assets/portraits/portrait_hadi.png",
			"leg_class": "BIPED", "legs_key": "legs_biped", "body_key": "body_keris",
			"r_wpn": "itp35", "l_wpn": "vkeris", "shield": true, "backpack": "bp_standard", "repair": 1, "salvage_range": 1,
			"body_hp": 145, "arm_hp": 80, "leg_hp": 95, "armor": 12, "evade": 14,
			"max_ap": 12, "output": 100, "skills": ["over", "armb", "dtap", "ehold"],
			"proficiency": {"MELEE": 40, "ASSAULT": 40, "RAIL": 0, "MISSILE": 0, "EMP": 0}
		},
		"nura": {
			"id": "nura", "pilot": "Sgt. Nura", "callsign": "PELANDUK-2", "mech": "Perahu-H4 Custom",
			"palette": "nura", "portrait": "res://assets/portraits/portrait_nura.png",
			"leg_class": "HOVER", "legs_key": "legs_hover", "body_key": "body_perahu",
			"r_wpn": "sg12", "l_wpn": "shockk", "shield": false, "backpack": "bp_salvage", "repair": 2, "salvage_range": 2,
			"body_hp": 125, "arm_hp": 72, "leg_hp": 88, "armor": 10, "evade": 22,
			"max_ap": 12, "output": 95, "skills": ["seject", "dtap", "over"],
			"proficiency": {"MELEE": 90, "ASSAULT": 40, "RAIL": 0, "MISSILE": 0, "EMP": 0}
		},
		"surya": {
			"id": "surya", "pilot": "Cpl. Surya", "callsign": "HELANG-3", "mech": "Besi-IX Bastion",
			"palette": "surya", "portrait": "res://assets/portraits/portrait_surya.png",
			"leg_class": "HEAVY", "legs_key": "legs_heavy", "body_key": "body_besi",
			"r_wpn": "helang_r35", "l_wpn": "missile_pod", "shield": true, "backpack": "bp_reactor", "repair": 1, "salvage_range": 1,
			"body_hp": 165, "arm_hp": 88, "leg_hp": 115, "armor": 15, "evade": 8,
			"max_ap": 12, "output": 120, "skills": ["corep", "over", "ehold"],
			"proficiency": {"MELEE": 0, "ASSAULT": 0, "RAIL": 90, "MISSILE": 40, "EMP": 0}
		},
		"meiling": {
			"id": "meiling", "pilot": "Dr. Mei-Ling", "callsign": "BAYU-4", "mech": "Kupu-EW Survey",
			"palette": "meiling", "portrait": "res://assets/portraits/portrait_meiling.png",
			"leg_class": "BIPED", "legs_key": "legs_biped", "body_key": "body_kupu",
			"r_wpn": "petir01", "l_wpn": "bayusmg", "shield": false, "backpack": "bp_repair", "repair": 3, "salvage_range": 1,
			"body_hp": 118, "arm_hp": 70, "leg_hp": 86, "armor": 9, "evade": 18,
			"max_ap": 12, "output": 95, "skills": ["empsurge", "over"],
			"proficiency": {"MELEE": 0, "ASSAULT": 35, "RAIL": 0, "MISSILE": 0, "EMP": 90}
		},
		"iskandar": {
			"id": "iskandar", "pilot": "Capt. Iskandar", "callsign": "HARIMAU-5", "mech": "Perisai-IV Vanguard",
			"palette": "iskandar", "portrait": "res://assets/portraits/portrait_iskandar.png",
			"leg_class": "HEAVY", "legs_key": "legs_heavy", "body_key": "body_perisai",
			"r_wpn": "perisai_ac", "l_wpn": "vkeris", "shield": true, "backpack": "bp_reactor", "repair": 1, "salvage_range": 1,
			"body_hp": 175, "arm_hp": 94, "leg_hp": 120, "armor": 16, "evade": 10,
			"max_ap": 14, "output": 125, "skills": ["armb", "dtap", "ehold"],
			"proficiency": {"MELEE": 90, "ASSAULT": 180, "RAIL": 35, "MISSILE": 0, "EMP": 0}
		},
		"zaki": {
			"id": "zaki", "pilot": "Awang Zaki", "callsign": "RIMBA-6", "mech": "Rimba-S2 Canopy",
			"palette": "zaki", "portrait": "res://assets/portraits/portrait_zaki.png",
			"leg_class": "BIPED", "legs_key": "legs_biped", "body_key": "body_rimba",
			"r_wpn": "rimba_rail", "l_wpn": "bayusmg", "shield": false, "backpack": "bp_turbo", "repair": 0, "salvage_range": 1,
			"body_hp": 130, "arm_hp": 76, "leg_hp": 96, "armor": 11, "evade": 24,
			"max_ap": 14, "output": 105, "skills": ["legsw", "corep", "over"],
			"proficiency": {"MELEE": 35, "ASSAULT": 90, "RAIL": 180, "MISSILE": 0, "EMP": 35}
		},
	}


func get_deployable_pilots() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for pid in unlocked_pilots:
		if squad_roster.has(pid):
			_ensure_pilot_fields(squad_roster[pid])
			out.append(squad_roster[pid])
	return out


func _ensure_pilot_fields(p: Dictionary) -> void:
	if not p.has("backpack") or String(p["backpack"]).is_empty():
		p["backpack"] = "bp_standard"
	if not p.has("coating") or String(p["coating"]).is_empty():
		p["coating"] = "COMPOSITE"
	if not p.has("hex_shield"):
		var ch_cat := CampaignDatabase.get_chassis_catalog()
		var bk := String(p.get("body_key", "body_keris"))
		p["hex_shield"] = int(ch_cat.get(bk, ch_cat["body_keris"])["hex_shield"])
	if not p.has("tuned_hp"):
		p["tuned_hp"] = 0
	if not p.has("tuned_armor"):
		p["tuned_armor"] = 0
	if not p.has("tuned_output"):
		p["tuned_output"] = 0
	if not p.has("proficiency") or not (p["proficiency"] is Dictionary):
		p["proficiency"] = {"MELEE": 0, "ASSAULT": 0, "RAIL": 0, "MISSILE": 0, "EMP": 0}
	else:
		var prof: Dictionary = p["proficiency"]
		for k in CombatCalculator.PROFICIENCY_KEYS:
			if not prof.has(k):
				prof[k] = 0
	var custom_bodies := {
		"nura": "body_perahu", "surya": "body_besi", "meiling": "body_kupu",
		"iskandar": "body_perisai", "zaki": "body_rimba",
	}
	var pid := String(p.get("id", ""))
	if not bool(p.get("custom_body_chosen", false)) and custom_bodies.has(pid) and String(p.get("body_key", "body_keris")) == "body_keris":
		p["body_key"] = custom_bodies[pid]


func get_pilot_chassis(p: Dictionary) -> Dictionary:
	var cat := CampaignDatabase.get_chassis_catalog()
	var bk := String(p.get("body_key", "body_keris"))
	return cat.get(bk, cat["body_keris"])


func apply_chassis_to_pilot(p: Dictionary, body_key: String) -> bool:
	var cat := CampaignDatabase.get_chassis_catalog()
	if not cat.has(body_key):
		return false
	_ensure_pilot_fields(p)
	var ch: Dictionary = cat[body_key]
	p["body_key"] = body_key
	p["mech"] = String(ch["name"])
	p["body_hp"] = int(ch["body_hp"]) + int(p.get("tuned_hp", 0))
	p["armor"] = int(ch["armor"]) + int(p.get("tuned_armor", 0))
	p["output"] = int(ch["output"]) + int(p.get("tuned_output", 0))
	p["hex_shield"] = int(ch["hex_shield"])
	p["custom_body_chosen"] = true
	return true


func unlock_chassis(body_key: String) -> bool:
	var cat := CampaignDatabase.get_chassis_catalog()
	if not cat.has(body_key):
		return false
	if not (body_key in body_inventory):
		body_inventory.append(body_key)
		return true
	return false


func unlock_coating(coat_id: String) -> bool:
	var cat := CampaignDatabase.get_coating_catalog()
	if not cat.has(coat_id):
		return false
	if not (coat_id in coating_inventory):
		coating_inventory.append(coat_id)
		return true
	return false


func unlock_relic_weapon(wid: String) -> String:
	if wid.is_empty():
		return ""
	var wpns := CampaignDatabase.get_weapons()
	if not wpns.has(wid):
		return ""
	if not (wid in weapon_inventory):
		weapon_inventory.append(wid)
		var w: WeaponData = wpns[wid]
		return w.display_name
	return ""


func count_unlocked_relics() -> int:
	var n := 0
	for rid in CampaignDatabase.get_relic_weapon_ids():
		if rid in weapon_inventory:
			n += 1
	return n


func get_pilot_backpack(p: Dictionary) -> Dictionary:
	var bps := CampaignDatabase.get_backpacks()
	var bid := String(p.get("backpack", "bp_standard"))
	return bps.get(bid, bps["bp_standard"])


func calc_effective_output(p: Dictionary) -> int:
	var bp := get_pilot_backpack(p)
	return int(p["output"]) + int(bp["output_bonus"])


func calc_effective_max_ap(p: Dictionary) -> int:
	var bp := get_pilot_backpack(p)
	return mini(26, int(p["max_ap"]) + int(bp["ap_bonus"]))


func get_proficiency_rank(xp: int) -> Dictionary:
	return CombatCalculator.get_proficiency_rank(xp)


func add_weapon_xp(pilot_id: String, family: int, amount: int) -> bool:
	if not squad_roster.has(pilot_id):
		return false
	var p: Dictionary = squad_roster[pilot_id]
	_ensure_pilot_fields(p)
	var fkey := CombatCalculator.family_key(family)
	var prof: Dictionary = p["proficiency"]
	var old_xp: int = int(prof.get(fkey, 0))
	var old_letter: String = String(CombatCalculator.get_proficiency_rank(old_xp)["letter"])
	var new_xp: int = mini(999, old_xp + amount)
	prof[fkey] = new_xp
	var new_letter: String = String(CombatCalculator.get_proficiency_rank(new_xp)["letter"])
	return new_letter != old_letter


func get_ribbon_catalog() -> Array[Dictionary]:
	return [
		{"id": "FIRST_SIGNAL", "name": "Bandar First Responder", "desc": "Clear M1: Bandar Showcase."},
		{"id": "KAMPONG_GUARDIAN", "name": "Wawasan S-Rank Crest", "desc": "Earn an [S] Readiness Rank on any mission."},
		{"id": "GHOST_HIJACKER", "name": "Field Salvage Specialist", "desc": "Capture or Field Hijack an enemy frame."},
		{"id": "SALVAGE_BARON", "name": "Bengkel Master Salvager", "desc": "Salvage 5 or more intact frames total."},
		{"id": "BNET_CODEBREAKER", "name": "B-NET Cryptographer", "desc": "Decrypt 3 Arkib Perisai passcode vaults."},
		{"id": "ARCHIVIST_PRIME", "name": "Arkib Perisai Prime", "desc": "Decrypt all 7 B-NET passcode vaults."},
		{"id": "WEAPON_MASTER", "name": "Ace Marksman (Rank S)", "desc": "Reach Rank S Weapon Proficiency on any pilot."},
		{"id": "VR_CHAMPION", "name": "Simulasi Tempur Ace", "desc": "Clear 4 or more VR Combat Simulator trials."},
		{"id": "WAWASAN_HERO", "name": "Guardian of 2035", "desc": "Complete Act III & achieve a Campaign Ending."},
		{"id": "DUAL_DESTINY", "name": "Dual-Route Veteran", "desc": "Launch a New Game+ campaign."},
		{"id": "BENTENG_SURVIVOR", "name": "Operasi Benteng Legend", "desc": "Survive all 10 Waves of the Kampong Ayer Arena."},
		{"id": "JAGUH_CHAMPION", "name": "Cabaran Jaguh Champion", "desc": "Defeat all 4 Ace Bosses in Boss Rush."},
	]


func evaluate_ribbons() -> Array[String]:
	var newly: Array[String] = []
	var grant := func(rid: String) -> void:
		if not (rid in unlocked_ribbons):
			unlocked_ribbons.append(rid)
			newly.append(rid)
	if "M1" in completed_missions:
		grant.call("FIRST_SIGNAL")
	if count_s_ranks() >= 1:
		grant.call("KAMPONG_GUARDIAN")
	if total_salvaged >= 1:
		grant.call("GHOST_HIJACKER")
	if total_salvaged >= 5:
		grant.call("SALVAGE_BARON")
	if bnet_unlocked_vaults.size() >= 3:
		grant.call("BNET_CODEBREAKER")
	if bnet_unlocked_vaults.size() >= 7:
		grant.call("ARCHIVIST_PRIME")
	var has_s_prof := false
	for pid in squad_roster.keys():
		var prof: Variant = squad_roster[pid].get("proficiency", {})
		if prof is Dictionary:
			for xp in prof.values():
				if int(xp) >= 500:
					has_s_prof = true
					break
	if has_s_prof:
		grant.call("WEAPON_MASTER")
	var sim_cnt := 0
	for cid in completed_missions:
		if cid.begins_with("SIM"):
			sim_cnt += 1
	if sim_cnt >= 4:
		grant.call("VR_CHAMPION")
	if not ending_achieved.is_empty():
		grant.call("WAWASAN_HERO")
	if ng_plus_count >= 1:
		grant.call("DUAL_DESTINY")
	if arena_best_wave >= 10:
		grant.call("BENTENG_SURVIVOR")
	if boss_rush_cleared:
		grant.call("JAGUH_CHAMPION")
	return newly


func format_proficiency_line(prof: Dictionary) -> String:
	var parts: PackedStringArray = []
	var labels := {"MELEE": "MEL", "ASSAULT": "ASL", "RAIL": "RAL", "MISSILE": "MSL", "EMP": "EMP"}
	for k in CombatCalculator.PROFICIENCY_KEYS:
		var r: Dictionary = CombatCalculator.get_proficiency_rank(int(prof.get(k, 0)))
		parts.append("%s:%s" % [String(labels[k]), String(r["letter"])])
	return " ".join(parts)


func calc_loadout_weight(p: Dictionary) -> int:
	var wpns := CampaignDatabase.get_weapons()
	var ch := get_pilot_chassis(p)
	var w := int(ch["weight"])  # True modular Body Chassis weight (42 for Keris-01)
	if String(p["leg_class"]) == "HEAVY":
		w += 22
	elif String(p["leg_class"]) == "HOVER":
		w += 14
	else:
		w += 16
	var rw: WeaponData = wpns.get(String(p["r_wpn"]), null)
	if rw != null:
		w += rw.weight
	var lw: WeaponData = wpns.get(String(p["l_wpn"]), null)
	if lw != null:
		w += lw.weight
	if bool(p["shield"]):
		w += 8
	var bp := get_pilot_backpack(p)
	w += int(bp["weight"])
	return w


func select_route(chosen_route: String) -> void:
	route = chosen_route
	if chosen_route == "ROUTE_A":
		current_mission_id = "M5A"
		for s in ["S4", "S5"]:
			if not (s in unlocked_side_ops):
				unlocked_side_ops.append(s)
	else:
		current_mission_id = "M5B"
		for s in ["S3", "S6"]:
			if not (s in unlocked_side_ops):
				unlocked_side_ops.append(s)


func complete_mission(mission_id: String, rank: String, salvaged: int) -> void:
	var m := CampaignDatabase.get_mission(mission_id)
	var rank_bonus := 300 if rank == "S" else (150 if rank == "A" else 0)
	var diff := String(SaveMgr.settings.get("difficulty", "STANDARD"))
	var diff_mult := 1.5 if diff == "VETERAN" else (1.25 if diff == "ACE" else 1.0)
	credits += int(round(float(int(m["reward"]) + rank_bonus) * diff_mult)) + salvaged * 250
	total_salvaged += salvaged
	if not (mission_id in completed_missions):
		completed_missions.append(mission_id)
	record_mission_rank(mission_id, rank)
	evaluate_ribbons()

	var new_pilot := String(m.get("unlock_pilot", ""))
	if not new_pilot.is_empty() and not (new_pilot in unlocked_pilots):
		unlocked_pilots.append(new_pilot)
		if squad_roster.has(new_pilot):
			unlock_chassis(String(squad_roster[new_pilot].get("body_key", "")))

	if not is_side_or_sim:
		var nxt := String(m.get("next_id", ""))
		if not nxt.is_empty() and nxt != "ROUTE_SPLIT" and nxt != "FINALE_CHOICE":
			current_mission_id = nxt
		elif nxt == "ROUTE_SPLIT":
			current_mission_id = "ROUTE_SPLIT"
		elif nxt == "FINALE_CHOICE":
			current_mission_id = "FINALE_CHOICE"


func try_unlock_vault(code: String) -> Dictionary:
	var up := code.strip_edges().to_upper()
	for v in CampaignDatabase.get_bnet_vaults():
		if String(v["code"]) == up:
			if up in bnet_unlocked_vaults:
				return {"ok": false, "msg": "Vault [%s] already decrypted." % up}
			bnet_unlocked_vaults.append(up)
			match String(v["reward_type"]):
				"WEAPON":
					var wid := String(v["reward_id"])
					if not (wid in weapon_inventory):
						weapon_inventory.append(wid)
				"CREDITS":
					credits += int(v["reward_id"])
				"OUTPUT":
					for pid in squad_roster.keys():
						squad_roster[pid]["output"] = int(squad_roster[pid]["output"]) + int(v["reward_id"])
				"FLAG":
					story_flags[String(v["reward_id"])] = true
					if String(v["reward_id"]) == "vance_truce":
						credits += 800
					elif String(v["reward_id"]) == "choir_handshake":
						for pid in squad_roster.keys():
							squad_roster[pid]["max_ap"] = mini(24, int(squad_roster[pid]["max_ap"]) + 2)
				"SIDEOP":
					var sid := String(v["reward_id"])
					if not (sid in unlocked_side_ops):
						unlocked_side_ops.append(sid)
			evaluate_ribbons()
			return {"ok": true, "msg": "UNLOCKED: %s\n%s" % [String(v["name"]), String(v["desc"])]}
	return {"ok": false, "msg": "ACCESS DENIED: Invalid passcode [%s]." % up}


func record_mission_rank(mission_id: String, rank: String) -> void:
	var order := {"B": 1, "A": 2, "S": 3}
	var cur := String(mission_ranks.get(mission_id, ""))
	if int(order.get(rank, 0)) > int(order.get(cur, 0)):
		mission_ranks[mission_id] = rank


func count_s_ranks() -> int:
	var n := 0
	for r in mission_ranks.values():
		if String(r) == "S":
			n += 1
	return n


func to_save_dict() -> Dictionary:
	return {
		"version": 2,
		"route": route,
		"current_mission_id": current_mission_id,
		"completed_missions": completed_missions,
		"mission_ranks": mission_ranks,
		"unlocked_side_ops": unlocked_side_ops,
		"credits": credits,
		"total_salvaged": total_salvaged,
		"ng_plus_count": ng_plus_count,
		"ending_achieved": ending_achieved,
		"arena_best_wave": arena_best_wave,
		"boss_rush_cleared": boss_rush_cleared,
		"story_flags": story_flags,
		"unlocked_ribbons": unlocked_ribbons,
		"bnet_unlocked_vaults": bnet_unlocked_vaults,
		"weapon_inventory": weapon_inventory,
		"leg_inventory": leg_inventory,
		"backpack_inventory": backpack_inventory,
		"body_inventory": body_inventory,
		"coating_inventory": coating_inventory,
		"unlocked_pilots": unlocked_pilots,
		"squad_roster": squad_roster,
	}


func from_save_dict(d: Dictionary) -> void:
	route = String(d.get("route", "SHARED"))
	current_mission_id = String(d.get("current_mission_id", "M1"))
	completed_missions.clear()
	for x in d.get("completed_missions", []): completed_missions.append(String(x))
	var mr: Variant = d.get("mission_ranks", {})
	mission_ranks = mr.duplicate(true) if mr is Dictionary else {}
	unlocked_side_ops.clear()
	for x in d.get("unlocked_side_ops", ["S1", "S2"]): unlocked_side_ops.append(String(x))
	credits = int(d.get("credits", 1200))
	total_salvaged = int(d.get("total_salvaged", 0))
	ng_plus_count = int(d.get("ng_plus_count", 0))
	ending_achieved = String(d.get("ending_achieved", ""))
	arena_best_wave = int(d.get("arena_best_wave", 0))
	boss_rush_cleared = bool(d.get("boss_rush_cleared", false))
	story_flags = d.get("story_flags", {}).duplicate(true)
	unlocked_ribbons.clear()
	for x in d.get("unlocked_ribbons", []): unlocked_ribbons.append(String(x))
	bnet_unlocked_vaults.clear()
	for x in d.get("bnet_unlocked_vaults", []): bnet_unlocked_vaults.append(String(x))
	weapon_inventory.clear()
	for x in d.get("weapon_inventory", ["itp35", "vkeris"]): weapon_inventory.append(String(x))
	leg_inventory.clear()
	for x in d.get("leg_inventory", ["legs_biped", "legs_hover", "legs_heavy"]): leg_inventory.append(String(x))
	backpack_inventory.clear()
	for x in d.get("backpack_inventory", ["bp_standard", "bp_repair", "bp_salvage"]): backpack_inventory.append(String(x))
	body_inventory.clear()
	for x in d.get("body_inventory", ["body_keris", "body_perahu", "body_besi", "body_kupu"]): body_inventory.append(String(x))
	coating_inventory.clear()
	for x in d.get("coating_inventory", ["COMPOSITE", "STEEL"]): coating_inventory.append(String(x))
	unlocked_pilots.clear()
	for x in d.get("unlocked_pilots", ["hadi", "nura", "surya", "meiling"]): unlocked_pilots.append(String(x))
	var sr: Variant = d.get("squad_roster", {})
	if sr is Dictionary and not sr.is_empty():
		squad_roster = sr.duplicate(true)
		for pid in squad_roster.keys():
			_ensure_pilot_fields(squad_roster[pid])
	else:
		_init_default_roster()
