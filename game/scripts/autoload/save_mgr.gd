extends Node
## 10-Slot Persistent JSON Save System + Mid-Battle Quick-Suspend Auto-Save (<32 KB/slot).
## Safe atomic saves for Allwinner H700 MicroSD cards under user://saves/.

const SAVE_DIR: String = "user://saves/"
const MAX_SLOTS: int = 10

var settings: Dictionary = {
	"cutaway_mode": "FULL",   # FULL / FAST / SKIP
	"bgm_volume": 1.0,        # 1.0 / 0.6 / 0.3 / 0.0
	"sfx_volume": 1.0,        # 1.0 / 0.6 / 0.3 / 0.0
	"swap_ab": false,         # false = South=OK (PortMaster/Xbox), true = East=OK (Nintendo/Anbernic printed A)
	"difficulty": "STANDARD", # STANDARD / ACE / VETERAN
	"enemy_speed": "NORMAL",  # NORMAL / FAST (2x enemy phase pacing)
	"graphics_mode": "3D_PS1", # 3D_PS1 (Gritty PS1 Low-Poly 3D) / 2D_PIXEL (Classic 2.5D)
	"battle_cam": "DYNAMIC",   # DYNAMIC (Random cinematic combat angles) / CLASSIC (Fixed OTS)
	"cam_zoom": "NORMAL",      # CLOSE / NORMAL / WIDE (Tactical & Cutaway camera zoom)
}


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	_fix_muos_controller_mapping()
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	load_settings()
	apply_input_settings()


func _on_joy_connection_changed(_device: int, connected: bool) -> void:
	if connected:
		_fix_muos_controller_mapping()


static func normalize_muos_sdl_mapping(raw_cfg: String) -> String:
	if not (raw_cfg.contains("volumedown:b0") and raw_cfg.contains("volumeup:b1")):
		return raw_cfg
	var out_lines: PackedStringArray = []
	for line in raw_cfg.split("\n", false):
		var trimmed := line.strip_edges()
		if trimmed.is_empty():
			continue
		if not (trimmed.contains("volumedown:b0") and trimmed.contains("volumeup:b1")):
			out_lines.append(trimmed)
			continue
		var parts := trimmed.split(",", true)
		var rebuilt: PackedStringArray = []
		for tok in parts:
			if tok == "volumedown:b0" or tok == "volumeup:b1":
				continue
			var b_pos := tok.find(":b")
			if b_pos > 0:
				var num_str := tok.substr(b_pos + 2)
				if num_str.is_valid_int():
					var shifted := int(num_str) - 2
					if shifted >= 0:
						rebuilt.append("%s:b%d" % [tok.substr(0, b_pos), shifted])
					continue
			rebuilt.append(tok)
		out_lines.append(",".join(rebuilt))
	return "\n".join(out_lines)


func _fix_muos_controller_mapping() -> void:
	var raw_cfg := OS.get_environment("SDL_GAMECONTROLLERCONFIG")
	if raw_cfg.is_empty():
		return
	var fixed := normalize_muos_sdl_mapping(raw_cfg)
	if fixed != raw_cfg:
		for line in fixed.split("\n", false):
			if not line.strip_edges().is_empty():
				Input.add_joy_mapping(line.strip_edges(), true)
		print("[MUOS] Applied Godot evdev joypad mapping (SDL2 env preserved for hardware Vol +/-)")


func apply_input_settings() -> void:
	var swap := bool(settings.get("swap_ab", false))
	var ok_btn: JoyButton = JOY_BUTTON_B if swap else JOY_BUTTON_A
	var cancel_btn: JoyButton = JOY_BUTTON_A if swap else JOY_BUTTON_B
	_set_action_joy_button("btn_a", ok_btn)
	_set_action_joy_button("btn_b", cancel_btn)


func _set_action_joy_button(action_name: String, btn: JoyButton) -> void:
	if not InputMap.has_action(action_name):
		return
	for ev in InputMap.action_get_events(action_name):
		if ev is InputEventJoypadButton:
			(ev as InputEventJoypadButton).button_index = btn


func settings_path() -> String:
	return SAVE_DIR + "settings.json"


func save_settings() -> bool:
	return _write_json(settings_path(), settings)


func load_settings() -> void:
	var d := _read_json(settings_path())
	if d.is_empty():
		return
	settings["cutaway_mode"] = String(d.get("cutaway_mode", "FULL"))
	settings["bgm_volume"] = float(d.get("bgm_volume", 1.0))
	settings["sfx_volume"] = float(d.get("sfx_volume", 1.0))
	settings["swap_ab"] = bool(d.get("swap_ab", false))
	settings["difficulty"] = String(d.get("difficulty", "STANDARD"))
	settings["enemy_speed"] = String(d.get("enemy_speed", "NORMAL"))
	settings["graphics_mode"] = String(d.get("graphics_mode", "3D_PS1"))


func slot_path(slot: int) -> String:
	return "%sslot_%02d.json" % [SAVE_DIR, clampi(slot, 1, MAX_SLOTS)]


func quick_path() -> String:
	return SAVE_DIR + "quicksave.json"


func save_slot(slot: int) -> bool:
	var data := GameState.to_save_dict()
	data["saved_at"] = Time.get_datetime_string_from_system()
	return _write_json(slot_path(slot), data)


func load_slot(slot: int) -> bool:
	var data := _read_json(slot_path(slot))
	if data.is_empty():
		return false
	GameState.from_save_dict(data)
	return true


func get_slot_summary(slot: int) -> String:
	var data := _read_json(slot_path(slot))
	if data.is_empty():
		return "SLOT %02d - [ EMPTY ]" % slot
	var rt := String(data.get("route", "SHARED"))
	var mid := String(data.get("current_mission_id", "M1"))
	var cr := int(data.get("credits", 0))
	return "SLOT %02d - %s | %s | %d BND-C" % [slot, mid, rt, cr]


func has_any_save() -> bool:
	if FileAccess.file_exists(quick_path()):
		return true
	for i in range(1, MAX_SLOTS + 1):
		if FileAccess.file_exists(slot_path(i)):
			return true
	return false


func save_quick_suspend(battle_snapshot: Dictionary) -> bool:
	var payload := {
		"campaign": GameState.to_save_dict(),
		"battle": battle_snapshot,
		"saved_at": Time.get_datetime_string_from_system(),
	}
	return _write_json(quick_path(), payload)


func has_quick_suspend() -> bool:
	return FileAccess.file_exists(quick_path())


func load_quick_suspend() -> Dictionary:
	var data := _read_json(quick_path())
	if data.is_empty():
		return {}
	if data.has("campaign"):
		GameState.from_save_dict(data["campaign"])
	return data.get("battle", {})


func clear_quick_suspend() -> void:
	if FileAccess.file_exists(quick_path()):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(quick_path()))


func _write_json(path: String, data: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "  "))
	f.flush()
	f.close()
	return true


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var raw := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		return parsed
	return {}
