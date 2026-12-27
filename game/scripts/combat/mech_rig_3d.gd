class_name MechRig3D
extends Node3D
## v7.0 Sculpted Low-Poly Articulated 3D Wanzer Builder (inspired by Ref 1-8).
## Uses MechMeshLib beveled/tapered faceted ArrayMeshes + 128x128 weathered armor & hydraulic joint textures
## + glowing optic vent strips + redesigned weapons/shields/cleaver swords + articulated 3D Stranded Pilot!

static var _armor_tex: Texture2D = null
static var _joint_tex: Texture2D = null

var _rig_root: Node3D
var _pelvis: Node3D
var _torso: Node3D
var _head: Node3D
var _l_leg: Node3D
var _r_leg: Node3D
var _l_arm: Node3D
var _r_arm: Node3D
var _hex_bubble: MeshInstance3D
var _spark_node: Node3D
var _thruster_flare: Node3D
var _pilot_fig: Node3D
var _pilot_arm: Node3D
var _pilot_beacon: MeshInstance3D
var _thruster_jets: Array[Node3D] = []
var _thruster_intensity: float = 1.0
var _thruster_active: bool = false
var _thruster_plasma: bool = true
var in_combat_pose: bool = false

var _mat_primary: StandardMaterial3D
var _mat_secondary: StandardMaterial3D
var _mat_dark: StandardMaterial3D
var _mat_joint: StandardMaterial3D
var _mat_trim: StandardMaterial3D
var _mat_optic: StandardMaterial3D
var _mat_blade: StandardMaterial3D
var _mat_steel: StandardMaterial3D
var _mat_canister: StandardMaterial3D
var _mat_hex: StandardMaterial3D

var _is_hover: bool = false
var _legs_broken: bool = false
var _any_broken: bool = false
var _is_damaged: bool = false
var _ejected: bool = false
var _l_muzzle_local: Vector3 = Vector3(-0.52, 0.92, 0.72)
var _r_muzzle_local: Vector3 = Vector3(0.52, 0.92, 0.72)
var _base_primary_col: Color = Color.WHITE
var _base_secondary_col: Color = Color.GRAY


static func _get_armor_tex() -> Texture2D:
	if _armor_tex == null:
		if ResourceLoader.exists("res://assets/textures_3d/tex_mech_armor_v7.png"):
			_armor_tex = load("res://assets/textures_3d/tex_mech_armor_v7.png")
		elif ResourceLoader.exists("res://assets/textures_3d/tex_mech_armor.png"):
			_armor_tex = load("res://assets/textures_3d/tex_mech_armor.png")
	return _armor_tex


static func _get_joint_tex() -> Texture2D:
	if _joint_tex == null and ResourceLoader.exists("res://assets/textures_3d/tex_mech_joint.png"):
		_joint_tex = load("res://assets/textures_3d/tex_mech_joint.png")
	return _joint_tex


func _ensure_rig_nodes() -> void:
	if _rig_root != null:
		return
	_rig_root = Node3D.new()
	add_child(_rig_root)

	_pelvis = Node3D.new()
	_rig_root.add_child(_pelvis)

	# Taller athletic Wanzer leg & waist proportions (grounded cleanly at y = 0.0!)
	_l_leg = Node3D.new()
	_l_leg.position = Vector3(-0.22, 0.62, 0.0)
	_pelvis.add_child(_l_leg)

	_r_leg = Node3D.new()
	_r_leg.position = Vector3(0.22, 0.62, 0.0)
	_pelvis.add_child(_r_leg)

	_torso = Node3D.new()
	_torso.position = Vector3(0.0, 0.74, 0.0)
	_pelvis.add_child(_torso)

	_head = Node3D.new()
	_head.position = Vector3(0.0, 0.50, 0.04)
	_torso.add_child(_head)

	_l_arm = Node3D.new()
	_l_arm.position = Vector3(-0.44, 0.34, 0.0)
	_torso.add_child(_l_arm)

	_r_arm = Node3D.new()
	_r_arm.position = Vector3(0.44, 0.34, 0.0)
	_torso.add_child(_r_arm)

	_spark_node = Node3D.new()
	_spark_node.position = Vector3(0.0, 1.05, 0.0)
	_rig_root.add_child(_spark_node)

	_thruster_flare = Node3D.new()
	_thruster_flare.position = Vector3(0.0, 0.18, -0.44)
	_thruster_flare.visible = false
	_torso.add_child(_thruster_flare)


func _clear_part_children() -> void:
	for n in [_l_leg, _r_leg, _torso, _head, _l_arm, _r_arm, _spark_node]:
		for c in n.get_children():
			if c != _head and c != _l_arm and c != _r_arm and c != _thruster_flare:
				c.queue_free()
	for c in _pelvis.get_children():
		if c != _l_leg and c != _r_leg and c != _torso:
			c.queue_free()
	for c in _rig_root.get_children():
		if c != _pelvis and c != _spark_node:
			c.queue_free()
	for c in _thruster_flare.get_children():
		c.queue_free()
	_thruster_jets.clear()
	_hex_bubble = null
	_pilot_fig = null
	_pilot_arm = null
	_pilot_beacon = null


