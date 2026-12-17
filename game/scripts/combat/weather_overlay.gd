class_name WeatherOverlay
extends Node2D
## Zero-VRAM procedural 640x480 district weather overlay for Allwinner H700 (Mali-G31).
## Supports MIST (Tutong/Bio-Dome), GALE (SOAS/Belait), and FIREFLIES (Temburong canopy).

var mode: String = "NONE"  # MIST / GALE / FIREFLIES / NONE
var _t: float = 0.0
var _particles: Array[Dictionary] = []


func configure(weather_mode: String) -> void:
	mode = weather_mode
	_particles.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = weather_mode.hash()
	match mode:
		"MIST":
			for i in range(9):
				_particles.append({
					"x": rng.randf_range(0.0, 640.0),
					"y": 40.0 + float(i) * 44.0 + rng.randf_range(-10.0, 10.0),
					"w": rng.randf_range(140.0, 260.0),
					"h": rng.randf_range(16.0, 30.0),
					"spd": rng.randf_range(14.0, 28.0),
					"a": rng.randf_range(0.07, 0.14),
				})
		"GALE":
			for _i in range(28):
				_particles.append({
					"x": rng.randf_range(0.0, 640.0),
					"y": rng.randf_range(24.0, 440.0),
					"len": rng.randf_range(22.0, 48.0),
					"spd": rng.randf_range(340.0, 520.0),
					"a": rng.randf_range(0.18, 0.38),
				})
		"FIREFLIES":
			for _i in range(22):
				_particles.append({
					"x": rng.randf_range(20.0, 620.0),
					"y": rng.randf_range(36.0, 420.0),
					"phase": rng.randf_range(0.0, TAU),
					"spd": rng.randf_range(0.9, 2.2),
					"gold": rng.randf() < 0.65,
				})
	queue_redraw()


func _process(delta: float) -> void:
	if mode == "NONE" or _particles.is_empty():
		return
	_t += delta
	match mode:
		"MIST":
			for p in _particles:
				p["x"] = fmod(float(p["x"]) + float(p["spd"]) * delta + 260.0, 900.0) - 260.0
		"GALE":
			for p in _particles:
				var nx: float = float(p["x"]) - float(p["spd"]) * delta
				var ny: float = float(p["y"]) + float(p["spd"]) * 0.24 * delta
				if nx < -60.0 or ny > 460.0:
					nx = 680.0 + fmod(absf(nx), 120.0)
					ny = fmod(ny + 80.0, 380.0) + 24.0
				p["x"] = nx
				p["y"] = ny
	queue_redraw()


func _draw() -> void:
	match mode:
		"MIST":
			for p in _particles:
				var col := Color(0.70, 0.90, 0.88, float(p["a"]))
				draw_rect(Rect2(roundf(float(p["x"])), roundf(float(p["y"])), float(p["w"]), float(p["h"])), col)
		"GALE":
			for p in _particles:
				var x := roundf(float(p["x"]))
				var y := roundf(float(p["y"]))
				var ln := float(p["len"])
				draw_line(Vector2(x, y), Vector2(x + ln, y - ln * 0.24), Color(0.82, 0.96, 1.0, float(p["a"])), 1.0)
		"FIREFLIES":
			for p in _particles:
				var ph: float = float(p["phase"]) + _t * float(p["spd"])
				var px := roundf(float(p["x"]) + sin(ph) * 10.0)
				var py := roundf(float(p["y"]) + cos(ph * 0.8) * 7.0)
				var glow := 0.30 + 0.65 * (0.5 + 0.5 * sin(ph * 2.1))
				var col := Color(1.0, 0.84, 0.40, glow) if bool(p["gold"]) else Color(0.44, 1.0, 0.91, glow)
				draw_rect(Rect2(px, py, 2, 2), col)
				draw_rect(Rect2(px - 1, py - 1, 4, 4), Color(col.r, col.g, col.b, glow * 0.25))
