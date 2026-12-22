class_name UiTheme
extends RefCounted
## Shared v2.0.0 Zero-VRAM Mecha Tactical Chrome Library for 640x480 H700 Screens.
## Upgrades flat panels into beveled, corner-bracketed, scanlined PS1/FM3 HUD chrome.

const BG_DEEP: Color = Color("#080E1A")
const BG_PANEL: Color = Color(0.055, 0.092, 0.160, 0.94)
const GOLD: Color = Color("#E6B84C")
const GOLD_HI: Color = Color("#FFF0B3")
const CYAN: Color = Color("#4CE0D2")
const CYAN_HI: Color = Color("#6FFFE9")
const CRIMSON: Color = Color("#E63946")
const AMBER: Color = Color("#F4A261")
const VIOLET: Color = Color("#A855F7")
const TEXT_MAIN: Color = Color("#F1F5F9")
const TEXT_DIM: Color = Color("#94A3B8")

static var _fm3_font: Font = null


static func get_font() -> Font:
	if _fm3_font == null:
		if ResourceLoader.exists("res://assets/fonts/fm3_mono.ttf"):
			_fm3_font = load("res://assets/fonts/fm3_mono.ttf")
		if _fm3_font == null:
			_fm3_font = ThemeDB.fallback_font
	return _fm3_font


static func make_panel(pos: Vector2, sz: Vector2, accent: Color = GOLD, header_tag: String = "", bg_alpha: float = 0.94) -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(0.048, 0.082, 0.148, bg_alpha)
	r.position = pos
	r.size = sz

	var chrome := Control.new()
	chrome.size = sz
	chrome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tag := header_tag
	chrome.draw.connect(func() -> void:
		var w := sz.x
		var h := sz.y
		# Subtle top metallic sheen + recessed lower shadow
		chrome.draw_rect(Rect2(1, 1, w - 2, minf(18.0, h * 0.25)), Color(accent.r, accent.g, accent.b, 0.07))
		# Crisp subtle tactical scanlines (1px every 4px)
		var sy := 3.0
		while sy < h - 2.0:
			chrome.draw_line(Vector2(2, sy), Vector2(w - 2, sy), Color(0.0, 0.0, 0.0, 0.11), 1.0)
			sy += 4.0
		# Recessed inner bevel + main border
		chrome.draw_rect(Rect2(0.5, 0.5, w - 1.0, h - 1.0), Color(accent.r, accent.g, accent.b, 0.72), false, 1.0)
		chrome.draw_rect(Rect2(2.5, 2.5, w - 5.0, h - 5.0), Color(0.02, 0.04, 0.08, 0.85), false, 1.0)
		# Crisp glowing L-shaped mecha corner brackets (8px arms)
		var hi := accent.lightened(0.35)
		var arm := minf(9.0, minf(w, h) * 0.22)
		# Top-Left
		chrome.draw_rect(Rect2(0, 0, arm, 2), hi)
		chrome.draw_rect(Rect2(0, 0, 2, arm), hi)
		# Top-Right
		chrome.draw_rect(Rect2(w - arm, 0, arm, 2), hi)
		chrome.draw_rect(Rect2(w - 2, 0, 2, arm), hi)
		# Bottom-Left
		chrome.draw_rect(Rect2(0, h - 2, arm, 2), hi)
		chrome.draw_rect(Rect2(0, h - arm, 2, arm), hi)
		# Bottom-Right
		chrome.draw_rect(Rect2(w - arm, h - 2, arm, 2), hi)
		chrome.draw_rect(Rect2(w - 2, h - arm, 2, arm), hi)
		# Optional header ribbon accent strip
		if not tag.is_empty():
			chrome.draw_rect(Rect2(3, 3, w - 6, 14), Color(accent.r, accent.g, accent.b, 0.16))
			chrome.draw_rect(Rect2(3, 3, 3, 14), hi)
			chrome.draw_line(Vector2(3, 17), Vector2(w - 3, 17), Color(accent.r, accent.g, accent.b, 0.45), 1.0)
	)
	r.add_child(chrome)

	if not header_tag.is_empty():
		var hl := Label.new()
		hl.text = header_tag
		hl.position = Vector2(10, 3)
		hl.size = Vector2(sz.x - 16, 14)
		hl.add_theme_color_override("font_color", accent.lightened(0.28))
		hl.add_theme_font_size_override("font_size", 9)
		r.add_child(hl)

	return r


static func make_top_bar(parent: Node, height: float = 28.0, accent: Color = GOLD) -> ColorRect:
	var bar := ColorRect.new()
	bar.color = Color(0.055, 0.095, 0.175, 0.96)
	bar.size = Vector2(640, height)
	parent.add_child(bar)
	var deco := Control.new()
	deco.size = Vector2(640, height)
	deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deco.draw.connect(func() -> void:
		deco.draw_rect(Rect2(0, 0, 640, 2), Color(accent.r, accent.g, accent.b, 0.30))
		deco.draw_rect(Rect2(0, height - 2, 640, 2), accent)
		deco.draw_rect(Rect2(0, 0, 5, height), accent)
		deco.draw_rect(Rect2(635, 0, 5, height), CYAN)
		deco.draw_rect(Rect2(8, height - 4, 42, 2), accent.lightened(0.35))
		deco.draw_rect(Rect2(590, height - 4, 42, 2), CYAN_HI)
	)
	bar.add_child(deco)
	return bar


static func make_footer_bar(parent: Node, y_pos: float = 456.0, height: float = 24.0) -> ColorRect:
	var foot := ColorRect.new()
	foot.color = Color(0.032, 0.055, 0.102, 0.98)
	foot.position = Vector2(0, y_pos)
	foot.size = Vector2(640, height)
	parent.add_child(foot)
	var deco := Control.new()
	deco.size = Vector2(640, height)
	deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deco.draw.connect(func() -> void:
		deco.draw_rect(Rect2(0, 0, 640, 1), Color(0.30, 0.88, 0.82, 0.65))
		deco.draw_rect(Rect2(0, 0, 4, height), GOLD)
		deco.draw_rect(Rect2(636, 0, 4, height), CYAN)
	)
	foot.add_child(deco)
	return foot


