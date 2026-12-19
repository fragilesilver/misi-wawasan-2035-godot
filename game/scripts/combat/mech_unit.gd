class_name MechUnit
extends Node2D
## Modular 4-Part Mech Unit (Body / L-Arm / R-Arm / Legs + Backpack + Core Computer)
## Renders layered 48x48 tactical pixel sprites with Mali-G31 palette-swap shader.

enum Team { PLAYER, ENEMY }

const PALETTE_SHADER: Shader = preload("res://shaders/mech_palette_swap.gdshader")

var unit_id: String = ""
var pilot_name: String = ""
var callsign: String = ""
var mech_name: String = ""
var team: Team = Team.PLAYER
var faction: String = "PLAYER"       # PLAYER / HANTU / MERIDIAN (for 3-way missions)
var is_convoy: bool = false          # Allied non-combatant escort target (M3, S2)
var palette_key: String = "hadi"
var portrait_path: String = "res://assets/portraits/portrait_hadi.png"
var proficiency: Dictionary = {"MELEE": 0, "ASSAULT": 0, "RAIL": 0, "MISSILE": 0, "EMP": 0}

# Grid & Facing
var grid_pos: Vector2i = Vector2i.ZERO
var facing: Vector2i = Vector2i.RIGHT  # Cardinal direction (UP/DOWN/LEFT/RIGHT)

# AP Economy
var max_ap: int = 12
var current_ap: int = 12
var has_acted: bool = false

# Modular 4-Part HP & Armor
var parts: Dictionary = {
	"body": {"hp": 140, "max_hp": 140, "armor": 14},
	"l_arm": {"hp": 75, "max_hp": 75, "armor": 10},
	"r_arm": {"hp": 80, "max_hp": 80, "armor": 10},
	"legs": {"hp": 90, "max_hp": 90, "armor": 11},
}

var leg_class: String = "BIPED"  # BIPED / HOVER / HEAVY
var base_evade: int = 12
var coating: String = "COMPOSITE"  # COMPOSITE / STEEL / OBSIDIAN_HEX
var body_sprite_key: String = "body_keris"
var legs_sprite_key: String = "legs_biped"
var backpack_sprite_key: String = "backpack_std"

# Weapons & Shield
var r_weapon: WeaponData = null
var l_weapon: WeaponData = null
var has_shield: bool = false
var shield_mitigation: float = 0.40
var hex_shield_hp: int = 0
var hex_shield_max: int = 0

# Weight / Output & Backpack Utility
var total_weight: int = 80
var total_output: int = 100
var repair_charges: int = 0
var salvage_range: int = 1
var emp_resist: bool = false
var backpack_name: String = "ITP Standard Pack"

# Battle Skills & Status
var skills: Array[SkillData] = []
var emp_jam_turns: int = 0
var emergency_hold_used: bool = false
var pilot_ejected: bool = false
var ejected_countdown: int = 0       # Enemy turns remaining before stranded pilot re-boards!
var hijacked: bool = false
var captured: bool = false
var destroyed: bool = false

# Modular Visual Nodes
var _visual_root: Node2D
var _spr_legs: Sprite2D
var _spr_backpack: Sprite2D
var _spr_body: Sprite2D
var _spr_l_arm: Sprite2D
var _spr_r_arm: Sprite2D
var _shader_mat: ShaderMaterial
var _hover_t: float = 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_visual_root = Node2D.new()
	add_child(_visual_root)

	_shader_mat = ShaderMaterial.new()
	_shader_mat.shader = PALETTE_SHADER
	FactionPalette.apply_to_material(_shader_mat, palette_key)

	_spr_l_arm = _make_layer(1)
	_spr_legs = _make_layer(2)
	_spr_backpack = _make_layer(3)
	_spr_body = _make_layer(4)
	_spr_r_arm = _make_layer(5)

	refresh_modular_sprites()