func _make_mat(col: Color, rough: float = 0.72, metal: float = 0.28, tex: Texture2D = null, emissive_e: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	if tex != null:
		m.albedo_texture = tex
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.roughness = rough
	m.metallic = metal
	if emissive_e > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emissive_e
	return m


func _add_mesh(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_chamfer(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, bev: float = 0.045) -> MeshInstance3D:
	return _add_mesh(parent, MechMeshLib.chamfer_box(sz, bev), pos, mat, rot_deg)


func _add_taper(parent: Node3D, top_sz: Vector2, bot_sz: Vector2, h: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, shear_z: float = 0.0, shear_x: float = 0.0) -> MeshInstance3D:
	return _add_mesh(parent, MechMeshLib.taper_box(top_sz, bot_sz, h, shear_z, shear_x), pos, mat, rot_deg)


func _add_box(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = sz
	return _add_mesh(parent, b, pos, mat, rot_deg)


func _add_cyl(parent: Node3D, top_r: float, bot_r: float, h: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, segs: int = 8) -> MeshInstance3D:
	return _add_mesh(parent, MechMeshLib.hex_cyl(top_r, bot_r, h, segs), pos, mat, rot_deg)


func build_from_unit(u: MechUnit) -> void:
	var cfg := {
		"palette_key": u.palette_key,
		"body_key": u.body_sprite_key,
		"legs_key": "legs_broken" if u.is_part_broken("legs") else u.legs_sprite_key,
		"leg_class": u.leg_class,
		"backpack_key": u.backpack_sprite_key,
		"r_arm_key": "arm_broken" if u.is_part_broken("r_arm") else (u.r_weapon.arm_sprite_key if u.r_weapon != null else "arm_rifle"),
		"l_arm_key": "arm_broken" if u.is_part_broken("l_arm") else ("arm_shield" if u.has_shield else (u.l_weapon.arm_sprite_key if u.l_weapon != null else "arm_empty")),
		"has_hex": u.hex_shield_hp > 0,
		"ejected": u.pilot_ejected,
		"any_broken": u.is_part_broken("l_arm") or u.is_part_broken("r_arm") or u.is_part_broken("legs"),
		"damaged": (int(u.parts["body"]["hp"]) * 2 < int(u.parts["body"]["max_hp"])) or u.is_part_broken("l_arm") or u.is_part_broken("r_arm") or u.is_part_broken("legs"),
	}
	build_from_config(cfg)


func build_from_config(cfg: Dictionary) -> void:
	_ensure_rig_nodes()
	_clear_part_children()

	var pal := FactionPalette.get_palette(String(cfg.get("palette_key", "hadi")))
	var ramp: Array = pal["ramp"]
	_base_primary_col = Color(ramp[3]).lerp(Color(ramp[2]), 0.30)
	_base_secondary_col = Color(ramp[1]).lerp(Color(ramp[2]), 0.35)
	_ejected = bool(cfg.get("ejected", false))
	_any_broken = bool(cfg.get("any_broken", false))
	_is_damaged = bool(cfg.get("damaged", _any_broken))

	var dim := 0.52 if _ejected else 1.0
	var a_tex := _get_armor_tex()
	var j_tex := _get_joint_tex()
	_mat_primary = _make_mat(_base_primary_col * dim, 0.62, 0.30, a_tex)
	_mat_secondary = _make_mat(_base_secondary_col * dim, 0.72, 0.36, a_tex)
	_mat_dark = _make_mat(Color(ramp[0]).lerp(Color("#1A202B"), 0.55) * dim, 0.78, 0.42, a_tex)
	_mat_joint = _make_mat(Color("#2D3644") * dim, 0.68, 0.58, j_tex)
	_mat_trim = _make_mat(Color(pal["trim"]) * dim, 0.45, 0.55, null)
	_mat_optic = _make_mat(Color(pal["optic"]), 0.15, 0.10, null, 0.0 if _ejected else 2.2)
	_mat_blade = _make_mat(Color("#6FFFE9"), 0.22, 0.65, null, 0.0 if _ejected else 1.6)
	_mat_steel = _make_mat(Color("#94A3B8") * dim, 0.42, 0.72, a_tex)
	_mat_canister = _make_mat(Color("#E2E8F0") * dim, 0.45, 0.25, a_tex)

	var legs_key := String(cfg.get("legs_key", "legs_biped"))
	_is_hover = (String(cfg.get("leg_class", "BIPED")) == "HOVER" or legs_key == "legs_hover")
	_legs_broken = (legs_key == "legs_broken")
	_pelvis.position = Vector3(0.0, -0.14 if _legs_broken else 0.0, 0.0)

	# 1. Grounded soft contact shadow disc
	var sh_mat := StandardMaterial3D.new()
	sh_mat.albedo_color = Color(0.02, 0.03, 0.05, 0.58)
	sh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sh_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_cyl(_rig_root, 0.52, 0.52, 0.015, Vector3(0, 0.01, 0), sh_mat, Vector3.ZERO, 12)

	# 2. Narrow Mechanical Waist Spine, Hydraulic Pistons & Armored Pelvic Codpiece (Ref 2, 3, 5, 8!)
	_add_cyl(_pelvis, 0.13, 0.15, 0.22, Vector3(0, 0.72, -0.02), _mat_joint, Vector3.ZERO, 8)
	_add_cyl(_pelvis, 0.035, 0.035, 0.22, Vector3(-0.14, 0.72, 0.06), _mat_steel, Vector3(6, 0, -10), 6)
	_add_cyl(_pelvis, 0.035, 0.035, 0.22, Vector3(0.14, 0.72, 0.06), _mat_steel, Vector3(6, 0, 10), 6)
	# Sloped front codpiece + side hip armor skirts
	_add_taper(_pelvis, Vector2(0.24, 0.28), Vector2(0.16, 0.22), 0.24, Vector3(0, 0.58, 0.06), _mat_secondary, Vector3.ZERO, 0.04)
	_add_box(_pelvis, Vector3(0.08, 0.04, 0.03), Vector3(0, 0.62, 0.21), _mat_optic)
	_add_taper(_pelvis, Vector2(0.10, 0.24), Vector2(0.12, 0.20), 0.20, Vector3(-0.26, 0.60, 0.0), _mat_primary, Vector3(0, 0, 14))
	_add_taper(_pelvis, Vector2(0.10, 0.24), Vector2(0.12, 0.20), 0.20, Vector3(0.26, 0.60, 0.0), _mat_primary, Vector3(0, 0, -14))
	_add_cyl(_pelvis, 0.08, 0.08, 0.44, Vector3(0, 0.62, 0.0), _mat_joint, Vector3(0, 0, 90), 8)

	# 3. Sculpted Articulated Legs (Biped / Hover / Heavy / Broken)
	_build_legs(legs_key)

	# 4. Sculpted Role-Distinct Chassis Body & Head (all 11 hulls!)
	_build_body(String(cfg.get("body_key", "body_keris")))

	# 5. Sculpted Backpack & Twin Exhaust Turbines + Upgraded Textured Afterburner Plumes
	var body_key := String(cfg.get("body_key", "body_keris"))
	var bp_key := String(cfg.get("backpack_key", "backpack_std"))
	_build_backpack(bp_key)
	_build_thruster_plumes(body_key, bp_key)

	# 6. Redesigned Arms, Cannons, Rifles, Railguns, Missile Pods, Shields & Vibro-Keris Cleaver
	_build_arm(_r_arm, String(cfg.get("r_arm_key", "arm_rifle")), false)
	_build_arm(_l_arm, String(cfg.get("l_arm_key", "arm_shield")), true)

	# 7. Optional Hex Shield Energy Cage
	if bool(cfg.get("has_hex", false)):
		_mat_hex = StandardMaterial3D.new()
		_mat_hex.albedo_color = Color(0.66, 0.33, 0.97, 0.22)
		_mat_hex.emission_enabled = true
		_mat_hex.emission = Color("#A855F7")
		_mat_hex.emission_energy_multiplier = 0.85
		_mat_hex.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mat_hex.cull_mode = BaseMaterial3D.CULL_DISABLED
		_hex_bubble = _add_cyl(_rig_root, 0.68, 0.74, 1.58, Vector3(0, 0.80, 0), _mat_hex, Vector3.ZERO, 6)

	# 8. Damage sparks if any limb is broken
	if _any_broken:
		var sp_mat := _make_mat(Color("#FF9F1C"), 0.2, 0.0, null, 2.2)
		_add_box(_spark_node, Vector3(0.08, 0.08, 0.08), Vector3(0.20, 0.05, 0.14), sp_mat)
		_add_box(_spark_node, Vector3(0.06, 0.06, 0.06), Vector3(-0.22, -0.08, -0.08), sp_mat)

	# 9. Redesigned Articulated 3D Stranded Pilot standing beside ejected Wanzer!
	if _ejected:
		_build_stranded_pilot()


func _build_legs(legs_key: String) -> void:
	match legs_key:
		"legs_hover":
			_l_leg.position = Vector3(-0.24, 0.56, 0.0)
			_r_leg.position = Vector3(0.24, 0.56, 0.0)
			for side_i in range(2):
				var leg := _l_leg if side_i == 0 else _r_leg
				var sx := -1.0 if side_i == 0 else 1.0
				# Sleek coastal hydro-hover cowling + intake vane + glowing underside plasma skirt
				_add_taper(leg, Vector2(0.18, 0.24), Vector2(0.24, 0.34), 0.24, Vector3(0, -0.10, 0.02), _mat_secondary, Vector3(-10, 0, 0), 0.04)
				_add_taper(leg, Vector2(0.26, 0.44), Vector2(0.32, 0.62), 0.24, Vector3(0, -0.32, 0.05), _mat_primary, Vector3.ZERO, -0.05)
				_add_box(leg, Vector3(0.22, 0.05, 0.48), Vector3(0, -0.45, 0.04), _mat_optic)
				# Rear vertical aero stabilizer fin
				_add_taper(leg, Vector2(0.04, 0.16), Vector2(0.05, 0.26), 0.24, Vector3(sx * 0.14, -0.22, -0.24), _mat_trim, Vector3(-18, 0, 0))
				_add_box(leg, Vector3(0.03, 0.14, 0.04), Vector3(sx * 0.14, -0.28, 0.24), _mat_optic)
		"legs_heavy":
			_l_leg.position = Vector3(-0.26, 0.62, 0.0)
			_r_leg.position = Vector3(0.26, 0.62, 0.0)
			for side_i in range(2):
				var leg := _l_leg if side_i == 0 else _r_leg
				var sx := -1.0 if side_i == 0 else 1.0
				# Massive Ref 4 & 8 chamfered heavy thigh + hexagonal knee guard + flared fortress shin + twin-claw foot
				_add_chamfer(leg, Vector3(0.26, 0.28, 0.28), Vector3(0, -0.13, 0.02), _mat_secondary, Vector3(-6, 0, 0), 0.04)
				_add_cyl(leg, 0.10, 0.10, 0.26, Vector3(0, -0.28, 0.03), _mat_joint, Vector3(0, 0, 90), 6)
				_add_chamfer(leg, Vector3(0.24, 0.16, 0.14), Vector3(0, -0.26, 0.15), _mat_trim, Vector3(-12, 0, 0), 0.03)
				# Flared heavy shin greave + outer thruster hex pod
				_add_taper(leg, Vector2(0.26, 0.28), Vector2(0.32, 0.36), 0.30, Vector3(0, -0.43, 0.0), _mat_primary, Vector3.ZERO, 0.04)
				_add_cyl(leg, 0.09, 0.09, 0.08, Vector3(sx * 0.16, -0.42, 0.0), _mat_dark, Vector3(0, 0, 90), 6)
				_add_box(leg, Vector3(0.03, 0.16, 0.04), Vector3(sx * 0.17, -0.42, 0.08), _mat_optic)
				# Heavy twin-claw mechanical foot + rear heel anchor
				_add_chamfer(leg, Vector3(0.30, 0.09, 0.32), Vector3(0, -0.58, 0.02), _mat_dark, Vector3.ZERO, 0.02)
				_add_taper(leg, Vector2(0.11, 0.14), Vector2(0.13, 0.20), 0.08, Vector3(-0.08, -0.58, 0.20), _mat_trim, Vector3.ZERO, -0.05)
				_add_taper(leg, Vector2(0.11, 0.14), Vector2(0.13, 0.20), 0.08, Vector3(0.08, -0.58, 0.20), _mat_trim, Vector3.ZERO, -0.05)
				_add_box(leg, Vector3(0.18, 0.08, 0.14), Vector3(0, -0.58, -0.18), _mat_joint)
		"legs_broken":
			_l_leg.position = Vector3(-0.22, 0.48, 0.0)
			_r_leg.position = Vector3(0.22, 0.48, 0.0)
			for leg in [_l_leg, _r_leg]:
				_add_chamfer(leg, Vector3(0.18, 0.18, 0.20), Vector3(0, -0.08, 0.0), _mat_dark, Vector3(20, 0, 14), 0.03)
				_add_cyl(leg, 0.06, 0.06, 0.18, Vector3(0, -0.22, 0.04), _mat_joint, Vector3(-14, 0, -10), 6)
				_add_box(leg, Vector3(0.20, 0.08, 0.26), Vector3(0, -0.32, 0.06), _mat_secondary, Vector3(-8, 0, -6))
		_:
			# Athletic Beveled Wanzer Biped Legs (Ref 1, 2, 5, 8: tapered thigh + glowing vent + knee shield + flared shin + 3-toe claw!)
			_l_leg.position = Vector3(-0.22, 0.62, 0.0)
			_r_leg.position = Vector3(0.22, 0.62, 0.0)
			for side_i in range(2):
				var leg := _l_leg if side_i == 0 else _r_leg
				var sx := -1.0 if side_i == 0 else 1.0
				# Tapered thigh armor with glowing side slit
				_add_taper(leg, Vector2(0.20, 0.22), Vector2(0.16, 0.19), 0.26, Vector3(0, -0.13, 0.02), _mat_secondary, Vector3(-10, 0, 0), 0.03)
				_add_box(leg, Vector3(0.03, 0.14, 0.04), Vector3(sx * 0.10, -0.13, 0.05), _mat_optic, Vector3(-10, 0, 0))
				# Circular mechanical knee drum + sloped knee guard
				_add_cyl(leg, 0.085, 0.085, 0.20, Vector3(0, -0.27, 0.04), _mat_joint, Vector3(0, 0, 90), 8)
				_add_taper(leg, Vector2(0.16, 0.10), Vector2(0.12, 0.08), 0.15, Vector3(0, -0.25, 0.13), _mat_primary, Vector3(-18, 0, 0))
				# Flared armored shin greave + rear calf hydraulic
				_add_taper(leg, Vector2(0.18, 0.20), Vector2(0.24, 0.26), 0.28, Vector3(0, -0.43, -0.02), _mat_primary, Vector3(6, 0, 0), 0.04)
				_add_cyl(leg, 0.045, 0.055, 0.22, Vector3(0, -0.42, -0.14), _mat_steel, Vector3(10, 0, 0), 6)
				# Articulated 3-toe mechanical foot (front split toes + rear heel spur!)
				_add_chamfer(leg, Vector3(0.22, 0.08, 0.24), Vector3(0, -0.58, 0.0), _mat_dark, Vector3.ZERO, 0.02)
				_add_taper(leg, Vector2(0.08, 0.12), Vector2(0.10, 0.18), 0.07, Vector3(-0.065, -0.585, 0.17), _mat_trim, Vector3.ZERO, -0.05)
				_add_taper(leg, Vector2(0.08, 0.12), Vector2(0.10, 0.18), 0.07, Vector3(0.065, -0.585, 0.17), _mat_trim, Vector3.ZERO, -0.05)
				_add_taper(leg, Vector2(0.10, 0.10), Vector2(0.12, 0.14), 0.07, Vector3(0.0, -0.585, -0.16), _mat_joint, Vector3.ZERO, 0.04)


func _build_body(body_key: String) -> void:
	match body_key:
		"body_besi", "body_perisai", "body_monolith":
			# Broad-Collared Heavy Bastion (Ref 1, 4 & 8: hunched armored collar cage + thick chamfered chest + 4 glowing vents!)
			_head.position = Vector3(0.0, 0.44, 0.06)
			_l_arm.position = Vector3(-0.50, 0.34, 0.0)
			_r_arm.position = Vector3(0.50, 0.34, 0.0)
			_add_chamfer(_torso, Vector3(0.68, 0.44, 0.50), Vector3(0, 0.24, 0), _mat_primary, Vector3.ZERO, 0.06)
			_add_taper(_torso, Vector2(0.52, 0.16), Vector2(0.42, 0.14), 0.32, Vector3(0, 0.24, 0.26), _mat_secondary, Vector3.ZERO, 0.05)
			# Heavy wrap-around collar armor walls flanking the recessed head (Ref 1 & 4!)
			_add_taper(_torso, Vector2(0.14, 0.44), Vector2(0.18, 0.52), 0.22, Vector3(-0.24, 0.48, 0.02), _mat_primary, Vector3(0, 0, -10))
			_add_taper(_torso, Vector2(0.14, 0.44), Vector2(0.18, 0.52), 0.22, Vector3(0.24, 0.48, 0.02), _mat_primary, Vector3(0, 0, 10))
			_add_chamfer(_torso, Vector3(0.58, 0.09, 0.18), Vector3(0, 0.46, -0.16), _mat_trim, Vector3.ZERO, 0.02)
			# Glowing chest & collar vent strips (Ref 1!)
			_add_box(_torso, Vector3(0.12, 0.035, 0.04), Vector3(-0.14, 0.30, 0.34), _mat_optic, Vector3(0, 0, 12))
			_add_box(_torso, Vector3(0.12, 0.035, 0.04), Vector3(0.14, 0.30, 0.34), _mat_optic, Vector3(0, 0, -12))
			_add_box(_torso, Vector3(0.04, 0.11, 0.04), Vector3(-0.24, 0.48, 0.26), _mat_optic)
			_add_box(_torso, Vector3(0.04, 0.11, 0.04), Vector3(0.24, 0.48, 0.26), _mat_optic)
			# Deep-set armored dome helmet + intense glowing visor slit
			_add_chamfer(_head, Vector3(0.28, 0.19, 0.28), Vector3(0, 0.04, 0.0), _mat_dark, Vector3.ZERO, 0.045)
			_add_box(_head, Vector3(0.22, 0.05, 0.05), Vector3(0, 0.05, 0.14), _mat_optic)
			_add_box(_head, Vector3(0.16, 0.04, 0.20), Vector3(0, 0.14, 0.0), _mat_trim)
		"body_perahu", "body_kupu", "body_strider":
			# Sleek Agile Recon / Hover Hull (Ref 2 & 3: forward-canted aero chest + twin intakes + swept sensor fin!)
			_head.position = Vector3(0.0, 0.48, 0.08)
			_l_arm.position = Vector3(-0.40, 0.32, 0.0)
			_r_arm.position = Vector3(0.40, 0.32, 0.0)
			_add_taper(_torso, Vector2(0.50, 0.42), Vector2(0.36, 0.34), 0.38, Vector3(0, 0.22, 0.03), _mat_primary, Vector3(8, 0, 0), 0.08)
			_add_taper(_torso, Vector2(0.30, 0.22), Vector2(0.22, 0.18), 0.26, Vector3(0, 0.24, 0.22), _mat_secondary, Vector3(12, 0, 0), 0.06)
			# Side intake ducts + glowing optical vents
			_add_chamfer(_torso, Vector3(0.14, 0.16, 0.34), Vector3(-0.26, 0.30, 0.04), _mat_dark, Vector3(10, 0, 0), 0.025)
			_add_chamfer(_torso, Vector3(0.14, 0.16, 0.34), Vector3(0.26, 0.30, 0.04), _mat_dark, Vector3(10, 0, 0), 0.025)
			_add_box(_torso, Vector3(0.09, 0.04, 0.04), Vector3(-0.26, 0.30, 0.21), _mat_optic)
			_add_box(_torso, Vector3(0.09, 0.04, 0.04), Vector3(0.26, 0.30, 0.21), _mat_optic)
			# Swept aerodynamic visor head + dorsal crest fin
			_add_taper(_head, Vector2(0.20, 0.28), Vector2(0.24, 0.34), 0.17, Vector3(0, 0.04, 0.02), _mat_primary, Vector3.ZERO, -0.05)
			_add_taper(_head, Vector2(0.04, 0.14), Vector2(0.05, 0.22), 0.18, Vector3(0, 0.16, -0.06), _mat_trim, Vector3(-24, 0, 0))
			_add_box(_head, Vector3(0.21, 0.055, 0.05), Vector3(0, 0.05, 0.18), _mat_optic)
		"body_hantu", "body_prime":
			# Faceted Alien Sentinel Carapace (Ref 1 Obsidian-Hex: angular dark armor + vivid glowing energy slits + floating crown!)
			_head.position = Vector3(0.0, 0.50, 0.05)
			_l_arm.position = Vector3(-0.46, 0.36, 0.0)
			_r_arm.position = Vector3(0.46, 0.36, 0.0)
			_add_taper(_torso, Vector2(0.64, 0.44), Vector2(0.36, 0.32), 0.44, Vector3(0, 0.24, 0), _mat_primary, Vector3(6, 0, 0), 0.06)
			_add_chamfer(_torso, Vector3(0.28, 0.34, 0.50), Vector3(0, 0.24, 0.05), _mat_dark, Vector3(-10, 0, 0), 0.04)
			# Vivid glowing diagonal energy ribs (Ref 1 aesthetic!)
			_add_box(_torso, Vector3(0.16, 0.035, 0.04), Vector3(-0.16, 0.28, 0.26), _mat_optic, Vector3(0, 0, -24))
			_add_box(_torso, Vector3(0.16, 0.035, 0.04), Vector3(0.16, 0.28, 0.26), _mat_optic, Vector3(0, 0, 24))
			_add_box(_torso, Vector3(0.05, 0.14, 0.04), Vector3(-0.26, 0.44, 0.16), _mat_optic)
			_add_box(_torso, Vector3(0.05, 0.14, 0.04), Vector3(0.26, 0.44, 0.16), _mat_optic)
			# Faceted alien crown head + glowing core eye
			_add_cyl(_head, 0.05, 0.18, 0.24, Vector3(0, 0.10, 0.02), _mat_secondary, Vector3(10, 0, 0), 6)
			_add_box(_head, Vector3(0.16, 0.055, 0.06), Vector3(0, 0.07, 0.16), _mat_optic)
			if body_key == "body_prime":
				# Floating Sovereign Apex harmonic dorsal wing-fins!
				_add_taper(_torso, Vector2(0.05, 0.18), Vector2(0.08, 0.34), 0.52, Vector3(-0.38, 0.58, -0.22), _mat_trim, Vector3(-20, 0, 26))
				_add_taper(_torso, Vector2(0.05, 0.18), Vector2(0.08, 0.34), 0.52, Vector3(0.38, 0.58, -0.22), _mat_trim, Vector3(-20, 0, -26))
				_add_box(_torso, Vector3(0.04, 0.36, 0.05), Vector3(-0.38, 0.58, -0.18), _mat_optic, Vector3(-20, 0, 26))
				_add_box(_torso, Vector3(0.04, 0.36, 0.05), Vector3(0.38, 0.58, -0.18), _mat_optic, Vector3(-20, 0, -26))
		_:
			# Athletic Vanguard & Sniper (body_keris, body_rimba, body_meridian - Ref 3, 5 & 8!)
			_head.position = Vector3(0.0, 0.48, 0.04)
			_l_arm.position = Vector3(-0.44, 0.34, 0.0)
			_r_arm.position = Vector3(0.44, 0.34, 0.0)
			# Broad tapered V-chest cuirass + angled sternum armor plate + armored collar rails
			_add_taper(_torso, Vector2(0.58, 0.44), Vector2(0.38, 0.34), 0.42, Vector3(0, 0.23, 0.0), _mat_primary, Vector3.ZERO, 0.04)
			_add_chamfer(_torso, Vector3(0.34, 0.26, 0.18), Vector3(0, 0.24, 0.20), _mat_secondary, Vector3(-8, 0, 0), 0.035)
			_add_taper(_torso, Vector2(0.10, 0.36), Vector2(0.14, 0.44), 0.16, Vector3(-0.22, 0.45, 0.0), _mat_trim, Vector3(0, 0, -12))
			_add_taper(_torso, Vector2(0.10, 0.36), Vector2(0.14, 0.44), 0.16, Vector3(0.22, 0.45, 0.0), _mat_trim, Vector3(0, 0, 12))
			# Glowing chest optic vents (Ref 1 & 5!)
			_add_box(_torso, Vector3(0.10, 0.03, 0.04), Vector3(-0.12, 0.31, 0.29), _mat_optic)
			_add_box(_torso, Vector3(0.10, 0.03, 0.04), Vector3(0.12, 0.31, 0.29), _mat_optic)
			# Sculpted low-slung tactical Wanzer helmet + glowing visor + comms mast!
			_add_chamfer(_head, Vector3(0.24, 0.18, 0.28), Vector3(0, 0.06, 0.02), _mat_primary, Vector3.ZERO, 0.04)
			_add_box(_head, Vector3(0.22, 0.05, 0.05), Vector3(0, 0.06, 0.16), _mat_optic)
			_add_box(_head, Vector3(0.06, 0.05, 0.22), Vector3(0, 0.16, 0.0), _mat_trim)
			var ant_h := 0.34 if body_key == "body_rimba" else 0.22
			_add_cyl(_head, 0.014, 0.020, ant_h, Vector3(0.12, 0.16 + ant_h * 0.4, -0.05), _mat_steel, Vector3(-14, 0, 0), 6)


func _build_backpack(bp_key: String) -> void:
	# Core armored reactor spine + twin angled cylindrical exhaust turbines (exact Ref 5 & 8 back silhouette!)
	_add_chamfer(_torso, Vector3(0.42, 0.32, 0.24), Vector3(0, 0.25, -0.30), _mat_secondary, Vector3.ZERO, 0.04)
	match bp_key:
		"backpack_turbo":
			# Twin oversized angled vector-thrust jet turbines + glowing core rings
			_add_cyl(_torso, 0.09, 0.13, 0.30, Vector3(-0.17, 0.22, -0.44), _mat_dark, Vector3(32, 0, 12), 8)
			_add_cyl(_torso, 0.09, 0.13, 0.30, Vector3(0.17, 0.22, -0.44), _mat_dark, Vector3(32, 0, -12), 8)
			_add_cyl(_torso, 0.08, 0.08, 0.04, Vector3(-0.19, 0.12, -0.52), _mat_optic, Vector3(32, 0, 12), 8)
			_add_cyl(_torso, 0.08, 0.08, 0.04, Vector3(0.19, 0.12, -0.52), _mat_optic, Vector3(32, 0, -12), 8)
		"backpack_repair":
			# Nanite Med-Pack + glowing green-cyan cross beacon + coolant canisters
			_add_chamfer(_torso, Vector3(0.48, 0.36, 0.26), Vector3(0, 0.26, -0.34), _mat_primary, Vector3.ZERO, 0.04)
			_add_box(_torso, Vector3(0.20, 0.055, 0.04), Vector3(0, 0.28, -0.48), _mat_optic)
			_add_box(_torso, Vector3(0.055, 0.20, 0.04), Vector3(0, 0.28, -0.48), _mat_optic)
			_add_cyl(_torso, 0.06, 0.06, 0.26, Vector3(-0.22, 0.38, -0.32), _mat_canister, Vector3(-16, 0, 0), 8)
			_add_cyl(_torso, 0.06, 0.06, 0.26, Vector3(0.22, 0.38, -0.32), _mat_canister, Vector3(-16, 0, 0), 8)
		"backpack_reactor":
			# Twin vertical Pelantar-HV high-output reactor stacks + glowing coolant core (Ref 5 & 8!)
			_add_cyl(_torso, 0.08, 0.10, 0.34, Vector3(-0.16, 0.44, -0.34), _mat_steel, Vector3(-24, 0, 10), 8)
			_add_cyl(_torso, 0.08, 0.10, 0.34, Vector3(0.16, 0.44, -0.34), _mat_steel, Vector3(-24, 0, -10), 8)
			_add_cyl(_torso, 0.10, 0.11, 0.16, Vector3(-0.18, 0.18, -0.42), _mat_joint, Vector3(58, 0, 14), 8)
			_add_cyl(_torso, 0.10, 0.11, 0.16, Vector3(0.18, 0.18, -0.42), _mat_joint, Vector3(58, 0, -14), 8)
			_add_box(_torso, Vector3(0.12, 0.16, 0.04), Vector3(0, 0.24, -0.43), _mat_optic)
		"backpack_salvage":
			# Bengkel Salvage hydraulic winch + articulated crane arm
			_add_cyl(_torso, 0.10, 0.10, 0.32, Vector3(0, 0.22, -0.42), _mat_trim, Vector3(0, 0, 90), 8)
			_add_box(_torso, Vector3(0.08, 0.34, 0.08), Vector3(0.18, 0.46, -0.36), _mat_steel, Vector3(-26, 0, -14))
			_add_box(_torso, Vector3(0.09, 0.16, 0.10), Vector3(0.24, 0.58, -0.44), _mat_trim, Vector3(36, 0, 0))
		_:
			# Standard Twin-Turbine Exhaust Pack (Ref 5 & 8 back turbines!)
			_add_cyl(_torso, 0.075, 0.09, 0.28, Vector3(-0.16, 0.42, -0.32), _mat_steel, Vector3(-22, 0, 8), 8)
			_add_cyl(_torso, 0.075, 0.09, 0.28, Vector3(0.16, 0.42, -0.32), _mat_steel, Vector3(-22, 0, -8), 8)
			_add_cyl(_torso, 0.09, 0.10, 0.14, Vector3(-0.15, 0.18, -0.40), _mat_joint, Vector3(55, 0, 12), 8)
			_add_cyl(_torso, 0.09, 0.10, 0.14, Vector3(0.15, 0.18, -0.40), _mat_joint, Vector3(55, 0, -12), 8)


func _build_arm(pivot: Node3D, arm_key: String, is_left: bool) -> void:
	var side := -1.0 if is_left else 1.0
	if arm_key == "arm_broken":
		_add_cyl(pivot, 0.08, 0.08, 0.14, Vector3(side * 0.04, 0.0, 0.0), _mat_joint, Vector3(0, 0, 90), 8)
		_add_chamfer(pivot, Vector3(0.18, 0.16, 0.20), Vector3(side * 0.10, 0.02, 0.0), _mat_dark, Vector3(0, 0, side * -24), 0.03)
		return

	# 1. Sculpted Angled Shoulder Pauldron + Dark Mechanical Shoulder Drum + Bicep + Elbow + Chamfered Forearm (Ref 5 & 8!)
	_add_cyl(pivot, 0.085, 0.085, 0.16, Vector3(side * 0.02, 0.0, 0.0), _mat_joint, Vector3(0, 0, 90), 8)
	_add_taper(pivot, Vector2(0.24, 0.28), Vector2(0.30, 0.34), 0.24, Vector3(side * 0.12, 0.06, 0.0), _mat_primary, Vector3(0, 0, side * -14), 0.02)
	_add_box(pivot, Vector3(0.05, 0.12, 0.16), Vector3(side * 0.25, 0.08, 0.0), _mat_trim, Vector3(0, 0, side * -14))
	_add_box(pivot, Vector3(0.03, 0.09, 0.04), Vector3(side * 0.14, 0.08, 0.17), _mat_optic)
	# Exposed dark gunmetal upper bicep + circular elbow actuator
	_add_cyl(pivot, 0.07, 0.065, 0.22, Vector3(side * 0.12, -0.14, 0.0), _mat_joint, Vector3.ZERO, 8)
	_add_cyl(pivot, 0.075, 0.075, 0.14, Vector3(side * 0.12, -0.26, 0.0), _mat_steel, Vector3(0, 0, 90), 8)
	# Tapered armored forearm gauntlet angled slightly forward
	_add_taper(pivot, Vector2(0.16, 0.18), Vector2(0.14, 0.26), 0.28, Vector3(side * 0.12, -0.32, 0.14), _mat_secondary, Vector3(68, 0, 0), 0.02)
	_add_box(pivot, Vector3(0.04, 0.04, 0.12), Vector3(side * 0.20, -0.32, 0.18), _mat_optic)

	var muzzle := Vector3(side * 0.56, 0.80, 0.84)

	match arm_key:
		"arm_keris", "arm_melee":
			# MASSIVE Industrial Reinforced Vibro-Keris Cleaver Sword (Ref 5 & 8!) + Mechanical Grip Hand
			_add_chamfer(pivot, Vector3(0.11, 0.11, 0.12), Vector3(side * 0.12, -0.34, 0.30), _mat_joint, Vector3.ZERO, 0.02)
			# Heavy cross-guard + pommel
			_add_chamfer(pivot, Vector3(0.14, 0.20, 0.07), Vector3(side * 0.12, -0.32, 0.37), _mat_trim, Vector3.ZERO, 0.015)
			# Sculpted industrial cleaver blade spine + glowing razor vibro cutting edge!
			_add_mesh(pivot, MechMeshLib.blade_mesh(0.76, 0.18, 0.05), Vector3(side * 0.12, -0.31, 0.40), _mat_steel, Vector3(-6, 0, 0))
			_add_box(pivot, Vector3(0.055, 0.045, 0.58), Vector3(side * 0.12, -0.24, 0.68), _mat_dark, Vector3(-6, 0, 0))
			_add_box(pivot, Vector3(0.025, 0.035, 0.72), Vector3(side * 0.12, -0.40, 0.74), _mat_blade, Vector3(-6, 0, 0))
			# Glowing plasma vent notches along the cleaver spine
			for vi in range(3):
				_add_box(pivot, Vector3(0.062, 0.028, 0.05), Vector3(side * 0.12, -0.28, 0.50 + float(vi) * 0.14), _mat_optic, Vector3(-6, 0, 0))
			muzzle = Vector3(side * 0.56, 0.78, 1.12)
		"arm_railgun":
			# Extra-Long Twin-Rail Magnetic Accelerator Cannon (Ref 3!)
			_add_chamfer(pivot, Vector3(0.14, 0.16, 0.44), Vector3(side * 0.12, -0.32, 0.46), _mat_dark, Vector3.ZERO, 0.025)
			# Upper & lower split electromagnetic rails framing a glowing plasma channel!
			_add_box(pivot, Vector3(0.08, 0.045, 0.78), Vector3(side * 0.12, -0.26, 0.88), _mat_steel)
			_add_box(pivot, Vector3(0.08, 0.045, 0.78), Vector3(side * 0.12, -0.37, 0.88), _mat_steel)
			_add_box(pivot, Vector3(0.04, 0.035, 0.76), Vector3(side * 0.12, -0.315, 0.86), _mat_optic)
			# Optical rangefinder scope + recoil stabilizer
			_add_cyl(pivot, 0.032, 0.032, 0.24, Vector3(side * 0.12, -0.20, 0.52), _mat_trim, Vector3(90, 0, 0), 6)
			_add_box(pivot, Vector3(0.06, 0.14, 0.14), Vector3(side * 0.12, -0.42, 0.44), _mat_joint)
			muzzle = Vector3(side * 0.56, 0.78, 1.28)
		"arm_missile":
			# Twin Angled 4-Tube Recessed Shoulder Missile Pod (Ref 6!) + Forearm Target Designator
			_add_chamfer(pivot, Vector3(0.32, 0.28, 0.34), Vector3(side * 0.12, 0.28, -0.02), _mat_primary, Vector3(-14, 0, 0), 0.03)
			_add_box(pivot, Vector3(0.26, 0.22, 0.04), Vector3(side * 0.12, 0.28, 0.15), _mat_dark, Vector3(-14, 0, 0))
			var tip_mat := _make_mat(Color("#EF4444"), 0.35, 0.2, null, 0.4)
			for mx in [-0.07, 0.07]:
				for my in [-0.055, 0.055]:
					_add_cyl(pivot, 0.032, 0.042, 0.08, Vector3(side * 0.12 + mx, 0.28 + my, 0.18), tip_mat, Vector3(76, 0, 0), 6)
			# Forearm laser designator pod
			_add_chamfer(pivot, Vector3(0.13, 0.14, 0.30), Vector3(side * 0.12, -0.32, 0.38), _mat_dark, Vector3.ZERO, 0.02)
			_add_box(pivot, Vector3(0.06, 0.06, 0.04), Vector3(side * 0.12, -0.30, 0.54), _mat_optic)
			muzzle = Vector3(side * 0.56, 1.32, 0.28)
		"arm_emp":
			# Petir-01 Tesla EMP Induction Emitter (Twin copper-gold coils + electric arc core!)
			_add_chamfer(pivot, Vector3(0.16, 0.18, 0.42), Vector3(side * 0.12, -0.32, 0.44), _mat_dark, Vector3.ZERO, 0.03)
			_add_cyl(pivot, 0.032, 0.042, 0.34, Vector3(side * 0.06, -0.26, 0.72), _mat_trim, Vector3(90, 0, 0), 6)
			_add_cyl(pivot, 0.032, 0.042, 0.34, Vector3(side * 0.18, -0.26, 0.72), _mat_trim, Vector3(90, 0, 0), 6)
			_add_cyl(pivot, 0.032, 0.042, 0.34, Vector3(side * 0.12, -0.38, 0.72), _mat_trim, Vector3(90, 0, 0), 6)
			_add_cyl(pivot, 0.065, 0.065, 0.18, Vector3(side * 0.12, -0.31, 0.74), _mat_optic, Vector3(90, 0, 0), 8)
			muzzle = Vector3(side * 0.56, 0.78, 0.92)
		"arm_shotgun":
			# Bulky Beveled Forearm Scatter / Plasma Cannon + Cylindrical Side Ammo Canister (Ref 1 & 2!)
			_add_chamfer(pivot, Vector3(0.20, 0.22, 0.56), Vector3(side * 0.12, -0.32, 0.50), _mat_dark, Vector3.ZERO, 0.04)
			_add_box(pivot, Vector3(0.035, 0.04, 0.32), Vector3(side * 0.225, -0.32, 0.56), _mat_optic)
			_add_cyl(pivot, 0.085, 0.085, 0.24, Vector3(side * 0.24, -0.22, 0.38), _mat_canister, Vector3(90, 0, 0), 8)
			_add_box(pivot, Vector3(0.14, 0.14, 0.06), Vector3(side * 0.12, -0.32, 0.79), _mat_steel)
			muzzle = Vector3(side * 0.56, 0.78, 0.84)
		"arm_shield":
			# Layered Chamfered Tower Buckler Shield (Viewport slit + gold chevron + angled lower ram!)
			_add_chamfer(pivot, Vector3(0.10, 0.56, 0.44), Vector3(side * 0.26, -0.18, 0.22), _mat_primary, Vector3(0, side * 14, 0), 0.03)
			_add_taper(pivot, Vector2(0.08, 0.42), Vector2(0.07, 0.22), 0.24, Vector3(side * 0.26, -0.52, 0.22), _mat_secondary, Vector3(0, side * 14, 0))
			# Top recessed armored visor slit + gold trim badge
			_add_box(pivot, Vector3(0.04, 0.055, 0.26), Vector3(side * 0.31, -0.02, 0.22), _mat_dark, Vector3(0, side * 14, 0))
			_add_box(pivot, Vector3(0.045, 0.025, 0.20), Vector3(side * 0.32, -0.02, 0.22), _mat_optic, Vector3(0, side * 14, 0))
			_add_box(pivot, Vector3(0.05, 0.09, 0.34), Vector3(side * 0.31, -0.22, 0.22), _mat_trim, Vector3(0, side * 14, 0))
		"arm_empty":
			# Articulated 3-Finger Mechanical Claw Hand (Ref 1 & 7!)
			_add_chamfer(pivot, Vector3(0.11, 0.10, 0.12), Vector3(side * 0.12, -0.34, 0.32), _mat_joint, Vector3.ZERO, 0.02)
			for fi in [-1, 0, 1]:
				_add_box(pivot, Vector3(0.028, 0.032, 0.14), Vector3(side * 0.12 + float(fi) * 0.04, -0.34, 0.42), _mat_steel, Vector3(18, float(fi) * 14, 0))
		_:
			# Sleek Tactical Assault Rifle / Twin Autocannon (Ref 3 & 6!)
			_add_chamfer(pivot, Vector3(0.12, 0.15, 0.46), Vector3(side * 0.12, -0.32, 0.48), _mat_dark, Vector3.ZERO, 0.025)
			_add_cyl(pivot, 0.032, 0.036, 0.36, Vector3(side * 0.12, -0.30, 0.80), _mat_steel, Vector3(90, 0, 0), 6)
			_add_box(pivot, Vector3(0.07, 0.14, 0.10), Vector3(side * 0.12, -0.44, 0.44), _mat_trim)
			_add_cyl(pivot, 0.026, 0.026, 0.18, Vector3(side * 0.12, -0.21, 0.48), _mat_joint, Vector3(90, 0, 0), 6)
			_add_box(pivot, Vector3(0.03, 0.03, 0.18), Vector3(side * 0.185, -0.31, 0.56), _mat_optic)
			muzzle = Vector3(side * 0.56, 0.78, 1.00)

	if is_left:
		_l_muzzle_local = muzzle
	else:
		_r_muzzle_local = muzzle


func _build_stranded_pilot() -> void:
	# v7.0 Redesigned Articulated Tactical Flight-Suit 3D Stranded Pilot (holding flare pistol + waving!)
	_pilot_fig = Node3D.new()
	_pilot_fig.position = Vector3(0.62, 0.0, 0.30)
	_rig_root.add_child(_pilot_fig)
	var suit_mat := _make_mat(Color("#EA580C"), 0.58, 0.08, _get_armor_tex())
	var vest_mat := _make_mat(Color("#1E293B"), 0.72, 0.25, _get_joint_tex())
	var helm_mat := _make_mat(Color("#F8FAFC"), 0.30, 0.18, null)
	var visor_mat := _make_mat(Color("#38BDF8"), 0.15, 0.25, null, 1.8)
	var sh_mat := StandardMaterial3D.new()
	sh_mat.albedo_color = Color(0.02, 0.03, 0.05, 0.58)
	sh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sh_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_cyl(_pilot_fig, 0.18, 0.18, 0.012, Vector3(0, 0.01, 0), sh_mat, Vector3.ZERO, 8)
	# Wide alert-stance boots + shin pads + flight-suit thighs
	for sx in [-1.0, 1.0]:
		_add_chamfer(_pilot_fig, Vector3(0.07, 0.06, 0.12), Vector3(sx * 0.065, 0.03, 0.02), vest_mat, Vector3.ZERO, 0.01)
		_add_taper(_pilot_fig, Vector2(0.065, 0.07), Vector2(0.055, 0.06), 0.15, Vector3(sx * 0.06, 0.13, 0.0), suit_mat, Vector3(0, 0, sx * -6))
		_add_taper(_pilot_fig, Vector2(0.075, 0.08), Vector2(0.065, 0.07), 0.14, Vector3(sx * 0.055, 0.26, 0.0), suit_mat, Vector3(0, 0, sx * -4))
	# Sculpted torso + dark tactical flight vest + survival pack + shoulder pads
	_add_taper(_pilot_fig, Vector2(0.18, 0.12), Vector2(0.14, 0.10), 0.22, Vector3(0, 0.42, 0.0), vest_mat)
	_add_chamfer(_pilot_fig, Vector3(0.13, 0.16, 0.08), Vector3(0, 0.43, -0.08), _mat_trim, Vector3.ZERO, 0.015)
	_add_box(_pilot_fig, Vector3(0.06, 0.06, 0.07), Vector3(-0.12, 0.49, 0.0), suit_mat)
	_add_box(_pilot_fig, Vector3(0.06, 0.06, 0.07), Vector3(0.12, 0.49, 0.0), suit_mat)
	# Sculpted beveled aviator flight helmet + curved glowing cyan visor
	_add_chamfer(_pilot_fig, Vector3(0.14, 0.14, 0.15), Vector3(0, 0.60, 0.01), helm_mat, Vector3.ZERO, 0.03)
	_add_box(_pilot_fig, Vector3(0.12, 0.055, 0.04), Vector3(0, 0.60, 0.08), visor_mat)
	# Left arm aiming emergency flare / anti-mech sidearm pistol forward (classic FM3 touch!)
	_add_box(_pilot_fig, Vector3(0.05, 0.18, 0.05), Vector3(-0.13, 0.45, 0.08), suit_mat, Vector3(72, 0, 8))
	_add_box(_pilot_fig, Vector3(0.035, 0.05, 0.12), Vector3(-0.13, 0.47, 0.21), _mat_steel)
	# Right arm raised & waving overhead
	_pilot_arm = Node3D.new()
	_pilot_arm.position = Vector3(0.12, 0.50, 0.0)
	_pilot_fig.add_child(_pilot_arm)
	_add_box(_pilot_arm, Vector3(0.05, 0.20, 0.05), Vector3(0.02, 0.10, 0.0), suit_mat, Vector3(0, 0, -22))
	# Ground emergency distress beacon tripod + pulsing amber strobe
	_add_cyl(_pilot_fig, 0.03, 0.08, 0.09, Vector3(0.20, 0.045, 0.12), vest_mat, Vector3.ZERO, 6)
	var bc_mat := _make_mat(Color("#FACC15"), 0.15, 0.0, null, 2.8)
	_pilot_beacon = _add_cyl(_pilot_fig, 0.045, 0.045, 0.06, Vector3(0.20, 0.11, 0.12), bc_mat, Vector3.ZERO, 6)


func set_facing_grid(dir: Vector2i) -> void:
	var ang := 0.0
	if dir == Vector2i.RIGHT:
		ang = PI * 0.5
	elif dir == Vector2i.LEFT:
		ang = -PI * 0.5
	elif dir == Vector2i.UP:
		ang = PI
	else:
		ang = 0.0
	rotation.y = ang


func animate_idle(t: float) -> void:
	if _pilot_fig != null and is_instance_valid(_pilot_fig):
		_pilot_fig.position.y = absf(sin(t * 4.2)) * 0.035
		if _pilot_arm != null:
			_pilot_arm.rotation.z = sin(t * 7.5) * 0.45
		if _pilot_beacon != null:
			_pilot_beacon.visible = (fmod(t * 2.8, 1.0) < 0.55)
	if _pelvis == null or _ejected or in_combat_pose:
		return
	if _is_hover and not _legs_broken:
		_pelvis.position.y = 0.10 + sin(t * 4.5) * 0.06
	elif not _legs_broken:
		_pelvis.position.y = sin(t * 2.4) * 0.015
		_torso.rotation.x = sin(t * 2.4) * 0.02
	if _hex_bubble != null and is_instance_valid(_hex_bubble):
		_hex_bubble.rotation.y = t * 1.4
	if _spark_node != null and _any_broken:
		_spark_node.visible = (fmod(t * 5.0, 1.0) < 0.35)
		_spark_node.rotation.y = t * 8.0
	if _is_hover and not _legs_broken and not _thruster_active and _thruster_flare != null:
		# Hover Wanzers maintain a subtle pulsing low-idle ion hover glow!
		_thruster_flare.visible = true
		_pulse_thruster_jets(t, 0.36)
	elif _thruster_active:
		_pulse_thruster_jets(t, _thruster_intensity)


func _build_thruster_plumes(body_key: String, bp_key: String) -> void:
	if _thruster_flare == null:
		return
	# Electric Ion/Plasma thrusters for Hover, Turbo, Recon & Alien Hantu; Roaring Fire Afterburners for Vanguard/Heavy!
	_thruster_plasma = _is_hover or bp_key == "backpack_turbo" or body_key in ["body_perahu", "body_kupu", "body_echo", "body_strider", "body_prime"]
	var is_heavy_triple := (not _thruster_plasma) and (bp_key == "backpack_reactor" or body_key in ["body_besi", "body_perisai", "body_monolith"])
	var tex_key := "thruster_plasma" if _thruster_plasma else "thruster_fire"
	var jet_mesh := Vfx3DLib.get_crossed_forward_mesh()
	var jet_tex := Vfx3DLib.get_tex(tex_key)
	var star_tex := Vfx3DLib.get_tex("muzzle_front")

	var jet_mat := StandardMaterial3D.new()
	jet_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	jet_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	jet_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	jet_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	jet_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	jet_mat.albedo_texture = jet_tex
	jet_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	jet_mat.albedo_color = Color(1.0, 1.0, 1.0, 0.96)
	jet_mat.render_priority = 4

	var nozzle_mat := StandardMaterial3D.new()
	nozzle_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	nozzle_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	nozzle_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	nozzle_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	nozzle_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	nozzle_mat.albedo_texture = star_tex
	nozzle_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	nozzle_mat.billboard_keep_scale = true
	nozzle_mat.albedo_color = Color(0.68, 0.92, 1.0, 0.95) if _thruster_plasma else Color(1.0, 0.90, 0.72, 0.95)
	nozzle_mat.render_priority = 5

	var main_specs := [
		{"pos": Vector3(-0.17, 0.0, -0.02), "rot": Vector3(-16.0, 6.0, 0.0), "w": 0.34, "len": 1.08},
		{"pos": Vector3(0.17, 0.0, -0.02), "rot": Vector3(-16.0, -6.0, 0.0), "w": 0.34, "len": 1.08},
	]
	if _thruster_plasma:
		# Twin narrow central violet-white Mach vernier jets (Ref Image 1!)
		main_specs.append({"pos": Vector3(-0.055, -0.02, -0.01), "rot": Vector3(-14.0, 0.0, 0.0), "w": 0.16, "len": 0.86})
		main_specs.append({"pos": Vector3(0.055, -0.02, -0.01), "rot": Vector3(-14.0, 0.0, 0.0), "w": 0.16, "len": 0.86})
	elif is_heavy_triple:
		# Central heavy overdrive booster nozzle (Ref Image 3 triple-nozzle afterburner!)
		main_specs.append({"pos": Vector3(0.0, 0.05, -0.04), "rot": Vector3(-12.0, 0.0, 0.0), "w": 0.42, "len": 1.28})

	for sp in main_specs:
		var pivot := Node3D.new()
		pivot.position = sp["pos"]
		pivot.rotation_degrees = sp["rot"]
		_thruster_flare.add_child(pivot)
		var plume := MeshInstance3D.new()
		plume.mesh = jet_mesh
		plume.material_override = jet_mat
		plume.scale = Vector3(float(sp["w"]), float(sp["w"]), float(sp["len"]))
		pivot.add_child(plume)
		var mouth := MeshInstance3D.new()
		mouth.mesh = Vfx3DLib.get_quad_mesh()
		mouth.material_override = nozzle_mat
		var ms := float(sp["w"]) * 0.92
		mouth.scale = Vector3(ms, ms, ms)
		pivot.add_child(mouth)
		_thruster_jets.append(pivot)


func _pulse_thruster_jets(t: float, mult: float) -> void:
	for i in range(_thruster_jets.size()):
		var j: Node3D = _thruster_jets[i]
		if not is_instance_valid(j):
			continue
		var flick := 0.86 + 0.24 * sin(t * 38.0 + float(i) * 1.9) + 0.10 * cos(t * 63.0 + float(i))
		var len_s := mult * flick
		var w_s := lerpf(0.68, 1.12, clampf(mult * 0.72, 0.0, 1.0)) * (0.94 + 0.08 * sin(t * 29.0 + float(i)))
		j.scale = Vector3(w_s, w_s, len_s)


func animate_walk(t: float) -> void:
	if _l_leg == null or _r_leg == null:
		return
	if _legs_broken:
		# Visibly limping / hobbling gait with lopsided torso roll & sputtering uneven thrusters!
		var sputter := 0.25 + 0.55 * absf(sin(t * 17.0))
		set_thruster_flare(fmod(t * 6.5, 1.0) < 0.62, sputter)
		if _thruster_active:
			_pulse_thruster_jets(t, sputter)
		var l_phase := t * 7.2
		var limp := maxf(0.0, sin(l_phase))
		_l_leg.rotation.x = sin(l_phase) * 0.24 + 0.14
		_r_leg.rotation.x = -sin(l_phase) * 0.12 - 0.18
		_torso.rotation.x = 0.22 + limp * 0.08
		_torso.rotation.z = -0.20 + limp * 0.14
		_pelvis.position.y = -0.18 + limp * 0.05
		return
	if _is_hover:
		_torso.rotation.x = 0.22
		set_thruster_flare(true, 1.28)
		_pulse_thruster_jets(t, _thruster_intensity)
		return
	# All biped & heavy Wanzers fire dorsal boost-assist thrusters when moving across tiles!
	set_thruster_flare(true, 1.08)
	_pulse_thruster_jets(t, _thruster_intensity)
	var phase := t * 11.0
	var swing := sin(phase) * 0.48
	var stomp := absf(cos(phase))
	_l_leg.rotation.x = swing
	_r_leg.rotation.x = -swing
	_l_arm.rotation.x = -swing * 0.38
	_r_arm.rotation.x = swing * 0.38
	_torso.rotation.x = 0.15 + stomp * 0.04
	_torso.rotation.z = sin(phase) * 0.06
	_pelvis.position.y = -0.04 + (1.0 - stomp) * 0.07


func set_thruster_flare(active: bool, intensity: float = 1.0) -> void:
	_thruster_active = active
	_thruster_intensity = intensity
	if _thruster_flare != null:
		_thruster_flare.visible = active or (_is_hover and not _legs_broken and not _ejected)
		if active:
			_pulse_thruster_jets(float(Time.get_ticks_msec()) * 0.001, intensity)


func uses_plasma_thrusters() -> bool:
	return _thruster_plasma


func get_thruster_world_pos() -> Vector3:
	if _thruster_flare != null and is_instance_valid(_thruster_flare):
		return _thruster_flare.global_position
	return to_global(Vector3(0.0, 0.92, -0.46))


func reset_pose(smooth_dur: float = 0.0) -> void:
	in_combat_pose = false
	set_thruster_flare(false)
	if _l_leg == null:
		return
	var base_py := -0.14 if _legs_broken else 0.0
	if smooth_dur <= 0.01:
		_pelvis.position = Vector3(0.0, base_py, 0.0)
		_pelvis.rotation = Vector3.ZERO
		_l_leg.rotation = Vector3.ZERO
		_r_leg.rotation = Vector3.ZERO
		_l_arm.rotation = Vector3.ZERO
		_r_arm.rotation = Vector3.ZERO
		_torso.rotation = Vector3.ZERO
		_head.rotation = Vector3.ZERO
		return
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_pelvis, "position", Vector3(0.0, base_py, 0.0), smooth_dur)
	tw.tween_property(_pelvis, "rotation", Vector3.ZERO, smooth_dur)
	tw.tween_property(_l_leg, "rotation", Vector3.ZERO, smooth_dur)
	tw.tween_property(_r_leg, "rotation", Vector3.ZERO, smooth_dur)
	tw.tween_property(_l_arm, "rotation", Vector3.ZERO, smooth_dur)
	tw.tween_property(_r_arm, "rotation", Vector3.ZERO, smooth_dur)
	tw.tween_property(_torso, "rotation", Vector3.ZERO, smooth_dur)
	tw.tween_property(_head, "rotation", Vector3.ZERO, smooth_dur)


func pose_aim_stance(is_left: bool, weapon_family: int, dur: float = 0.28) -> void:
	if _torso == null:
		return
	in_combat_pose = true
	var fire_arm := _l_arm if is_left else _r_arm
	var off_arm := _r_arm if is_left else _l_arm
	var side := -1.0 if is_left else 1.0
	var base_py := -0.14 if _legs_broken else 0.0
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_pelvis, "position:y", base_py - 0.09, dur)
	tw.tween_property(_l_leg, "rotation:x", -0.22, dur)
	tw.tween_property(_r_leg, "rotation:x", 0.20, dur)
	if weapon_family == WeaponData.Family.MISSILE:
		tw.tween_property(_torso, "rotation", Vector3(-0.18, -side * 0.16, 0.0), dur)
		tw.tween_property(fire_arm, "rotation", Vector3(-0.32, 0.0, side * 0.10), dur)
		tw.tween_property(off_arm, "rotation", Vector3(0.18, 0.0, -side * 0.14), dur)
	elif weapon_family == WeaponData.Family.MELEE:
		tw.tween_property(_torso, "rotation", Vector3(0.24, side * 0.34, 0.0), dur)
		tw.tween_property(fire_arm, "rotation", Vector3(-0.85, side * 0.25, side * 0.22), dur)
		tw.tween_property(off_arm, "rotation", Vector3(-0.25, -side * 0.30, 0.0), dur)
	else:
		tw.tween_property(_torso, "rotation", Vector3(0.06, -side * 0.26, 0.0), dur)
		tw.tween_property(_head, "rotation:y", side * 0.22, dur)
		tw.tween_property(fire_arm, "rotation", Vector3(-0.16, side * 0.18, 0.0), dur)
		tw.tween_property(off_arm, "rotation", Vector3(-0.22, -side * 0.28, 0.0), dur)


func play_heavy_recoil(is_left: bool, heavy: bool = false, speed_mult: float = 1.0) -> void:
	var arm := _l_arm if is_left else _r_arm
	if arm == null:
		return
	var kick_arm := -0.78 if heavy else -0.48
	var kick_torso := -0.24 if heavy else -0.12
	var kick_z := -0.14 if heavy else -0.06
	var base_py := -0.14 if _legs_broken else -0.09
	var t_kick := (0.055 if heavy else 0.04) / speed_mult
	var t_rec := (0.22 if heavy else 0.14) / speed_mult
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(arm, "rotation:x", kick_arm, t_kick).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(_torso, "rotation:x", kick_torso, t_kick)
	tw.tween_property(_pelvis, "position:z", kick_z, t_kick)
	tw.tween_property(_pelvis, "position:y", base_py - (0.05 if heavy else 0.02), t_kick)
	tw.chain().set_parallel(true)
	tw.tween_property(arm, "rotation:x", -0.16, t_rec).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_torso, "rotation:x", 0.06, t_rec)
	tw.tween_property(_pelvis, "position:z", 0.0, t_rec)
	tw.tween_property(_pelvis, "position:y", base_py, t_rec)


