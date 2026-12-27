class_name BNetTerminal
extends Control
## Unified v7.1 FM3-Style B-NET 2035 Sovereign Intranet Terminal (640x480 D-Pad-Native):
## - FM3 Brushed-Silver Tab Strip ([L1]/[R1]) with glowing active teal pill
## - Unified FM3 Directory Table with teal highlight row, scrollbar & footer
## - Illuminated 6-Character Mechanical Passcode Tumbler Keypad on ARKIB PERISAI!

const TABS: Array[String] = ["SURAT-E", "SUARA BRUNEI", "ARKIB PERISAI", "SIMULASI", "GLOSARI"]
const CHARSET: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

var tab_idx: int = 0
var row_idx: int = 0
var show_full_archive: bool = false

# Passcode Wheel state for ARKIB PERISAI (6-char D-Pad wheel)
var code_chars: Array[int] = [10, 4, 17, 8, 18, 26]  # K-E-R-I-S-0
var code_cursor: int = 0
var _autofill_idx: int = 0
var vault_msg: String = "Dial 6-char passcode with D-Pad (or press [Y] to auto-fill from SURAT-E mail), then [A]!"

var _tab_canvas: Control
var _left_canvas: Control
var _right_canvas: Control
var _left_lbl: Label             # Hidden compatibility mirror
var _right_lbl: Label
var _prompt_lbl: PromptBar

var _tbl_title: String = "Inbox"
var _tbl_lhdr: String = "Subject"
var _tbl_rhdr: String = "Tag"
var _tbl_rows: Array[Dictionary] = []
var _tbl_sel: int = 0
var _tbl_fl: String = ""
var _tbl_fr: String = ""
var _doc_hdr: String = ""
var _doc_sub: String = ""


func _ready() -> void:
	size = Vector2(640, 480)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	AudioMgr.stop_ambience()
	AudioMgr.play_bgm("bgm_hub_bnet")
	AudioMgr.play_ui("sfx_bnet_boot")
	_build_ui()
	_refresh()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#08101C")
	bg.size = Vector2(640, 480)
	add_child(bg)

	# 1. Top FM3 Brushed-Silver Tabbed Navigation Bar
	_tab_canvas = Control.new()
	_tab_canvas.position = Vector2(8, 6)
	_tab_canvas.size = Vector2(624, 28)
	_tab_canvas.draw.connect(_draw_tab_bar)
	add_child(_tab_canvas)

	# 2. Left Unified FM3 Directory Table (262x410)
	_left_canvas = Control.new()
	_left_canvas.position = Vector2(8, 40)
	_left_canvas.size = Vector2(262, 410)
	_left_canvas.draw.connect(_draw_left_table)
	add_child(_left_canvas)

	_left_lbl = Label.new()
	_left_lbl.visible = false
	add_child(_left_lbl)

	# 3. Right Unified FM3 Document / Vault Panel (356x410)
	_right_canvas = Control.new()
	_right_canvas.position = Vector2(276, 40)
	_right_canvas.size = Vector2(356, 410)
	_right_canvas.draw.connect(_draw_right_panel)
	add_child(_right_canvas)

	_right_lbl = Label.new()
	_right_lbl.position = Vector2(288, 96)
	_right_lbl.size = Vector2(332, 344)
	_right_lbl.add_theme_color_override("font_color", Color("#F1F5F9"))
	_right_lbl.add_theme_font_size_override("font_size", 11)
	_right_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	_right_lbl.add_theme_constant_override("line_spacing", 2)
	add_child(_right_lbl)

	# 4. Bottom Console Button Glyph Bar
	_prompt_lbl = PromptBar.new()
	_prompt_lbl.position = Vector2(0, 456)
	_prompt_lbl.size = Vector2(640, 24)
	add_child(_prompt_lbl)


func _current_code_str() -> String:
	var s := ""
	for c in code_chars:
		s += CHARSET.substr(c % CHARSET.length(), 1)
	return s


func autofill_next_mail_code() -> String:
	var vaults := CampaignDatabase.get_bnet_vaults()
	var mails := CampaignDatabase.get_unlocked_bnet_mail(GameState.completed_missions, GameState.ng_plus_count, show_full_archive)
	var pool: Array[String] = []
	for v in vaults:
		var code := String(v["code"])
		var found_in_mail := show_full_archive or (GameState.ng_plus_count > 0)
		if not found_in_mail:
			for m in mails:
				if String(m["body"]).contains(code):
					found_in_mail = true
					break
		if found_in_mail and not (code in GameState.bnet_unlocked_vaults):
			pool.append(code)
	if pool.is_empty():
		for v in vaults:
			var code2 := String(v["code"])
			for m in mails:
				if String(m["body"]).contains(code2):
					pool.append(code2)
					break
	if pool.is_empty():
		pool.append("KERIS0")
	var chosen := pool[_autofill_idx % pool.size()]
	_autofill_idx = (_autofill_idx + 1) % pool.size()
	for i in range(6):
		var ci := CHARSET.find(chosen.substr(i, 1))
		if ci >= 0:
			code_chars[i] = ci
	vault_msg = "Auto-filled [%s] from SURAT-E mail! Press [A] to Decrypt." % chosen
	return chosen


