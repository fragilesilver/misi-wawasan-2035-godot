class_name CombatCalculator
extends RefCounted
## Pure clean-room implementation of Phase 1.6 Battle System formulas.
## Deterministic per RNG stream; zero UI dependencies so headless unit tests run directly.

const COATING_MATRIX: Dictionary = {
	"COMPOSITE": {0: 1.00, 1: 1.00, 2: 1.00, 3: 1.00},
	"STEEL":     {0: 1.00, 1: 1.00, 2: 0.75, 3: 1.25},
	"CERAMIC":   {0: 1.25, 1: 0.75, 2: 1.00, 3: 1.00},
	"OBSIDIAN_HEX": {0: 1.00, 1: 0.70, 2: 0.70, 3: 1.50},
}

const PROFICIENCY_KEYS: Array[String] = ["MELEE", "ASSAULT", "RAIL", "MISSILE", "EMP"]


static func family_key(family: int) -> String:
	if family >= 0 and family < PROFICIENCY_KEYS.size():
		return PROFICIENCY_KEYS[family]
	return "ASSAULT"


static func get_proficiency_rank(xp: int) -> Dictionary:
	if xp >= 500:
		return {"letter": "S", "acc_bonus": 15, "skill_bonus": 0.10}
	if xp >= 320:
		return {"letter": "A", "acc_bonus": 12, "skill_bonus": 0.08}
	if xp >= 180:
		return {"letter": "B", "acc_bonus": 9, "skill_bonus": 0.06}
	if xp >= 90:
		return {"letter": "C", "acc_bonus": 6, "skill_bonus": 0.04}
	if xp >= 35:
		return {"letter": "D", "acc_bonus": 3, "skill_bonus": 0.02}
	return {"letter": "E", "acc_bonus": 0, "skill_bonus": 0.0}


static func get_unit_proficiency(unit: MechUnit, family: int) -> Dictionary:
	var fkey := family_key(family)
	var xp: int = int(unit.proficiency.get(fkey, 0))
	return get_proficiency_rank(xp)


static func manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


static func get_counter_ap_cost(dist: int, emp_jammed: bool) -> int:
	var base := 1
	if dist <= 2:
		base = 3
	elif dist <= 4:
		base = 2
	return base + (2 if emp_jammed else 0)


static func get_flank_bonus(attacker_pos: Vector2i, defender_pos: Vector2i, defender_facing: Vector2i) -> int:
	var to_attacker := attacker_pos - defender_pos
	var dot := to_attacker.x * defender_facing.x + to_attacker.y * defender_facing.y
	if dot < 0:
		return 20  # Rear attack!
	elif dot == 0:
		return 10  # Side flank
	return 0       # Front arc


static func get_weather_damage_mult(dtype: int, weather: String) -> float:
	if weather == "RAIN":
		if dtype == WeaponData.DamageType.EMP:
			return 1.20
		if dtype == WeaponData.DamageType.THERMAL:
			return 0.85
	return 1.0


static func get_coating_mult(coating: String, dtype: int, hex_active: bool) -> float:
	if coating == "OBSIDIAN_HEX" and not hex_active and dtype != WeaponData.DamageType.EMP:
		return 1.0
	var row: Dictionary = COATING_MATRIX.get(coating, COATING_MATRIX["COMPOSITE"])
	return float(row.get(dtype, 1.0))


static func calc_hit_chance(
	attacker: MechUnit, defender: MechUnit, weapon: WeaponData,
	atk_elev: int, def_elev: int, def_cover: Dictionary, weather: String
) -> int:
	var dist := manhattan(attacker.grid_pos, defender.grid_pos)
	var elev_mod := clampi((atk_elev - def_elev) * 5, -15, 15)
	var flank_mod := get_flank_bonus(attacker.grid_pos, defender.grid_pos, defender.facing)
	var weather_mod := 0
	if weather == "RAIN" and dist > 4:
		weather_mod = -10
	elif weather == "MIST" and dist > 3:
		weather_mod = -20
	elif weather == "GALE" and dist > 3:
		if weapon.family == WeaponData.Family.MISSILE:
			weather_mod = -15
		elif weapon.family == WeaponData.Family.RAIL:
			weather_mod = -10

	var target_evade := 0
	if not defender.is_part_broken("legs") and not defender.pilot_ejected:
		target_evade = defender.base_evade + int(def_cover.get("eva", 0)) + (5 if defender.is_lightweight() else 0)

	var prof_acc: int = int(get_unit_proficiency(attacker, int(weapon.family))["acc_bonus"])
	var acc := weapon.base_accuracy + prof_acc + elev_mod + flank_mod + weather_mod - target_evade
	return clampi(acc, 5, 99)