static func make_highlight_bar(parent: Node, pos: Vector2, sz: Vector2, accent: Color = CYAN) -> ColorRect:
	var hl := ColorRect.new()
	hl.color = Color(accent.r, accent.g, accent.b, 0.18)
	hl.position = pos
	hl.size = sz
	var pip := ColorRect.new()
	pip.color = accent.lightened(0.25)
	pip.size = Vector2(3, sz.y)
	hl.add_child(pip)
	var top_l := ColorRect.new()
	top_l.color = Color(accent.r, accent.g, accent.b, 0.45)
	top_l.size = Vector2(sz.x, 1)
	hl.add_child(top_l)
	var bot_l := ColorRect.new()
	bot_l.color = Color(accent.r, accent.g, accent.b, 0.45)
	bot_l.position = Vector2(0, sz.y - 1)
	bot_l.size = Vector2(sz.x, 1)
	hl.add_child(bot_l)
	parent.add_child(hl)
	return hl


static func draw_meter(canvas: CanvasItem, rect: Rect2, ratio: float, fill_col: Color, segments: int = 0) -> void:
	var r := clampf(ratio, 0.0, 1.0)
	canvas.draw_rect(rect, Color(0.03, 0.06, 0.11, 0.95))
	canvas.draw_rect(rect, Color(0.25, 0.38, 0.52, 0.80), false, 1.0)
	var inner_w := (rect.size.x - 2.0) * r
	if inner_w > 0.5:
		canvas.draw_rect(Rect2(rect.position + Vector2(1, 1), Vector2(inner_w, rect.size.y - 2.0)), fill_col)
		# Crisp 1px top specular highlight
		canvas.draw_rect(Rect2(rect.position + Vector2(1, 1), Vector2(inner_w, 1.0)), fill_col.lightened(0.38))
	if segments > 1:
		var step := rect.size.x / float(segments)
		for i in range(1, segments):
			var sx := rect.position.x + roundf(step * float(i))
			canvas.draw_line(Vector2(sx, rect.position.y + 1), Vector2(sx, rect.position.y + rect.size.y - 1), Color(0.03, 0.06, 0.11, 0.90), 1.0)


static func glyph_width(glyph_id: String) -> float:
	match glyph_id:
		"A", "B", "X", "Y": return 14.0
		"DPAD", "DPAD_LR": return 15.0
		"L1", "R1", "L2", "R2": return 19.0
		"START": return 34.0
		"SELECT": return 36.0
		"HOLD": return 28.0
		_: return maxf(18.0, float(glyph_id.length()) * 6.5 + 6.0)


