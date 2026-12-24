class_name CampaignHub
extends Control
## Unified v7.1 Front Mission 3 Mobile Hangar Command Hub (640x480 D-Pad-Native):
## - FM3 Brushed-Silver Tables with teal selection bar, left scrollbar & Money footer across ALL modes
## - Interactive 4-District Brunei Darussalam Tactical Map ([X] from Command Deck: browse & launch ops by district!)
## - Dual-Route Split, Finale Ending Choice, Endgame Arena, Mech Dossier (3D Turntable), BGM Jukebox & 10-Slot Save.

enum Mode { MAIN, WORLD_MAP, SIDE_OPS, REPLAY, ARENA, RIBBONS, ARCHIVE, BANTER, OPTIONS, SAVE_SLOTS, ROUTE_SPLIT, FINALE_CHOICE, ENDING_VIEW }

var mode: Mode = Mode.MAIN
var menu_idx: int = 0
var sub_idx: int = 0
var district_idx: int = 2         # 0=BELAIT, 1=TUTONG, 2=BRUNEI_MUARA, 3=TEMBURONG
var archive_tab: int = 0          # 0 = Mech Encyclopedia (11 chassis), 1 = BGM Jukebox (14 tracks)
var playing_jukebox_track: String = ""

const DISTRICTS: Array[String] = ["BELAIT", "TUTONG", "BRUNEI_MUARA", "TEMBURONG"]
const DISTRICT_LABELS: Dictionary = {
	"BELAIT": "Belait Energy Corridor",
	"TUTONG": "Tutong Lake & Sandspit",
	"BRUNEI_MUARA": "Brunei-Muara Capital",
	"TEMBURONG": "Temburong Emerald Canopy",
}

var _top_lbl: Label
var _list_canvas: Control
var _right_canvas: Control
var _left_lbl: Label              # Hidden mirrored text buffer for automated test assertions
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

# Cached table state drawn by _list_canvas
var _tbl_title: String = "Command Deck"
var _tbl_lhdr: String = "Operation / Module"
var _tbl_rhdr: String = "Status"
var _tbl_ltag: String = ""
var _tbl_rtag: String = ""
var _tbl_rows: Array[Dictionary] = []
var _tbl_sel: int = 0
var _tbl_max: int = 12
var _tbl_fl: String = "Money"
var _tbl_fr: String = ""
var _right_hdr_title: String = "Tactical Briefing"
var _right_meta: String = ""