func play_recoil(is_left: bool) -> void:
	play_heavy_recoil(is_left, false, 1.0)


func play_melee_windup(dur: float = 0.22) -> void:
	if _r_arm == null:
		return
	in_combat_pose = true
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_r_arm, "rotation", Vector3(-1.45, 0.45, 0.35), dur)
	tw.tween_property(_torso, "rotation", Vector3(-0.14, 0.52, -0.08), dur)
	tw.tween_property(_pelvis, "position:y", (-0.14 if _legs_broken else 0.0) - 0.10, dur)


func play_melee_heavy_slash(dur: float = 0.16) -> void:
	if _r_arm == null:
		return
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(_r_arm, "rotation", Vector3(0.72, -0.68, -0.25), dur)
	tw.tween_property(_torso, "rotation", Vector3(0.24, -0.58, 0.12), dur)
	tw.tween_property(_pelvis, "position:z", 0.16, dur)


func play_melee_slash() -> void:
	play_melee_heavy_slash(0.16)


func pose_shield_brace(speed_mult: float = 1.0) -> void:
	if _l_arm == null:
		return
	in_combat_pose = true
	var base_py := -0.14 if _legs_broken else 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_l_arm, "rotation", Vector3(-0.55, 0.82, 0.18), 0.07 / speed_mult)
	tw.tween_property(_torso, "rotation", Vector3(-0.10, 0.42, -0.06), 0.07 / speed_mult)
	tw.tween_property(_pelvis, "position", Vector3(0.0, base_py - 0.09, -0.12), 0.07 / speed_mult)
	tw.tween_property(_l_leg, "rotation:x", -0.26, 0.07 / speed_mult)
	tw.tween_property(_r_leg, "rotation:x", 0.24, 0.07 / speed_mult)
	tw.chain().set_parallel(true)
	tw.tween_property(_pelvis, "position:z", -0.04, 0.18 / speed_mult)
	tw.tween_property(_torso, "rotation:x", 0.04, 0.18 / speed_mult)


