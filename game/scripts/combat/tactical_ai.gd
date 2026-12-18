class_name TacticalAI
extends RefCounted
## H700-optimized deterministic Utility Scorer (<8 ms per unit on ARM Cortex-A53).

static func choose_action(
	unit: MechUnit, allies: Array[MechUnit], enemies: Array[MechUnit],
	grid: TacticalGrid, occupied: Dictionary
) -> Dictionary:
	var reachable := grid.compute_reachable(
		unit.grid_pos, unit.current_ap, unit.leg_class, unit.is_part_broken("legs"), occupied
	)
	var weapons := unit.get_available_weapons()
	var best_score: float = -99999.0
	var best_plan: Dictionary = {"move_to": unit.grid_pos, "target": null, "weapon": null}

	var saved_pos := unit.grid_pos
	for tile in reachable.keys():
		var move_cost: int = reachable[tile]
		var rem_ap := unit.current_ap - move_cost
		var cover := grid.get_cover_bonuses(tile)
		var elev := grid.get_elevation(tile)
		var base_tile_score := float(cover["def"]) * 25.0 + float(cover["eva"]) * 0.4 + float(elev) * 4.0
		if grid.is_relay_tile(tile):
			base_tile_score += 8.0
		# Avoid parking directly adjacent to volatile Belait Hydrogen Pipelines!
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if grid.is_pipeline(tile + d):
				base_tile_score -= 14.0
				break

		# Move closer to nearest living hostile if no attack is possible
		var nearest_dist := 999
		for e in enemies:
			if e.is_active_combatant() and e.faction != unit.faction:
				nearest_dist = mini(nearest_dist, CombatCalculator.manhattan(tile, e.grid_pos))
		var approach_score := base_tile_score - float(nearest_dist) * 3.5
		if approach_score > best_score:
			best_score = approach_score
			best_plan = {"move_to": tile, "target": null, "weapon": null}

		# Evaluate attacks from this candidate tile (actively rewards Side +10 / Rear +20 flanking!)
		unit.grid_pos = tile
		for w in weapons:
			if rem_ap < w.ap_cost:
				continue
			for target in enemies:
				if not target.is_active_combatant() or target.faction == unit.faction:
					continue
				var dist := CombatCalculator.manhattan(tile, target.grid_pos)
				if dist < w.min_range or dist > w.max_range:
					continue
				var prev := CombatCalculator.preview_exchange(unit, target, w, grid)
				var exp_dmg := float(prev["est_per_hit"] * prev["hits"]) * (float(prev["hit_pct"]) / 100.0)
				var flank_bonus := float(prev["flank_mod"]) * 0.75
				var kill_bonus := 60.0 if exp_dmg >= float(target.parts["body"]["hp"]) else 0.0
				var convoy_bonus := 14.0 if target.is_convoy else 0.0
				var counter_pen := 18.0 if bool(prev["can_counter"]) else 0.0
				var low_ap_bonus := 12.0 if not bool(prev["can_counter"]) else 0.0
				var score := base_tile_score + exp_dmg * 1.15 + flank_bonus + kill_bonus + convoy_bonus + low_ap_bonus - counter_pen
				if score > best_score:
					best_score = score
					best_plan = {"move_to": tile, "target": target, "weapon": w}

	unit.grid_pos = saved_pos
	return best_plan
