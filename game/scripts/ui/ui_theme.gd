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
		"L1", "R1": return 19.0
		"START": return 34.0
		"SELECT": return 36.0
		"HOLD": return 28.0
		_: return maxf(18.0, float(glyph_id.length()) * 6.5 + 6.0)


static func draw_button_glyph(canvas: CanvasItem, left_mid: Vector2, glyph_id: String) -> void:
	var font: Font = ThemeDB.fallback_font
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
		"L1", "R1":
			var r := Rect2(left_mid + Vector2(0, -5.5), Vector2(19, 11))
			canvas.draw_rect(r, Color("#1E293B"))
			canvas.draw_rect(Rect2(r.position, Vector2(r.size.x, 2)), Color("#64748B"))
			canvas.draw_rect(r, Color("#94A3B8"), false, 1.0)
			canvas.draw_string(font, r.position + Vector2(3.5, 8.5), glyph_id, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#F8FAFC"))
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
