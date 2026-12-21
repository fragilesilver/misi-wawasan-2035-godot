class_name CutawayStage
extends CanvasLayer
## 2.5D Side-Angle Cinematic Battle Cutaway (640x480)
## Renders 3-layer Cyber-Kampong Ayer parallax, 96x96 layered modular mechs,
## Skill Chain cut-ins, pixelfx VFX sheets, hit-stop, pixel screen shake, and counters.

signal sequence_finished

const PALETTE_SHADER: Shader = preload("res://shaders/mech_palette_swap.gdshader")

var _root: Node2D
var _stage_shake: Node2D
var _bg_sky: Sprite2D
var _bg_mid: Sprite2D
var _bg_ground: Sprite2D
var _vfx_layer: Node2D
var _left_mech: Node2D
var _right_mech: Node2D
var _left_mat: ShaderMaterial
var _right_mat: ShaderMaterial

var _ui_panel: Control
var _lbl_left: Label
var _lbl_right: Label
var _top_bars: Control
var _left_portrait: TextureRect
var _right_portrait: TextureRect
var _cur_left_u: MechUnit = null
var _cur_right_u: MechUnit = null
var _left_hp_r: float = 1.0
var _right_hp_r: float = 1.0
var _right_hex_r: float = 0.0
var _banner_bg: ColorRect
var _banner_lbl: Label
var _banner_portrait: TextureRect
var _prompt_lbl: PromptBar

var _skip_requested: bool = false
var _is_playing: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	layer = 20
	visible = false
	_rng.randomize()
	_build_stage()


func _build_stage() -> void:
	_root = Node2D.new()
	_root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_root)

	_stage_shake = Node2D.new()
	_root.add_child(_stage_shake)

	# Full-screen 3-layer dynamic district parallax backdrop (FM3 full-bleed combat stage — Images 2, 5, 6!)
	_bg_sky = Sprite2D.new()
	_bg_sky.centered = false
	_bg_sky.position = Vector2(0, 0)
	_bg_sky.scale = Vector2(2, 2.2)
	_stage_shake.add_child(_bg_sky)

	_bg_mid = Sprite2D.new()
	_bg_mid.centered = false
	_bg_mid.position = Vector2(0, 20)
	_bg_mid.scale = Vector2(2, 2.1)
	_stage_shake.add_child(_bg_mid)

	_bg_ground = Sprite2D.new()
	_bg_ground.centered = false
	_bg_ground.position = Vector2(0, 316)
	_bg_ground.scale = Vector2(2, 2.2)
	_stage_shake.add_child(_bg_ground)
	set_district_backdrop("BRUNEI_MUARA")

	# Left & Right 96x96 modular mech rigs
	_left_mat = ShaderMaterial.new()
	_left_mat.shader = PALETTE_SHADER
	_right_mat = ShaderMaterial.new()
	_right_mat.shader = PALETTE_SHADER

	_left_mech = Node2D.new()
	_left_mech.position = Vector2(180, 276)
	_stage_shake.add_child(_left_mech)

	_right_mech = Node2D.new()
	_right_mech.position = Vector2(460, 276)
	_stage_shake.add_child(_right_mech)

	_vfx_layer = Node2D.new()
	_stage_shake.add_child(_vfx_layer)

	# Authentic FM3 Bottom Mirrored Dual Combat HUD (Images 2, 5, 6!)
	_ui_panel = Control.new()
	_ui_panel.size = Vector2(640, 480)
	add_child(_ui_panel)

	var bot_scrim := ColorRect.new()
	bot_scrim.color = Color(0.02, 0.03, 0.06, 0.96)
	bot_scrim.position = Vector2(0, 368)
	bot_scrim.size = Vector2(640, 88)
	_ui_panel.add_child(bot_scrim)

	_left_portrait = TextureRect.new()
	_left_portrait.position = Vector2(6, 376)
	_left_portrait.size = Vector2(62, 72)
	_left_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ui_panel.add_child(_left_portrait)

	_right_portrait = TextureRect.new()
	_right_portrait.position = Vector2(572, 376)
	_right_portrait.size = Vector2(62, 72)
	_right_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ui_panel.add_child(_right_portrait)

	_top_bars = Control.new()
	_top_bars.position = Vector2(0, 368)
	_top_bars.size = Vector2(640, 88)
	_top_bars.draw.connect(_draw_cutaway_bars)
	_ui_panel.add_child(_top_bars)

	_lbl_left = _make_label(Vector2(74, 370), Vector2(220, 14), Color("#A5F3FC"), 9)
	_lbl_left.add_theme_color_override("font_outline_color", Color("#000000"))
	_lbl_left.add_theme_constant_override("outline_size", 2)
	_ui_panel.add_child(_lbl_left)

	_lbl_right = _make_label(Vector2(346, 370), Vector2(220, 14), Color("#FEF08A"), 9)
	_lbl_right.add_theme_color_override("font_outline_color", Color("#000000"))
	_lbl_right.add_theme_constant_override("outline_size", 2)
	_lbl_right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ui_panel.add_child(_lbl_right)

	# Dynamic Skill Chain / Counter Cut-in Banner (Top of full-bleed stage)
	_banner_bg = UiTheme.make_fm3_silver_bar(Vector2(10, 12), Vector2(620, 34), 0.90)
	_banner_bg.visible = false
	_ui_panel.add_child(_banner_bg)

	_banner_portrait = TextureRect.new()
	_banner_portrait.position = Vector2(8, 2)
	_banner_portrait.size = Vector2(30, 30)
	_banner_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_banner_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_banner_bg.add_child(_banner_portrait)

	_banner_lbl = _make_label(Vector2(46, 7), Vector2(564, 22), Color("#FFF0B3"), 13)
	_banner_bg.add_child(_banner_lbl)

	# Bottom console button glyph hint bar
	_prompt_lbl = PromptBar.new()
	_prompt_lbl.position = Vector2(0, 456)
	_prompt_lbl.size = Vector2(640, 24)
	_prompt_lbl.text = "[HOLD A] 2x Fast-Forward    [Y] Skip Cutaway"
	_ui_panel.add_child(_prompt_lbl)


