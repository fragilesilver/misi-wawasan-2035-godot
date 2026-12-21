class_name CampaignHub
extends Control
## Mobile Hangar Command Hub (640x480 D-Pad-Native):
## - Deploy Next Main Mission (or FM3-style Route Split Choice / Finale Ending Choice!)
## - Side Operations Board (S1-S7), Mobile Hangar, B-NET 2035 Terminal, 10-Slot Save/Load.

enum Mode { MAIN, SIDE_OPS, REPLAY, ARENA, RIBBONS, ARCHIVE, BANTER, OPTIONS, SAVE_SLOTS, ROUTE_SPLIT, FINALE_CHOICE, ENDING_VIEW }

var mode: Mode = Mode.MAIN
var menu_idx: int = 0
var sub_idx: int = 0
var archive_tab: int = 0          # 0 = Mech Encyclopedia (11 chassis), 1 = BGM Jukebox (14 tracks)
var playing_jukebox_track: String = ""

var _top_lbl: Label
var _left_lbl: Label
var _right_lbl: Label
var _portrait: TextureRect
var _mech_turntable: MechTurntable3D
var _mech_preview: Node2D
var _mech_mat: ShaderMaterial
var _mech_layers: Dictionary = {}
var _brunei_map: Control
var _map_district: String = "BRUNEI_MUARA"
var _map_pulse: float = 0.0
var _prompt_lbl: PromptBar
var _flash_msg: String = ""

const MAIN_ITEMS: Array[Dictionary] = [
	{"id": "NEXT", "label": "DEPLOY NEXT OPERATION"},
	{"id": "SIDE", "label": "OPTIONAL SIDE OPERATIONS"},
	{"id": "REPLAY", "label": "REPLAY CLEARED MISSIONS"},
	{"id": "ARENA", "label": "ENDGAME ARENA (SURVIVAL / BOSS RUSH)"},
	{"id": "HANGAR", "label": "MOBILE HANGAR (EQUIP / PAINT / SHOP)"},
	{"id": "BNET", "label": "B-NET 2035 TERMINAL"},
	{"id": "RIBBONS", "label": "SERVICE RIBBONS (MEDALS)"},
	{"id": "ARCHIVE", "label": "MECH DOSSIER & BGM JUKEBOX"},
	{"id": "BANTER", "label": "TEH TARIK LOUNGE (SQUAD TALK)"},
	{"id": "OPTIONS", "label": "OPTIONS (DIFFICULTY / AUDIO / PAD)"},
	{"id": "SAVE", "label": "SAVE CAMPAIGN (10 SLOTS)"},
	{"id": "TITLE", "label": "RETURN TO TITLE SCREEN"},
]

const BANTER_TOPICS: Array[Dictionary] = [
	{"who": "SGT. NURA // PELANDUK-2", "p": "portrait_nura", "title": "Ambuyat & Cacah Debate",
	 "body": "Nura: 'After we chase these Signal Ghosts out of Brunei Bay, first round of ambuyat at Tamu Kianggeh is on Hadi!'\n\nSurya: 'Only if you promise tempoyak AND binjai sauce. And don't spill teh tarik on your hover thrusters again.'\n\nHadi: 'Deal. Just keep your legs intact until then.'"},
	{"who": "CPL. SURYA // HELANG-3", "p": "portrait_surya", "title": "Night Shift on Seria Rigs",
	 "body": "Surya: 'Ten years running heavy cranes on Champion Offshore taught me one rule: respect the wind, respect your weight-to-output margin, and never trust a Meridian contractor smiling during an audit.'\n\nHadi: 'Good thing you're watching our flank, bang.'"},
	{"who": "DR. MEI-LING // BAYU-4", "p": "portrait_meiling", "title": "The Signal in the Rainforest",
	 "body": "Mei-Ling: 'Listen to the telemetry recordings from Tasek Merimbun... The Hantu Isyarat aren't broadcasting static. It's rhythmic, almost like they're trying to harmonize with B-NET.'\n\nNura: 'Well, they have a terrible way of saying salam!'"},
	{"who": "LT. HADI // ENGGANG-1", "p": "portrait_hadi", "title": "Wawasan 2035 Promise",
	 "body": "Hadi: 'I joined ITP to build disaster-response frames that kept Kampong Ayer dry during monsoons, not fight a shadow war.'\n\nCol. Rashid (over comms): 'Peace is built by the people willing to guard it quietly, Lieutenant. Brunei is counting on Enggang.'"},
	{"who": "CAPT. ISKANDAR / AWANG ZAKI", "p": "portrait_iskandar", "title": "District Pride (Belait & Temburong)",
	 "body": "Iskandar: 'Whether we're holding steel decks off Belait or elevated walkways over Ulu Temburong's canopy, every district of Brunei Darussalam is worth fighting for.'\n\nZaki: 'From golden domes to emerald trees, nobody takes our home.'"},
]