static func preview_exchange(
	attacker: MechUnit, defender: MechUnit, weapon: WeaponData,
	grid: TacticalGrid
) -> Dictionary:
	var dist := manhattan(attacker.grid_pos, defender.grid_pos)
	var atk_elev := grid.get_elevation(attacker.grid_pos)
	var def_elev := grid.get_elevation(defender.grid_pos)
	var def_cover := grid.get_cover_bonuses(defender.grid_pos)
	var hit_pct := calc_hit_chance(attacker, defender, weapon, atk_elev, def_elev, def_cover, grid.weather)

	var c_mult := get_coating_mult(defender.coating, weapon.damage_type, defender.hex_shield_hp > 0)
	var w_mult := get_weather_damage_mult(weapon.damage_type, grid.weather)
	var est_per_hit := maxi(1, int(floor(float(weapon.power_per_hit) * c_mult * w_mult - float(defender.parts["body"]["armor"]))))

	var counter_wpn := defender.get_best_counter_weapon(dist)
	var counter_ap := get_counter_ap_cost(dist, defender.emp_jam_turns > 0)
	var can_counter := defender.is_active_combatant() and counter_wpn != null and defender.current_ap >= counter_ap

	return {
		"hit_pct": hit_pct,
		"est_per_hit": est_per_hit,
		"hits": weapon.hits,
		"elev_mod": clampi((atk_elev - def_elev) * 5, -15, 15),
		"flank_mod": get_flank_bonus(attacker.grid_pos, defender.grid_pos, defender.facing),
		"can_counter": can_counter,
		"counter_ap": counter_ap,
		"counter_weapon": counter_wpn,
		"shield_chance": 55 if (defender.has_active_shield() and get_flank_bonus(attacker.grid_pos, defender.grid_pos, defender.facing) < 20) else 0,
	}