func set_district_backdrop(district: String) -> void:
	var prefix := "kampong_ayer"
	match district:
		"TUTONG": prefix = "tutong"
		"BELAIT": prefix = "belait"
		"TEMBURONG": prefix = "temburong"
	_bg_sky.texture = load("res://assets/backdrops/%s_sky.png" % prefix)
	_bg_mid.texture = load("res://assets/backdrops/%s_mid.png" % prefix)
	_bg_ground.texture = load("res://assets/backdrops/%s_ground.png" % prefix)


func _make_label(pos: Vector2, sz: Vector2, col: Color, fsize: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = sz
	l.add_theme_color_override("font_color", col)
	l.add_theme_font_size_override("font_size", fsize)
	return l


func _input(event: InputEvent) -> void:
	if not _is_playing:
		return
	if event.is_action_pressed("btn_y"):
		_skip_requested = true


func play_exchange(
	attacker: MechUnit, defender: MechUnit, weapon: WeaponData,
	atk_result: Dictionary, counter_weapon: WeaponData, counter_result: Dictionary,
	counter_ap_spent: int
) -> void:
	var cmode := String(SaveMgr.settings.get("cutaway_mode", "FULL"))
	if cmode == "SKIP":
		AudioMgr.play_sfx(weapon.sfx_fire)
		await get_tree().create_timer(0.18).timeout
		sequence_finished.emit()
		return

	_is_playing = true
	_skip_requested = false
	visible = true
	AudioMgr.duck_bgm(true)

	# Rebuild 96x96 modular cutaway sprites for both combatants
	_build_cutaway_rig(_left_mech, _left_mat, attacker, false)
	_build_cutaway_rig(_right_mech, _right_mat, defender, true)
	_left_mech.position = Vector2(180, 316)
	_right_mech.position = Vector2(460, 316)
	_bg_mid.position = Vector2(0, 48)
	_bg_ground.position = Vector2(0, 344)
	_banner_bg.visible = false
	_update_telemetry(attacker, defender)

	await _wait(0.22)
	# 1. Attacker volley
	await _animate_volley(attacker, defender, weapon, atk_result, true)
	_update_telemetry(attacker, defender)

	# 2. Defender counter-attack if executed
	if not counter_result.is_empty() and counter_weapon != null and not _skip_requested:
		await _show_banner(defender, "COUNTER-ATTACK!  (-%d AP)" % counter_ap_spent, Color("#F4A261"))
		AudioMgr.play_sfx("sfx_ui_tab")
		await _wait(0.22)
		await _animate_volley(defender, attacker, counter_weapon, counter_result, false)
		_update_telemetry(attacker, defender)

	await _wait(0.32)
	_banner_bg.visible = false
	visible = false
	_is_playing = false
	AudioMgr.duck_bgm(false)
	sequence_finished.emit()


func _animate_volley(
	actor: MechUnit, target: MechUnit, weapon: WeaponData, res: Dictionary, actor_on_left: bool
) -> void:
	if _skip_requested:
		return
	var actor_node := _left_mech if actor_on_left else _right_mech
	var target_node := _right_mech if actor_on_left else _left_mech
	var target_mat := _right_mat if actor_on_left else _left_mat
	var dir := 1.0 if actor_on_left else -1.0

	# Skill Chain Cut-In Banner (readable FM3 hold!)
	var skills: Array = res.get("triggered_skills", [])
	if not skills.is_empty():
		var chain_txt := " >> " + " -> ".join(skills) + (" (CHAIN x%d!)" % skills.size() if skills.size() > 1 else "!")
		await _show_banner(actor, chain_txt, Color("#FFF0B3"))
		AudioMgr.play_sfx("sfx_ui_skill_chain", 0.02, float(skills.size() - 1) * 0.12)
		VfxMgr.spawn_one_shot(_vfx_layer, "energy_core", actor_node.position + Vector2(0, -16), Vector2(1.4, 1.4), not actor_on_left, _speed())
		await _wait(0.75)

	# Melee lunge or ranged recoil + 2.5D midground parallax camera pan
	var orig_pos := actor_node.position
	if weapon.family == WeaponData.Family.MELEE:
		var tw := create_tween()
		tw.tween_property(actor_node, "position", target_node.position - Vector2(dir * 72, 0), 0.16 / _speed())
		tw.parallel().tween_property(_bg_mid, "position:x", -dir * 10.0, 0.16 / _speed())
		tw.parallel().tween_property(_bg_ground, "position:x", -dir * 18.0, 0.16 / _speed())
		await tw.finished

	var hits: Array = res.get("hit_events", [])
	var max_visual_hits := mini(hits.size(), 6)
	for i in range(max_visual_hits):
		if _skip_requested:
			break
		var ev: Dictionary = hits[i]
		AudioMgr.play_sfx(weapon.sfx_fire)
		# Muzzle or slash VFX
		var muzzle_pos := actor_node.position + Vector2(dir * 42, -16)
		if weapon.family == WeaponData.Family.MELEE:
			VfxMgr.spawn_one_shot(_vfx_layer, "double_slash", target_node.position + Vector2(-dir * 12, -14), Vector2(1.6, 1.6), not actor_on_left, _speed())
		elif weapon.family == WeaponData.Family.EMP:
			VfxMgr.spawn_one_shot(_vfx_layer, "emp_blast", target_node.position + Vector2(0, -16), Vector2(1.5, 1.5), false, _speed())
		else:
			VfxMgr.spawn_one_shot(_vfx_layer, weapon.vfx_muzzle, muzzle_pos, Vector2(1.4, 1.4), not actor_on_left, _speed())
			var tracer := "plasma_shot" if weapon.sfx_fire == "sfx_wpn_plasma_invader" else "bullet_tracer"
			VfxMgr.spawn_one_shot(_vfx_layer, tracer, (muzzle_pos + target_node.position) * 0.5 + Vector2(0, -10), Vector2(1.6, 1.6), not actor_on_left, _speed())

		# Heavy actor recoil nudge & readable impact beat
		actor_node.position.x -= dir * 6.0
		await _wait(0.11)
		actor_node.position.x += dir * 6.0

		var impact_pos := target_node.position + Vector2(_rng.randf_range(-14, 14), _rng.randf_range(-34, 4))
		if bool(ev.get("hit", false)):
			var dmg: int = int(ev.get("dmg", 0))
			var is_hex := bool(ev.get("hex_hit", false))
			var shielded := bool(ev.get("shielded", false))
			if is_hex:
				AudioMgr.play_sfx("sfx_hit_shield_shatter" if bool(ev.get("hex_shattered", false)) else "sfx_hit_shield_metal")
				VfxMgr.spawn_one_shot(_vfx_layer, "force_field", target_node.position + Vector2(0, -16), Vector2(1.6, 1.6), false, _speed())
				_spawn_popup(impact_pos, "HEX SHATTER!" if bool(ev.get("hex_shattered", false)) else "HEX -%d" % dmg, Color("#A855F7"))
			elif shielded:
				AudioMgr.play_sfx("sfx_hit_shield_metal")
				VfxMgr.spawn_one_shot(_vfx_layer, "bullet_impact", impact_pos, Vector2(1.3, 1.3), false, _speed())
				_spawn_popup(impact_pos, "SHIELD -%d" % dmg, Color("#4CE0D2"))
			else:
				AudioMgr.play_sfx("sfx_hit_armor")
				VfxMgr.spawn_one_shot(_vfx_layer, weapon.vfx_impact, impact_pos, Vector2(1.4, 1.4), false, _speed())
				var p_lbl := String(ev.get("part", "")).to_upper()
				_spawn_popup(impact_pos, "-%d %s" % [dmg, p_lbl], Color("#FFD166"))

			# Hit flash + directional recoil + integer shake + crisp hit-stop
			target_mat.set_shader_parameter("hit_flash", 1.0)
			target_node.position.x += dir * 5.0
			var is_heavy := (weapon.family == WeaponData.Family.MELEE or weapon.family == WeaponData.Family.RAIL or bool(ev.get("hex_shattered", false)))
			_shake_stage(6 if is_heavy else 3)
			await _wait(0.14 if is_heavy else 0.10)
			target_node.position.x -= dir * 5.0
			target_mat.set_shader_parameter("hit_flash", 0.0)
			await _wait(0.10 if is_heavy else 0.06)
		else:
			AudioMgr.play_sfx("sfx_hit_miss_whiz")
			_spawn_popup(impact_pos, "MISS", Color("#94A3B8"))
			await _wait(0.08)

	# Return melee attacker + recenter parallax layers
	if weapon.family == WeaponData.Family.MELEE and not _skip_requested:
		var tw2 := create_tween()
		tw2.tween_property(actor_node, "position", orig_pos, 0.16 / _speed())
		tw2.parallel().tween_property(_bg_mid, "position:x", 0.0, 0.16 / _speed())
		tw2.parallel().tween_property(_bg_ground, "position:x", 0.0, 0.16 / _speed())
		await tw2.finished

	# Part breaks / AP drain / Ejection / Destruction drama
	var broken: Array = res.get("broken_parts", [])
	for bp in broken:
		AudioMgr.play_sfx("sfx_part_break")
		VfxMgr.spawn_one_shot(_vfx_layer, "small_explosion", target_node.position + Vector2(0, -16), Vector2(1.6, 1.6), false, _speed())
		_spawn_popup(target_node.position + Vector2(0, -52), "%s DESTROYED!" % String(bp).to_upper(), Color("#E63946"))
		_shake_stage(5)
		await _wait(0.24)

	if int(res.get("ap_drained", 0)) > 0:
		_spawn_popup(target_node.position + Vector2(0, -68), "-%d AP!" % int(res["ap_drained"]), Color("#6FFFE9"))

	if int(res.get("ap_refund", 0)) > 0:
		_spawn_popup(actor_node.position + Vector2(0, -64), "+%d AP!" % int(res["ap_refund"]), Color("#4CE0D2"))

	var def_skills: Array = res.get("defensive_skills", [])
	if not def_skills.is_empty():
		_spawn_popup(target_node.position + Vector2(0, -82), ", ".join(def_skills) + "!", Color("#E6B84C"))

	if bool(res.get("pilot_ejected", false)):
		AudioMgr.play_sfx("sfx_pilot_eject")
		VfxMgr.spawn_one_shot(_vfx_layer, "jetpack", target_node.position + Vector2(0, -40), Vector2(1.6, 1.6), false, _speed())
		await _show_banner(target, "PILOT EJECTED!  INTACT FRAME READY FOR SALVAGE!", Color("#E6B84C"))
		await _wait(0.90)

	if bool(res.get("target_destroyed", false)):
		AudioMgr.play_sfx("sfx_mech_explode")
		VfxMgr.spawn_one_shot(_vfx_layer, "big_explosion", target_node.position + Vector2(0, -18), Vector2(1.8, 1.8), false, _speed())
		_shake_stage(6)
		target_node.visible = false
		await _wait(0.48)


func _build_cutaway_rig(container: Node2D, mat: ShaderMaterial, unit: MechUnit, flip_h: bool) -> void:
	for c in container.get_children():
		c.queue_free()
	container.visible = true
	FactionPalette.apply_to_material(mat, unit.palette_key)
	mat.set_shader_parameter("hit_flash", 0.0)
	mat.set_shader_parameter("emp_glitch", 0.65 if unit.emp_jam_turns > 0 else 0.0)
	mat.set_shader_parameter("dim_factor", 1.0)

	var layers: Array[String] = []
	if unit.is_part_broken("l_arm"):
		layers.append("arm_broken")
	elif unit.has_shield:
		layers.append("arm_shield")
	elif unit.l_weapon != null:
		layers.append(unit.l_weapon.arm_sprite_key)

	layers.append("legs_broken" if unit.is_part_broken("legs") else unit.legs_sprite_key)
	layers.append(unit.backpack_sprite_key)
	layers.append(unit.body_sprite_key)

	if unit.is_part_broken("r_arm"):
		layers.append("arm_broken")
	elif unit.r_weapon != null:
		layers.append(unit.r_weapon.arm_sprite_key)

	for key in layers:
		var path := "res://assets/sprites/%s_96.png" % key
		if not ResourceLoader.exists(path):
			continue
		var s := Sprite2D.new()
		s.texture = load(path)
		s.material = mat
		s.flip_h = flip_h
		s.scale = Vector2(1.35, 1.35)
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		container.add_child(s)


func _show_banner(unit: MechUnit, msg: String, col: Color) -> void:
	_banner_bg.visible = true
	_banner_lbl.text = "%s // %s" % [unit.callsign, msg]
	_banner_lbl.add_theme_color_override("font_color", col)
	if ResourceLoader.exists(unit.portrait_path):
		_banner_portrait.texture = load(unit.portrait_path)


func _update_telemetry(left_u: MechUnit, right_u: MechUnit) -> void:
	_cur_left_u = left_u
	_cur_right_u = right_u
	_lbl_left.text = "%s  (%s)" % [left_u.pilot_name, left_u.callsign]
	_lbl_right.text = "%s  (%s)" % [right_u.pilot_name, right_u.callsign]
	if ResourceLoader.exists(left_u.portrait_path):
		_left_portrait.texture = load(left_u.portrait_path)
	if ResourceLoader.exists(right_u.portrait_path):
		_right_portrait.texture = load(right_u.portrait_path)
	_left_hp_r = float(left_u.parts["body"]["hp"]) / maxf(1.0, float(left_u.parts["body"]["max_hp"]))
	_right_hp_r = float(right_u.parts["body"]["hp"]) / maxf(1.0, float(right_u.parts["body"]["max_hp"]))
	_right_hex_r = float(right_u.hex_shield_hp) / maxf(1.0, float(right_u.hex_shield_max)) if right_u.hex_shield_max > 0 else 0.0
	if _top_bars != null:
		_top_bars.queue_redraw()


func _draw_cutaway_bars() -> void:
	# Exact FM3 Mirrored Dual Slanted Blue-Cyan vs Red-Yellow Part Bars (Images 2, 5, 6!)
	if _cur_left_u != null:
		UiTheme.draw_fm3_part_stack(_top_bars, Vector2(76, 18), _cur_left_u, false)
	if _cur_right_u != null:
		UiTheme.draw_fm3_part_stack(_top_bars, Vector2(348, 18), _cur_right_u, true)


func _spawn_popup(pos: Vector2, text: String, col: Color) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.position = (pos - Vector2(36, 12)).round()
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color("#0B1220"))
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.add_theme_font_size_override("font_size", 12)
	_vfx_layer.add_child(lbl)
	var tw := create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 22.0, 0.55 / _speed())
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.55 / _speed())
	tw.finished.connect(lbl.queue_free)


func _shake_stage(amp: int) -> void:
	var tw := create_tween()
	for _i in range(4):
		var ox := _rng.randi_range(-amp, amp)
		var oy := _rng.randi_range(-amp, amp)
		tw.tween_property(_stage_shake, "position", Vector2(ox, oy), 0.03)
	tw.tween_property(_stage_shake, "position", Vector2.ZERO, 0.03)


func _speed() -> float:
	var base := 2.0 if String(SaveMgr.settings.get("cutaway_mode", "FULL")) == "FAST" else 1.0
	return maxf(base, 2.0 if Input.is_action_pressed("btn_a") else base)


func _wait(sec: float) -> void:
	if _skip_requested:
		return
	await get_tree().create_timer(sec / _speed()).timeout