func _ready() -> void:
	size = Vector2(640, 480)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	AudioMgr.stop_ambience()
	if GameState.current_mission_id == "ROUTE_SPLIT" or GameState.current_mission_id == "FINALE_CHOICE":
		AudioMgr.play_bgm("bgm_briefing")
	else:
		AudioMgr.play_bgm("bgm_hub_bnet")
	_build_ui()

	if GameState.current_mission_id == "ROUTE_SPLIT":
		mode = Mode.ROUTE_SPLIT
		sub_idx = 0
	elif GameState.current_mission_id == "FINALE_CHOICE":
		mode = Mode.FINALE_CHOICE
		sub_idx = 0
	_refresh()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#0B1220")
	bg.size = Vector2(640, 480)
	add_child(bg)

	var top_bar := UiTheme.make_fm3_silver_bar(Vector2(6, 4), Vector2(628, 28), 0.94)
	add_child(top_bar)
	_top_lbl = _lbl(Vector2(14, 9), Vector2(612, 20), Color("#FEF08A"), 11)
	add_child(_top_lbl)

	# Left Menu Panel (FM3 Brushed-Silver Frame)
	var lp := _panel(Vector2(10, 38), Vector2(286, 410), UiTheme.CYAN, "// COMMAND DECK")
	add_child(lp)
	_left_lbl = _lbl(Vector2(12, 24), Vector2(262, 378), Color("#F1F5F9"), 11)
	_left_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	lp.add_child(_left_lbl)

	# Right Intel / Briefing Panel (FM3 Brushed-Silver Frame)
	var rp := _panel(Vector2(306, 38), Vector2(324, 410), UiTheme.GOLD, "// TACTICAL BRIEFING")
	add_child(rp)

	_portrait = TextureRect.new()
	_portrait.position = Vector2(12, 24)
	_portrait.size = Vector2(84, 98)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.texture = load("res://assets/portraits/portrait_hadi.png")
	rp.add_child(_portrait)

	# Live 3D Rotating Wanzer Turntable (shown in Mech Encyclopedia!)
	_mech_turntable = MechTurntable3D.new()
	_mech_turntable.position = Vector2(12, 24)
	_mech_turntable.size = Vector2(84, 98)
	_mech_turntable.visible = false
	rp.add_child(_mech_turntable)

	# Live 96x96 Palette-Swapped Mech Silhouette Preview (shown in Mech Encyclopedia!)
	_mech_preview = Node2D.new()
	_mech_preview.position = Vector2(54, 72)
	_mech_preview.visible = false
	rp.add_child(_mech_preview)
	_mech_mat = ShaderMaterial.new()
	_mech_mat.shader = load("res://shaders/mech_palette_swap.gdshader")
	for layer_name in ["bp", "legs", "l_arm", "body", "r_arm"]:
		var sp := Sprite2D.new()
		sp.material = _mech_mat
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_mech_preview.add_child(sp)
		_mech_layers[layer_name] = sp

	# Crisp procedural 4-District Brunei Darussalam Tactical Map widget (208x98)
	_brunei_map = Control.new()
	_brunei_map.position = Vector2(104, 22)
	_brunei_map.size = Vector2(208, 98)
	_brunei_map.draw.connect(_draw_brunei_map)
	rp.add_child(_brunei_map)

	_right_lbl = _lbl(Vector2(12, 128), Vector2(300, 272), Color("#F1F5F9"), 11)
	_right_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	rp.add_child(_right_lbl)

	# Bottom console button glyph strip
	_prompt_lbl = PromptBar.new()
	_prompt_lbl.position = Vector2(0, 456)
	_prompt_lbl.size = Vector2(640, 24)
	add_child(_prompt_lbl)


func _panel(pos: Vector2, sz: Vector2, col: Color, header_tag: String = "") -> ColorRect:
	return UiTheme.make_fm3_panel(pos, sz, header_tag, col)


func _line(parent: Node, pos: Vector2, sz: Vector2, col: Color) -> void:
	var c := ColorRect.new()
	c.color = col
	c.position = pos
	c.size = sz
	parent.add_child(c)