static func draw_button_glyph(canvas: CanvasItem, left_mid: Vector2, glyph_id: String) -> void:
	var font: Font = get_font()
	match glyph_id:
		"A", "B", "X", "Y":
			var fill := Color("#22C55E") if glyph_id == "A" else (Color("#E63946") if glyph_id == "B" else (Color("#3B82F6") if glyph_id == "X" else Color("#E6B84C")))
			var center := left_mid + Vector2(7.0, 0.0)
			canvas.draw_circle(center, 6.5, Color("#060B14"))
			canvas.draw_circle(center, 5.5, fill)
			canvas.draw_arc(center, 5.5, -PI * 0.85, -PI * 0.15, 8, fill.lightened(0.45), 1.2)
			var tc := Color("#080E1A") if glyph_id == "Y" else Color("#FFFFFF")
			canvas.draw_string(font, center + Vector2(-3.2, 3.5), glyph_id, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, tc)
		"DPAD", "DPAD_LR":
			var c := left_mid + Vector2(7.5, 0.0)
			# Crisp handheld D-Pad cross silhouette
			canvas.draw_rect(Rect2(c + Vector2(-6.5, -2.5), Vector2(13, 5)), Color("#060B14"))
			canvas.draw_rect(Rect2(c + Vector2(-2.5, -6.5), Vector2(5, 13)), Color("#060B14"))
			var arm_col := Color("#CBD5E1")
			var dim_col := Color("#475569")
			canvas.draw_rect(Rect2(c + Vector2(-5.5, -1.5), Vector2(11, 3)), arm_col)
			canvas.draw_rect(Rect2(c + Vector2(-1.5, -5.5), Vector2(3, 11)), dim_col if glyph_id == "DPAD_LR" else arm_col)
			canvas.draw_rect(Rect2(c + Vector2(-1, -1), Vector2(2, 2)), Color("#1E293B"))
		"L1", "R1", "L2", "R2":
			var r := Rect2(left_mid + Vector2(0, -5.5), Vector2(19, 11))
			canvas.draw_rect(r, Color("#1E293B") if glyph_id.ends_with("1") else Color("#172554"))
			canvas.draw_rect(Rect2(r.position, Vector2(r.size.x, 2)), Color("#64748B") if glyph_id.ends_with("1") else CYAN)
			canvas.draw_rect(r, Color("#94A3B8") if glyph_id.ends_with("1") else CYAN_HI, false, 1.0)
			canvas.draw_string(font, r.position + Vector2(3.0, 8.5), glyph_id, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#F8FAFC"))
		"START", "SELECT", "HOLD":
			var w := glyph_width(glyph_id)
			var r := Rect2(left_mid + Vector2(0, -5.5), Vector2(w, 11))
			var edge := GOLD if glyph_id == "START" else (CYAN if glyph_id == "SELECT" else AMBER)
			canvas.draw_rect(r, Color("#122036"))
			canvas.draw_rect(r, edge, false, 1.0)
			var txt := "SEL" if glyph_id == "SELECT" else glyph_id
			var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
			canvas.draw_string(font, r.position + Vector2((w - tw) * 0.5, 8.2), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, edge.lightened(0.25))
		_:
			var w := glyph_width(glyph_id)
			var r := Rect2(left_mid + Vector2(0, -5.5), Vector2(w, 11))
			canvas.draw_rect(r, Color("#1E293B"))
			canvas.draw_rect(r, Color("#64748B"), false, 1.0)
			canvas.draw_string(font, r.position + Vector2(3, 8.2), glyph_id, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, TEXT_MAIN)


static func draw_icon(canvas: CanvasItem, pos: Vector2, icon_id: String, col: Color = TEXT_MAIN) -> void:
	# Crisp 10x10 pixel-art tactical icons (Weapons, Actions, Weather, Telemetry)
	var x := pos.x
	var y := pos.y
	match icon_id:
		"MELEE": # Wavy Malay Vibro-Keris diagonal blade
			canvas.draw_line(Vector2(x + 1, y + 8), Vector2(x + 3, y + 6), GOLD, 2.0)
			canvas.draw_polyline(PackedVector2Array([
				Vector2(x + 3, y + 6), Vector2(x + 5, y + 5), Vector2(x + 6, y + 3), Vector2(x + 9, y + 1)
			]), col, 2.0)
			canvas.draw_rect(Rect2(x + 2, y + 5, 2, 2), GOLD_HI)
		"ASSAULT": # Tactical rifle silhouette
			canvas.draw_rect(Rect2(x + 1, y + 4, 7, 2.5), col)
			canvas.draw_rect(Rect2(x + 7, y + 4.5, 2.5, 1.5), GOLD)
			canvas.draw_rect(Rect2(x + 3, y + 6.5, 1.8, 2.5), col.darkened(0.25))
			canvas.draw_rect(Rect2(x + 3, y + 2.5, 3, 1.2), CYAN)
		"RAIL": # Long twin-rail accelerator + cyan bolt
			canvas.draw_line(Vector2(x + 1, y + 3), Vector2(x + 9, y + 3), col, 1.5)
			canvas.draw_line(Vector2(x + 1, y + 7), Vector2(x + 9, y + 7), col, 1.5)
			canvas.draw_line(Vector2(x + 1, y + 5), Vector2(x + 9, y + 5), CYAN_HI, 1.5)
		"MISSILE": # Twin angled warhead pod
			canvas.draw_rect(Rect2(x + 1, y + 2, 3, 6), col)
			canvas.draw_rect(Rect2(x + 5, y + 2, 3, 6), col)
			canvas.draw_rect(Rect2(x + 1.5, y + 1, 2, 2), CRIMSON)
			canvas.draw_rect(Rect2(x + 5.5, y + 1, 2, 2), CRIMSON)
		"EMP": # Electric lightning bolt
			canvas.draw_polyline(PackedVector2Array([
				Vector2(x + 6, y + 1), Vector2(x + 3, y + 5), Vector2(x + 6, y + 5), Vector2(x + 4, y + 9)
			]), CYAN_HI, 1.8)
		"PIPELINE": # Explosive flame burst
			canvas.draw_colored_polygon(PackedVector2Array([
				Vector2(x + 5, y + 1), Vector2(x + 8, y + 5), Vector2(x + 7, y + 9),
				Vector2(x + 3, y + 9), Vector2(x + 2, y + 5)
			]), Color("#FF6B35"))
			canvas.draw_rect(Rect2(x + 4, y + 5, 2, 3), GOLD_HI)
		"CAPTURE": # Salvage claw hook
			canvas.draw_polyline(PackedVector2Array([
				Vector2(x + 5, y + 1), Vector2(x + 5, y + 4), Vector2(x + 2, y + 6), Vector2(x + 3, y + 9)
			]), GOLD, 1.6)
			canvas.draw_polyline(PackedVector2Array([
				Vector2(x + 5, y + 4), Vector2(x + 8, y + 6), Vector2(x + 7, y + 9)
			]), GOLD, 1.6)
		"HIJACK": # Remote override key / link pulse
			canvas.draw_circle(Vector2(x + 3.5, y + 5), 2.5, CYAN)
			canvas.draw_line(Vector2(x + 5.5, y + 5), Vector2(x + 9.5, y + 5), CYAN_HI, 1.8)
			canvas.draw_line(Vector2(x + 8, y + 5), Vector2(x + 8, y + 7.5), CYAN_HI, 1.5)
		"SCAVENGE": # Battery energy cell
			canvas.draw_rect(Rect2(x + 2, y + 2, 6, 7), Color("#1E293B"))
			canvas.draw_rect(Rect2(x + 2, y + 2, 6, 7), GOLD, false, 1.0)
			canvas.draw_rect(Rect2(x + 3.5, y + 1, 3, 1.2), GOLD)
			canvas.draw_rect(Rect2(x + 3, y + 4, 4, 4), CYAN_HI)
		"REPAIR": # Nanite medical cross
			canvas.draw_rect(Rect2(x + 4, y + 1.5, 2.2, 7), CYAN_HI)
			canvas.draw_rect(Rect2(x + 1.5, y + 4, 7, 2.2), CYAN_HI)
		"ROTATE": # Compass facing arrow
			canvas.draw_arc(Vector2(x + 5, y + 5), 3.5, 0.3, TAU - 0.5, 10, GOLD, 1.5)
			canvas.draw_rect(Rect2(x + 6.5, y + 2, 2.5, 2.5), GOLD_HI)
		"WAIT", "SHIELD": # Guard shield
			canvas.draw_colored_polygon(PackedVector2Array([
				Vector2(x + 2, y + 2), Vector2(x + 8, y + 2), Vector2(x + 8, y + 6),
				Vector2(x + 5, y + 9), Vector2(x + 2, y + 6)
			]), col)
			canvas.draw_rect(Rect2(x + 4, y + 3.5, 2, 3), GOLD_HI)
		"RAIN": # Cyan raindrops
			canvas.draw_line(Vector2(x + 3, y + 2), Vector2(x + 1.5, y + 6), CYAN, 1.5)
			canvas.draw_line(Vector2(x + 6.5, y + 1.5), Vector2(x + 5, y + 5.5), CYAN_HI, 1.5)
			canvas.draw_line(Vector2(x + 9, y + 4), Vector2(x + 7.5, y + 8.5), CYAN, 1.5)
		"MIST": # Drifting mist bands
			canvas.draw_line(Vector2(x + 1, y + 3), Vector2(x + 8, y + 3), Color("#94A3B8"), 1.5)
			canvas.draw_line(Vector2(x + 2.5, y + 5.5), Vector2(x + 9.5, y + 5.5), Color("#CBD5E1"), 1.5)
			canvas.draw_line(Vector2(x + 1, y + 8), Vector2(x + 7, y + 8), Color("#94A3B8"), 1.5)
		"GALE": # High-speed coastal wind streaks
			canvas.draw_polyline(PackedVector2Array([Vector2(x + 1, y + 3.5), Vector2(x + 7, y + 3.5), Vector2(x + 8.5, y + 2)]), CYAN_HI, 1.5)
			canvas.draw_polyline(PackedVector2Array([Vector2(x + 1, y + 6.5), Vector2(x + 8.5, y + 6.5), Vector2(x + 7, y + 8)]), Color("#94A3B8"), 1.5)
		"CLEAR": # Golden sun crest
			canvas.draw_circle(Vector2(x + 5, y + 5), 2.8, GOLD)
			for ang in [0.0, PI * 0.25, PI * 0.5, PI * 0.75]:
				var d := Vector2(cos(ang), sin(ang))
				canvas.draw_line(Vector2(x + 5, y + 5) + d * 3.8, Vector2(x + 5, y + 5) + d * 4.8, GOLD_HI, 1.2)
				canvas.draw_line(Vector2(x + 5, y + 5) - d * 3.8, Vector2(x + 5, y + 5) - d * 4.8, GOLD_HI, 1.2)
		"FOE": # Red target crosshair
			canvas.draw_arc(Vector2(x + 5, y + 5), 3.5, 0.0, TAU, 10, CRIMSON, 1.3)
			canvas.draw_rect(Rect2(x + 4, y + 4, 2, 2), CRIMSON)
		"MEDAL": # Golden star ribbon
			canvas.draw_colored_polygon(PackedVector2Array([
				Vector2(x + 5, y + 1), Vector2(x + 6.5, y + 4), Vector2(x + 9, y + 4.5),
				Vector2(x + 7, y + 6.5), Vector2(x + 7.5, y + 9), Vector2(x + 5, y + 7.5),
				Vector2(x + 2.5, y + 9), Vector2(x + 3, y + 6.5), Vector2(x + 1, y + 4.5), Vector2(x + 3.5, y + 4)
			]), GOLD)


# =========================================================================
# FRONT MISSION 3 (PS1) AUTHENTIC HUD PRIMITIVES (v2.2.0)
# =========================================================================

static func draw_shadow_text(canvas: CanvasItem, pos: Vector2, txt: String, fsize: int, col: Color = TEXT_MAIN, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, width: float = -1.0) -> void:
	var f: Font = get_font()
	canvas.draw_string(f, pos + Vector2(1, 1), txt, align, width, fsize, Color(0.0, 0.0, 0.0, 0.94))
	canvas.draw_string(f, pos + Vector2(-1, 1), txt, align, width, fsize, Color(0.0, 0.0, 0.0, 0.78))
	canvas.draw_string(f, pos, txt, align, width, fsize, col)


static func make_fm3_silver_bar(pos: Vector2, sz: Vector2, bg_alpha: float = 0.84) -> ColorRect:
	# Authentic FM3 dark-charcoal translucent bar with double brushed-silver bevel frame
	var r := ColorRect.new()
	r.color = Color(0.055, 0.068, 0.095, bg_alpha)
	r.position = pos
	r.size = sz
	var deco := Control.new()
	deco.size = sz
	deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deco.draw.connect(func() -> void:
		var w := deco.size.x
		var h := deco.size.y
		deco.draw_rect(Rect2(0.5, 0.5, w - 1.0, h - 1.0), Color("#CBD5E1"), false, 1.5)
		deco.draw_rect(Rect2(2.5, 2.5, w - 5.0, h - 5.0), Color("#475569"), false, 1.0)
		deco.draw_line(Vector2(2, 1.5), Vector2(w - 2, 1.5), Color("#F8FAFC"), 1.0)
	)
	r.add_child(deco)
	return r


static func make_fm3_panel(pos: Vector2, sz: Vector2, header_title: String = "", accent: Color = GOLD, bg_alpha: float = 0.92) -> ColorRect:
	# Cohesive FM3 v3.0 Brushed-Silver Window Frame (metallic silver title bar + double silver bevel)
	var r := ColorRect.new()
	r.color = Color(0.048, 0.065, 0.105, bg_alpha)
	r.position = pos
	r.size = sz
	var has_hdr := not header_title.is_empty()
	var deco := Control.new()
	deco.size = sz
	deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deco.draw.connect(func() -> void:
		var w := deco.size.x
		var h := deco.size.y
		# Subtle dark scanlines
		var sy := 22.0 if has_hdr else 4.0
		while sy < h - 3.0:
			deco.draw_line(Vector2(3, sy), Vector2(w - 3, sy), Color(0.0, 0.0, 0.0, 0.10), 1.0)
			sy += 4.0
		# Brushed metallic silver header strip
		if has_hdr:
			deco.draw_rect(Rect2(2, 2, w - 4, 17), Color("#334155"))
			deco.draw_rect(Rect2(2, 2, w - 4, 6), Color("#64748B"))
			deco.draw_rect(Rect2(2, 2, 4, 17), accent)
			deco.draw_line(Vector2(2, 19), Vector2(w - 2, 19), Color("#CBD5E1"), 1.0)
		# Crisp FM3 double brushed-silver bevel
		deco.draw_rect(Rect2(0.5, 0.5, w - 1.0, h - 1.0), Color("#CBD5E1"), false, 1.5)
		deco.draw_rect(Rect2(2.5, 2.5, w - 5.0, h - 5.0), Color("#475569"), false, 1.0)
		deco.draw_line(Vector2(2, 1.5), Vector2(w - 2, 1.5), Color("#F8FAFC"), 1.0)
	)
	r.add_child(deco)
	if has_hdr:
		var hl := Label.new()
		hl.text = header_title
		hl.position = Vector2(10, 4)
		hl.size = Vector2(sz.x - 16, 15)
		hl.add_theme_color_override("font_color", Color("#F8FAFC"))
		hl.add_theme_color_override("font_outline_color", Color("#000000"))
		hl.add_theme_constant_override("outline_size", 2)
		hl.add_theme_font_size_override("font_size", 9)
		r.add_child(hl)
	return r


static func draw_fm3_bar(canvas: CanvasItem, pos: Vector2, sz: Vector2, ratio: float, is_enemy: bool = false, mirror_left: bool = false, custom_violet: bool = false, trail_ratio: float = -1.0) -> void:
	# Iconic Front Mission 3 slanted parallelogram gradient HP bar + animated red trailing damage segment
	var r := clampf(ratio, 0.0, 1.0)
	var tr := clampf(trail_ratio, r, 1.0) if trail_ratio > r + 0.005 else r
	var x := pos.x
	var y := pos.y
	var w := sz.x
	var h := sz.y
	var skew := -5.0 if mirror_left else 5.0

	var bg_pts := PackedVector2Array([
		Vector2(x + skew, y),
		Vector2(x + w + skew, y),
		Vector2(x + w, y + h),
		Vector2(x, y + h),
	])
	canvas.draw_colored_polygon(bg_pts, Color(0.04, 0.06, 0.11, 0.88))

	# Iconic FM3 crimson-red trailing damage wedge between current HP (r) and recent HP (tr)!
	if tr > r + 0.005:
		var tx0 := (x + w - w * tr) if mirror_left else (x + w * r)
		var tx1 := (x + w - w * r) if mirror_left else (x + w * tr)
		var trail_pts := PackedVector2Array([
			Vector2(tx0 + skew, y + 1.0),
			Vector2(tx1 + skew, y + 1.0),
			Vector2(tx1, y + h - 1.0),
			Vector2(tx0, y + h - 1.0),
		])
		canvas.draw_colored_polygon(trail_pts, Color("#DC2626"))
		canvas.draw_line(Vector2(tx0 + skew, y + 1.5), Vector2(tx1 + skew, y + 1.5), Color("#FCA5A5"), 1.0)

	# Smooth 10-band horizontal gradient inside parallelogram
	if r > 0.005:
		var c0 := Color("#4C1D95") if custom_violet else (Color("#B91C1C") if is_enemy else Color("#1E3A8A"))
		var c1 := Color("#A855F7") if custom_violet else (Color("#F59E0B") if is_enemy else Color("#06B6D4"))
		var c2 := Color("#E9D5FF") if custom_violet else (Color("#FEF08A") if is_enemy else Color("#A5F3FC"))
		var steps := 10
		var fill_w := w * r
		for s in range(steps):
			var t0 := float(s) / float(steps)
			var t1 := float(s + 1) / float(steps)
			var tm := (t0 + t1) * 0.5
			var seg_col := c0.lerp(c1, tm * 2.0) if tm < 0.5 else c1.lerp(c2, (tm - 0.5) * 2.0)
			var sx0 := (x + w - fill_w * t1) if mirror_left else (x + fill_w * t0)
			var sx1 := (x + w - fill_w * t0) if mirror_left else (x + fill_w * t1)
			var seg_pts := PackedVector2Array([
				Vector2(sx0 + skew, y + 1.0),
				Vector2(sx1 + skew, y + 1.0),
				Vector2(sx1, y + h - 1.0),
				Vector2(sx0, y + h - 1.0),
			])
			canvas.draw_colored_polygon(seg_pts, seg_col)
		# Crisp specular top highlight ribbon
		var hx0 := (x + w - fill_w) if mirror_left else x
		var hx1 := (x + w) if mirror_left else (x + fill_w)
		canvas.draw_line(Vector2(hx0 + skew, y + 1.5), Vector2(hx1 + skew, y + 1.5), Color(1.0, 1.0, 1.0, 0.55), 1.0)

	# Metallic parallelogram outline
	var outline := PackedVector2Array([bg_pts[0], bg_pts[1], bg_pts[2], bg_pts[3], bg_pts[0]])
	canvas.draw_polyline(outline, Color(0.76, 0.84, 0.94, 0.78), 1.0)


static func draw_fm3_part_stack(canvas: CanvasItem, origin: Vector2, unit: MechUnit, mirror_left: bool = false, display_hp: Dictionary = {}, trail_hp: Dictionary = {}) -> void:
	# Authentic FM3 4-Row Status Stack: Body / Arm L + R / Leg / Hex(or AP)
	# Supports live animated hit-by-hit HP + red trailing damage drain during cutaways!
	if unit == null:
		return
	var is_en := (unit.team == MechUnit.Team.ENEMY)
	var ox := origin.x
	var oy := origin.y
	var bdy_hp: int = int(display_hp.get("body", unit.parts["body"]["hp"]))
	var bdy_m: int = maxi(1, int(unit.parts["body"]["max_hp"]))
	var bdy_tr: float = float(trail_hp.get("body", bdy_hp)) / float(bdy_m)

	var la_hp: int = int(display_hp.get("l_arm", unit.parts["l_arm"]["hp"]))
	var la_m: int = maxi(1, int(unit.parts["l_arm"]["max_hp"]))
	var la_tr: float = float(trail_hp.get("l_arm", la_hp)) / float(la_m)

	var ra_hp: int = int(display_hp.get("r_arm", unit.parts["r_arm"]["hp"]))
	var ra_m: int = maxi(1, int(unit.parts["r_arm"]["max_hp"]))
	var ra_tr: float = float(trail_hp.get("r_arm", ra_hp)) / float(ra_m)

	var lg_hp: int = int(display_hp.get("legs", unit.parts["legs"]["hp"]))
	var lg_m: int = maxi(1, int(unit.parts["legs"]["max_hp"]))
	var lg_tr: float = float(trail_hp.get("legs", lg_hp)) / float(lg_m)

	var hex_hp: int = int(display_hp.get("hex", unit.hex_shield_hp))
	var hex_tr: float = float(trail_hp.get("hex", hex_hp)) / maxf(1.0, float(unit.hex_shield_max))
	var lbl_col := Color("#E2E8F0")

	if not mirror_left:
		# LEFT-ALIGNED STACK (Player Bottom HUD / Top-Left Exchange HUD)
		draw_fm3_bar(canvas, Vector2(ox + 38, oy + 2), Vector2(138, 10), float(bdy_hp) / float(bdy_m), is_en, false, false, bdy_tr)
		draw_shadow_text(canvas, Vector2(ox, oy + 11), "Body", 10, lbl_col)
		draw_shadow_text(canvas, Vector2(ox + 185, oy + 11), "%3d" % bdy_hp, 10, Color("#FFFFFF"))

		draw_fm3_bar(canvas, Vector2(ox + 38, oy + 18), Vector2(48, 10), float(la_hp) / float(la_m), is_en, false, false, la_tr)
		draw_fm3_bar(canvas, Vector2(ox + 128, oy + 18), Vector2(48, 10), float(ra_hp) / float(ra_m), is_en, false, false, ra_tr)
		draw_shadow_text(canvas, Vector2(ox, oy + 27), "Arm L", 10, lbl_col)
		draw_shadow_text(canvas, Vector2(ox + 90, oy + 27), "%3d" % la_hp, 10, Color("#FFFFFF") if la_hp > 0 else CRIMSON)
		draw_shadow_text(canvas, Vector2(ox + 116, oy + 27), "R", 10, GOLD)
		draw_shadow_text(canvas, Vector2(ox + 185, oy + 27), "%3d" % ra_hp, 10, Color("#FFFFFF") if ra_hp > 0 else CRIMSON)

		draw_fm3_bar(canvas, Vector2(ox + 38, oy + 34), Vector2(138, 10), float(lg_hp) / float(lg_m), is_en, false, false, lg_tr)
		draw_shadow_text(canvas, Vector2(ox, oy + 43), "Leg", 10, lbl_col)
		draw_shadow_text(canvas, Vector2(ox + 185, oy + 43), "%3d" % lg_hp, 10, Color("#FFFFFF") if lg_hp > 0 else CRIMSON)

		if unit.hex_shield_max > 0:
			draw_fm3_bar(canvas, Vector2(ox + 38, oy + 50), Vector2(138, 10), float(hex_hp) / float(unit.hex_shield_max), false, false, true, hex_tr)
			draw_shadow_text(canvas, Vector2(ox, oy + 59), "Hex", 10, Color("#E9D5FF"))
			draw_shadow_text(canvas, Vector2(ox + 185, oy + 59), "%3d" % hex_hp, 10, Color("#E9D5FF"))
		else:
			draw_fm3_bar(canvas, Vector2(ox + 38, oy + 50), Vector2(138, 10), float(unit.current_ap) / maxf(1.0, float(unit.max_ap)), is_en, false)
			draw_shadow_text(canvas, Vector2(ox, oy + 59), "AP", 10, CYAN_HI if not is_en else GOLD)
			draw_shadow_text(canvas, Vector2(ox + 185, oy + 59), "%2d" % unit.current_ap, 10, Color("#FFFFFF"))
	else:
		# MIRRORED RIGHT-SIDE STACK (Enemy in Cutaway Bottom HUD - exactly like FM3 Images 2, 5, 6!)
		draw_fm3_bar(canvas, Vector2(ox + 32, oy + 2), Vector2(142, 10), float(bdy_hp) / float(bdy_m), is_en, true, false, bdy_tr)
		draw_shadow_text(canvas, Vector2(ox, oy + 11), "%3d" % bdy_hp, 10, Color("#FFFFFF"))
		draw_shadow_text(canvas, Vector2(ox + 178, oy + 11), "Body", 10, lbl_col)

		draw_fm3_bar(canvas, Vector2(ox + 32, oy + 18), Vector2(64, 10), float(la_hp) / float(la_m), is_en, true, false, la_tr)
		draw_fm3_bar(canvas, Vector2(ox + 110, oy + 18), Vector2(64, 10), float(ra_hp) / float(ra_m), is_en, true, false, ra_tr)
		draw_shadow_text(canvas, Vector2(ox, oy + 27), "%3d" % la_hp, 10, Color("#FFFFFF") if la_hp > 0 else CRIMSON)
		draw_shadow_text(canvas, Vector2(ox + 98, oy + 27), "L", 10, GOLD)
		draw_shadow_text(canvas, Vector2(ox + 109, oy + 27), "%3d" % ra_hp, 10, Color("#FFFFFF") if ra_hp > 0 else CRIMSON)
		draw_shadow_text(canvas, Vector2(ox + 178, oy + 27), "Arm R", 10, lbl_col)

		draw_fm3_bar(canvas, Vector2(ox + 32, oy + 34), Vector2(142, 10), float(lg_hp) / float(lg_m), is_en, true, false, lg_tr)
		draw_shadow_text(canvas, Vector2(ox, oy + 43), "%3d" % lg_hp, 10, Color("#FFFFFF") if lg_hp > 0 else CRIMSON)
		draw_shadow_text(canvas, Vector2(ox + 178, oy + 43), "Leg", 10, lbl_col)

		if unit.hex_shield_max > 0:
			draw_fm3_bar(canvas, Vector2(ox + 32, oy + 50), Vector2(142, 10), float(hex_hp) / float(unit.hex_shield_max), false, true, true, hex_tr)
			draw_shadow_text(canvas, Vector2(ox, oy + 59), "%3d" % hex_hp, 10, Color("#E9D5FF"))
			draw_shadow_text(canvas, Vector2(ox + 178, oy + 59), "Hex", 10, Color("#E9D5FF"))
		else:
			draw_fm3_bar(canvas, Vector2(ox + 32, oy + 50), Vector2(142, 10), float(unit.current_ap) / maxf(1.0, float(unit.max_ap)), is_en, true)
			draw_shadow_text(canvas, Vector2(ox, oy + 59), "%2d" % unit.current_ap, 10, Color("#FFFFFF"))
			draw_shadow_text(canvas, Vector2(ox + 178, oy + 59), "AP", 10, GOLD)


static func draw_fm3_weapon_card(canvas: CanvasItem, pos: Vector2, weapon: WeaponData) -> void:
	# Authentic FM3 Center Weapon Telemetry Block (Weapon Icon + [I/P/T/E] Square Badge + Power x Hits + Range)
	if weapon == null:
		return
	var x := pos.x
	var y := pos.y
	# Dark translucent weapon box
	canvas.draw_rect(Rect2(x, y, 102, 52), Color(0.05, 0.07, 0.11, 0.72))
	canvas.draw_rect(Rect2(x, y, 102, 52), Color(0.45, 0.55, 0.68, 0.45), false, 1.0)
	# Crisp 2x weapon icon on left
	var ic := "ASSAULT"
	match weapon.family:
		WeaponData.Family.MELEE: ic = "MELEE"
		WeaponData.Family.ASSAULT: ic = "ASSAULT"
		WeaponData.Family.RAIL: ic = "RAIL"
		WeaponData.Family.MISSILE: ic = "MISSILE"
		WeaponData.Family.EMP: ic = "EMP"
	draw_icon(canvas, Vector2(x + 12, y + 6), ic, GOLD_HI)
	# FM3 Square Damage-Type Badge ([I] / [P] / [T] / [E])
	var dmg_letter := "I"
	var badge_col := Color("#64748B")
	match weapon.damage_type:
		WeaponData.DamageType.IMPACT: dmg_letter = "I"; badge_col = Color("#94A3B8")
		WeaponData.DamageType.PIERCE: dmg_letter = "P"; badge_col = Color("#3B82F6")
		WeaponData.DamageType.THERMAL: dmg_letter = "T"; badge_col = Color("#EA580C")
		WeaponData.DamageType.EMP: dmg_letter = "E"; badge_col = Color("#06B6D4")
	canvas.draw_rect(Rect2(x + 74, y + 4, 18, 18), badge_col)
	canvas.draw_rect(Rect2(x + 74, y + 4, 18, 18), Color("#F8FAFC"), false, 1.0)
	draw_shadow_text(canvas, Vector2(x + 79, y + 17), dmg_letter, 12, Color("#FFFFFF"))
	# Power x Hits + Range line
	draw_shadow_text(canvas, Vector2(x + 6, y + 34), "%d X %d hit" % [weapon.power_per_hit, weapon.hits], 10, Color("#F8FAFC"))
	draw_shadow_text(canvas, Vector2(x + 6, y + 47), "Rng %d-%d   %dAP" % [weapon.min_range, weapon.max_range, weapon.ap_cost], 9, Color("#CBD5E1"))


static func draw_fm3_floating_ap(canvas: CanvasItem, anchor: Vector2, cur_ap: int, spend_ap: int) -> void:
	# Authentic FM3 slanted dark-blue "AP 12 -4" ribbon floating right above the active mech!
	var w := 76.0
	var h := 18.0
	var x := anchor.x - w * 0.5
	var y := anchor.y - 48.0
	var skew := 8.0
	var pts := PackedVector2Array([
		Vector2(x + skew, y),
		Vector2(x + w + skew, y),
		Vector2(x + w, y + h),
		Vector2(x, y + h),
	])
	canvas.draw_colored_polygon(pts, Color(0.05, 0.11, 0.24, 0.94))
	canvas.draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), Color("#60A5FA"), 1.5)
	draw_shadow_text(canvas, Vector2(x + 11, y + 13), "AP %2d" % cur_ap, 11, Color("#FFFFFF"))
	if spend_ap > 0:
		draw_shadow_text(canvas, Vector2(x + 51, y + 11), "-%d" % spend_ap, 10, Color("#FDE047"))
	# Crisp emerald-green downward pointer triangle (Image 3!)
	var tri := PackedVector2Array([
		Vector2(anchor.x - 5.0, y + h + 2.0),
		Vector2(anchor.x + 5.0, y + h + 2.0),
		Vector2(anchor.x, y + h + 10.0),
	])
	canvas.draw_colored_polygon(tri, Color("#22C55E"))
	canvas.draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), Color("#DCFCE7"), 1.0)


