extends Node
## Headless Automated Verification Suite for Misi Wawasan 2035 — Phase 3 Vertical Slice.
## Run via: godot44 --headless --path game res://tests/test_vertical_slice.tscn

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if cond:
		print("  [PASS] ", msg)
	else:
		push_error("  [FAIL] " + msg)
		_failures.append(msg)


func _ready() -> void:
	print("=== MISI WAWASAN 2035 — PHASE 3 VERTICAL SLICE VERIFICATION ===")

	# 1. Boot the actual main_battle.tscn scene on Mission 2 (Cyber-Kampong Ayer)
	GameState.reset_new_campaign(false)
	GameState.active_mission_id = "M2"
	var packed: PackedScene = load("res://scenes/main_battle.tscn")
	_assert(packed != null, "main_battle.tscn loads cleanly")
	var battle: BattleScene = packed.instantiate()
	add_child(battle)

	# 2. Verify all 7 Mission 2 units spawned (4 Squad Enggang + 3 Hantu Isyarat)
	_assert(battle.units.size() == 7, "Spawned 7 units (4 Squad Enggang + 3 Hantu Isyarat)")
	var hadi: MechUnit = battle.units[0]
	var nura: MechUnit = battle.units[1]
	var meiling: MechUnit = battle.units[3]
	var monolith: MechUnit = battle.units[6]

	# 3. Verify Counter-Attack Distance AP Bands + EMP Jam penalty
	_assert(CombatCalculator.get_counter_ap_cost(1, false) == 3, "Counter AP @ dist 1 == 3 AP")
	_assert(CombatCalculator.get_counter_ap_cost(2, false) == 3, "Counter AP @ dist 2 == 3 AP")
	_assert(CombatCalculator.get_counter_ap_cost(3, false) == 2, "Counter AP @ dist 3 == 2 AP")
	_assert(CombatCalculator.get_counter_ap_cost(4, false) == 2, "Counter AP @ dist 4 == 2 AP")
	_assert(CombatCalculator.get_counter_ap_cost(5, false) == 1, "Counter AP @ dist 5 == 1 AP")
	_assert(CombatCalculator.get_counter_ap_cost(2, true) == 5, "Counter AP @ dist 2 + EMP_JAM == 5 AP")

	# 4. Verify Hover vs Biped vs Heavy Water Mobility on Cyber-Kampong Ayer
	var water_cost_hover := battle.grid.get_move_cost(Vector2i(4, 4), Vector2i(5, 4), "HOVER", false)
	var water_cost_biped := battle.grid.get_move_cost(Vector2i(4, 4), Vector2i(5, 4), "BIPED", false)
	var water_cost_heavy := battle.grid.get_move_cost(Vector2i(4, 4), Vector2i(5, 4), "HEAVY", false)
	_assert(water_cost_hover == 1 and water_cost_biped == 2 and water_cost_heavy == 3,
		"Water move costs: Hover(1) < Biped(2) < Heavy(3)")

	# 5. Verify EMP 2x Damage vs Hex Shield + Rain Boost + AP Drain
	var prev_hex := monolith.hex_shield_hp
	var rng := RandomNumberGenerator.new()
	rng.seed = 999
	meiling.grid_pos = Vector2i(6, 5)
	var emp_res := CombatCalculator.resolve_attack(meiling, monolith, meiling.r_weapon, battle.grid, rng)
	_assert(monolith.hex_shield_hp < prev_hex and bool(emp_res["hex_shattered"]),
		"Petir-01 EMP in Tropical Rain shatters 70 HP Hex Shield cleanly")
	_assert(int(emp_res["ap_drained"]) >= 4 and monolith.emp_jam_turns >= 1,
		"EMP drains target AP (%d AP) and inflicts EMP_JAM" % int(emp_res["ap_drained"]))

	# 6. Verify Part Destruction disables arm weapon & cripples legs
	var wpns_before := hadi.get_available_weapons().size()
	hadi.parts["r_arm"]["hp"] = 0
	_assert(hadi.get_available_weapons().size() == wpns_before - 1,
		"Destroying R-Arm disables R-Arm weapon immediately")
	hadi.parts["legs"]["hp"] = 0
	var crippled_reach := battle.grid.compute_reachable(hadi.grid_pos, 12, hadi.leg_class, true, {})
	_assert(crippled_reach.size() <= 5, "Broken Legs cripple movement range to max 1 step")

	# 7. Verify Forced Ejection & Salvage/Field Capture eligibility
	var echo: MechUnit = battle.units[4]
	echo.pilot_ejected = true
	nura.grid_pos = echo.grid_pos + Vector2i(0, 2)
	var cap_list := battle._find_capturable_frames(nura)
	_assert(cap_list.size() == 1 and cap_list[0] == echo,
		"Nura's Salvage Pack detects ejected enemy frame within range 2 for Field Capture")

	# 8. Verify all 16 pixelfx VFX sheets load via VfxMgr autoload
	var loaded_vfx := 0
	for k in VfxMgr.VFX_MAP.keys():
		var sf := VfxMgr.get_sprite_frames(k)
		if sf != null and sf.get_frame_count("play") > 0:
			loaded_vfx += 1
	_assert(loaded_vfx == 16, "All 16 pixelfx VFX sprite sheets + JSON atlases loaded (%d/16)" % loaded_vfx)

	# 9. Verify Tactical AI speed (<25 ms; H700 budget)
	var t0 := Time.get_ticks_usec()
	var plan := TacticalAI.choose_action(monolith, [monolith], [hadi, nura, meiling], battle.grid, {})
	var elapsed_ms := float(Time.get_ticks_usec() - t0) / 1000.0
	_assert(plan.has("move_to") and elapsed_ms < 25.0, "TacticalAI evaluated cleanly in %.2f ms" % elapsed_ms)

	# 10. Verify Memory Footprint (<300 MB H700 Hard Ceiling!)
	var static_mb := Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	var rss_mb := _read_linux_rss_mb()
	print("  [PERF] Godot Static Mem: %.1f MB | Process VmRSS: %.1f MB (Limit: <300 MB)" % [static_mb, rss_mb])
	_assert(static_mb < 150.0, "Godot static memory %.1f MB < 150 MB" % static_mb)
	if rss_mb > 0.0:
		_assert(rss_mb < 300.0, "Total Linux process VmRSS %.1f MB < 300 MB H700 ceiling" % rss_mb)

	battle.free()

	if _failures.is_empty():
		print("=== ALL PHASE 3 VERIFICATION CHECKS PASSED! ===")
		get_tree().quit(0)
	else:
		print("=== FAILED CHECKS: %d ===" % _failures.size())
		get_tree().quit(1)


func _read_linux_rss_mb() -> float:
	var out: Array = []
	var code := OS.execute("ps", ["-o", "rss=", "-p", str(OS.get_process_id())], out)
	if code == 0 and not out.is_empty():
		var s := String(out[0]).strip_edges()
		if s.is_valid_float():
			return float(s) / 1024.0
	return -1.0
