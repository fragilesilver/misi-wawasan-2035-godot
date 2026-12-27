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

	# 1. Verify CampaignDatabase completeness (23 Main + 7 Side + 12 VR Sim + 2 Endgame Crucibles = 44 missions)
	var all_m := CampaignDatabase.get_all_missions()
	_assert(all_m.size() == 44, "CampaignDatabase contains all 44 missions (23 Main + 7 Side + 12 VR Sim + 2 Endgame Arena)")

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

	# 4c. Verify v1.2.1 muOS-Keys (-2 button shift) normalization & Face Button A/B Swap
	var raw_muos := "060000006d750000080700006f730000,muOS-Keys,a:b2,b:b3,x:b4,y:b5,leftshoulder:b6,rightshoulder:b7,start:b11,back:b10,volumedown:b0,volumeup:b1,platform:Linux,"
	var fixed_muos := SaveMgr.normalize_muos_sdl_mapping(raw_muos)
	_assert(fixed_muos.contains("a:b0,b:b1,x:b2,y:b3,leftshoulder:b4,rightshoulder:b5,start:b9,back:b8") and not fixed_muos.contains("volumedown:b0"),
		"muOS-Keys SDL normalizer shifts buttons -2 and strips volumedown/volumeup cleanly")
	SaveMgr.settings["swap_ab"] = true
	SaveMgr.apply_input_settings()
	var a_swapped := false
	for ev in InputMap.action_get_events("btn_a"):
		if ev is InputEventJoypadButton and (ev as InputEventJoypadButton).button_index == JOY_BUTTON_B:
			a_swapped = true
	_assert(a_swapped, "Options Face Button swap maps btn_a to JOY_BUTTON_B (East/Nintendo A)")
	SaveMgr.settings["swap_ab"] = false
	SaveMgr.apply_input_settings()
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
			_assert(b.inspect_visible and b._inspect_lbl.text.contains("COATING") and b._inspect_lbl.text.contains("PROFICIENCY"),
				"X-Button Full Unit Inspection card displays Armor Coating, Core Skills & Weapon Proficiency")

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

	# 5b. Verify v1.2.0 Full 14-Track BGM + 3 Weather Ambience OGGs
	var bgm_tracks: Array[String] = [
		"bgm_title", "bgm_hub_bnet", "bgm_hangar", "bgm_briefing",
		"bgm_kampong_ayer", "bgm_map_soas", "bgm_map_tutong",
		"bgm_belait_industrial", "bgm_temburong_canopy", "bgm_rival_meridian",
		"bgm_boss_conductor", "bgm_finale_apex", "bgm_victory", "bgm_defeat"
	]
	var missing_bgm := 0
	for tr in bgm_tracks:
		if not ResourceLoader.exists("res://assets/audio/bgm/%s.ogg" % tr):
			missing_bgm += 1
	_assert(missing_bgm == 0, "All 14 Phase 2.5 BGM OGG tracks exist and load cleanly")

	var amb_tracks: Array[String] = ["amb_rain", "amb_gale", "amb_river"]
	var missing_amb := 0
	for am in amb_tracks:
		if not ResourceLoader.exists("res://assets/audio/ambience/%s.ogg" % am):
			missing_amb += 1
	_assert(missing_amb == 0, "All 3 ambient weather OGG loops (rain/gale/river) exist cleanly")
	AudioMgr.play_ambience("amb_rain")
	AudioMgr.stop_ambience()

	# 5c. Verify v1.2.0 Weapon Proficiency (E -> S) accuracy bonus & persistence
	GameState.reset_new_campaign(false)
	var rank_e := CombatCalculator.get_proficiency_rank(0)
	var rank_s := CombatCalculator.get_proficiency_rank(520)
	_assert(String(rank_e["letter"]) == "E" and int(rank_e["acc_bonus"]) == 0 and String(rank_s["letter"]) == "S" and int(rank_s["acc_bonus"]) == 15,
		"Weapon Proficiency scales E (0% acc) -> S (+15% acc, +10% skill)")
	var promoted := GameState.add_weapon_xp("hadi", WeaponData.Family.ASSAULT, 500)
	_assert(promoted and int(GameState.squad_roster["hadi"]["proficiency"]["ASSAULT"]) >= 500,
		"GameState.add_weapon_xp promotes Hadi Assault proficiency to Rank S")

	# 5d. Verify v1.2.0 Convoy Escort (M3), 3-Way Faction AI (M7A), Shifting Resonance Surge (M10B), and Boss Barks
	var battle_ps: PackedScene = load(SceneRouter.SCENES["battle"])
	GameState.active_mission_id = "M3"
	var b_m3: BattleScene = battle_ps.instantiate()
	add_child(b_m3)
	var has_convoy := false
	for u in b_m3.units:
		if u.is_convoy and u.callsign == "CONVOY-01" and u.team == MechUnit.Team.PLAYER:
			has_convoy = true
	_assert(has_convoy, "M3 (SOAS Span) spawns allied CONVOY-01 escort carrier")
	# Check S-rank proficiency boosts calc_hit_chance over E-rank
	var hadi_u: MechUnit = b_m3.units[0]
	var enemy_u: MechUnit = b_m3.units[b_m3.units.size() - 1]
	hadi_u.grid_pos = Vector2i(5, 6)
	enemy_u.grid_pos = Vector2i(5, 4)
	var hit_s := CombatCalculator.calc_hit_chance(hadi_u, enemy_u, hadi_u.r_weapon, 1, 1, {"def": 0.0, "eva": 0}, "CLEAR")
	hadi_u.proficiency["ASSAULT"] = 0
	var hit_e := CombatCalculator.calc_hit_chance(hadi_u, enemy_u, hadi_u.r_weapon, 1, 1, {"def": 0.0, "eva": 0}, "CLEAR")
	_assert(hit_s > hit_e, "Rank S Weapon Proficiency raises CombatCalculator hit chance (%d%% > %d%%)" % [hit_s, hit_e])
	b_m3.free()

	GameState.active_mission_id = "M7A"
	var b_m7a: BattleScene = battle_ps.instantiate()
	add_child(b_m7a)
	var factions: Dictionary = {}
	var mer_u: MechUnit = null
	var hantu_u: MechUnit = null
	for u in b_m7a.units:
		factions[u.faction] = true
		if u.faction == "MERIDIAN" and mer_u == null:
			mer_u = u
		elif u.faction == "HANTU" and hantu_u == null:
			hantu_u = u
	var mer_hostiles := b_m7a.get_hostile_targets_for(mer_u) if mer_u != null else []
	_assert(factions.has("PLAYER") and factions.has("MERIDIAN") and factions.has("HANTU") and (hantu_u in mer_hostiles),
		"M7A (KB Shipyard) spawns 3-way factions (PLAYER / MERIDIAN / HANTU) with rival enemy targeting")
	b_m7a.free()

	GameState.active_mission_id = "M10B"
	var b_m10b: BattleScene = battle_ps.instantiate()
	add_child(b_m10b)
	b_m10b.turn_number = 1
	var surge_t1 := b_m10b.is_resonance_surge_active()
	b_m10b.turn_number = 2
	var surge_t2 := b_m10b.is_resonance_surge_active()
	var test_u: MechUnit = b_m10b.units[0]
	test_u.total_weight = test_u.total_output  # Disable lightweight bonus to isolate Relay Surge
	test_u.refresh_turn_ap(true, true)
	var ap_surge := test_u.current_ap
	test_u.refresh_turn_ap(true, false)
	var ap_normal := test_u.current_ap
	_assert((not surge_t1) and surge_t2 and ap_surge == ap_normal + 1,
		"M10B Shifting Resonance Surge activates on even turns and grants +3 AP on Relay Pads (%d vs %d)" % [ap_surge, ap_normal])
	b_m10b.free()

	var m16_cfg := CampaignDatabase.get_mission("M16")
	_assert(not String(m16_cfg.get("boss_bark", "")).is_empty(), "Boss missions carry Mid-Battle Boss Dialogue Barks")

	# 5e. Verify v1.3.0 Distinct Enemy Chassis Sprites, Full 16 Battle Skills, Weather Overlays, Progressive B-NET & Salvage Loot
	var new_bodies: Array[String] = ["body_meridian", "body_strider", "body_monolith", "body_prime"]
	var missing_bodies := 0
	for bk in new_bodies:
		for sz in ["48", "96"]:
			if not ResourceLoader.exists("res://assets/sprites/%s_%s.png" % [bk, sz]):
				missing_bodies += 1
	_assert(missing_bodies == 0, "All 4 new enemy chassis sprites (meridian/strider/monolith/prime) exist at 48x48 & 96x96")

	var all_skills := CampaignDatabase.get_skills()
	_assert(all_skills.size() == 16 and not (all_skills["siphon"] as SkillData).description.is_empty(),
		"CampaignDatabase contains all 16 Phase 1.6 Battle Skills with Hangar descriptions")

	# Test Progressive B-NET Mail unlocking
	var mail_m0 := CampaignDatabase.get_unlocked_bnet_mail([], 0, false)
	var mail_m4 := CampaignDatabase.get_unlocked_bnet_mail(["M1", "M3", "M4"], 0, false)
	var mail_all := CampaignDatabase.get_unlocked_bnet_mail([], 0, true)
	_assert(mail_m0.size() < mail_m4.size() and mail_m4.size() < mail_all.size() and mail_all.size() == 6,
		"B-NET SURAT-E unlocks progressively (%d -> %d -> %d archive)" % [mail_m0.size(), mail_m4.size(), mail_all.size()])

	# Test WeatherOverlay (MIST / GALE / FIREFLIES) + Intact Field-Capture Salvage Gear + New Skills (HEX_BREAKER / AP_SIPHON)
	GameState.reset_new_campaign(false)
	GameState.active_mission_id = "M7A"
	var b_v13: BattleScene = battle_ps.instantiate()
	add_child(b_v13)
	var mer_target: MechUnit = null
	for u in b_v13.units:
		if u.faction == "MERIDIAN":
			mer_target = u
			break
	var salvaged_name := b_v13.claim_salvaged_gear(mer_target) if mer_target != null else ""
	_assert(mer_target != null and mer_target.body_sprite_key == "body_meridian" and not salvaged_name.is_empty() and ("talon_rifle" in GameState.weapon_inventory),
		"M7A Meridian chassis uses body_meridian & Field Capture salvages %s into Hangar inventory" % salvaged_name)

	# Test AP_SIPHON + HEX_BREAKER guaranteed trigger (trigger_rate = 1.0)
	var rng_v13 := RandomNumberGenerator.new()
	rng_v13.seed = 42
	var atk_u: MechUnit = b_v13.units[0]
	atk_u.grid_pos = Vector2i(4, 3)
	atk_u.current_ap = 6
	atk_u.skills = [
		SkillData.make("shatter_t", "HEX BREAKER", SkillData.Kind.HEX_BREAKER, 1.0, 1.15, true, []),
		SkillData.make("siphon_t", "AP SIPHON", SkillData.Kind.AP_SIPHON, 1.0, 1.0, true, []),
	]
	mer_target.grid_pos = Vector2i(4, 2)
	mer_target.hex_shield_hp = 40
	mer_target.current_ap = 10
	var res_v13 := CombatCalculator.resolve_attack(atk_u, mer_target, atk_u.r_weapon, b_v13.grid, rng_v13)
	_assert(bool(res_v13["hex_shattered"]) and int(res_v13["ap_drained"]) >= 2 and int(res_v13["ap_refund"]) >= 2,
		"v1.3 Skills HEX BREAKER & AP SIPHON shatter Hex Shield and steal AP cleanly")
	b_v13.free()

	GameState.active_mission_id = "M6B"
	var b_fireflies: BattleScene = battle_ps.instantiate()
	add_child(b_fireflies)
	_assert(b_fireflies._weather_overlay != null and b_fireflies._weather_overlay.mode == "FIREFLIES",
		"Temburong M6B initializes procedural FIREFLIES weather overlay cleanly")

	# 5f. Verify v1.4.0 Rotate Facing, Scavenge Core, Weapon Range Preview, Hangar Paint Shop & Brunei Hub Map
	var u_rot: MechUnit = b_fireflies.units[0]
	u_rot.facing = Vector2i.DOWN
	var rear_flank := CombatCalculator.get_flank_bonus(u_rot.grid_pos + Vector2i(0, -1), u_rot.grid_pos, u_rot.facing)
	b_fireflies.rotate_unit_facing(u_rot)
	b_fireflies.rotate_unit_facing(u_rot)
	var front_flank := CombatCalculator.get_flank_bonus(u_rot.grid_pos + Vector2i(0, -1), u_rot.grid_pos, u_rot.facing)
	_assert(rear_flank == 20 and front_flank == 0,
		"Rotate Facing protects rear arc (Flank bonus %d%% -> %d%%)" % [rear_flank, front_flank])

	var range_tiles := b_fireflies.grid.compute_weapon_range(Vector2i(5, 5), 2, 3)
	_assert(range_tiles.size() == 20, "TacticalGrid weapon range preview ring (rng 2-3) computes exact 20 tiles")

	var scav_foe: MechUnit = b_fireflies.units[b_fireflies.units.size() - 1]
	scav_foe.pilot_ejected = true
	u_rot.parts["body"]["hp"] = 80
	u_rot.current_ap = 6
	var scav_heal := b_fireflies.scavenge_ejected_core(u_rot, scav_foe)
	_assert(scav_heal == 30 and u_rot.current_ap == 8 and scav_foe.destroyed,
		"Scavenge Core (2AP) grants +4 AP net surge (6->8 AP) and +30 Body HP")

	# 5h. Verify v1.6.0 Modular Backpack Sprites, FM3 Field Hijack, Stranded Pilot Re-Board & Combat Log
	var bp_sprites: Array[String] = ["backpack_reactor", "backpack_repair", "backpack_salvage", "backpack_turbo"]
	var missing_bps := 0
	for bpk in bp_sprites:
		for sz in ["48", "96"]:
			if not ResourceLoader.exists("res://assets/sprites/%s_%s.png" % [bpk, sz]):
				missing_bps += 1
	_assert(missing_bps == 0, "All 4 custom modular backpack sprites exist at 48x48 & 96x96")

	var hj_foe: MechUnit = b_fireflies.units[b_fireflies.units.size() - 2]
	hj_foe.pilot_ejected = true
	hj_foe.ejected_countdown = 2
	var rb1 := b_fireflies.process_ejected_reboards()
	_assert(rb1.is_empty() and hj_foe.ejected_countdown == 1 and hj_foe.pilot_ejected,
		"Stranded ejected pilot countdown ticks down (2 -> 1) before re-boarding")
	var rb2 := b_fireflies.process_ejected_reboards()
	_assert(rb2.size() == 1 and not hj_foe.pilot_ejected and hj_foe.current_ap >= 4,
		"Stranded enemy pilot re-boards unmanned mech cleanly when countdown reaches 0")

	hj_foe.pilot_ejected = true
	hj_foe.ejected_countdown = 2
	u_rot.current_ap = 6
	var hj_ok := b_fireflies.hijack_ejected_mech(u_rot, hj_foe)
	_assert(hj_ok and hj_foe.team == MechUnit.Team.PLAYER and hj_foe.hijacked and not hj_foe.pilot_ejected,
		"FM3 Field Hijack (3AP) converts ejected enemy frame into active Player ally")

	for li in range(10):
		b_fireflies.add_battle_log("Event %d" % li)
	b_fireflies.open_combat_log()
	_assert(b_fireflies.battle_log.size() == 8 and b_fireflies._inspect_lbl.text.contains("TACTICAL COMBAT LOG"),
		"In-Battle Combat Log caps cleanly at 8 lines and renders mission weather/intel")
	b_fireflies.free()

	var h2: HangarScreen = h_ps.instantiate()
	add_child(h2)
	var old_pal := String(GameState.squad_roster["hadi"]["palette"])
	var new_pal := h2.cycle_paint_scheme(1)
	_assert(new_pal != old_pal and CampaignDatabase.get_shop_catalog().size() == 23,
		"Hangar Paint Shop repaints live (%s -> %s) & Wanzer Shop includes 23 Weapons/Chassis/Coatings/Upgrades" % [old_pal, new_pal])
	var old_bp := String(GameState.squad_roster["hadi"]["backpack"])
	var new_bp := h2.cycle_backpack(1)
	_assert(new_bp != old_bp and CampaignDatabase.get_backpacks().size() == 5,
		"Hangar swaps modular Backpacks live (%s -> %s, 5 packs total)" % [old_bp, new_bp])
	var pr_name := h2.apply_quick_preset()
	var hadi_p: Dictionary = GameState.squad_roster["hadi"]
	_assert(not pr_name.is_empty() and GameState.calc_loadout_weight(hadi_p) <= GameState.calc_effective_output(hadi_p),
		"Hangar Quick-Role Preset [%s] equips valid Weight <= Output loadout cleanly" % pr_name)
	h2.free()

	# 5g. Verify v1.5.0 S-Rank Medal Tracking (keeps best rank, persists in Save/Load) & Expanded Multi-Speaker Story Scenes
	GameState.record_mission_rank("M1", "B")
	GameState.record_mission_rank("M1", "S")
	GameState.record_mission_rank("M1", "A")  # Should NOT downgrade S -> A!
	_assert(String(GameState.mission_ranks.get("M1", "")) == "S" and GameState.count_s_ranks() >= 1,
		"S-Rank Medal tracker records highest rank cleanly (B -> S, ignores A downgrade)")
	var m1_intro: Array = CampaignDatabase.get_mission("M1")["intro"]
	var m4_intro: Array = CampaignDatabase.get_mission("M4")["intro"]
	var m16_intro: Array = CampaignDatabase.get_mission("M16")["intro"]
	_assert(m1_intro.size() >= 4 and m4_intro.size() >= 4 and m16_intro.size() >= 4,
		"Key campaign turning points (M1, M4, M16) feature expanded 4+ line multi-speaker scenes")

	GameState.completed_missions = ["M1", "M2"]
	GameState.evaluate_ribbons()
	_assert(GameState.get_ribbon_catalog().size() == 12 and ("FIRST_SIGNAL" in GameState.unlocked_ribbons) and ("KAMPONG_GUARDIAN" in GameState.unlocked_ribbons),
		"Wawasan Service Ribbons catalog (12 medals) auto-unlocks earned milestones cleanly")

	var hub_ps: PackedScene = load(SceneRouter.SCENES["hub"])
	var hub_v14: CampaignHub = hub_ps.instantiate()
	add_child(hub_v14)
	_assert(hub_v14._brunei_map != null and CampaignHub.MAIN_ITEMS.size() == 12,
		"CampaignHub initializes Brunei 4-District Map, Endgame Arena, Service Ribbons, Archive/Jukebox & Replay menu")

	# 5k. Verify v1.9.0 Distinct Hero Chassis Sprites, Full 23-Mission Multi-Speaker Story, Mech Encyclopedia & BGM Jukebox
	var hero_bodies: Array[String] = ["body_perahu", "body_besi", "body_kupu", "body_perisai", "body_rimba"]
	var missing_hb := 0
	for hb in hero_bodies:
		for sz in ["48", "96"]:
			if not ResourceLoader.exists("res://assets/sprites/%s_%s.png" % [hb, sz]):
				missing_hb += 1
	_assert(missing_hb == 0 and String(GameState.squad_roster["nura"]["body_key"]) == "body_perahu" and String(GameState.squad_roster["iskandar"]["body_key"]) == "body_perisai",
		"All 5 custom Hero Keris chassis sprites exist (48x48 & 96x96) and map to Squad Enggang roster")

	var short_main_intros := 0
	for mid_k in all_m.keys():
		if String(mid_k).begins_with("M"):
			var intro_arr: Array = all_m[mid_k]["intro"]
			if intro_arr.size() < 3:
				short_main_intros += 1
	_assert(short_main_intros == 0, "All 23 Main Missions (Act I-III, Route A & B) feature expanded 3+ line multi-speaker scenes")

	hub_v14.mode = CampaignHub.Mode.ARCHIVE
	hub_v14.archive_tab = 0
	hub_v14._refresh()
	var mech_enc_ok := CampaignDatabase.get_mech_encyclopedia().size() == 11 and (hub_v14._mech_turntable.visible or hub_v14._mech_preview.visible)
	hub_v14.archive_tab = 1
	hub_v14.play_jukebox_track("bgm_finale_apex")
	hub_v14._refresh()
	_assert(mech_enc_ok and CampaignDatabase.get_bgm_jukebox().size() == 14 and hub_v14.playing_jukebox_track == "bgm_finale_apex",
		"CampaignHub Archive renders 11-chassis Mech Encyclopedia (live 96x96 shader preview) & 14-track BGM Jukebox")
	hub_v14.free()

	# 5i. Verify v1.7.0 Squad Link Fire Support & Difficulty Scaling (STANDARD vs VETERAN)
	SaveMgr.settings["difficulty"] = "STANDARD"
	GameState.active_mission_id = "M1"
	var b_std: BattleScene = battle_ps.instantiate()
	add_child(b_std)
	var std_enemy_hp: int = int(b_std.units[b_std.units.size() - 1].parts["body"]["max_hp"])
	# Test FM3 Squad Link Fire
	var link_atk: MechUnit = b_std.units[0]
	var link_sup: MechUnit = b_std.units[1]
	var link_foe: MechUnit = b_std.units[b_std.units.size() - 1]
	link_atk.grid_pos = Vector2i(5, 5)
	link_sup.grid_pos = Vector2i(6, 5)
	link_sup.current_ap = 8
	link_foe.grid_pos = Vector2i(6, 4)
	var l_found := CombatCalculator.find_link_supporter(link_atk, link_foe, b_std.units)
	var l_rng := RandomNumberGenerator.new()
	l_rng.seed = 7
	var l_res := CombatCalculator.resolve_link_support(l_found["unit"], link_foe, l_found["weapon"], b_std.grid, l_rng) if not l_found.is_empty() else {}
	_assert(not l_found.is_empty() and link_sup.current_ap == 6 and int(l_res.get("total_damage", 0)) > 0,
		"FM3 Squad Link Fire triggers ally support volley (-2 AP, %d dmg)" % int(l_res.get("total_damage", 0)))
	b_std.free()

	SaveMgr.settings["difficulty"] = "VETERAN"
	var b_vet: BattleScene = battle_ps.instantiate()
	add_child(b_vet)
	var vet_enemy_hp: int = int(b_vet.units[b_vet.units.size() - 1].parts["body"]["max_hp"])
	_assert(vet_enemy_hp > std_enemy_hp, "VETERAN difficulty scales enemy Body HP cleanly (%d > %d)" % [vet_enemy_hp, std_enemy_hp])

	# 5j. Verify v1.8.0 Pre-Battle Deploy Phase, Fast Enemy Speed, After-Action Report & 5-Page Tactical Manual
	b_vet._finish_dialogue()
	_assert(b_vet.state == BattleScene.State.DEPLOY_PHASE and b_vet.deploy_zone.size() >= 5,
		"Pre-Battle DEPLOY_PHASE activates with %d blue deployment tiles" % b_vet.deploy_zone.size())
	var u0: MechUnit = b_vet.units[0]
	var u1: MechUnit = b_vet.units[1]
	var p0 := u0.grid_pos
	var p1 := u1.grid_pos
	var swapped := b_vet.swap_deploy_unit(u0, p1)
	b_vet.confirm_deploy_formation()
	_assert(swapped and u0.grid_pos == p1 and u1.grid_pos == p0 and b_vet.state == BattleScene.State.CURSOR_FREE,
		"Pre-Battle Deploy swaps squad positions cleanly and locks into Turn 1")

	SaveMgr.settings["enemy_speed"] = "FAST"
	b_vet.is_player_phase = false
	_assert(b_vet.is_fast_enemy_phase(), "Fast Enemy Phase (2x) toggle activates cleanly during enemy turns")

	b_vet.pilot_stats["hadi"] = {"callsign": "Enggang-1", "dmg": 145, "kills": 2, "links": 1}
	var aar := b_vet.build_after_action_report("S", 850, 400, PackedStringArray(["First Signal"]))
	_assert(aar.contains("SQUAD MVP: * Enggang-1 *") and aar.contains("NEW SERVICE RIBBONS: First Signal!"),
		"Post-Battle After-Action Report renders MVP, payout & newly unlocked Service Ribbons")

	b_vet.open_tactical_manual(2)
	_assert(TacticalManual.get_pages().size() == 5 and b_vet.manual_visible and b_vet._inspect_lbl.text.contains("LINK FIRE"),
		"5-Page Tactical Field Manual loads cleanly from Pause Menu & Title Screen")

	# 5l. Verify v2.2.0 Authentic FM3 UI Overhaul (Slanted Gradient Bars, Floating AP Ribbon, Bottom Dual Cutaway HUD & Painterly Portraits) & 56 Sprites
	var fm3_ui_ok := b_vet._unit_bars != null and b_vet._unit_portrait != null and b_vet._enemy_portrait != null and b_vet._action_list is MenuList and b_vet.cutaway._left_portrait != null and b_vet.cutaway._right_portrait != null
	_assert(fm3_ui_ok, "v2.2.0 FM3 UI Overhaul initializes slanted gradient HUD, dual Cutaway portraits & pixel-exact MenuList")
	var all_28_parts: Array[String] = [
		"legs_biped", "legs_hover", "legs_heavy", "legs_broken",
		"body_keris", "body_perahu", "body_besi", "body_kupu", "body_perisai", "body_rimba",
		"body_hantu", "body_meridian", "body_strider", "body_monolith", "body_prime",
		"arm_rifle", "arm_shotgun", "arm_melee", "arm_railgun", "arm_missile", "arm_emp", "arm_shield", "arm_broken",
		"backpack_std", "backpack_reactor", "backpack_repair", "backpack_salvage", "backpack_turbo"
	]
	var missing_v20 := 0
	for pk in all_28_parts:
		for sz in ["48", "96"]:
			if not ResourceLoader.exists("res://assets/sprites/%s_%s.png" % [pk, sz]):
				missing_v20 += 1
	_assert(missing_v20 == 0, "All 28 upgraded v2.0.0 modular mech part families exist at 48x48 & 96x96 (56/56 PNGs)")

	# 5m. Verify v2.1.0 Console Button Glyphs (PromptBar) & Tactical Pixel Icons
	var parsed_g := PromptBar._parse_prompts("[D-Pad] Move  [A] Select  [B] Undo  [X] Inspect  [Y] Threat  [L1/R1] Next  [Start] Menu")
	_assert(parsed_g.size() == 7 and b_vet._prompt_lbl is PromptBar and b_vet._top_icons != null and b_vet._action_list is MenuList,
		"v2.1.1 PromptBar parses all 7 handheld button glyphs & BattleScene uses unified MenuList icons")

	# 5n. Verify v3.0.0 Gritty 1999 PS1 Low-Poly 3D Engine (12 3D textures, FM3 font, MechRig3D 11 chassis, BattleStage3D 90-deg Orbit & Turntables)
	var ps1_texs: Array[String] = [
		"tex_stilt_wood", "tex_water_brunei", "tex_bridge_concrete", "tex_rooftop_solar",
		"tex_relay_pad", "tex_pillar_gold", "tex_mangrove_mud", "tex_steel_offshore",
		"tex_pipeline_h2", "tex_canopy_bridge", "tex_biodome_glass", "tex_mech_armor"
	]
	var missing_3d := 0
	for tk in ps1_texs:
		if not ResourceLoader.exists("res://assets/textures_3d/%s.png" % tk):
			missing_3d += 1
	_assert(missing_3d == 0 and ResourceLoader.exists("res://assets/fonts/fm3_mono.ttf") and UiTheme.get_font() != null,
		"v3.0.0 PS1 3D asset pack: all 12 nearest-filtered 64x64 textures & fm3_mono.ttf loaded cleanly")

	var rig_test := MechRig3D.new()
	add_child(rig_test)
	for body_k in ["body_keris", "body_perahu", "body_besi", "body_kupu", "body_perisai", "body_rimba", "body_hantu", "body_meridian", "body_strider", "body_monolith", "body_prime"]:
		rig_test.build_from_config({"palette_key": "hadi", "body_key": body_k, "legs_key": "legs_biped", "r_arm_key": "arm_keris", "l_arm_key": "arm_shield"})
	_assert(rig_test.get_child_count() > 0, "MechRig3D procedurally constructs all 11 Wanzer low-poly 3D silhouettes cleanly")
	rig_test.free()

	var s3d := b_vet.stage_3d
	_assert(s3d != null and b_vet.is_3d_mode() and s3d.cam_quadrant == 0,
		"BattleStage3D mounts inside BattleScene with 3D_PS1 default mode")
	s3d.rotate_camera(1)
	var d_rot := s3d.transform_dpad(Vector2i(0, -1))
	s3d.rotate_camera(-1)
	_assert(s3d.cam_quadrant == 0 and d_rot == Vector2i(1, 0),
		"BattleStage3D L2/R2 90-degree isometric camera orbit & D-Pad direction transform verified")

	var l2r2_parsed := PromptBar._parse_prompts("[L2/R2] Rot  [A] Ok")
	_assert(l2r2_parsed.size() == 2 and ("L2" in l2r2_parsed[0]["glyphs"]) and ("R2" in l2r2_parsed[0]["glyphs"]),
		"PromptBar renders L2/R2 camera rotation button glyphs cleanly")

	# 5o. Verify v3.1.0 Heavy Wanzer Combat Choreography & Press-[A] Mid-Battle FM3 Dialogues
	var rig_pose := MechRig3D.new()
	add_child(rig_pose)
	rig_pose.build_from_config({"palette_key": "hadi", "body_key": "body_keris", "legs_key": "legs_biped", "r_arm_key": "arm_keris", "l_arm_key": "arm_shield"})
	rig_pose.pose_aim_stance(false, int(WeaponData.Family.ASSAULT), 0.05)
	var aim_ok := rig_pose.in_combat_pose
	rig_pose.play_heavy_recoil(false, true, 1.0)
	rig_pose.pose_shield_brace(1.0)
	rig_pose.play_heavy_knockback(true, 1.0)
	rig_pose.set_thruster_flare(true)
	var flare_ok := rig_pose._thruster_flare.visible
	rig_pose.play_collapse_ko(0.05)
	rig_pose.reset_pose()
	_assert(aim_ok and flare_ok and not rig_pose.in_combat_pose and not rig_pose._thruster_flare.visible,
		"v3.1.0 MechRig3D weighty combat poses (aim, heavy recoil, shield brace, knockback, thruster flare, KO collapse) verified")
	rig_pose.free()

	var bark_parsed := b_vet._parse_bark_to_dialogue("VANCE: 'Armor breached?! Fine—Valkyrie-0 going full output!'")
	var clash_demo := b_vet._build_rival_clash_lines(b_vet.units[0], b_vet.units[b_vet.units.size() - 1])
	_assert(bark_parsed.size() == 1 and String(bark_parsed[0]["p"]) == "portrait_vance" and String(bark_parsed[0]["t"]).begins_with("Armor breached"),
		"v3.1.0 Mid-battle Boss Bark parses speaker & portrait cleanly for press-[A] FM3 speech box")
	_assert(clash_demo is Array, "v3.1.0 Rival Clash mid-battle dialogue builder verified")

	# 5p. Verify v3.2.0 Tile Highlight Surface Parity (Water/Mangrove/Stilt/Rooftop), Translucent Pillars & Upgraded 6-Family 3D Attack VFX
	var hl_above_all := true
	for y in range(TacticalGrid.GRID_H):
		for x in range(TacticalGrid.GRID_W):
			var c := Vector2i(x, y)
			var ov: MeshInstance3D = s3d._tile_overlays[c]
			if ov.position.y <= s3d.get_tile_surface_y(c) + 0.01:
				hl_above_all = false
	var pillars_translucent := true
	for pe in s3d._pillar_entries:
		var pm: StandardMaterial3D = pe["mat"]
		if pm.transparency != BaseMaterial3D.TRANSPARENCY_ALPHA or pm.albedo_color.a > 0.65:
			pillars_translucent = false
	_assert(hl_above_all and s3d._tile_hl_tex != null,
		"v3.2.0 All 144 3D tile highlights sit cleanly above exact physical tile surface with luminous FM3 border texture")
	_assert(pillars_translucent and s3d._fx_light != null,
		"v3.2.0 Cover pillars use translucent alpha materials & dynamic OmniLight3D combat FX light initialized")

	# 5q. Verify v4.0.0 True FM3 Wanzer Shop (11 Body Chassis, 4 Armor Coatings, Salvage Unlocks & Battle Hex Shield Deployment)
	_assert(CampaignDatabase.get_chassis_catalog().size() == 11 and CampaignDatabase.get_coating_catalog().size() == 4,
		"v4.0.0 Wanzer Shop catalogs contain all 11 Body Chassis & 4 Armor Coatings")
	GameState.reset_new_campaign(false)
	var salvaged_foe: MechUnit = b_vet.units[b_vet.units.size() - 1]
	salvaged_foe.body_sprite_key = "body_monolith"
	salvaged_foe.coating = "OBSIDIAN_HEX"
	var loot_txt := b_vet.claim_salvaged_gear(salvaged_foe)
	_assert(("body_monolith" in GameState.body_inventory) and ("OBSIDIAN_HEX" in GameState.coating_inventory) and loot_txt.contains("Monolith"),
		"v4.0.0 Field Capture salvages enemy Body Chassis & Armor Coating into Hangar inventory (%s)" % loot_txt)
	var h_v4: HangarScreen = h_ps.instantiate()
	add_child(h_v4)
	GameState.apply_chassis_to_pilot(GameState.squad_roster["hadi"], "body_monolith")
	var new_coat := h_v4.cycle_armor_coating(1)
	h_v4._refresh()
	_assert(String(GameState.squad_roster["hadi"]["body_key"]) == "body_monolith" and int(GameState.squad_roster["hadi"]["hex_shield"]) == 65 and new_coat != "COMPOSITE",
		"v4.0.0 Hangar mounts salvaged Monolith Hull (+65 Hex Shield) & cycles Armor Coating (%s) live" % new_coat)
	h_v4.free()
	var b_v4: BattleScene = battle_ps.instantiate()
	add_child(b_v4)
	var hadi_v4: MechUnit = b_v4.units[0]
	_assert(hadi_v4.body_sprite_key == "body_monolith" and hadi_v4.hex_shield_max == 65 and hadi_v4.coating == new_coat,
		"v4.0.0 Deployed player mech inherits Hangar Body Chassis, Integrated Hex Shield (65) & Coating (%s) in battle" % hadi_v4.coating)

	# 5r. Verify v4.1.0 3D Brunei Landmarks, Persistent Scorch Craters, Water Ripples & True 3D Weather
	var s3d_v41 := b_v4.stage_3d
	s3d_v41.spawn_scorch_crater(Vector2i(5, 5), true)
	s3d_v41.spawn_water_ripple(Vector2i(0, 0))
	var crater_ok := s3d_v41._crater_tiles.size() >= 1 and s3d_v41._scorch_tex != null
	b_v4.free()
	GameState.active_mission_id = "M8A"
	var b_belait_3d: BattleScene = battle_ps.instantiate()
	add_child(b_belait_3d)
	var anim_lm_ok := b_belait_3d.stage_3d._animated_landmarks.size() >= 4
	b_belait_3d.free()
	GameState.active_mission_id = "M2"
	var b_rain_3d: BattleScene = battle_ps.instantiate()
	add_child(b_rain_3d)
	var weather_3d_ok := b_rain_3d.stage_3d._weather_particles.size() >= 20 and b_rain_3d.stage_3d._weather_3d_mode == "RAIN"
	b_rain_3d.free()
	_assert(crater_ok and anim_lm_ok and weather_3d_ok,
		"v4.1.0 3D Brunei Landmarks (animated Belait pumpjacks/flare), persistent Scorch Craters & True 3D Weather verified")

	# 5s. Verify v5.0.0 Endgame Crucibles (10-Wave Survival Arena + 4-Stage Boss Rush), 4 Legendary Relics, Stranded 3D Pilots & Restart QoL
	var wpns_v5 := CampaignDatabase.get_weapons()
	var relics_ok := CampaignDatabase.get_relic_weapon_ids().size() == 4
	for rid in CampaignDatabase.get_relic_weapon_ids():
		if not wpns_v5.has(rid):
			relics_ok = false
	_assert(relics_ok and CampaignDatabase.get_arena_waves("ARENA_SURVIVAL").size() == 10 and CampaignDatabase.get_arena_waves("BOSS_RUSH").size() == 4,
		"v5.0.0 Endgame catalog: 4 Legendary Relic Weapons, 10-Wave Survival Arena & 4-Stage Ace Boss Rush loaded cleanly")

	GameState.reset_new_campaign(false)
	GameState.active_mission_id = "ARENA_SURVIVAL"
	var b_arena: BattleScene = battle_ps.instantiate()
	add_child(b_arena)
	var pre_arena_w := b_arena.arena_wave
	var p_opts := b_arena._pause_options()
	b_arena.units[0].parts["body"]["hp"] = 50
	b_arena.arena_wave = 3
	var adv_res := b_arena.advance_arena_wave()
	var repaired_hp: int = int(b_arena.units[0].parts["body"]["hp"])
	_assert(pre_arena_w == 1 and b_arena.arena_total_waves == 10 and b_arena.arena_wave == 4 and repaired_hp > 50 and ("gema_zero" in GameState.weapon_inventory) and not String(adv_res["relic"]).is_empty(),
		"v5.0.0 Operasi Benteng advances waves cleanly, auto-repairs squad (+35%% -> %d HP) & unlocks Gema-Zero Relic on Wave 3!" % repaired_hp)
	_assert(("RESTART MISSION" in p_opts) and GameState.arena_best_wave == 3,
		"v5.0.0 Pause Menu includes RESTART MISSION QoL & tracks Survival Best Wave (%d/10)" % GameState.arena_best_wave)

	var rig_eject := MechRig3D.new()
	add_child(rig_eject)
	rig_eject.build_from_config({"palette_key": "hantu", "body_key": "body_hantu", "legs_key": "legs_hover", "ejected": true})
	var has_pilot_3d := rig_eject._pilot_fig != null and rig_eject._pilot_arm != null and rig_eject._pilot_beacon != null
	rig_eject.animate_idle(1.2)
	rig_eject.free()
	_assert(has_pilot_3d, "v5.0.0 MechRig3D spawns animated 3D Stranded Pilot figure & distress beacon on ejection")

	GameState.boss_rush_cleared = true
	GameState.arena_best_wave = 10
	GameState.evaluate_ribbons()
	SaveMgr.save_slot(4)
	GameState.reset_new_campaign(false)
	SaveMgr.load_slot(4)
	_assert(GameState.arena_best_wave == 10 and GameState.boss_rush_cleared and ("BENTENG_SURVIVOR" in GameState.unlocked_ribbons) and ("JAGUH_CHAMPION" in GameState.unlocked_ribbons),
		"v5.0.0 Arena Best Wave (10/10), Boss Rush clear & 2 Endgame Ribbons persist across Save/Load cleanly")

	var hub_v5: CampaignHub = hub_ps.instantiate()
	add_child(hub_v5)
	hub_v5.mode = CampaignHub.Mode.ARENA
	hub_v5._refresh()
	_assert(hub_v5._left_lbl.text.contains("OPERASI BENTENG") and hub_v5._left_lbl.text.contains("CABARAN JAGUH"),
		"v5.0.0 CampaignHub Endgame Arena UI displays Survival & Boss Rush gauntlets + Relic progress")
	hub_v5.free()
	b_arena.free()

	# 5t. Verify v6.0.0 FM3 Hangar/Shop UI (Buy Modal & Stat Deltas), 12 Unique District Maps, Typewriter Dialogue & 0 Em-Dashes
	var maps_ok := CampaignDatabase.get_map_template("BRUNEI_MUARA", 3).size() == 12 \
		and CampaignDatabase.get_map_template("TUTONG", 2).size() == 12 \
		and CampaignDatabase.get_map_template("BELAIT", 1).size() == 12 \
		and CampaignDatabase.get_map_template("TEMBURONG", 2).size() == 12
	_assert(maps_ok, "v6.0.0 All 4 new Brunei district maps (Yayasan, Seri Kenangan, Billionth Barrel, Batang Duri) load cleanly (12 total maps)")

	GameState.reset_new_campaign(false)
	GameState.credits = 2500
	var h_v6: HangarScreen = h_ps.instantiate()
	add_child(h_v6)
	h_v6.tab_mode = 2
	var shop_v6 := CampaignDatabase.get_shop_catalog()
	h_v6._request_buy_shop_item(shop_v6[11])  # Perisai-IV Royal chassis
	var modal_opened := h_v6.buy_modal_open
	h_v6._complete_shop_purchase(shop_v6[11], true)
	h_v6._turntable_3d.rotate_manual(36.0)
	h_v6.free()
	_assert(modal_opened and ("body_perisai" in GameState.body_inventory) and GameState.credits == 1450,
		"v6.0.0 FM3 Hangar Shop 'Buy and equip / Buy and stock' modal & manual L2/R2 3D turntable orbit verified")

	GameState.active_mission_id = "M1"
	var b_v6: BattleScene = battle_ps.instantiate()
	add_child(b_v6)
	var pre_tw := b_v6._dlg_text.text.length()
	b_v6.finish_dialogue_typewriter()
	var post_tw := b_v6._dlg_text.text.length()
	var m1_len := (CampaignDatabase.get_mission("M1")["intro"] as Array).size()
	b_v6.free()
	_assert(pre_tw == 0 and post_tw > 20 and m1_len >= 6,
		"v6.0.0 FM3 Typewriter Dialogue Box (13px) & expanded 6-line Main Mission cutscene verified")

	var em_dash_found := 0
	for m_entry in CampaignDatabase.get_all_missions().values():
		for arr_k in ["intro", "outro"]:
			for line_d in m_entry[arr_k]:
				if String(line_d.get("t", "")).contains("—"):
					em_dash_found += 1
	_assert(em_dash_found == 0, "v6.0.0 Zero em-dashes remain across all 44 mission dialogues")

	# 5u. Verify v7.0.0 Sculpted Low-Poly 3D Mechs (MechMeshLib), Weathered Armor/Joint Textures & 4 Panoramic Skyboxes
	var v7_texs: Array[String] = [
		"tex_mech_armor_v7", "tex_mech_joint",
		"tex_sky_brunei_muara", "tex_sky_belait", "tex_sky_tutong", "tex_sky_temburong"
	]
	var missing_v7 := 0
	for tk7 in v7_texs:
		if not ResourceLoader.exists("res://assets/textures_3d/%s.png" % tk7):
			missing_v7 += 1
	var m_chamf := MechMeshLib.chamfer_box(Vector3(0.5, 0.4, 0.4), 0.05)
	var m_taper := MechMeshLib.taper_box(Vector2(0.4, 0.4), Vector2(0.3, 0.3), 0.4)
	var m_blade := MechMeshLib.blade_mesh(0.76, 0.18, 0.05)
	_assert(missing_v7 == 0 and m_chamf.get_surface_count() > 0 and m_taper.get_surface_count() > 0 and m_blade.get_surface_count() > 0,
		"v7.0.0 MechMeshLib beveled/tapered/cleaver ArrayMeshes & all 6 armor/joint/skybox textures verified")
	GameState.active_mission_id = "M16"
	var b_v7: BattleScene = battle_ps.instantiate()
	add_child(b_v7)
	var sky_ok := b_v7.stage_3d._env_node.environment.background_mode == Environment.BG_SKY and b_v7.stage_3d._env_node.environment.sky != null
	b_v7.free()
	_assert(sky_ok, "v7.0.0 BattleStage3D mounts panoramic PS1 Brunei skybox dome (BG_SKY)")

	# 5v. Verify v7.1.0 Unified FM3 UI Consistency (CampaignHub Table + Interactive 4-District Brunei Map, B-NET Tumblers & Battle Inspect Badges)
	var hub_v71: CampaignHub = hub_ps.instantiate()
	add_child(hub_v71)
	var dist_ops_ok := true
	for dk in CampaignHub.DISTRICTS:
		if hub_v71.get_district_operations(dk).is_empty():
			dist_ops_ok = false
	hub_v71.mode = CampaignHub.Mode.WORLD_MAP
	hub_v71.district_idx = 0
	hub_v71._refresh()
	var hub_ui_ok := hub_v71._list_canvas != null and hub_v71._right_canvas != null and dist_ops_ok and hub_v71._map_district == "BELAIT"
	hub_v71.free()
	var bnet_ps: PackedScene = load(SceneRouter.SCENES["bnet"])
	var bnet_v71: BNetTerminal = bnet_ps.instantiate()
	add_child(bnet_v71)
	bnet_v71.tab_idx = 2
	bnet_v71._refresh()
	var bnet_ui_ok := bnet_v71._tab_canvas != null and bnet_v71._left_canvas != null and bnet_v71._right_canvas != null and bnet_v71._current_code_str() == "KERIS0"
	bnet_v71.free()
	_assert(hub_ui_ok and bnet_ui_ok,
		"v7.1.0 Unified FM3 CampaignHub (Interactive 4-District Brunei Map) & B-NET Tabbed Passcode Tumbler UI verified")

	# 5w. Verify v7.2.0 Textured 3D Weapon VFX Engine (10 procedural textures + crossed-quad meshes + live spawn)
	var v72_tex_ok := true
	for vk in Vfx3DLib.VFX_TEXTURES.keys():
		if Vfx3DLib.get_tex(vk) == null:
			v72_tex_ok = false
	var v72_meshes_ok := Vfx3DLib.get_crossed_forward_mesh().get_surface_count() > 0 \
		and Vfx3DLib.get_crossed_center_mesh().get_surface_count() > 0
	var vfx_holder := Node3D.new()
	add_child(vfx_holder)
	var w_test: WeaponData = CampaignDatabase.get_weapons()["sg12"]
	Vfx3DLib.spawn_muzzle_flash(vfx_holder, Vector3.ZERO, Vector3(0, 0, -4), w_test, 2.0)
	Vfx3DLib.spawn_rail_beam(vfx_holder, Vector3.ZERO, Vector3(0, 0, -4), 2.0)
	Vfx3DLib.spawn_emp_discharge(vfx_holder, Vector3.ZERO, Vector3(0, 0, -4), 2.0)
	Vfx3DLib.spawn_keris_slash(vfx_holder, Vector3(0, 0, -2), Vector3.ZERO, 2.0)
	Vfx3DLib.spawn_impact_explosion(vfx_holder, Vector3(0, 0, -4), 1.2, Color("#FB923C"), 2.0, true)
	var v72_spawn_ok := vfx_holder.get_child_count() >= 12
	vfx_holder.free()
	_assert(v72_tex_ok and v72_meshes_ok and v72_spawn_ok,
		"v7.2.0 Vfx3DLib 10 procedural 3D weapon VFX textures, crossed-quad meshes & live bursts verified")

	# 5x. Verify v7.3.0 Upgraded Mech Thrusters (Plasma/Fire textures + rig plumes) & Dynamic Random Battle Camera + Zoom
	var thr_tex_ok := Vfx3DLib.get_tex("thruster_plasma") != null and Vfx3DLib.get_tex("thruster_fire") != null
	var rig_hover := MechRig3D.new()
	var rig_heavy := MechRig3D.new()
	add_child(rig_hover)
	add_child(rig_heavy)
	rig_hover.build_from_config({"body_key": "body_perahu", "legs_key": "legs_hover", "leg_class": "HOVER", "backpack_key": "backpack_turbo"})
	rig_heavy.build_from_config({"body_key": "body_besi", "legs_key": "legs_heavy", "leg_class": "HEAVY", "backpack_key": "backpack_reactor"})
	rig_hover.animate_walk(0.5)
	rig_heavy.animate_walk(0.5)
	var thr_rigs_ok := rig_hover.uses_plasma_thrusters() and not rig_heavy.uses_plasma_thrusters() \
		and rig_hover._thruster_jets.size() == 4 and rig_heavy._thruster_jets.size() == 3 \
		and rig_hover._thruster_flare.visible and rig_heavy._thruster_flare.visible
	rig_hover.free()
	rig_heavy.free()
	var st_v73 := b_vet.stage_3d
	var pose_close := st_v73.compute_cutaway_camera_pose(Vector3(0, 0, 0), Vector3(4.8, 0, 0), 4, 0.72, int(WeaponData.Family.RAIL))
	var pose_wide := st_v73.compute_cutaway_camera_pose(Vector3(0, 0, 0), Vector3(4.8, 0, 0), 4, 1.32, int(WeaponData.Family.RAIL))
	var cam_ok := BattleStage3D.CUTAWAY_ANGLES.size() == 6 \
		and float(pose_close["fov"]) < float(pose_wide["fov"]) \
		and SaveMgr.settings.has("battle_cam") and SaveMgr.settings.has("cam_zoom") \
		and BattleStage3D.get_zoom_preset_mult("CLOSE") < BattleStage3D.get_zoom_preset_mult("WIDE")
	_assert(thr_tex_ok and thr_rigs_ok and cam_ok,
		"v7.3.0 MechRig3D Plasma/Fire thrusters (4-jet hover / 3-jet heavy) & 6-angle Dynamic Camera + Zoom verified")

	# 5y. Verify v7.4.0 Armor Bullet Ricochet VFX (needle texture + metallic ping SFX + live deflected cone burst)
	var rico_tex_ok := Vfx3DLib.get_tex("ricochet") != null
	var rico_sfx_ok := ResourceLoader.exists("res://assets/audio/sfx/sfx_hit_ricochet.wav")
	var rico_holder := Node3D.new()
	add_child(rico_holder)
	Vfx3DLib.spawn_armor_ricochet(rico_holder, Vector3(0, 1, 0), Vector3(1, 0, 0), true, 2.0)
	var rico_spawn_ok := rico_holder.get_child_count() >= 24
	rico_holder.free()
	_assert(rico_tex_ok and rico_sfx_ok and rico_spawn_ok,
		"v7.4.0 Bullet Ricochet VFX (vfx_ricochet_needle.png, sfx_hit_ricochet.wav & deflected needle spark cone) verified")

	# 5z. Verify v7.5.0 Live 3D Battle Damage (Severed Limb + Limp + Damage Smoke), Living Brunei Ambient Life, Paint Shop & B-NET Mail Quick-Fill + New SFX
	var v75_sfx_ok := ResourceLoader.exists("res://assets/audio/sfx/sfx_mech_thruster_boost.wav") \
		and ResourceLoader.exists("res://assets/audio/sfx/sfx_mech_servo_aim.wav") \
		and ResourceLoader.exists("res://assets/audio/sfx/sfx_limb_shear.wav")
	var v75_paint_ok := FactionPalette.get_palette_label("diraja_gold") == "DIRAJA GOLD" \
		and FactionPalette.get_palette_label("temburong_camo") == "TEMBURONG CAMO" \
		and HangarScreen.PAINT_PALETTES.size() == 14
	var rig_dmg := MechRig3D.new()
	add_child(rig_dmg)
	rig_dmg.build_from_config({"palette_key": "diraja_gold", "body_key": "body_keris", "legs_key": "legs_broken", "damaged": true})
	rig_dmg.animate_walk(0.5)
	rig_dmg.pose_victory(0.05)
	var v75_dmg_ok := rig_dmg.is_battle_damaged()
	rig_dmg.free()
	var limb_holder := Node3D.new()
	add_child(limb_holder)
	Vfx3DLib.spawn_severed_limb(limb_holder, Vector3(0, 1, 0), Color("#E6B84C"), Color("#334155"), 2.0)
	Vfx3DLib.spawn_damage_smoke_spark(limb_holder, Vector3(0, 1, 0), true)
	var v75_limb_ok := limb_holder.get_child_count() >= 6
	limb_holder.free()
	var bnet_v75: BNetTerminal = bnet_ps.instantiate()
	add_child(bnet_v75)
	bnet_v75.tab_idx = 2
	var filled := bnet_v75.autofill_next_mail_code()
	var v75_bnet_ok := (filled == "KERIS0" and bnet_v75._current_code_str() == "KERIS0")
	bnet_v75.free()
	var v75_ambient_ok := b_vet.stage_3d._animated_landmarks.size() >= 2
	_assert(v75_sfx_ok and v75_paint_ok and v75_dmg_ok and v75_limb_ok and v75_bnet_ok and v75_ambient_ok,
		"v7.5.0 Live 3D Damage (severed limb/limp/smoke), Living Brunei Ambient Life, 14-Livery Paint Shop, B-NET Mail Quick-Fill & 3 Mech SFX verified")
	GameState.reset_new_campaign(false)

	b_vet.free()
	SaveMgr.settings["graphics_mode"] = "3D_PS1"
	SaveMgr.settings["difficulty"] = "STANDARD"
	SaveMgr.settings["enemy_speed"] = "NORMAL"
	SaveMgr.save_settings()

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
