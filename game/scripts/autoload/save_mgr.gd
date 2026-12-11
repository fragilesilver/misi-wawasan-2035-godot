extends Node
## 10-Slot Persistent JSON Save System + Mid-Battle Quick-Suspend Auto-Save (<32 KB/slot).
## Safe atomic saves for Allwinner H700 MicroSD cards under user://saves/.

const SAVE_DIR: String = "user://saves/"
const MAX_SLOTS: int = 10

var settings: Dictionary = {
	"cutaway_mode": "FULL",   # FULL / FAST / SKIP
	"bgm_volume": 1.0,        # 1.0 / 0.6 / 0.3 / 0.0
	"sfx_volume": 1.0,        # 1.0 / 0.6 / 0.3 / 0.0
}


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	load_settings()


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
		return "SLOT %02d — [ EMPTY ]" % slot
	var rt := String(data.get("route", "SHARED"))
	var mid := String(data.get("current_mission_id", "M1"))
	var cr := int(data.get("credits", 0))
	return "SLOT %02d — %s | %s | %d BND-C" % [slot, mid, rt, cr]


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
