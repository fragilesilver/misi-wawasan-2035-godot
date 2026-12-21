class_name TitleScreen
extends Control
## 640x480 Gamepad-Native Title Screen for Misi Wawasan 2035.

var _items: Array[Dictionary] = []
var _idx: int = 0
var _menu_list: MenuList
var _hero_turntable: MechTurntable3D
var _status_lbl: PromptBar
var _load_mode: bool = false
var _slot_idx: int = 1
var _manual_mode: bool = false
var _manual_page: int = 0
var _manual_box: ColorRect
var _manual_title: Label
var _manual_body: Label


func _ready() -> void:
	size = Vector2(640, 480)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	AudioMgr.stop_ambience()
	AudioMgr.play_bgm("bgm_title")
	_build_ui()
	_rebuild_menu()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#0B1220")
	bg.size = Vector2(640, 480)
	add_child(bg)

	# Equatorial Bandar & Kampong Ayer skyline backdrop
	var sky := TextureRect.new()
	sky.texture = load("res://assets/backdrops/kampong_ayer_sky.png")
	sky.size = Vector2(640, 388)
	sky.position = Vector2(0, 46)
	sky.modulate = Color(0.85, 0.9, 1.0, 0.85)
	add_child(sky)

	var mid := TextureRect.new()
	mid.texture = load("res://assets/backdrops/kampong_ayer_mid.png")
	mid.size = Vector2(640, 388)
	mid.position = Vector2(0, 46)
	add_child(mid)

	# Title Crest Panel (v3.0 FM3 Brushed-Silver Hardware Chrome)
	var header := UiTheme.make_fm3_panel(Vector2(38, 24), Vector2(564, 118), "// WAWASAN DARUSSALAM DEFENSE NETWORK", UiTheme.GOLD, 0.90)
	add_child(header)

	var title := Label.new()
	title.text = "MISI WAWASAN 2035"
	title.position = Vector2(0, 24)
	title.size = Vector2(564, 38)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("#E6B84C"))
	title.add_theme_color_override("font_outline_color", Color("#080E1A"))
	title.add_theme_constant_override("outline_size", 4)
	title.add_theme_font_size_override("font_size", 28)
	header.add_child(title)

	var sub := Label.new()
	sub.text = "TACTICAL MECH RPG  //  BRUNEI DARUSSALAM 2035"
	sub.position = Vector2(0, 64)
	sub.size = Vector2(564, 22)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color("#4CE0D2"))
	sub.add_theme_font_size_override("font_size", 12)
	header.add_child(sub)

	var tag := Label.new()
	tag.text = "SKUADRON ENGGANG  ·  640x480 H700 PS1 3D EDITION  ·  v3.2"
	tag.position = Vector2(0, 88)
	tag.size = Vector2(564, 18)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_color_override("font_color", Color("#CBD5E1"))
	tag.add_theme_font_size_override("font_size", 10)
	header.add_child(tag)

	# Hero Keris-01 Mk.II Live 3D Rotating Turntable Showcase Bay on Left!
	var bay := UiTheme.make_fm3_panel(Vector2(38, 162), Vector2(180, 266), "// KERIS-01 MK.II [3D]", UiTheme.CYAN, 0.92)
	add_child(bay)
	_hero_turntable = MechTurntable3D.new()
	_hero_turntable.position = Vector2(6, 22)
	_hero_turntable.size = Vector2(168, 238)
	bay.add_child(_hero_turntable)
	_hero_turntable.set_mech_config({
		"palette_key": "hadi", "body_key": "body_keris", "legs_key": "legs_biped",
		"leg_class": "BIPED", "backpack_key": "backpack_std",
		"r_arm_key": "arm_keris", "l_arm_key": "arm_shield"
	})

	# Menu Card (FM3 Brushed-Silver Window + Pixel-Exact MenuList!)
	var card := UiTheme.make_fm3_panel(Vector2(228, 162), Vector2(374, 266), "// OPERATION SELECT", UiTheme.CYAN, 0.93)
	add_child(card)

	_menu_list = MenuList.new()
	_menu_list.position = Vector2(8, 24)
	_menu_list.size = Vector2(358, 234)
	card.add_child(_menu_list)

	# Footer bar with real console button glyphs
	_status_lbl = PromptBar.new()
	_status_lbl.position = Vector2(0, 456)
	_status_lbl.size = Vector2(640, 24)
	add_child(_status_lbl)

	# 5-Page D-Pad Tactical Field Manual Overlay
	_manual_box = UiTheme.make_panel(Vector2(36, 42), Vector2(568, 396), UiTheme.GOLD, "// TACTICAL FIELD MANUAL", 0.97)
	_manual_box.visible = false
	add_child(_manual_box)

	_manual_title = Label.new()
	_manual_title.position = Vector2(16, 24)
	_manual_title.size = Vector2(536, 24)
	_manual_title.add_theme_color_override("font_color", Color("#E6B84C"))
	_manual_title.add_theme_font_size_override("font_size", 13)
	_manual_box.add_child(_manual_title)

	_manual_body = Label.new()
	_manual_body.position = Vector2(16, 56)
	_manual_body.size = Vector2(536, 326)
	_manual_body.autowrap_mode = TextServer.AUTOWRAP_WORD
	_manual_body.add_theme_color_override("font_color", Color("#F1F5F9"))
	_manual_body.add_theme_font_size_override("font_size", 11)
	_manual_box.add_child(_manual_body)


func _process(_delta: float) -> void:
	pass


func _border(r: ColorRect, col: Color) -> void:
	for rect in [
		Rect2(0, 0, r.size.x, 1), Rect2(0, r.size.y - 1, r.size.x, 1),
		Rect2(0, 0, 1, r.size.y), Rect2(r.size.x - 1, 0, 1, r.size.y)
	]:
		var b := ColorRect.new()
		b.color = col
		b.position = rect.position
		b.size = rect.size
		r.add_child(b)


