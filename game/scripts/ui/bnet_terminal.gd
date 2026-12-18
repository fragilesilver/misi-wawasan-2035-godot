class_name BNetTerminal
extends Control
## FM3-Inspired B-NET 2035 Sovereign Intranet Terminal (640x480, 100% D-Pad-Native):
## 5 L1/R1 Tabs: SURAT-E (Mail) | SUARA BRUNEI | ARKIB PERISAI (Passcode Vault) | SIMULASI TEMPUR | GLOSARI.

const TABS: Array[String] = ["SURAT-E", "SUARA BRUNEI", "ARKIB PERISAI", "SIMULASI", "GLOSARI"]
const CHARSET: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

var tab_idx: int = 0
var row_idx: int = 0
var show_full_archive: bool = false

# Passcode Wheel state for ARKIB PERISAI (6-char D-Pad wheel + quick-fill spotted codes!)
var code_chars: Array[int] = [10, 4, 17, 8, 18, 26]  # Defaults to K-E-R-I-S-0 for fast testing/onboarding
var code_cursor: int = 0
var vault_msg: String = "Enter 6-char passcode from SURAT-E mail clues using D-Pad, then press [A]!"

var _tab_lbl: Label
var _left_lbl: Label
var _right_lbl: Label
var _prompt_lbl: Label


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

	var top := ColorRect.new()
	top.color = Color("#112138")
	top.size = Vector2(640, 34)
	add_child(top)
	_tab_lbl = _lbl(Vector2(10, 8), Vector2(620, 20), Color("#4CE0D2"), 11)
	add_child(_tab_lbl)

	var lp := _panel(Vector2(10, 44), Vector2(246, 402), Color("#4CE0D2"))
	add_child(lp)
	_left_lbl = _lbl(Vector2(10, 10), Vector2(226, 382), Color("#F1F5F9"), 10)
	_left_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	lp.add_child(_left_lbl)

	var rp := _panel(Vector2(266, 44), Vector2(364, 402), Color("#E6B84C"))
	add_child(rp)
	_right_lbl = _lbl(Vector2(12, 12), Vector2(340, 378), Color("#F1F5F9"), 11)
	_right_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	rp.add_child(_right_lbl)

	var bot := ColorRect.new()
	bot.color = Color("#060B14")
	bot.position = Vector2(0, 456)
	bot.size = Vector2(640, 24)
	add_child(bot)
	_prompt_lbl = _lbl(Vector2(10, 460), Vector2(620, 18), Color("#94A3B8"), 10)
	add_child(_prompt_lbl)


