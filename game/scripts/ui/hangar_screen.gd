class_name HangarScreen
extends Control
## Authentic Front Mission 3 Style Mobile Hangar & Wanzer Shop (640x480 D-Pad-Native).
## Features:
## - [L1]/[R1] Category tabs (Equip Loadout / Core Skills / Bengkel Ayer Shop)
## - Crisp Product List table with teal highlight bar, scrollbar & Money footer
## - Pilot portrait beside [L2]/[R2] manually rotatable 3D Wanzer turntable bay
## - Bold Remaining Output strip + Bottom 4-Column Stat Comparison Table with live green/red delta arrows
## - FM3 "Buy and equip" / "Buy and stock" confirmation modal popup!

const PALETTE_SHADER: Shader = preload("res://shaders/mech_palette_swap.gdshader")

var pilot_idx: int = 0
var tab_mode: int = 0  # 0=EQUIP, 1=CORE SKILLS, 2=SHOP
var row_idx: int = 0
var preset_idx: int = 0
var notice: String = "Pak Cik Latif: Ready to tune Squad Enggang."

# FM3 "Buy?" Modal state
var buy_modal_open: bool = false
var buy_modal_idx: int = 0  # 0=Buy and equip, 1=Buy and stock
var buy_modal_item: Dictionary = {}

const SKILL_IDS: Array[String] = [
	"over", "armb", "legsw", "corep", "dtap", "seject", "empsurge", "ehold",
	"salvo", "brace", "guard", "revenge", "shatter", "snipe", "rush", "siphon"
]
const PAINT_PALETTES: Array[String] = [
	"hadi", "nura", "surya", "meiling", "iskandar", "zaki",
	"diraja_gold", "temburong_camo", "seria_desert", "obsidian_spec", "kampong_teal", "crimson_ace",
	"meridian", "hantu"
]
const EQUIP_SLOTS: Array[Dictionary] = [
	{"id": "BODY", "label": "Body Hull"},
	{"id": "COAT", "label": "Armor Coat"},
	{"id": "R_ARM", "label": "R-Arm Wpn"},
	{"id": "L_ARM", "label": "L-Arm Wpn"},
	{"id": "LEGS", "label": "Legs Frame"},
	{"id": "PACK", "label": "Backpack"},
	{"id": "SHIELD", "label": "L-Buckler"},
	{"id": "PAINT", "label": "Paint Coat"},
	{"id": "SKILLS", "label": "Core Skills"},
]

var _top_lbl: Label
var _list_canvas: Control
var _bay_canvas: Control
var _portrait: TextureRect
var _turntable_3d: MechTurntable3D
var _preview_root: Node2D
var _shader_mat: ShaderMaterial
var _mid_canvas: Control
var _stat_canvas: Control
var _modal_canvas: Control
var _prompt_lbl: PromptBar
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
	bg.color = Color("#09101C")
	bg.size = Vector2(640, 480)
	add_child(bg)

	# 1. Top FM3 Context Hint Bar
	var top_bar := UiTheme.make_fm3_silver_bar(Vector2(8, 6), Vector2(624, 24), 0.94)
	add_child(top_bar)
	_top_lbl = Label.new()
	_top_lbl.position = Vector2(18, 10)
	_top_lbl.size = Vector2(604, 18)
	_top_lbl.add_theme_color_override("font_color", Color("#F8FAFC"))
	_top_lbl.add_theme_color_override("font_outline_color", Color("#000000"))
	_top_lbl.add_theme_constant_override("outline_size", 2)
	_top_lbl.add_theme_font_size_override("font_size", 11)
	add_child(_top_lbl)

	# 2. Left FM3 Product / Loadout List Window (304x266)
	_list_canvas = Control.new()
	_list_canvas.position = Vector2(8, 36)
	_list_canvas.size = Vector2(304, 266)
	_list_canvas.draw.connect(_draw_list_panel)
	add_child(_list_canvas)

	# 3. Upper-Right Pilot Portrait + Live 3D Wanzer Bay (314x266)
	_bay_canvas = Control.new()
	_bay_canvas.position = Vector2(318, 36)
	_bay_canvas.size = Vector2(314, 266)
	_bay_canvas.draw.connect(_draw_bay_panel)
	add_child(_bay_canvas)

	_portrait = TextureRect.new()
	_portrait.position = Vector2(328, 46)
	_portrait.size = Vector2(92, 108)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(_portrait)

	_turntable_3d = MechTurntable3D.new()
	_turntable_3d.position = Vector2(428, 44)
	_turntable_3d.size = Vector2(196, 224)
	_turntable_3d.spin_speed = 0.35
	add_child(_turntable_3d)

	_shader_mat = ShaderMaterial.new()
	_shader_mat.shader = PALETTE_SHADER
	_preview_root = Node2D.new()
	_preview_root.position = Vector2(526, 156)
	_preview_root.visible = false
	add_child(_preview_root)

	# 4. Middle Bold Remaining Output & Pilot Status Strip (624x24)
	_mid_canvas = Control.new()
	_mid_canvas.position = Vector2(8, 306)
	_mid_canvas.size = Vector2(624, 24)
	_mid_canvas.draw.connect(_draw_mid_strip)
	add_child(_mid_canvas)

	# 5. Bottom FM3 4-Column Stat Comparison & Delta Table (624x118)
	_stat_canvas = Control.new()
	_stat_canvas.position = Vector2(8, 334)
	_stat_canvas.size = Vector2(624, 118)
	_stat_canvas.draw.connect(_draw_stat_table)
	add_child(_stat_canvas)

	# 6. Centered FM3 "Buy?" Confirmation Modal Popup (hidden until buying)
	_modal_canvas = Control.new()
	_modal_canvas.position = Vector2(160, 118)
	_modal_canvas.size = Vector2(320, 176)
	_modal_canvas.visible = false
	_modal_canvas.z_index = 20
	_modal_canvas.draw.connect(_draw_buy_modal)
	add_child(_modal_canvas)

	# 7. Bottom Console Glyph Prompt Bar
	_prompt_lbl = PromptBar.new()
	_prompt_lbl.position = Vector2(0, 456)
	_prompt_lbl.size = Vector2(640, 24)
	add_child(_prompt_lbl)


