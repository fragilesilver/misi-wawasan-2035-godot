extends CanvasLayer
## Mode-Isolated Scene Router (PS1 Overlay Discipline for <=300 MB RAM on H700).

const SCENES: Dictionary = {
	"title": "res://scenes/title_screen.tscn",
	"hub": "res://scenes/campaign_hub.tscn",
	"hangar": "res://scenes/hangar_screen.tscn",
	"bnet": "res://scenes/bnet_terminal.tscn",
	"battle": "res://scenes/main_battle.tscn",
}

var _fade: ColorRect
var _transitioning: bool = false


func _ready() -> void:
	layer = 100
	_fade = ColorRect.new()
	_fade.color = Color("#0B1220")
	_fade.size = Vector2(640, 480)
	_fade.modulate.a = 0.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)


func goto(scene_key: String) -> void:
	if _transitioning or not SCENES.has(scene_key):
		return
	_transitioning = true
	var tw := create_tween()
	tw.tween_property(_fade, "modulate:a", 1.0, 0.14)
	await tw.finished
	get_tree().change_scene_to_file(SCENES[scene_key])
	await get_tree().process_frame
	var tw2 := create_tween()
	tw2.tween_property(_fade, "modulate:a", 0.0, 0.14)
	await tw2.finished
	_transitioning = false
