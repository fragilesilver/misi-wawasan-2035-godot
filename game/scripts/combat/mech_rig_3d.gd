class_name MechRig3D
extends Node3D
## Gritty 1999 PS1 Low-Poly Articulated 3D Wanzer Builder (~260-360 tris/mech).
## Uses nearest-filtered weathered armor texture + FactionPalette colors for Mali-G31 60 FPS!

static var _armor_tex: Texture2D = null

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
var in_combat_pose: bool = false

var _mat_primary: StandardMaterial3D
var _mat_secondary: StandardMaterial3D
var _mat_dark: StandardMaterial3D
var _mat_trim: StandardMaterial3D
var _mat_optic: StandardMaterial3D
var _mat_blade: StandardMaterial3D
var _mat_hex: StandardMaterial3D

var _is_hover: bool = false
var _legs_broken: bool = false
var _any_broken: bool = false
var _ejected: bool = false
var _l_muzzle_local: Vector3 = Vector3(-0.46, 0.72, 0.55)
var _r_muzzle_local: Vector3 = Vector3(0.46, 0.72, 0.55)
var _base_primary_col: Color = Color.WHITE
var _base_secondary_col: Color = Color.GRAY


static func _get_armor_tex() -> Texture2D:
	if _armor_tex == null and ResourceLoader.exists("res://assets/textures_3d/tex_mech_armor.png"):
		_armor_tex = load("res://assets/textures_3d/tex_mech_armor.png")
	return _armor_tex


func _ensure_rig_nodes() -> void:
	if _rig_root != null:
		return
	_rig_root = Node3D.new()
	add_child(_rig_root)

	_pelvis = Node3D.new()
	_rig_root.add_child(_pelvis)

	_l_leg = Node3D.new()
	_l_leg.position = Vector3(-0.20, 0.44, 0.0)
	_pelvis.add_child(_l_leg)

	_r_leg = Node3D.new()
	_r_leg.position = Vector3(0.20, 0.44, 0.0)
	_pelvis.add_child(_r_leg)

	_torso = Node3D.new()
	_torso.position = Vector3(0.0, 0.52, 0.0)
	_pelvis.add_child(_torso)

	_head = Node3D.new()
	_head.position = Vector3(0.0, 0.44, 0.04)
	_torso.add_child(_head)

	_l_arm = Node3D.new()
	_l_arm.position = Vector3(-0.38, 0.28, 0.0)
	_torso.add_child(_l_arm)

	_r_arm = Node3D.new()
	_r_arm.position = Vector3(0.38, 0.28, 0.0)
	_torso.add_child(_r_arm)

	_spark_node = Node3D.new()
	_spark_node.position = Vector3(0.0, 0.85, 0.0)
	_rig_root.add_child(_spark_node)

	_thruster_flare = Node3D.new()
	_thruster_flare.position = Vector3(0.0, 0.16, -0.44)
	_thruster_flare.visible = false
	_torso.add_child(_thruster_flare)
	var fl_mat := StandardMaterial3D.new()
	fl_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fl_mat.albedo_color = Color("#6FFFE9")
	_add_cyl(_thruster_flare, 0.02, 0.11, 0.42, Vector3(-0.14, -0.04, -0.18), fl_mat, Vector3(72, 0, 0), 6)
	_add_cyl(_thruster_flare, 0.02, 0.11, 0.42, Vector3(0.14, -0.04, -0.18), fl_mat, Vector3(72, 0, 0), 6)


func _clear_part_children() -> void:
	for n in [_l_leg, _r_leg, _torso, _head, _l_arm, _r_arm, _spark_node]:
		for c in n.get_children():
			if c != _head and c != _l_arm and c != _r_arm and c != _thruster_flare:
				c.queue_free()
	if _hex_bubble != null and is_instance_valid(_hex_bubble):
		_hex_bubble.queue_free()
		_hex_bubble = null
	if _pilot_fig != null and is_instance_valid(_pilot_fig):
		_pilot_fig.queue_free()
		_pilot_fig = null
		_pilot_arm = null
		_pilot_beacon = null


