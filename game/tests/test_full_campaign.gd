extends Node
## Phase 4 Full Campaign End-to-End Verification Suite.
## Tests: All 5 Scenes, All 33 Missions, All 4 Brunei Districts, Belait Pipeline Blast,
## Route A/B Split, B-NET Passcode Vaults, 10-Slot Save/Load, Mid-Battle Quick-Suspend, and RAM < 300 MB.

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if cond:
		print("  [PASS] ", msg)
	else:
		push_error("  [FAIL] " + msg)
		_failures.append(msg)


func _ready() -> void:
	print("=== MISI WAWASAN 2035 — PHASE 4 FULL CAMPAIGN VERIFICATION ===")

	# 1. Verify CampaignDatabase completeness (23 Main + 7 Side + 3 Sim = 33 missions)
	var all_m := CampaignDatabase.get_all_missions()
	_assert(all_m.size() == 33, "CampaignDatabase contains all 33 missions (23 Main + 7 Side + 3 Sim)")

	# 2. Boot TitleScreen, CampaignHub, HangarScreen, BNetTerminal cleanly
	for s_key in ["title", "hub", "hangar", "bnet"]:
		var ps: PackedScene = load(SceneRouter.SCENES[s_key])
		_assert(ps != null, "Scene [%s] loads cleanly" % s_key)
		var inst := ps.instantiate()
		add_child(inst)
		inst.free()

	# 3. Verify Route A & Route B branching + B-NET Passcode Vault unlocks
	GameState.reset_new_campaign(false)
	var v_bad := GameState.try_unlock_vault("WRONG9")
	_assert(not bool(v_bad["ok"]), "B-NET Vault rejects invalid passcode")
	var v_ok1 := GameState.try_unlock_vault("KERIS0")
	var v_ok2 := GameState.try_unlock_vault("ACE235")
	var v_ok3 := GameState.try_unlock_vault("WAWAS5")
	_assert(bool(v_ok1["ok"]) and ("vkeris3" in GameState.weapon_inventory), "Passcode KERIS0 unlocks Vibro-Keris Mk.III")
	_assert(bool(v_ok2["ok"]) and ("S7" in GameState.unlocked_side_ops), "Passcode ACE235 unlocks Secret Side Op S7")
	_assert(bool(v_ok3["ok"]) and bool(GameState.story_flags.get("choir_handshake", false)), "Passcode WAWAS5 unlocks Choir True Ending flag")

	GameState.select_route("ROUTE_A")
	_assert(GameState.current_mission_id == "M5A" and ("S5" in GameState.unlocked_side_ops), "Route A (Perisai Daulat) branches to M5A + Belait Side Ops")
	GameState.select_route("ROUTE_B")
	_assert(GameState.current_mission_id == "M5B" and ("S6" in GameState.unlocked_side_ops), "Route B (Gema Rimba) branches to M5B + Temburong Side Ops")

	# 4. Verify 10-Slot Persistent Save / Load round-trip
	GameState.credits = 4321
	_assert(SaveMgr.save_slot(3), "SaveMgr writes Slot 03 JSON cleanly")
	GameState.reset_new_campaign(false)
	_assert(GameState.credits == 1200, "Reset clears credits before Load check")
	_assert(SaveMgr.load_slot(3), "SaveMgr loads Slot 03 JSON cleanly")
	_assert(GameState.credits == 4321 and GameState.route == "ROUTE_B" and ("KERIS0" in GameState.bnet_unlocked_vaults),
		"Loaded Slot 03 restores Credits, Route B, and B-NET Vault unlocks accurately")

	# 4b. Verify v1.1 Persistent Settings + Hangar Core Computer Skill Slotting
	SaveMgr.settings["cutaway_mode"] = "FAST"
	SaveMgr.settings["bgm_volume"] = 0.6
	_assert(SaveMgr.save_settings(), "Settings JSON saves cleanly")
	SaveMgr.settings["cutaway_mode"] = "FULL"
	SaveMgr.load_settings()
	_assert(String(SaveMgr.settings["cutaway_mode"]) == "FAST" and is_equal_approx(float(SaveMgr.settings["bgm_volume"]), 0.6),
		"Settings JSON restores Cutaway Mode (FAST) and BGM Volume (60%)")
	SaveMgr.settings["cutaway_mode"] = "FULL"
	SaveMgr.settings["bgm_volume"] = 1.0
	SaveMgr.save_settings()

	var h_ps: PackedScene = load(SceneRouter.SCENES["hangar"])
	var hangar: HangarScreen = h_ps.instantiate()
	add_child(hangar)
	var toggled_ok := hangar.toggle_skill_slot("empsurge")
	_assert(toggled_ok and ("empsurge" in GameState.squad_roster["hadi"]["skills"]),
		"Hangar Core Computer slots EMP SURGE into Hadi's expanded 6-slot core (WAWAS5 unlocked)")
	hangar.free()

	# 5. Boot BattleScene across ALL FOUR Brunei Districts (Brunei-Muara, Tutong, Belait, Temburong)
	var district_missions := {"BRUNEI_MUARA": "M2", "TUTONG": "M7B", "BELAIT": "M8A", "TEMBURONG": "M6B"}
	for dist_name in district_missions.keys():
		GameState.active_mission_id = district_missions[dist_name]
		var bp: PackedScene = load(SceneRouter.SCENES["battle"])
		var b: BattleScene = bp.instantiate()
		add_child(b)
		_assert(b.grid.district == dist_name and b.units.size() >= 6,
			"District [%s] (%s) boots cleanly with %d units" % [dist_name, GameState.active_mission_id, b.units.size()])
		if dist_name == "BRUNEI_MUARA":
			b.open_unit_inspection(b.units[0])
			_assert(b.inspect_visible and b._inspect_lbl.text.contains("COATING"),
				"X-Button Full Unit Inspection card displays Armor Coating & Core Skills")

		# Test Belait Hydrogen Pipeline 3x3 blast on M8A!
		if dist_name == "BELAIT":
			var pipe := Vector2i(3, 3)
			_assert(b.grid.is_pipeline(pipe), "Belait M8A contains intact Hydrogen Pipeline at (3,3)")
			b.units[4].grid_pos = Vector2i(4, 3)
			var pre_hex := b.units[4].hex_shield_hp
			var hit_cnt := b.detonate_hydrogen_pipeline(pipe)
			_assert(hit_cnt >= 1 and not b.grid.is_pipeline(pipe) and b.units[4].hex_shield_hp < pre_hex,
				"Belait Hydrogen Pipeline 3x3 blast strips adjacent enemy Hex Shield (%d -> %d)" % [pre_hex, b.units[4].hex_shield_hp])

			# Test Mid-Battle Quick-Suspend Save & Restore!
			b.turn_number = 4
			b.units[0].current_ap = 5
			var snap := b.build_quick_snapshot()
			_assert(SaveMgr.save_quick_suspend(snap) and SaveMgr.has_quick_suspend(), "Mid-Battle Quick-Suspend saves cleanly")
			var loaded_snap := SaveMgr.load_quick_suspend()
			_assert(int(loaded_snap.get("turn", 0)) == 4, "Quick-Suspend restores exact Turn 4 state")
			SaveMgr.clear_quick_suspend()

		b.free()

	# 6. Verify H700 RAM ceiling (<300 MB total process VmRSS) after loading all 4 districts + all UI scenes!
	var static_mb := Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	var rss_mb := _read_linux_rss_mb()
	print("  [PERF] Godot Static Mem: %.1f MB | Process VmRSS: %.1f MB (Limit: <300 MB)" % [static_mb, rss_mb])
	_assert(static_mb < 150.0, "Godot static memory %.1f MB < 150 MB" % static_mb)
	if rss_mb > 0.0:
		_assert(rss_mb < 300.0, "Total Linux process VmRSS %.1f MB < 300 MB H700 ceiling" % rss_mb)

	if _failures.is_empty():
		print("=== ALL PHASE 4 FULL CAMPAIGN CHECKS PASSED! ===")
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