func play_heavy_knockback(heavy: bool = false, speed_mult: float = 1.0) -> void:
	if _torso == null:
		return
	in_combat_pose = true
	var base_py := -0.14 if _legs_broken else 0.0
	var tilt := -0.44 if heavy else -0.24
	var skid := -0.24 if heavy else -0.11
	var arm_flail := -0.55 if heavy else -0.25
	var t_hit := (0.07 if heavy else 0.05) / speed_mult
	var t_rec := (0.28 if heavy else 0.18) / speed_mult
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_torso, "rotation", Vector3(tilt, 0.14 if heavy else 0.06, -0.10 if heavy else 0.0), t_hit).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(_pelvis, "position", Vector3(0.0, base_py - (0.08 if heavy else 0.03), skid), t_hit)
	tw.tween_property(_l_arm, "rotation:x", arm_flail, t_hit)
	tw.tween_property(_r_arm, "rotation:x", arm_flail * 0.8, t_hit)
	tw.chain().set_parallel(true)
	tw.tween_property(_torso, "rotation", Vector3(0.06, 0.0, 0.0), t_rec).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_pelvis, "position", Vector3(0.0, base_py, 0.0), t_rec)
	tw.tween_property(_l_arm, "rotation:x", 0.0, t_rec)
	tw.tween_property(_r_arm, "rotation:x", 0.0, t_rec)