static func resolve_attack(
	attacker: MechUnit, defender: MechUnit, weapon: WeaponData,
	grid: TacticalGrid, rng: RandomNumberGenerator, is_counter: bool = false
) -> Dictionary:
	var atk_elev := grid.get_elevation(attacker.grid_pos)
	var def_elev := grid.get_elevation(defender.grid_pos)
	var def_cover := grid.get_cover_bonuses(defender.grid_pos)
	var hit_pct := calc_hit_chance(attacker, defender, weapon, atk_elev, def_elev, def_cover, grid.weather)
	var flank_mod := get_flank_bonus(attacker.grid_pos, defender.grid_pos, defender.facing)

	# 1. Sequential Offensive Skill Chain Roll (max 3 links, -5% damping per link)
	var triggered_skills: Array[SkillData] = []
	var triggered_names: Array[String] = []
	var defensive_names: Array[String] = []
	var forced_part: String = ""
	var skill_dmg_mult: float = 1.0
	var extra_burst: bool = false
	var shock_eject_active: bool = false
	var emp_surge_active: bool = false
	var hex_breaker_active: bool = false
	var eagle_eye_active: bool = false
	var keris_flurry_active: bool = false
	var ap_siphon_active: bool = false
	var ap_refund: int = 0

	var prof_skill_bonus: float = float(get_unit_proficiency(attacker, int(weapon.family))["skill_bonus"])
	for sk in attacker.skills:
		if not sk.offensive or triggered_skills.size() >= 3:
			continue
		if not sk.allowed_families.is_empty() and not (int(weapon.family) in sk.allowed_families):
			continue
		if sk.kind == SkillData.Kind.FIRST_STRIKE and (is_counter or attacker.current_ap < 4):
			continue
		var rate := maxf(0.05, sk.trigger_rate + prof_skill_bonus - float(triggered_skills.size()) * 0.05)
		if rng.randf() < rate:
			triggered_skills.append(sk)
			triggered_names.append(sk.display_name)
			skill_dmg_mult *= sk.dmg_mult
			match sk.kind:
				SkillData.Kind.TARGET_ARM:
					forced_part = "r_arm" if not defender.is_part_broken("r_arm") else "l_arm"
				SkillData.Kind.TARGET_LEG:
					forced_part = "legs"
				SkillData.Kind.TARGET_BODY:
					forced_part = "body"
				SkillData.Kind.DOUBLE_TAP:
					extra_burst = true
				SkillData.Kind.OVERCLOCK:
					ap_refund += 3
				SkillData.Kind.SHOCK_EJECT:
					shock_eject_active = true
				SkillData.Kind.EMP_SURGE:
					emp_surge_active = true
				SkillData.Kind.FIRST_STRIKE:
					hit_pct = mini(99, hit_pct + 20)
				SkillData.Kind.HEX_BREAKER:
					hex_breaker_active = true
				SkillData.Kind.EAGLE_EYE:
					eagle_eye_active = true
					hit_pct = mini(99, hit_pct + 20)
				SkillData.Kind.KERIS_FLURRY:
					keris_flurry_active = true
					extra_burst = true
				SkillData.Kind.AP_SIPHON:
					ap_siphon_active = true

	# Counter Surge (Defensive skill triggered when executing a counter-attack)
	if is_counter:
		for csk in attacker.skills:
			if csk.kind == SkillData.Kind.COUNTER_SURGE and rng.randf() < csk.trigger_rate:
				ap_refund += 2
				triggered_names.append(csk.display_name)
				break

	# 1b. Defender Passive / Defensive Skill Roll (Aegis Brace / Shield Brace)
	var brace_mult: float = 1.0
	var forced_shield: bool = false
	for dsk in defender.skills:
		if dsk.offensive:
			continue
		if dsk.kind == SkillData.Kind.AEGIS_BRACE and rng.randf() < dsk.trigger_rate:
			brace_mult = minf(brace_mult, 0.65)
			defensive_names.append(dsk.display_name)
		elif dsk.kind == SkillData.Kind.SHIELD_BRACE and defender.has_active_shield() and flank_mod < 20 and rng.randf() < dsk.trigger_rate:
			forced_shield = true
			defensive_names.append(dsk.display_name)

	var guaranteed_hit := (not forced_part.is_empty()) or eagle_eye_active
	var total_shots := weapon.hits * (2 if extra_burst else 1)
	var w_mult := get_weather_damage_mult(weapon.damage_type, grid.weather)

	var hit_events: Array[Dictionary] = []
	var broken_parts: Array[String] = []
	var hex_shattered: bool = false
	var total_damage: int = 0
	var total_ap_drained: int = 0

	for _i in range(total_shots):
		if not defender.is_alive():
			break
		var did_hit := guaranteed_hit or (rng.randi_range(1, 100) <= hit_pct)
		if not did_hit:
			hit_events.append({"hit": false, "dmg": 0, "part": "", "shielded": false, "hex_hit": false})
			continue

		# Hex Energy Shield soak (EMP deals 2x; HEX BREAKER deals 2.2x with any weapon!)
		if defender.hex_shield_hp > 0:
			var hex_mult := 2.0 if weapon.damage_type == WeaponData.DamageType.EMP else 1.0
			if hex_breaker_active:
				hex_mult = maxf(hex_mult, 2.2)
			var hex_dmg := maxi(1, int(round(float(weapon.power_per_hit) * skill_dmg_mult * w_mult * hex_mult * brace_mult)))
			defender.hex_shield_hp = maxi(0, defender.hex_shield_hp - hex_dmg)
			total_damage += hex_dmg
			var broke_hex := defender.hex_shield_hp == 0
			if broke_hex:
				hex_shattered = true
			hit_events.append({"hit": true, "dmg": hex_dmg, "part": "hex_shield", "shielded": false, "hex_hit": true, "hex_shattered": broke_hex})
			continue

		# Choose target hit location
		var part_key := forced_part
		if part_key.is_empty() or defender.is_part_broken(part_key):
			part_key = _pick_intact_part(defender, rng)

		var c_mult := get_coating_mult(defender.coating, weapon.damage_type, false)
		var raw_dmg := float(weapon.power_per_hit) * skill_dmg_mult * w_mult * c_mult * brace_mult

		# Physical Shield Intercept check (bypassed from Rear flank)
		var shielded := false
		if defender.has_active_shield() and flank_mod < 20 and (forced_shield or not guaranteed_hit):
			if forced_shield or rng.randf() < 0.55:
				shielded = true
				part_key = "l_arm"
				var base_mit := defender.shield_mitigation + (0.25 if forced_shield else 0.0)
				var mit := clampf(base_mit * (0.5 if weapon.damage_type == WeaponData.DamageType.IMPACT else 1.0), 0.1, 0.75)
				raw_dmg *= (1.0 - mit)

		var part_dict: Dictionary = defender.parts[part_key]
		var defense := float(part_dict["armor"]) * (1.0 + float(def_cover.get("def", 0.0)))
		var final_dmg := maxi(1, int(floor(raw_dmg - defense)))

		var prev_hp: int = part_dict["hp"]
		var new_hp := maxi(0, prev_hp - final_dmg)
		var excess := maxi(0, final_dmg - prev_hp)
		part_dict["hp"] = new_hp
		total_damage += final_dmg

		# Emergency Hold defensive skill check on lethal body blow
		if part_key == "body" and new_hp == 0 and not defender.emergency_hold_used:
			for dsk in defender.skills:
				if dsk.kind == SkillData.Kind.EMERGENCY_HOLD and rng.randf() < dsk.trigger_rate:
					part_dict["hp"] = 1
					defender.emergency_hold_used = true
					defensive_names.append(dsk.display_name)
					break

		var just_broke := (prev_hp > 0 and int(part_dict["hp"]) == 0)
		if just_broke and part_key != "body":
			broken_parts.append(part_key)
			# 30% excess overdamage bleeds into Body
			if excess > 0 and int(defender.parts["body"]["hp"]) > 1:
				var bleed := int(floor(float(excess) * 0.30))
				defender.parts["body"]["hp"] = maxi(1, int(defender.parts["body"]["hp"]) - bleed)

		hit_events.append({
			"hit": true, "dmg": final_dmg, "part": part_key,
			"shielded": shielded, "hex_hit": false, "part_broke": just_broke
		})

	# EMP AP Drain & Jamming + AP Siphon skill (respects Bayu Turbo Pack emp_resist!)
	if (weapon.ap_drain > 0 or ap_siphon_active) and total_damage > 0 and defender.is_alive():
		var drain := 0
		if weapon.ap_drain > 0:
			drain += weapon.ap_drain * (2 if emp_surge_active else 1) + (1 if grid.weather == "RAIN" else 0)
			if not defender.emp_resist:
				defender.emp_jam_turns = maxi(defender.emp_jam_turns, 1)
		if ap_siphon_active:
			drain += 2
			ap_refund += 2
		var before_ap := defender.current_ap
		defender.current_ap = maxi(0, defender.current_ap - drain)
		total_ap_drained = before_ap - defender.current_ap

	# Forced Pilot Ejection check (Enemy non-boss frames only when still alive)
	var ejected_now := false
	if defender.is_active_combatant() and defender.team == MechUnit.Team.ENEMY:
		var body_pct := float(defender.parts["body"]["hp"]) / maxf(1.0, float(defender.parts["body"]["max_hp"]))
		var eject_chance := weapon.eject_bonus + (0.20 if keris_flurry_active else 0.0)
		if shock_eject_active and (not broken_parts.is_empty() or body_pct < 0.55):
			eject_chance += 0.65
		if broken_parts.size() >= 1 and body_pct < 0.45:
			eject_chance += 0.30
		if eject_chance > 0.0 and total_damage > 0 and rng.randf() < clampf(eject_chance, 0.0, 0.90):
			defender.pilot_ejected = true
			defender.ejected_countdown = 2
			defender.current_ap = 0
			ejected_now = true

	if int(defender.parts["body"]["hp"]) <= 0:
		defender.destroyed = true

	if ap_refund > 0 and attacker.is_alive():
		attacker.current_ap = mini(attacker.max_ap + 4, attacker.current_ap + ap_refund)

	return {
		"triggered_skills": triggered_names,
		"defensive_skills": defensive_names,
		"hit_events": hit_events,
		"broken_parts": broken_parts,
		"hex_shattered": hex_shattered,
		"total_damage": total_damage,
		"ap_drained": total_ap_drained,
		"ap_refund": ap_refund,
		"pilot_ejected": ejected_now,
		"target_destroyed": defender.destroyed,
	}