const MAIN_ITEMS: Array[Dictionary] = [
	{"id": "NEXT", "label": "Deploy Next Operation"},
	{"id": "SIDE", "label": "Optional Side Operations"},
	{"id": "REPLAY", "label": "Replay Cleared Missions"},
	{"id": "ARENA", "label": "Endgame Arena (Survival/Boss)"},
	{"id": "HANGAR", "label": "Mobile Hangar (Equip / Shop)"},
	{"id": "BNET", "label": "B-NET 2035 Terminal"},
	{"id": "RIBBONS", "label": "Service Ribbons (Medals)"},
	{"id": "ARCHIVE", "label": "Mech Dossier & BGM Jukebox"},
	{"id": "BANTER", "label": "Teh Tarik Lounge (Squad)"},
	{"id": "OPTIONS", "label": "System Options & Pad"},
	{"id": "SAVE", "label": "Save Campaign (10 Slots)"},
	{"id": "TITLE", "label": "Return to Title Screen"},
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
	bg.color = Color("#09101C")
	bg.size = Vector2(640, 480)
	add_child(bg)

	# 1. Top FM3 Brushed-Silver Status Bar
	var top_bar := UiTheme.make_fm3_silver_bar(Vector2(8, 6), Vector2(624, 24), 0.94)
	add_child(top_bar)
	_top_lbl = _lbl(Vector2(18, 10), Vector2(604, 18), Color("#FEF08A"), 11)
	_top_lbl.add_theme_color_override("font_outline_color", Color("#000000"))
	_top_lbl.add_theme_constant_override("outline_size", 2)
	add_child(_top_lbl)

	# 2. Left Unified FM3 Table Panel (292x414)
	_list_canvas = Control.new()
	_list_canvas.position = Vector2(8, 36)
	_list_canvas.size = Vector2(292, 414)
	_list_canvas.draw.connect(_draw_left_table)
	add_child(_list_canvas)

	_left_lbl = Label.new()
	_left_lbl.visible = false
	add_child(_left_lbl)

	# 3. Right Unified FM3 Tactical Briefing & Interactive Brunei Map Panel (326x414)
	_right_canvas = Control.new()
	_right_canvas.position = Vector2(306, 36)
	_right_canvas.size = Vector2(326, 414)
	_right_canvas.draw.connect(_draw_right_panel)
	add_child(_right_canvas)

	_portrait = TextureRect.new()
	_portrait.position = Vector2(316, 68)
	_portrait.size = Vector2(84, 98)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.texture = load("res://assets/portraits/portrait_hadi.png")
	add_child(_portrait)

	_mech_turntable = MechTurntable3D.new()
	_mech_turntable.position = Vector2(316, 68)
	_mech_turntable.size = Vector2(84, 98)
	_mech_turntable.visible = false
	add_child(_mech_turntable)

	_mech_preview = Node2D.new()
	_mech_preview.position = Vector2(358, 116)
	_mech_preview.visible = false
	add_child(_mech_preview)
	_mech_mat = ShaderMaterial.new()
	_mech_mat.shader = load("res://shaders/mech_palette_swap.gdshader")
	for layer_name in ["bp", "legs", "l_arm", "body", "r_arm"]:
		var sp := Sprite2D.new()
		sp.material = _mech_mat
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_mech_preview.add_child(sp)
		_mech_layers[layer_name] = sp

	# Crisp Interactive 4-District Brunei Darussalam Geographic Tactical Map (214x98)
	_brunei_map = Control.new()
	_brunei_map.position = Vector2(408, 68)
	_brunei_map.size = Vector2(214, 98)
	_brunei_map.draw.connect(_draw_brunei_map)
	add_child(_brunei_map)

	_right_lbl = _lbl(Vector2(318, 200), Vector2(302, 240), Color("#F1F5F9"), 11)
	_right_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	_right_lbl.add_theme_constant_override("line_spacing", 2)
	add_child(_right_lbl)

	# 4. Bottom Console Button Glyph Bar
	_prompt_lbl = PromptBar.new()
	_prompt_lbl.position = Vector2(0, 456)
	_prompt_lbl.size = Vector2(640, 24)
	add_child(_prompt_lbl)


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


func _draw_left_table() -> void:
	UiTheme.draw_fm3_table(
		_list_canvas, Rect2(Vector2.ZERO, _list_canvas.size),
		_tbl_title, _tbl_lhdr, _tbl_rhdr,
		_tbl_rows, _tbl_sel, _tbl_max,
		_tbl_fl, _tbl_fr, _tbl_ltag, _tbl_rtag
	)


func _draw_right_panel() -> void:
	var c := _right_canvas
	var sz := c.size
	UiTheme.draw_fm3_frame(c, Rect2(Vector2.ZERO, sz), Color("#0B1322"))
	# Brushed-silver right header bar
	UiTheme.draw_fm3_header(c, Rect2(2, 2, sz.x - 4, 24))
	UiTheme.draw_shadow_text(c, Vector2(10, 18), _right_hdr_title, 11, Color("#FFF0B3"))

	# Portrait frame + Map frame
	c.draw_rect(Rect2(9, 31, 86, 100), Color("#64748B"), false, 1.5)
	c.draw_rect(Rect2(101, 31, 216, 100), Color("#4CE0D2") if mode == Mode.WORLD_MAP else Color("#64748B"), false, 1.5)

	# Structured brushed-silver metadata divider bar between portrait/map & briefing text
	c.draw_rect(Rect2(2, 136, sz.x - 4, 22), Color("#1E2C3E"))
	c.draw_line(Vector2(2, 136), Vector2(sz.x - 2, 136), Color("#64748B"), 1.0)
	c.draw_line(Vector2(2, 158), Vector2(sz.x - 2, 158), Color("#475569"), 1.0)
	UiTheme.draw_shadow_text(c, Vector2(10, 151), _right_meta, 10, Color("#6FFFE9"))

	# Optional flash confirmation banner at bottom of right card
	if not _flash_msg.is_empty():
		c.draw_rect(Rect2(6, sz.y - 26, sz.x - 12, 20), Color("#143642"))
		c.draw_rect(Rect2(6, sz.y - 26, sz.x - 12, 20), Color("#4CE0D2"), false, 1.0)
		UiTheme.draw_shadow_text(c, Vector2(12, sz.y - 12), _flash_msg, 10, Color("#FDE047"))


func _draw_brunei_map() -> void:
	var m := _brunei_map
	m.draw_rect(Rect2(0, 0, 214, 98), Color("#071526"))
	for gx in range(26, 214, 26):
		m.draw_line(Vector2(gx, 1), Vector2(gx, 97), Color(0.20, 0.45, 0.58, 0.18), 1.0)
	for gy in range(24, 98, 24):
		m.draw_line(Vector2(1, gy), Vector2(213, gy), Color(0.20, 0.45, 0.58, 0.18), 1.0)

	var borneo := PackedVector2Array([
		Vector2(0, 62), Vector2(35, 46), Vector2(81, 37), Vector2(111, 21),
		Vector2(129, 14), Vector2(150, 9), Vector2(142, 20), Vector2(134, 28),
		Vector2(136, 36), Vector2(146, 30), Vector2(150, 22), Vector2(170, 22),
		Vector2(186, 17), Vector2(214, 12), Vector2(214, 98), Vector2(0, 98),
	])
	m.draw_colored_polygon(borneo, Color("#0E1D30"))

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
		var fill: Color = base_cols[dk].lightened(0.32) if active else base_cols[dk]
		var edge := Color("#FFD166") if active else Color("#4CE0D2")
		m.draw_colored_polygon(polys[dk], fill)
		var loop := PackedVector2Array(polys[dk])
		loop.append(polys[dk][0])
		m.draw_polyline(loop, edge, 1.8 if active else 1.0)

	var pmb := PackedVector2Array([Vector2(148, 15), Vector2(154, 14), Vector2(155, 17), Vector2(149, 18)])
	m.draw_colored_polygon(pmb, base_cols["BRUNEI_MUARA"].lightened(0.18))
	m.draw_polyline(PackedVector2Array([Vector2(141, 20), Vector2(146, 22), Vector2(151, 22)]), Color("#6FFFE9"), 2.0)

	for dk in pins.keys():
		var pt: Vector2 = pins[dk]
		if dk == _map_district:
			var r := 5.5 + sin(_map_pulse) * 2.2
			m.draw_arc(pt, r, 0.0, TAU, 16, Color("#FFD166"), 1.6)
			if mode == Mode.WORLD_MAP:
				m.draw_arc(pt, r + 4.0, 0.0, TAU, 16, Color(0.44, 1.0, 0.92, 0.55), 1.0)
			m.draw_rect(Rect2(pt - Vector2(2, 2), Vector2(4, 4)), Color("#FFF0B3"))
		else:
			m.draw_rect(Rect2(pt - Vector2(2, 2), Vector2(4, 4)), Color("#4CE0D2"))

	# Interactive World Map district tag & "[X] Map" badge
	var tag := String(DISTRICT_LABELS.get(_map_district, _map_district)) if mode == Mode.WORLD_MAP else "[X] Brunei Map"
	UiTheme.draw_shadow_text(m, Vector2(6, 92), tag, 9, Color("#FDE047") if mode == Mode.WORLD_MAP else Color("#94A3B8"))


func get_district_operations(district_id: String) -> Array[Dictionary]:
	# Collects all deployable operations located in the given Brunei district (Main, Side, Arena, Replay, VR Sim)
	var out: Array[Dictionary] = []
	var seen: Dictionary = {}
	var nxt_id := GameState.current_mission_id
	if nxt_id != "ROUTE_SPLIT" and nxt_id != "FINALE_CHOICE":
		var nm := CampaignDatabase.get_mission(nxt_id)
		if String(nm["district"]) == district_id:
			out.append({"id": nxt_id, "tag": "MAIN", "is_side": false, "m": nm})
			seen[nxt_id] = true
	for sid in GameState.unlocked_side_ops:
		if seen.has(sid): continue
		var sm := CampaignDatabase.get_mission(sid)
		if String(sm["district"]) == district_id:
			out.append({"id": sid, "tag": "SIDE", "is_side": true, "m": sm})
			seen[sid] = true
	for aid in ["ARENA_SURVIVAL", "BOSS_RUSH"]:
		var am := CampaignDatabase.get_mission(aid)
		if String(am["district"]) == district_id:
			out.append({"id": aid, "tag": "ARENA", "is_side": true, "m": am})
			seen[aid] = true
	for cid in GameState.completed_missions:
		if seen.has(cid): continue
		var cm := CampaignDatabase.get_mission(cid)
		if String(cm["district"]) == district_id:
			out.append({"id": cid, "tag": "RPLY", "is_side": true, "m": cm})
			seen[cid] = true
	for sim_i in range(1, 13):
		var v_id := "SIM%d" % sim_i
		if seen.has(v_id): continue
		var vm := CampaignDatabase.get_mission(v_id)
		if String(vm["district"]) == district_id:
			out.append({"id": v_id, "tag": "VR", "is_side": true, "m": vm})
			seen[v_id] = true
	return out


func _refresh() -> void:
	var rt_name := "ACT I: SHARED" if GameState.route == "SHARED" else ("ROUTE A: PERISAI DAULAT" if GameState.route == "ROUTE_A" else "ROUTE B: GEMA RIMBA")
	var pct := mini(100, int(round(float(GameState.completed_missions.size()) * 100.0 / 23.0)))
	_top_lbl.text = "HANGAR HUB  |  %s  |  %d%%  |  %d BND-C  |  SLV: %d" % [rt_name, pct, GameState.credits, GameState.total_salvaged]

	var show_mech := (mode == Mode.ARCHIVE and archive_tab == 0)
	var use_3d := (String(SaveMgr.settings.get("graphics_mode", "3D_PS1")) == "3D_PS1")
	if _mech_turntable != null:
		_mech_turntable.visible = show_mech and use_3d
	if _mech_preview != null:
		_mech_preview.visible = show_mech and not use_3d
	if _portrait != null:
		_portrait.visible = not show_mech

	_tbl_rows.clear()
	_tbl_ltag = ""
	_tbl_rtag = ""
	_tbl_fl = "Money"
	_tbl_fr = "%d BND-C" % GameState.credits
	_tbl_max = 12
	_right_hdr_title = "Tactical Briefing"

	match mode:
		Mode.MAIN:
			_tbl_title = "Command Deck"
			_tbl_lhdr = "Module"
			_tbl_rhdr = "Info"
			_tbl_sel = menu_idx
			var nxt := CampaignDatabase.get_mission(GameState.current_mission_id)
			var badges := [
				String(nxt["id"]), "%d OPS" % GameState.unlocked_side_ops.size(),
				"%d CLR" % GameState.completed_missions.size(), "W%d/10" % GameState.arena_best_wave,
				"SHOP", "%d/7" % GameState.bnet_unlocked_vaults.size(),
				"%d/%d" % [GameState.unlocked_ribbons.size(), GameState.get_ribbon_catalog().size()],
				"11+14", "5 TALK", String(SaveMgr.settings.get("difficulty", "STANDARD")).substr(0, 3),
				"10 SL", "EXIT"
			]
			for i in range(MAIN_ITEMS.size()):
				_tbl_rows.append({"left": String(MAIN_ITEMS[i]["label"]), "right": badges[i], "rcol": Color("#6FFFE9") if i == 0 else Color("#CBD5E1")})
			_map_district = String(nxt["district"])
			_portrait.texture = load("res://assets/portraits/portrait_hadi.png")
			_right_meta = "%s  |  %s  |  %d BND-C" % [String(nxt["district"]), String(nxt["weather"]), int(nxt["reward"])]
			var pilots_txt := ", ".join(GameState.unlocked_pilots).to_upper()
			_right_lbl.text = "NEXT MAIN OPERATION:\n%s\n\nACTIVE SQUAD:\n%s\n\nCAMPAIGN PROGRESS:\nCleared: %d   S-Ranks: %d   Relics: %d/4\nVaults: %d/7   Ribbons: %d/%d   Diff: %s\n\nPress [X] to open the Interactive 4-District Brunei Tactical Map!" % [
				String(nxt["title"]), pilots_txt, GameState.completed_missions.size(),
				GameState.count_s_ranks(), GameState.count_unlocked_relics(),
				GameState.bnet_unlocked_vaults.size(), GameState.unlocked_ribbons.size(),
				GameState.get_ribbon_catalog().size(), String(SaveMgr.settings.get("difficulty", "STANDARD"))
			]
			_prompt_lbl.text = "[Up/Down] Select  [A] Open  [X] Brunei Map  [B] Clear Notice"

		Mode.WORLD_MAP:
			var dist := DISTRICTS[district_idx % DISTRICTS.size()]
			_map_district = dist
			var ops := get_district_operations(dist)
			sub_idx = clampi(sub_idx, 0, maxi(0, ops.size() - 1))
			_tbl_title = dist.replace("_", "-")
			_tbl_lhdr = "District Operations"
			_tbl_rhdr = "Type"
			_tbl_ltag = "[L1]"
			_tbl_rtag = "[R1]"
			_tbl_sel = sub_idx
			_tbl_fl = "District"
			_tbl_fr = "%d / 4" % (district_idx + 1)
			for op in ops:
				var om: Dictionary = op["m"]
				var tag := String(op["tag"])
				var tcol := Color("#FDE047") if tag == "MAIN" else (Color("#4ADE80") if tag == "ARENA" else Color("#6FFFE9"))
				_tbl_rows.append({"left": String(om["title"]).replace(" (VR)", ""), "right": tag, "rcol": tcol})
			_right_hdr_title = "Brunei Darussalam Map"
			_portrait.texture = load("res://assets/portraits/portrait_hadi.png")
			if not ops.is_empty():
				var sel_m: Dictionary = ops[sub_idx]["m"]
				_right_meta = "%s  |  %s  |  %d BND-C" % [String(DISTRICT_LABELS[dist]), String(sel_m["weather"]), int(sel_m["reward"])]
				_right_lbl.text = "%s\n\n%s\n\nUse [Left/Right] or [L1/R1] to move between Belait, Tutong, Brunei-Muara, and Temburong on the map!" % [
					String(sel_m["title"]), String(sel_m["intro"][0]["t"])
				]
			else:
				_right_meta = String(DISTRICT_LABELS[dist])
				_right_lbl.text = "No active operations in this sector."
			_prompt_lbl.text = "[Left/Right] District  [Up/Down] Mission  [A] Deploy  [B] Back"

		Mode.SIDE_OPS:
			_tbl_title = "Side Operations"
			_tbl_lhdr = "Operation"
			_tbl_rhdr = "Rank"
			sub_idx = clampi(sub_idx, 0, maxi(0, GameState.unlocked_side_ops.size() - 1))
			_tbl_sel = sub_idx
			for sid in GameState.unlocked_side_ops:
				var m := CampaignDatabase.get_mission(sid)
				var rk := String(GameState.mission_ranks.get(sid, ""))
				var badge := rk if not rk.is_empty() else ("CLR" if sid in GameState.completed_missions else "NEW")
				_tbl_rows.append({"left": String(m["title"]).replace("Side Op ", ""), "right": badge, "rcol": Color("#FDE047") if badge == "S" else Color("#6FFFE9")})
			var cur_m := CampaignDatabase.get_mission(GameState.unlocked_side_ops[sub_idx])
			_map_district = String(cur_m["district"])
			_right_meta = "%s  |  %s  |  %d BND-C" % [String(cur_m["district"]), String(cur_m["weather"]), int(cur_m["reward"])]
			_right_lbl.text = "%s\n\n%s" % [String(cur_m["title"]), String(cur_m["intro"][0]["t"])]
			_prompt_lbl.text = "[Up/Down] Choose Side Op  [A] Deploy  [B] Back"

		Mode.REPLAY:
			var cleared := GameState.completed_missions
			_tbl_title = "Mission Replay"
			_tbl_lhdr = "Cleared Op"
			_tbl_rhdr = "Rank"
			if cleared.is_empty():
				_tbl_rows.append({"left": "(Clear M1 to unlock Replay)", "right": ""})
				_tbl_sel = 0
				_right_meta = "MISSION ARCHIVE"
				_right_lbl.text = "Replay any cleared mission to earn S-Ranks, raise Weapon Proficiency (E -> S), and Field Capture enemy chassis without advancing the story!"
				_prompt_lbl.text = "[B] Return to Command Deck"
			else:
				sub_idx = clampi(sub_idx, 0, cleared.size() - 1)
				_tbl_sel = sub_idx
				for mid in cleared:
					var rm := CampaignDatabase.get_mission(mid)
					var rk := String(GameState.mission_ranks.get(mid, "CLR"))
					_tbl_rows.append({"left": String(rm["title"]), "right": rk, "rcol": Color("#FDE047") if rk == "S" else Color("#6FFFE9")})
				var cur_r := CampaignDatabase.get_mission(cleared[sub_idx])
				_map_district = String(cur_r["district"])
				_right_meta = "%s  |  %s  |  %d BND-C" % [String(cur_r["district"]), String(cur_r["weather"]), int(cur_r["reward"])]
				_right_lbl.text = "REPLAY: %s\n\nPractice S-Rank clears, train Weapon Proficiency, or Field Capture salvaged enemy chassis & weapons!" % String(cur_r["title"])
				_prompt_lbl.text = "[Up/Down] Choose Mission  [A] Replay Op  [B] Back"

		Mode.ARENA:
			sub_idx = clampi(sub_idx, 0, 1)
			_tbl_title = "Endgame Arena"
			_tbl_lhdr = "Crucible / Relic"
			_tbl_rhdr = "Record"
			_tbl_sel = sub_idx
			_tbl_fl = "Relics"
			_tbl_fr = "%d / 4" % GameState.count_unlocked_relics()
			_tbl_rows.append({"left": "OPERASI BENTENG (10W)", "right": "W%d/10" % GameState.arena_best_wave, "rcol": Color("#FDE047")})
			_tbl_rows.append({"left": "CABARAN JAGUH (4 BOSS)", "right": "CLEAR" if GameState.boss_rush_cleared else "OPEN", "rcol": Color("#4ADE80") if GameState.boss_rush_cleared else Color("#6FFFE9")})
			var wpns := CampaignDatabase.get_weapons()
			for rid in CampaignDatabase.get_relic_weapon_ids():
				var got := rid in GameState.weapon_inventory
				var wn := (wpns[rid] as WeaponData).display_name
				_tbl_rows.append({"left": wn, "right": "FORGED" if got else "LOCKED", "col": Color("#94A3B8"), "rcol": Color("#4ADE80") if got else Color("#64748B")})
			if sub_idx == 0:
				_map_district = "BRUNEI_MUARA"
				_portrait.texture = load("res://assets/portraits/portrait_hadi.png")
				_right_meta = "KAMPONG AYER  |  10 WAVES  |  2500 BND-C"
				_right_lbl.text = "OPERASI BENTENG - 10-WAVE SURVIVAL\n\nHold Cyber-Kampong Ayer against 10 escalating waves of Hantu, Meridian Aces & Suara Pertama!\n\n- +35% Squad Repair & AP Refresh after each wave\n- Clear W3 / W5 / W7 / W10 to forge 4 Legendary Relic Weapons!\n- Partial +200 BND-C/wave payout even on defeat."
			else:
				_map_district = "BELAIT"
				_portrait.texture = load("res://assets/portraits/portrait_rashid.png")
				_right_meta = "CHAMPION-IX  |  4 ACE BOSSES  |  3000 BND-C"
				_right_lbl.text = "CABARAN JAGUH - 4-STAGE BOSS RUSH\n\nFour back-to-back Ace Boss duels on Belait's Champion-IX Offshore Rig:\n1. Vespera Vance   2. Pemandu Conductor\n3. Col. Rashid     4. Suara Pertama Apex\n\n- +35% Squad Repair between stages\n- Unlocks Legendary Relic Weapons & 3000 BND-C!"
			_prompt_lbl.text = "[Up/Down] Select Gauntlet  [A] Launch Crucible  [B] Back"

		Mode.RIBBONS:
			GameState.evaluate_ribbons()
			var ribs := GameState.get_ribbon_catalog()
			sub_idx = clampi(sub_idx, 0, ribs.size() - 1)
			_tbl_title = "Service Ribbons"
			_tbl_lhdr = "Medal"
			_tbl_rhdr = "Status"
			_tbl_sel = sub_idx
			_tbl_fl = "Earned"
			_tbl_fr = "%d / %d" % [GameState.unlocked_ribbons.size(), ribs.size()]
			for r in ribs:
				var got := String(r["id"]) in GameState.unlocked_ribbons
				_tbl_rows.append({"left": String(r["name"]), "right": "EARNED" if got else "LOCKED", "rcol": Color("#FDE047") if got else Color("#64748B")})
			var sel_r: Dictionary = ribs[sub_idx]
			var earned := String(sel_r["id"]) in GameState.unlocked_ribbons
			_portrait.texture = load("res://assets/portraits/portrait_rashid.png")
			_right_meta = "STATUS: %s" % ("EARNED" if earned else "LOCKED")
			_right_lbl.text = "SERVICE RIBBON:\n%s\n\nREQUIREMENT:\n%s\n\nEarned ribbons carry over across New Game+ runs!" % [String(sel_r["name"]), String(sel_r["desc"])]
			_prompt_lbl.text = "[Up/Down] Inspect Ribbon  [B] Back to Hub"

		Mode.ARCHIVE:
			_tbl_ltag = "[L1]"
			_tbl_rtag = "[R1]"
			if archive_tab == 0:
				var mechs := CampaignDatabase.get_mech_encyclopedia()
				sub_idx = clampi(sub_idx, 0, mechs.size() - 1)
				_tbl_title = "Mech Dossier"
				_tbl_lhdr = "Chassis"
				_tbl_rhdr = "Class"
				_tbl_sel = sub_idx
				for m_e in mechs:
					var lg := String(m_e["legs"]).replace("legs_", "").to_upper()
					_tbl_rows.append({"left": String(m_e["name"]), "right": lg, "rcol": Color("#6FFFE9")})
				var m_entry: Dictionary = mechs[sub_idx]
				_update_mech_dossier_preview(m_entry)
				_right_hdr_title = "3D Chassis Dossier"
				_right_meta = "%s  |  %s" % [String(m_entry["faction"]), String(m_entry["pilot"])]
				_right_lbl.text = "%s\nROLE: %s\n\n%s" % [String(m_entry["name"]), String(m_entry["role"]), String(m_entry["lore"])]
				_prompt_lbl.text = "[Up/Down] Chassis  [L1/R1] BGM Jukebox  [B] Back"
			else:
				var tracks := CampaignDatabase.get_bgm_jukebox()
				sub_idx = clampi(sub_idx, 0, tracks.size() - 1)
				_tbl_title = "BGM Jukebox"
				_tbl_lhdr = "OST Track"
				_tbl_rhdr = "Play"
				_tbl_sel = sub_idx
				for tr in tracks:
					var is_p := String(tr["track"]) == playing_jukebox_track
					_tbl_rows.append({"left": String(tr["title"]), "right": "LIVE" if is_p else "", "rcol": Color("#4ADE80")})
				var sel_t: Dictionary = tracks[sub_idx]
				_portrait.texture = load("res://assets/portraits/portrait_meiling.png")
				_right_hdr_title = "14-Track Sound Test"
				_right_meta = "ZONE: %s" % String(sel_t["zone"])
				var now_str := playing_jukebox_track if not playing_jukebox_track.is_empty() else "bgm_hub_bnet"
				_right_lbl.text = "%s\nNOW PLAYING: %s\n\n%s\n\nPress [A] to play this track live!" % [String(sel_t["title"]), now_str, String(sel_t["desc"])]
				_prompt_lbl.text = "[Up/Down] Track  [A] Play BGM  [L1/R1] Mech Dossier  [B] Back"

		Mode.BANTER:
			_tbl_title = "Teh Tarik Lounge"
			_tbl_lhdr = "Conversation"
			_tbl_rhdr = "Squad"
			sub_idx = clampi(sub_idx, 0, BANTER_TOPICS.size() - 1)
			_tbl_sel = sub_idx
			for bt_i in BANTER_TOPICS:
				_tbl_rows.append({"left": String(bt_i["title"]), "right": "TALK", "rcol": Color("#FDE047")})
			var bt: Dictionary = BANTER_TOPICS[sub_idx]
			_portrait.texture = load("res://assets/portraits/%s.png" % String(bt["p"]))
			_right_meta = String(bt["who"])
			_right_lbl.text = String(bt["body"])
			_prompt_lbl.text = "[Up/Down] Choose Conversation  [B] Back to Hub"

		Mode.OPTIONS:
			var gm := String(SaveMgr.settings.get("graphics_mode", "3D_PS1"))
			var cm := String(SaveMgr.settings.get("cutaway_mode", "FULL"))
			var bv := int(round(float(SaveMgr.settings.get("bgm_volume", 1.0)) * 100))
			var sv := int(round(float(SaveMgr.settings.get("sfx_volume", 1.0)) * 100))
			var ab := "EAST=OK" if bool(SaveMgr.settings.get("swap_ab", false)) else "SOUTH=OK"
			var df := String(SaveMgr.settings.get("difficulty", "STANDARD"))
			var es := String(SaveMgr.settings.get("enemy_speed", "NORMAL"))
			_tbl_title = "System Options"
			_tbl_lhdr = "Setting"
			_tbl_rhdr = "Value"
			_tbl_sel = sub_idx
			var bc := String(SaveMgr.settings.get("battle_cam", "DYNAMIC"))
			var cz := String(SaveMgr.settings.get("cam_zoom", "NORMAL"))
			var opt_pairs := [
				["Graphics Engine", gm], ["Battle Cutaways", cm], ["Battle Camera", bc], ["Camera Zoom", cz],
				["BGM Volume", "%d%%" % bv], ["SFX Volume", "%d%%" % sv], ["Face Buttons", ab],
				["Difficulty", df], ["Enemy Speed", es]
			]
			for i in range(opt_pairs.size()):
				var val_s: String = opt_pairs[i][1]
				_tbl_rows.append({"left": opt_pairs[i][0], "right": "< %s >" % val_s if i == sub_idx else val_s, "rcol": Color("#6FFFE9") if i == sub_idx else Color("#FDE047")})
			_portrait.texture = load("res://assets/portraits/portrait_hadi.png")
			_right_meta = "SAVED IN user://saves/settings.json"
			_right_lbl.text = "H700 HANDHELD PREFERENCES\n\n- BATTLE CAM: DYNAMIC (6 random combat angles; press [X] live in battle!) or CLASSIC.\n- CAMERA ZOOM: CLOSE / NORMAL / WIDE (or hold [L2]/[R2] in combat cutaways).\n- GRAPHICS: 3D_PS1 or 2D_PIXEL.\n- FACE BUTTONS: South=OK or East=OK."
			_prompt_lbl.text = "[Up/Down] Setting  [Left/Right/A] Change  [B] Save & Back"

		Mode.SAVE_SLOTS:
			_tbl_title = "Save Campaign"
			_tbl_lhdr = "Slot"
			_tbl_rhdr = "Data"
			_tbl_sel = sub_idx
			for s in range(1, SaveMgr.MAX_SLOTS + 1):
				var summ := SaveMgr.get_slot_summary(s)
				var parts := summ.split(" - ")
				_tbl_rows.append({"left": parts[0], "right": parts[1] if parts.size() > 1 else summ, "rcol": Color("#6FFFE9") if not summ.contains("EMPTY") else Color("#64748B")})
			_right_meta = "10 PORTABLE JSON SLOTS (<32 KB)"
			_right_lbl.text = "H700 PORTABLE SAVE SYSTEM\n\nEach slot stores complete Route A/B state, squad loadouts, salvaged hulls, coatings, relics, Arena best wave, credits, and B-NET vault codes."
			_prompt_lbl.text = "[Up/Down] Select Slot  [A] Save Here  [B] Back"

		Mode.ROUTE_SPLIT:
			_tbl_title = "Act I Decision"
			_tbl_lhdr = "Choose Route"
			_tbl_rhdr = "Theater"
			_tbl_sel = sub_idx
			_tbl_rows.append({"left": "ROUTE A: PERISAI DAULAT", "right": "BELAIT", "rcol": Color("#FDE047")})
			_tbl_rows.append({"left": "ROUTE B: GEMA RIMBA", "right": "TEMBURONG", "rcol": Color("#4ADE80")})
			_portrait.texture = load("res://assets/portraits/portrait_rashid.png")
			_map_district = "BELAIT" if sub_idx == 0 else "TEMBURONG"
			_right_meta = "CRITICAL BRANCHING ROUTE SPLIT"
			if sub_idx == 0:
				_right_lbl.text = "ROUTE A - PERISAI DAULAT (SOVEREIGN SHIELD)\n\nJoin Col. Rashid & recruit Capt. Iskandar (Harimau-5).\n\nConfront Meridian Dynamics (Vespera Vance) across Tutong Solar Terraces, Seria Energy Corridor, and Champion-IX Offshore Rig!"
			else:
				_right_lbl.text = "ROUTE B - GEMA RIMBA (CANOPY ECHO)\n\nEscort Dr. Mei-Ling & recruit Ranger Awang Zaki (Rimba-6).\n\nInvestigate the Quiet Tide across Ulu Temburong Canopy Array, Tasek Merimbun Mist Basin, and Bio-Dome Sector 4!"
			_prompt_lbl.text = "[Up/Down] Compare Routes  [A] Commit Route Decision"

		Mode.FINALE_CHOICE:
			_tbl_title = "Dawn of 2035"
			_tbl_lhdr = "Final Destiny"
			_tbl_rhdr = "Path"
			_tbl_sel = sub_idx
			var has_key := bool(GameState.story_flags.get("choir_handshake", false))
			_tbl_rows.append({"left": "ENDING 1: SOVEREIGN SILENCE", "right": "SEAL", "rcol": Color("#FDE047")})
			_tbl_rows.append({"left": "ENDING 2: HARMONIC WAWASAN", "right": "TRUE!" if has_key else "ACCORD", "rcol": Color("#4ADE80")})
			_portrait.texture = load("res://assets/portraits/portrait_meiling.png")
			_map_district = "BRUNEI_MUARA"
			_right_meta = "FINAL CAMPAIGN CHOICE"
			if sub_idx == 0:
				_right_lbl.text = "SOVEREIGN SILENCE\n\nSever the subsea resonance tether permanently so neither Meridian Dynamics nor ancient intelligences can ever dictate Brunei's destiny."
			else:
				_right_lbl.text = "HARMONIC WAWASAN\n\nBroadcast Dr. Mei-Ling's peaceful harmonic handshake to calm the Sentinel Archive, placing the subsea clean-energy spine under Brunei's ecological stewardship."
			_prompt_lbl.text = "[Up/Down] Choose Destiny  [A] Confirm Ending"

		Mode.ENDING_VIEW:
			_tbl_title = "Campaign Clear!"
			_tbl_lhdr = "Record"
			_tbl_rhdr = "Result"
			_tbl_sel = 0
			_tbl_rows.append({"left": "Ending Achieved", "right": GameState.ending_achieved.substr(0, 12), "rcol": Color("#FDE047")})
			_tbl_rows.append({"left": "Operations Cleared", "right": "%d" % GameState.completed_missions.size(), "rcol": Color("#6FFFE9")})
			_tbl_rows.append({"left": "Intact Salvage", "right": "%d" % GameState.total_salvaged, "rcol": Color("#4ADE80")})
			_tbl_rows.append({"left": "B-NET Vaults", "right": "%d/7" % GameState.bnet_unlocked_vaults.size(), "rcol": Color("#6FFFE9")})
			_portrait.texture = load("res://assets/portraits/portrait_hadi.png")
			_right_meta = "NEW GAME+ READY!"
			_right_lbl.text = "THANK YOU FOR PLAYING MISI WAWASAN 2035!\n\nAs the golden sunrise illuminates Bandar Seri Begawan, Kampong Ayer, and the emerald canopy of Temburong, Squadron Enggang stands watch.\n\nPress [A] to begin NEW GAME+ (carry over credits, hulls, relics & B-NET unlocks to experience the Alternate Route!)"
			_prompt_lbl.text = "[A] Start New Game+ (Alternate Route)  [B] Title Screen"

	# Sync hidden text buffer for test compatibility
	var mirror: PackedStringArray = [_tbl_title]
	for r in _tbl_rows:
		mirror.append(String(r.get("left", "")) + " " + String(r.get("right", "")))
	_left_lbl.text = "\n".join(mirror)

	_list_canvas.queue_redraw()
	_right_canvas.queue_redraw()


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
			elif event.is_action_pressed("btn_x"):
				mode = Mode.WORLD_MAP
				sub_idx = 0
				var di := DISTRICTS.find(_map_district)
				district_idx = di if di >= 0 else 2
				AudioMgr.play_ui("sfx_ui_tab")
				_refresh()
			elif event.is_action_pressed("btn_b"):
				_flash_msg = ""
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
						mode = Mode.SIDE_OPS; sub_idx = 0; _refresh()
					"REPLAY":
						mode = Mode.REPLAY; sub_idx = 0; _refresh()
					"ARENA":
						mode = Mode.ARENA; sub_idx = 0; _refresh()
					"HANGAR":
						SceneRouter.goto("hangar")
					"BNET":
						SceneRouter.goto("bnet")
					"RIBBONS":
						mode = Mode.RIBBONS; sub_idx = 0; _refresh()
					"ARCHIVE":
						mode = Mode.ARCHIVE; archive_tab = 0; sub_idx = 0; _refresh()
					"BANTER":
						mode = Mode.BANTER; sub_idx = 0; _refresh()
					"OPTIONS":
						mode = Mode.OPTIONS; sub_idx = 0; _refresh()
					"SAVE":
						mode = Mode.SAVE_SLOTS; sub_idx = 0; _refresh()
					"TITLE":
						SceneRouter.goto("title")

		Mode.WORLD_MAP:
			var ops := get_district_operations(DISTRICTS[district_idx % DISTRICTS.size()])
			if event.is_action_pressed("move_left") or event.is_action_pressed("btn_l1"):
				district_idx = (district_idx - 1 + DISTRICTS.size()) % DISTRICTS.size()
				sub_idx = 0
				AudioMgr.play_ui("sfx_ui_tab")
				_refresh()
			elif event.is_action_pressed("move_right") or event.is_action_pressed("btn_r1"):
				district_idx = (district_idx + 1) % DISTRICTS.size()
				sub_idx = 0
				AudioMgr.play_ui("sfx_ui_tab")
				_refresh()
			elif event.is_action_pressed("move_up") and not ops.is_empty():
				sub_idx = (sub_idx - 1 + ops.size()) % ops.size()
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("move_down") and not ops.is_empty():
				sub_idx = (sub_idx + 1) % ops.size()
				AudioMgr.play_ui("sfx_ui_cursor")
				_refresh()
			elif event.is_action_pressed("btn_b") or event.is_action_pressed("btn_x"):
				mode = Mode.MAIN
				AudioMgr.play_ui("sfx_ui_cancel")
				_refresh()
			elif event.is_action_pressed("btn_a") and not ops.is_empty():
				var picked: Dictionary = ops[clampi(sub_idx, 0, ops.size() - 1)]
				GameState.active_mission_id = String(picked["id"])
				GameState.is_side_or_sim = bool(picked["is_side"])
				AudioMgr.play_ui("sfx_ui_confirm")
				SceneRouter.goto("battle")

		Mode.SIDE_OPS:
			if event.is_action_pressed("move_up"):
				sub_idx = (sub_idx - 1 + GameState.unlocked_side_ops.size()) % GameState.unlocked_side_ops.size()
				AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("move_down"):
				sub_idx = (sub_idx + 1) % GameState.unlocked_side_ops.size()
				AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("btn_b"):
				mode = Mode.MAIN; AudioMgr.play_ui("sfx_ui_cancel"); _refresh()
			elif event.is_action_pressed("btn_a"):
				GameState.active_mission_id = GameState.unlocked_side_ops[sub_idx]
				GameState.is_side_or_sim = true
				AudioMgr.play_ui("sfx_ui_confirm")
				SceneRouter.goto("battle")

		Mode.REPLAY:
			var cleared := GameState.completed_missions
			if event.is_action_pressed("btn_b"):
				mode = Mode.MAIN; AudioMgr.play_ui("sfx_ui_cancel"); _refresh()
			elif not cleared.is_empty():
				if event.is_action_pressed("move_up"):
					sub_idx = (sub_idx - 1 + cleared.size()) % cleared.size()
					AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
				elif event.is_action_pressed("move_down"):
					sub_idx = (sub_idx + 1) % cleared.size()
					AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
				elif event.is_action_pressed("btn_a"):
					GameState.active_mission_id = cleared[sub_idx]
					GameState.is_side_or_sim = true
					AudioMgr.play_ui("sfx_ui_confirm")
					SceneRouter.goto("battle")

		Mode.ARENA:
			if event.is_action_pressed("move_up") or event.is_action_pressed("move_down"):
				sub_idx = 1 - sub_idx; AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("btn_b"):
				mode = Mode.MAIN; AudioMgr.play_ui("sfx_ui_cancel"); _refresh()
			elif event.is_action_pressed("btn_a"):
				GameState.active_mission_id = "ARENA_SURVIVAL" if sub_idx == 0 else "BOSS_RUSH"
				GameState.is_side_or_sim = true
				AudioMgr.play_ui("sfx_ui_confirm")
				SceneRouter.goto("battle")

		Mode.RIBBONS:
			var ribs := GameState.get_ribbon_catalog()
			if event.is_action_pressed("move_up"):
				sub_idx = (sub_idx - 1 + ribs.size()) % ribs.size()
				AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("move_down"):
				sub_idx = (sub_idx + 1) % ribs.size()
				AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("btn_b"):
				mode = Mode.MAIN; AudioMgr.play_ui("sfx_ui_cancel"); _refresh()

		Mode.ARCHIVE:
			if event.is_action_pressed("btn_l1") or event.is_action_pressed("btn_r1") or event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
				archive_tab = 1 - archive_tab; sub_idx = 0; AudioMgr.play_ui("sfx_ui_tab"); _refresh()
			elif event.is_action_pressed("move_up"):
				var cnt := CampaignDatabase.get_mech_encyclopedia().size() if archive_tab == 0 else CampaignDatabase.get_bgm_jukebox().size()
				sub_idx = (sub_idx - 1 + cnt) % cnt; AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("move_down"):
				var cnt2 := CampaignDatabase.get_mech_encyclopedia().size() if archive_tab == 0 else CampaignDatabase.get_bgm_jukebox().size()
				sub_idx = (sub_idx + 1) % cnt2; AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("btn_a") and archive_tab == 1:
				var tracks := CampaignDatabase.get_bgm_jukebox()
				play_jukebox_track(String(tracks[clampi(sub_idx, 0, tracks.size() - 1)]["track"]))
				_refresh()
			elif event.is_action_pressed("btn_b"):
				if not playing_jukebox_track.is_empty():
					playing_jukebox_track = ""
					AudioMgr.play_bgm("bgm_hub_bnet")
				mode = Mode.MAIN; AudioMgr.play_ui("sfx_ui_cancel"); _refresh()

		Mode.BANTER:
			if event.is_action_pressed("move_up"):
				sub_idx = (sub_idx - 1 + BANTER_TOPICS.size()) % BANTER_TOPICS.size()
				AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("move_down"):
				sub_idx = (sub_idx + 1) % BANTER_TOPICS.size()
				AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("btn_b"):
				mode = Mode.MAIN; AudioMgr.play_ui("sfx_ui_cancel"); _refresh()

		Mode.OPTIONS:
			if event.is_action_pressed("move_up"):
				sub_idx = (sub_idx - 1 + 9) % 9; AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("move_down"):
				sub_idx = (sub_idx + 1) % 9; AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("move_left") or event.is_action_pressed("move_right") or event.is_action_pressed("btn_a"):
				var step := -1 if event.is_action_pressed("move_left") else 1
				if sub_idx == 0:
					var gmodes := ["3D_PS1", "2D_PIXEL"]
					var gi := gmodes.find(String(SaveMgr.settings.get("graphics_mode", "3D_PS1")))
					SaveMgr.settings["graphics_mode"] = gmodes[(maxi(0, gi) + step + 2) % 2]
				elif sub_idx == 1:
					var modes := ["FULL", "FAST", "SKIP"]
					var ci := modes.find(String(SaveMgr.settings["cutaway_mode"]))
					SaveMgr.settings["cutaway_mode"] = modes[(maxi(0, ci) + step + 3) % 3]
				elif sub_idx == 2:
					var cmodes := ["DYNAMIC", "CLASSIC"]
					var bmi := cmodes.find(String(SaveMgr.settings.get("battle_cam", "DYNAMIC")))
					SaveMgr.settings["battle_cam"] = cmodes[(maxi(0, bmi) + step + 2) % 2]
				elif sub_idx == 3:
					var zmodes := ["CLOSE", "NORMAL", "WIDE"]
					var zi := zmodes.find(String(SaveMgr.settings.get("cam_zoom", "NORMAL")))
					SaveMgr.settings["cam_zoom"] = zmodes[(maxi(0, zi) + step + 3) % 3]
				elif sub_idx == 4:
					var vols := [0.0, 0.3, 0.6, 1.0]
					var bi := vols.find(float(SaveMgr.settings["bgm_volume"]))
					SaveMgr.settings["bgm_volume"] = vols[((bi if bi >= 0 else 3) + step + 4) % 4]
					AudioMgr.apply_volume_settings()
				elif sub_idx == 5:
					var vols2 := [0.0, 0.3, 0.6, 1.0]
					var si := vols2.find(float(SaveMgr.settings["sfx_volume"]))
					SaveMgr.settings["sfx_volume"] = vols2[((si if si >= 0 else 3) + step + 4) % 4]
					AudioMgr.apply_volume_settings()
				elif sub_idx == 6:
					SaveMgr.settings["swap_ab"] = not bool(SaveMgr.settings.get("swap_ab", false))
					SaveMgr.apply_input_settings()
				elif sub_idx == 7:
					var diffs := ["STANDARD", "ACE", "VETERAN"]
					var di := diffs.find(String(SaveMgr.settings.get("difficulty", "STANDARD")))
					SaveMgr.settings["difficulty"] = diffs[(maxi(0, di) + step + 3) % 3]
				else:
					var spds := ["NORMAL", "FAST"]
					var ei := spds.find(String(SaveMgr.settings.get("enemy_speed", "NORMAL")))
					SaveMgr.settings["enemy_speed"] = spds[(maxi(0, ei) + step + 2) % 2]
				SaveMgr.save_settings(); AudioMgr.play_ui("sfx_ui_tab"); _refresh()
			elif event.is_action_pressed("btn_b"):
				SaveMgr.save_settings(); mode = Mode.MAIN; AudioMgr.play_ui("sfx_ui_cancel"); _refresh()

		Mode.SAVE_SLOTS:
			if event.is_action_pressed("move_up"):
				sub_idx = (sub_idx - 1 + SaveMgr.MAX_SLOTS) % SaveMgr.MAX_SLOTS
				AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("move_down"):
				sub_idx = (sub_idx + 1) % SaveMgr.MAX_SLOTS
				AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("btn_b"):
				mode = Mode.MAIN; AudioMgr.play_ui("sfx_ui_cancel"); _refresh()
			elif event.is_action_pressed("btn_a"):
				if SaveMgr.save_slot(sub_idx + 1):
					_flash_msg = "SAVED TO SLOT %02d!" % (sub_idx + 1)
					AudioMgr.play_ui("sfx_bnet_unlock"); _refresh()

		Mode.ROUTE_SPLIT:
			if event.is_action_pressed("move_up") or event.is_action_pressed("move_down"):
				sub_idx = 1 - sub_idx; AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("btn_a"):
				GameState.select_route("ROUTE_A" if sub_idx == 0 else "ROUTE_B")
				AudioMgr.play_ui("sfx_bnet_unlock"); AudioMgr.play_bgm("bgm_hub_bnet")
				mode = Mode.MAIN
				_flash_msg = "ROUTE LOCKED: %s!" % ("PERISAI DAULAT" if sub_idx == 0 else "GEMA RIMBA")
				_refresh()

		Mode.FINALE_CHOICE:
			if event.is_action_pressed("move_up") or event.is_action_pressed("move_down"):
				sub_idx = 1 - sub_idx; AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
			elif event.is_action_pressed("btn_a"):
				var is_true := sub_idx == 1 and bool(GameState.story_flags.get("choir_handshake", false))
				GameState.ending_achieved = "SOVEREIGN SILENCE" if sub_idx == 0 else ("HARMONIC WAWASAN (TRUE ENDING)" if is_true else "HARMONIC WAWASAN")
				GameState.evaluate_ribbons()
				AudioMgr.play_ui("sfx_bnet_unlock"); AudioMgr.play_bgm("bgm_victory")
				mode = Mode.ENDING_VIEW; _refresh()

		Mode.ENDING_VIEW:
			if event.is_action_pressed("btn_a"):
				GameState.reset_new_campaign(true); AudioMgr.play_ui("sfx_ui_confirm")
				mode = Mode.MAIN; _flash_msg = "NEW GAME+ #%d STARTED!" % GameState.ng_plus_count; _refresh()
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
			sp.texture = load(path); sp.visible = true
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