func play_hit_stagger() -> void:
	play_heavy_knockback(false, 1.0)


func play_collapse_ko(dur: float = 0.45) -> void:
	if _pelvis == null:
		return
	in_combat_pose = true
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(_pelvis, "position:y", -0.42, dur)
	tw.tween_property(_pelvis, "rotation", Vector3(0.42, 0.25, 0.35), dur)
	tw.tween_property(_torso, "rotation", Vector3(0.55, 0.0, 0.22), dur)
	tw.tween_property(_l_arm, "rotation", Vector3(0.65, 0.0, -0.55), dur)
	tw.tween_property(_r_arm, "rotation", Vector3(0.55, 0.0, 0.55), dur)


func set_hit_flash(active: bool) -> void:
	if _mat_primary == null:
		return
	_mat_primary.emission_enabled = active
	_mat_primary.emission = Color("#FFF0B3")
	_mat_primary.emission_energy_multiplier = 1.6 if active else 0.0
	_mat_secondary.emission_enabled = active
	_mat_secondary.emission = Color("#FF9F1C")
	_mat_secondary.emission_energy_multiplier = 1.2 if active else 0.0


func is_battle_damaged() -> bool:
	return _is_damaged and not _ejected


func get_primary_color() -> Color:
	return _base_primary_col


func get_dark_color() -> Color:
	return _base_secondary_col


func pose_victory(dur: float = 0.42) -> void:
	if _torso == null or _ejected:
		return
	in_combat_pose = true
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_torso, "rotation", Vector3(-0.08, -0.18, 0.0), dur)
	tw.tween_property(_r_arm, "rotation", Vector3(-1.32, 0.18, 0.28), dur)
	tw.tween_property(_l_arm, "rotation", Vector3(-0.24, 0.24, -0.18), dur)
	tw.tween_property(_head, "rotation", Vector3(-0.08, 0.16, 0.0), dur)
	set_thruster_flare(true, 0.55)


func get_muzzle_world_pos(is_left: bool) -> Vector3:
	return to_global(_l_muzzle_local if is_left else _r_muzzle_local)


func get_center_world_pos() -> Vector3:
	return to_global(Vector3(0.0, 0.90, 0.0))