func _make_layer(z_off: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.material = _shader_mat
	s.centered = true
	s.offset = Vector2(0, -14)
	s.z_index = z_off
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_visual_root.add_child(s)
	return s


func _process(delta: float) -> void:
	if destroyed or captured:
		return
	_hover_t += delta
	if leg_class == "HOVER" and not is_part_broken("legs") and not pilot_ejected:
		_visual_root.position.y = roundf(sin(_hover_t * 4.5) * 2.0)
	elif not pilot_ejected and not is_part_broken("legs"):
		# Subtle 1px hydraulic idle breathing on active bipedal/heavy frames
		_visual_root.position.y = -1.0 if sin(_hover_t * 2.6 + float(grid_pos.x)) > 0.65 else 0.0
	else:
		_visual_root.position.y = 0.0
	_shader_mat.set_shader_parameter("emp_glitch", 0.75 if emp_jam_turns > 0 else 0.0)
	var dim := 0.45 if (pilot_ejected or (team == Team.PLAYER and current_ap <= 0)) else 1.0
	_shader_mat.set_shader_parameter("dim_factor", dim)
	queue_redraw()


func refresh_modular_sprites() -> void:
	if _spr_legs == null:
		return
	var l_key := "legs_broken" if is_part_broken("legs") else legs_sprite_key
	_spr_legs.texture = _load_part_tex(l_key, "48")
	_spr_backpack.texture = _load_part_tex(backpack_sprite_key, "48")
	_spr_body.texture = _load_part_tex(body_sprite_key, "48")

	if is_part_broken("r_arm"):
		_spr_r_arm.texture = _load_part_tex("arm_broken", "48")
	elif r_weapon != null:
		_spr_r_arm.texture = _load_part_tex(r_weapon.arm_sprite_key, "48")

	if is_part_broken("l_arm"):
		_spr_l_arm.texture = _load_part_tex("arm_broken", "48")
	elif has_shield:
		_spr_l_arm.texture = _load_part_tex("arm_shield", "48")
	elif l_weapon != null:
		_spr_l_arm.texture = _load_part_tex(l_weapon.arm_sprite_key, "48")
	else:
		_spr_l_arm.texture = null

	var flip := (facing == Vector2i.LEFT or facing == Vector2i.UP)
	for s in [_spr_legs, _spr_backpack, _spr_body, _spr_l_arm, _spr_r_arm]:
		s.flip_h = flip


func _load_part_tex(part_key: String, size_suffix: String) -> Texture2D:
	var path := "res://assets/sprites/%s_%s.png" % [part_key, size_suffix]
	if ResourceLoader.exists(path):
		return load(path)
	return null


func is_alive() -> bool:
	return not destroyed and not captured and int(parts["body"]["hp"]) > 0


func is_active_combatant() -> bool:
	return is_alive() and not pilot_ejected


func is_part_broken(part_name: String) -> bool:
	return int(parts[part_name]["hp"]) <= 0


func is_lightweight() -> bool:
	return float(total_weight) <= float(total_output) * 0.85


func get_available_weapons() -> Array[WeaponData]:
	var out: Array[WeaponData] = []
	if r_weapon != null and not is_part_broken("r_arm"):
		out.append(r_weapon)
	if l_weapon != null and not is_part_broken("l_arm"):
		out.append(l_weapon)
	return out


func get_best_counter_weapon(dist: int) -> WeaponData:
	for w in get_available_weapons():
		if dist >= w.min_range and dist <= w.max_range:
			return w
	return null


func has_active_shield() -> bool:
	return has_shield and not is_part_broken("l_arm")


func refresh_turn_ap(on_relay: bool, surge_active: bool = false) -> void:
	var relay_bonus := (3 if surge_active else 2) if on_relay else 0
	var bonus := (1 if is_lightweight() else 0) + relay_bonus
	current_ap = mini(max_ap + 4, max_ap + bonus)
	has_acted = false
	if emp_jam_turns > 0:
		emp_jam_turns -= 1


func apply_repair_pack() -> int:
	if repair_charges <= 0:
		return 0
	repair_charges -= 1
	var total_healed := 0
	for k in parts.keys():
		var p: Dictionary = parts[k]
		var max_hp: int = p["max_hp"]
		var cur_hp: int = p["hp"]
		var heal := int(round(max_hp * 0.40))
		var new_hp := mini(max_hp, cur_hp + heal)
		total_healed += (new_hp - cur_hp)
		p["hp"] = new_hp
	emp_jam_turns = 0
	refresh_modular_sprites()
	return total_healed


func _draw() -> void:
	if destroyed or captured:
		return
	# Grounded isometric contact shadow beneath mech feet (scales subtly with hover bob)
	var sh_scale := 1.0 - clampf(-_visual_root.position.y * 0.04, 0.0, 0.22)
	var sh_pts := PackedVector2Array([
		Vector2(0, -6.5 * sh_scale),
		Vector2(14.5 * sh_scale, 1.5),
		Vector2(0, 8.5 * sh_scale),
		Vector2(-14.5 * sh_scale, 1.5),
	])
	draw_colored_polygon(sh_pts, Color(0.02, 0.05, 0.10, 0.48))

	# Crisp 640x480 mini tactical telemetry bar beneath mech feet
	var bar_w := 30.0
	var bar_pos := Vector2(-15, 10)
	var body_ratio := float(parts["body"]["hp"]) / maxf(1.0, float(parts["body"]["max_hp"]))
	var team_col := Color("#4CE0D2") if team == Team.PLAYER else Color("#E63946")
	if is_convoy:
		team_col = Color("#FFD166")
	elif faction == "MERIDIAN" and team == Team.ENEMY:
		team_col = Color("#F97316")
	if pilot_ejected:
		team_col = Color("#E6B84C")

	draw_rect(Rect2(bar_pos, Vector2(bar_w, 5)), Color("#080E1A"))
	draw_rect(Rect2(bar_pos, Vector2(bar_w, 5)), Color(team_col.r, team_col.g, team_col.b, 0.55), false, 1.0)
	var fill_w := (bar_w - 2.0) * body_ratio
	if fill_w > 0.5:
		draw_rect(Rect2(bar_pos + Vector2(1, 1), Vector2(fill_w, 3)), team_col)
		draw_rect(Rect2(bar_pos + Vector2(1, 1), Vector2(fill_w, 1)), team_col.lightened(0.35))

	# Compact AP pip dots beneath HP bar for active player mechs (instant Counter-AP glance!)
	if team == Team.PLAYER and not pilot_ejected and not is_convoy:
		var pips := mini(6, ceili(float(current_ap) / 2.0))
		for i in range(6):
			var pc := Color("#6FFFE9") if i < pips else Color(0.12, 0.18, 0.28, 0.85)
			draw_rect(Rect2(bar_pos.x + 1.0 + i * 5.0, bar_pos.y + 6.0, 3.0, 2.0), pc)

	# Hex Shield pip bar if active
	if hex_shield_hp > 0:
		var sh_ratio := float(hex_shield_hp) / maxf(1.0, float(hex_shield_max))
		draw_rect(Rect2(bar_pos + Vector2(0, -4), Vector2(bar_w, 3)), Color("#120824"))
		draw_rect(Rect2(bar_pos + Vector2(1, -3), Vector2((bar_w - 2.0) * sh_ratio, 1.5)), Color("#C084FC"))

	# Crisp pixel-art isometric Facing Direction chevron (reads Front / Side +10% / Rear +20% flank)
	if not pilot_ejected:
		var fdir := Vector2(float(facing.x - facing.y) * 14.0, float(facing.x + facing.y) * 7.0)
		var fnorm := fdir.normalized()
		var fperp := Vector2(-fnorm.y, fnorm.x)
		var tip := fdir + fnorm * 4.5
		var tri := PackedVector2Array([tip, fdir + fperp * 3.2, fdir - fperp * 3.2])
		draw_colored_polygon(tri, team_col)
		draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), Color("#FFF0B3"), 1.0)

	# Unmanned Salvage gold diamond + tiny stranded enemy pilot figure nearby (FM3 re-board threat!)
	if pilot_ejected:
		var pts := PackedVector2Array([Vector2(0, -34), Vector2(5, -29), Vector2(0, -24), Vector2(-5, -29)])
		draw_colored_polygon(pts, Color("#E6B84C"))
		if ejected_countdown > 0:
			var bob := roundf(sin(_hover_t * 6.0) * 1.5)
			var px := 16.0
			var py := 2.0 + bob
			draw_rect(Rect2(px - 2, py - 7, 4, 3), Color("#F1F5F9"))  # Helmet
			draw_rect(Rect2(px - 2, py - 4, 4, 4), Color("#E63946"))  # Flight suit
			draw_rect(Rect2(px - 2, py, 2, 3), Color("#1E293B"))      # Legs
			draw_rect(Rect2(px, py, 2, 3), Color("#1E293B"))

	# Visible pixel sparks & smoke puffs when any limb (L-Arm / R-Arm / Legs) is destroyed
	if is_part_broken("l_arm") or is_part_broken("r_arm") or is_part_broken("legs"):
		var s_phase := fmod(_hover_t * 3.0, 1.0)
		var puff_y := -18.0 - s_phase * 14.0
		var puff_x := sin(_hover_t * 8.0) * 4.0
		draw_rect(Rect2(puff_x - 2, puff_y - 2, 4, 4), Color(0.65, 0.72, 0.80, 0.75 * (1.0 - s_phase)))
		if s_phase < 0.35:
			draw_rect(Rect2(puff_x + 3, -16, 2, 2), Color("#FFD166"))
			draw_rect(Rect2(puff_x - 4, -14, 2, 2), Color("#FF6B35"))