func _panel(pos: Vector2, sz: Vector2, col: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(0.05, 0.09, 0.16, 0.96)
	r.position = pos
	r.size = sz
	for rect in [Rect2(0, 0, sz.x, 1), Rect2(0, sz.y - 1, sz.x, 1), Rect2(0, 0, 1, sz.y), Rect2(sz.x - 1, 0, 1, sz.y)]:
		var l := ColorRect.new()
		l.color = col
		l.position = rect.position
		l.size = rect.size
		r.add_child(l)
	return r


func _lbl(pos: Vector2, sz: Vector2, col: Color, fsize: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = sz
	l.add_theme_color_override("font_color", col)
	l.add_theme_font_size_override("font_size", fsize)
	return l


func _current_code_str() -> String:
	var s := ""
	for c in code_chars:
		s += CHARSET.substr(c % CHARSET.length(), 1)
	return s


func _refresh() -> void:
	var hdr: PackedStringArray = ["B-NET 2035 :: "]
	for i in range(TABS.size()):
		hdr.append(("[%s]" if i == tab_idx else " %s ") % TABS[i])
	_tab_lbl.text = " ".join(hdr)

	match tab_idx:
		0: # SURAT-E (Progressive Campaign Unlock + Optional Full Archive)
			var total_mail := CampaignDatabase.get_bnet_mail().size()
			var mail := CampaignDatabase.get_unlocked_bnet_mail(GameState.completed_missions, GameState.ng_plus_count, show_full_archive)
			row_idx = clampi(row_idx, 0, maxi(0, mail.size() - 1))
			var arch_tag := " [ALL]" if show_full_archive else ""
			var ls: PackedStringArray = ["INBOX (%d/%d)%s:" % [mail.size(), total_mail, arch_tag], ""]
			for i in range(mail.size()):
				ls.append(("> " if i == row_idx else "  ") + String(mail[i]["subj"]))
			if mail.size() < total_mail and not show_full_archive:
				ls.append("")
				ls.append("(Clear more missions to receive %d encrypted messages, or press [Y] for Archive)" % (total_mail - mail.size()))
			_left_lbl.text = "\n".join(ls)
			var m: Dictionary = mail[row_idx]
			_right_lbl.text = "FROM: %s\nSUBJ: %s\n--------------------------------\n\n%s" % [
				String(m["from"]), String(m["subj"]), String(m["body"])
			]
			_prompt_lbl.text = "[L1/R1] Tab  [Up/Down] Select  [Y] Archive  [B] Return to Hub"

		1: # SUARA BRUNEI (Progressive News Feed)
			var total_feeds := CampaignDatabase.get_bnet_feeds().size()
			var feeds := CampaignDatabase.get_unlocked_bnet_feeds(GameState.completed_missions, GameState.ng_plus_count, show_full_archive)
			row_idx = clampi(row_idx, 0, maxi(0, feeds.size() - 1))
			var ls: PackedStringArray = ["PUBLIC BULLETINS (%d/%d):" % [feeds.size(), total_feeds], ""]
			for i in range(feeds.size()):
				ls.append(("> " if i == row_idx else "  ") + String(feeds[i]["title"]))
			_left_lbl.text = "\n".join(ls)
			var fd: Dictionary = feeds[row_idx]
			_right_lbl.text = "%s\n%s\n--------------------------------\n\n%s" % [
				String(fd["source"]), String(fd["title"]), String(fd["body"])
			]
			_prompt_lbl.text = "[L1/R1] Tab  [Up/Down] Browse  [Y] Archive  [B] Return to Hub"

		2: # ARKIB PERISAI (PASSCODE VAULT)
			var vaults := CampaignDatabase.get_bnet_vaults()
			var ls: PackedStringArray = ["VAULT DIRECTORY (%d/7):" % GameState.bnet_unlocked_vaults.size(), ""]
			for v in vaults:
				var unlocked := String(v["code"]) in GameState.bnet_unlocked_vaults
				ls.append(("[OPEN] " if unlocked else "[LOCK] ") + String(v["name"]))
			_left_lbl.text = "\n".join(ls)

			var disp := ""
			for i in range(6):
				var ch := CHARSET.substr(code_chars[i] % CHARSET.length(), 1)
				disp += ("[%s] " if i == code_cursor else " %s  ") % ch
			_right_lbl.text = "ARKIB PERISAI // DECRYPTION TERMINAL\n\nPASSCODE INPUT:\n\n  %s\n\nSTATUS:\n%s\n\nTIP: Check SURAT-E mail threads for 6-character passcodes (e.g. KERIS0, TAMOI4, GEMA04, WAWAS5)!" % [disp, vault_msg]
			_prompt_lbl.text = "[Left/Right] Digit  [Up/Down] Change Char  [A] Decrypt  [L1/R1] Tab  [B] Hub"

		3: # SIMULASI TEMPUR (12-TRIAL VR COMBAT SIM)
			var sims: Array[String] = ["SIM1", "SIM2", "SIM3", "SIM4", "SIM5", "SIM6", "SIM7", "SIM8", "SIM9", "SIM10", "SIM11", "SIM12"]
			row_idx = clampi(row_idx, 0, sims.size() - 1)
			var win_sz := 11
			var s0 := clampi(row_idx - 5, 0, maxi(0, sims.size() - win_sz))
			var s1 := mini(sims.size(), s0 + win_sz)
			var ls: PackedStringArray = ["VR SIMULATOR (%d/12):" % (row_idx + 1), ""]
			for i in range(s0, s1):
				var sid := sims[i]
				var sm := CampaignDatabase.get_mission(sid)
				var rk := String(GameState.mission_ranks.get(sid, ""))
				var badge := (" [%s]" % rk) if not rk.is_empty() else ""
				ls.append((">> " if i == row_idx else "   ") + String(sm["title"]).replace(" (VR)", "") + badge)
			_left_lbl.text = "\n".join(ls)
			var cur_sid := sims[row_idx]
			var cur_s := CampaignDatabase.get_mission(cur_sid)
			var cur_rk := String(GameState.mission_ranks.get(cur_sid, "UNRANKED"))
			_right_lbl.text = "%s\n\nDISTRICT: %s  |  WEATHER: %s\nVR PAYOUT: %d BND-C  |  BEST: [%s]\n\n%s\n\nZero risk! Test custom Hangar builds, farm credits & Weapon XP, and earn S-Ranks!\n\nPress [A] to Launch Simulation." % [
				String(cur_s["title"]), String(cur_s["district"]), String(cur_s["weather"]),
				int(cur_s["reward"]), cur_rk, String(cur_s["intro"][0]["t"])
			]
			_prompt_lbl.text = "[Up/Down] Scroll 12 Trials   [A / Z] Launch VR   [L1/R1] Tab   [B] Hub"

		4: # GLOSARI
			var gl := CampaignDatabase.get_glossary()
			row_idx = clampi(row_idx, 0, gl.size() - 1)
			var ls: PackedStringArray = ["BRUNEI & TECH GLOSSARY:", ""]
			for i in range(gl.size()):
				ls.append(("> " if i == row_idx else "  ") + String(gl[i]["term"]))
			_left_lbl.text = "\n".join(ls)
			var item: Dictionary = gl[row_idx]
			_right_lbl.text = "TERM: %s\n--------------------------------\n\n%s" % [String(item["term"]), String(item["def"])]
			_prompt_lbl.text = "[L1/R1] Switch Tab   [Up/Down] Browse Terms   [B / X] Return to Hub"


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
			code_cursor = (code_cursor - 1 + 6) % 6
			AudioMgr.play_ui("sfx_ui_cursor")
			_refresh()
		elif event.is_action_pressed("move_right"):
			code_cursor = (code_cursor + 1) % 6
			AudioMgr.play_ui("sfx_ui_cursor")
			_refresh()
		elif event.is_action_pressed("move_up"):
			code_chars[code_cursor] = (code_chars[code_cursor] + 1) % CHARSET.length()
			AudioMgr.play_ui("sfx_ui_cursor")
			_refresh()
		elif event.is_action_pressed("move_down"):
			code_chars[code_cursor] = (code_chars[code_cursor] - 1 + CHARSET.length()) % CHARSET.length()
			AudioMgr.play_ui("sfx_ui_cursor")
			_refresh()
		elif event.is_action_pressed("btn_a"):
			var res := GameState.try_unlock_vault(_current_code_str())
			vault_msg = String(res["msg"])
			AudioMgr.play_ui("sfx_bnet_unlock" if bool(res["ok"]) else "sfx_ui_error")
			_refresh()
		return

	if event.is_action_pressed("btn_y") and (tab_idx == 0 or tab_idx == 1):
		show_full_archive = not show_full_archive
		row_idx = 0
		AudioMgr.play_ui("sfx_ui_tab")
		_refresh()
		return
	if event.is_action_pressed("move_up"):
		row_idx = maxi(0, row_idx - 1)
		AudioMgr.play_ui("sfx_ui_cursor")
		_refresh()
	elif event.is_action_pressed("move_down"):
		row_idx += 1
		AudioMgr.play_ui("sfx_ui_cursor")
		_refresh()
	elif tab_idx == 3 and event.is_action_pressed("btn_a"):
		var sims: Array[String] = ["SIM1", "SIM2", "SIM3", "SIM4", "SIM5", "SIM6", "SIM7", "SIM8", "SIM9", "SIM10", "SIM11", "SIM12"]
		GameState.active_mission_id = sims[clampi(row_idx, 0, sims.size() - 1)]
		GameState.is_side_or_sim = true
		AudioMgr.play_ui("sfx_ui_confirm")
		SceneRouter.goto("battle")