func _process(delta: float) -> void:
	_hover_t += delta
	if _preview_root != null and _preview_root.visible:
		_preview_root.position.y = 156.0 + roundf(sin(_hover_t * 2.6) * 2.0)


func _current_pilot() -> Dictionary:
	var pid := GameState.unlocked_pilots[pilot_idx % GameState.unlocked_pilots.size()]
	return GameState.squad_roster[pid]


func _rebuild_preview(p: Dictionary, preview_override: Dictionary = {}) -> void:
	var src: Dictionary = p if preview_override.is_empty() else preview_override
	var wpns := CampaignDatabase.get_weapons()
	var bp := GameState.get_pilot_backpack(src)
	var r_key := (wpns[String(src["r_wpn"])] as WeaponData).arm_sprite_key if wpns.has(String(src["r_wpn"])) else "arm_rifle"
	var l_key := "arm_shield" if bool(src["shield"]) else ((wpns[String(src["l_wpn"])] as WeaponData).arm_sprite_key if wpns.has(String(src["l_wpn"])) else "arm_empty")
	var use_3d := (String(SaveMgr.settings.get("graphics_mode", "3D_PS1")) == "3D_PS1")
	if _turntable_3d != null:
		_turntable_3d.visible = use_3d
		if use_3d:
			_turntable_3d.set_mech_config({
				"palette_key": String(src["palette"]),
				"body_key": String(src["body_key"]),
				"legs_key": String(src["legs_key"]),
				"leg_class": String(src["leg_class"]),
				"backpack_key": String(bp.get("sprite_key", "backpack_std")),
				"r_arm_key": r_key,
				"l_arm_key": l_key,
				"has_hex": int(src.get("hex_shield", 0)) > 0,
			})
	_preview_root.visible = not use_3d
	if use_3d:
		return
	for c in _preview_root.get_children():
		c.queue_free()
	FactionPalette.apply_to_material(_shader_mat, String(src["palette"]))
	var layers: Array[String] = []
	if bool(src["shield"]):
		layers.append("arm_shield")
	elif wpns.has(String(src["l_wpn"])):
		layers.append((wpns[String(src["l_wpn"])] as WeaponData).arm_sprite_key)
	layers.append(String(src["legs_key"]))
	layers.append(String(bp.get("sprite_key", "backpack_std")))
	layers.append(String(src["body_key"]))
	if wpns.has(String(src["r_wpn"])):
		layers.append((wpns[String(src["r_wpn"])] as WeaponData).arm_sprite_key)

	for key in layers:
		var path := "res://assets/sprites/%s_96.png" % key
		if not ResourceLoader.exists(path):
			continue
		var s := Sprite2D.new()
		s.texture = load(path)
		s.material = _shader_mat
		s.scale = Vector2(1.45, 1.45)
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_preview_root.add_child(s)


func _build_preview_pilot_for_shop(p: Dictionary, it: Dictionary) -> Dictionary:
	# Simulates equipping the highlighted shop item onto a copy of the pilot for live stat deltas & 3D preview!
	var sim := p.duplicate(true)
	var kind := String(it["kind"])
	var iid := String(it["id"])
	if kind == "CHASSIS":
		GameState.apply_chassis_to_pilot(sim, iid)
	elif kind == "COATING":
		sim["coating"] = iid
	elif kind == "WEAPON":
		sim["r_wpn"] = iid
	elif kind == "BACKPACK":
		sim["backpack"] = iid
	elif kind == "LEGS":
		if iid == "legs_hover":
			sim["leg_class"] = "HOVER"; sim["legs_key"] = "legs_hover"; sim["evade"] = 22
		elif iid == "legs_heavy":
			sim["leg_class"] = "HEAVY"; sim["legs_key"] = "legs_heavy"; sim["evade"] = 8
		else:
			sim["leg_class"] = "BIPED"; sim["legs_key"] = "legs_biped"; sim["evade"] = 14
	elif iid == "upg_output":
		sim["output"] = int(sim["output"]) + 15
	elif iid == "upg_ap":
		sim["max_ap"] = mini(24, int(sim["max_ap"]) + 2)
	elif iid == "upg_hull":
		sim["body_hp"] = int(sim["body_hp"]) + 20
		sim["armor"] = int(sim["armor"]) + 2
	elif iid == "upg_limbs":
		sim["arm_hp"] = int(sim["arm_hp"]) + 15
		sim["leg_hp"] = int(sim["leg_hp"]) + 15
	return sim