# =========================================================================
# UNIFIED v7.1 FM3 BRUSHED-SILVER TABLE & PANEL PRIMITIVES (ALL SCREENS!)
# =========================================================================

static func draw_fm3_frame(c: CanvasItem, r: Rect2, fill: Color = Color(0.055, 0.082, 0.128, 0.96)) -> void:
	c.draw_rect(r, fill)
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, 2)), Color("#CBD5E1"))
	c.draw_rect(Rect2(r.position, Vector2(2, r.size.y)), Color("#94A3B8"))
	c.draw_rect(Rect2(Vector2(r.position.x, r.end.y - 2), Vector2(r.size.x, 2)), Color("#334155"))
	c.draw_rect(Rect2(Vector2(r.end.x - 2, r.position.y), Vector2(2, r.size.y)), Color("#334155"))
	c.draw_rect(r, Color("#0F172A"), false, 1.0)


static func draw_fm3_header(c: CanvasItem, r: Rect2) -> void:
	c.draw_rect(r, Color("#566374"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.45)), Color("#7B8A9C"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, 1.5)), Color("#E2E8F0"))
	c.draw_rect(Rect2(Vector2(r.position.x, r.end.y - 1.5), Vector2(r.size.x, 1.5)), Color("#1E293B"))


static func draw_fm3_teal_row(c: CanvasItem, r: Rect2) -> void:
	c.draw_rect(r, Color("#1F6270"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.48)), Color("#2D8796"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, 1.0)), Color("#7DD3FC"))
	c.draw_rect(Rect2(Vector2(r.position.x, r.end.y - 1.0), Vector2(r.size.x, 1.0)), Color("#0F3540"))


