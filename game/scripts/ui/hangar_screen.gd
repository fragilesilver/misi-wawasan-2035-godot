class_name HangarScreen
extends Control
## Mobile Hangar & Modular Mech Garage (640x480 D-Pad-Native):
## Live 96x96 modular palette-swapped mech preview, Equip/Shop tabs, real-time Weight <= Output check.

const PALETTE_SHADER: Shader = preload("res://shaders/mech_palette_swap.gdshader")

var pilot_idx: int = 0
var tab_mode: int = 0  # 0=EQUIP, 1=CORE SKILLS, 2=SHOP
var row_idx: int = 0
var preset_idx: int = 0
var notice: String = "Pak Cik Latif: Swap parts, press [X] for Role Preset, or slot Skills!"

const SKILL_IDS: Array[String] = [
	"over", "armb", "legsw", "corep", "dtap", "seject", "empsurge", "ehold",
	"salvo", "brace", "guard", "revenge", "shatter", "snipe", "rush", "siphon"
]
const PAINT_PALETTES: Array[String] = [
	"hadi", "nura", "surya", "meiling", "iskandar", "zaki", "meridian", "hantu"
]

var _top_lbl: Label
var _list_lbl: Label
var _stats_lbl: Label
var _weight_bar: Control
var _prompt_lbl: PromptBar
var _turntable_3d: MechTurntable3D
var _preview_root: Node2D
var _shader_mat: ShaderMaterial
var _hover_t: float = 0.0


func _ready() -> void:
	size = Vector2(640, 480)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	AudioMgr.stop_ambience()
	AudioMgr.play_bgm("bgm_hangar")
	_build_ui()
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

	# Left Panel: Equip / Shop / Core Skills (FM3 Brushed-Silver Panel)
	var lp := _panel(Vector2(10, 38), Vector2(334, 410), UiTheme.CYAN, "// GARAGE LOADOUT & SHOP")
	add_child(lp)
	_list_lbl = _lbl(Vector2(10, 24), Vector2(314, 378), Color("#F1F5F9"), 10)
	_list_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	lp.add_child(_list_lbl)

	# Right Panel: Live 3D Rotating Keris Frame Turntable Bay + Weight/Output Gauge + Telemetry
	var rp := _panel(Vector2(354, 38), Vector2(276, 410), UiTheme.GOLD, "// KERIS 3D TURNTABLE BAY")
	add_child(rp)

	_turntable_3d = MechTurntable3D.new()
	_turntable_3d.position = Vector2(10, 22)
	_turntable_3d.size = Vector2(256, 150)
	rp.add_child(_turntable_3d)

	var bay_frame := Control.new()
	bay_frame.position = Vector2(10, 22)
	bay_frame.size = Vector2(256, 150)
	bay_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bay_frame.draw.connect(func() -> void:
		bay_frame.draw_rect(Rect2(0.5, 0.5, 255, 149), Color("#94A3B8"), false, 1.0)
	)
	rp.add_child(bay_frame)

	_shader_mat = ShaderMaterial.new()
	_shader_mat.shader = PALETTE_SHADER
	_preview_root = Node2D.new()
	_preview_root.position = Vector2(138, 96)
	_preview_root.visible = false
	rp.add_child(_preview_root)

	_weight_bar = Control.new()
	_weight_bar.position = Vector2(12, 174)
	_weight_bar.size = Vector2(252, 12)
	_weight_bar.draw.connect(_draw_weight_bar)
	rp.add_child(_weight_bar)

	_stats_lbl = _lbl(Vector2(12, 190), Vector2(252, 210), Color("#F1F5F9"), 10)
	_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	rp.add_child(_stats_lbl)

	_prompt_lbl = PromptBar.new()
	_prompt_lbl.position = Vector2(0, 456)
	_prompt_lbl.size = Vector2(640, 24)
	add_child(_prompt_lbl)


func _process(delta: float) -> void:
	_hover_t += delta
	if _preview_root != null:
		_preview_root.position.y = 96.0 + roundf(sin(_hover_t * 2.6) * 2.0)