func _refresh() -> void:
	var p := _current_pilot()
	if ResourceLoader.exists(String(p["portrait"])):
		_portrait.texture = load(String(p["portrait"]))

	var preview_p: Dictionary = {}
	if tab_mode == 2:
		var shop := CampaignDatabase.get_shop_catalog()
		var sel: Dictionary = shop[clampi(row_idx, 0, shop.size() - 1)]
		preview_p = _build_preview_pilot_for_shop(p, sel)
	_rebuild_preview(p, preview_p)

	if buy_modal_open:
		_top_lbl.text = "Buy item: equip immediately on %s or store in Hangar stock" % String(p["callsign"])
		_prompt_lbl.text = "[Up/Down] Choose  [A] Confirm Purchase  [B] Cancel"
	elif tab_mode == 0:
		_top_lbl.text = "Select part slot to equip  |  [Left/Right] Swap Part  |  [X] Quick Preset"
		_prompt_lbl.text = "[Up/Down] Slot  [Left/Right] Swap  [L1/R1] Tab  [L2/R2] Rot  [Y] Pilot  [B] Hub"
	elif tab_mode == 1:
		_top_lbl.text = "Core Computer: Toggle Battle Skills on %s (%s)" % [String(p["pilot"]), String(p["callsign"])]
		_prompt_lbl.text = "[Up/Down] Skill  [A] Toggle Slot  [L1/R1] Tab  [L2/R2] Rot  [Y] Pilot  [B] Hub"
	else:
		_top_lbl.text = "Bengkel Ayer Wanzer Shop: Preview stats below and press [A] to Buy"
		_prompt_lbl.text = "[Up/Down] Item  [A] Buy  [L1/R1] Tab  [L2/R2] Rot  [Y] Pilot  [B] Hub"

	_modal_canvas.visible = buy_modal_open
	_list_canvas.queue_redraw()
	_bay_canvas.queue_redraw()
	_mid_canvas.queue_redraw()
	_stat_canvas.queue_redraw()
	_modal_canvas.queue_redraw()


func _draw_fm3_frame(c: Control, r: Rect2, fill: Color) -> void:
	c.draw_rect(r, fill)
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, 2)), Color("#CBD5E1"))
	c.draw_rect(Rect2(r.position, Vector2(2, r.size.y)), Color("#94A3B8"))
	c.draw_rect(Rect2(Vector2(r.position.x, r.end.y - 2), Vector2(r.size.x, 2)), Color("#334155"))
	c.draw_rect(Rect2(Vector2(r.end.x - 2, r.position.y), Vector2(2, r.size.y)), Color("#334155"))
	c.draw_rect(r, Color("#0F172A"), false, 1.0)


func _draw_silver_header(c: Control, r: Rect2) -> void:
	c.draw_rect(r, Color("#566374"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.45)), Color("#7B8A9C"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, 1.5)), Color("#E2E8F0"))
	c.draw_rect(Rect2(Vector2(r.position.x, r.end.y - 1.5), Vector2(r.size.x, 1.5)), Color("#1E293B"))


func _draw_teal_selection(c: Control, r: Rect2) -> void:
	c.draw_rect(r, Color("#1F6270"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.48)), Color("#2D8796"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, 1.0)), Color("#7DD3FC"))
	c.draw_rect(Rect2(Vector2(r.position.x, r.end.y - 1.0), Vector2(r.size.x, 1.0)), Color("#0F3540"))