func _draw_tab_bar() -> void:
	var c := _tab_canvas
	var sz := c.size
	UiTheme.draw_fm3_header(c, Rect2(Vector2.ZERO, sz))
	UiTheme.draw_shadow_text(c, Vector2(8, 18), "[L1]", 10, Color("#E2E8F0"))
	UiTheme.draw_shadow_text(c, Vector2(sz.x - 36, 18), "[R1]", 10, Color("#E2E8F0"))
	var tab_w := (sz.x - 84.0) / float(TABS.size())
	for i in range(TABS.size()):
		var rx := 42.0 + float(i) * tab_w
		var tr := Rect2(rx + 2.0, 3.0, tab_w - 4.0, sz.y - 6.0)
		if i == tab_idx:
			UiTheme.draw_fm3_teal_row(c, tr)
		else:
			c.draw_rect(tr, Color(0.08, 0.12, 0.18, 0.72))
			c.draw_rect(tr, Color("#475569"), false, 1.0)
		var lbl := TABS[i]
		UiTheme.draw_shadow_text(c, Vector2(tr.position.x + tr.size.x * 0.5 - float(lbl.length()) * 3.1, 18), lbl, 10, Color("#FFF0B3") if i == tab_idx else Color("#CBD5E1"))


func _draw_left_table() -> void:
	UiTheme.draw_fm3_table(
		_left_canvas, Rect2(Vector2.ZERO, _left_canvas.size),
		_tbl_title, _tbl_lhdr, _tbl_rhdr,
		_tbl_rows, _tbl_sel, 12,
		_tbl_fl, _tbl_fr
	)


func _draw_right_panel() -> void:
	var c := _right_canvas
	var sz := c.size
	UiTheme.draw_fm3_frame(c, Rect2(Vector2.ZERO, sz), Color("#0A1322"))
	UiTheme.draw_fm3_header(c, Rect2(2, 2, sz.x - 4, 24))
	UiTheme.draw_shadow_text(c, Vector2(10, 18), _doc_hdr, 11, Color("#FFF0B3"))

	c.draw_rect(Rect2(2, 26, sz.x - 4, 22), Color("#1E2C3E"))
	c.draw_line(Vector2(2, 48), Vector2(sz.x - 2, 48), Color("#64748B"), 1.0)
	UiTheme.draw_shadow_text(c, Vector2(10, 41), _doc_sub, 10, Color("#6FFFE9"))

	# Draw 6 Illuminated Mechanical Passcode Tumbler Tiles on Tab 2 (ARKIB PERISAI!)
	if tab_idx == 2:
		var start_x := 28.0
		var box_y := 72.0
		for i in range(6):
			var bx := start_x + float(i) * 50.0
			var br := Rect2(bx, box_y, 42, 52)
			var is_act := (i == code_cursor)
			if is_act:
				UiTheme.draw_fm3_teal_row(c, br)
				c.draw_rect(br, Color("#7DD3FC"), false, 2.0)
				UiTheme.draw_shadow_text(c, Vector2(bx + 15, box_y - 5), "▲", 10, Color("#FDE047"))
				UiTheme.draw_shadow_text(c, Vector2(bx + 15, box_y + 66), "▼", 10, Color("#FDE047"))
			else:
				c.draw_rect(br, Color("#121E30"))
				c.draw_rect(br, Color("#475569"), false, 1.5)
			var ch := CHARSET.substr(code_chars[i] % CHARSET.length(), 1)
			UiTheme.draw_shadow_text(c, Vector2(bx + 13, box_y + 34), ch, 22, Color("#FFF0B3") if is_act else Color("#E2E8F0"))