func _lbl(pos: Vector2, sz: Vector2, col: Color, fsize: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = sz
	l.add_theme_color_override("font_color", col)
	l.add_theme_font_size_override("font_size", fsize)
	return l


func _process(delta: float) -> void:
	_map_pulse += delta * 4.5
	if _brunei_map != null:
		_brunei_map.queue_redraw()


func _draw_brunei_map() -> void:
	var m := _brunei_map
	# South China Sea & Brunei Bay backdrop + frame
	m.draw_rect(Rect2(0, 0, 208, 98), Color("#071526"))
	# Subtle tactical lat/lon grid over sea
	for gx in range(26, 208, 26):
		m.draw_line(Vector2(gx, 1), Vector2(gx, 97), Color(0.20, 0.45, 0.58, 0.18), 1.0)
	for gy in range(24, 98, 24):
		m.draw_line(Vector2(1, gy), Vector2(207, gy), Color(0.20, 0.45, 0.58, 0.18), 1.0)

	# Surrounding Borneo / Sarawak / Limbang corridor landmass (muted dark slate so Brunei & Brunei Bay pop!)
	var borneo := PackedVector2Array([
		Vector2(0, 62), Vector2(35, 46), Vector2(81, 37), Vector2(111, 21),
		Vector2(129, 14), Vector2(150, 9), Vector2(142, 20), Vector2(134, 28),
		Vector2(136, 36), Vector2(146, 30), Vector2(150, 22), Vector2(170, 22),
		Vector2(186, 17), Vector2(208, 12), Vector2(208, 98), Vector2(0, 98),
	])
	m.draw_colored_polygon(borneo, Color("#0E1D30"))
	m.draw_line(Vector2(0, 62), Vector2(35, 46), Color(0.24, 0.46, 0.60, 0.45), 1.0)
	m.draw_polyline(PackedVector2Array([Vector2(134, 28), Vector2(136, 36), Vector2(146, 30)]), Color(0.24, 0.46, 0.60, 0.45), 1.0)
	m.draw_polyline(PackedVector2Array([Vector2(170, 22), Vector2(186, 17), Vector2(208, 12)]), Color(0.24, 0.46, 0.60, 0.45), 1.0)

	# True Geographic 4-District Brunei Darussalam Polygons (projected lat/lon + Limbang split!)
	var polys := {
		"BELAIT": PackedVector2Array([
			Vector2(35, 46), Vector2(54, 42), Vector2(81, 37), Vector2(86, 48),
			Vector2(96, 57), Vector2(91, 68), Vector2(96, 78), Vector2(78, 84),
			Vector2(60, 82), Vector2(47, 72), Vector2(27, 63), Vector2(24, 54),
		]),
		"TUTONG": PackedVector2Array([
			Vector2(81, 37), Vector2(95, 28), Vector2(111, 21), Vector2(117, 28),
			Vector2(119, 36), Vector2(115, 44), Vector2(106, 50), Vector2(101, 62),
			Vector2(96, 78), Vector2(91, 68), Vector2(96, 57), Vector2(86, 48),
		]),
		"BRUNEI_MUARA": PackedVector2Array([
			Vector2(111, 21), Vector2(129, 14), Vector2(150, 9), Vector2(149, 14),
			Vector2(142, 20), Vector2(136, 23), Vector2(132, 30), Vector2(126, 34),
			Vector2(119, 36), Vector2(117, 28),
		]),
		"TEMBURONG": PackedVector2Array([
			Vector2(150, 22), Vector2(160, 20), Vector2(170, 22), Vector2(174, 31),
			Vector2(181, 40), Vector2(184, 50), Vector2(179, 62), Vector2(168, 68),
			Vector2(158, 62), Vector2(155, 50), Vector2(150, 39), Vector2(146, 30),
		]),
	}
	var pins := {
		"BELAIT": Vector2(58, 60),
		"TUTONG": Vector2(100, 42),
		"BRUNEI_MUARA": Vector2(133, 21),
		"TEMBURONG": Vector2(167, 44),
	}
	var base_cols := {
		"BELAIT": Color("#3A4F63"),
		"TUTONG": Color("#2A6050"),
		"BRUNEI_MUARA": Color("#245C78"),
		"TEMBURONG": Color("#1E6341"),
	}
	for dk in polys.keys():
		var active: bool = (dk == _map_district)
		var fill: Color = base_cols[dk].lightened(0.28) if active else base_cols[dk]
		var edge := Color("#FFD166") if active else Color("#4CE0D2")
		m.draw_colored_polygon(polys[dk], fill)
		var loop := PackedVector2Array(polys[dk])
		loop.append(polys[dk][0])
		m.draw_polyline(loop, edge, 1.5 if active else 1.0)

	# Pulau Muara Besar island inside Brunei Bay
	var pmb := PackedVector2Array([Vector2(148, 15), Vector2(154, 14), Vector2(155, 17), Vector2(149, 18)])
	m.draw_colored_polygon(pmb, base_cols["BRUNEI_MUARA"].lightened(0.18))

	# Curved glowing cyan SOAS Bridge spanning Brunei Bay (Kota Batu <-> Labu, Temburong!)
	m.draw_polyline(PackedVector2Array([Vector2(141, 20), Vector2(146, 22), Vector2(151, 22)]), Color("#6FFFE9"), 2.0)

	# Crisp border frame
	m.draw_rect(Rect2(0.5, 0.5, 207, 97), Color("#2B5C78"), false, 1.0)

	# District beacon pins + pulsing target reticle on active mission district
	for dk in pins.keys():
		var pt: Vector2 = pins[dk]
		if dk == _map_district:
			var r := 5.0 + sin(_map_pulse) * 2.0
			m.draw_arc(pt, r, 0.0, TAU, 16, Color("#FFD166"), 1.5)
			m.draw_rect(Rect2(pt - Vector2(2, 2), Vector2(4, 4)), Color("#FFF0B3"))
		else:
			m.draw_rect(Rect2(pt - Vector2(2, 2), Vector2(4, 4)), Color("#4CE0D2"))


func _refresh() -> void:
	var rt_name := "ACT I: SHARED" if GameState.route == "SHARED" else ("ROUTE A: PERISAI DAULAT" if GameState.route == "ROUTE_A" else "ROUTE B: GEMA RIMBA")
	var pct := mini(100, int(round(float(GameState.completed_missions.size()) * 100.0 / 23.0)))
	_top_lbl.text = "HANGAR HUB | %s | %d%% | %d BND-C | SLV:%d" % [rt_name, pct, GameState.credits, GameState.total_salvaged]
	var show_mech := (mode == Mode.ARCHIVE and archive_tab == 0)
	var use_3d := (String(SaveMgr.settings.get("graphics_mode", "3D_PS1")) == "3D_PS1")
	if _mech_turntable != null:
		_mech_turntable.visible = show_mech and use_3d
	if _mech_preview != null:
		_mech_preview.visible = show_mech and not use_3d
	if _portrait != null:
		_portrait.visible = not show_mech

	match mode:
		Mode.MAIN:
			var lines: PackedStringArray = ["COMMAND DECK:", ""]
			for i in range(MAIN_ITEMS.size()):
				var pre := ">> " if i == menu_idx else "   "
				lines.append(pre + String(MAIN_ITEMS[i]["label"]))
			if not _flash_msg.is_empty():
				lines.append("")
				lines.append(_flash_msg)
			_left_lbl.text = "\n".join(lines)

			var nxt := CampaignDatabase.get_mission(GameState.current_mission_id)
			_map_district = String(nxt["district"])
			var pilots_txt := ", ".join(GameState.unlocked_pilots).to_upper()
			_portrait.texture = load("res://assets/portraits/portrait_hadi.png")
			_right_lbl.text = "NEXT MAIN OPERATION:\n%s\n\nDISTRICT: %s  |  WEATHER: %s\nREWARD: %d BND-C  |  DIFF: %s\n\nACTIVE SQUAD:\n%s\n\nCLEARED: %d  |  S-RANKS: %d  |  RELICS: %d/4\nVAULTS: %d/7  |  RIBBONS: %d/%d" % [
				String(nxt["title"]), String(nxt["district"]), String(nxt["weather"]),
				int(nxt["reward"]), String(SaveMgr.settings.get("difficulty", "STANDARD")),
				pilots_txt, GameState.completed_missions.size(),
				GameState.count_s_ranks(), GameState.count_unlocked_relics(),
				GameState.bnet_unlocked_vaults.size(), GameState.unlocked_ribbons.size(), GameState.get_ribbon_catalog().size()
			]
			_prompt_lbl.text = "[D-Pad] Select    [A / Z] Open    [B / X] Clear Notice"

		Mode.SIDE_OPS:
			var lines: PackedStringArray = ["OPTIONAL SIDE OPERATIONS:", ""]
			for i in range(GameState.unlocked_side_ops.size()):
				var sid := GameState.unlocked_side_ops[i]
				var m := CampaignDatabase.get_mission(sid)
				var rk := String(GameState.mission_ranks.get(sid, ""))
				var done := (" [%s]" % rk) if not rk.is_empty() else (" [CLEAR]" if sid in GameState.completed_missions else "")
				lines.append((">> " if i == sub_idx else "   ") + String(m["title"]) + done)
			_left_lbl.text = "\n".join(lines)
			var cur_m := CampaignDatabase.get_mission(GameState.unlocked_side_ops[sub_idx])
			_map_district = String(cur_m["district"])
			_right_lbl.text = "%s\n\nDISTRICT: %s\nWEATHER: %s\nPAYOUT: %d BND-C\n\n%s" % [
				String(cur_m["title"]), String(cur_m["district"]), String(cur_m["weather"]),
				int(cur_m["reward"]), String(cur_m["intro"][0]["t"])
			]
			_prompt_lbl.text = "[D-Pad] Choose Side Op    [A / Z] Deploy    [B / X] Back"

		Mode.REPLAY:
			var cleared := GameState.completed_missions
			if cleared.is_empty():
				_left_lbl.text = "REPLAY CLEARED MISSIONS:\n\n  (No operations cleared yet.\n   Complete M1 to unlock Replay!)"
				_right_lbl.text = "MISSION ARCHIVE / REPLAY\n\nReplay any cleared mission to earn S-Ranks, raise Weapon Proficiency (E -> S), and Field Capture enemy weapons without advancing the story!"
				_prompt_lbl.text = "[B / X] Return to Command Deck"
			else:
				sub_idx = clampi(sub_idx, 0, cleared.size() - 1)
				var win_s := 10
				var s0 := clampi(sub_idx - 4, 0, maxi(0, cleared.size() - win_s))
				var s1 := mini(cleared.size(), s0 + win_s)
				var lines: PackedStringArray = ["REPLAY CLEARED OPS (%d/%d):" % [sub_idx + 1, cleared.size()], ""]
				for i in range(s0, s1):
					var mid := cleared[i]
					var rm := CampaignDatabase.get_mission(mid)
					var rk := String(GameState.mission_ranks.get(mid, ""))
					var badge := (" [%s]" % rk) if not rk.is_empty() else ""
					lines.append((">> " if i == sub_idx else "   ") + String(rm["title"]) + badge)
				_left_lbl.text = "\n".join(lines)
				var cur_r := CampaignDatabase.get_mission(cleared[sub_idx])
				_map_district = String(cur_r["district"])
				_right_lbl.text = "REPLAY: %s\n\nDISTRICT: %s  |  WEATHER: %s\nREWARD: %d BND-C\n\nPractice S-Rank clears, train Weapon Proficiency, or salvage enemy gear!" % [
					String(cur_r["title"]), String(cur_r["district"]), String(cur_r["weather"]), int(cur_r["reward"])
				]
				_prompt_lbl.text = "[Up/Down] Choose Mission    [A / Z] Replay Op    [B / X] Back"

		Mode.ARENA:
			sub_idx = clampi(sub_idx, 0, 1)
			var br_tag := "[CLEARED ★]" if GameState.boss_rush_cleared else "[OPEN]"
			var lines: PackedStringArray = [
				"ENDGAME CRUCIBLE ARENA (v5.0):",
				"",
				(">> " if sub_idx == 0 else "   ") + "OPERASI BENTENG (10-WAVE SURVIVAL)",
				"     BEST WAVE: %d / 10  |  KG. AYER" % GameState.arena_best_wave,
				"",
				(">> " if sub_idx == 1 else "   ") + "CABARAN JAGUH (4-STAGE BOSS RUSH)",
				"     STATUS: %s  |  CHAMPION-IX" % br_tag,
				"",
				"LEGENDARY RELICS UNLOCKED (%d / 4):" % GameState.count_unlocked_relics(),
			]
			var wpns := CampaignDatabase.get_weapons()
			for rid in CampaignDatabase.get_relic_weapon_ids():
				var got := rid in GameState.weapon_inventory
				var wn := (wpns[rid] as WeaponData).display_name
				lines.append(("  [★] " if got else "  [ ] ") + wn)
			_left_lbl.text = "\n".join(lines)
			if sub_idx == 0:
				_map_district = "BRUNEI_MUARA"
				_portrait.texture = load("res://assets/portraits/portrait_hadi.png")
				_right_lbl.text = "OPERASI BENTENG - 10-WAVE SURVIVAL\n\nHold Cyber-Kampong Ayer against 10 escalating waves of Hantu, Meridian Aces & Suara Pertama!\n\n• +35% Squad Repair & AP Refresh after each wave\n• Clear W3 / W5 / W7 / W10 to forge 4 Legendary Relic Weapons!\n• Partial +200 BND-C/wave payout even on defeat."
			else:
				_map_district = "BELAIT"
				_portrait.texture = load("res://assets/portraits/portrait_rashid.png")
				_right_lbl.text = "CABARAN JAGUH - 4-STAGE BOSS RUSH\n\nFour back-to-back Ace Boss duels on Belait's Champion-IX Offshore Rig:\n1. Vespera Vance   2. Pemandu Conductor\n3. Col. Rashid     4. Suara Pertama Apex\n\n• +35% Squad Repair between stages\n• Unlocks Legendary Relic Weapons & 3000 BND-C!"
			_prompt_lbl.text = "[Up/Down] Select Gauntlet    [A / Z] Launch Crucible    [B / X] Back"

		Mode.RIBBONS:
			GameState.evaluate_ribbons()
			var ribs := GameState.get_ribbon_catalog()
			sub_idx = clampi(sub_idx, 0, ribs.size() - 1)
			var lines: PackedStringArray = ["WAWASAN SERVICE RIBBONS (%d/%d):" % [GameState.unlocked_ribbons.size(), ribs.size()], ""]
			for i in range(ribs.size()):
				var r: Dictionary = ribs[i]
				var got := String(r["id"]) in GameState.unlocked_ribbons
				lines.append(("> " if i == sub_idx else "  ") + ("[★] " if got else "[ ] ") + String(r["name"]))
			_left_lbl.text = "\n".join(lines)
			var sel_r: Dictionary = ribs[sub_idx]
			var earned := String(sel_r["id"]) in GameState.unlocked_ribbons
			_portrait.texture = load("res://assets/portraits/portrait_rashid.png")
			_right_lbl.text = "SERVICE RIBBON: %s\nSTATUS: %s\n--------------------------------\n\nREQUIREMENT:\n%s\n\nEarned ribbons carry over across New Game+ runs!" % [
				String(sel_r["name"]), "EARNED [★]" if earned else "LOCKED", String(sel_r["desc"])
			]
			_prompt_lbl.text = "[Up / Down] Inspect Ribbon    [B / X] Back to Hub"

		Mode.ARCHIVE:
			if archive_tab == 0:
				var mechs := CampaignDatabase.get_mech_encyclopedia()
				sub_idx = clampi(sub_idx, 0, mechs.size() - 1)
				var lines: PackedStringArray = ["[MECH DOSSIER]  |   BGM JUKEBOX", ""]
				for i in range(mechs.size()):
					var prefix := "> " if i == sub_idx else "  "
					lines.append(prefix + String(mechs[i]["name"]))
				_left_lbl.text = "\n".join(lines)
				var m_entry: Dictionary = mechs[sub_idx]
				_update_mech_dossier_preview(m_entry)
				_right_lbl.text = "%s\nPILOT: %s\nFACTION: %s\nROLE: %s\n--------------------------------\n%s" % [
					String(m_entry["name"]), String(m_entry["pilot"]), String(m_entry["faction"]),
					String(m_entry["role"]), String(m_entry["lore"])
				]
				_prompt_lbl.text = "[Up/Down] Chassis   [L1/R1/Left/Right] BGM Jukebox   [B] Back"
			else:
				var tracks := CampaignDatabase.get_bgm_jukebox()
				sub_idx = clampi(sub_idx, 0, tracks.size() - 1)
				var win_s := 11
				var s0 := clampi(sub_idx - 5, 0, maxi(0, tracks.size() - win_s))
				var s1 := mini(tracks.size(), s0 + win_s)
				var lines: PackedStringArray = [" MECH DOSSIER   |  [BGM JUKEBOX]", ""]
				for i in range(s0, s1):
					var tr: Dictionary = tracks[i]
					var playing_mark := " ♪" if String(tr["track"]) == playing_jukebox_track else ""
					lines.append(("> " if i == sub_idx else "  ") + String(tr["title"]) + playing_mark)
				_left_lbl.text = "\n".join(lines)
				var sel_t: Dictionary = tracks[sub_idx]
				_portrait.texture = load("res://assets/portraits/portrait_meiling.png")
				var now_str := playing_jukebox_track if not playing_jukebox_track.is_empty() else "bgm_hub_bnet"
				_right_lbl.text = "SOUND TEST // 14-TRACK OST\n\nTRACK: %s\nZONE:  %s\nNOW PLAYING: %s\n--------------------------------\n%s\n\nPress [A] to play this track live!" % [
					String(sel_t["title"]), String(sel_t["zone"]), now_str, String(sel_t["desc"])
				]
				_prompt_lbl.text = "[Up/Down] Track   [A] Play BGM   [L1/R1] Mech Dossier   [B] Back"

		Mode.BANTER:
			var lines: PackedStringArray = ["TEH TARIK LOUNGE - SQUAD BANTER:", ""]
			for i in range(BANTER_TOPICS.size()):
				lines.append((">> " if i == sub_idx else "   ") + String(BANTER_TOPICS[i]["title"]))
			_left_lbl.text = "\n".join(lines)
			var bt: Dictionary = BANTER_TOPICS[sub_idx]
			_portrait.texture = load("res://assets/portraits/%s.png" % String(bt["p"]))
			_right_lbl.text = "%s\n--------------------------------\n\n%s" % [String(bt["who"]), String(bt["body"])]
			_prompt_lbl.text = "[Up / Down] Choose Conversation    [B / X] Back to Hub"

		Mode.OPTIONS:
			var gm := String(SaveMgr.settings.get("graphics_mode", "3D_PS1"))
			var cm := String(SaveMgr.settings.get("cutaway_mode", "FULL"))
			var bv := int(round(float(SaveMgr.settings.get("bgm_volume", 1.0)) * 100))
			var sv := int(round(float(SaveMgr.settings.get("sfx_volume", 1.0)) * 100))
			var ab := "EAST=OK (NINTENDO)" if bool(SaveMgr.settings.get("swap_ab", false)) else "SOUTH=OK (PORTMASTER)"
			var df := String(SaveMgr.settings.get("difficulty", "STANDARD"))
			var es := String(SaveMgr.settings.get("enemy_speed", "NORMAL"))
			var rows := [
				"GRAPHICS ENGINE:  < %s >" % gm,
				"BATTLE CUTAWAYS:  < %s >" % cm,
				"BGM VOLUME:       < %d%% >" % bv,
				"SFX VOLUME:       < %d%% >" % sv,
				"FACE BUTTONS:     < %s >" % ab,
				"DIFFICULTY:       < %s >" % df,
				"ENEMY SPEED:      < %s >" % es,
			]
			var lines: PackedStringArray = ["SYSTEM OPTIONS (SAVED AUTOMATICALLY):", ""]
			for i in range(rows.size()):
				lines.append((">> " if i == sub_idx else "   ") + rows[i])
			_left_lbl.text = "\n".join(lines)
			_portrait.texture = load("res://assets/portraits/portrait_hadi.png")
			_right_lbl.text = "H700 HANDHELD PREFERENCES\n\n• GRAPHICS ENGINE: 3D_PS1 (Gritty 1999 PS1 Low-Poly 3D + L2/R2 Rotation) or 2D_PIXEL (Classic 2.5D Isometric).\n• CUTAWAYS & ENEMY SPEED: Tune combat pacing (hold [A] in battle to fast-forward!).\n• FACE BUTTONS: South=OK (PortMaster) or East=OK (Anbernic printed 'A').\n• DIFFICULTY: STANDARD / ACE / VETERAN.\n\nSaved automatically in user://saves/settings.json."
			_prompt_lbl.text = "[Up/Down] Setting   [Left/Right/A] Change   [B / X] Save & Back"

		Mode.SAVE_SLOTS:
			var lines: PackedStringArray = ["SAVE CAMPAIGN (10 SLOTS):", ""]
			for s in range(1, SaveMgr.MAX_SLOTS + 1):
				lines.append(("> " if s == sub_idx + 1 else "  ") + SaveMgr.get_slot_summary(s))
			_left_lbl.text = "\n".join(lines)
			_right_lbl.text = "H700 PORTABLE SAVE SYSTEM\n\nEach slot stores complete Route A/B state, squad loadouts, credits, B-NET vault codes, and mission progress (<32 KB JSON).\n\n" + _flash_msg
			_prompt_lbl.text = "[D-Pad] Slot    [A / Z] Save Here    [B / X] Back"

		Mode.ROUTE_SPLIT:
			_portrait.texture = load("res://assets/portraits/portrait_rashid.png")
			_left_lbl.text = "⚡ CRITICAL DECISION (END OF ACT I)\n\n" + (">> " if sub_idx == 0 else "   ") + "ROUTE A: PERISAI DAULAT\n   (Defend Tutong & Belait Fusion Spine)\n\n" + (">> " if sub_idx == 1 else "   ") + "ROUTE B: GEMA RIMBA\n   (Escort Dr. Mei-Ling to Temburong)"
			if sub_idx == 0:
				_right_lbl.text = "ROUTE A - PERISAI DAULAT (SOVEREIGN SHIELD)\n\nJoin Col. Rashid & recruit Capt. Iskandar (Harimau-5).\n\nConfront Meridian Dynamics (Vespera Vance) across Tutong Solar Terraces, Seria Energy Corridor, and Champion-IX Offshore Rig!"
			else:
				_right_lbl.text = "ROUTE B - GEMA RIMBA (CANOPY ECHO)\n\nEscort Dr. Mei-Ling & recruit Ranger Awang Zaki (Rimba-6).\n\nInvestigate the Quiet Tide across Ulu Temburong Canopy Array, Tasek Merimbun Mist Basin, and Bio-Dome Sector 4!"
			_prompt_lbl.text = "[Up / Down] Compare Routes    [A / Z] Commit Route Decision"

		Mode.FINALE_CHOICE:
			_portrait.texture = load("res://assets/portraits/portrait_meiling.png")
			var has_key := bool(GameState.story_flags.get("choir_handshake", false))
			_left_lbl.text = "DAWN OF 2035 - FINAL CHOICE\n\n" + (">> " if sub_idx == 0 else "   ") + "ENDING 1: SOVEREIGN SILENCE\n   (Purge & Seal the Subsea Tether)\n\n" + (">> " if sub_idx == 1 else "   ") + "ENDING 2: HARMONIC WAWASAN\n   (Establish Stewardship Accord)" + (" [TRUE!]" if has_key else "")
			if sub_idx == 0:
				_right_lbl.text = "SOVEREIGN SILENCE\n\nSever the subsea resonance tether permanently so neither Meridian Dynamics nor ancient intelligences can ever dictate Brunei's destiny. Pure sovereign independence."
			else:
				_right_lbl.text = "HARMONIC WAWASAN\n\nBroadcast Dr. Mei-Ling's peaceful harmonic handshake to calm the Sentinel Archive, placing the subsea clean-energy spine under Brunei's ecological stewardship."
			_prompt_lbl.text = "[Up / Down] Choose Destiny    [A / Z] Confirm Ending"

		Mode.ENDING_VIEW:
			_portrait.texture = load("res://assets/portraits/portrait_hadi.png")
			_left_lbl.text = "CAMPAIGN COMPLETE!\n\nENDING UNLOCKED:\n%s\n\nMISSIONS CLEARED: %d\nINTACT SALVAGE: %d\nB-NET VAULTS: %d / 7\n\nPress [A] to begin NEW GAME+ (carry over credits, weapons & B-NET unlocks to experience the Alternate Route!)" % [
				GameState.ending_achieved, GameState.completed_missions.size(),
				GameState.total_salvaged, GameState.bnet_unlocked_vaults.size()
			]
			_right_lbl.text = "THANK YOU FOR PLAYING\nMISI WAWASAN 2035!\n\nAs the golden sunrise illuminates Bandar Seri Begawan, Kampong Ayer, and the emerald canopy of Temburong, Squadron Enggang stands watch over a peaceful 2035."
			_prompt_lbl.text = "[A / Z] Start New Game+ (Alternate Route)    [B / X] Title Screen"


func _input(event: InputEvent) -> void:
	match mode:
		Mode.MAIN:
			if event.is_action_pressed("move_up"):
				menu_idx = (menu_idx - 1 + MAIN_ITEMS.size()) % MAIN_ITEMS.size()
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("move_down"):
				menu_idx = (menu_idx + 1) % MAIN_ITEMS.size()
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("btn_a"):
				_flash_msg = ""
				AudioMgr.play_ui("sfx_ui_confirm")
				match String(MAIN_ITEMS[menu_idx]["id"]):
					"NEXT":
						GameState.active_mission_id = GameState.current_mission_id
						GameState.is_side_or_sim = false
						SceneRouter.goto("battle")
					"SIDE":
						mode = Mode.SIDE_OPS
						sub_idx = 0
						_refresh()
					"REPLAY":
						mode = Mode.REPLAY
						sub_idx = 0
						_refresh()
					"ARENA":
						mode = Mode.ARENA
						sub_idx = 0
						_refresh()
					"HANGAR":
						SceneRouter.goto("hangar")
					"BNET":
						SceneRouter.goto("bnet")
					"RIBBONS":
						mode = Mode.RIBBONS
						sub_idx = 0
						_refresh()
					"ARCHIVE":
						mode = Mode.ARCHIVE
						archive_tab = 0
						sub_idx = 0
						_refresh()
					"BANTER":
						mode = Mode.BANTER
						sub_idx = 0
						_refresh()
					"OPTIONS":
						mode = Mode.OPTIONS
						sub_idx = 0
						_refresh()
					"SAVE":
						mode = Mode.SAVE_SLOTS
						sub_idx = 0
						_refresh()
					"TITLE":
						SceneRouter.goto("title")

		Mode.SIDE_OPS:
			if event.is_action_pressed("move_up"):
				sub_idx = (sub_idx - 1 + GameState.unlocked_side_ops.size()) % GameState.unlocked_side_ops.size()
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("move_down"):
				sub_idx = (sub_idx + 1) % GameState.unlocked_side_ops.size()
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("btn_b"):
				mode = Mode.MAIN
				AudioMgr.play_ui("sfx_ui_cancel")
				_refresh()
			elif event.is_action_pressed("btn_a"):
				GameState.active_mission_id = GameState.unlocked_side_ops[sub_idx]
				GameState.is_side_or_sim = true
				AudioMgr.play_ui("sfx_ui_confirm")
				SceneRouter.goto("battle")

		Mode.REPLAY:
			var cleared := GameState.completed_missions
			if event.is_action_pressed("btn_b"):
				mode = Mode.MAIN
				AudioMgr.play_ui("sfx_ui_cancel")
				_refresh()
			elif not cleared.is_empty():
				if event.is_action_pressed("move_up"):
					sub_idx = (sub_idx - 1 + cleared.size()) % cleared.size()
					AudioMgr.play_ui("sfx_ui_cursor")
					_refresh()
				elif event.is_action_pressed("move_down"):
					sub_idx = (sub_idx + 1) % cleared.size()
					AudioMgr.play_ui("sfx_ui_cursor")
					_refresh()
				elif event.is_action_pressed("btn_a"):
					GameState.active_mission_id = cleared[sub_idx]
					GameState.is_side_or_sim = true
					AudioMgr.play_ui("sfx_ui_confirm")
					SceneRouter.goto("battle")

		Mode.ARENA:
			if event.is_action_pressed("move_up") or event.is_action_pressed("move_down"):
				sub_idx = 1 - sub_idx
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("btn_b"):
				mode = Mode.MAIN
				AudioMgr.play_ui("sfx_ui_cancel")
				_refresh()
			elif event.is_action_pressed("btn_a"):
				GameState.active_mission_id = "ARENA_SURVIVAL" if sub_idx == 0 else "BOSS_RUSH"
				GameState.is_side_or_sim = true
				AudioMgr.play_ui("sfx_ui_confirm")
				SceneRouter.goto("battle")

		Mode.RIBBONS:
			var ribs := GameState.get_ribbon_catalog()
			if event.is_action_pressed("move_up"):
				sub_idx = (sub_idx - 1 + ribs.size()) % ribs.size()
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("move_down"):
				sub_idx = (sub_idx + 1) % ribs.size()
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("btn_b"):
				mode = Mode.MAIN
				AudioMgr.play_ui("sfx_ui_cancel")
				_refresh()

		Mode.ARCHIVE:
			if event.is_action_pressed("btn_l1") or event.is_action_pressed("btn_r1") or event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
				archive_tab = 1 - archive_tab
				sub_idx = 0
				AudioMgr.play_ui("sfx_ui_tab")
				_refresh()
			elif event.is_action_pressed("move_up"):
				var cnt := CampaignDatabase.get_mech_encyclopedia().size() if archive_tab == 0 else CampaignDatabase.get_bgm_jukebox().size()
				sub_idx = (sub_idx - 1 + cnt) % cnt
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("move_down"):
				var cnt2 := CampaignDatabase.get_mech_encyclopedia().size() if archive_tab == 0 else CampaignDatabase.get_bgm_jukebox().size()
				sub_idx = (sub_idx + 1) % cnt2
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("btn_a") and archive_tab == 1:
				var tracks := CampaignDatabase.get_bgm_jukebox()
				var tr_id := String(tracks[clampi(sub_idx, 0, tracks.size() - 1)]["track"])
				play_jukebox_track(tr_id)
				_refresh()
			elif event.is_action_pressed("btn_b"):
				if not playing_jukebox_track.is_empty():
					playing_jukebox_track = ""
					AudioMgr.play_bgm("bgm_hub_bnet")
				mode = Mode.MAIN
				AudioMgr.play_ui("sfx_ui_cancel")
				_refresh()

		Mode.BANTER:
			if event.is_action_pressed("move_up"):
				sub_idx = (sub_idx - 1 + BANTER_TOPICS.size()) % BANTER_TOPICS.size()
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("move_down"):
				sub_idx = (sub_idx + 1) % BANTER_TOPICS.size()
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("btn_b"):
				mode = Mode.MAIN
				AudioMgr.play_ui("sfx_ui_cancel")
				_refresh()

		Mode.OPTIONS:
			if event.is_action_pressed("move_up"):
				sub_idx = (sub_idx - 1 + 7) % 7
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("move_down"):
				sub_idx = (sub_idx + 1) % 7
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("move_left") or event.is_action_pressed("move_right") or event.is_action_pressed("btn_a"):
				var step := -1 if event.is_action_pressed("move_left") else 1
				if sub_idx == 0:
					var gmodes := ["3D_PS1", "2D_PIXEL"]
					var gi := gmodes.find(String(SaveMgr.settings.get("graphics_mode", "3D_PS1")))
					if gi < 0: gi = 0
					SaveMgr.settings["graphics_mode"] = gmodes[(gi + step + 2) % 2]
				elif sub_idx == 1:
					var modes := ["FULL", "FAST", "SKIP"]
					var ci := modes.find(String(SaveMgr.settings["cutaway_mode"]))
					SaveMgr.settings["cutaway_mode"] = modes[(ci + step + 3) % 3]
				elif sub_idx == 2:
					var vols := [0.0, 0.3, 0.6, 1.0]
					var bi := vols.find(float(SaveMgr.settings["bgm_volume"]))
					if bi < 0: bi = 3
					SaveMgr.settings["bgm_volume"] = vols[(bi + step + 4) % 4]
					AudioMgr.apply_volume_settings()
				elif sub_idx == 3:
					var vols2 := [0.0, 0.3, 0.6, 1.0]
					var si := vols2.find(float(SaveMgr.settings["sfx_volume"]))
					if si < 0: si = 3
					SaveMgr.settings["sfx_volume"] = vols2[(si + step + 4) % 4]
					AudioMgr.apply_volume_settings()
				elif sub_idx == 4:
					SaveMgr.settings["swap_ab"] = not bool(SaveMgr.settings.get("swap_ab", false))
					SaveMgr.apply_input_settings()
				elif sub_idx == 5:
					var diffs := ["STANDARD", "ACE", "VETERAN"]
					var di := diffs.find(String(SaveMgr.settings.get("difficulty", "STANDARD")))
					if di < 0: di = 0
					SaveMgr.settings["difficulty"] = diffs[(di + step + 3) % 3]
				else:
					var spds := ["NORMAL", "FAST"]
					var ei := spds.find(String(SaveMgr.settings.get("enemy_speed", "NORMAL")))
					if ei < 0: ei = 0
					SaveMgr.settings["enemy_speed"] = spds[(ei + step + 2) % 2]
				SaveMgr.save_settings()
				AudioMgr.play_ui("sfx_ui_tab")
				_refresh()
			elif event.is_action_pressed("btn_b"):
				SaveMgr.save_settings()
				mode = Mode.MAIN
				AudioMgr.play_ui("sfx_ui_cancel")
				_refresh()

		Mode.SAVE_SLOTS:
			if event.is_action_pressed("move_up"):
				sub_idx = (sub_idx - 1 + SaveMgr.MAX_SLOTS) % SaveMgr.MAX_SLOTS
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("move_down"):
				sub_idx = (sub_idx + 1) % SaveMgr.MAX_SLOTS
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("btn_b"):
				mode = Mode.MAIN
				AudioMgr.play_ui("sfx_ui_cancel")
				_refresh()
			elif event.is_action_pressed("btn_a"):
				if SaveMgr.save_slot(sub_idx + 1):
					_flash_msg = "SAVED TO SLOT %02d!" % (sub_idx + 1)
					AudioMgr.play_ui("sfx_bnet_unlock")
					_refresh()

		Mode.ROUTE_SPLIT:
			if event.is_action_pressed("move_up") or event.is_action_pressed("move_down"):
				sub_idx = 1 - sub_idx
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("btn_a"):
				GameState.select_route("ROUTE_A" if sub_idx == 0 else "ROUTE_B")
				AudioMgr.play_ui("sfx_bnet_unlock")
				AudioMgr.play_bgm("bgm_hub_bnet")
				mode = Mode.MAIN
				_flash_msg = "ROUTE LOCKED: %s!" % ("PERISAI DAULAT" if sub_idx == 0 else "GEMA RIMBA")
				_refresh()

		Mode.FINALE_CHOICE:
			if event.is_action_pressed("move_up") or event.is_action_pressed("move_down"):
				sub_idx = 1 - sub_idx
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("btn_a"):
				var is_true := sub_idx == 1 and bool(GameState.story_flags.get("choir_handshake", false))
				GameState.ending_achieved = "SOVEREIGN SILENCE" if sub_idx == 0 else ("HARMONIC WAWASAN (TRUE ENDING)" if is_true else "HARMONIC WAWASAN")
				GameState.evaluate_ribbons()
				AudioMgr.play_ui("sfx_bnet_unlock")
				AudioMgr.play_bgm("bgm_victory")
				mode = Mode.ENDING_VIEW
				_refresh()

		Mode.ENDING_VIEW:
			if event.is_action_pressed("btn_a"):
				GameState.reset_new_campaign(true)
				AudioMgr.play_ui("sfx_ui_confirm")
				mode = Mode.MAIN
				_flash_msg = "NEW GAME+ #%d STARTED!" % GameState.ng_plus_count
				_refresh()
			elif event.is_action_pressed("btn_b"):
				SceneRouter.goto("title")


func _update_mech_dossier_preview(entry: Dictionary) -> void:
	if _mech_turntable != null and String(SaveMgr.settings.get("graphics_mode", "3D_PS1")) == "3D_PS1":
		var lk := String(entry.get("legs", "legs_biped"))
		_mech_turntable.set_mech_config({
			"palette_key": String(entry.get("pal", "hadi")),
			"body_key": String(entry.get("body", "body_keris")),
			"legs_key": lk,
			"leg_class": "HOVER" if lk == "legs_hover" else ("HEAVY" if lk == "legs_heavy" else "BIPED"),
			"backpack_key": String(entry.get("bp", "backpack_std")),
			"r_arm_key": String(entry.get("r_arm", "arm_rifle")),
			"l_arm_key": String(entry.get("l_arm", "arm_keris")),
		})
	if _mech_mat == null or _mech_layers.is_empty():
		return
	FactionPalette.apply_to_material(_mech_mat, String(entry.get("pal", "hadi")))
	var keys := {
		"bp": String(entry.get("bp", "backpack_std")),
		"legs": String(entry.get("legs", "legs_biped")),
		"body": String(entry.get("body", "body_keris")),
		"r_arm": String(entry.get("r_arm", "arm_rifle")),
		"l_arm": String(entry.get("l_arm", "arm_melee")),
	}
	for k in keys.keys():
		var sp: Sprite2D = _mech_layers[k]
		var path := "res://assets/sprites/%s_96.png" % keys[k]
		if ResourceLoader.exists(path):
			sp.texture = load(path)
			sp.visible = true
		else:
			sp.visible = false
	(_mech_layers["l_arm"] as Sprite2D).flip_h = true
	(_mech_layers["l_arm"] as Sprite2D).position = Vector2(-10, 0)
	(_mech_layers["r_arm"] as Sprite2D).position = Vector2(10, 0)
	(_mech_layers["bp"] as Sprite2D).position = Vector2(-8, -4)


func play_jukebox_track(track_id: String) -> void:
	playing_jukebox_track = track_id
	AudioMgr.play_bgm(track_id)
	AudioMgr.play_ui("sfx_ui_confirm")
