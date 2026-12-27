class_name BattleScene
extends Node2D
## Full Campaign Tactical Battle Controller (640x480 Gamepad-Native)
## Loads any of the 23 Main Missions, 7 Side Ops, or 3 VR Simulator Trials across all 4 Brunei Districts,
## deploys customized Squad Enggang mechs from GameState, supports Belait Hydrogen Pipeline blasts,
## Pilot Ejection & Field Capture, and Mid-Battle Quick-Suspend saves.

enum State { DIALOGUE, DEPLOY_PHASE, CURSOR_FREE, MOVE_PREVIEW, ACTION_MENU, TARGET_SELECT, BUSY, PAUSE_MENU, MISSION_END }

signal _mid_dlg_finished

var state: State = State.DIALOGUE
var mission_cfg: Dictionary = {}
var turn_number: int = 1
var arena_wave: int = 1
var arena_total_waves: int = 1
var is_player_phase: bool = true
var pause_idx: int = 0
var _outro_mode: bool = false
var _mid_battle_dlg: bool = false
var _last_victory: bool = false
var _boss_bark_fired: bool = false
var _boss_clash_fired: bool = false
var _manual_facing_set: bool = false
var _resumed_from_quick: bool = false
var deploy_zone: Array[Vector2i] = []
var _deploy_selected: MechUnit = null
var manual_visible: bool = false
var manual_page: int = 0
var pilot_stats: Dictionary = {}   # unit_id -> {callsign, dmg, kills, links}
var prof_rank_ups: Array[String] = []

var grid: TacticalGrid
var stage_3d: BattleStage3D = null
var cutaway: CutawayStage
var units: Array[MechUnit] = []
var selected_unit: MechUnit = null
var move_origin_pos: Vector2i = Vector2i.ZERO
var move_origin_ap: int = 0

var action_items: Array[Dictionary] = []
var action_idx: int = 0
var active_weapon: WeaponData = null
var valid_targets: Array[MechUnit] = []
var target_idx: int = 0

var threat_visible: bool = false
var perf_visible: bool = false
var inspect_visible: bool = false
var frames_captured: int = 0
var salvaged_weapons: Array[String] = []
var total_player_dmg_taken: int = 0
var battle_log: Array[String] = []

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _camera: Camera2D
var _weather_fx: AnimatedSprite2D
var _weather_overlay: WeatherOverlay

var _dialogue_lines: Array[Dictionary] = []
var _dialogue_idx: int = 0
var _dlg_full_text: String = ""
var _dlg_char_pos: float = 0.0
var _dlg_blip_accum: int = 0
var _dlg_pulse: float = 0.0
var _dlg_voice_pitch: float = 0.0
var _dlg_count_lbl: Label
var _dlg_arrow: Control

var _hud: CanvasLayer
var _top_bar: ColorRect
var _top_lbl: Label
var _top_icons: Control
var _unit_card: ColorRect
var _unit_portrait: TextureRect
var _unit_card_lbl: Label
var _paper_doll: Control
var _unit_bars: Control
var _preview_card: ColorRect
var _enemy_portrait: TextureRect
var _preview_lbl: Label
var _preview_bars: Control
var _action_box: ColorRect
var _action_list: MenuList
var _prompt_lbl: PromptBar
var _banner_box: ColorRect
var _banner_lbl: Label
var _dlg_box: ColorRect
var _dlg_portrait: TextureRect
var _dlg_speaker: Label
var _dlg_text: Label
var _perf_lbl: Label
var _minimap: Control
var _inspect_box: ColorRect
var _inspect_portrait: TextureRect
var _inspect_lbl: Label
var _inspect_badges: Control
var _inspect_coating: String = ""
var _end_box: ColorRect
var _end_lbl: Label
var _end_stamp: Control
var _end_rank: String = ""


func _ready() -> void:
	_rng.randomize()
	mission_cfg = CampaignDatabase.get_mission(GameState.active_mission_id)
	arena_wave = 1
	if bool(mission_cfg.get("is_arena", false)):
		arena_total_waves = maxi(1, CampaignDatabase.get_arena_waves(String(mission_cfg["id"])).size())
	else:
		arena_total_waves = 1

	grid = TacticalGrid.new()
	add_child(grid)
	grid.load_mission_map(String(mission_cfg["district"]), int(mission_cfg["variant"]), String(mission_cfg["weather"]))

	_camera = Camera2D.new()
	_camera.position = Vector2(320, 224)
	_camera.position_smoothing_enabled = true
	_camera.position_smoothing_speed = 10.0
	add_child(_camera)

	cutaway = CutawayStage.new()
	add_child(cutaway)
	cutaway.set_district_backdrop(String(mission_cfg["district"]))

	stage_3d = BattleStage3D.new()
	add_child(stage_3d)
	stage_3d.build_map(grid)

	_spawn_mission_units()
	_apply_graphics_mode()
	_build_hud()
	var w_str := String(mission_cfg["weather"])
	if w_str == "RAIN":
		_spawn_rain_overlay()
	if w_str == "MIST" or w_str == "GALE":
		_spawn_procedural_weather(w_str)
	elif String(mission_cfg["district"]) == "TEMBURONG":
		_spawn_procedural_weather("FIREFLIES")

	if _weather_fx != null:
		_weather_fx.visible = not is_3d_mode()
	if _weather_overlay != null:
		_weather_overlay.visible = not is_3d_mode()

	AudioMgr.play_bgm(String(mission_cfg["bgm"]))
	if w_str == "RAIN":
		AudioMgr.play_ambience("amb_rain")
	elif w_str == "GALE":
		AudioMgr.play_ambience("amb_gale")
	elif String(mission_cfg["district"]) == "BRUNEI_MUARA" and int(mission_cfg["variant"]) == 1:
		AudioMgr.play_ambience("amb_river")
	else:
		AudioMgr.stop_ambience()

	if not GameState.pending_quick_state.is_empty():
		_resumed_from_quick = true
		_apply_quick_snapshot(GameState.pending_quick_state)
		GameState.pending_quick_state.clear()
		SaveMgr.clear_quick_suspend()
		_finish_dialogue()
	else:
		_start_dialogue(mission_cfg.get("intro", []), false)


func _spawn_mission_units() -> void:
	var wpns := CampaignDatabase.get_weapons()
	var sks := CampaignDatabase.get_skills()

	# Deploy customized Squad Enggang pilots from GameState (up to 4-5 slots on bottom edge)
	deploy_zone.clear()
	var deploy_slots: Array[Vector2i] = [Vector2i(4, 10), Vector2i(7, 10), Vector2i(5, 11), Vector2i(6, 11), Vector2i(3, 10)]
	var extra_deploy: Array[Vector2i] = [Vector2i(2, 10), Vector2i(8, 10), Vector2i(4, 11), Vector2i(7, 11), Vector2i(5, 10), Vector2i(6, 10)]
	var roster := GameState.get_deployable_pilots()
	for i in range(mini(roster.size(), deploy_slots.size())):
		var p: Dictionary = roster[i]
		var slot_pos := deploy_slots[i]
		if not grid.is_walkable(slot_pos):
			slot_pos = Vector2i(5, 10)
		if not (slot_pos in deploy_zone):
			deploy_zone.append(slot_pos)
		pilot_stats[String(p["id"])] = {"callsign": String(p["callsign"]), "dmg": 0, "kills": 0, "links": 0}
		var p_skills: Array[SkillData] = []
		for sid in p.get("skills", []):
			if sks.has(sid):
				p_skills.append(sks[sid])
		var bp := GameState.get_pilot_backpack(p)
		_create_unit({
			"id": p["id"], "pilot": p["pilot"], "callsign": p["callsign"], "mech": p["mech"],
			"team": MechUnit.Team.PLAYER, "palette": p["palette"], "portrait": p["portrait"],
			"pos": slot_pos, "facing": Vector2i.UP, "leg_class": p["leg_class"],
			"coating": String(p.get("coating", "COMPOSITE")),
			"body_key": p["body_key"], "legs_key": p["legs_key"],
			"body_hp": int(p["body_hp"]), "arm_hp": int(p["arm_hp"]), "leg_hp": int(p["leg_hp"]),
			"armor": int(p["armor"]), "evade": int(p["evade"]), "max_ap": GameState.calc_effective_max_ap(p),
			"r_wpn": wpns.get(String(p["r_wpn"]), null), "l_wpn": wpns.get(String(p["l_wpn"]), null),
			"shield": bool(p["shield"]), "hex_shield": int(p.get("hex_shield", 0)),
			"repair": int(bp["repair"]), "salvage_range": int(bp["salvage_range"]),
			"emp_resist": bool(bp["emp_resist"]), "backpack_name": String(bp["name"]),
			"backpack_sprite_key": String(bp.get("sprite_key", "backpack_std")),
			"weight": GameState.calc_loadout_weight(p), "output": GameState.calc_effective_output(p), "skills": p_skills,
			"faction": "PLAYER", "proficiency": p.get("proficiency", {}).duplicate(true)
		})
	for ex in extra_deploy:
		if grid.is_walkable(ex) and not (ex in deploy_zone) and deploy_zone.size() < 9:
			deploy_zone.append(ex)

	# Optional Escort Convoy unit (M3 SOAS Span, S2 Tamu Dawn Supply Run)
	if bool(mission_cfg.get("escort_convoy", false)):
		var cpos := Vector2i(5, 9)
		if not grid.is_walkable(cpos):
			cpos = Vector2i(5, 8)
		_create_unit({
			"id": "convoy_01", "pilot": "Escort Convoy", "callsign": "CONVOY-01", "mech": "Wawasan Supply Carrier",
			"team": MechUnit.Team.PLAYER, "faction": "PLAYER", "is_convoy": true,
			"palette": "meiling", "portrait": "res://assets/portraits/portrait_meiling.png",
			"pos": cpos, "facing": Vector2i.UP, "leg_class": "HOVER",
			"body_key": "body_keris", "legs_key": "legs_hover",
			"body_hp": 160, "arm_hp": 80, "leg_hp": 90, "armor": 14, "evade": 12, "max_ap": 10,
			"r_wpn": null, "l_wpn": null, "shield": true, "repair": 1, "salvage_range": 1,
			"weight": 75, "output": 100, "skills": []
		})

	# Spawn mission enemies from CampaignDatabase
	var idx := 0
	for ed in mission_cfg.get("enemies", []):
		idx += 1
		var arch := String(ed["arch"])
		var pos: Vector2i = ed["pos"]
		_spawn_enemy_archetype(arch, pos, idx, wpns, sks)

	if not units.is_empty():
		grid.cursor_tile = units[0].grid_pos
	_sync_unit_transforms()
	for u in units:
		u.refresh_turn_ap(grid.is_relay_tile(u.grid_pos))


func _spawn_enemy_archetype(arch: String, pos: Vector2i, idx: int, wpns: Dictionary, sks: Dictionary) -> void:
	var cfg: Dictionary = {}
	match arch:
		"echo":
			cfg = {"id": "echo_%d" % idx, "pilot": "Sentinel AI", "callsign": "ECHO-DRONE %02d" % idx, "mech": "Gema-1",
				"palette": "hantu", "portrait": "res://assets/portraits/portrait_hantu.png",
				"leg_class": "HOVER", "coating": "OBSIDIAN_HEX", "body_key": "body_hantu", "legs_key": "legs_hover",
				"body_hp": 95, "arm_hp": 52, "leg_hp": 60, "armor": 8, "evade": 16,
				"r_wpn": wpns["hpulse"], "l_wpn": null, "shield": false, "hex_shield": 0, "skills": [sks["over"]]}
		"lancer":
			cfg = {"id": "lancer_%d" % idx, "pilot": "Signal Proxy", "callsign": "SIGNAL LANCER %02d" % idx, "mech": "Tombak-2",
				"palette": "hantu", "portrait": "res://assets/portraits/portrait_hantu.png",
				"leg_class": "BIPED", "coating": "OBSIDIAN_HEX", "body_key": "body_hantu", "legs_key": "legs_biped",
				"body_hp": 115, "arm_hp": 62, "leg_hp": 72, "armor": 10, "evade": 14,
				"r_wpn": wpns["hlance"], "l_wpn": wpns["hpulse"], "shield": false, "hex_shield": 0, "skills": [sks["armb"]]}
		"strider":
			cfg = {"id": "strider_%d" % idx, "pilot": "Signal Sniper", "callsign": "RESONANCE STRIDER", "mech": "Jangkung-3",
				"palette": "hantu", "portrait": "res://assets/portraits/portrait_hantu.png",
				"leg_class": "BIPED", "coating": "OBSIDIAN_HEX", "body_key": "body_strider", "legs_key": "legs_biped",
				"body_hp": 110, "arm_hp": 58, "leg_hp": 68, "armor": 9, "evade": 12,
				"r_wpn": wpns["hrail"], "l_wpn": wpns["hpulse"], "shield": false, "hex_shield": 0, "skills": [sks["corep"], sks["snipe"]]}
		"monolith":
			cfg = {"id": "mono_%d" % idx, "pilot": "Proxy Bastion", "callsign": "AEGIS MONOLITH", "mech": "Benteng-4",
				"palette": "hantu", "portrait": "res://assets/portraits/portrait_hantu.png",
				"leg_class": "HEAVY", "coating": "OBSIDIAN_HEX", "body_key": "body_monolith", "legs_key": "legs_heavy",
				"body_hp": 145, "arm_hp": 78, "leg_hp": 88, "armor": 13, "evade": 6,
				"r_wpn": wpns["hpulse"], "l_wpn": null, "shield": true, "hex_shield": 70, "skills": [sks["brace"]]}
		"meridian":
			cfg = {"id": "mer_%d" % idx, "pilot": "Meridian Merc", "callsign": "TALON TROOPER %02d" % idx, "mech": "Talon-M5",
				"palette": "meridian", "portrait": "res://assets/portraits/portrait_vance.png",
				"leg_class": "BIPED", "coating": "CERAMIC", "body_key": "body_meridian", "legs_key": "legs_biped",
				"body_hp": 130, "arm_hp": 70, "leg_hp": 82, "armor": 11, "evade": 16,
				"r_wpn": wpns["talon_rifle"], "l_wpn": wpns["vkeris"], "shield": true, "hex_shield": 0, "skills": [sks["dtap"], sks["revenge"]]}
		"meridian_ace":
			cfg = {"id": "vance_%d" % idx, "pilot": "Vespera Vance", "callsign": "VALKYRIE-0", "mech": "Talon-M7 Sovereign",
				"palette": "meridian", "portrait": "res://assets/portraits/portrait_vance.png",
				"leg_class": "HOVER", "coating": "CERAMIC", "body_key": "body_meridian", "legs_key": "legs_hover", "backpack_sprite_key": "backpack_turbo",
				"body_hp": 180, "arm_hp": 96, "leg_hp": 105, "armor": 14, "evade": 20, "max_ap": 16, "repair": 1,
				"r_wpn": wpns["talon_rifle"], "l_wpn": wpns["vkeris3"], "shield": true, "hex_shield": 50, "skills": [sks["over"], sks["salvo"], sks["dtap"], sks["guard"]]}
		"conductor":
			cfg = {"id": "cond_%d" % idx, "pilot": "Resonance Proxy", "callsign": "CONDUCTOR PEMANDU", "mech": "Pemandu-X",
				"palette": "hantu", "portrait": "res://assets/portraits/portrait_hantu.png",
				"leg_class": "HOVER", "coating": "OBSIDIAN_HEX", "body_key": "body_hantu", "legs_key": "legs_hover", "backpack_sprite_key": "backpack_reactor",
				"body_hp": 195, "arm_hp": 100, "leg_hp": 110, "armor": 14, "evade": 16, "max_ap": 16, "repair": 1,
				"r_wpn": wpns["hrail"], "l_wpn": wpns["hlance"], "shield": false, "hex_shield": 90, "skills": [sks["over"], sks["armb"], sks["siphon"]]}
		_: # prime_conductor
			cfg = {"id": "prime_%d" % idx, "pilot": "Sentinel Archive", "callsign": "SUARA PERTAMA (APEX)", "mech": "Prime Conductor",
				"palette": "hantu", "portrait": "res://assets/portraits/portrait_hantu.png",
				"leg_class": "HEAVY", "coating": "OBSIDIAN_HEX", "body_key": "body_prime", "legs_key": "legs_heavy", "backpack_sprite_key": "backpack_reactor",
				"body_hp": 260, "arm_hp": 125, "leg_hp": 135, "armor": 16, "evade": 12, "max_ap": 18, "repair": 1,
				"r_wpn": wpns["hrail"], "l_wpn": wpns["hpulse"], "shield": true, "hex_shield": 120, "skills": [sks["over"], sks["corep"], sks["siphon"], sks["brace"]]}

	cfg["team"] = MechUnit.Team.ENEMY
	cfg["faction"] = "MERIDIAN" if (arch == "meridian" or arch == "meridian_ace") else "HANTU"
	cfg["pos"] = pos
	cfg["facing"] = Vector2i.DOWN
	var diff := String(SaveMgr.settings.get("difficulty", "STANDARD"))
	if diff == "ACE" or diff == "VETERAN":
		var hp_mult := 1.45 if diff == "VETERAN" else 1.25
		var ap_add := 4 if diff == "VETERAN" else 2
		cfg["body_hp"] = int(round(float(cfg["body_hp"]) * hp_mult))
		cfg["arm_hp"] = int(round(float(cfg["arm_hp"]) * hp_mult))
		cfg["leg_hp"] = int(round(float(cfg["leg_hp"]) * hp_mult))
		cfg["max_ap"] = int(cfg.get("max_ap", 12)) + ap_add
		if diff == "VETERAN" and int(cfg.get("hex_shield", 0)) > 0:
			cfg["hex_shield"] = int(cfg["hex_shield"]) + 30
	_create_unit(cfg)