func _refresh() -> void:
	_tbl_rows.clear()
	_tbl_sel = row_idx
	_tbl_fl = "B-NET 2035"
	_tbl_fr = "ONLINE"

	match tab_idx:
		0: # SURAT-E
			var total_mail := CampaignDatabase.get_bnet_mail().size()
			var mail := CampaignDatabase.get_unlocked_bnet_mail(GameState.completed_missions, GameState.ng_plus_count, show_full_archive)
			row_idx = clampi(row_idx, 0, maxi(0, mail.size() - 1))
			_tbl_sel = row_idx
			_tbl_title = "Surat-E Inbox"
			_tbl_lhdr = "Message"
			_tbl_rhdr = "Mail"
			_tbl_fl = "Inbox"
			_tbl_fr = "%d/%d%s" % [mail.size(), total_mail, " ALL" if show_full_archive else ""]
			for i in range(mail.size()):
				_tbl_rows.append({"left": String(mail[i]["subj"]), "right": "#%02d" % (i + 1), "rcol": Color("#6FFFE9")})
			var m: Dictionary = mail[row_idx]
			_doc_hdr = String(m["subj"])
			_doc_sub = "FROM: %s" % String(m["from"])
			_right_lbl.position = Vector2(288, 98)
			_right_lbl.text = String(m["body"]) + (("\n\n(Press [Y] to toggle Full Archive: %d locked messages)" % (total_mail - mail.size())) if (mail.size() < total_mail and not show_full_archive) else "")
			_prompt_lbl.text = "[L1/R1] Tab  [Up/Down] Select  [Y] Archive  [B] Return to Hub"

		1: # SUARA BRUNEI
			var total_feeds := CampaignDatabase.get_bnet_feeds().size()
			var feeds := CampaignDatabase.get_unlocked_bnet_feeds(GameState.completed_missions, GameState.ng_plus_count, show_full_archive)
			row_idx = clampi(row_idx, 0, maxi(0, feeds.size() - 1))
			_tbl_sel = row_idx
			_tbl_title = "Suara Brunei"
			_tbl_lhdr = "Bulletin"
			_tbl_rhdr = "Feed"
			_tbl_fl = "News"
			_tbl_fr = "%d/%d" % [feeds.size(), total_feeds]
			for i in range(feeds.size()):
				_tbl_rows.append({"left": String(feeds[i]["title"]), "right": "BN%d" % (i + 1), "rcol": Color("#FDE047")})
			var fd: Dictionary = feeds[row_idx]
			_doc_hdr = String(fd["title"])
			_doc_sub = "SOURCE: %s" % String(fd["source"])
			_right_lbl.position = Vector2(288, 98)
			_right_lbl.text = String(fd["body"])
			_prompt_lbl.text = "[L1/R1] Tab  [Up/Down] Browse  [Y] Archive  [B] Return to Hub"

		2: # ARKIB PERISAI (PASSCODE VAULT)
			var vaults := CampaignDatabase.get_bnet_vaults()
			_tbl_title = "Arkib Perisai"
			_tbl_lhdr = "Encrypted Vault"
			_tbl_rhdr = "State"
			_tbl_sel = -1
			_tbl_fl = "Decrypted"
			_tbl_fr = "%d / 7" % GameState.bnet_unlocked_vaults.size()
			for v in vaults:
				var unlocked := String(v["code"]) in GameState.bnet_unlocked_vaults
				_tbl_rows.append({"left": String(v["name"]), "right": "OPEN" if unlocked else "LOCK", "rcol": Color("#4ADE80") if unlocked else Color("#F59E0B")})
			_doc_hdr = "Passcode Decryption Terminal"
			_doc_sub = "INPUT CODE: %s" % _current_code_str()
			_right_lbl.position = Vector2(288, 198)
			_right_lbl.text = "STATUS:\n%s\n\nQUICK-FILL: Press [Y] to cycle unlocked SURAT-E mail passcodes directly into the 6 tumblers, then press [A] to Decrypt!" % vault_msg
			_prompt_lbl.text = "[D-Pad] Dial  [A] Decrypt  [Y] Mail-Fill  [L1/R1] Tab  [B] Hub"

		3: # SIMULASI TEMPUR (12-TRIAL VR SIM)
			var sims: Array[String] = ["SIM1", "SIM2", "SIM3", "SIM4", "SIM5", "SIM6", "SIM7", "SIM8", "SIM9", "SIM10", "SIM11", "SIM12"]
			row_idx = clampi(row_idx, 0, sims.size() - 1)
			_tbl_sel = row_idx
			_tbl_title = "Simulasi Tempur"
			_tbl_lhdr = "VR Trial"
			_tbl_rhdr = "Rank"
			_tbl_fl = "Trials"
			_tbl_fr = "%d / 12" % (row_idx + 1)
			for sid in sims:
				var sm := CampaignDatabase.get_mission(sid)
				var rk := String(GameState.mission_ranks.get(sid, "--"))
				_tbl_rows.append({"left": String(sm["title"]).replace(" (VR)", ""), "right": rk, "rcol": Color("#FDE047") if rk == "S" else Color("#6FFFE9")})
			var cur_sid := sims[row_idx]
			var cur_s := CampaignDatabase.get_mission(cur_sid)
			var cur_rk := String(GameState.mission_ranks.get(cur_sid, "UNRANKED"))
			_doc_hdr = String(cur_s["title"])
			_doc_sub = "%s  |  %s  |  %d BND-C" % [String(cur_s["district"]), String(cur_s["weather"]), int(cur_s["reward"])]
			_right_lbl.position = Vector2(288, 98)
			_right_lbl.text = "BEST RANK: [%s]\n\n%s\n\nZero risk! Test custom Hangar builds, farm BND-C credits & Weapon XP, and earn S-Ranks!\n\nPress [A] to Launch Simulation." % [cur_rk, String(cur_s["intro"][0]["t"])]
			_prompt_lbl.text = "[Up/Down] Scroll 12 Trials  [A] Launch VR  [L1/R1] Tab  [B] Hub"

		4: # GLOSARI
			var gl := CampaignDatabase.get_glossary()
			row_idx = clampi(row_idx, 0, gl.size() - 1)
			_tbl_sel = row_idx
			_tbl_title = "Wawasan Glossary"
			_tbl_lhdr = "Term"
			_tbl_rhdr = "Ref"
			_tbl_fl = "Entries"
			_tbl_fr = "%d" % gl.size()
			for i in range(gl.size()):
				_tbl_rows.append({"left": String(gl[i]["term"]), "right": "%02d" % (i + 1), "rcol": Color("#6FFFE9")})
			var item: Dictionary = gl[row_idx]
			_doc_hdr = String(item["term"])
			_doc_sub = "BRUNEI DARUSSALAM & KERIS FRAME INDEX"
			_right_lbl.position = Vector2(288, 98)
			_right_lbl.text = String(item["def"])
			_prompt_lbl.text = "[L1/R1] Switch Tab  [Up/Down] Browse Terms  [B] Return to Hub"

	var mirror: PackedStringArray = [_tbl_title]
	for r in _tbl_rows:
		mirror.append(String(r.get("left", "")) + " " + String(r.get("right", "")))
	_left_lbl.text = "\n".join(mirror)

	_tab_canvas.queue_redraw()
	_left_canvas.queue_redraw()
	_right_canvas.queue_redraw()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("btn_b"):
		AudioMgr.play_ui("sfx_ui_cancel")
		SceneRouter.goto("hub")
		return
	if event.is_action_pressed("btn_l1") or event.is_action_pressed("btn_r1"):
		var step := 1 if event.is_action_pressed("btn_r1") else -1
		tab_idx = (tab_idx + step + TABS.size()) % TABS.size()
		row_idx = 0
		AudioMgr.play_ui("sfx_ui_tab")
		_refresh()
		return

	if tab_idx == 2:
		if event.is_action_pressed("move_left"):
			code_cursor = (code_cursor - 1 + 6) % 6; AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
		elif event.is_action_pressed("move_right"):
			code_cursor = (code_cursor + 1) % 6; AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
		elif event.is_action_pressed("move_up"):
			code_chars[code_cursor] = (code_chars[code_cursor] + 1) % CHARSET.length(); AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
		elif event.is_action_pressed("move_down"):
			code_chars[code_cursor] = (code_chars[code_cursor] - 1 + CHARSET.length()) % CHARSET.length(); AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
		elif event.is_action_pressed("btn_y"):
			autofill_next_mail_code()
			AudioMgr.play_ui("sfx_ui_tab")
			_refresh()
		elif event.is_action_pressed("btn_a"):
			var res := GameState.try_unlock_vault(_current_code_str())
			vault_msg = String(res["msg"])
			AudioMgr.play_ui("sfx_bnet_unlock" if bool(res["ok"]) else "sfx_ui_error")
			_refresh()
		return

	if event.is_action_pressed("btn_y") and (tab_idx == 0 or tab_idx == 1):
		show_full_archive = not show_full_archive; row_idx = 0; AudioMgr.play_ui("sfx_ui_tab"); _refresh()
		return
	if event.is_action_pressed("move_up"):
		row_idx = maxi(0, row_idx - 1); AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
	elif event.is_action_pressed("move_down"):
		row_idx += 1; AudioMgr.play_ui("sfx_ui_cursor"); _refresh()
	elif tab_idx == 3 and event.is_action_pressed("btn_a"):
		var sims: Array[String] = ["SIM1", "SIM2", "SIM3", "SIM4", "SIM5", "SIM6", "SIM7", "SIM8", "SIM9", "SIM10", "SIM11", "SIM12"]
		GameState.active_mission_id = sims[clampi(row_idx, 0, sims.size() - 1)]
		GameState.is_side_or_sim = true
		AudioMgr.play_ui("sfx_ui_confirm")
		SceneRouter.goto("battle")