static func draw_fm3_table(
	c: CanvasItem, r: Rect2, title: String, left_hdr: String, right_hdr: String,
	rows: Array[Dictionary], sel_idx: int, max_rows: int = 12,
	footer_left: String = "", footer_right: String = "",
	l_tag: String = "", r_tag: String = ""
) -> void:
	draw_fm3_frame(c, r)
	# 1. Brushed-Silver Title Bar
	draw_fm3_header(c, Rect2(r.position.x + 2, r.position.y + 2, r.size.x - 4, 24))
	if not l_tag.is_empty():
		draw_shadow_text(c, Vector2(r.position.x + 8, r.position.y + 18), l_tag, 10, Color("#E2E8F0"))
	draw_shadow_text(c, Vector2(r.position.x + r.size.x * 0.5 - float(title.length()) * 3.5, r.position.y + 18), title, 11, Color("#FFF0B3"))
	if not r_tag.is_empty():
		draw_shadow_text(c, Vector2(r.end.x - 8 - float(r_tag.length()) * 6.4, r.position.y + 18), r_tag, 10, Color("#E2E8F0"))

	# 2. Column Subheader
	var sub_y := r.position.y + 26.0
	c.draw_rect(Rect2(r.position.x + 2, sub_y, r.size.x - 4, 18), Color("#253344"))
	c.draw_line(Vector2(r.position.x + 2, sub_y + 18), Vector2(r.end.x - 2, sub_y + 18), Color("#64748B"), 1.0)
	draw_shadow_text(c, Vector2(r.position.x + 18, sub_y + 13), left_hdr, 10, Color("#CBD5E1"))
	if not right_hdr.is_empty():
		draw_shadow_text(c, Vector2(r.end.x - 10 - float(right_hdr.length()) * 6.4, sub_y + 13), right_hdr, 10, Color("#CBD5E1"))

	# 3. Rows + Left-Edge Scrollbar
	var foot_h := 26.0 if (not footer_left.is_empty() or not footer_right.is_empty()) else 4.0
	var list_top := sub_y + 20.0
	var list_h := r.size.y - (list_top - r.position.y) - foot_h - 2.0
	var total := rows.size()
	var win_sz := maxi(1, max_rows)
	var row_h := minf(26.0, list_h / float(win_sz))
	var s0 := clampi(sel_idx - int(win_sz / 2), 0, maxi(0, total - win_sz))
	var s1 := mini(total, s0 + win_sz)

	var sb_rect := Rect2(r.position.x + 4, list_top, 8, list_h - 2.0)
	c.draw_rect(sb_rect, Color("#182230"))
	c.draw_rect(sb_rect, Color("#475569"), false, 1.0)
	if total > 0:
		var thumb_h := clampf(sb_rect.size.y * float(mini(win_sz, total)) / float(total), 20.0, maxf(20.0, sb_rect.size.y - 4.0))
		var max_s := maxf(1.0, float(total - win_sz))
		var thumb_y := sb_rect.position.y + 2.0 + maxf(0.0, sb_rect.size.y - thumb_h - 4.0) * (float(s0) / max_s)
		c.draw_rect(Rect2(sb_rect.position.x + 1.5, thumb_y, 5, thumb_h), Color("#94A3B8"))

	var ry := list_top
	var max_chars := maxi(14, int((r.size.x - 78.0) / 6.6))
	for i in range(s0, s1):
		var it: Dictionary = rows[i]
		var is_sel := (i == sel_idx)
		var rr := Rect2(r.position.x + 14, ry, r.size.x - 18, row_h - 1.0)
		if is_sel:
			draw_fm3_teal_row(c, rr)
		elif (i - s0) % 2 == 1:
			c.draw_rect(rr, Color(0.08, 0.12, 0.18, 0.55))

		var name_col := Color("#FFF0B3") if is_sel else Color(it.get("col", Color("#E2E8F0")))
		var left_txt := String(it.get("left", ""))
		var right_txt := String(it.get("right", ""))
		var avail_c := max_chars if not right_txt.is_empty() else (max_chars + 9)
		if left_txt.length() > avail_c:
			left_txt = left_txt.substr(0, avail_c - 1) + "."
		var ty := ry + row_h * 0.68
		draw_shadow_text(c, Vector2(r.position.x + 20, ty), left_txt, 11 if row_h >= 22.0 else 10, name_col)
		if not right_txt.is_empty():
			var rcol := Color(it.get("rcol", Color("#F8FAFC")))
			draw_shadow_text(c, Vector2(r.end.x - 10 - float(right_txt.length()) * 6.3, ty), right_txt, 10, rcol)
		ry += row_h

	# 4. Optional Brushed-Silver Footer
	if foot_h > 10.0:
		draw_fm3_header(c, Rect2(r.position.x + 2, r.end.y - 28, r.size.x - 4, 26))
		if not footer_left.is_empty():
			draw_shadow_text(c, Vector2(r.position.x + 10, r.end.y - 11), footer_left, 10, Color("#FDE047"))
		if not footer_right.is_empty():
			draw_shadow_text(c, Vector2(r.end.x - 10 - float(footer_right.length()) * 6.5, r.end.y - 11), footer_right, 10, Color("#FFFFFF"))