func _rebuild_menu() -> void:
	_items.clear()
	if SaveMgr.has_quick_suspend():
		_items.append({"id": "QUICK", "label": "RESUME QUICK-SUSPEND BATTLE"})
	_items.append({"id": "NEW", "label": "NEW CAMPAIGN (ACT I: FIRST SIGNAL)"})
	_items.append({"id": "LOAD", "label": "LOAD CAMPAIGN SAVE (10 SLOTS)"})
	_items.append({"id": "SIM", "label": "QUICK SKIRMISH (CYBER-KAMPONG AYER)"})
	_items.append({"id": "MANUAL", "label": "HOW TO PLAY (TACTICAL MANUAL)"})
	_items.append({"id": "QUIT", "label": "EXIT TO PORTMASTER / DESKTOP"})
	_idx = clampi(_idx, 0, _items.size() - 1)
	_refresh()


func _refresh() -> void:
	_manual_box.visible = _manual_mode
	if _manual_mode:
		var pages := TacticalManual.get_pages()
		_manual_page = clampi(_manual_page, 0, pages.size() - 1)
		_manual_title.text = "MISI WAWASAN 2035 — %s" % String(pages[_manual_page]["title"])
		_manual_body.text = String(pages[_manual_page]["body"])
		_status_lbl.text = "[Left / Right / L1 / R1] Turn Page    [B / X] Close Manual"
		return
	if _load_mode:
		var slot_rows: Array[Dictionary] = []
		for s in range(1, SaveMgr.MAX_SLOTS + 1):
			slot_rows.append({"label": SaveMgr.get_slot_summary(s), "enabled": true})
		_menu_list.configure("Select Save Slot", slot_rows, _slot_idx - 1, 20.0, 10, false, UiTheme.GOLD, true)
		_status_lbl.text = "[D-Pad] Choose Slot    [A] Load    [B] Back"
		return

	var rows: Array[Dictionary] = []
	for it in _items:
		rows.append({"label": String(it["label"]), "enabled": true})
	_menu_list.configure("Select Operation Mode", rows, _idx, 28.0, 11, false, UiTheme.CYAN, true)
	_status_lbl.text = "[D-Pad] Navigate    [A] Confirm"


func _input(event: InputEvent) -> void:
	if _manual_mode:
		var pcnt := TacticalManual.get_pages().size()
		if event.is_action_pressed("move_left") or event.is_action_pressed("btn_l1"):
			_manual_page = (_manual_page - 1 + pcnt) % pcnt
			AudioMgr.play_ui("sfx_ui_tab")
			_refresh()
		elif event.is_action_pressed("move_right") or event.is_action_pressed("btn_r1") or event.is_action_pressed("btn_a"):
			_manual_page = (_manual_page + 1) % pcnt
			AudioMgr.play_ui("sfx_ui_tab")
			_refresh()
		elif event.is_action_pressed("btn_b") or event.is_action_pressed("btn_start"):
			_manual_mode = false
			AudioMgr.play_ui("sfx_ui_cancel")
			_refresh()
		return

	if _load_mode:
		if event.is_action_pressed("move_up"):
			_slot_idx = SaveMgr.MAX_SLOTS if _slot_idx <= 1 else _slot_idx - 1
			AudioMgr.play_ui("sfx_ui_cursor")
			_refresh()
		elif event.is_action_pressed("move_down"):
			_slot_idx = 1 if _slot_idx >= SaveMgr.MAX_SLOTS else _slot_idx + 1
			AudioMgr.play_ui("sfx_ui_cursor")
			_refresh()
		elif event.is_action_pressed("btn_b"):
			_load_mode = false
			AudioMgr.play_ui("sfx_ui_cancel")
			_refresh()
		elif event.is_action_pressed("btn_a"):
			if SaveMgr.load_slot(_slot_idx):
				AudioMgr.play_ui("sfx_ui_confirm")
				SceneRouter.goto("hub")
			else:
				AudioMgr.play_ui("sfx_ui_error")
		return

	if event.is_action_pressed("move_up"):
		_idx = (_idx - 1 + _items.size()) % _items.size()
		AudioMgr.play_ui("sfx_ui_cursor")
		_refresh()
	elif event.is_action_pressed("move_down"):
		_idx = (_idx + 1) % _items.size()
		AudioMgr.play_ui("sfx_ui_cursor")
		_refresh()
	elif event.is_action_pressed("btn_a"):
		var action_id := String(_items[_idx]["id"])
		match action_id:
			"QUICK":
				var snap := SaveMgr.load_quick_suspend()
				if not snap.is_empty():
					GameState.pending_quick_state = snap
					GameState.active_mission_id = String(snap.get("mission_id", "M2"))
					AudioMgr.play_ui("sfx_ui_confirm")
					SceneRouter.goto("battle")
				else:
					AudioMgr.play_ui("sfx_ui_error")
			"NEW":
				GameState.reset_new_campaign(false)
				AudioMgr.play_ui("sfx_ui_confirm")
				SceneRouter.goto("hub")
			"LOAD":
				_load_mode = true
				_slot_idx = 1
				AudioMgr.play_ui("sfx_ui_confirm")
				_refresh()
			"SIM":
				GameState.reset_new_campaign(false)
				GameState.active_mission_id = "M2"
				GameState.is_side_or_sim = true
				AudioMgr.play_ui("sfx_ui_confirm")
				SceneRouter.goto("battle")
			"MANUAL":
				_manual_mode = true
				_manual_page = 0
				AudioMgr.play_ui("sfx_ui_tab")
				_refresh()
			"QUIT":
				get_tree().quit(0)