func _create_unit(cfg: Dictionary) -> MechUnit:
	var u := MechUnit.new()
	u.unit_id = cfg["id"]
	u.pilot_name = cfg["pilot"]
	u.callsign = cfg["callsign"]
	u.mech_name = cfg["mech"]
	u.team = cfg["team"]
	u.faction = String(cfg.get("faction", "PLAYER" if u.team == MechUnit.Team.PLAYER else "HANTU"))
	u.is_convoy = bool(cfg.get("is_convoy", false))
	u.palette_key = cfg["palette"]
	u.portrait_path = cfg["portrait"]
	var prof_dict: Variant = cfg.get("proficiency", {})
	if prof_dict is Dictionary and not prof_dict.is_empty():
		u.proficiency = prof_dict.duplicate(true)
	u.grid_pos = cfg["pos"]
	u.facing = cfg["facing"]
	u.leg_class = cfg["leg_class"]
	u.coating = cfg.get("coating", "COMPOSITE")
	u.body_sprite_key = cfg["body_key"]
	u.legs_sprite_key = cfg["legs_key"]
	u.backpack_sprite_key = String(cfg.get("backpack_sprite_key", "backpack_std"))
	u.max_ap = int(cfg.get("max_ap", 12))
	var bhp: int = cfg["body_hp"]
	var ahp: int = cfg["arm_hp"]
	var lhp: int = cfg["leg_hp"]
	var arm: int = cfg["armor"]
	u.parts = {
		"body": {"hp": bhp, "max_hp": bhp, "armor": arm},
		"l_arm": {"hp": ahp, "max_hp": ahp, "armor": maxi(6, arm - 2)},
		"r_arm": {"hp": ahp, "max_hp": ahp, "armor": maxi(6, arm - 2)},
		"legs": {"hp": lhp, "max_hp": lhp, "armor": maxi(7, arm - 1)},
	}
	u.base_evade = cfg["evade"]
	u.r_weapon = cfg["r_wpn"]
	u.l_weapon = cfg["l_wpn"]
	u.has_shield = cfg.get("shield", false)
	u.hex_shield_max = cfg.get("hex_shield", 0)
	u.hex_shield_hp = u.hex_shield_max
	u.repair_charges = cfg.get("repair", 0)
	u.salvage_range = cfg.get("salvage_range", 1)
	u.emp_resist = bool(cfg.get("emp_resist", false))
	u.backpack_name = String(cfg.get("backpack_name", "Standard Pack"))
	u.total_weight = cfg.get("weight", 85)
	u.total_output = cfg.get("output", 100)
	for s in cfg.get("skills", []):
		u.skills.append(s)
	add_child(u)
	units.append(u)
	return u


func build_quick_snapshot() -> Dictionary:
	var u_arr: Array[Dictionary] = []
	for u in units:
		u_arr.append({
			"id": u.unit_id, "x": u.grid_pos.x, "y": u.grid_pos.y,
			"ap": u.current_ap, "parts": u.parts.duplicate(true),
			"hex": u.hex_shield_hp, "ejected": u.pilot_ejected,
			"captured": u.captured, "destroyed": u.destroyed,
			"emp": u.emp_jam_turns, "rep": u.repair_charges
		})
	return {
		"mission_id": GameState.active_mission_id,
		"is_side_or_sim": GameState.is_side_or_sim,
		"turn": turn_number,
		"frames_captured": frames_captured,
		"dmg_taken": total_player_dmg_taken,
		"units": u_arr,
	}


func _apply_quick_snapshot(snap: Dictionary) -> void:
	turn_number = int(snap.get("turn", 1))
	frames_captured = int(snap.get("frames_captured", 0))
	total_player_dmg_taken = int(snap.get("dmg_taken", 0))
	GameState.is_side_or_sim = bool(snap.get("is_side_or_sim", false))
	var by_id: Dictionary = {}
	for u in units:
		by_id[u.unit_id] = u
	for ud in snap.get("units", []):
		var uid := String(ud["id"])
		if by_id.has(uid):
			var u: MechUnit = by_id[uid]
			u.grid_pos = Vector2i(int(ud["x"]), int(ud["y"]))
			u.current_ap = int(ud["ap"])
			u.parts = ud["parts"].duplicate(true)
			u.hex_shield_hp = int(ud["hex"])
			u.pilot_ejected = bool(ud["ejected"])
			u.captured = bool(ud["captured"])
			u.destroyed = bool(ud["destroyed"])
			u.emp_jam_turns = int(ud["emp"])
			u.repair_charges = int(ud["rep"])
	_sync_unit_transforms()


func is_3d_mode() -> bool:
	return String(SaveMgr.settings.get("graphics_mode", "3D_PS1")) == "3D_PS1"


func _apply_graphics_mode() -> void:
	var use_3d := is_3d_mode()
	if stage_3d != null:
		stage_3d.visible = use_3d
		if use_3d:
			stage_3d.sync_units(units, true)
			stage_3d.snap_camera_to_tile(grid.cursor_tile)
	if grid != null:
		grid.visible = not use_3d
	# Use true 3D weather particles in 3D_PS1 mode (keep 2D weather CanvasLayers for 2D_PIXEL!)
	if _weather_fx != null:
		_weather_fx.visible = not use_3d
	if _weather_overlay != null:
		_weather_overlay.visible = not use_3d
	_sync_unit_transforms()


func _sync_unit_transforms() -> void:
	var use_3d := is_3d_mode()
	for u in units:
		u.visible = u.is_alive() and not use_3d
		if not u.is_alive():
			continue
		u.position = grid.grid_to_world(u.grid_pos)
		u.z_index = (u.grid_pos.x + u.grid_pos.y) * 10 + 5
		u.refresh_modular_sprites()
	if use_3d and stage_3d != null:
		stage_3d.sync_units(units, true)


func _spawn_rain_overlay() -> void:
	var sf := VfxMgr.get_sprite_frames("rain", 1)
	if sf == null:
		return
	var weather_layer := CanvasLayer.new()
	weather_layer.layer = 5
	add_child(weather_layer)
	_weather_fx = AnimatedSprite2D.new()
	_weather_fx.sprite_frames = sf
	_weather_fx.position = Vector2(320, 240)
	_weather_fx.scale = Vector2(5.0, 4.0)
	_weather_fx.modulate = Color(0.8, 0.95, 1.0, 0.28)
	_weather_fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	weather_layer.add_child(_weather_fx)
	_weather_fx.play("play")


func _spawn_procedural_weather(w_mode: String) -> void:
	var w_layer := CanvasLayer.new()
	w_layer.layer = 5
	add_child(w_layer)
	_weather_overlay = WeatherOverlay.new()
	_weather_overlay.configure(w_mode)
	w_layer.add_child(_weather_overlay)


func _spawn_map_popup(world_pos: Vector2, text: String, col: Color, tile_override: Vector2i = Vector2i(-1, -1)) -> void:
	if is_3d_mode() and stage_3d != null:
		var t := tile_override if grid.in_bounds(tile_override) else grid.cursor_tile
		stage_3d.spawn_map_popup_3d(t, text, col)
		return
	var lbl := Label.new()
	lbl.text = text
	lbl.position = (world_pos + Vector2(-38, -42)).round()
	lbl.z_index = 450
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color("#0B1220"))
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.add_theme_font_size_override("font_size", 11)
	add_child(lbl)
	var tw := create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 20.0, 0.70)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.70)
	tw.finished.connect(lbl.queue_free)


func claim_salvaged_gear(u: MechUnit) -> String:
	var loot_names: PackedStringArray = []
	# Salvage enemy Body Chassis & Armor Coating into Mobile Hangar (True FM3 Wanzer Shop!)
	if GameState.unlock_chassis(u.body_sprite_key):
		var ch_cat := CampaignDatabase.get_chassis_catalog()
		var ch_name := String(ch_cat[u.body_sprite_key]["name"])
		salvaged_weapons.append("[BODY] " + ch_name)
		loot_names.append(ch_name + " Hull")
	if GameState.unlock_coating(u.coating):
		var c_cat := CampaignDatabase.get_coating_catalog()
		var c_name := String(c_cat[u.coating]["name"])
		salvaged_weapons.append("[COAT] " + c_name)
	for w in [u.r_weapon, u.l_weapon]:
		if w != null and not (w.id in GameState.weapon_inventory):
			GameState.weapon_inventory.append(w.id)
			salvaged_weapons.append(w.display_name)
			loot_names.append(w.display_name)
			break
	return " + ".join(loot_names)


func _build_hud() -> void:
	_hud = CanvasLayer.new()
	_hud.layer = 10
	add_child(_hud)

	# 1. FM3 Top Brushed-Silver Translucent Info Bar (Images 1 & 3)
	_top_bar = UiTheme.make_fm3_silver_bar(Vector2(10, 6), Vector2(620, 24), 0.86)
	_hud.add_child(_top_bar)
	_top_icons = Control.new()
	_top_icons.position = Vector2(10, 6)
	_top_icons.size = Vector2(620, 24)
	_top_icons.draw.connect(_draw_top_icons)
	_hud.add_child(_top_icons)
	_top_lbl = _lbl(Vector2(34, 10), Vector2(574, 18), Color("#F8FAFC"), 11)
	_top_lbl.add_theme_color_override("font_outline_color", Color("#000000"))
	_top_lbl.add_theme_constant_override("outline_size", 2)
	_hud.add_child(_top_lbl)

	# 2. FM3 Top Enemy Target Exchange Strip (shown cleanly during TARGET_SELECT - Image 1!)
	_preview_card = ColorRect.new()
	_preview_card.color = Color(0.03, 0.045, 0.08, 0.80)
	_preview_card.position = Vector2(10, 32)
	_preview_card.size = Vector2(620, 76)
	_preview_card.visible = false
	_hud.add_child(_preview_card)
	_preview_bars = Control.new()
	_preview_bars.size = Vector2(620, 76)
	_preview_bars.draw.connect(_draw_preview_bars)
	_preview_card.add_child(_preview_bars)
	_enemy_portrait = TextureRect.new()
	_enemy_portrait.position = Vector2(552, 2)
	_enemy_portrait.size = Vector2(62, 72)
	_enemy_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview_card.add_child(_enemy_portrait)
	_preview_lbl = _lbl(Vector2(246, 8), Vector2(298, 62), Color("#F8FAFC"), 10)
	_preview_lbl.add_theme_constant_override("line_spacing", 1)
	_preview_lbl.add_theme_color_override("font_outline_color", Color("#000000"))
	_preview_lbl.add_theme_constant_override("outline_size", 2)
	_preview_card.add_child(_preview_lbl)

	# 3. FM3 Full-Width Translucent Bottom Unit HUD (Portrait + AP + Weapon Card + Slanted Gradient Bars - Image 3!)
	_unit_card = ColorRect.new()
	_unit_card.color = Color(0.025, 0.038, 0.068, 0.84)
	_unit_card.position = Vector2(0, 376)
	_unit_card.size = Vector2(640, 80)
	_hud.add_child(_unit_card)
	var u_line := ColorRect.new()
	u_line.color = Color(0.75, 0.82, 0.90, 0.55)
	u_line.size = Vector2(640, 1)
	_unit_card.add_child(u_line)

	_unit_portrait = TextureRect.new()
	_unit_portrait.position = Vector2(10, 4)
	_unit_portrait.size = Vector2(62, 72)
	_unit_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_unit_card.add_child(_unit_portrait)

	_unit_bars = Control.new()
	_unit_bars.position = Vector2(0, 0)
	_unit_bars.size = Vector2(640, 80)
	_unit_bars.draw.connect(_draw_unit_bars)
	_unit_card.add_child(_unit_bars)

	_paper_doll = Control.new()
	_paper_doll.position = Vector2(10, 4)
	_paper_doll.size = Vector2(62, 72)
	_paper_doll.visible = false
	_paper_doll.draw.connect(_draw_paper_doll)
	_unit_card.add_child(_paper_doll)

	# Empty-tile / objective info label (only shown when no unit is under cursor)
	_unit_card_lbl = _lbl(Vector2(16, 10), Vector2(608, 60), Color("#F8FAFC"), 10)
	_unit_card_lbl.add_theme_constant_override("line_spacing", 1)
	_unit_card_lbl.add_theme_color_override("font_outline_color", Color("#000000"))
	_unit_card_lbl.add_theme_constant_override("outline_size", 2)
	_unit_card.add_child(_unit_card_lbl)

	# 4. FM3 Top-Left Floating Action / Weapon Selector (Brushed Silver Header - Image 1!)
	_action_box = UiTheme.make_fm3_silver_bar(Vector2(12, 114), Vector2(226, 198), 0.90)
	_action_box.visible = false
	_hud.add_child(_action_box)
	_action_list = MenuList.new()
	_action_list.position = Vector2(4, 4)
	_action_list.size = Vector2(218, 190)
	_action_box.add_child(_action_list)

	_prompt_lbl = PromptBar.new()
	_prompt_lbl.position = Vector2(0, 456)
	_prompt_lbl.size = Vector2(640, 24)
	_hud.add_child(_prompt_lbl)

	_banner_box = ColorRect.new()
	_banner_box.color = Color(0.038, 0.068, 0.130, 0.94)
	_banner_box.position = Vector2(0, 206)
	_banner_box.size = Vector2(640, 50)
	_banner_box.visible = false
	_hud.add_child(_banner_box)
	var b_top := ColorRect.new()
	b_top.color = UiTheme.GOLD
	b_top.size = Vector2(640, 2)
	_banner_box.add_child(b_top)
	var b_bot := ColorRect.new()
	b_bot.color = UiTheme.CYAN
	b_bot.position = Vector2(0, 48)
	b_bot.size = Vector2(640, 2)
	_banner_box.add_child(b_bot)
	_banner_lbl = _lbl(Vector2(16, 8), Vector2(608, 34), Color("#E6B84C"), 16)
	_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_banner_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	_banner_box.add_child(_banner_lbl)

	# 5. FM3 Top Dialogue Bar (Framed Portrait + Brushed-Silver Header + 13px Typewriter Box!)
	_dlg_box = ColorRect.new()
	_dlg_box.color = Color(0, 0, 0, 0)
	_dlg_box.position = Vector2(10, 10)
	_dlg_box.size = Vector2(620, 108)
	_dlg_box.visible = false
	_hud.add_child(_dlg_box)
	var p_frame := UiTheme.make_fm3_panel(Vector2(0, 0), Vector2(88, 106), "", UiTheme.CYAN, 0.96)
	_dlg_box.add_child(p_frame)
	_dlg_portrait = TextureRect.new()
	_dlg_portrait.position = Vector2(4, 4)
	_dlg_portrait.size = Vector2(80, 98)
	_dlg_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dlg_box.add_child(_dlg_portrait)
	var dlg_panel := UiTheme.make_fm3_panel(Vector2(94, 0), Vector2(526, 106), "", UiTheme.GOLD, 0.94)
	_dlg_box.add_child(dlg_panel)
	var spk_bar := UiTheme.make_fm3_silver_bar(Vector2(96, 2), Vector2(522, 22), 0.96)
	_dlg_box.add_child(spk_bar)
	_dlg_speaker = _lbl(Vector2(106, 5), Vector2(420, 18), Color("#FEF08A"), 12)
	_dlg_speaker.add_theme_color_override("font_outline_color", Color("#000000"))
	_dlg_speaker.add_theme_constant_override("outline_size", 2)
	_dlg_box.add_child(_dlg_speaker)
	_dlg_count_lbl = _lbl(Vector2(540, 6), Vector2(72, 16), Color("#E2E8F0"), 10)
	_dlg_count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_dlg_box.add_child(_dlg_count_lbl)
	_dlg_text = _lbl(Vector2(106, 28), Vector2(502, 58), Color("#F8FAFC"), 13)
	_dlg_text.autowrap_mode = TextServer.AUTOWRAP_WORD
	_dlg_text.add_theme_constant_override("line_spacing", 2)
	_dlg_box.add_child(_dlg_text)
	_dlg_arrow = Control.new()
	_dlg_arrow.position = Vector2(598, 86)
	_dlg_arrow.size = Vector2(14, 14)
	_dlg_arrow.draw.connect(func() -> void:
		if _dlg_char_pos >= float(_dlg_full_text.length()):
			var bob := sin(_dlg_pulse * 7.0) * 2.0
			var tri := PackedVector2Array([Vector2(1, 2 + bob), Vector2(11, 2 + bob), Vector2(6, 10 + bob)])
			_dlg_arrow.draw_colored_polygon(tri, Color("#FDE047"))
	)
	_dlg_box.add_child(_dlg_arrow)
	var dlg_hint := Control.new()
	dlg_hint.position = Vector2(436, 84)
	dlg_hint.size = Vector2(158, 18)
	dlg_hint.draw.connect(func() -> void:
		var f: Font = UiTheme.get_font()
		UiTheme.draw_button_glyph(dlg_hint, Vector2(0, 9), "A")
		dlg_hint.draw_string(f, Vector2(17, 12.5), "Next", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, UiTheme.TEXT_MAIN)
		UiTheme.draw_button_glyph(dlg_hint, Vector2(56, 9), "START")
		dlg_hint.draw_string(f, Vector2(93, 12.5), "Skip", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, UiTheme.TEXT_DIM)
	)
	_dlg_box.add_child(dlg_hint)

	_perf_lbl = _lbl(Vector2(452, 34), Vector2(180, 48), Color("#6FFFE9"), 10)
	_perf_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_perf_lbl.visible = false
	_hud.add_child(_perf_lbl)

	# Crisp 64x64 Top-Right Tactical Minimap (hidden when Target Strip is active)
	_minimap = Control.new()
	_minimap.position = Vector2(564, 36)
	_minimap.size = Vector2(66, 66)
	_minimap.draw.connect(_draw_minimap)
	_hud.add_child(_minimap)

	# Unified v7.1 FM3 Full Unit Inspection / Combat Log / Tactical Manual Card
	_inspect_box = UiTheme.make_fm3_panel(Vector2(44, 48), Vector2(552, 314), "// TACTICAL INTELLIGENCE", UiTheme.CYAN, 0.96)
	_inspect_box.visible = false
	_hud.add_child(_inspect_box)
	var ip_frame := ColorRect.new()
	ip_frame.position = Vector2(12, 26)
	ip_frame.size = Vector2(100, 116)
	ip_frame.color = Color("#475569")
	_inspect_box.add_child(ip_frame)
	_inspect_portrait = TextureRect.new()
	_inspect_portrait.position = Vector2(14, 28)
	_inspect_portrait.size = Vector2(96, 112)
	_inspect_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_inspect_box.add_child(_inspect_portrait)
	_inspect_badges = Control.new()
	_inspect_badges.position = Vector2(12, 150)
	_inspect_badges.size = Vector2(100, 152)
	_inspect_badges.draw.connect(_draw_inspect_badges)
	_inspect_box.add_child(_inspect_badges)
	_inspect_lbl = _lbl(Vector2(124, 26), Vector2(416, 278), Color("#F1F5F9"), 11)
	_inspect_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	_inspect_lbl.add_theme_constant_override("line_spacing", 2)
	_inspect_box.add_child(_inspect_lbl)

	# Unified v7.1 FM3 After-Action Report Card with Gold Rank Stamp
	_end_box = UiTheme.make_fm3_panel(Vector2(40, 48), Vector2(560, 372), "// AFTER-ACTION REPORT", UiTheme.GOLD, 0.96)
	_end_box.visible = false
	_hud.add_child(_end_box)
	_end_lbl = _lbl(Vector2(18, 28), Vector2(452, 332), Color("#F1F5F9"), 11)
	_end_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	_end_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_end_lbl.add_theme_constant_override("line_spacing", 2)
	_end_box.add_child(_end_lbl)
	_end_stamp = Control.new()
	_end_stamp.position = Vector2(476, 36)
	_end_stamp.size = Vector2(70, 74)
	_end_stamp.draw.connect(_draw_end_stamp)
	_end_box.add_child(_end_stamp)


