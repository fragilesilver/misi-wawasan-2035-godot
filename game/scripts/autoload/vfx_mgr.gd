extends Node
## Loads offline-exported pixelfx PNG + Aseprite JSON sheets into cached SpriteFrames
## and manages a zero-allocation pool of AnimatedSprite2D effects.

var _frames_cache: Dictionary = {}

const VFX_MAP: Dictionary = {
	"emp_blast": "res://assets/vfx/scifi/emp-blast/emp-blast",
	"force_field": "res://assets/vfx/scifi/force-field/force-field",
	"glitch": "res://assets/vfx/scifi/glitch/glitch",
	"energy_core": "res://assets/vfx/scifi/energy-core/energy-core",
	"jetpack": "res://assets/vfx/scifi/jetpack/jetpack",
	"muzzle_smg": "res://assets/vfx/projectiles/muzzle-smg/muzzle-smg",
	"muzzle_shotgun": "res://assets/vfx/projectiles/muzzle-shotgun/muzzle-shotgun",
	"bullet_tracer": "res://assets/vfx/projectiles/bullet-tracer/bullet-tracer",
	"plasma_shot": "res://assets/vfx/projectiles/plasma-shot/plasma-shot",
	"double_slash": "res://assets/vfx/melee/double-slash/double-slash",
	"bullet_impact": "res://assets/vfx/impacts/bullet-impact/bullet-impact",
	"small_explosion": "res://assets/vfx/explosions/small-explosion/small-explosion",
	"big_explosion": "res://assets/vfx/explosions/big-explosion/big-explosion",
	"smoke_bomb": "res://assets/vfx/explosions/smoke-bomb/smoke-bomb",
	"heal": "res://assets/vfx/holy/heal/heal",
	"rain": "res://assets/vfx/weather/rain/rain",
}


func get_sprite_frames(vfx_key: String, loop_override: int = -1) -> SpriteFrames:
	var cache_key := "%s_%d" % [vfx_key, loop_override]
	if _frames_cache.has(cache_key):
		return _frames_cache[cache_key]
	if not VFX_MAP.has(vfx_key):
		return null

	var base_path: String = VFX_MAP[vfx_key]
	var png_path := base_path + ".png"
	var json_path := base_path + ".json"
	if not ResourceLoader.exists(png_path) or not FileAccess.file_exists(json_path):
		return null

	var tex: Texture2D = load(png_path)
	var raw_json := FileAccess.get_file_as_string(json_path)
	var parsed: Variant = JSON.parse_string(raw_json)
	if not (parsed is Dictionary):
		return null

	var data: Dictionary = parsed
	var sf := SpriteFrames.new()
	sf.add_animation("play")

	var fps: float = 15.0
	var should_loop: bool = false
	if data.has("meta") and data["meta"].has("pixelfx"):
		var pfx: Dictionary = data["meta"]["pixelfx"]
		fps = float(pfx.get("fps", 15.0))
		should_loop = bool(pfx.get("loop", false))
	if loop_override == 0:
		should_loop = false
	elif loop_override == 1:
		should_loop = true

	sf.set_animation_speed("play", fps)
	sf.set_animation_loop("play", should_loop)

	var frames_raw: Variant = data.get("frames", [])
	var frame_list: Array = []
	if frames_raw is Array:
		frame_list = frames_raw
	elif frames_raw is Dictionary:
		var keys: Array = frames_raw.keys()
		keys.sort()
		for k in keys:
			frame_list.append(frames_raw[k])

	var step: int = 1
	if frame_list.size() > 40:
		step = 2
	for idx in range(0, frame_list.size(), step):
		var fdata: Dictionary = frame_list[idx]
		var rect_d: Dictionary = fdata.get("frame", {})
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(
			float(rect_d.get("x", 0)),
			float(rect_d.get("y", 0)),
			float(rect_d.get("w", 32)),
			float(rect_d.get("h", 32))
		)
		sf.add_frame("play", atlas)

	_frames_cache[cache_key] = sf
	return sf


func _exit_tree() -> void:
	_frames_cache.clear()


func spawn_one_shot(parent: Node, vfx_key: String, pos: Vector2, scale_vec: Vector2 = Vector2.ONE, flip_h: bool = false, speed_scale: float = 1.0) -> AnimatedSprite2D:
	var sf := get_sprite_frames(vfx_key, 0)
	if sf == null:
		return null
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = sf
	spr.position = pos.round()
	spr.scale = scale_vec
	spr.flip_h = flip_h
	spr.speed_scale = speed_scale
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(spr)
	spr.play("play")
	spr.animation_finished.connect(spr.queue_free, CONNECT_ONE_SHOT)
	return spr
