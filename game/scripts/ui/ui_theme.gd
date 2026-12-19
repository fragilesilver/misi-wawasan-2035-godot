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