func _draw_list_panel() -> void:
	var c := _list_canvas
	var sz := c.size
	_draw_fm3_frame(c, Rect2(Vector2.ZERO, sz), Color(0.055, 0.082, 0.128, 0.96))

	# 1. FM3 Category Header with [L1] ... [R1] tabs
	_draw_silver_header(c, Rect2(2, 2, sz.x - 4, 24))
	var tab_titles := ["Equip Loadout", "Core Skills", "Product List"]
	UiTheme.draw_shadow_text(c, Vector2(8, 18), "[L1]", 10, Color("#E2E8F0"))
	var t_str: String = tab_titles[tab_mode]
	UiTheme.draw_shadow_text(c, Vector2(sz.x * 0.5 - float(t_str.length()) * 3.6, 18), t_str, 12, Color("#FFF0B3"))
	UiTheme.draw_shadow_text(c, Vector2(sz.x - 38, 18), "[R1]", 10, Color("#E2E8F0"))

	# 2. Sub-column header ("Name" | "Equipped / Price")
	c.draw_rect(Rect2(2, 26, sz.x - 4, 18), Color("#253344"))
	c.draw_line(Vector2(2, 44), Vector2(sz.x - 2, 44), Color("#64748B"), 1.0)
	var r_hdr := "Equipped" if tab_mode == 0 else ("Rate" if tab_mode == 1 else "Price")
	UiTheme.draw_shadow_text(c, Vector2(18, 39), "Name", 10, Color("#CBD5E1"))
	UiTheme.draw_shadow_text(c, Vector2(sz.x - 12 - float(r_hdr.length()) * 6.5, 39), r_hdr, 10, Color("#CBD5E1"))

	# 3. Rows + Left-Edge FM3 Scrollbar
	var p := _current_pilot()
	var rows: Array[Dictionary] = _build_list_rows(p)
	var total := rows.size()
	var win_sz := 8
	var s0 := clampi(row_idx - 3, 0, maxi(0, total - win_sz))
	var s1 := mini(total, s0 + win_sz)

	# Scrollbar track on left edge (exact FM3 style!)
	var sb_rect := Rect2(4, 47, 8, 186)
	c.draw_rect(sb_rect, Color("#182230"))
	c.draw_rect(sb_rect, Color("#475569"), false, 1.0)
	if total > 0:
		var thumb_h := clampf(sb_rect.size.y * float(mini(win_sz, total)) / float(total), 20.0, sb_rect.size.y - 4.0)
		var max_s := maxf(1.0, float(total - win_sz))
		var thumb_y := sb_rect.position.y + 2.0 + (sb_rect.size.y - thumb_h - 4.0) * (float(s0) / max_s)
		c.draw_rect(Rect2(sb_rect.position.x + 1.5, thumb_y, 5, thumb_h), Color("#94A3B8"))

	var ry := 47.0
	var row_h := 23.0
	for i in range(s0, s1):
		var it: Dictionary = rows[i]
		var is_sel := (i == row_idx)
		var rr := Rect2(14, ry, sz.x - 18, row_h - 1.0)
		if is_sel:
			_draw_teal_selection(c, rr)
		elif (i - s0) % 2 == 1:
			c.draw_rect(rr, Color(0.08, 0.12, 0.18, 0.55))

		var name_col := Color("#FFF0B3") if is_sel else Color(it.get("col", Color("#E2E8F0")))
		var left_txt := String(it["left"])
		if left_txt.length() > 22:
			left_txt = left_txt.substr(0, 21) + "."
		UiTheme.draw_shadow_text(c, Vector2(20, ry + 15), left_txt, 11, name_col)

		var right_txt := String(it["right"])
		var right_col := Color(it.get("rcol", Color("#F8FAFC")))
		var rw := float(right_txt.length()) * 6.5
		UiTheme.draw_shadow_text(c, Vector2(sz.x - 10 - rw, ry + 15), right_txt, 10, right_col)
		ry += row_h

	# 4. Bottom FM3 Money Footer Bar
	_draw_silver_header(c, Rect2(2, sz.y - 28, sz.x - 4, 26))
	UiTheme.draw_shadow_text(c, Vector2(12, sz.y - 11), "Money", 11, Color("#FDE047"))
	var m_str := "%d BND-C" % GameState.credits
	UiTheme.draw_shadow_text(c, Vector2(sz.x - 12 - float(m_str.length()) * 6.8, sz.y - 11), m_str, 11, Color("#FFFFFF"))


