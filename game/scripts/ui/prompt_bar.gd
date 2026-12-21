class_name PromptBar
extends Control
## Zero-VRAM 640x480 Console Button Glyph Bar.
## Parses "[D-Pad] Move  [A] Select  [B] Undo" into crisp color-coded handheld button caps + labels!

var _raw_text: String = ""
var text: String:
	get:
		return _raw_text
	set(v):
		set_prompt_text(v)
var _entries: Array[Dictionary] = []
var _font: Font = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(640, 24)
	_font = UiTheme.get_font()


func set_prompt_text(txt: String) -> void:
	if txt == _raw_text:
		return
	_raw_text = txt
	_entries = _parse_prompts(txt)
	queue_redraw()


static func _parse_prompts(txt: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var i := 0
	var n := txt.length()
	while i < n:
		var ob := txt.find("[", i)
		if ob < 0:
			var tail := txt.substr(i).strip_edges()
			if not tail.is_empty():
				out.append({"glyphs": [], "label": tail})
			break
		var cb := txt.find("]", ob + 1)
		if cb < 0:
			break
		var token := txt.substr(ob + 1, cb - ob - 1).strip_edges()
		var next_ob := txt.find("[", cb + 1)
		var lbl := (txt.substr(cb + 1) if next_ob < 0 else txt.substr(cb + 1, next_ob - cb - 1)).strip_edges()
		out.append({"glyphs": _classify_token(token), "label": lbl})
		if next_ob < 0:
			break
		i = next_ob
	return out


static func _classify_token(tok: String) -> Array[String]:
	var u := tok.to_upper()
	var glyphs: Array[String] = []
	if u.contains("D-PAD") or u.contains("UP/DOWN") or u.contains("UP / DOWN") or u.contains("UP/DN"):
		glyphs.append("DPAD")
	elif u.contains("LEFT/RIGHT") or u.contains("LEFT / RIGHT") or u == "L/R":
		glyphs.append("DPAD_LR")
	if u.contains("L1") and u.contains("R1"):
		glyphs.append("L1")
		glyphs.append("R1")
	elif u.contains("L1"):
		glyphs.append("L1")
	elif u.contains("R1"):
		glyphs.append("R1")
	if u.contains("L2") and u.contains("R2"):
		glyphs.append("L2")
		glyphs.append("R2")
	elif u.contains("L2"):
		glyphs.append("L2")
	elif u.contains("R2"):
		glyphs.append("R2")
	if u.contains("START"):
		glyphs.append("START")
	if u.contains("SELECT"):
		glyphs.append("SELECT")
	if u.begins_with("HOLD A"):
		glyphs.append("HOLD")
		glyphs.append("A")
	elif u == "A" or u.begins_with("A ") or u.begins_with("A/") or u.ends_with("/A"):
		glyphs.append("A")
	if u == "B" or u.begins_with("B ") or u.begins_with("B/"):
		glyphs.append("B")
	if u == "X" or u.begins_with("X ") or u.begins_with("X/"):
		glyphs.append("X")
	if u == "Y" or u.begins_with("Y ") or u.begins_with("Y/") or u.ends_with("/Y"):
		glyphs.append("Y")
	if glyphs.is_empty():
		glyphs.append(u.substr(0, 6))
	return glyphs


func _draw() -> void:
	# Sleek footer bar chrome
	draw_rect(Rect2(0, 0, size.x, size.y), Color(0.032, 0.055, 0.102, 0.98))
	draw_rect(Rect2(0, 0, size.x, 1), Color(0.30, 0.88, 0.82, 0.65))
	draw_rect(Rect2(0, 0, 4, size.y), UiTheme.GOLD)
	draw_rect(Rect2(size.x - 4, 0, 4, size.y), UiTheme.CYAN)

	if _entries.is_empty():
		return

	# Auto-fit font size & spacing so long prompt bars NEVER overflow 640px
	var font_sz := 10
	var total_w := 0.0
	for attempt_sz in [10, 9, 8]:
		font_sz = attempt_sz
		total_w = 0.0
		for e in _entries:
			var w := 0.0
			for g in e["glyphs"]:
				w += UiTheme.glyph_width(String(g)) + 2.0
			var lbl := String(e["label"])
			if not lbl.is_empty():
				w += _font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, font_sz).x + 2.0
			total_w += w
		if total_w + float(maxi(0, _entries.size() - 1)) * 5.0 <= size.x - 16.0:
			break

	var gap := clampf((size.x - 20.0 - total_w) / maxf(1.0, float(_entries.size() - 1)), 4.0, 16.0)
	var span := total_w + gap * float(maxi(0, _entries.size() - 1))
	var cx := maxf(8.0, roundf((size.x - span) * 0.5))
	var cy := roundf(size.y * 0.5)

	for idx in range(_entries.size()):
		var e: Dictionary = _entries[idx]
		for g in e["glyphs"]:
			var gs := String(g)
			var gw := UiTheme.glyph_width(gs)
			UiTheme.draw_button_glyph(self, Vector2(cx, cy), gs)
			cx += gw + 2.0
		var lbl := String(e["label"])
		if not lbl.is_empty():
			draw_string(_font, Vector2(cx + 1.0, cy + 3.5), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, font_sz, UiTheme.TEXT_MAIN)
			cx += _font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, font_sz).x + 2.0
		cx += gap