func _make_mat(col: Color, rough: float = 0.78, metal: float = 0.22, use_tex: bool = true, emissive_e: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	if use_tex and _get_armor_tex() != null:
		m.albedo_texture = _get_armor_tex()
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.roughness = rough
	m.metallic = metal
	if emissive_e > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emissive_e
	return m


func _add_box(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = sz
	mi.mesh = b
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_cyl(parent: Node3D, top_r: float, bot_r: float, h: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, segs: int = 8) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = top_r
	c.bottom_radius = bot_r
	c.height = h
	c.radial_segments = segs
	c.rings = 1
	mi.mesh = c
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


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
	}
	build_from_config(cfg)


func build_from_config(cfg: Dictionary) -> void:
	_ensure_rig_nodes()
	_clear_part_children()

	var pal := FactionPalette.get_palette(String(cfg.get("palette_key", "hadi")))
	var ramp: Array = pal["ramp"]
	_base_primary_col = Color(ramp[3]).lerp(Color(ramp[2]), 0.32)
	_base_secondary_col = Color(ramp[1]).lerp(Color(ramp[2]), 0.35)
	_ejected = bool(cfg.get("ejected", false))
	_any_broken = bool(cfg.get("any_broken", false))

	var dim := 0.55 if _ejected else 1.0
	_mat_primary = _make_mat(_base_primary_col * dim, 0.72, 0.25, true)
	_mat_secondary = _make_mat(_base_secondary_col * dim, 0.80, 0.30, true)
	_mat_dark = _make_mat(Color(ramp[0]).lerp(Color("#1A1F28"), 0.45) * dim, 0.85, 0.35, true)
	_mat_trim = _make_mat(Color(pal["trim"]) * dim, 0.55, 0.50, false)
	_mat_optic = _make_mat(Color(pal["optic"]), 0.20, 0.10, false, 0.0 if _ejected else 1.8)
	_mat_blade = _make_mat(Color("#6FFFE9"), 0.25, 0.60, false, 1.4)

	var legs_key := String(cfg.get("legs_key", "legs_biped"))
	_is_hover = (String(cfg.get("leg_class", "BIPED")) == "HOVER" or legs_key == "legs_hover")
	_legs_broken = (legs_key == "legs_broken")

	# 1. Grounded contact shadow disc
	var sh_mat := StandardMaterial3D.new()
	sh_mat.albedo_color = Color(0.02, 0.03, 0.05, 0.52)
	sh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sh_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_cyl(_rig_root, 0.46, 0.46, 0.015, Vector3(0, 0.01, 0), sh_mat, Vector3.ZERO, 10)

	# 2. Pelvis waist block
	_add_box(_torso, Vector3(0.42, 0.14, 0.34), Vector3(0, -0.05, 0), _mat_dark)
	_add_box(_torso, Vector3(0.16, 0.18, 0.38), Vector3(0, -0.05, 0.02), _mat_secondary)

	# 3. Legs (Biped / Hover / Heavy / Broken)
	_build_legs(legs_key)

	# 4. Chassis Body & Head (distinct silhouettes for all 11 chassis!)
	_build_body(String(cfg.get("body_key", "body_keris")))

	# 5. Backpack
	_build_backpack(String(cfg.get("backpack_key", "backpack_std")))

	# 6. Right & Left Arms + Weapons/Shield
	_build_arm(_r_arm, String(cfg.get("r_arm_key", "arm_rifle")), false)
	_build_arm(_l_arm, String(cfg.get("l_arm_key", "arm_shield")), true)

	# 7. Optional Hex Shield Energy Cage
	if bool(cfg.get("has_hex", false)):
		_mat_hex = StandardMaterial3D.new()
		_mat_hex.albedo_color = Color(0.66, 0.33, 0.97, 0.24)
		_mat_hex.emission_enabled = true
		_mat_hex.emission = Color("#A855F7")
		_mat_hex.emission_energy_multiplier = 0.8
		_mat_hex.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mat_hex.cull_mode = BaseMaterial3D.CULL_DISABLED
		_hex_bubble = _add_cyl(_rig_root, 0.62, 0.68, 1.32, Vector3(0, 0.68, 0), _mat_hex, Vector3.ZERO, 6)

	# 8. Damage sparks if any limb is broken
	if _any_broken:
		var sp_mat := _make_mat(Color("#FF9F1C"), 0.2, 0.0, false, 2.2)
		_add_box(_spark_node, Vector3(0.08, 0.08, 0.08), Vector3(0.18, 0.05, 0.12), sp_mat)
		_add_box(_spark_node, Vector3(0.06, 0.06, 0.06), Vector3(-0.20, -0.08, -0.08), sp_mat)

	# 9. Visible Low-Poly 3D Stranded Pilot Figure standing beside ejected Wanzer (FM3 iconic!)
	if _ejected:
		_build_stranded_pilot()


func _build_stranded_pilot() -> void:
	_pilot_fig = Node3D.new()
	_pilot_fig.position = Vector3(0.56, 0.0, 0.28)
	_rig_root.add_child(_pilot_fig)
	var suit_mat := _make_mat(Color("#EA580C"), 0.65, 0.05, false)
	var helm_mat := _make_mat(Color("#F8FAFC"), 0.35, 0.15, false)
	var visor_mat := _make_mat(Color("#38BDF8"), 0.20, 0.20, false, 1.4)
	var boot_mat := _make_mat(Color("#1E293B"), 0.85, 0.10, false)
	var sh_mat := StandardMaterial3D.new()
	sh_mat.albedo_color = Color(0.02, 0.03, 0.05, 0.55)
	sh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sh_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_cyl(_pilot_fig, 0.16, 0.16, 0.012, Vector3(0, 0.01, 0), sh_mat, Vector3.ZERO, 8)
	# Boots & legs
	_add_box(_pilot_fig, Vector3(0.06, 0.16, 0.08), Vector3(-0.045, 0.08, 0), boot_mat)
	_add_box(_pilot_fig, Vector3(0.06, 0.16, 0.08), Vector3(0.045, 0.08, 0), boot_mat)
	# Flight suit torso + harness
	_add_box(_pilot_fig, Vector3(0.16, 0.20, 0.10), Vector3(0, 0.26, 0), suit_mat)
	_add_box(_pilot_fig, Vector3(0.17, 0.05, 0.11), Vector3(0, 0.26, 0), _mat_trim)
	# White pilot helmet + glowing cyan visor
	_add_box(_pilot_fig, Vector3(0.13, 0.13, 0.13), Vector3(0, 0.42, 0), helm_mat)
	_add_box(_pilot_fig, Vector3(0.11, 0.05, 0.04), Vector3(0, 0.43, 0.06), visor_mat)
	# Left resting arm + Right waving arm pivot
	_add_box(_pilot_fig, Vector3(0.05, 0.16, 0.05), Vector3(-0.11, 0.26, 0), suit_mat, Vector3(0, 0, 12))
	_pilot_arm = Node3D.new()
	_pilot_arm.position = Vector3(0.10, 0.34, 0)
	_pilot_fig.add_child(_pilot_arm)
	_add_box(_pilot_arm, Vector3(0.05, 0.18, 0.05), Vector3(0.02, 0.08, 0), suit_mat, Vector3(0, 0, -24))
	# Blinking amber distress beacon flare on ground beside pilot
	var bc_mat := _make_mat(Color("#FACC15"), 0.2, 0.0, false, 2.4)
	_pilot_beacon = _add_cyl(_pilot_fig, 0.04, 0.06, 0.08, Vector3(0.18, 0.04, 0.10), bc_mat, Vector3.ZERO, 6)


func _build_legs(legs_key: String) -> void:
	match legs_key:
		"legs_hover":
			_l_leg.position = Vector3(-0.22, 0.42, 0.0)
			_r_leg.position = Vector3(0.22, 0.42, 0.0)
			for leg in [_l_leg, _r_leg]:
				# Swept coastal hydro-thruster hover pods
				_add_box(leg, Vector3(0.24, 0.18, 0.46), Vector3(0, -0.14, 0.02), _mat_primary, Vector3(8, 0, 0))
				_add_box(leg, Vector3(0.26, 0.10, 0.56), Vector3(0, -0.26, 0.05), _mat_secondary)
				_add_box(leg, Vector3(0.18, 0.06, 0.44), Vector3(0, -0.32, 0.04), _mat_optic)
		"legs_heavy":
			_l_leg.position = Vector3(-0.24, 0.44, 0.0)
			_r_leg.position = Vector3(0.24, 0.44, 0.0)
			for leg in [_l_leg, _r_leg]:
				# Armored pillar-like bastion legs
				_add_box(leg, Vector3(0.26, 0.24, 0.28), Vector3(0, -0.08, 0.0), _mat_secondary)
				_add_box(leg, Vector3(0.30, 0.28, 0.34), Vector3(0, -0.26, 0.02), _mat_primary)
				_add_box(leg, Vector3(0.32, 0.10, 0.44), Vector3(0, -0.39, 0.06), _mat_dark)
				_add_box(leg, Vector3(0.24, 0.06, 0.12), Vector3(0, -0.18, 0.18), _mat_trim)
		"legs_broken":
			_pelvis.position.y = -0.12
			for leg in [_l_leg, _r_leg]:
				_add_box(leg, Vector3(0.18, 0.16, 0.20), Vector3(0, -0.08, 0.0), _mat_dark, Vector3(18, 0, 14))
				_add_box(leg, Vector3(0.20, 0.12, 0.28), Vector3(0, -0.24, 0.05), _mat_secondary, Vector3(-12, 0, -8))
		_:
			# Crisp PS1 reverse-knee / armored Wanzer biped legs
			_l_leg.position = Vector3(-0.20, 0.44, 0.0)
			_r_leg.position = Vector3(0.20, 0.44, 0.0)
			for leg in [_l_leg, _r_leg]:
				_add_box(leg, Vector3(0.18, 0.22, 0.20), Vector3(0, -0.08, 0.03), _mat_secondary, Vector3(-12, 0, 0))
				_add_box(leg, Vector3(0.20, 0.26, 0.22), Vector3(0, -0.27, -0.02), _mat_primary, Vector3(10, 0, 0))
				_add_box(leg, Vector3(0.16, 0.10, 0.10), Vector3(0, -0.18, 0.12), _mat_trim)
				_add_box(leg, Vector3(0.22, 0.09, 0.34), Vector3(0, -0.39, 0.06), _mat_dark)


func _build_body(body_key: String) -> void:
	match body_key:
		"body_besi", "body_perisai", "body_monolith":
			# Broad angular bunker-plate heavy Wanzer torso
			_add_box(_torso, Vector3(0.64, 0.42, 0.48), Vector3(0, 0.21, 0), _mat_primary)
			_add_box(_torso, Vector3(0.48, 0.26, 0.54), Vector3(0, 0.22, 0.04), _mat_secondary)
			_add_box(_torso, Vector3(0.56, 0.08, 0.52), Vector3(0, 0.38, 0.02), _mat_trim)
			# Recessed fortress visor head
			_add_box(_head, Vector3(0.32, 0.16, 0.28), Vector3(0, 0.04, 0.02), _mat_dark)
			_add_box(_head, Vector3(0.26, 0.06, 0.05), Vector3(0, 0.04, 0.15), _mat_optic)
		"body_perahu", "body_kupu", "body_strider":
			# Sleek forward-cant recon/aerial Wanzer hull
			_add_box(_torso, Vector3(0.46, 0.34, 0.46), Vector3(0, 0.20, 0.02), _mat_primary, Vector3(10, 0, 0))
			_add_box(_torso, Vector3(0.34, 0.20, 0.52), Vector3(0, 0.24, 0.08), _mat_secondary, Vector3(14, 0, 0))
			_add_box(_torso, Vector3(0.54, 0.06, 0.22), Vector3(0, 0.34, -0.06), _mat_trim, Vector3(-12, 0, 0))
			# Swept mono-eye / twin sensor head fin
			_add_box(_head, Vector3(0.22, 0.16, 0.30), Vector3(0, 0.04, 0.04), _mat_primary)
			_add_box(_head, Vector3(0.04, 0.18, 0.16), Vector3(0, 0.14, -0.04), _mat_trim, Vector3(-22, 0, 0))
			_add_box(_head, Vector3(0.20, 0.05, 0.06), Vector3(0, 0.05, 0.18), _mat_optic)
		"body_hantu", "body_prime":
			# Anomalous sharp faceted Obsidian-Hex invader chassis
			_add_box(_torso, Vector3(0.58, 0.44, 0.46), Vector3(0, 0.24, 0), _mat_primary, Vector3(8, 0, 0))
			_add_box(_torso, Vector3(0.24, 0.32, 0.54), Vector3(0, 0.22, 0.06), _mat_dark, Vector3(-12, 0, 0))
			_add_box(_torso, Vector3(0.72, 0.10, 0.24), Vector3(0, 0.40, -0.02), _mat_trim)
			# Floating crimson/cyan alien crown sensor
			_add_cyl(_head, 0.06, 0.18, 0.24, Vector3(0, 0.10, 0.04), _mat_secondary, Vector3(12, 0, 0), 6)
			_add_box(_head, Vector3(0.10, 0.10, 0.10), Vector3(0, 0.08, 0.16), _mat_optic)
		"body_meridian":
			# Angular corporate Mercenary Wanzer (boxy FM3 Zenith/Meridian silhouette)
			_add_box(_torso, Vector3(0.54, 0.38, 0.44), Vector3(0, 0.20, 0), _mat_primary)
			_add_box(_torso, Vector3(0.42, 0.22, 0.48), Vector3(0, 0.22, 0.04), _mat_dark)
			_add_box(_torso, Vector3(0.48, 0.06, 0.14), Vector3(0, 0.36, 0.16), _mat_trim)
			_add_box(_head, Vector3(0.24, 0.18, 0.26), Vector3(0, 0.06, 0.02), _mat_secondary)
			_add_box(_head, Vector3(0.20, 0.06, 0.05), Vector3(0, 0.07, 0.14), _mat_optic)
		_:
			# Iconic Keris-01 / Rimba Bruneian Hero Wanzer (angular chest + Brunei gold collar crest + twin visor)
			_add_box(_torso, Vector3(0.54, 0.38, 0.44), Vector3(0, 0.20, 0), _mat_primary)
			_add_box(_torso, Vector3(0.36, 0.24, 0.50), Vector3(0, 0.20, 0.05), _mat_secondary)
			_add_box(_torso, Vector3(0.50, 0.07, 0.30), Vector3(0, 0.38, 0.06), _mat_trim)
			# Head + antenna + glowing visor slit
			_add_box(_head, Vector3(0.24, 0.18, 0.26), Vector3(0, 0.07, 0.02), _mat_primary)
			_add_box(_head, Vector3(0.22, 0.05, 0.05), Vector3(0, 0.07, 0.14), _mat_optic)
			_add_box(_head, Vector3(0.03, 0.18, 0.03), Vector3(0.11, 0.18, -0.04), _mat_trim, Vector3(-15, 0, 0))


func _build_backpack(bp_key: String) -> void:
	match bp_key:
		"backpack_turbo":
			_add_box(_torso, Vector3(0.44, 0.30, 0.24), Vector3(0, 0.24, -0.32), _mat_secondary)
			_add_cyl(_torso, 0.08, 0.11, 0.22, Vector3(-0.15, 0.14, -0.40), _mat_dark, Vector3(24, 0, 0), 6)
			_add_cyl(_torso, 0.08, 0.11, 0.22, Vector3(0.15, 0.14, -0.40), _mat_dark, Vector3(24, 0, 0), 6)
			_add_box(_torso, Vector3(0.10, 0.06, 0.06), Vector3(-0.15, 0.06, -0.44), _mat_optic)
			_add_box(_torso, Vector3(0.10, 0.06, 0.06), Vector3(0.15, 0.06, -0.44), _mat_optic)
		"backpack_repair":
			_add_box(_torso, Vector3(0.48, 0.34, 0.26), Vector3(0, 0.24, -0.33), _mat_primary)
			_add_box(_torso, Vector3(0.20, 0.06, 0.04), Vector3(0, 0.26, -0.47), _mat_optic)
			_add_box(_torso, Vector3(0.06, 0.20, 0.04), Vector3(0, 0.26, -0.47), _mat_optic)
		"backpack_emp":
			_add_box(_torso, Vector3(0.38, 0.30, 0.24), Vector3(0, 0.24, -0.32), _mat_dark)
			_add_cyl(_torso, 0.05, 0.07, 0.42, Vector3(-0.14, 0.44, -0.34), _mat_optic, Vector3(-16, 0, 8), 6)
			_add_cyl(_torso, 0.05, 0.07, 0.42, Vector3(0.14, 0.44, -0.34), _mat_optic, Vector3(-16, 0, -8), 6)
		"backpack_hex":
			_add_cyl(_torso, 0.18, 0.22, 0.36, Vector3(0, 0.28, -0.34), _mat_dark, Vector3(12, 0, 0), 6)
			_add_box(_torso, Vector3(0.12, 0.26, 0.08), Vector3(0, 0.28, -0.48), _mat_optic)
		_:
			# Standard military power pack
			_add_box(_torso, Vector3(0.42, 0.30, 0.22), Vector3(0, 0.22, -0.31), _mat_secondary)
			_add_box(_torso, Vector3(0.32, 0.10, 0.06), Vector3(0, 0.30, -0.43), _mat_trim)


func _build_arm(pivot: Node3D, arm_key: String, is_left: bool) -> void:
	var side := -1.0 if is_left else 1.0
	if arm_key == "arm_broken":
		# Charred blasted shoulder stump
		_add_box(pivot, Vector3(0.16, 0.14, 0.18), Vector3(side * 0.04, 0.0, 0.0), _mat_dark, Vector3(14, 0, side * -18))
		return

	# Armored Wanzer Pauldron (shoulder pad) + Upper Arm + Forearm
	_add_box(pivot, Vector3(0.24, 0.22, 0.26), Vector3(side * 0.08, 0.04, 0.0), _mat_primary, Vector3(0, 0, side * -8))
	_add_box(pivot, Vector3(0.26, 0.05, 0.24), Vector3(side * 0.08, 0.14, 0.0), _mat_trim, Vector3(0, 0, side * -8))
	_add_box(pivot, Vector3(0.15, 0.24, 0.16), Vector3(side * 0.10, -0.14, 0.02), _mat_secondary)
	_add_box(pivot, Vector3(0.16, 0.16, 0.28), Vector3(side * 0.10, -0.24, 0.14), _mat_primary)

	var muzzle := Vector3(side * 0.48, 0.60, 0.62)
	match arm_key:
		"arm_keris":
			# Glowing Malay Vibro-Keris tactical blade!
			_add_box(pivot, Vector3(0.08, 0.10, 0.18), Vector3(side * 0.10, -0.24, 0.34), _mat_trim)
			_add_box(pivot, Vector3(0.04, 0.11, 0.52), Vector3(side * 0.10, -0.22, 0.62), _mat_blade, Vector3(0, 6 * side, 0))
			muzzle = Vector3(side * 0.48, 0.60, 0.86)
		"arm_railgun":
			# Twin long magnetic railgun accelerator barrels
			_add_box(pivot, Vector3(0.14, 0.16, 0.72), Vector3(side * 0.10, -0.22, 0.46), _mat_dark)
			_add_box(pivot, Vector3(0.05, 0.06, 0.88), Vector3(side * 0.10, -0.18, 0.64), _mat_optic)
			muzzle = Vector3(side * 0.48, 0.60, 1.08)
		"arm_missile":
			# Bulky 6-tube shoulder/arm missile launcher pod
			_add_box(pivot, Vector3(0.24, 0.24, 0.36), Vector3(side * 0.12, 0.18, 0.06), _mat_secondary)
			_add_box(pivot, Vector3(0.20, 0.18, 0.05), Vector3(side * 0.12, 0.18, 0.25), _mat_trim)
			muzzle = Vector3(side * 0.50, 0.96, 0.34)
		"arm_emp":
			# Petir EMP pulse emitter coil
			_add_cyl(pivot, 0.08, 0.10, 0.46, Vector3(side * 0.10, -0.22, 0.44), _mat_dark, Vector3(90, 0, 0), 8)
			_add_cyl(pivot, 0.11, 0.11, 0.08, Vector3(side * 0.10, -0.22, 0.58), _mat_optic, Vector3(90, 0, 0), 8)
			muzzle = Vector3(side * 0.48, 0.60, 0.74)
		"arm_plasma":
			# Invader plasma cannon
			_add_box(pivot, Vector3(0.18, 0.18, 0.56), Vector3(side * 0.10, -0.22, 0.44), _mat_dark)
			_add_box(pivot, Vector3(0.10, 0.10, 0.40), Vector3(side * 0.10, -0.22, 0.58), _mat_optic)
			muzzle = Vector3(side * 0.48, 0.60, 0.82)
		"arm_shield":
			# Heavy vertical Wanzer combat riot/buckler shield
			_add_box(pivot, Vector3(0.08, 0.54, 0.38), Vector3(side * 0.22, -0.14, 0.18), _mat_primary, Vector3(0, side * 14, 0))
			_add_box(pivot, Vector3(0.09, 0.10, 0.34), Vector3(side * 0.23, 0.04, 0.18), _mat_trim, Vector3(0, side * 14, 0))
		"arm_empty":
			pass
		_:
			# Tactical assault rifle / machine gun
			_add_box(pivot, Vector3(0.11, 0.14, 0.58), Vector3(side * 0.10, -0.22, 0.44), _mat_dark)
			_add_box(pivot, Vector3(0.06, 0.14, 0.12), Vector3(side * 0.10, -0.32, 0.36), _mat_trim)
			muzzle = Vector3(side * 0.48, 0.60, 0.76)

	if is_left:
		_l_muzzle_local = muzzle
	else:
		_r_muzzle_local = muzzle


func set_facing_grid(dir: Vector2i) -> void:
	# Grid mapping: +X = world +X, +Y = world +Z; Mech faces +Z in local space!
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
		_pilot_fig.position.y = absf(sin(t * 4.2)) * 0.04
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


func animate_walk(t: float) -> void:
	if _l_leg == null or _r_leg == null:
		return
	if _is_hover:
		_torso.rotation.x = 0.18
		set_thruster_flare(true)
		return
	# Heavy multi-ton hydraulic Wanzer stomp cadence!
	var phase := t * 11.0
	var swing := sin(phase) * 0.48
	var stomp := absf(cos(phase))
	_l_leg.rotation.x = swing
	_r_leg.rotation.x = -swing
	_l_arm.rotation.x = -swing * 0.38
	_r_arm.rotation.x = swing * 0.38
	_torso.rotation.x = 0.11 + stomp * 0.04
	_torso.rotation.z = sin(phase) * 0.06
	_pelvis.position.y = -0.04 + (1.0 - stomp) * 0.07


func set_thruster_flare(active: bool) -> void:
	if _thruster_flare != null:
		_thruster_flare.visible = active


func reset_pose(smooth_dur: float = 0.0) -> void:
	in_combat_pose = false
	set_thruster_flare(false)
	if _l_leg == null:
		return
	var base_py := -0.12 if _legs_broken else 0.0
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
	# Authentic FM3 heavy Wanzer pre-shot aiming stance: crouch brace + torso twist + weapon raise!
	if _torso == null:
		return
	in_combat_pose = true
	var fire_arm := _l_arm if is_left else _r_arm
	var off_arm := _r_arm if is_left else _l_arm
	var side := -1.0 if is_left else 1.0
	var base_py := -0.12 if _legs_broken else 0.0
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	# Heavy leg hydraulic squat to plant feet before recoil!
	tw.tween_property(_pelvis, "position:y", base_py - 0.08, dur)
	tw.tween_property(_l_leg, "rotation:x", -0.22, dur)
	tw.tween_property(_r_leg, "rotation:x", 0.20, dur)
	if weapon_family == WeaponData.Family.MISSILE:
		# Brace backward & pitch shoulder missile launcher upward
		tw.tween_property(_torso, "rotation", Vector3(-0.18, -side * 0.16, 0.0), dur)
		tw.tween_property(fire_arm, "rotation", Vector3(-0.32, 0.0, side * 0.10), dur)
		tw.tween_property(off_arm, "rotation", Vector3(0.18, 0.0, -side * 0.14), dur)
	elif weapon_family == WeaponData.Family.MELEE:
		# Forward coiled boost-charge crouch
		tw.tween_property(_torso, "rotation", Vector3(0.24, side * 0.34, 0.0), dur)
		tw.tween_property(fire_arm, "rotation", Vector3(-0.85, side * 0.25, side * 0.22), dur)
		tw.tween_property(off_arm, "rotation", Vector3(-0.25, -side * 0.30, 0.0), dur)
	else:
		# Heavy rifle / railgun / EMP leveled shoulder aim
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
	var base_py := -0.12 if _legs_broken else -0.08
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
	tw.tween_property(_pelvis, "position:y", (-0.12 if _legs_broken else 0.0) - 0.10, dur)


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
	# Defender raises heavy Left Buckler Shield across torso and absorbs impact shock!
	if _l_arm == null:
		return
	in_combat_pose = true
	var base_py := -0.12 if _legs_broken else 0.0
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
	# Heavy armored stagger: torso violently snaps back, feet skid backward, then weight settles!
	if _torso == null:
		return
	in_combat_pose = true
	var base_py := -0.12 if _legs_broken else 0.0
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
	# Dramatic heavy Wanzer buckle & collapse as body HP hits 0!
	if _pelvis == null:
		return
	in_combat_pose = true
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(_pelvis, "position:y", -0.34, dur)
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


func get_muzzle_world_pos(is_left: bool) -> Vector3:
	return to_global(_l_muzzle_local if is_left else _r_muzzle_local)


func get_center_world_pos() -> Vector3:
	return to_global(Vector3(0.0, 0.72, 0.0))