func _build_list_rows(p: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var wpns := CampaignDatabase.get_weapons()
	var ch := GameState.get_pilot_chassis(p)
	var bp := GameState.get_pilot_backpack(p)
	var coat_cat := CampaignDatabase.get_coating_catalog()
	var coat_id := String(p.get("coating", "COMPOSITE"))
	var coat_name := String(coat_cat.get(coat_id, coat_cat["COMPOSITE"])["name"])

	if tab_mode == 0:
		var rw_name := (wpns[String(p["r_wpn"])] as WeaponData).display_name if wpns.has(String(p["r_wpn"])) else "NONE"
		var lw_name := (wpns[String(p["l_wpn"])] as WeaponData).display_name if wpns.has(String(p["l_wpn"])) else "NONE"
		var vals := [
			String(ch["name"]), coat_name, rw_name, lw_name,
			String(p["leg_class"]), String(bp["name"]),
			"ON" if bool(p["shield"]) else "OFF",
			FactionPalette.get_palette_label(String(p["palette"])),
			"%d/%d" % [(p.get("skills", []) as Array).size(), 6 if bool(GameState.story_flags.get("choir_handshake", false)) else 4]
		]
		for i in range(EQUIP_SLOTS.size()):
			var v_str: String = vals[i]
			if v_str.length() > 17:
				v_str = v_str.substr(0, 16) + "."
			out.append({
				"left": String(EQUIP_SLOTS[i]["label"]),
				"right": "< %s >" % v_str if i == row_idx and i < 8 else v_str,
				"col": Color("#E2E8F0"),
				"rcol": Color("#6FFFE9") if i == row_idx else Color("#CBD5E1"),
			})
	elif tab_mode == 1:
		var sk_db := CampaignDatabase.get_skills()
		var cur_sk: Array = p.get("skills", [])
		for sid in SKILL_IDS:
			var sd: SkillData = sk_db[sid]
			var on := sid in cur_sk
			out.append({
				"left": ("[ON] " if on else "[  ] ") + sd.display_name,
				"right": "%d%% %s" % [int(sd.trigger_rate * 100), "OFF" if sd.offensive else "DEF"],
				"col": Color("#6FFFE9") if on else Color("#CBD5E1"),
				"rcol": Color("#FDE047") if sd.offensive else Color("#60A5FA"),
			})
	else:
		var shop := CampaignDatabase.get_shop_catalog()
		for it in shop:
			var kind_s := String(it["kind"])
			var iid_s := String(it["id"])
			var owned := _is_shop_item_owned(kind_s, iid_s)
			var price := int(it["price"])
			var can_buy := GameState.credits >= price
			out.append({
				"left": String(it["name"]),
				"right": "OWNED" if owned else "%d" % price,
				"col": Color("#94A3B8") if owned else Color("#F8FAFC"),
				"rcol": Color("#4ADE80") if owned else (Color("#FDE047") if can_buy else Color("#F87171")),
			})
	return out


func _is_shop_item_owned(kind_s: String, iid_s: String) -> bool:
	return (kind_s == "WEAPON" and iid_s in GameState.weapon_inventory) \
		or (kind_s == "BACKPACK" and iid_s in GameState.backpack_inventory) \
		or (kind_s == "CHASSIS" and iid_s in GameState.body_inventory) \
		or (kind_s == "COATING" and iid_s in GameState.coating_inventory)


func _draw_bay_panel() -> void:
	var c := _bay_canvas
	var sz := c.size
	_draw_fm3_frame(c, Rect2(Vector2.ZERO, sz), Color("#0B1322"))
	# Industrial hangar wall ribs behind pilot & 3D turntable
	for gx in range(16, int(sz.x), 36):
		c.draw_line(Vector2(gx, 2), Vector2(gx, sz.y - 2), Color(0.18, 0.25, 0.36, 0.25), 1.0)
	c.draw_line(Vector2(2, 128), Vector2(sz.x - 2, 128), Color(0.24, 0.34, 0.46, 0.35), 1.0)

	# Crisp brushed-silver frame around Pilot Portrait (left side of bay)
	c.draw_rect(Rect2(8, 8, 96, 112), Color("#475569"), false, 2.0)

	var p := _current_pilot()
	var ch := GameState.get_pilot_chassis(p)
	# Pilot nameplate + [Y] Switch Pilot hint + Weapon Proficiency below portrait
	UiTheme.draw_shadow_text(c, Vector2(8, 138), String(p["pilot"]).to_upper(), 11, Color("#FFF0B3"))
	UiTheme.draw_shadow_text(c, Vector2(8, 154), String(p["callsign"]), 10, Color("#4CE0D2"))
	c.draw_rect(Rect2(8, 162, 96, 18), Color("#1E293B"))
	c.draw_rect(Rect2(8, 162, 96, 18), Color("#64748B"), false, 1.0)
	UiTheme.draw_shadow_text(c, Vector2(14, 175), "[Y] Next Pilot", 9, Color("#FDE047"))

	var prof: Dictionary = p.get("proficiency", {})
	var keys := ["MELEE", "ASSAULT", "RAIL", "MISSILE", "EMP"]
	var short_k := ["MEL", "ASL", "RAL", "MSL", "EMP"]
	UiTheme.draw_shadow_text(c, Vector2(8, 196), "PROFICIENCY:", 9, Color("#94A3B8"))
	for i in range(keys.size()):
		var rk := String(CombatCalculator.get_proficiency_rank(int(prof.get(keys[i], 0)))["letter"])
		var py := 210 + (i / 2) * 14
		var px := 8 + (i % 2) * 50
		UiTheme.draw_shadow_text(c, Vector2(px, py), "%s:%s" % [short_k[i], rk], 9, Color("#6FFFE9") if rk == "S" or rk == "A" else Color("#CBD5E1"))

	# Frame around 3D Wanzer Turntable (right side of bay)
	c.draw_rect(Rect2(109, 7, 198, 226), Color("#64748B"), false, 1.5)
	# FM3 "[L2]  Wanzer Name  [R2]" strip under 3D turntable (exact match to FM3 Screenshots 2 & 3!)
	_draw_silver_header(c, Rect2(109, 236, 198, 22))
	UiTheme.draw_shadow_text(c, Vector2(114, 251), "[L2]", 9, Color("#E2E8F0"))
	var m_name := String(ch["name"])
	if tab_mode == 2:
		var shop := CampaignDatabase.get_shop_catalog()
		var sel: Dictionary = shop[clampi(row_idx, 0, shop.size() - 1)]
		if String(sel["kind"]) == "CHASSIS":
			var ch_cat := CampaignDatabase.get_chassis_catalog()
			m_name = String(ch_cat.get(String(sel["id"]), ch)["name"])
	if m_name.length() > 16:
		m_name = m_name.substr(0, 15) + "."
	UiTheme.draw_shadow_text(c, Vector2(208 - float(m_name.length()) * 3.3, 251), m_name, 10, Color("#FFFFFF"))
	UiTheme.draw_shadow_text(c, Vector2(278, 251), "[R2]", 9, Color("#E2E8F0"))


func _draw_mid_strip() -> void:
	var c := _mid_canvas
	var sz := c.size
	c.draw_rect(Rect2(Vector2.ZERO, sz), Color("#0C1524"))
	c.draw_rect(Rect2(Vector2.ZERO, sz), Color("#475569"), false, 1.0)

	var p := _current_pilot()
	var w := GameState.calc_loadout_weight(p)
	var out := GameState.calc_effective_output(p)
	var rem := out - w
	var is_light := float(w) <= float(out) * 0.85
	var rem_col := Color("#4ADE80") if is_light else (Color("#FDE047") if rem >= 0 else Color("#F87171"))
	var light_tag := " [LIGHT +1AP]" if is_light else (" [OVERWEIGHT!]" if rem < 0 else "")

	UiTheme.draw_shadow_text(c, Vector2(10, 16), "Remaining Output:", 11, Color("#E2E8F0"))
	UiTheme.draw_shadow_text(c, Vector2(142, 16), "%+d%s" % [rem, light_tag], 11, rem_col)

	var ap_val := GameState.calc_effective_max_ap(p)
	var coat_id := String(p.get("coating", "COMPOSITE"))
	var coat_cat := CampaignDatabase.get_coating_catalog()
	var coat_n := String(coat_cat.get(coat_id, coat_cat["COMPOSITE"])["name"])
	var right_info := "Wt: %d/%d   AP: %d   Coat: %s" % [w, out, ap_val, coat_n]
	UiTheme.draw_shadow_text(c, Vector2(sz.x - 10 - float(right_info.length()) * 6.5, 16), right_info, 10, Color("#CBD5E1"))


func _draw_stat_table() -> void:
	var c := _stat_canvas
	var sz := c.size
	_draw_fm3_frame(c, Rect2(Vector2.ZERO, sz), Color("#0D1524"))

	# Top brushed-silver 4-column table header (exact match to FM3 Screenshots 2 & 3!)
	_draw_silver_header(c, Rect2(2, 2, sz.x - 4, 24))

	var p := _current_pilot()
	var sim := p
	var info_line := notice
	var is_wpn_view := false
	var cur_wpn: WeaponData = null
	var cmp_wpn: WeaponData = null
	var wpns := CampaignDatabase.get_weapons()

	if tab_mode == 0:
		if row_idx == 2 or row_idx == 3:
			is_wpn_view = true
			var fid := "r_wpn" if row_idx == 2 else "l_wpn"
			cur_wpn = wpns.get(String(p[fid]), null)
			cmp_wpn = cur_wpn
			info_line = notice
		elif row_idx == 0:
			info_line = "Hull: " + String(GameState.get_pilot_chassis(p)["desc"])
		elif row_idx == 1:
			var cc := CampaignDatabase.get_coating_catalog()
			info_line = "Coating: " + String(cc.get(String(p.get("coating", "COMPOSITE")), cc["COMPOSITE"])["desc"])
		elif row_idx == 5:
			info_line = "Pack: " + String(GameState.get_pilot_backpack(p)["desc"])
		elif row_idx == 7:
			info_line = "Paint Shop: 14 Brunei & tactical liveries live on 3D turntable & battle!"
	elif tab_mode == 1:
		var sk_db := CampaignDatabase.get_skills()
		var sd: SkillData = sk_db[SKILL_IDS[clampi(row_idx, 0, SKILL_IDS.size() - 1)]]
		info_line = "Skill Effect: %s  (WAWAS5 unlocks 6 slots)" % sd.description
	else:
		var shop := CampaignDatabase.get_shop_catalog()
		var sel: Dictionary = shop[clampi(row_idx, 0, shop.size() - 1)]
		info_line = "Bengkel Ayer: " + String(sel["desc"])
		sim = _build_preview_pilot_for_shop(p, sel)
		if String(sel["kind"]) == "WEAPON":
			is_wpn_view = true
			cur_wpn = wpns.get(String(p["r_wpn"]), null)
			cmp_wpn = wpns.get(String(sel["id"]), null)

	var cols_x: Array[float] = [16.0, 168.0, 326.0, 480.0]
	var headers: Array[String] = []
	var vals: Array[String] = []
	var deltas: Array[int] = []
	var invert_good: Array[bool] = [false, true, false, false] # Lower weight is good (green)!

	if is_wpn_view and cur_wpn != null and cmp_wpn != null:
		headers = ["Power (xHit)", "Weight", "Range / AP", "Acc / Eject"]
		var cur_pow := cur_wpn.power_per_hit * cur_wpn.hits
		var cmp_pow := cmp_wpn.power_per_hit * cmp_wpn.hits
		vals = [
			"%dx%d (%d)" % [cmp_wpn.power_per_hit, cmp_wpn.hits, cmp_pow],
			"%d" % cmp_wpn.weight,
			"%d-%d / %dAP" % [cmp_wpn.min_range, cmp_wpn.max_range, cmp_wpn.ap_cost],
			"%d%% / %d%%" % [cmp_wpn.accuracy, int(cmp_wpn.eject_bonus * 100.0)]
		]
		deltas = [cmp_pow - cur_pow, cmp_wpn.weight - cur_wpn.weight, cur_wpn.ap_cost - cmp_wpn.ap_cost, cmp_wpn.accuracy - cur_wpn.accuracy]
	else:
		headers = ["Body HP", "Weight", "Output / Arm", "Hex / Evade"]
		var cur_w := GameState.calc_loadout_weight(p)
		var sim_w := GameState.calc_loadout_weight(sim)
		var cur_o := GameState.calc_effective_output(p)
		var sim_o := GameState.calc_effective_output(sim)
		vals = [
			"%d" % int(sim["body_hp"]),
			"%d" % sim_w,
			"%d / %d" % [sim_o, int(sim["armor"])],
			"%d / %d%%" % [int(sim.get("hex_shield", 0)), int(sim["evade"])]
		]
		deltas = [
			int(sim["body_hp"]) - int(p["body_hp"]),
			sim_w - cur_w,
			(sim_o - cur_o) if sim_o != cur_o else (int(sim["armor"]) - int(p["armor"])),
			(int(sim.get("hex_shield", 0)) - int(p.get("hex_shield", 0))) if int(sim.get("hex_shield", 0)) != int(p.get("hex_shield", 0)) else (int(sim["evade"]) - int(p["evade"]))
		]

	for i in range(4):
		UiTheme.draw_shadow_text(c, Vector2(cols_x[i], 18), headers[i], 11, Color("#FFFFFF"))
		UiTheme.draw_shadow_text(c, Vector2(cols_x[i], 48), vals[i], 13, Color("#F8FAFC"))
		var d := deltas[i]
		var d_col := Color("#94A3B8")
		var d_txt := "(  0 )"
		if d != 0:
			var good := (d < 0) if invert_good[i] else (d > 0)
			d_col = Color("#4ADE80") if good else Color("#F87171")
			var arrow := "▲" if d > 0 else "▼"
			d_txt = "(%s %+d)" % [arrow, d]
		UiTheme.draw_shadow_text(c, Vector2(cols_x[i], 70), d_txt, 11, d_col)

	# Bottom divider & description/notice footer
	c.draw_line(Vector2(6, 84), Vector2(sz.x - 6, 84), Color("#334155"), 1.0)
	if info_line.length() > 84:
		info_line = info_line.substr(0, 83) + "."
	UiTheme.draw_shadow_text(c, Vector2(12, 105), info_line, 10, Color("#FEF08A"))


func _draw_buy_modal() -> void:
	if not buy_modal_open or buy_modal_item.is_empty():
		return
	var c := _modal_canvas
	var sz := c.size
	# Drop shadow behind FM3 modal
	c.draw_rect(Rect2(Vector2(5, 5), sz), Color(0, 0, 0, 0.58))
	_draw_fm3_frame(c, Rect2(Vector2.ZERO, sz), Color("#111B2B"))
	_draw_silver_header(c, Rect2(2, 2, sz.x - 4, 24))
	UiTheme.draw_shadow_text(c, Vector2(sz.x * 0.5 - 18, 18), "Buy?", 12, Color("#FFFFFF"))

	var opts := ["Buy and equip", "Buy and stock"]
	for i in range(2):
		var rr := Rect2(8, 34 + i * 28, sz.x - 16, 25)
		if i == buy_modal_idx:
			_draw_teal_selection(c, rr)
		else:
			c.draw_rect(rr, Color("#182436"))
		UiTheme.draw_shadow_text(c, Vector2(20, rr.position.y + 17), opts[i], 12, Color("#FFF0B3") if i == buy_modal_idx else Color("#CBD5E1"))

	c.draw_line(Vector2(8, 98), Vector2(sz.x - 8, 98), Color("#64748B"), 1.0)
	var nm := String(buy_modal_item.get("name", ""))
	var price := int(buy_modal_item.get("price", 0))
	UiTheme.draw_shadow_text(c, Vector2(14, 120), nm, 11, Color("#6FFFE9"))
	UiTheme.draw_shadow_text(c, Vector2(14, 140), "Price: %d BND-C" % price, 10, Color("#FDE047"))

	_draw_silver_header(c, Rect2(2, sz.y - 26, sz.x - 4, 24))
	UiTheme.draw_shadow_text(c, Vector2(12, sz.y - 10), "After Buy", 10, Color("#FDE047"))
	var rem_txt := "%d BND-C" % (GameState.credits - price)
	UiTheme.draw_shadow_text(c, Vector2(sz.x - 12 - float(rem_txt.length()) * 6.5, sz.y - 10), rem_txt, 10, Color("#FFFFFF"))


func _input(event: InputEvent) -> void:
	if buy_modal_open:
		if event.is_action_pressed("move_up") or event.is_action_pressed("move_down"):
			buy_modal_idx = 1 - buy_modal_idx
			AudioMgr.play_ui("sfx_ui_cursor")
			_refresh()
		elif event.is_action_pressed("btn_b"):
			buy_modal_open = false
			AudioMgr.play_ui("sfx_ui_cancel")
			_refresh()
		elif event.is_action_pressed("btn_a"):
			var it := buy_modal_item
			var equip_now := (buy_modal_idx == 0)
			buy_modal_open = false
			_complete_shop_purchase(it, equip_now)
		return

	if event.is_action_pressed("btn_b"):
		AudioMgr.play_ui("sfx_ui_cancel")
		SceneRouter.goto("hub")
		return
	if event.is_action_pressed("btn_l2"):
		if _turntable_3d != null:
			_turntable_3d.rotate_manual(-36.0)
		AudioMgr.play_ui("sfx_ui_cursor")
		return
	if event.is_action_pressed("btn_r2"):
		if _turntable_3d != null:
			_turntable_3d.rotate_manual(36.0)
		AudioMgr.play_ui("sfx_ui_cursor")
		return
	if event.is_action_pressed("btn_l1") or event.is_action_pressed("btn_r1"):
		var step := 1 if event.is_action_pressed("btn_r1") else -1
		tab_mode = (tab_mode + step + 3) % 3
		row_idx = 0
		AudioMgr.play_ui("sfx_ui_tab")
		_refresh()
		return
	if event.is_action_pressed("btn_y"):
		pilot_idx = (pilot_idx + 1) % GameState.unlocked_pilots.size()
		AudioMgr.play_ui("sfx_ui_tab")
		_refresh()
		return

	if tab_mode == 0:
		if event.is_action_pressed("move_up"):
			row_idx = (row_idx - 1 + EQUIP_SLOTS.size()) % EQUIP_SLOTS.size()
			AudioMgr.play_ui("sfx_ui_cursor")
			_refresh()
		elif event.is_action_pressed("move_down"):
			row_idx = (row_idx + 1) % EQUIP_SLOTS.size()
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
			_request_buy_shop_item(shop[row_idx])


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
		{"name": "SNIPER", "r": ["pelantar_nova", "rimba_rail", "helang_r35", "itp35"], "l": ["bayusmg", "vkeris", "sg12"], "leg": "BIPED", "lkey": "legs_biped", "bp": "bp_reactor", "sh": false},
		{"name": "SUPPORT", "r": ["gema_zero", "petir_ex", "petir01", "itp35"], "l": ["bayusmg", "vkeris", "sg12"], "leg": "HOVER", "lkey": "legs_hover", "bp": "bp_repair", "sh": false},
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
		for k in backup.keys():
			p[k] = backup[k]
		notice = "OVERWEIGHT! Exceeds Output (%d). Equip Pelantar-HV Pack or Tune Reactor!" % GameState.calc_effective_output(p)
		AudioMgr.play_ui("sfx_ui_error")
	else:
		notice = "Part mounted cleanly!"
		AudioMgr.play_sfx("sfx_hangar_equip")
	_refresh()


func _request_buy_shop_item(it: Dictionary) -> void:
	var price: int = int(it["price"])
	var kind := String(it["kind"])
	var iid := String(it["id"])
	if _is_shop_item_owned(kind, iid):
		notice = "Already owned in Hangar inventory!"
		AudioMgr.play_ui("sfx_ui_error")
		_refresh()
		return
	if GameState.credits < price:
		notice = "Insufficient BND-C (Need %d)!" % price
		AudioMgr.play_ui("sfx_ui_error")
		_refresh()
		return
	if kind == "UPGRADE":
		_complete_shop_purchase(it, true)
		return
	# Open FM3 "Buy and equip" / "Buy and stock" confirmation dialog!
	buy_modal_item = it
	buy_modal_idx = 0
	buy_modal_open = true
	AudioMgr.play_ui("sfx_ui_confirm")
	_refresh()


func _complete_shop_purchase(it: Dictionary, equip_now: bool) -> void:
	var price: int = int(it["price"])
	var kind := String(it["kind"])
	var iid := String(it["id"])
	if GameState.credits < price:
		notice = "Insufficient BND-C!"
		AudioMgr.play_ui("sfx_ui_error")
		_refresh()
		return

	GameState.credits -= price
	var p := _current_pilot()
	var backup := p.duplicate(true)
	var equipped_msg := ""

	if kind == "WEAPON":
		if not (iid in GameState.weapon_inventory):
			GameState.weapon_inventory.append(iid)
		if equip_now:
			p["r_wpn"] = iid
	elif kind == "BACKPACK":
		if not (iid in GameState.backpack_inventory):
			GameState.backpack_inventory.append(iid)
		if equip_now:
			p["backpack"] = iid
	elif kind == "CHASSIS":
		GameState.unlock_chassis(iid)
		if equip_now:
			GameState.apply_chassis_to_pilot(p, iid)
	elif kind == "COATING":
		GameState.unlock_coating(iid)
		if equip_now:
			p["coating"] = iid
	elif kind == "LEGS":
		if not (iid in GameState.leg_inventory):
			GameState.leg_inventory.append(iid)
		if equip_now:
			if iid == "legs_hover":
				p["leg_class"] = "HOVER"; p["legs_key"] = "legs_hover"; p["evade"] = 22
			elif iid == "legs_heavy":
				p["leg_class"] = "HEAVY"; p["legs_key"] = "legs_heavy"; p["evade"] = 8
			else:
				p["leg_class"] = "BIPED"; p["legs_key"] = "legs_biped"; p["evade"] = 14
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

	if kind != "UPGRADE":
		if equip_now:
			if GameState.calc_loadout_weight(p) > GameState.calc_effective_output(p):
				for k in backup.keys():
					p[k] = backup[k]
				equipped_msg = " (Too heavy right now: stored in Stock!)"
			else:
				equipped_msg = " & equipped on %s!" % String(p["callsign"])
		else:
			equipped_msg = " (stored in Hangar Stock!)"
		notice = "Purchased %s%s" % [String(it["name"]), equipped_msg]

	AudioMgr.play_ui("sfx_bnet_unlock")
	_refresh()