func _draw_weight_bar() -> void:
	var p := _current_pilot()
	var w := float(GameState.calc_loadout_weight(p))
	var out := maxf(1.0, float(GameState.calc_effective_output(p)))
	var r := w / out
	var col := UiTheme.CYAN if r <= 0.85 else (UiTheme.GOLD if r <= 1.0 else UiTheme.CRIMSON)
	UiTheme.draw_meter(_weight_bar, Rect2(0, 1, 252, 10), minf(1.0, r), col, 12)


func _panel(pos: Vector2, sz: Vector2, col: Color, header_tag: String = "") -> ColorRect:
	return UiTheme.make_fm3_panel(pos, sz, header_tag, col)


func _lbl(pos: Vector2, sz: Vector2, col: Color, fsize: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = sz
	l.add_theme_color_override("font_color", col)
	l.add_theme_font_size_override("font_size", fsize)
	return l


func _current_pilot() -> Dictionary:
	var pid := GameState.unlocked_pilots[pilot_idx % GameState.unlocked_pilots.size()]
	return GameState.squad_roster[pid]


func _rebuild_preview(p: Dictionary) -> void:
	var wpns := CampaignDatabase.get_weapons()
	var bp := GameState.get_pilot_backpack(p)
	var r_key := (wpns[String(p["r_wpn"])] as WeaponData).arm_sprite_key if wpns.has(String(p["r_wpn"])) else "arm_rifle"
	var l_key := "arm_shield" if bool(p["shield"]) else ((wpns[String(p["l_wpn"])] as WeaponData).arm_sprite_key if wpns.has(String(p["l_wpn"])) else "arm_empty")
	var use_3d := (String(SaveMgr.settings.get("graphics_mode", "3D_PS1")) == "3D_PS1")
	if _turntable_3d != null:
		_turntable_3d.visible = use_3d
		if use_3d:
			_turntable_3d.set_mech_config({
				"palette_key": String(p["palette"]),
				"body_key": String(p["body_key"]),
				"legs_key": String(p["legs_key"]),
				"leg_class": String(p["leg_class"]),
				"backpack_key": String(bp.get("sprite_key", "backpack_std")),
				"r_arm_key": r_key,
				"l_arm_key": l_key,
				"has_hex": int(p.get("hex_shield", 0)) > 0,
			})
	_preview_root.visible = not use_3d
	if use_3d:
		return
	for c in _preview_root.get_children():
		c.queue_free()
	FactionPalette.apply_to_material(_shader_mat, String(p["palette"]))
	var layers: Array[String] = []
	if bool(p["shield"]):
		layers.append("arm_shield")
	elif wpns.has(String(p["l_wpn"])):
		layers.append((wpns[String(p["l_wpn"])] as WeaponData).arm_sprite_key)
	layers.append(String(p["legs_key"]))
	layers.append(String(bp.get("sprite_key", "backpack_std")))
	layers.append(String(p["body_key"]))
	if wpns.has(String(p["r_wpn"])):
		layers.append((wpns[String(p["r_wpn"])] as WeaponData).arm_sprite_key)

	for key in layers:
		var path := "res://assets/sprites/%s_96.png" % key
		if not ResourceLoader.exists(path):
			continue
		var s := Sprite2D.new()
		s.texture = load(path)
		s.material = _shader_mat
		s.scale = Vector2(1.4, 1.4)
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_preview_root.add_child(s)


func _refresh() -> void:
	var p := _current_pilot()
	var wpns := CampaignDatabase.get_weapons()
	var bp := GameState.get_pilot_backpack(p)
	var w := GameState.calc_loadout_weight(p)
	var out: int = GameState.calc_effective_output(p)
	var eff_ap: int = GameState.calc_effective_max_ap(p)
	var light := " [LIGHT +5%EVA +1AP]" if float(w) <= float(out) * 0.85 else ""

	var tab_names: Array[String] = ["EQUIP", "CORE SKILLS", "SHOP"]
	var next_tab: String = tab_names[(tab_mode + 1) % 3]
	_top_lbl.text = "MOBILE HANGAR [%s]  |  %s  |  %d BND-C  |  [Y] -> %s" % [
		tab_names[tab_mode], String(p["callsign"]), GameState.credits, next_tab
	]

	_rebuild_preview(p)
	if _weight_bar != null:
		_weight_bar.queue_redraw()

	var rw_name := (wpns[String(p["r_wpn"])] as WeaponData).display_name if wpns.has(String(p["r_wpn"])) else "NONE"
	var lw_name := (wpns[String(p["l_wpn"])] as WeaponData).display_name if wpns.has(String(p["l_wpn"])) else "NONE"
	var ch := GameState.get_pilot_chassis(p)
	var coat_cat := CampaignDatabase.get_coating_catalog()
	var coat_id := String(p.get("coating", "COMPOSITE"))
	var coat_info: Dictionary = coat_cat.get(coat_id, coat_cat["COMPOSITE"])
	var hex_v: int = int(p.get("hex_shield", 0))
	var max_slots := 6 if bool(GameState.story_flags.get("choir_handshake", false)) else 4
	var cur_sk: Array = p.get("skills", [])
	var prof_str := GameState.format_proficiency_line(p.get("proficiency", {}))
	_stats_lbl.text = "BODY: %s (%s)\nWEIGHT / OUTPUT: %d / %d%s\nHP: %d  ARM: %d  HEX: %d  AP: %d\nCOATING: %s  |  EVA: %d%%\nPACK: %s (Rep:%d Slv:%d)\nLEGS: %s  |  SKILLS: %d/%d\nPROF: %s\nR-ARM: %s | L-ARM: %s\n\n%s" % [
		String(ch["name"]), String(ch["faction"]), w, out, light,
		int(p["body_hp"]), int(p["armor"]), hex_v, eff_ap,
		String(coat_info["name"]), int(p["evade"]),
		String(bp["name"]), int(bp["repair"]), int(bp["salvage_range"]),
		String(p["leg_class"]), cur_sk.size(), max_slots,
		prof_str, rw_name, lw_name, notice
	]

	if tab_mode == 0:
		var slots := [
			"CHASSIS BODY:  < %s >" % String(ch["name"]),
			"ARMOR COATING: < %s >" % String(coat_info["name"]),
			"R-ARM WEAPON:  < %s >" % rw_name,
			"L-ARM WEAPON:  < %s >" % lw_name,
			"LEGS MODULE:   < %s >" % String(p["leg_class"]),
			"BACKPACK:      < %s >" % String(bp["name"]),
			"BUCKLER SHIELD: < %s >" % ("ON" if bool(p["shield"]) else "OFF"),
			"PAINT SCHEME:  < %s >" % String(p["palette"]).to_upper(),
			"OPEN CORE COMPUTER SKILLS ->",
		]
		var lines: PackedStringArray = ["WANZER LOADOUT (L1/R1 PILOT):", ""]
		for i in range(slots.size()):
			lines.append((">> " if i == row_idx else "   ") + slots[i])
		lines.append("")
		if row_idx == 0:
			lines.append("HULL: " + String(ch["desc"]))
		elif row_idx == 1:
			lines.append("COAT: " + String(coat_info["desc"]))
		else:
			lines.append("PACK: " + String(bp["desc"]))
		lines.append("OWNED: %d Hulls | %d Coats | %d Wpns | %d Packs" % [
			GameState.body_inventory.size(), GameState.coating_inventory.size(),
			GameState.weapon_inventory.size(), GameState.backpack_inventory.size()
		])
		_list_lbl.text = "\n".join(lines)
		_prompt_lbl.text = "[Up/Dn] Slot [L/R] Swap [X] Preset [L1/R1] Pilot [Y] Tab [B] Hub"
	elif tab_mode == 1:
		var sk_db := CampaignDatabase.get_skills()
		var lines: PackedStringArray = ["CORE COMPUTER SKILLS (%d / %d SLOTS) [%d/16]:" % [cur_sk.size(), max_slots, row_idx + 1], ""]
		var win_size := 10
		var start_i := clampi(row_idx - 4, 0, maxi(0, SKILL_IDS.size() - win_size))
		var end_i := mini(SKILL_IDS.size(), start_i + win_size)
		for i in range(start_i, end_i):
			var sid := SKILL_IDS[i]
			var sd: SkillData = sk_db[sid]
			var eq := "[ON] " if sid in cur_sk else "[  ] "
			var tag := "OFF" if sd.offensive else "DEF"
			lines.append(("> " if i == row_idx else "  ") + eq + "%s (%d%% %s)" % [sd.display_name, int(sd.trigger_rate * 100), tag])
		var cur_sd: SkillData = sk_db[SKILL_IDS[row_idx % SKILL_IDS.size()]]
		lines.append("")
		lines.append("EFFECT: " + cur_sd.description)
		lines.append("TIP: Decrypt WAWAS5 in B-NET to expand 4 -> 6 slots!")
		_list_lbl.text = "\n".join(lines)
		_prompt_lbl.text = "[Up/Down] Scroll 16 Skills  [A] Toggle Slot  [L1/R1] Pilot  [Y] Shop  [B] Hub"
	else:
		var shop := CampaignDatabase.get_shop_catalog()
		var lines: PackedStringArray = ["BENGKEL AYER SHOP & TUNING [%d/%d]:" % [row_idx + 1, shop.size()], ""]
		var win_sz := 11
		var s0 := clampi(row_idx - 5, 0, maxi(0, shop.size() - win_sz))
		var s1 := mini(shop.size(), s0 + win_sz)
		for i in range(s0, s1):
			var it: Dictionary = shop[i]
			var kind_s := String(it["kind"])
			var iid_s := String(it["id"])
			var owned := (kind_s == "WEAPON" and iid_s in GameState.weapon_inventory) or (kind_s == "BACKPACK" and iid_s in GameState.backpack_inventory) or (kind_s == "CHASSIS" and iid_s in GameState.body_inventory) or (kind_s == "COATING" and iid_s in GameState.coating_inventory)
			var tag := " [OWNED]" if owned else " (%d)" % int(it["price"])
			lines.append(("> " if i == row_idx else "  ") + String(it["name"]) + tag)
		var sel: Dictionary = shop[row_idx % shop.size()]
		lines.append("")
		lines.append("INFO: " + String(sel["desc"]))
		_list_lbl.text = "\n".join(lines)
		_prompt_lbl.text = "[Up/Down] Item  [A / Z] Purchase  [L1/R1] Pilot  [Y] Equip  [B] Hub"


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("btn_b"):
		AudioMgr.play_ui("sfx_ui_cancel")
		SceneRouter.goto("hub")
		return
	if event.is_action_pressed("btn_l1") or event.is_action_pressed("btn_r1"):
		var step := 1 if event.is_action_pressed("btn_r1") else -1
		pilot_idx = (pilot_idx + step + GameState.unlocked_pilots.size()) % GameState.unlocked_pilots.size()
		AudioMgr.play_ui("sfx_ui_tab")
		_refresh()
		return
	if event.is_action_pressed("btn_y"):
		tab_mode = (tab_mode + 1) % 3
		row_idx = 0
		AudioMgr.play_ui("sfx_ui_tab")
		_refresh()
		return

	if tab_mode == 0:
		if event.is_action_pressed("move_up"):
			row_idx = (row_idx - 1 + 9) % 9
			AudioMgr.play_ui("sfx_ui_cursor")
			_refresh()
		elif event.is_action_pressed("move_down"):
			row_idx = (row_idx + 1) % 9
			AudioMgr.play_ui("sfx_ui_cursor")
			_refresh()
		elif event.is_action_pressed("move_right") or event.is_action_pressed("move_left") or event.is_action_pressed("btn_a"):
			var delta := -1 if event.is_action_pressed("move_left") else 1
			_cycle_equip(delta)
		elif event.is_action_pressed("btn_x"):
			apply_quick_preset()
	elif tab_mode == 1:
		if event.is_action_pressed("move_up"):
			row_idx = (row_idx - 1 + SKILL_IDS.size()) % SKILL_IDS.size()
			AudioMgr.play_ui("sfx_ui_cursor")
			_refresh()
		elif event.is_action_pressed("move_down"):
			row_idx = (row_idx + 1) % SKILL_IDS.size()
			AudioMgr.play_ui("sfx_ui_cursor")
			_refresh()
		elif event.is_action_pressed("btn_a"):
			toggle_skill_slot(SKILL_IDS[row_idx])
	else:
		var shop := CampaignDatabase.get_shop_catalog()
		if event.is_action_pressed("move_up"):
			row_idx = (row_idx - 1 + shop.size()) % shop.size()
			AudioMgr.play_ui("sfx_ui_cursor")
			_refresh()
		elif event.is_action_pressed("move_down"):
			row_idx = (row_idx + 1) % shop.size()
			AudioMgr.play_ui("sfx_ui_cursor")
			_refresh()
		elif event.is_action_pressed("btn_a"):
			_buy_shop_item(shop[row_idx])


func toggle_skill_slot(sid: String) -> bool:
	var p := _current_pilot()
	var max_slots := 6 if bool(GameState.story_flags.get("choir_handshake", false)) else 4
	var cur: Array = p.get("skills", [])
	if sid in cur:
		cur.erase(sid)
		p["skills"] = cur
		notice = "Removed skill [%s] from Core Computer." % sid.to_upper()
		AudioMgr.play_ui("sfx_ui_cancel")
		_refresh()
		return true
	if cur.size() >= max_slots:
		notice = "Core Computer FULL (%d/%d)! Remove a skill first." % [cur.size(), max_slots]
		AudioMgr.play_ui("sfx_ui_error")
		_refresh()
		return false
	cur.append(sid)
	p["skills"] = cur
	notice = "Slotted skill [%s] (%d/%d)!" % [sid.to_upper(), cur.size(), max_slots]
	AudioMgr.play_sfx("sfx_hangar_equip")
	_refresh()
	return true


func apply_quick_preset() -> String:
	var p := _current_pilot()
	var presets: Array[Dictionary] = [
		{"name": "VANGUARD", "r": ["perisai_ac", "itp35", "sg12"], "l": ["vkeris3", "vkeris", "shockk"], "leg": "BIPED", "lkey": "legs_biped", "bp": "bp_standard", "sh": true},
		{"name": "SKIRMISHER", "r": ["sg12", "bayusmg", "itp35"], "l": ["shockk", "vkeris", "bayusmg"], "leg": "HOVER", "lkey": "legs_hover", "bp": "bp_salvage", "sh": false},
		{"name": "SNIPER", "r": ["rimba_rail", "helang_r35", "itp35"], "l": ["bayusmg", "vkeris", "sg12"], "leg": "BIPED", "lkey": "legs_biped", "bp": "bp_reactor", "sh": false},
		{"name": "SUPPORT", "r": ["petir_ex", "petir01", "itp35"], "l": ["bayusmg", "vkeris", "sg12"], "leg": "HOVER", "lkey": "legs_hover", "bp": "bp_repair", "sh": false},
	]
	var pr: Dictionary = presets[preset_idx % presets.size()]
	preset_idx = (preset_idx + 1) % presets.size()
	var backup := p.duplicate(true)
	for wid in pr["r"]:
		if wid in GameState.weapon_inventory:
			p["r_wpn"] = wid
			break
	for wid in pr["l"]:
		if wid in GameState.weapon_inventory:
			p["l_wpn"] = wid
			break
	p["leg_class"] = String(pr["leg"])
	p["legs_key"] = String(pr["lkey"])
	p["evade"] = 22 if String(pr["leg"]) == "HOVER" else (8 if String(pr["leg"]) == "HEAVY" else 14)
	p["shield"] = bool(pr["sh"])
	if String(pr["bp"]) in GameState.backpack_inventory:
		p["backpack"] = String(pr["bp"])
	if GameState.calc_loadout_weight(p) > GameState.calc_effective_output(p):
		p["shield"] = false
	if GameState.calc_loadout_weight(p) > GameState.calc_effective_output(p):
		for k in backup.keys():
			p[k] = backup[k]
		notice = "Preset [%s] exceeds Output! Tune Reactor first." % String(pr["name"])
		AudioMgr.play_ui("sfx_ui_error")
		_refresh()
		return ""
	notice = "Applied [%s] Quick-Role Preset!" % String(pr["name"])
	AudioMgr.play_sfx("sfx_hangar_equip")
	_refresh()
	return String(pr["name"])


func cycle_paint_scheme(delta: int) -> String:
	var p := _current_pilot()
	var cur := PAINT_PALETTES.find(String(p["palette"]))
	if cur < 0:
		cur = 0
	var nxt := (cur + delta + PAINT_PALETTES.size()) % PAINT_PALETTES.size()
	p["palette"] = PAINT_PALETTES[nxt]
	notice = "Repainted %s in %s livery!" % [String(p["callsign"]), String(p["palette"]).to_upper()]
	AudioMgr.play_sfx("sfx_hangar_equip")
	_refresh()
	return String(p["palette"])


func cycle_backpack(delta: int) -> String:
	var p := _current_pilot()
	var backup := p.duplicate(true)
	var inv := GameState.backpack_inventory
	var cur := inv.find(String(p.get("backpack", "bp_standard")))
	if cur < 0:
		cur = 0
	var nxt := (cur + delta + inv.size()) % inv.size()
	p["backpack"] = inv[nxt]
	if GameState.calc_loadout_weight(p) > GameState.calc_effective_output(p):
		for k in backup.keys():
			p[k] = backup[k]
		notice = "OVERWEIGHT for that Backpack! Swap lighter arms or tune Reactor."
		AudioMgr.play_ui("sfx_ui_error")
	else:
		var bp := GameState.get_pilot_backpack(p)
		notice = "Equipped %s!" % String(bp["name"])
		AudioMgr.play_sfx("sfx_hangar_equip")
	_refresh()
	return String(p["backpack"])


func cycle_chassis_body(delta: int) -> String:
	var p := _current_pilot()
	var backup := p.duplicate(true)
	var inv := GameState.body_inventory
	var cur := inv.find(String(p.get("body_key", "body_keris")))
	if cur < 0:
		cur = 0
	var nxt := (cur + delta + inv.size()) % inv.size()
	var target_bk := inv[nxt]
	GameState.apply_chassis_to_pilot(p, target_bk)
	if GameState.calc_loadout_weight(p) > GameState.calc_effective_output(p):
		for k in backup.keys():
			p[k] = backup[k]
		notice = "OVERWEIGHT on that Hull! Swap lighter arms or Pelantar-HV Pack."
		AudioMgr.play_ui("sfx_ui_error")
	else:
		var ch := GameState.get_pilot_chassis(p)
		notice = "Mounted [%s] Hull!" % String(ch["name"])
		AudioMgr.play_sfx("sfx_hangar_equip")
	_refresh()
	return String(p["body_key"])


func cycle_armor_coating(delta: int) -> String:
	var p := _current_pilot()
	var inv := GameState.coating_inventory
	var cur := inv.find(String(p.get("coating", "COMPOSITE")))
	if cur < 0:
		cur = 0
	var nxt := (cur + delta + inv.size()) % inv.size()
	p["coating"] = inv[nxt]
	var cat := CampaignDatabase.get_coating_catalog()
	var cname := String(cat.get(p["coating"], cat["COMPOSITE"])["name"])
	notice = "Applied [%s] Armor Coating!" % cname
	AudioMgr.play_sfx("sfx_hangar_equip")
	_refresh()
	return String(p["coating"])


func _cycle_equip(delta: int) -> void:
	var p := _current_pilot()
	if row_idx == 0:
		cycle_chassis_body(delta)
		return
	if row_idx == 1:
		cycle_armor_coating(delta)
		return
	if row_idx == 5:
		cycle_backpack(delta)
		return
	if row_idx == 7:
		cycle_paint_scheme(delta)
		return
	if row_idx == 8:
		tab_mode = 1
		row_idx = 0
		AudioMgr.play_ui("sfx_ui_tab")
		_refresh()
		return

	var backup := p.duplicate(true)
	if row_idx == 2 or row_idx == 3:
		var field := "r_wpn" if row_idx == 2 else "l_wpn"
		var inv := GameState.weapon_inventory
		var cur := inv.find(String(p[field]))
		var nxt := (cur + delta + inv.size()) % inv.size()
		p[field] = inv[nxt]
	elif row_idx == 4:
		var classes := ["BIPED", "HOVER", "HEAVY"]
		var keys := ["legs_biped", "legs_hover", "legs_heavy"]
		var cur := classes.find(String(p["leg_class"]))
		var nxt := (cur + delta + classes.size()) % classes.size()
		p["leg_class"] = classes[nxt]
		p["legs_key"] = keys[nxt]
		p["evade"] = 22 if nxt == 1 else (8 if nxt == 2 else 14)
	elif row_idx == 6:
		p["shield"] = not bool(p["shield"])

	if GameState.calc_loadout_weight(p) > GameState.calc_effective_output(p):
		# Reject overweight build cleanly!
		for k in backup.keys():
			p[k] = backup[k]
		notice = "OVERWEIGHT! Exceeds Output (%d). Equip Pelantar-HV Pack or Tune Reactor!" % GameState.calc_effective_output(p)
		AudioMgr.play_ui("sfx_ui_error")
	else:
		notice = "Part mounted cleanly!"
		AudioMgr.play_sfx("sfx_hangar_equip")
	_refresh()


func _buy_shop_item(it: Dictionary) -> void:
	var price: int = int(it["price"])
	var kind := String(it["kind"])
	var iid := String(it["id"])
	if (kind == "WEAPON" and iid in GameState.weapon_inventory) or (kind == "BACKPACK" and iid in GameState.backpack_inventory) or (kind == "CHASSIS" and iid in GameState.body_inventory) or (kind == "COATING" and iid in GameState.coating_inventory):
		notice = "Already in Hangar inventory!"
		AudioMgr.play_ui("sfx_ui_error")
		_refresh()
		return
	if GameState.credits < price:
		notice = "Insufficient BND-C (Need %d)!" % price
		AudioMgr.play_ui("sfx_ui_error")
		_refresh()
		return

	GameState.credits -= price
	var p := _current_pilot()
	if kind == "WEAPON":
		GameState.weapon_inventory.append(iid)
		notice = "Purchased %s! Switch to Equip tab." % String(it["name"])
	elif kind == "BACKPACK":
		GameState.backpack_inventory.append(iid)
		notice = "Purchased %s! Mount on Equip tab." % String(it["name"])
	elif kind == "CHASSIS":
		GameState.unlock_chassis(iid)
		notice = "Purchased %s! Mount on Equip tab." % String(it["name"])
	elif kind == "COATING":
		GameState.unlock_coating(iid)
		notice = "Purchased %s! Apply on Equip tab." % String(it["name"])
	elif kind == "LEGS":
		if not (iid in GameState.leg_inventory):
			GameState.leg_inventory.append(iid)
		notice = "Purchased %s!" % String(it["name"])
	elif iid == "upg_output":
		p["output"] = int(p["output"]) + 15
		p["tuned_output"] = int(p.get("tuned_output", 0)) + 15
		notice = "%s Output increased to %d!" % [String(p["callsign"]), int(p["output"])]
	elif iid == "upg_ap":
		p["max_ap"] = mini(24, int(p["max_ap"]) + 2)
		notice = "%s Max AP increased to %d!" % [String(p["callsign"]), int(p["max_ap"])]
	elif iid == "upg_hull":
		p["body_hp"] = int(p["body_hp"]) + 20
		p["armor"] = int(p["armor"]) + 2
		p["tuned_hp"] = int(p.get("tuned_hp", 0)) + 20
		p["tuned_armor"] = int(p.get("tuned_armor", 0)) + 2
		notice = "%s Hull reinforced (%d HP, %d Armor)!" % [String(p["callsign"]), int(p["body_hp"]), int(p["armor"])]
	elif iid == "upg_limbs":
		p["arm_hp"] = int(p["arm_hp"]) + 15
		p["leg_hp"] = int(p["leg_hp"]) + 15
		notice = "%s Arms/Legs reinforced (%d/%d HP)!" % [String(p["callsign"]), int(p["arm_hp"]), int(p["leg_hp"])]
	AudioMgr.play_ui("sfx_bnet_unlock")
	_refresh()