func _panel(pos: Vector2, sz: Vector2, border_col: Color, header_tag: String = "") -> ColorRect:
	return UiTheme.make_panel(pos, sz, border_col, header_tag)


func _lbl(pos: Vector2, sz: Vector2, col: Color, fsize: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = sz
	l.add_theme_color_override("font_color", col)
	l.add_theme_font_size_override("font_size", fsize)
	return l


func _start_dialogue(lines: Array, is_outro: bool) -> void:
	_outro_mode = is_outro
	_mid_battle_dlg = false
	_dialogue_lines.clear()
	for entry in lines:
		_dialogue_lines.append({
			"speaker": String(entry.get("s", "COMMS")),
			"portrait": "res://assets/portraits/%s.png" % String(entry.get("p", "portrait_hadi")),
			"text": String(entry.get("t", ""))
		})
	if _dialogue_lines.is_empty():
		if is_outro:
			SceneRouter.goto("hub")
		else:
			_finish_dialogue()
		return
	_dialogue_idx = 0
	state = State.DIALOGUE
	_dlg_box.visible = true
	_banner_box.visible = false
	_top_bar.visible = false
	_top_lbl.visible = false
	_top_icons.visible = false
	if _minimap != null:
		_minimap.visible = false
	_unit_card.visible = false
	_preview_card.visible = false
	_show_dialogue_line()


func play_mid_battle_dialogue(lines: Array) -> void:
	# Authentic FM3 Mid-Battle Portrait Speech Box: pauses battle until player presses [A]!
	if lines.is_empty():
		return
	_dialogue_lines.clear()
	for entry in lines:
		var p_key := String(entry.get("p", "portrait_hadi"))
		var p_path := p_key if p_key.begins_with("res://") else ("res://assets/portraits/%s.png" % p_key)
		_dialogue_lines.append({
			"speaker": String(entry.get("s", "COMMS")),
			"portrait": p_path,
			"text": String(entry.get("t", ""))
		})
	_dialogue_idx = 0
	_mid_battle_dlg = true
	var prev_state := state
	state = State.DIALOGUE
	_dlg_box.visible = true
	_banner_box.visible = false
	_top_bar.visible = false
	_top_lbl.visible = false
	_top_icons.visible = false
	_action_box.visible = false
	if _minimap != null:
		_minimap.visible = false
	_unit_card.visible = false
	_preview_card.visible = false
	AudioMgr.play_ui("sfx_ui_tab")
	_show_dialogue_line()
	await _mid_dlg_finished
	state = prev_state


func _finish_mid_battle_dialogue() -> void:
	_mid_battle_dlg = false
	_dlg_box.visible = false
	_top_bar.visible = true
	_top_lbl.visible = true
	_top_icons.visible = true
	_unit_card.visible = true
	_mid_dlg_finished.emit()


func _parse_bark_to_dialogue(bark: String, speaker_unit: MechUnit = null) -> Array[Dictionary]:
	var spk := "HOSTILE COMMS"
	var body := bark.strip_edges()
	var colon := body.find(":")
	if colon > 0 and colon < 28:
		spk = body.substr(0, colon).strip_edges()
		body = body.substr(colon + 1).strip_edges()
	if body.begins_with("'") and body.ends_with("'") and body.length() >= 2:
		body = body.substr(1, body.length() - 2)
	var p_key := "portrait_hantu"
	var u_spk := spk.to_upper()
	if u_spk.contains("VANCE") or u_spk.contains("VALKYRIE"):
		p_key = "portrait_vance"
	elif u_spk.contains("RASHID"):
		p_key = "portrait_rashid"
	elif speaker_unit != null and not speaker_unit.portrait_path.is_empty():
		p_key = speaker_unit.portrait_path
	return [{"s": spk, "p": p_key, "t": body}]


func _build_rival_clash_lines(hero: MechUnit, boss: MechUnit) -> Array[Dictionary]:
	var bc := boss.callsign.to_upper()
	var hc := hero.callsign.to_upper()
	var hp := hero.portrait_path
	if bc.contains("VALKYRIE"):
		return [
			{"s": "VESPERA VANCE // VALKYRIE-0", "p": "portrait_vance", "t": "So you're the local hotshot flying Keris frames. Show me if Brunei's engineers built real armor or parade metal!"},
			{"s": "%s // %s" % [hero.pilot_name.to_upper(), hc], "p": hp, "t": "You're trespassing in sovereign airspace, Vance. Brace your hull, we are not backing down!"},
		]
	if bc.contains("SUARA PERTAMA"):
		return [
			{"s": "SUARA PERTAMA // APEX ARCHIVE", "p": "portrait_hantu", "t": "...RESONANCE THRESHOLD REACHED. PRESENT YOUR WILL, PILOTS OF WAWASAN 2035..."},
			{"s": "%s // %s" % [hero.pilot_name.to_upper(), hc], "p": hp, "t": "This is for Kampong Ayer, Belait, and Temburong! All Squad Enggang, lock targets and fire!"},
		]
	if bc.contains("CONDUCTOR"):
		return [
			{"s": "%s" % bc, "p": "portrait_hantu", "t": "...INTERCEPTING LOCAL KERIS SIGNAL. INITIATING HARMONIC OVERRIDE..."},
			{"s": "%s // %s" % [hero.pilot_name.to_upper(), hc], "p": hp, "t": "Watch its Hex Shield and counter-fire! Break its limbs first and hold formation!"},
		]
	return []


func _voice_pitch_for(speaker: String, portrait: String) -> float:
	var key := (speaker + " " + portrait).to_lower()
	if key.contains("nura"):
		return 0.18
	if key.contains("meiling") or key.contains("mei-ling"):
		return 0.24
	if key.contains("surya"):
		return -0.18
	if key.contains("rashid"):
		return -0.22
	if key.contains("iskandar"):
		return -0.14
	if key.contains("zaki"):
		return -0.06
	if key.contains("vance") or key.contains("meridian"):
		return 0.08
	if key.contains("hantu") or key.contains("pemandu") or key.contains("suara") or key.contains("conductor"):
		return -0.34
	return 0.0


func _show_dialogue_line() -> void:
	var d: Dictionary = _dialogue_lines[_dialogue_idx]
	_dlg_speaker.text = String(d["speaker"])
	_dlg_full_text = String(d["text"])
	_dlg_char_pos = 0.0
	_dlg_blip_accum = 0
	_dlg_text.text = ""
	if _dlg_count_lbl != null:
		_dlg_count_lbl.text = "%d / %d" % [_dialogue_idx + 1, _dialogue_lines.size()]
	if ResourceLoader.exists(d["portrait"]):
		_dlg_portrait.texture = load(d["portrait"])
	_dlg_voice_pitch = _voice_pitch_for(String(d["speaker"]), String(d["portrait"]))
	AudioMgr.play_sfx("sfx_ui_cursor", 0.02, _dlg_voice_pitch)
	_prompt_lbl.text = "[A / Z] Next Line    [START / SPACE] Skip Dialogue"


func finish_dialogue_typewriter() -> void:
	_dlg_char_pos = float(_dlg_full_text.length())
	_dlg_text.text = _dlg_full_text
	if _dlg_arrow != null:
		_dlg_arrow.queue_redraw()


func _process(delta: float) -> void:
	if state == State.DIALOGUE and _dlg_box != null and _dlg_box.visible:
		_dlg_pulse += delta
		var total_len := _dlg_full_text.length()
		if int(_dlg_char_pos) < total_len:
			var prev_i := int(_dlg_char_pos)
			_dlg_char_pos = minf(float(total_len), _dlg_char_pos + delta * 52.0)
			var cur_i := int(_dlg_char_pos)
			if cur_i > prev_i:
				_dlg_text.text = _dlg_full_text.substr(0, cur_i)
				_dlg_blip_accum += (cur_i - prev_i)
				if _dlg_blip_accum >= 6:
					_dlg_blip_accum = 0
					AudioMgr.play_sfx("sfx_ui_cursor", 0.03, _dlg_voice_pitch)
		if _dlg_arrow != null:
			_dlg_arrow.queue_redraw()
	if _perf_lbl.visible:
		var mem_mb := Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
		var fps := Engine.get_frames_per_second()
		var draws := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		_perf_lbl.text = "FPS: %d  DRAWS: %d\nSTATIC MEM: %.1f MB" % [fps, draws, mem_mb]


func _input(event: InputEvent) -> void:
	if state == State.BUSY:
		return

	if event.is_action_pressed("btn_select"):
		perf_visible = not perf_visible
		_perf_lbl.visible = perf_visible
		if _minimap != null:
			_minimap.visible = not perf_visible
		AudioMgr.play_ui("sfx_ui_tab")
		return

	if manual_visible:
		var pcnt := TacticalManual.get_pages().size()
		if event.is_action_pressed("move_left") or event.is_action_pressed("btn_l1"):
			manual_page = (manual_page - 1 + pcnt) % pcnt
			open_tactical_manual(manual_page)
			AudioMgr.play_ui("sfx_ui_tab")
		elif event.is_action_pressed("move_right") or event.is_action_pressed("btn_r1") or event.is_action_pressed("btn_a"):
			manual_page = (manual_page + 1) % pcnt
			open_tactical_manual(manual_page)
			AudioMgr.play_ui("sfx_ui_tab")
		elif event.is_action_pressed("btn_b") or event.is_action_pressed("btn_x") or event.is_action_pressed("btn_start"):
			manual_visible = false
			inspect_visible = false
			_inspect_box.visible = false
			AudioMgr.play_ui("sfx_ui_cancel")
		return

	if inspect_visible:
		if event.is_action_pressed("btn_x") or event.is_action_pressed("btn_b"):
			inspect_visible = false
			_inspect_box.visible = false
			AudioMgr.play_ui("sfx_ui_cancel")
		return

	if event.is_action_pressed("btn_l2") or event.is_action_pressed("btn_r2"):
		if is_3d_mode() and stage_3d != null and (state == State.DEPLOY_PHASE or state == State.CURSOR_FREE or state == State.MOVE_PREVIEW or state == State.TARGET_SELECT):
			stage_3d.rotate_camera(-1 if event.is_action_pressed("btn_l2") else 1)
			AudioMgr.play_ui("sfx_ui_tab")
			return

	if event.is_action_pressed("btn_x") and (state == State.DEPLOY_PHASE or state == State.CURSOR_FREE or state == State.MOVE_PREVIEW or state == State.TARGET_SELECT):
		var target_u := _unit_at(grid.cursor_tile)
		if target_u == null:
			target_u = selected_unit
		if target_u != null:
			open_unit_inspection(target_u)
			AudioMgr.play_ui("sfx_ui_tab")
		else:
			AudioMgr.play_ui("sfx_ui_error")
		return

	match state:
		State.DIALOGUE:
			if event.is_action_pressed("btn_a"):
				if int(_dlg_char_pos) < _dlg_full_text.length():
					finish_dialogue_typewriter()
					AudioMgr.play_ui("sfx_ui_cursor")
					return
				AudioMgr.play_ui("sfx_ui_confirm")
				_dialogue_idx += 1
				if _dialogue_idx >= _dialogue_lines.size():
					if _mid_battle_dlg:
						_finish_mid_battle_dialogue()
					elif _outro_mode:
						SceneRouter.goto("hub")
					else:
						_finish_dialogue()
				else:
					_show_dialogue_line()
			elif event.is_action_pressed("btn_start"):
				AudioMgr.play_ui("sfx_ui_cancel")
				if _mid_battle_dlg:
					_finish_mid_battle_dialogue()
				elif _outro_mode:
					SceneRouter.goto("hub")
				else:
					_finish_dialogue()

		State.DEPLOY_PHASE:
			_handle_deploy_phase(event)
		State.CURSOR_FREE:
			_handle_cursor_free(event)
		State.MOVE_PREVIEW:
			_handle_move_preview(event)
		State.ACTION_MENU:
			_handle_action_menu(event)
		State.TARGET_SELECT:
			_handle_target_select(event)
		State.PAUSE_MENU:
			_handle_pause_menu(event)
		State.MISSION_END:
			if event.is_action_pressed("btn_a") or event.is_action_pressed("btn_start"):
				_end_box.visible = false
				if _last_victory:
					_start_dialogue(mission_cfg.get("outro", []), true)
				else:
					SceneRouter.goto("hub")


func _finish_dialogue() -> void:
	_dlg_box.visible = false
	_top_bar.visible = true
	_top_lbl.visible = true
	_top_icons.visible = true
	_unit_card.visible = true
	_preview_card.visible = false
	if not _resumed_from_quick and turn_number == 1 and not deploy_zone.is_empty():
		state = State.DEPLOY_PHASE
		_deploy_selected = null
		grid.highlight_deploy = deploy_zone.duplicate()
		_show_phase_banner("PRE-BATTLE DEPLOY - SWAP SQUAD / [START] BEGIN", Color("#60A5FA"), 12, 0.95)
		_refresh_hud()
		if is_3d_mode() and stage_3d != null and DisplayServer.get_name() != "headless":
			stage_3d.call_deferred("play_intro_flyover", grid.cursor_tile)
		return
	state = State.CURSOR_FREE
	_show_phase_banner("TURN %02d - PLAYER PHASE" % turn_number, Color("#4CE0D2"))
	_refresh_hud()


func swap_deploy_unit(u: MechUnit, dest: Vector2i) -> bool:
	if u == null or u.team != MechUnit.Team.PLAYER or u.is_convoy:
		return false
	if not (dest in deploy_zone):
		return false
	var occupant := _unit_at(dest)
	if occupant != null and occupant != u:
		if occupant.team != MechUnit.Team.PLAYER or occupant.is_convoy:
			return false
		var old_pos := u.grid_pos
		u.grid_pos = dest
		occupant.grid_pos = old_pos
		occupant.facing = Vector2i.UP
	else:
		u.grid_pos = dest
	u.facing = Vector2i.UP
	_sync_unit_transforms()
	return true


func confirm_deploy_formation() -> void:
	_deploy_selected = null
	grid.highlight_deploy.clear()
	state = State.CURSOR_FREE
	AudioMgr.play_ui("sfx_ui_confirm")
	_show_phase_banner("TURN %02d - PLAYER PHASE" % turn_number, Color("#4CE0D2"))
	_refresh_hud()


func _handle_deploy_phase(event: InputEvent) -> void:
	var dir := _read_dpad(event)
	if dir != Vector2i.ZERO:
		_move_cursor(dir)
		return
	if event.is_action_pressed("btn_l1") or event.is_action_pressed("btn_r1"):
		_cycle_ready_player(1 if event.is_action_pressed("btn_r1") else -1)
		return
	if event.is_action_pressed("btn_start") or event.is_action_pressed("btn_y"):
		confirm_deploy_formation()
		return
	if event.is_action_pressed("btn_b"):
		if _deploy_selected != null:
			_deploy_selected = null
			AudioMgr.play_ui("sfx_ui_cancel")
			_refresh_hud()
		return
	if event.is_action_pressed("btn_a"):
		if _deploy_selected == null:
			var u := _unit_at(grid.cursor_tile)
			if u != null and u.team == MechUnit.Team.PLAYER and not u.is_convoy:
				_deploy_selected = u
				AudioMgr.play_ui("sfx_ui_confirm")
				_refresh_hud()
			else:
				AudioMgr.play_ui("sfx_ui_error")
		else:
			if swap_deploy_unit(_deploy_selected, grid.cursor_tile):
				AudioMgr.play_ui("sfx_ui_confirm")
				_deploy_selected = null
				_refresh_hud()
			else:
				AudioMgr.play_ui("sfx_ui_error")


func _pause_options() -> Array[String]:
	return [
		"END PLAYER PHASE",
		"COMBAT LOG / INTEL",
		"HOW TO PLAY (MANUAL)",
		"GRAPHICS: %s" % String(SaveMgr.settings.get("graphics_mode", "3D_PS1")),
		"CUTAWAY MODE: %s" % String(SaveMgr.settings.get("cutaway_mode", "FULL")),
		"BATTLE CAM: %s" % String(SaveMgr.settings.get("battle_cam", "DYNAMIC")),
		"CAM ZOOM: %s" % String(SaveMgr.settings.get("cam_zoom", "NORMAL")),
		"ENEMY SPEED: %s" % String(SaveMgr.settings.get("enemy_speed", "NORMAL")),
		"QUICK-SUSPEND & EXIT",
		"RESTART MISSION",
		"RETREAT TO HANGAR HUB",
		"RESUME BATTLE",
	]


func open_tactical_manual(page_idx: int = 0) -> void:
	var pages := TacticalManual.get_pages()
	manual_page = clampi(page_idx, 0, pages.size() - 1)
	manual_visible = true
	inspect_visible = true
	_inspect_coating = ""
	if _inspect_badges != null:
		_inspect_badges.queue_redraw()
	_inspect_box.visible = true
	_inspect_portrait.texture = load("res://assets/portraits/portrait_rashid.png")
	_inspect_lbl.text = "%s\n----------------------------------------\n%s\n\n[Left/Right/L1/R1] Flip Page   [B/X] Close" % [
		String(pages[manual_page]["title"]), String(pages[manual_page]["body"])
	]


func add_battle_log(entry: String) -> void:
	battle_log.append("T%02d: %s" % [turn_number, entry])
	if battle_log.size() > 8:
		battle_log.pop_front()


func open_combat_log() -> void:
	inspect_visible = true
	_inspect_coating = ""
	if _inspect_badges != null:
		_inspect_badges.queue_redraw()
	_inspect_box.visible = true
	_inspect_portrait.texture = load("res://assets/portraits/portrait_hadi.png")
	var w_note := ""
	match String(mission_cfg["weather"]):
		"RAIN": w_note = "RAIN (+20% EMP, -15% Thermal, -10% Acc >4)"
		"MIST": w_note = "MIST (-20% Acc beyond 3 tiles)"
		"GALE": w_note = "GALE (-15% Missile / -10% Rail >3 tiles)"
		_: w_note = "CLEAR (No weather penalties)"
	var surge_note := " | SURGE: ACTIVE (+3AP)!" if is_resonance_surge_active() else (" | SURGE: Even Turns" if bool(mission_cfg.get("resonance_surge", false)) else "")
	var lines: PackedStringArray = [
		"TACTICAL COMBAT LOG & INTEL",
		"WEATHER: %s%s" % [w_note, surge_note],
		"SALVAGED: %d   |   DAMAGE TAKEN: %d" % [frames_captured, total_player_dmg_taken],
		"----------------------------------------",
	]
	if battle_log.is_empty():
		lines.append("  (No combat events logged yet this mission.)")
	else:
		for e in battle_log:
			lines.append("  • " + e)
	lines.append("")
	lines.append("[X / B] Close Combat Log")
	_inspect_lbl.text = "\n".join(lines)


func _handle_pause_menu(event: InputEvent) -> void:
	var opts := _pause_options()
	if event.is_action_pressed("move_up"):
		pause_idx = (pause_idx - 1 + opts.size()) % opts.size()
		AudioMgr.play_ui("sfx_ui_cursor")
		_render_pause_menu(opts)
	elif event.is_action_pressed("move_down"):
		pause_idx = (pause_idx + 1) % opts.size()
		AudioMgr.play_ui("sfx_ui_cursor")
		_render_pause_menu(opts)
	elif event.is_action_pressed("btn_b") or event.is_action_pressed("btn_start"):
		_action_box.visible = false
		state = State.CURSOR_FREE
		_refresh_hud()
	elif event.is_action_pressed("btn_a"):
		match pause_idx:
			0:
				_action_box.visible = false
				_begin_enemy_phase()
			1:
				_action_box.visible = false
				state = State.CURSOR_FREE
				open_combat_log()
				AudioMgr.play_ui("sfx_ui_tab")
			2:
				_action_box.visible = false
				state = State.CURSOR_FREE
				open_tactical_manual(0)
				AudioMgr.play_ui("sfx_ui_tab")
			3:
				SaveMgr.settings["graphics_mode"] = "2D_PIXEL" if is_3d_mode() else "3D_PS1"
				SaveMgr.save_settings()
				_apply_graphics_mode()
				AudioMgr.play_ui("sfx_ui_tab")
				_render_pause_menu(_pause_options())
			4:
				var modes := ["FULL", "FAST", "SKIP"]
				var ci := modes.find(String(SaveMgr.settings.get("cutaway_mode", "FULL")))
				SaveMgr.settings["cutaway_mode"] = modes[(ci + 1) % 3]
				SaveMgr.save_settings()
				AudioMgr.play_ui("sfx_ui_tab")
				_render_pause_menu(_pause_options())
			5:
				var cmodes := ["DYNAMIC", "CLASSIC"]
				var bmi := cmodes.find(String(SaveMgr.settings.get("battle_cam", "DYNAMIC")))
				SaveMgr.settings["battle_cam"] = cmodes[(maxi(0, bmi) + 1) % 2]
				SaveMgr.save_settings()
				AudioMgr.play_ui("sfx_ui_tab")
				_render_pause_menu(_pause_options())
			6:
				var zmodes := ["CLOSE", "NORMAL", "WIDE"]
				var zi := zmodes.find(String(SaveMgr.settings.get("cam_zoom", "NORMAL")))
				SaveMgr.settings["cam_zoom"] = zmodes[(maxi(0, zi) + 1) % 3]
				SaveMgr.save_settings()
				AudioMgr.play_ui("sfx_ui_tab")
				_render_pause_menu(_pause_options())
			7:
				var spds := ["NORMAL", "FAST"]
				var ei := spds.find(String(SaveMgr.settings.get("enemy_speed", "NORMAL")))
				SaveMgr.settings["enemy_speed"] = spds[(ei + 1) % 2]
				SaveMgr.save_settings()
				AudioMgr.play_ui("sfx_ui_tab")
				_render_pause_menu(_pause_options())
			8:
				_action_box.visible = false
				SaveMgr.save_quick_suspend(build_quick_snapshot())
				AudioMgr.play_ui("sfx_bnet_unlock")
				SceneRouter.goto("title")
			9:
				_action_box.visible = false
				AudioMgr.play_ui("sfx_ui_confirm")
				GameState.pending_quick_state.clear()
				SceneRouter.goto("battle")
			10:
				_action_box.visible = false
				AudioMgr.play_ui("sfx_ui_cancel")
				SceneRouter.goto("hub")
			11:
				_action_box.visible = false
				state = State.CURSOR_FREE
				_refresh_hud()


func _resize_action_box(row_count: int, row_h: float) -> void:
	var h := clampf(float(row_count) * row_h + 32.0, 92.0, 272.0)
	_action_box.size.y = h
	_action_list.size.y = h - 8.0
	for ch in _action_box.get_children():
		if ch is Control and ch != _action_list:
			ch.size.y = h
			ch.queue_redraw()


func _render_pause_menu(opts: Array) -> void:
	var rows: Array[Dictionary] = []
	for opt in opts:
		rows.append({"label": String(opt), "enabled": true})
	_resize_action_box(rows.size(), 19.5)
	_action_list.configure("Tactical Command", rows, pause_idx, 19.5, 11, false, UiTheme.CYAN, true)


func _handle_cursor_free(event: InputEvent) -> void:
	var dir := _read_dpad(event)
	if dir != Vector2i.ZERO:
		_move_cursor(dir)
		return
	if event.is_action_pressed("btn_l1") or event.is_action_pressed("btn_r1"):
		_cycle_ready_player(1 if event.is_action_pressed("btn_r1") else -1)
		return
	if event.is_action_pressed("btn_y"):
		threat_visible = not threat_visible
		_rebuild_threat_overlay()
		AudioMgr.play_ui("sfx_ui_tab")
		return
	if event.is_action_pressed("btn_start"):
		pause_idx = 0
		state = State.PAUSE_MENU
		_action_box.visible = true
		_render_pause_menu(_pause_options())
		AudioMgr.play_ui("sfx_ui_tab")
		return
	if event.is_action_pressed("btn_a"):
		var u := _unit_at(grid.cursor_tile)
		if u != null and u.team == MechUnit.Team.PLAYER and u.is_active_combatant() and u.current_ap > 0:
			selected_unit = u
			move_origin_pos = u.grid_pos
			move_origin_ap = u.current_ap
			grid.highlight_move = grid.compute_reachable(u.grid_pos, u.current_ap, u.leg_class, u.is_part_broken("legs"), _occupied_map(u))
			state = State.MOVE_PREVIEW
			AudioMgr.play_ui("sfx_ui_confirm")
			_refresh_hud()
		else:
			AudioMgr.play_ui("sfx_ui_error")


func _handle_move_preview(event: InputEvent) -> void:
	var dir := _read_dpad(event)
	if dir != Vector2i.ZERO:
		_move_cursor(dir)
		return
	if event.is_action_pressed("btn_b"):
		grid.highlight_move.clear()
		grid.highlight_path.clear()
		grid.highlight_range.clear()
		selected_unit = null
		state = State.CURSOR_FREE
		AudioMgr.play_ui("sfx_ui_cancel")
		_refresh_hud()
		return
	if event.is_action_pressed("btn_a"):
		if grid.highlight_move.has(grid.cursor_tile):
			var cost: int = grid.highlight_move[grid.cursor_tile]
			var dest := grid.cursor_tile
			var path := grid.compute_path(selected_unit.grid_pos, dest, selected_unit.current_ap, selected_unit.leg_class, selected_unit.is_part_broken("legs"), _occupied_map(selected_unit))
			grid.highlight_move.clear()
			grid.highlight_path.clear()
			grid.highlight_range.clear()
			AudioMgr.play_ui("sfx_ui_confirm")
			if not path.is_empty():
				state = State.BUSY
				await _animate_unit_walk(selected_unit, path)
				selected_unit.current_ap -= cost
			_open_action_menu()
		else:
			AudioMgr.play_ui("sfx_ui_error")


func _open_action_menu() -> void:
	action_items.clear()
	_manual_facing_set = false
	for w in selected_unit.get_available_weapons():
		var targets := _find_targets_for(selected_unit, w)
		action_items.append({
			"kind": "ATTACK", "weapon": w, "targets": targets,
			"enabled": selected_unit.current_ap >= w.ap_cost and not targets.is_empty(),
			"label": "%s (%dAP)" % [w.display_name, w.ap_cost]
		})
	var pipes := _find_nearby_pipelines(selected_unit)
	if not pipes.is_empty():
		action_items.append({
			"kind": "PIPELINE", "pipes": pipes,
			"enabled": selected_unit.current_ap >= 3,
			"label": "BLAST PIPELINE (3AP)"
		})
	var capturable := _find_capturable_frames(selected_unit)
	if not capturable.is_empty():
		action_items.append({
			"kind": "CAPTURE", "targets": capturable,
			"enabled": selected_unit.current_ap >= 4,
			"label": "FIELD CAPTURE (4AP)"
		})
		action_items.append({
			"kind": "HIJACK", "targets": capturable,
			"enabled": selected_unit.current_ap >= 3,
			"label": "FIELD HIJACK (3AP)"
		})
		action_items.append({
			"kind": "SCAVENGE", "targets": capturable,
			"enabled": selected_unit.current_ap >= 2,
			"label": "SCAVENGE CORE (2AP)"
		})
	if selected_unit.repair_charges > 0:
		action_items.append({
			"kind": "REPAIR", "enabled": selected_unit.current_ap >= 3,
			"label": "REPAIR PACK x%d (3AP)" % selected_unit.repair_charges
		})
	action_items.append({"kind": "ROTATE", "enabled": true, "label": "ROTATE FACING (0AP)"})
	action_items.append({"kind": "WAIT", "enabled": true, "label": "HOLD / BANK AP"})

	action_idx = 0
	state = State.ACTION_MENU
	_action_box.visible = true
	_sync_action_range_preview()
	_refresh_hud()


func _sync_action_range_preview() -> void:
	grid.highlight_range.clear()
	grid.highlight_attack.clear()
	if state != State.ACTION_MENU or selected_unit == null or action_items.is_empty():
		return
	var item: Dictionary = action_items[clampi(action_idx, 0, action_items.size() - 1)]
	var kind := String(item["kind"])
	if kind == "ATTACK":
		var w: WeaponData = item["weapon"]
		grid.highlight_range = grid.compute_weapon_range(selected_unit.grid_pos, w.min_range, w.max_range)
		for t in item.get("targets", []):
			grid.highlight_attack.append((t as MechUnit).grid_pos)
	elif kind == "PIPELINE":
		var pipes: Array = item.get("pipes", [])
		if not pipes.is_empty():
			var p_tile: Vector2i = pipes[0]
			grid.highlight_attack.append(p_tile)
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var bt := p_tile + Vector2i(dx, dy)
					if grid.in_bounds(bt):
						grid.highlight_range.append(bt)
	elif kind == "CAPTURE" or kind == "HIJACK" or kind == "SCAVENGE":
		grid.highlight_range = grid.compute_weapon_range(selected_unit.grid_pos, 1, selected_unit.salvage_range)
		for t in item.get("targets", []):
			grid.highlight_attack.append((t as MechUnit).grid_pos)


func rotate_unit_facing(u: MechUnit) -> void:
	var dirs: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	var ci := dirs.find(u.facing)
	u.facing = dirs[(ci + 1) % 4]
	u.refresh_modular_sprites()
	if is_3d_mode() and stage_3d != null:
		stage_3d.sync_units(units, false)


func hijack_ejected_mech(actor: MechUnit, target: MechUnit) -> bool:
	if not target.pilot_ejected or not target.is_alive():
		return false
	actor.current_ap = maxi(0, actor.current_ap - 3)
	target.team = MechUnit.Team.PLAYER
	target.faction = "PLAYER"
	target.pilot_ejected = false
	target.ejected_countdown = 0
	target.hijacked = true
	target.pilot_name = "Remote Override"
	target.callsign = "HIJACKED " + target.mech_name.to_upper()
	target.palette_key = actor.palette_key
	target.current_ap = mini(8, target.max_ap)
	if target._shader_mat != null:
		FactionPalette.apply_to_material(target._shader_mat, target.palette_key)
	frames_captured += 1
	claim_salvaged_gear(target)
	add_battle_log("%s hijacked %s!" % [actor.callsign, target.mech_name])
	return true


func process_ejected_reboards() -> Array[MechUnit]:
	var reboarded: Array[MechUnit] = []
	for u in units:
		if u.team == MechUnit.Team.ENEMY and u.is_alive() and u.pilot_ejected:
			if u.ejected_countdown > 0:
				u.ejected_countdown -= 1
			if u.ejected_countdown <= 0:
				u.pilot_ejected = false
				u.current_ap = maxi(4, int(u.max_ap / 2))
				reboarded.append(u)
				add_battle_log("%s pilot re-boarded cockpit!" % u.callsign)
	return reboarded


func scavenge_ejected_core(actor: MechUnit, target: MechUnit) -> int:
	if not target.pilot_ejected or not target.is_alive():
		return 0
	actor.current_ap = maxi(0, actor.current_ap - 2)
	actor.current_ap = mini(actor.max_ap + 4, actor.current_ap + 4)
	var b: Dictionary = actor.parts["body"]
	var old_hp: int = int(b["hp"])
	b["hp"] = mini(int(b["max_hp"]), old_hp + 30)
	target.destroyed = true
	return int(b["hp"]) - old_hp


func _handle_action_menu(event: InputEvent) -> void:
	if event.is_action_pressed("move_up"):
		action_idx = (action_idx - 1 + action_items.size()) % action_items.size()
		_sync_action_range_preview()
		AudioMgr.play_ui("sfx_ui_cursor")
		_refresh_hud()
	elif event.is_action_pressed("move_down"):
		action_idx = (action_idx + 1) % action_items.size()
		_sync_action_range_preview()
		AudioMgr.play_ui("sfx_ui_cursor")
		_refresh_hud()
	elif event.is_action_pressed("btn_b"):
		grid.highlight_range.clear()
		grid.highlight_attack.clear()
		selected_unit.grid_pos = move_origin_pos
		selected_unit.current_ap = move_origin_ap
		_sync_unit_transforms()
		_action_box.visible = false
		grid.cursor_tile = selected_unit.grid_pos
		grid.highlight_move = grid.compute_reachable(selected_unit.grid_pos, selected_unit.current_ap, selected_unit.leg_class, selected_unit.is_part_broken("legs"), _occupied_map(selected_unit))
		state = State.MOVE_PREVIEW
		AudioMgr.play_ui("sfx_ui_cancel")
		_refresh_hud()
	elif event.is_action_pressed("btn_a"):
		var item: Dictionary = action_items[action_idx]
		if not bool(item["enabled"]):
			AudioMgr.play_ui("sfx_ui_error")
			return
		match String(item["kind"]):
			"ATTACK":
				active_weapon = item["weapon"]
				valid_targets = item["targets"]
				target_idx = 0
				_action_box.visible = false
				grid.highlight_range = grid.compute_weapon_range(selected_unit.grid_pos, active_weapon.min_range, active_weapon.max_range)
				grid.highlight_attack = []
				for t in valid_targets:
					grid.highlight_attack.append(t.grid_pos)
				grid.cursor_tile = valid_targets[0].grid_pos
				state = State.TARGET_SELECT
				AudioMgr.play_ui("sfx_ui_confirm")
				_refresh_hud()
			"PIPELINE":
				grid.highlight_range.clear()
				grid.highlight_attack.clear()
				var pipe_tile: Vector2i = item["pipes"][0]
				selected_unit.current_ap -= 3
				_action_box.visible = false
				detonate_hydrogen_pipeline(pipe_tile)
				selected_unit = null
				state = State.CURSOR_FREE
				_sync_unit_transforms()
				_check_battle_end()
				_refresh_hud()
			"CAPTURE":
				grid.highlight_range.clear()
				grid.highlight_attack.clear()
				var cap_target: MechUnit = item["targets"][0]
				selected_unit.current_ap -= 4
				cap_target.captured = true
				frames_captured += 1
				var loot := claim_salvaged_gear(cap_target)
				add_battle_log("%s captured %s!" % [selected_unit.callsign, cap_target.callsign])
				AudioMgr.play_sfx("sfx_field_capture")
				VfxMgr.spawn_one_shot(self, "energy_core", cap_target.position + Vector2(0, -16))
				_spawn_map_popup(cap_target.position, "CAPTURED!" if loot.is_empty() else "SALVAGED %s!" % loot, Color("#E6B84C"))
				_action_box.visible = false
				selected_unit = null
				state = State.CURSOR_FREE
				_sync_unit_transforms()
				_check_battle_end()
				_refresh_hud()
			"HIJACK":
				grid.highlight_range.clear()
				grid.highlight_attack.clear()
				var hj_target: MechUnit = item["targets"][0]
				hijack_ejected_mech(selected_unit, hj_target)
				AudioMgr.play_sfx("sfx_field_capture")
				VfxMgr.spawn_one_shot(self, "energy_core", hj_target.position + Vector2(0, -16))
				_spawn_map_popup(hj_target.position, "HIJACKED! ALLY ONLINE!", Color("#6FFFE9"))
				_action_box.visible = false
				selected_unit = null
				state = State.CURSOR_FREE
				_sync_unit_transforms()
				_check_battle_end()
				_refresh_hud()
			"SCAVENGE":
				grid.highlight_range.clear()
				grid.highlight_attack.clear()
				var scav_target: MechUnit = item["targets"][0]
				var healed_scav := scavenge_ejected_core(selected_unit, scav_target)
				add_battle_log("%s scavenged %s (+4AP +%dHP)" % [selected_unit.callsign, scav_target.callsign, healed_scav])
				AudioMgr.play_sfx("sfx_repair_nanite")
				VfxMgr.spawn_one_shot(self, "energy_core", selected_unit.position + Vector2(0, -14))
				_spawn_map_popup(selected_unit.position, "SCAVENGE +4AP +%dHP" % healed_scav, Color("#6FFFE9"))
				_action_box.visible = false
				selected_unit = null
				state = State.CURSOR_FREE
				_sync_unit_transforms()
				_check_battle_end()
				_refresh_hud()
			"REPAIR":
				grid.highlight_range.clear()
				grid.highlight_attack.clear()
				selected_unit.current_ap -= 3
				var healed := selected_unit.apply_repair_pack()
				AudioMgr.play_sfx("sfx_repair_nanite")
				VfxMgr.spawn_one_shot(self, "heal", selected_unit.position + Vector2(0, -14))
				_spawn_map_popup(selected_unit.position, "REPAIR +%d HP" % healed, Color("#6FFFE9"))
				_action_box.visible = false
				selected_unit = null
				state = State.CURSOR_FREE
				_refresh_hud()
			"ROTATE":
				rotate_unit_facing(selected_unit)
				_manual_facing_set = true
				AudioMgr.play_ui("sfx_ui_tab")
				_refresh_hud()
			"WAIT":
				grid.highlight_range.clear()
				grid.highlight_attack.clear()
				if not _manual_facing_set:
					var nearest := _nearest_hostile(selected_unit)
					if nearest != null:
						selected_unit.facing = _cardinal_dir(nearest.grid_pos - selected_unit.grid_pos)
						selected_unit.refresh_modular_sprites()
				_action_box.visible = false
				selected_unit.has_acted = true
				selected_unit = null
				state = State.CURSOR_FREE
				AudioMgr.play_ui("sfx_ui_confirm")
				_refresh_hud()


func detonate_hydrogen_pipeline(pipe_tile: Vector2i) -> int:
	# Belait Hydrogen Pipeline 3x3 Thermal Chain Blast (55 Thermal dmg + strips Hex Shields!)
	var blast_tiles := grid.detonate_pipeline(pipe_tile)
	if blast_tiles.is_empty():
		return 0
	AudioMgr.play_sfx("sfx_mech_explode")
	if is_3d_mode() and stage_3d != null:
		stage_3d.remove_pipeline_3d(pipe_tile)
	else:
		VfxMgr.spawn_one_shot(self, "big_explosion", grid.grid_to_world(pipe_tile), Vector2(1.5, 1.5))
	var hits := 0
	for u in units:
		if u.is_alive() and (u.grid_pos in blast_tiles):
			hits += 1
			if u.hex_shield_hp > 0:
				u.hex_shield_hp = maxi(0, u.hex_shield_hp - 55)
				_spawn_map_popup(u.position, "HEX -55 BLAST!", Color("#A855F7"), u.grid_pos)
			else:
				u.parts["body"]["hp"] = maxi(0, int(u.parts["body"]["hp"]) - 55)
				_spawn_map_popup(u.position, "-55 PIPELINE!", Color("#FF6B35"), u.grid_pos)
				if int(u.parts["body"]["hp"]) <= 0:
					u.destroyed = true
	return hits


func _handle_target_select(event: InputEvent) -> void:
	if event.is_action_pressed("move_left") or event.is_action_pressed("move_up") or event.is_action_pressed("btn_l1"):
		target_idx = (target_idx - 1 + valid_targets.size()) % valid_targets.size()
		grid.cursor_tile = valid_targets[target_idx].grid_pos
		if stage_3d != null:
			stage_3d.focus_tile(grid.cursor_tile)
		AudioMgr.play_ui("sfx_ui_cursor")
		_refresh_hud()
	elif event.is_action_pressed("move_right") or event.is_action_pressed("move_down") or event.is_action_pressed("btn_r1"):
		target_idx = (target_idx + 1) % valid_targets.size()
		grid.cursor_tile = valid_targets[target_idx].grid_pos
		if stage_3d != null:
			stage_3d.focus_tile(grid.cursor_tile)
		AudioMgr.play_ui("sfx_ui_cursor")
		_refresh_hud()
	elif event.is_action_pressed("btn_b"):
		grid.highlight_attack.clear()
		grid.cursor_tile = selected_unit.grid_pos
		state = State.ACTION_MENU
		_action_box.visible = true
		_sync_action_range_preview()
		AudioMgr.play_ui("sfx_ui_cancel")
		_refresh_hud()
	elif event.is_action_pressed("btn_a"):
		var target := valid_targets[target_idx]
		grid.highlight_range.clear()
		grid.highlight_attack.clear()
		_execute_combat(selected_unit, target, active_weapon)


func _execute_combat(attacker: MechUnit, defender: MechUnit, weapon: WeaponData) -> void:
	state = State.BUSY
	attacker.current_ap = maxi(0, attacker.current_ap - weapon.ap_cost)
	attacker.facing = _cardinal_dir(defender.grid_pos - attacker.grid_pos)
	defender.facing = _cardinal_dir(attacker.grid_pos - defender.grid_pos)
	_sync_unit_transforms()

	# First Boss / Rival Clash Mid-Battle FM3 Dialogue (press [A] to advance before combat begins!)
	if not _boss_clash_fired:
		var hero_u: MechUnit = attacker if attacker.team == MechUnit.Team.PLAYER else defender
		var foe_u: MechUnit = defender if attacker.team == MechUnit.Team.PLAYER else attacker
		if hero_u.team == MechUnit.Team.PLAYER and foe_u.team == MechUnit.Team.ENEMY and int(foe_u.parts["body"]["max_hp"]) >= 180:
			var clash_lines := _build_rival_clash_lines(hero_u, foe_u)
			if not clash_lines.is_empty():
				_boss_clash_fired = true
				if is_3d_mode() and stage_3d != null:
					stage_3d.focus_tile(foe_u.grid_pos)
				await play_mid_battle_dialogue(clash_lines)

	var pre_atk_hp := BattleStage3D.snapshot_unit_hp(attacker)
	var pre_def_hp := BattleStage3D.snapshot_unit_hp(defender)

	var atk_res := CombatCalculator.resolve_attack(attacker, defender, weapon, grid, _rng)
	var dmg_tot: int = int(atk_res["total_damage"])
	var extra_tag := " [EJECTED!]" if bool(atk_res.get("pilot_ejected", false)) else (" [KO!]" if bool(atk_res.get("target_destroyed", false)) else (" [HEX BREAK]" if bool(atk_res.get("hex_shattered", false)) else ""))
	add_battle_log("%s -> %s (%s): %d dmg%s" % [attacker.callsign, defender.callsign, weapon.display_name, dmg_tot, extra_tag])
	if defender.team == MechUnit.Team.PLAYER:
		total_player_dmg_taken += dmg_tot
	var prof_rank_up_msg := ""
	if attacker.team == MechUnit.Team.PLAYER and not attacker.is_convoy:
		if pilot_stats.has(attacker.unit_id):
			pilot_stats[attacker.unit_id]["dmg"] = int(pilot_stats[attacker.unit_id]["dmg"]) + dmg_tot
			if bool(atk_res.get("target_destroyed", false)) or bool(atk_res.get("pilot_ejected", false)):
				pilot_stats[attacker.unit_id]["kills"] = int(pilot_stats[attacker.unit_id]["kills"]) + 1
		var ranked_up := GameState.add_weapon_xp(attacker.unit_id, int(weapon.family), 25)
		if GameState.squad_roster.has(attacker.unit_id):
			attacker.proficiency = GameState.squad_roster[attacker.unit_id]["proficiency"].duplicate(true)
		if ranked_up:
			var r_info := CombatCalculator.get_unit_proficiency(attacker, int(weapon.family))
			prof_rank_up_msg = "%s %s PROFICIENCY -> RANK %s!" % [attacker.callsign, CombatCalculator.family_key(int(weapon.family)), String(r_info["letter"])]
			prof_rank_ups.append("%s %s->%s" % [attacker.callsign, CombatCalculator.family_key(int(weapon.family)), String(r_info["letter"])])

	var dist := CombatCalculator.manhattan(attacker.grid_pos, defender.grid_pos)
	var counter_wpn := defender.get_best_counter_weapon(dist)
	var counter_ap := CombatCalculator.get_counter_ap_cost(dist, defender.emp_jam_turns > 0)
	var counter_res: Dictionary = {}
	if defender.is_active_combatant() and counter_wpn != null and defender.current_ap >= counter_ap:
		defender.current_ap -= counter_ap
		counter_res = CombatCalculator.resolve_attack(defender, attacker, counter_wpn, grid, _rng, true)
		if attacker.team == MechUnit.Team.PLAYER:
			total_player_dmg_taken += int(counter_res["total_damage"])

	if is_3d_mode() and stage_3d != null:
		_hud.visible = false
		await stage_3d.play_exchange_3d(attacker, defender, weapon, atk_res, counter_wpn, counter_res, counter_ap, pre_atk_hp, pre_def_hp)
		_hud.visible = true
	else:
		await cutaway.play_exchange(attacker, defender, weapon, atk_res, counter_wpn, counter_res, counter_ap)

	# FM3-Style Squad Link Fire Support (coordinated ally volley if enemy still standing!)
	if attacker.team == MechUnit.Team.PLAYER and defender.is_active_combatant():
		var link_info := CombatCalculator.find_link_supporter(attacker, defender, units)
		if not link_info.is_empty():
			var sup_u: MechUnit = link_info["unit"]
			var sup_w: WeaponData = link_info["weapon"]
			var lres := CombatCalculator.resolve_link_support(sup_u, defender, sup_w, grid, _rng)
			var ldmg: int = int(lres["total_damage"])
			if ldmg > 0:
				if pilot_stats.has(sup_u.unit_id):
					pilot_stats[sup_u.unit_id]["dmg"] = int(pilot_stats[sup_u.unit_id]["dmg"]) + ldmg
					pilot_stats[sup_u.unit_id]["links"] = int(pilot_stats[sup_u.unit_id]["links"]) + 1
					if defender.destroyed:
						pilot_stats[sup_u.unit_id]["kills"] = int(pilot_stats[sup_u.unit_id]["kills"]) + 1
				GameState.add_weapon_xp(sup_u.unit_id, int(sup_w.family), 10)
				if GameState.squad_roster.has(sup_u.unit_id):
					sup_u.proficiency = GameState.squad_roster[sup_u.unit_id]["proficiency"].duplicate(true)
				AudioMgr.play_sfx(sup_w.sfx_fire)
				VfxMgr.spawn_one_shot(self, sup_w.vfx_impact, defender.position + Vector2(0, -14))
				_spawn_map_popup(defender.position, "LINK %s -%d!" % [sup_u.callsign, ldmg], Color("#6FFFE9"))
				_show_phase_banner("LINK FIRE! %s: '%s' (-%d DMG)" % [sup_u.pilot_name, _pilot_link_callout(sup_u.unit_id), ldmg], Color("#6FFFE9"), 12, 1.05)
				add_battle_log("LINK SUPPORT %s -> %s: -%d dmg" % [sup_u.callsign, defender.callsign, ldmg])

	_sync_unit_transforms()
	_rebuild_threat_overlay()
	if not prof_rank_up_msg.is_empty():
		await _show_phase_banner(prof_rank_up_msg, Color("#6FFFE9"), 13, 1.45)
	if _check_battle_end():
		return

	# Mid-Battle Boss Dialogue Bark (Press [A] FM3 Portrait Speech Box - never disappears early!)
	var bark := String(mission_cfg.get("boss_bark", ""))
	if not _boss_bark_fired and not bark.is_empty():
		for chk in [defender, attacker]:
			if chk.team == MechUnit.Team.ENEMY and chk.is_active_combatant():
				var max_b := int(chk.parts["body"]["max_hp"])
				var cur_b := int(chk.parts["body"]["hp"])
				if max_b >= 180 and cur_b * 2 <= max_b:
					_boss_bark_fired = true
					if is_3d_mode() and stage_3d != null:
						stage_3d.focus_tile(chk.grid_pos)
					await play_mid_battle_dialogue(_parse_bark_to_dialogue(bark, chk))
					# Dynamic Boss Phase-2 Music Shift for dramatic second-half climax!
					var p2_bgm := "bgm_boss_conductor" if chk.faction == "MERIDIAN" else "bgm_finale_apex"
					AudioMgr.play_bgm(p2_bgm)
					break

	if is_player_phase:
		selected_unit = null
		state = State.CURSOR_FREE
		_refresh_hud()


func is_fast_enemy_phase() -> bool:
	return (not is_player_phase) and (String(SaveMgr.settings.get("enemy_speed", "NORMAL")) == "FAST" or Input.is_action_pressed("btn_a"))


func _begin_enemy_phase() -> void:
	is_player_phase = false
	state = State.BUSY
	selected_unit = null
	grid.highlight_move.clear()
	grid.highlight_attack.clear()

	for u in units:
		if u.team == MechUnit.Team.ENEMY and u.is_active_combatant():
			u.refresh_turn_ap(grid.is_relay_tile(u.grid_pos))

	var reboarded := process_ejected_reboards()
	for ru in reboarded:
		_sync_unit_transforms()
		_spawn_map_popup(ru.position, "PILOT RE-BOARDED!", Color("#E63946"))
		await _show_phase_banner("%s PILOT RE-BOARDED MECH!" % ru.callsign, Color("#E63946"), 13, 0.45 if is_fast_enemy_phase() else 0.90)

	await _show_phase_banner("ENEMY PHASE - HOSTILES MOVING%s" % (" [2x]" if is_fast_enemy_phase() else ""), Color("#E63946"), 15, 0.35 if is_fast_enemy_phase() else 0.75)

	var players := _team_units(MechUnit.Team.PLAYER)
	var enemies := _team_units(MechUnit.Team.ENEMY)
	var is_three_way := bool(mission_cfg.get("three_way", false))
	for enemy in enemies:
		if not enemy.is_active_combatant():
			continue
		# Elite Boss / Ace Emergency Repair if Body HP < 35% and Repair Pack available
		if enemy.repair_charges > 0 and enemy.current_ap >= 3:
			var cur_hp: int = int(enemy.parts["body"]["hp"])
			var max_hp: int = int(enemy.parts["body"]["max_hp"])
			if cur_hp * 100 < max_hp * 35:
				enemy.current_ap -= 3
				var rep_amt := enemy.apply_repair_pack()
				AudioMgr.play_sfx("sfx_repair_nanite")
				VfxMgr.spawn_one_shot(self, "heal", enemy.position + Vector2(0, -14))
				_spawn_map_popup(enemy.position, "BOSS REPAIR +%d HP" % rep_amt, Color("#F4A261"))
				add_battle_log("%s used Repair Pack (+%d HP)" % [enemy.callsign, rep_amt])
				await get_tree().create_timer(0.10 if is_fast_enemy_phase() else 0.32).timeout
		var hostile_pool: Array[MechUnit] = players
		if is_three_way:
			hostile_pool = get_hostile_targets_for(enemy)
		var plan := TacticalAI.choose_action(enemy, enemies, hostile_pool, grid, _occupied_map(enemy))
		var dest: Vector2i = plan["move_to"]
		if dest != enemy.grid_pos:
			var reach := grid.compute_reachable(enemy.grid_pos, enemy.current_ap, enemy.leg_class, enemy.is_part_broken("legs"), _occupied_map(enemy))
			var cost := int(reach.get(dest, 0))
			var e_path := grid.compute_path(enemy.grid_pos, dest, enemy.current_ap, enemy.leg_class, enemy.is_part_broken("legs"), _occupied_map(enemy))
			if not e_path.is_empty():
				await _animate_unit_walk(enemy, e_path)
			else:
				enemy.grid_pos = dest
				_sync_unit_transforms()
			enemy.current_ap = maxi(0, enemy.current_ap - cost)
			grid.cursor_tile = dest
			_camera.position = grid.grid_to_world(dest)
			await get_tree().create_timer(0.04 if is_fast_enemy_phase() else 0.14).timeout

		var tgt: MechUnit = plan["target"]
		var wpn: WeaponData = plan["weapon"]
		if tgt != null and wpn != null and tgt.is_active_combatant():
			await _execute_combat(enemy, tgt, wpn)
			if state == State.MISSION_END:
				return

	turn_number += 1
	is_player_phase = true
	var surge := is_resonance_surge_active()
	for u in units:
		if u.team == MechUnit.Team.PLAYER and u.is_active_combatant():
			u.refresh_turn_ap(grid.is_relay_tile(u.grid_pos), surge)
	if surge:
		_trigger_resonance_surge_vfx()
		await _show_phase_banner("TURN %02d - RESONANCE SURGE (+3 AP ON RELAYS)" % turn_number, Color("#C084FC"), 13, 1.05)
	else:
		await _show_phase_banner("TURN %02d - PLAYER PHASE" % turn_number, Color("#4CE0D2"))
	state = State.CURSOR_FREE
	_cycle_ready_player(1)
	_refresh_hud()


func is_resonance_surge_active() -> bool:
	return bool(mission_cfg.get("resonance_surge", false)) and (turn_number % 2 == 0)


func _trigger_resonance_surge_vfx() -> void:
	AudioMgr.play_sfx("sfx_wpn_emp_pulse", 0.04, 0.25)
	for y in range(TacticalGrid.GRID_H):
		for x in range(TacticalGrid.GRID_W):
			var c := Vector2i(x, y)
			if grid.is_relay_tile(c):
				VfxMgr.spawn_one_shot(self, "energy_core", grid.grid_to_world(c), Vector2(0.85, 0.85))


func get_hostile_targets_for(actor: MechUnit) -> Array[MechUnit]:
	var out: Array[MechUnit] = []
	for u in units:
		if u.is_active_combatant() and u.faction != actor.faction:
			out.append(u)
	return out


func _show_phase_banner(txt: String, col: Color, fsize: int = 16, dur: float = 1.15) -> void:
	_banner_box.visible = true
	_banner_lbl.text = txt
	_banner_lbl.add_theme_color_override("font_color", col)
	_banner_lbl.add_theme_font_size_override("font_size", fsize)
	AudioMgr.play_ui("sfx_ui_phase_banner")
	await get_tree().create_timer(dur).timeout
	_banner_box.visible = false


func build_after_action_report(rank: String, earned_credits: int, escort_bonus: int, new_ribbon_names: PackedStringArray) -> String:
	var s_note := "(S-Rank: <=6 Turns & <140 Dmg)"
	var lines: PackedStringArray = [
		"MISSION CLEAR - %s" % String(mission_cfg["title"]),
		"==============================================",
		"WAWASAN READINESS RANK: [ %s ]   %s" % [rank, s_note],
		"TURNS: %d  |  DMG TAKEN: %d  |  SALVAGE: %d" % [turn_number, total_player_dmg_taken, frames_captured],
		"PAYOUT: +%d BND-C%s   |   TOTAL: %d BND-C" % [
			earned_credits,
			(" (Escort +%d!)" % escort_bonus) if escort_bonus > 0 else "",
			GameState.credits
		],
		"----------------------------------------------",
		"SQUAD AFTER-ACTION LEDGER:",
	]
	var mvp_name := "NONE"
	var mvp_score := -1
	for uid in pilot_stats.keys():
		var st: Dictionary = pilot_stats[uid]
		var dmg: int = int(st["dmg"])
		var k: int = int(st["kills"])
		var lnk: int = int(st["links"])
		var score := dmg + k * 50 + lnk * 20
		if score > mvp_score:
			mvp_score = score
			mvp_name = String(st["callsign"])
		lines.append("  %-10s  DMG:%-4d  KO:%d  LINK:%d" % [String(st["callsign"]), dmg, k, lnk])
	if mvp_score > 0:
		lines.append("SQUAD MVP: * %s *" % mvp_name)
	if not prof_rank_ups.is_empty():
		lines.append("PROFICIENCY UP: " + ", ".join(prof_rank_ups))
	if not salvaged_weapons.is_empty():
		lines.append("SALVAGED GEAR: " + ", ".join(salvaged_weapons))
	if not new_ribbon_names.is_empty():
		lines.append("NEW SERVICE RIBBONS: " + ", ".join(new_ribbon_names) + "!")
	lines.append("")
	lines.append("[A / START] Continue to Mission Debrief")
	return "\n".join(lines)


func _find_open_spawn_tile(preferred: Vector2i) -> Vector2i:
	var occ := _occupied_map(null)
	if grid.in_bounds(preferred) and grid.is_walkable(preferred) and not occ.has(preferred):
		return preferred
	for r in range(1, 6):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var c := preferred + Vector2i(dx, dy)
				if grid.in_bounds(c) and grid.is_walkable(c) and not occ.has(c):
					return c
	return preferred


func advance_arena_wave() -> Dictionary:
	# Advances Operasi Benteng (10-Wave Survival) or Cabaran Jaguh (4-Stage Boss Rush)!
	var mode_id := String(mission_cfg["id"])
	var waves := CampaignDatabase.get_arena_waves(mode_id)
	var cleared_idx := arena_wave - 1
	var relic_unlocked := ""
	if cleared_idx >= 0 and cleared_idx < waves.size():
		var rid := String(waves[cleared_idx].get("relic", ""))
		relic_unlocked = GameState.unlock_relic_weapon(rid)
		if not relic_unlocked.is_empty():
			salvaged_weapons.append("RELIC: " + relic_unlocked)
	if String(mission_cfg.get("arena_mode", "")) == "SURVIVAL":
		GameState.arena_best_wave = maxi(GameState.arena_best_wave, arena_wave)

	# Salvage unmanned enemy frames & clear defeated enemies from previous wave to keep RAM minimal
	for i in range(units.size() - 1, -1, -1):
		var u: MechUnit = units[i]
		if u.team == MechUnit.Team.ENEMY:
			if u.is_alive() and u.pilot_ejected:
				claim_salvaged_gear(u)
				frames_captured += 1
			units.remove_at(i)
			u.queue_free()

	# Inter-wave +35% Field Nanite Repair & AP Refresh for surviving Squad Enggang pilots!
	for u in units:
		if u.team == MechUnit.Team.PLAYER and u.is_alive():
			for pk in ["body", "l_arm", "r_arm", "legs"]:
				var p: Dictionary = u.parts[pk]
				var mhp: int = int(p["max_hp"])
				var cur: int = int(p["hp"])
				p["hp"] = mini(mhp, cur + maxi(12, int(round(float(mhp) * 0.35))))
			if u.hex_shield_max > 0:
				u.hex_shield_hp = mini(u.hex_shield_max, u.hex_shield_hp + int(round(float(u.hex_shield_max) * 0.50)))
			u.emp_jam_turns = 0
			u.refresh_turn_ap(grid.is_relay_tile(u.grid_pos))

	arena_wave += 1
	_boss_bark_fired = false
	_boss_clash_fired = false
	var nxt_wave: Dictionary = waves[clampi(arena_wave - 1, 0, waves.size() - 1)]
	var wpns := CampaignDatabase.get_weapons()
	var sks := CampaignDatabase.get_skills()
	var e_idx := arena_wave * 10
	for ed in nxt_wave.get("enemies", []):
		e_idx += 1
		var spawn_pos := _find_open_spawn_tile(ed["pos"])
		_spawn_enemy_archetype(String(ed["arch"]), spawn_pos, e_idx, wpns, sks)
		var spawned := units[units.size() - 1]
		spawned.refresh_turn_ap(grid.is_relay_tile(spawned.grid_pos))
	var w_bgm := String(nxt_wave.get("bgm", ""))
	if not w_bgm.is_empty():
		AudioMgr.play_bgm(w_bgm)
	_sync_unit_transforms()
	_rebuild_threat_overlay()
	add_battle_log("ENTERED %s (+35%% SQUAD REPAIR)" % String(nxt_wave.get("title", "NEXT WAVE")))
	return {"wave": nxt_wave, "relic": relic_unlocked}


func _announce_arena_wave(wave_dict: Dictionary, relic_unlocked: String) -> void:
	var title_txt := String(wave_dict.get("title", "WAVE %02d" % arena_wave))
	var banner_txt := title_txt
	if not relic_unlocked.is_empty():
		banner_txt = "RELIC UNLOCKED: %s!  |  %s" % [relic_unlocked.to_upper(), title_txt]
		AudioMgr.play_ui("sfx_bnet_unlock")
	await _show_phase_banner(banner_txt, Color("#FFD166"), 12, 1.55)
	var dlg: Array = wave_dict.get("dialogue", [])
	if not dlg.is_empty():
		await play_mid_battle_dialogue(dlg)
	_refresh_hud()


func _check_battle_end() -> bool:
	var active_players := 0
	var active_enemies := 0
	var unmanned_enemies := 0
	var convoy_unit: MechUnit = null
	for u in units:
		if u.is_convoy:
			convoy_unit = u
		if u.team == MechUnit.Team.PLAYER and u.is_active_combatant() and not u.is_convoy:
			active_players += 1
		elif u.team == MechUnit.Team.ENEMY:
			if u.is_active_combatant():
				active_enemies += 1
			elif u.is_alive() and u.pilot_ejected:
				unmanned_enemies += 1

	if convoy_unit != null and not convoy_unit.is_alive():
		_last_victory = false
		_end_box.visible = true
		_end_lbl.text = "ESCORT FAILED - CONVOY-01 DESTROYED\n\nCivilian supply carrier lost.\n\n[A / START] Return to Hangar Hub"
		state = State.MISSION_END
		AudioMgr.stop_ambience()
		AudioMgr.play_bgm("bgm_defeat")
		AudioMgr.play_ui("sfx_ui_error")
		EventBus.battle_ended.emit(false, "F")
		return true

	if active_enemies == 0:
		# Multi-Wave Endgame Crucible Progression (Operasi Benteng 10-Wave / Cabaran Jaguh 4-Stage)
		if bool(mission_cfg.get("is_arena", false)) and arena_wave < arena_total_waves:
			var adv := advance_arena_wave()
			call_deferred("_announce_arena_wave", adv["wave"], String(adv["relic"]))
			return false

		for u in units:
			if u.team == MechUnit.Team.ENEMY and u.is_alive() and u.pilot_ejected:
				claim_salvaged_gear(u)
		frames_captured += unmanned_enemies
		if bool(mission_cfg.get("is_arena", false)):
			var waves := CampaignDatabase.get_arena_waves(String(mission_cfg["id"]))
			if arena_wave - 1 >= 0 and arena_wave - 1 < waves.size():
				var final_relic := GameState.unlock_relic_weapon(String(waves[arena_wave - 1].get("relic", "")))
				if not final_relic.is_empty():
					salvaged_weapons.append("RELIC: " + final_relic)
			if String(mission_cfg.get("arena_mode", "")) == "SURVIVAL":
				GameState.arena_best_wave = maxi(GameState.arena_best_wave, arena_total_waves)
			elif String(mission_cfg.get("arena_mode", "")) == "BOSS_RUSH":
				GameState.boss_rush_cleared = true
		var rank := "S" if (turn_number <= 6 and total_player_dmg_taken < 140) else ("A" if turn_number <= 9 else "B")
		var prev_ribbons := GameState.unlocked_ribbons.duplicate()
		var prev_credits := GameState.credits
		GameState.complete_mission(String(mission_cfg["id"]), rank, frames_captured)
		var escort_bonus := 0
		if convoy_unit != null and convoy_unit.is_alive():
			var c_hp := int(convoy_unit.parts["body"]["hp"])
			var c_max := int(convoy_unit.parts["body"]["max_hp"])
			if c_hp * 100 >= c_max * 75:
				GameState.credits += 400
				escort_bonus = 400
		var earned_credits := GameState.credits - prev_credits
		var new_ribbon_names: PackedStringArray = []
		for r in GameState.get_ribbon_catalog():
			var rid := String(r["id"])
			if (rid in GameState.unlocked_ribbons) and not (rid in prev_ribbons):
				new_ribbon_names.append(String(r["name"]))
		_last_victory = true
		_end_rank = rank
		if _end_stamp != null:
			_end_stamp.queue_redraw()
		_end_box.visible = true
		_end_lbl.text = build_after_action_report(rank, earned_credits, escort_bonus, new_ribbon_names)
		state = State.MISSION_END
		if is_3d_mode() and stage_3d != null:
			stage_3d.start_victory_orbit(units)
		AudioMgr.stop_ambience()
		AudioMgr.play_bgm("bgm_victory")
		AudioMgr.play_ui("sfx_field_capture")
		EventBus.battle_ended.emit(true, rank)
		return true

	if active_players == 0:
		_last_victory = false
		_end_box.visible = true
		if bool(mission_cfg.get("is_arena", false)) and String(mission_cfg.get("arena_mode", "")) == "SURVIVAL" and arena_wave > 1:
			var cleared_w := arena_wave - 1
			GameState.arena_best_wave = maxi(GameState.arena_best_wave, cleared_w)
			var bonus_c := cleared_w * 200
			GameState.credits += bonus_c
			_end_lbl.text = "OPERASI BENTENG ENDED - WAVE %d/%d REACHED\n\nWaves Cleared: %d   |   Best Record: %d/10\nSurvival Payout: +%d BND-C (Relics kept!)\n\n[A / START] Return to Hangar Hub" % [
				arena_wave, arena_total_waves, cleared_w, GameState.arena_best_wave, bonus_c
			]
		else:
			_end_lbl.text = "SIGNAL LOST - SQUAD INCAPACITATED\n\nAll Keris Frames offline.\n\n[A / START] Return to Hangar Hub"
		state = State.MISSION_END
		AudioMgr.stop_ambience()
		AudioMgr.play_bgm("bgm_defeat")
		AudioMgr.play_ui("sfx_ui_error")
		EventBus.battle_ended.emit(false, "F")
		return true

	return false


func _refresh_hud() -> void:
	var enemies_left := 0
	for u in units:
		if u.team == MechUnit.Team.ENEMY and u.is_active_combatant():
			enemies_left += 1
	var diff := String(SaveMgr.settings.get("difficulty", "STANDARD"))
	var d_tag := " [%s]" % ("VET" if diff == "VETERAN" else diff) if diff != "STANDARD" else ""

	# Update FM3 floating over-unit AP ribbon on the tactical grid (Image 3!)
	grid.float_ap_visible = false
	if selected_unit != null:
		if state == State.MOVE_PREVIEW and grid.highlight_move.has(grid.cursor_tile):
			grid.float_ap_visible = true
			grid.float_ap_tile = grid.cursor_tile
			grid.float_ap_cur = selected_unit.current_ap
			grid.float_ap_cost = int(grid.highlight_move[grid.cursor_tile])
		elif state == State.ACTION_MENU and not action_items.is_empty():
			var ca: Dictionary = action_items[clampi(action_idx, 0, action_items.size() - 1)]
			var cost_a := 0
			if String(ca["kind"]) == "ATTACK":
				cost_a = (ca["weapon"] as WeaponData).ap_cost
			elif String(ca["kind"]) == "CAPTURE":
				cost_a = 4
			elif String(ca["kind"]) in ["PIPELINE", "HIJACK", "REPAIR"]:
				cost_a = 3
			elif String(ca["kind"]) == "SCAVENGE":
				cost_a = 2
			grid.float_ap_visible = true
			grid.float_ap_tile = selected_unit.grid_pos
			grid.float_ap_cur = selected_unit.current_ap
			grid.float_ap_cost = cost_a
		elif state == State.TARGET_SELECT and active_weapon != null:
			grid.float_ap_visible = true
			grid.float_ap_tile = selected_unit.grid_pos
			grid.float_ap_cur = selected_unit.current_ap
			grid.float_ap_cost = active_weapon.ap_cost

	# FM3 Top Brushed-Silver Info Bar context text
	if state == State.ACTION_MENU and not action_items.is_empty():
		var ca2: Dictionary = action_items[clampi(action_idx, 0, action_items.size() - 1)]
		if String(ca2["kind"]) == "ATTACK":
			var cw: WeaponData = ca2["weapon"]
			_top_lbl.text = "%s : (%s)  Pow %dx%d  Rng %d-%d  Targets: %d" % [
				cw.display_name, CombatCalculator.family_key(int(cw.family)), cw.power_per_hit, cw.hits,
				cw.min_range, cw.max_range, (ca2["targets"] as Array).size()
			]
		elif String(ca2["kind"]) == "PIPELINE":
			_top_lbl.text = "Hydrogen Pipeline Blast (3AP) : 3x3 Thermal 55 dmg + Hex Break"
		elif String(ca2["kind"]) == "HIJACK":
			_top_lbl.text = "Field Hijack (3AP) : Override ejected enemy mech onto Team PLAYER!"
		else:
			_top_lbl.text = "%s - %s (AP %d/%d)" % [selected_unit.callsign, String(ca2["label"]), selected_unit.current_ap, selected_unit.max_ap]
	elif state == State.TARGET_SELECT and active_weapon != null:
		_top_lbl.text = "%s : (%s)  Select Target  |  [A] Fire  [L1/R1] Switch Target" % [
			active_weapon.display_name, CombatCalculator.family_key(int(active_weapon.family))
		]
	elif state == State.DEPLOY_PHASE:
		_top_lbl.text = "PRE-BATTLE DEPLOY - %s  |  Swap squad on BLUE tiles  |  [Start] Begin" % String(mission_cfg["title"])
	else:
		var w_tag := ""
		if bool(mission_cfg.get("is_arena", false)):
			var am := String(mission_cfg.get("arena_mode", ""))
			w_tag = (" | STG %d/%d" if am == "BOSS_RUSH" else " | W%02d/%02d") % [arena_wave, arena_total_waves]
		_top_lbl.text = "%s%s%s | T%02d | %s | FOES:%d SLV:%d" % [
			String(mission_cfg["title"]), d_tag, w_tag, turn_number, String(mission_cfg["weather"]), enemies_left, frames_captured
		]

	# Bottom FM3 Unit HUD focus (always show selected_unit during Target Select so Bottom=Player, Top=Enemy like Image 1!)
	var focus := selected_unit if (state == State.TARGET_SELECT and selected_unit != null) else _unit_at(grid.cursor_tile)
	if focus == null:
		focus = selected_unit
	if focus != null:
		_unit_portrait.visible = true
		if ResourceLoader.exists(focus.portrait_path):
			_unit_portrait.texture = load(focus.portrait_path)
		_unit_card_lbl.visible = false
	else:
		_unit_portrait.visible = false
		_unit_card_lbl.visible = true
		var cov := grid.get_cover_bonuses(grid.cursor_tile)
		var obj_txt := "Defeat or Field Capture all hostiles."
		if bool(mission_cfg.get("escort_convoy", false)):
			obj_txt = "Protect CONVOY-01 & defeat all hostiles."
		elif bool(mission_cfg.get("three_way", false)):
			obj_txt = "3-Way Clash: Defeat Meridian & Hantu!"
		elif bool(mission_cfg.get("resonance_surge", false)):
			obj_txt = "Ride Even-Turn Relay Surges (+3 AP)!"
		_unit_card_lbl.text = "TILE (%d, %d)  ELEV: %d  -  %s  |  COVER DEF:+%d%%  EVA:%+d%%\nOBJECTIVE: %s\nSelect a Squad Mech [A], press [L1/R1] to jump to ready unit, or [Start] for Menu." % [
			grid.cursor_tile.x, grid.cursor_tile.y, grid.get_elevation(grid.cursor_tile),
			grid.get_terrain_name(grid.cursor_tile), int(cov["def"] * 100), int(cov["eva"]), obj_txt
		]

	# Show Top Enemy Target Strip ONLY during TARGET_SELECT (exact FM3 Image 1 layout!)
	var show_tgt_strip := (state == State.TARGET_SELECT and not valid_targets.is_empty())
	_preview_card.visible = show_tgt_strip
	if _minimap != null:
		_minimap.visible = (not perf_visible) and (not show_tgt_strip) and (state != State.DIALOGUE)

	if show_tgt_strip:
		var tgt := valid_targets[target_idx]
		if ResourceLoader.exists(tgt.portrait_path):
			_enemy_portrait.texture = load(tgt.portrait_path)
		var prev := CombatCalculator.preview_exchange(selected_unit, tgt, active_weapon, grid)
		var ctr_txt := "CTR:%dAP!" % int(prev["counter_ap"]) if bool(prev["can_counter"]) else "NO CTR"
		var link_info := CombatCalculator.find_link_supporter(selected_unit, tgt, units)
		var link_txt := " +LINK:%s" % (link_info["unit"] as MechUnit).callsign if not link_info.is_empty() else ""
		var coat_mult := CombatCalculator.get_coating_mult(tgt.coating, int(active_weapon.damage_type), tgt.hex_shield_hp > 0)
		var coat_tag := " [WEAK x%.2f!]" % coat_mult if coat_mult > 1.05 else (" [RES x%.2f]" % coat_mult if coat_mult < 0.95 else "")
		_preview_lbl.text = "%s (%s)%s\nHIT:%d%%  EST:%dx%d%s  ELV:%+d%% FLK:+%d%%\n%s  SHD:%d%%  COAT:%s" % [
			tgt.callsign, tgt.pilot_name, link_txt, int(prev["hit_pct"]),
			int(prev["est_per_hit"]), int(prev["hits"]), coat_tag, int(prev["elev_mod"]), int(prev["flank_mod"]),
			ctr_txt, int(prev["shield_chance"]), tgt.coating
		]
	elif state == State.ACTION_MENU:
		var act_rows: Array[Dictionary] = []
		for i in range(action_items.size()):
			var it: Dictionary = action_items[i]
			var kind := String(it["kind"])
			var icon_id := kind
			if kind == "ATTACK":
				var w: WeaponData = it["weapon"]
				match w.family:
					WeaponData.Family.MELEE: icon_id = "MELEE"
					WeaponData.Family.ASSAULT: icon_id = "ASSAULT"
					WeaponData.Family.RAIL: icon_id = "RAIL"
					WeaponData.Family.MISSILE: icon_id = "MISSILE"
					WeaponData.Family.EMP: icon_id = "EMP"
			var dis := "" if bool(it["enabled"]) else " [X]"
			act_rows.append({"label": String(it["label"]) + dis, "icon": icon_id, "enabled": bool(it["enabled"])})
		_resize_action_box(act_rows.size(), 20.0)
		_action_list.configure("Select Action", act_rows, action_idx, 20.0, 11, true, UiTheme.CYAN, true)

	_paper_doll.queue_redraw()
	if _top_icons != null:
		_top_icons.queue_redraw()
	if _unit_bars != null:
		_unit_bars.queue_redraw()
	if _preview_bars != null:
		_preview_bars.queue_redraw()

	if state == State.DEPLOY_PHASE:
		_prompt_lbl.text = "[D-Pad] Move  [A] Swap  [L2/R2] Rot  [X] Inspect  [Start] Begin!" if is_3d_mode() else "[D-Pad] Move  [A] Swap Mech  [X] Inspect  [Start/Y] Begin Battle!"
	else:
		_prompt_lbl.text = "[D-Pad] Move  [A] Ok  [B] Undo  [X] Info  [Y] Threat  [L1/R1] Unit  [L2/R2] Rot  [Start] Menu" if is_3d_mode() else "[D-Pad] Move  [A] Select  [B] Undo  [X] Inspect  [Y] Threat  [L1/R1] Next  [Start] Menu"
	if _minimap != null:
		_minimap.queue_redraw()


func _draw_inspect_badges() -> void:
	if _inspect_coating.is_empty():
		return
	var c := _inspect_badges
	var row: Dictionary = CombatCalculator.COATING_MATRIX.get(_inspect_coating, CombatCalculator.COATING_MATRIX["COMPOSITE"])
	UiTheme.draw_fm3_header(c, Rect2(0, 0, 100, 18))
	UiTheme.draw_shadow_text(c, Vector2(6, 13), _inspect_coating.substr(0, 12), 9, Color("#FFF0B3"))
	var labels := ["IMP", "PRC", "THM", "EMP"]
	for i in range(4):
		var mult: float = float(row[i])
		var ry := 22.0 + float(i) * 24.0
		var col := Color("#4ADE80") if mult < 0.99 else (Color("#F87171") if mult > 1.01 else Color("#CBD5E1"))
		c.draw_rect(Rect2(0, ry, 100, 20), Color("#111B2B"))
		c.draw_rect(Rect2(0, ry, 100, 20), col, false, 1.0)
		UiTheme.draw_shadow_text(c, Vector2(8, ry + 14), labels[i], 10, Color("#E2E8F0"))
		UiTheme.draw_shadow_text(c, Vector2(54, ry + 14), "x%.2f" % mult, 10, col)


func _pilot_link_callout(uid: String) -> String:
	match uid:
		"hadi": return "On your mark, firing!"
		"nura": return "Covering your flank!"
		"surya": return "Adding heavy fire!"
		"meiling": return "Syncing follow-up pulse!"
		"iskandar": return "Squadron volley, fire!"
		"zaki": return "Taking the opening!"
	return "Supporting fire!"


func _draw_end_stamp() -> void:
	if _end_rank.is_empty():
		return
	var c := _end_stamp
	var col := Color("#FDE047") if _end_rank == "S" else (Color("#6FFFE9") if _end_rank == "A" else Color("#CBD5E1"))
	UiTheme.draw_fm3_frame(c, Rect2(0, 0, 70, 74), Color("#111B2B"))
	UiTheme.draw_fm3_header(c, Rect2(2, 2, 66, 18))
	UiTheme.draw_shadow_text(c, Vector2(18, 15), "RANK", 9, Color("#FFF0B3"))
	UiTheme.draw_shadow_text(c, Vector2(22, 56), _end_rank, 32, col)


func open_unit_inspection(u: MechUnit) -> void:
	inspect_visible = true
	_inspect_coating = u.coating
	if _inspect_badges != null:
		_inspect_badges.queue_redraw()
	_inspect_box.visible = true
	if ResourceLoader.exists(u.portrait_path):
		_inspect_portrait.texture = load(u.portrait_path)
	var coat_row: Dictionary = CombatCalculator.COATING_MATRIX.get(u.coating, CombatCalculator.COATING_MATRIX["COMPOSITE"])
	var sk_names: PackedStringArray = []
	for s in u.skills:
		sk_names.append("%s (%d%%)" % [s.display_name, int(s.trigger_rate * 100)])
	var rw := "%s (Pow %dx%d, Rng %d-%d, %dAP)" % [u.r_weapon.display_name, u.r_weapon.power_per_hit, u.r_weapon.hits, u.r_weapon.min_range, u.r_weapon.max_range, u.r_weapon.ap_cost] if u.r_weapon != null else "NONE"
	var lw := "%s (Pow %dx%d, Rng %d-%d, %dAP)" % [u.l_weapon.display_name, u.l_weapon.power_per_hit, u.l_weapon.hits, u.l_weapon.min_range, u.l_weapon.max_range, u.l_weapon.ap_cost] if u.l_weapon != null else "NONE"
	var prof_line := "\nPROFICIENCY: %s" % GameState.format_proficiency_line(u.proficiency) if u.team == MechUnit.Team.PLAYER and not u.is_convoy else ""
	var bp_line := "BACKPACK: %s%s" % [u.backpack_name, " [EMP IMMUNE]" if u.emp_resist else ""]
	_inspect_lbl.text = "%s // %s (%s)\nFRAME: %s  |  LEGS: %s  |  EVADE: %d%%\nWEIGHT/OUTPUT: %d / %d%s\n%s%s\nCOATING (%s): IMP:%.2f PRC:%.2f THM:%.2f EMP:%.2f\nR-ARM: %s\nL-ARM: %s\nSHIELD: %s   HEX SHIELD: %d/%d\nSKILLS: %s\n\n[X / B] Close Inspection" % [
		u.callsign, u.pilot_name, u.faction,
		u.mech_name, u.leg_class, u.base_evade, u.total_weight, u.total_output,
		" [LIGHT]" if u.is_lightweight() else "", bp_line, prof_line,
		u.coating, float(coat_row[0]), float(coat_row[1]), float(coat_row[2]), float(coat_row[3]),
		rw, lw, "ACTIVE" if u.has_active_shield() else "OFF", u.hex_shield_hp, u.hex_shield_max,
		", ".join(sk_names) if not sk_names.is_empty() else "None"
	]


func _draw_minimap() -> void:
	_minimap.draw_rect(Rect2(0, 0, 66, 66), Color(0.043, 0.071, 0.125, 0.88))
	_minimap.draw_rect(Rect2(0, 0, 66, 66), Color("#4CE0D2"), false, 1.0)
	for y in range(TacticalGrid.GRID_H):
		for x in range(TacticalGrid.GRID_W):
			var k := int(grid.tiles[y][x]["kind"])
			var tc := Color("#16304A")
			match k:
				TacticalGrid.TileKind.STILT: tc = Color("#6B4C35")
				TacticalGrid.TileKind.BRIDGE, TacticalGrid.TileKind.STEEL: tc = Color("#475970")
				TacticalGrid.TileKind.ROOFTOP, TacticalGrid.TileKind.CANOPY: tc = Color("#3767A3")
				TacticalGrid.TileKind.RELAY: tc = Color("#4CE0D2")
				TacticalGrid.TileKind.PILLAR: tc = Color("#E6B84C")
				TacticalGrid.TileKind.PIPELINE: tc = Color("#FF6B35")
				TacticalGrid.TileKind.MANGROVE, TacticalGrid.TileKind.BIODOME: tc = Color("#2D6A4F")
			_minimap.draw_rect(Rect2(3 + x * 5, 3 + y * 5, 4, 4), tc)
	for u in units:
		if not u.is_alive():
			continue
		var uc := Color("#6FFFE9") if u.team == MechUnit.Team.PLAYER else (Color("#E6B84C") if u.pilot_ejected else Color("#FF4D5A"))
		if u.is_convoy:
			uc = Color("#FFD166")
		elif u.faction == "MERIDIAN" and u.team == MechUnit.Team.ENEMY and not u.pilot_ejected:
			uc = Color("#F97316")
		_minimap.draw_rect(Rect2(3 + u.grid_pos.x * 5, 3 + u.grid_pos.y * 5, 4, 4), uc)
	_minimap.draw_rect(Rect2(2 + grid.cursor_tile.x * 5, 2 + grid.cursor_tile.y * 5, 6, 6), Color("#FFFFFF"), false, 1.0)


func _draw_paper_doll() -> void:
	var u := _unit_at(grid.cursor_tile)
	if u == null:
		u = selected_unit
	if u == null:
		return
	var col_for := func(part: String) -> Color:
		var hp: int = u.parts[part]["hp"]
		var mhp: int = u.parts[part]["max_hp"]
		if hp <= 0: return Color("#450A0A")
		var r := float(hp) / maxf(1.0, float(mhp))
		if r > 0.60: return Color("#4CE0D2")
		if r > 0.25: return Color("#F4A261")
		return Color("#E63946")
	# Subtle recessed schematic bay behind paper-doll
	_paper_doll.draw_rect(Rect2(0, 0, 48, 70), Color(0.03, 0.06, 0.12, 0.85))
	_paper_doll.draw_rect(Rect2(0, 0, 48, 70), Color(0.25, 0.42, 0.56, 0.55), false, 1.0)
	var draw_part := func(rect: Rect2, col: Color) -> void:
		_paper_doll.draw_rect(rect, col)
		_paper_doll.draw_rect(Rect2(rect.position, Vector2(rect.size.x, 1.5)), col.lightened(0.35))
		_paper_doll.draw_rect(rect, Color("#080E1A"), false, 1.0)
	# Head + Torso + Pauldrons + Arms + Pelvis + Legs
	draw_part.call(Rect2(17, 4, 14, 9), col_for.call("body"))
	draw_part.call(Rect2(14, 14, 20, 20), col_for.call("body"))
	draw_part.call(Rect2(4, 15, 8, 21), col_for.call("l_arm"))
	draw_part.call(Rect2(36, 15, 8, 21), col_for.call("r_arm"))
	draw_part.call(Rect2(15, 36, 7, 28), col_for.call("legs"))
	draw_part.call(Rect2(26, 36, 7, 28), col_for.call("legs"))
	if u.hex_shield_hp > 0:
		_paper_doll.draw_rect(Rect2(2, 2, 44, 66), Color("#C084FC"), false, 1.5)


func _draw_unit_bars() -> void:
	var focus := selected_unit if (state == State.TARGET_SELECT and selected_unit != null) else _unit_at(grid.cursor_tile)
	if focus == null:
		focus = selected_unit
	if focus == null:
		return
	# Authentic FM3 Bottom Strip: [Portrait] [AP + Callsign] [Weapon Card] [4 Slanted Gradient Bars]
	var status_str := (" [EJECT %dT]" % focus.ejected_countdown) if focus.pilot_ejected else (" [EMP JAM]" if focus.emp_jam_turns > 0 else (" [HIJACK]" if focus.hijacked else ""))
	UiTheme.draw_shadow_text(_unit_bars, Vector2(82, 18), "AP %2d/%2d" % [focus.current_ap, focus.max_ap], 12, Color("#FFFFFF"))
	var w_preview: WeaponData = active_weapon if (state == State.TARGET_SELECT and active_weapon != null) else null
	if w_preview == null and state == State.ACTION_MENU and not action_items.is_empty():
		var ca: Dictionary = action_items[clampi(action_idx, 0, action_items.size() - 1)]
		if String(ca["kind"]) == "ATTACK":
			w_preview = ca["weapon"]
	if w_preview == null:
		var av := focus.get_available_weapons()
		if not av.is_empty():
			w_preview = av[0]
	if w_preview != null:
		UiTheme.draw_shadow_text(_unit_bars, Vector2(82, 36), "Atk AP %d" % w_preview.ap_cost, 11, UiTheme.GOLD_HI)
		UiTheme.draw_fm3_weapon_card(_unit_bars, Vector2(262, 14), w_preview)
	UiTheme.draw_shadow_text(_unit_bars, Vector2(82, 54), "%s%s" % [focus.callsign, status_str], 10, UiTheme.CYAN_HI if focus.team == MechUnit.Team.PLAYER else UiTheme.AMBER)
	UiTheme.draw_shadow_text(_unit_bars, Vector2(82, 68), "%s  (%s)" % [focus.pilot_name, focus.leg_class], 9, Color("#CBD5E1"))
	# FM3 4-Row Slanted Parallelogram HP Bars on the right side (exact Image 3 alignment!)
	UiTheme.draw_fm3_part_stack(_unit_bars, Vector2(404, 7), focus, false)


func _draw_preview_bars() -> void:
	if state != State.TARGET_SELECT or valid_targets.is_empty() or selected_unit == null or active_weapon == null:
		return
	var tgt := valid_targets[target_idx]
	# Left side of Top Target Strip: Enemy's 4 Slanted Red-Yellow FM3 HP Bars (Image 1!)
	UiTheme.draw_fm3_part_stack(_preview_bars, Vector2(10, 5), tgt, false)
	# Visual Hit % gauge along bottom of center exchange readout
	var prev := CombatCalculator.preview_exchange(selected_unit, tgt, active_weapon, grid)
	var hit_r := float(int(prev["hit_pct"])) / 100.0
	var h_col := UiTheme.CYAN if hit_r >= 0.75 else (UiTheme.GOLD if hit_r >= 0.50 else UiTheme.CRIMSON)
	UiTheme.draw_meter(_preview_bars, Rect2(246, 58, 176, 10), hit_r, h_col, 10)
	var can_ctr := bool(prev["can_counter"])
	var ctr_col := UiTheme.CRIMSON if can_ctr else UiTheme.CYAN
	_preview_bars.draw_rect(Rect2(430, 58, 106, 10), Color(ctr_col.r, ctr_col.g, ctr_col.b, 0.24))
	_preview_bars.draw_rect(Rect2(430, 58, 106, 10), ctr_col, false, 1.0)
	var badge := "COUNTER RISK" if can_ctr else "SAFE SHOT"
	UiTheme.draw_shadow_text(_preview_bars, Vector2(442, 66), badge, 8, ctr_col.lightened(0.35))


func _draw_top_icons() -> void:
	var w_id := String(mission_cfg.get("weather", "CLEAR"))
	UiTheme.draw_icon(_top_icons, Vector2(8, 7), w_id, UiTheme.CYAN)
	UiTheme.draw_icon(_top_icons, Vector2(602, 7), "FOE", UiTheme.CRIMSON)


func _move_cursor(dir: Vector2i) -> void:
	var nxt := grid.cursor_tile + dir
	if grid.in_bounds(nxt):
		grid.cursor_tile = nxt
		_camera.position = grid.grid_to_world(nxt)
		if stage_3d != null:
			stage_3d.focus_tile(nxt)
		if state == State.MOVE_PREVIEW and selected_unit != null:
			grid.highlight_range.clear()
			if grid.highlight_move.has(nxt):
				var p := grid.compute_path(selected_unit.grid_pos, nxt, selected_unit.current_ap, selected_unit.leg_class, selected_unit.is_part_broken("legs"), _occupied_map(selected_unit))
				p.push_front(selected_unit.grid_pos)
				grid.highlight_path = p
				var wpns := selected_unit.get_available_weapons()
				if not wpns.is_empty():
					var pw := wpns[0]
					for rt in grid.compute_weapon_range(nxt, pw.min_range, pw.max_range):
						if not grid.highlight_move.has(rt):
							grid.highlight_range.append(rt)
			else:
				grid.highlight_path.clear()
		AudioMgr.play_ui("sfx_ui_cursor")
		_refresh_hud()


func _animate_unit_walk(unit: MechUnit, path: Array[Vector2i]) -> void:
	for step_tile in path:
		unit.facing = _cardinal_dir(step_tile - unit.grid_pos)
		unit.refresh_modular_sprites()
		var target_pos := grid.grid_to_world(step_tile)
		unit.z_index = (step_tile.x + step_tile.y) * 10 + 5
		_camera.position = target_pos

		var k := int(grid.get_cell(step_tile)["kind"])
		if unit.leg_class == "HOVER":
			AudioMgr.play_sfx("sfx_mech_hover", 0.06)
		elif k == TacticalGrid.TileKind.WATER or k == TacticalGrid.TileKind.MANGROVE:
			AudioMgr.play_sfx("sfx_mech_step_water", 0.06)
		else:
			AudioMgr.play_sfx("sfx_mech_step_wood", 0.06)

		var step_dur := 0.022 if is_fast_enemy_phase() else 0.055
		if is_3d_mode() and stage_3d != null:
			await stage_3d.animate_unit_walk_3d(unit, step_tile, step_dur)
		else:
			var mid_pos := (unit.position + target_pos) * 0.5 + Vector2(0, 0 if unit.leg_class == "HOVER" else -6)
			var tw := create_tween()
			tw.tween_property(unit, "position", mid_pos.round(), step_dur)
			tw.tween_property(unit, "position", target_pos.round(), step_dur)
			await tw.finished
		unit.grid_pos = step_tile
	_sync_unit_transforms()


func _cycle_ready_player(step: int) -> void:
	var ready := _team_units(MechUnit.Team.PLAYER).filter(func(u: MechUnit) -> bool: return u.is_active_combatant() and u.current_ap > 0)
	if ready.is_empty():
		return
	var idx := 0
	for i in range(ready.size()):
		if ready[i].grid_pos == grid.cursor_tile:
			idx = (i + step + ready.size()) % ready.size()
			break
	grid.cursor_tile = ready[idx].grid_pos
	_camera.position = grid.grid_to_world(grid.cursor_tile)
	if stage_3d != null:
		stage_3d.focus_tile(grid.cursor_tile)
	AudioMgr.play_ui("sfx_ui_tab")
	_refresh_hud()


func _rebuild_threat_overlay() -> void:
	grid.highlight_threat.clear()
	if not threat_visible:
		return
	var seen: Dictionary = {}
	for e in _team_units(MechUnit.Team.ENEMY):
		if not e.is_active_combatant():
			continue
		var reach := grid.compute_reachable(e.grid_pos, e.current_ap, e.leg_class, e.is_part_broken("legs"), _occupied_map(e))
		for t in reach.keys():
			seen[t] = true
	for t in seen.keys():
		grid.highlight_threat.append(t)


func _read_dpad(event: InputEvent) -> Vector2i:
	var raw := Vector2i.ZERO
	if event.is_action_pressed("move_up"): raw = Vector2i(0, -1)
	elif event.is_action_pressed("move_down"): raw = Vector2i(0, 1)
	elif event.is_action_pressed("move_left"): raw = Vector2i(-1, 0)
	elif event.is_action_pressed("move_right"): raw = Vector2i(1, 0)
	if raw != Vector2i.ZERO and is_3d_mode() and stage_3d != null:
		return stage_3d.transform_dpad(raw)
	return raw


func _cardinal_dir(delta: Vector2i) -> Vector2i:
	if absi(delta.x) >= absi(delta.y):
		return Vector2i.RIGHT if delta.x >= 0 else Vector2i.LEFT
	return Vector2i.DOWN if delta.y >= 0 else Vector2i.UP


func _unit_at(pos: Vector2i) -> MechUnit:
	for u in units:
		if u.is_alive() and u.grid_pos == pos:
			return u
	return null


func _occupied_map(exclude: MechUnit) -> Dictionary:
	var occ: Dictionary = {}
	for u in units:
		if u != exclude and u.is_alive():
			occ[u.grid_pos] = true
	return occ


func _team_units(t: MechUnit.Team) -> Array[MechUnit]:
	var out: Array[MechUnit] = []
	for u in units:
		if u.team == t:
			out.append(u)
	return out


func _find_targets_for(attacker: MechUnit, weapon: WeaponData) -> Array[MechUnit]:
	var out: Array[MechUnit] = []
	for u in units:
		if u.team != attacker.team and u.is_active_combatant():
			var d := CombatCalculator.manhattan(attacker.grid_pos, u.grid_pos)
			if d >= weapon.min_range and d <= weapon.max_range:
				out.append(u)
	return out


func _find_capturable_frames(actor: MechUnit) -> Array[MechUnit]:
	var out: Array[MechUnit] = []
	for u in units:
		if u.team != actor.team and u.is_alive() and u.pilot_ejected:
			if CombatCalculator.manhattan(actor.grid_pos, u.grid_pos) <= actor.salvage_range:
				out.append(u)
	return out


func _nearest_hostile(actor: MechUnit) -> MechUnit:
	var best: MechUnit = null
	var best_d := 999
	for u in units:
		if u.team != actor.team and u.is_active_combatant():
			var d := CombatCalculator.manhattan(actor.grid_pos, u.grid_pos)
			if d < best_d:
				best_d = d
				best = u
	return best


func _find_nearby_pipelines(actor: MechUnit) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for dy in range(-3, 4):
		for dx in range(-3, 4):
			if absi(dx) + absi(dy) <= 3:
				var c := actor.grid_pos + Vector2i(dx, dy)
				if grid.is_pipeline(c):
					out.append(c)
	return out
