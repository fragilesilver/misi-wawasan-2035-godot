class_name MenuList
extends Control
## Pixel-Exact Zero-Drift Tactical Menu List for 640x480 Handheld UI.
## Draws header, active highlight bar, optional 10x10 pixel icons, and row labels
## from ONE unified row_y coordinate so highlight & icons can NEVER misalign!

var title_text: String = ""
var items: Array[Dictionary] = []   # [{label: String, icon: String, enabled: bool}]
var selected_idx: int = 0
var row_height: float = 19.0
var font_size: int = 11
var accent_col: Color = UiTheme.CYAN
var show_icons: bool = false
var fm3_silver_header: bool = false
var _font: Font = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = UiTheme.get_font()


func configure(p_title: String, p_items: Array[Dictionary], p_selected: int, p_row_h: float = 19.0, p_font_sz: int = 11, p_icons: bool = false, p_accent: Color = UiTheme.CYAN, p_fm3_header: bool = false) -> void:
	title_text = p_title
	items = p_items
	selected_idx = clampi(p_selected, 0, maxi(0, items.size() - 1))
	row_height = p_row_h
	font_size = p_font_sz
	show_icons = p_icons
	accent_col = p_accent
	fm3_silver_header = p_fm3_header
	queue_redraw()


func get_row_rect(idx: int) -> Rect2:
	var start_y := 22.0 if not title_text.is_empty() else 4.0
	return Rect2(0.0, start_y + float(idx) * row_height, size.x, row_height)


func _draw() -> void:
	var start_y := 4.0
	if not title_text.is_empty():
		if fm3_silver_header:
			# Authentic FM3 brushed-silver header bar ("Select Weapon" / "Select Action")
			draw_rect(Rect2(0, 0, size.x, 20), Color("#B8C4D0"))
			draw_rect(Rect2(0, 0, size.x, 7), Color("#DCE4EC"))
			draw_rect(Rect2(0, 18, size.x, 2), Color("#64748B"))
			UiTheme.draw_shadow_text(self, Vector2(6, 14), title_text, font_size, Color("#FFFFFF"))
			start_y = 22.0
		else:
			draw_string(_font, Vector2(4, 13), title_text, HORIZONTAL_ALIGNMENT_LEFT, size.x - 8, font_size, UiTheme.GOLD)
			draw_line(Vector2(2, 18), Vector2(size.x - 2, 18), Color(UiTheme.GOLD.r, UiTheme.GOLD.g, UiTheme.GOLD.b, 0.35), 1.0)
			start_y = 22.0

	var ascent := _font.get_ascent(font_size)
	var descent := _font.get_descent(font_size)
	var text_h := ascent + descent

	for i in range(items.size()):
		var ry := start_y + float(i) * row_height
		if ry + row_height > size.y + 2.0:
			break
		var it: Dictionary = items[i]
		var enabled: bool = bool(it.get("enabled", true))
		var is_sel: bool = (i == selected_idx)

		# 1. Exact row-locked highlight bar (FM3 luminous blue-cyan gradient fill when fm3_silver_header!)
		if is_sel:
			if fm3_silver_header:
				draw_rect(Rect2(0, ry, size.x, row_height - 1.0), Color(0.14, 0.56, 0.68, 0.85))
				draw_rect(Rect2(0, ry, size.x, 3.0), Color(0.45, 0.92, 0.96, 0.65))
				draw_rect(Rect2(0, ry, 3.0, row_height - 1.0), Color("#E0F2FE"))
			else:
				draw_rect(Rect2(0, ry, size.x, row_height - 1.0), Color(accent_col.r, accent_col.g, accent_col.b, 0.22))
				draw_rect(Rect2(0, ry, 3.0, row_height - 1.0), accent_col.lightened(0.30))
				draw_line(Vector2(0, ry), Vector2(size.x, ry), Color(accent_col.r, accent_col.g, accent_col.b, 0.55), 1.0)
				draw_line(Vector2(0, ry + row_height - 1.0), Vector2(size.x, ry + row_height - 1.0), Color(accent_col.r, accent_col.g, accent_col.b, 0.55), 1.0)

		# 2. Exact row-locked pixel icon (if enabled)
		var tx := 8.0
		var icon_id := String(it.get("icon", ""))
		if show_icons and not icon_id.is_empty():
			var ic_col := UiTheme.GOLD_HI if is_sel else (UiTheme.TEXT_MAIN if enabled else Color("#475569"))
			UiTheme.draw_icon(self, Vector2(6.0, ry + floorf((row_height - 10.0) * 0.5)), icon_id, ic_col)
			tx = 22.0
		elif is_sel:
			draw_string(_font, Vector2(6.0, ry + floorf((row_height - text_h) * 0.5) + ascent), ">", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, accent_col.lightened(0.3))
			tx = 16.0
		else:
			tx = 16.0

		# 3. Exact row-locked text label centered inside [ry, ry + row_height]
		var lbl_col := UiTheme.TEXT_MAIN if enabled else Color("#64748B")
		if is_sel:
			lbl_col = Color("#FFFFFF") if enabled else Color("#E2E8F0")
		var base_y := ry + floorf((row_height - text_h) * 0.5) + ascent
		if fm3_silver_header:
			UiTheme.draw_shadow_text(self, Vector2(tx, base_y), String(it.get("label", "")), font_size, lbl_col)
		else:
			draw_string(_font, Vector2(tx, base_y), String(it.get("label", "")), HORIZONTAL_ALIGNMENT_LEFT, size.x - tx - 4.0, font_size, lbl_col)
