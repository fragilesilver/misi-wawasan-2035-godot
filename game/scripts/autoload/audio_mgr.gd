extends Node
## Lightweight 16-voice pooled AudioManager compliant with Allwinner H700 <=40 MB RAM cap.

const SFX_POOL_SIZE: int = 12
const SFX_DIR: String = "res://assets/audio/sfx/"
const BGM_DIR: String = "res://assets/audio/bgm/"
const AMB_DIR: String = "res://assets/audio/ambience/"

var _bgm_player: AudioStreamPlayer
var _amb_player: AudioStreamPlayer
var _ui_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _sfx_cache: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = -8.0
	add_child(_bgm_player)

	_amb_player = AudioStreamPlayer.new()
	_amb_player.volume_db = -14.0
	add_child(_amb_player)

	_ui_player = AudioStreamPlayer.new()
	_ui_player.volume_db = -4.0
	add_child(_ui_player)

	for i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.volume_db = -2.0
		add_child(p)
		_sfx_pool.append(p)


func _exit_tree() -> void:
	if _bgm_player != null:
		_bgm_player.stop()
		_bgm_player.stream = null
	if _amb_player != null:
		_amb_player.stop()
		_amb_player.stream = null
	if _ui_player != null:
		_ui_player.stop()
		_ui_player.stream = null
	for p in _sfx_pool:
		p.stop()
		p.stream = null
	_sfx_cache.clear()


func apply_volume_settings() -> void:
	var bv := clampf(float(SaveMgr.settings.get("bgm_volume", 1.0)), 0.0, 1.0)
	var sv := clampf(float(SaveMgr.settings.get("sfx_volume", 1.0)), 0.0, 1.0)
	if _bgm_player != null:
		_bgm_player.volume_db = -80.0 if bv <= 0.01 else linear_to_db(bv * 0.42)
	if _amb_player != null:
		_amb_player.volume_db = -80.0 if sv <= 0.01 else linear_to_db(sv * 0.22)
	var sfx_db := -80.0 if sv <= 0.01 else linear_to_db(sv * 0.80)
	if _ui_player != null:
		_ui_player.volume_db = sfx_db - 2.0
	for p in _sfx_pool:
		p.volume_db = sfx_db


func play_ambience(amb_name: String) -> void:
	apply_volume_settings()
	if amb_name.is_empty():
		stop_ambience()
		return
	var path := AMB_DIR + amb_name + ".ogg"
	if not ResourceLoader.exists(path):
		stop_ambience()
		return
	var stream: AudioStream = load(path)
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	if _amb_player.stream == stream and _amb_player.playing:
		return
	_amb_player.stream = stream
	_amb_player.play()


func stop_ambience() -> void:
	if _amb_player != null:
		_amb_player.stop()
		_amb_player.stream = null


func play_bgm(track_name: String) -> void:
	apply_volume_settings()
	var path := BGM_DIR + track_name + ".ogg"
	if not ResourceLoader.exists(path):
		return
	var stream: AudioStream = load(path)
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	if _bgm_player.stream == stream and _bgm_player.playing:
		return
	_bgm_player.stream = stream
	_bgm_player.play()


func duck_bgm(ducked: bool) -> void:
	var target_db := -12.0 if ducked else -8.0
	var tw := create_tween()
	tw.tween_property(_bgm_player, "volume_db", target_db, 0.18)


func play_ui(sfx_name: String, pitch_jitter: float = 0.04) -> void:
	var stream := _get_sfx(sfx_name)
	if stream == null:
		return
	_ui_player.stream = stream
	_ui_player.pitch_scale = 1.0 + _rng.randf_range(-pitch_jitter, pitch_jitter)
	_ui_player.play()


func play_sfx(sfx_name: String, pitch_jitter: float = 0.05, pitch_offset: float = 0.0) -> void:
	var stream := _get_sfx(sfx_name)
	if stream == null:
		return
	var player := _sfx_pool[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % SFX_POOL_SIZE
	player.stream = stream
	player.pitch_scale = clampf(1.0 + pitch_offset + _rng.randf_range(-pitch_jitter, pitch_jitter), 0.5, 2.0)
	player.play()


func _get_sfx(sfx_name: String) -> AudioStream:
	if _sfx_cache.has(sfx_name):
		return _sfx_cache[sfx_name]
	var path := SFX_DIR + sfx_name + ".wav"
	if not ResourceLoader.exists(path):
		return null
	var stream: AudioStream = load(path)
	_sfx_cache[sfx_name] = stream
	return stream