static func find_link_supporter(
	attacker: MechUnit, defender: MechUnit, all_units: Array[MechUnit]
) -> Dictionary:
	var best_u: MechUnit = null
	var best_w: WeaponData = null
	var best_d := 999
	for u in all_units:
		if u == attacker or u.team != attacker.team or u.is_convoy or not u.is_active_combatant():
			continue
		if u.current_ap < 3:
			continue
		var d := manhattan(u.grid_pos, defender.grid_pos)
		var w := u.get_best_counter_weapon(d)
		if w != null and d < best_d:
			best_d = d
			best_u = u
			best_w = w
	if best_u == null:
		return {}
	return {"unit": best_u, "weapon": best_w}


static func resolve_link_support(
	supporter: MechUnit, defender: MechUnit, weapon: WeaponData,
	grid: TacticalGrid, rng: RandomNumberGenerator
) -> Dictionary:
	if not defender.is_alive() or not supporter.is_active_combatant() or supporter.current_ap < 2:
		return {"total_damage": 0, "hex_shattered": false, "target_destroyed": false}
	supporter.current_ap = maxi(0, supporter.current_ap - 2)
	var atk_elev := grid.get_elevation(supporter.grid_pos)
	var def_elev := grid.get_elevation(defender.grid_pos)
	var def_cover := grid.get_cover_bonuses(defender.grid_pos)
	var hit_pct := mini(99, calc_hit_chance(supporter, defender, weapon, atk_elev, def_elev, def_cover, grid.weather) + 10)
	var w_mult := get_weather_damage_mult(weapon.damage_type, grid.weather)
	var total_dmg := 0
	var hex_shattered := false
	var shots := maxi(1, mini(weapon.hits, 3))
	for _i in range(shots):
		if not defender.is_alive():
			break
		if rng.randi_range(1, 100) > hit_pct:
			continue
		if defender.hex_shield_hp > 0:
			var hm := 2.0 if weapon.damage_type == WeaponData.DamageType.EMP else 1.0
			var hd := maxi(1, int(round(float(weapon.power_per_hit) * 0.65 * w_mult * hm)))
			defender.hex_shield_hp = maxi(0, defender.hex_shield_hp - hd)
			total_dmg += hd
			if defender.hex_shield_hp == 0:
				hex_shattered = true
			continue
		var part_key := _pick_intact_part(defender, rng)
		var c_mult := get_coating_mult(defender.coating, weapon.damage_type, false)
		var part_dict: Dictionary = defender.parts[part_key]
		var defense := float(part_dict["armor"]) * (1.0 + float(def_cover.get("def", 0.0)))
		var dmg := maxi(1, int(floor(float(weapon.power_per_hit) * 0.65 * w_mult * c_mult - defense)))
		part_dict["hp"] = maxi(0, int(part_dict["hp"]) - dmg)
		total_dmg += dmg
	if int(defender.parts["body"]["hp"]) <= 0:
		defender.destroyed = true
	return {
		"supporter": supporter.callsign,
		"weapon": weapon.display_name,
		"total_damage": total_dmg,
		"hex_shattered": hex_shattered,
		"target_destroyed": defender.destroyed,
	}


static func _pick_intact_part(defender: MechUnit, rng: RandomNumberGenerator) -> String:
	var weights := {"body": 40, "l_arm": 20, "r_arm": 20, "legs": 20}
	var pool: Array[String] = []
	var total := 0
	for k in weights.keys():
		if not defender.is_part_broken(k):
			pool.append(k)
			total += int(weights[k])
	if pool.is_empty():
		return "body"
	var roll := rng.randi_range(1, total)
	var acc := 0
	for k in pool:
		acc += int(weights[k])
		if roll <= acc:
			return k
	return "body"
