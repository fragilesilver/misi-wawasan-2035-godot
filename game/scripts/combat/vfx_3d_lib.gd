class_name Vfx3DLib
extends RefCounted
## Cached procedural textured 3D weapon VFX engine for Allwinner H700 / Mali-G31 (GLES3).
## Uses additive crossed-quad beams/flames, billowing volumetric smoke billboards, curved
## fanning Bezier missile salvos, jagged crackling electric arcs, and radial spark showers.

const TEX_DIR := "res://assets/textures_3d/"
const VFX_TEXTURES := {
	"muzzle_side": "vfx_muzzle_side.png",
	"muzzle_front": "vfx_muzzle_front.png",
	"muzzle_energy": "vfx_muzzle_energy.png",
	"fireball": "vfx_fireball.png",
	"smoke": "vfx_smoke_plume.png",
	"lightning": "vfx_lightning_beam.png",
	"comet": "vfx_trail_comet.png",
	"spark": "vfx_spark_streak.png",
	"slash": "vfx_slash_crescent.png",
	"ring": "vfx_shockwave_ring.png",
	"thruster_plasma": "vfx_thruster_plasma.png",
	"thruster_fire": "vfx_thruster_fire.png",
	"ricochet": "vfx_ricochet_needle.png",
}

static var _tex_cache: Dictionary = {}
static var _mesh_crossed_forward: ArrayMesh = null
static var _mesh_crossed_center: ArrayMesh = null
static var _mesh_quad: QuadMesh = null
static var _mesh_plane: PlaneMesh = null
static var _mesh_missile_body: CylinderMesh = null
static var _rng := RandomNumberGenerator.new()
static var _rng_ready := false


static func _ensure_rng() -> void:
	if not _rng_ready:
		_rng.randomize()
		_rng_ready = true


static func get_tex(key: String) -> Texture2D:
	if _tex_cache.has(key):
		return _tex_cache[key]
	var fname: String = VFX_TEXTURES.get(key, "")
	if fname == "":
		return null
	var full := TEX_DIR + fname
	var tex: Texture2D = load(full) if ResourceLoader.exists(full) else null
	_tex_cache[key] = tex
	return tex


static func get_crossed_forward_mesh() -> ArrayMesh:
	# Two perpendicular quads from z=0 (u=0, muzzle) to z=-1 (u=1, tip), width -0.5..+0.5 (v=0..1).
	if _mesh_crossed_forward != null:
		return _mesh_crossed_forward
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Vertical plane (YZ)
	_add_quad(st,
		Vector3(0.0, -0.5, 0.0), Vector2(0.0, 1.0),
		Vector3(0.0, 0.5, 0.0), Vector2(0.0, 0.0),
		Vector3(0.0, 0.5, -1.0), Vector2(1.0, 0.0),
		Vector3(0.0, -0.5, -1.0), Vector2(1.0, 1.0))
	# Horizontal plane (XZ)
	_add_quad(st,
		Vector3(-0.5, 0.0, 0.0), Vector2(0.0, 1.0),
		Vector3(0.5, 0.0, 0.0), Vector2(0.0, 0.0),
		Vector3(0.5, 0.0, -1.0), Vector2(1.0, 0.0),
		Vector3(-0.5, 0.0, -1.0), Vector2(1.0, 1.0))
	# 45-degree diagonal plane for extra volumetric richness at oblique isometric angles
	var d := 0.35355
	_add_quad(st,
		Vector3(-d, -d, 0.0), Vector2(0.0, 1.0),
		Vector3(d, d, 0.0), Vector2(0.0, 0.0),
		Vector3(d, d, -1.0), Vector2(1.0, 0.0),
		Vector3(-d, -d, -1.0), Vector2(1.0, 1.0))
	_mesh_crossed_forward = st.commit()
	return _mesh_crossed_forward


static func get_crossed_center_mesh() -> ArrayMesh:
	# Two perpendicular quads centered at origin: z=+0.5 (u=0 tail) to z=-0.5 (u=1 head).
	if _mesh_crossed_center != null:
		return _mesh_crossed_center
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_quad(st,
		Vector3(0.0, -0.5, 0.5), Vector2(0.0, 1.0),
		Vector3(0.0, 0.5, 0.5), Vector2(0.0, 0.0),
		Vector3(0.0, 0.5, -0.5), Vector2(1.0, 0.0),
		Vector3(0.0, -0.5, -0.5), Vector2(1.0, 1.0))
	_add_quad(st,
		Vector3(-0.5, 0.0, 0.5), Vector2(0.0, 1.0),
		Vector3(0.5, 0.0, 0.5), Vector2(0.0, 0.0),
		Vector3(0.5, 0.0, -0.5), Vector2(1.0, 0.0),
		Vector3(-0.5, 0.0, -0.5), Vector2(1.0, 1.0))
	_mesh_crossed_center = st.commit()
	return _mesh_crossed_center


static func _add_quad(st: SurfaceTool, p0: Vector3, u0: Vector2, p1: Vector3, u1: Vector2, p2: Vector3, u2: Vector2, p3: Vector3, u3: Vector2) -> void:
	st.set_uv(u0); st.add_vertex(p0)
	st.set_uv(u1); st.add_vertex(p1)
	st.set_uv(u2); st.add_vertex(p2)
	st.set_uv(u0); st.add_vertex(p0)
	st.set_uv(u2); st.add_vertex(p2)
	st.set_uv(u3); st.add_vertex(p3)


static func get_quad_mesh() -> QuadMesh:
	if _mesh_quad == null:
		_mesh_quad = QuadMesh.new()
		_mesh_quad.size = Vector2(1.0, 1.0)
	return _mesh_quad


static func get_plane_mesh() -> PlaneMesh:
	if _mesh_plane == null:
		_mesh_plane = PlaneMesh.new()
		_mesh_plane.size = Vector2(1.0, 1.0)
	return _mesh_plane


static func get_missile_body_mesh() -> CylinderMesh:
	if _mesh_missile_body == null:
		_mesh_missile_body = CylinderMesh.new()
		_mesh_missile_body.top_radius = 0.032
		_mesh_missile_body.bottom_radius = 0.055
		_mesh_missile_body.height = 0.34
		_mesh_missile_body.radial_segments = 6
	return _mesh_missile_body


static func _make_mat(tex_key: String, col: Color, additive: bool = true, billboard: bool = false, priority: int = 2) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = col
	m.albedo_texture = get_tex(tex_key)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	m.render_priority = priority
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	if billboard:
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
	return m


static func _safe_look_at(node: Node3D, target: Vector3) -> void:
	var diff := target - node.global_position
	if diff.length_squared() < 0.0004:
		return
	var up := Vector3.UP
	if absf(diff.normalized().dot(Vector3.UP)) > 0.985:
		up = Vector3.RIGHT
	node.look_at(target, up)


static func spawn_muzzle_flash(root: Node3D, pos: Vector3, aim_target: Vector3, weapon: WeaponData, speed: float = 1.0) -> void:
	_ensure_rng()
	var is_plasma := (weapon.sfx_fire == "sfx_wpn_plasma_invader")
	var is_rail := (weapon.family == WeaponData.Family.RAIL)
	var is_emp := (weapon.family == WeaponData.Family.EMP)
	var is_missile := (weapon.family == WeaponData.Family.MISSILE)
	var is_shotgun: bool = (weapon.arm_sprite_key == "arm_shotgun" or (weapon.hits >= 5 and weapon.family == WeaponData.Family.ASSAULT))
	var dur := (0.14 if (is_rail or is_emp or is_shotgun) else 0.105) / maxf(0.5, speed)

	var dir := (aim_target - pos).normalized()
	# 1. Directional crossed-plane side flame plume pushed cleanly ahead of barrel tip!
	var plume := MeshInstance3D.new()
	plume.mesh = get_crossed_forward_mesh()
	var plume_key := "muzzle_energy" if (is_rail or is_emp or is_plasma) else "muzzle_side"
	var plume_col := Color(0.45, 0.95, 1.0, 1.0) if is_rail else (Color(0.55, 0.92, 1.0, 1.0) if is_emp else (Color(0.95, 0.42, 1.0, 1.0) if is_plasma else Color(1.0, 0.98, 0.94, 1.0)))
	var plume_mat := _make_mat(plume_key, plume_col, true, false, 4)
	plume.material_override = plume_mat
	root.add_child(plume)
	plume.global_position = pos + dir * 0.14
	_safe_look_at(plume, aim_target)
	plume.rotate_object_local(Vector3.FORWARD, _rng.randf_range(0.0, TAU))
	var w_scale := 1.08 if is_shotgun else (0.94 if is_rail else (0.86 if is_missile else 0.72))
	var len_scale := 1.65 if is_rail else (1.55 if is_shotgun else (1.28 if is_missile else 1.22))
	plume.scale = Vector3(w_scale * 0.60, w_scale * 0.60, len_scale * 0.60)
	var tw := root.create_tween()
	tw.tween_property(plume, "scale", Vector3(w_scale * 1.20, w_scale * 1.20, len_scale * 1.22), dur * 0.45).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(plume_mat, "albedo_color:a", 0.0, dur)
	tw.finished.connect(plume.queue_free)

	# 2. Front-view starburst billboard flash right at barrel mouth
	var star := MeshInstance3D.new()
	star.mesh = get_quad_mesh()
	var star_col := Color(0.55, 0.96, 1.0, 1.0) if (is_rail or is_emp) else (Color(1.0, 0.52, 1.0, 1.0) if is_plasma else Color(1.0, 0.98, 0.92, 1.0))
	var star_mat := _make_mat("muzzle_front", star_col, true, true, 5)
	star.material_override = star_mat
	root.add_child(star)
	star.global_position = pos + dir * 0.18
	var s0 := 0.68 if (is_rail or is_shotgun) else 0.50
	star.scale = Vector3(s0, s0, s0)
	var tw2 := root.create_tween()
	tw2.tween_property(star, "scale", Vector3(s0 * 2.15, s0 * 2.15, s0 * 2.15), dur)
	tw2.parallel().tween_property(star_mat, "albedo_color:a", 0.0, dur)
	tw2.finished.connect(star.queue_free)

	# 3. Fast forward-spraying incandescent muzzle sparks
	var spark_col := Color("#7DD3FC") if (is_rail or is_emp) else (Color("#F0ABFC") if is_plasma else Color("#FDBA74"))
	spawn_spark_shower(root, pos + dir * 0.12, spark_col, 8 if (is_shotgun or is_rail) else 5, dir * 1.75, 0.65, speed)

	# 4. Subtle powder smoke puff on ballistic/missile launch
	if not is_rail and not is_emp and not is_plasma:
		spawn_smoke_puff(root, pos + dir * 0.20, Color(0.84, 0.86, 0.90, 0.45), 0.55 if is_missile else 0.34, speed)


static func spawn_tracer_volley(root: Node3D, from_p: Vector3, to_p: Vector3, weapon: WeaponData, speed: float = 1.0) -> void:
	_ensure_rng()
	var is_plasma := (weapon.sfx_fire == "sfx_wpn_plasma_invader")
	var is_shotgun: bool = (weapon.arm_sprite_key == "arm_shotgun" or (weapon.hits >= 5 and weapon.family == WeaponData.Family.ASSAULT))
	var pellets := 4 if is_shotgun else 1
	var col := Color("#E879F9") if is_plasma else (Color("#FDE047") if is_shotgun else Color("#FDBA74"))
	var core_col := Color("#FFFFFF")
	var travel := (0.12 if is_plasma else 0.095) / maxf(0.5, speed)
	var main_tw: Tween = null

	for p_idx in range(pellets):
		var spread := Vector3.ZERO
		if is_shotgun and p_idx > 0:
			spread = Vector3(_rng.randf_range(-0.34, 0.34), _rng.randf_range(-0.24, 0.28), _rng.randf_range(-0.34, 0.34))
		var dst := to_p + spread

		var holder := Node3D.new()
		root.add_child(holder)
		holder.global_position = from_p
		_safe_look_at(holder, dst)

		# Outer glowing comet streak
		var outer := MeshInstance3D.new()
		outer.mesh = get_crossed_center_mesh()
		var om := _make_mat("comet", col, true, false, 4)
		outer.material_override = om
		var w := 0.34 if is_plasma else (0.24 if is_shotgun else 0.28)
		var ln := 1.25 if is_plasma else (1.05 if is_shotgun else 1.35)
		outer.scale = Vector3(w, w, ln)
		holder.add_child(outer)

		# Inner blinding white hot core
		var inner := MeshInstance3D.new()
		inner.mesh = get_crossed_center_mesh()
		var im := _make_mat("comet", core_col, true, false, 5)
		inner.material_override = im
		inner.scale = Vector3(w * 0.45, w * 0.45, ln * 0.72)
		holder.add_child(inner)

		var tw := root.create_tween()
		tw.tween_property(holder, "global_position", dst, travel)
		tw.finished.connect(holder.queue_free)
		if p_idx == 0:
			main_tw = tw

		# Trailing glowing energy motes behind plasma or heavy shots
		if is_plasma or p_idx == 0:
			for frac in [0.28, 0.58]:
				var mote_pos := from_p.lerp(dst, frac) + Vector3(_rng.randf_range(-0.08, 0.08), _rng.randf_range(-0.08, 0.08), _rng.randf_range(-0.08, 0.08))
				spawn_spark_mote(root, mote_pos, col, 0.24 if is_plasma else 0.16, 0.18 / maxf(0.5, speed))

	if main_tw != null:
		await main_tw.finished


static func spawn_rail_charge(root: Node3D, pos: Vector3, aim_target: Vector3, speed: float = 1.0) -> void:
	_ensure_rng()
	var dur := 0.34 / maxf(0.5, speed)
	# Converging textured shockwave rings + glowing core flare around Railgun barrel!
	for k in range(2):
		var ring := MeshInstance3D.new()
		ring.mesh = get_quad_mesh()
		var col := Color(0.40, 0.96, 1.0, 0.92) if k == 0 else Color(0.85, 0.98, 1.0, 0.95)
		var m := _make_mat("ring", col, true, false, 4)
		ring.material_override = m
		root.add_child(ring)
		ring.global_position = pos + (aim_target - pos).normalized() * (0.12 * float(k))
		_safe_look_at(ring, aim_target)
		ring.scale = Vector3(1.15 - float(k) * 0.25, 1.15 - float(k) * 0.25, 1.0)
		var tw := root.create_tween()
		tw.tween_property(ring, "scale", Vector3(0.12, 0.12, 1.0), dur)
		tw.parallel().tween_property(m, "albedo_color:a", 0.0, dur)
		tw.finished.connect(ring.queue_free)
	spawn_spark_shower(root, pos, Color("#67E8F9"), 5, Vector3.ZERO, 0.35, speed)


static func spawn_rail_beam(root: Node3D, from_p: Vector3, to_p: Vector3, speed: float = 1.0) -> void:
	_ensure_rng()
	var span := from_p.distance_to(to_p)
	if span < 0.05:
		return
	var dur := 0.30 / maxf(0.5, speed)

	# 1. Blinding full-length crossed lightning/plasma beam (outer cyan halo + white-hot filament)
	for layer in range(2):
		var beam := MeshInstance3D.new()
		beam.mesh = get_crossed_forward_mesh()
		var col := Color(0.28, 0.94, 1.0, 0.95) if layer == 0 else Color(1.0, 1.0, 1.0, 1.0)
		var bm := _make_mat("lightning", col, true, false, 4 + layer)
		beam.material_override = bm
		root.add_child(beam)
		beam.global_position = from_p
		_safe_look_at(beam, to_p)
		if layer == 1:
			beam.rotate_object_local(Vector3.FORWARD, 0.78)
		var w := 0.56 if layer == 0 else 0.22
		beam.scale = Vector3(w, w, span)
		var tw := root.create_tween()
		tw.tween_property(beam, "scale", Vector3(w * 2.1, w * 2.1, span), dur)
		tw.parallel().tween_property(bm, "albedo_color:a", 0.0, dur)
		tw.finished.connect(beam.queue_free)

	# 2. Secondary jagged electric lightning arc crackling along the accelerator path!
	spawn_lightning_chain(root, from_p, to_p, Color("#38BDF8"), 5, 0.32, speed)

	# 3. 4 expanding textured Mach shockwave rings perpendicular to the beam!
	for frac in [0.16, 0.42, 0.68, 0.90]:
		var rp := from_p.lerp(to_p, frac)
		var ring := MeshInstance3D.new()
		ring.mesh = get_quad_mesh()
		var rm := _make_mat("ring", Color(0.48, 0.97, 1.0, 0.90), true, false, 4)
		ring.material_override = rm
		root.add_child(ring)
		ring.global_position = rp
		_safe_look_at(ring, to_p)
		ring.scale = Vector3(0.26, 0.26, 1.0)
		var rtw := root.create_tween()
		rtw.tween_property(ring, "scale", Vector3(1.55, 1.55, 1.0), dur * 0.95).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		rtw.parallel().tween_property(rm, "albedo_color:a", 0.0, dur * 0.95)
		rtw.finished.connect(ring.queue_free)


static func spawn_emp_discharge(root: Node3D, from_p: Vector3, to_p: Vector3, speed: float = 1.0) -> void:
	_ensure_rng()
	# 3 parallel crackling jagged 3D lightning chains (cyan, blinding white, violet!)
	spawn_lightning_chain(root, from_p, to_p, Color("#38BDF8"), 6, 0.42, speed)
	spawn_lightning_chain(root, from_p, to_p, Color("#E0F2FE"), 5, 0.24, speed)
	spawn_lightning_chain(root, from_p, to_p, Color("#C084FC"), 6, 0.50, speed)
	# Twin intersecting shockwave rings + dense electric spark burst at target (Ref Image 3!)
	spawn_shockwave_ring(root, to_p, Color("#38BDF8"), 1.75, true, speed)
	spawn_shockwave_ring(root, to_p + Vector3(0, 0.15, 0), Color("#C084FC"), 1.35, false, speed)
	spawn_spark_shower(root, to_p, Color("#7DD3FC"), 12, Vector3(0, 0.5, 0), 1.35, speed)


static func spawn_lightning_chain(root: Node3D, from_p: Vector3, to_p: Vector3, col: Color, segs: int = 6, jitter: float = 0.36, speed: float = 1.0) -> void:
	_ensure_rng()
	var dur := 0.28 / maxf(0.5, speed)
	var prev := from_p
	for i in range(1, segs + 1):
		var frac := float(i) / float(segs)
		var nxt := from_p.lerp(to_p, frac)
		if i < segs:
			nxt += Vector3(_rng.randf_range(-jitter, jitter), _rng.randf_range(-jitter * 0.7, jitter), _rng.randf_range(-jitter, jitter))
		var dist := prev.distance_to(nxt)
		if dist > 0.03:
			var mi := MeshInstance3D.new()
			mi.mesh = get_crossed_forward_mesh()
			var m := _make_mat("lightning", col, true, false, 5)
			mi.material_override = m
			root.add_child(mi)
			mi.global_position = prev
			_safe_look_at(mi, nxt)
			mi.rotate_object_local(Vector3.FORWARD, _rng.randf_range(0.0, TAU))
			mi.scale = Vector3(0.32, 0.32, dist)
			var tw := root.create_tween()
			tw.tween_property(mi, "scale", Vector3(0.54, 0.54, dist), dur)
			tw.parallel().tween_property(m, "albedo_color:a", 0.0, dur)
			tw.finished.connect(mi.queue_free)
		prev = nxt


static func spawn_missile_salvo(root: Node3D, from_p: Vector3, to_p: Vector3, warhead_count: int = 3, speed: float = 1.0) -> void:
	_ensure_rng()
	# Dramatic curved fanning multi-warhead Bezier salvo with flame tails, billowing smoke puffs & glowing contrail ribbons (Refs 6, 7 & 8!)
	var count := clampi(warhead_count, 2, 4)
	var flat := Vector3(to_p.x - from_p.x, 0.0, to_p.z - from_p.z)
	if flat.length() < 0.05:
		flat = Vector3(0, 0, 1)
	flat = flat.normalized()
	var right := Vector3(-flat.z, 0.0, flat.x)
	var travel := 0.34 / maxf(0.5, speed)

	# Fan offsets: wide left, high center, wide right (classic mecha missile circus!)
	var fan_patterns := [
		Vector3(-1.35, 1.35, 0.0),
		Vector3(0.0, 2.05, 0.0),
		Vector3(1.35, 1.35, 0.0),
		Vector3(-0.65, 1.85, 0.0),
	]
	var missiles: Array[Dictionary] = []
	for k in range(count):
		var fan: Vector3 = fan_patterns[k % fan_patterns.size()]
		var ctrl := from_p.lerp(to_p, 0.44) + right * fan.x + Vector3(0.0, fan.y, 0.0)
		var dst := to_p + right * _rng.randf_range(-0.22, 0.22) + Vector3(0.0, _rng.randf_range(-0.14, 0.22), 0.0)

		var holder := Node3D.new()
		root.add_child(holder)
		holder.global_position = from_p + Vector3(0.0, float(k) * 0.08, 0.0)

		# Sleek metallic warhead shell rotated to point along -Z
		var body := MeshInstance3D.new()
		body.mesh = get_missile_body_mesh()
		var bm := StandardMaterial3D.new()
		bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bm.albedo_color = Color("#E2E8F0")
		body.material_override = bm
		body.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		holder.add_child(body)

		# Blazing fiery rocket exhaust plume streaming behind warhead (+Z)
		var flame := MeshInstance3D.new()
		flame.mesh = get_crossed_forward_mesh()
		var fm := _make_mat("muzzle_side", Color(1.0, 0.95, 0.85, 1.0), true, false, 5)
		flame.material_override = fm
		flame.rotation_degrees = Vector3(0.0, 180.0, 0.0)
		flame.position = Vector3(0.0, 0.0, 0.14)
		flame.scale = Vector3(0.32, 0.32, 0.82)
		holder.add_child(flame)

		missiles.append({
			"node": holder, "p0": holder.global_position, "p1": ctrl, "p2": dst,
			"prev": holder.global_position, "delay": float(k) * 0.032 / maxf(0.5, speed),
			"smoke_acc": 0.0, "done": false
		})
		# Launch backblast smoke & sparks
		spawn_smoke_puff(root, from_p, Color(0.88, 0.90, 0.94, 0.62), 0.52, speed)
		spawn_spark_shower(root, from_p, Color("#FDBA74"), 4, (ctrl - from_p).normalized() * 0.9, 0.55, speed)

	var total_t := travel + float(count - 1) * 0.032 / maxf(0.5, speed)
	var elapsed := 0.0
	var tree := root.get_tree()
	while elapsed < total_t and is_instance_valid(root):
		for md in missiles:
			if bool(md["done"]):
				continue
			var local_t := elapsed - float(md["delay"])
			if local_t < 0.0:
				continue
			var u := clampf(local_t / maxf(0.01, travel), 0.0, 1.0)
			var p0: Vector3 = md["p0"]
			var p1: Vector3 = md["p1"]
			var p2: Vector3 = md["p2"]
			# Quadratic Bezier position & forward tangent
			var omt := 1.0 - u
			var pos := omt * omt * p0 + 2.0 * omt * u * p1 + u * u * p2
			var prev: Vector3 = md["prev"]
			var raw_holder = md["node"]
			if is_instance_valid(raw_holder):
				var holder: Node3D = raw_holder
				holder.global_position = pos
				if pos.distance_squared_to(prev) > 0.0004:
					_safe_look_at(holder, pos + (pos - prev))
					# Glowing fiery contrail ribbon segment + thick billowing smoke puffs (Refs 6, 7 & 8!)
					_spawn_ribbon_segment(root, prev, pos, Color(1.0, 0.62, 0.24, 0.94), 0.24, 0.52 / maxf(0.5, speed))
					md["smoke_acc"] = float(md["smoke_acc"]) + pos.distance_to(prev)
					if float(md["smoke_acc"]) >= 0.20:
						md["smoke_acc"] = 0.0
						spawn_smoke_puff(root, prev, Color(0.88, 0.91, 0.95, 0.78), 0.56 + u * 0.22, speed)
				md["prev"] = pos
			if u >= 1.0:
				md["done"] = true
				if is_instance_valid(raw_holder):
					(raw_holder as Node3D).queue_free()
		await tree.process_frame
		elapsed += tree.root.get_process_delta_time()

	for md in missiles:
		var raw_holder = md["node"]
		if is_instance_valid(raw_holder):
			(raw_holder as Node3D).queue_free()


static func _spawn_ribbon_segment(root: Node3D, a: Vector3, b: Vector3, col: Color, width: float, dur: float) -> void:
	var dist := a.distance_to(b)
	if dist < 0.02:
		return
	var mi := MeshInstance3D.new()
	mi.mesh = get_crossed_forward_mesh()
	var m := _make_mat("spark", col, true, false, 3)
	mi.material_override = m
	root.add_child(mi)
	mi.global_position = a
	_safe_look_at(mi, b)
	mi.scale = Vector3(width, width, dist * 1.15)
	var tw := root.create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, dur)
	tw.parallel().tween_property(mi, "scale", Vector3(width * 0.25, width * 0.25, dist * 1.15), dur)
	tw.finished.connect(mi.queue_free)


static func spawn_keris_slash(root: Node3D, target_pos: Vector3, from_pos: Vector3, speed: float = 1.0) -> void:
	_ensure_rng()
	var dur := 0.26 / maxf(0.5, speed)
	var holder := Node3D.new()
	root.add_child(holder)
	holder.global_position = target_pos
	_safe_look_at(holder, from_pos)

	# Twin overlapping sweeping curved Vibro-Keris crescent plasma ribbons (Cyan primary + Golden Royal rim!)
	for layer in range(2):
		var mi := MeshInstance3D.new()
		mi.mesh = get_quad_mesh()
		var col := Color(0.38, 1.0, 0.94, 1.0) if layer == 0 else Color(1.0, 0.88, 0.42, 0.92)
		var m := _make_mat("slash", col, true, false, 5 - layer)
		mi.material_override = m
		mi.position = Vector3(0.0, 0.10, -0.18 + float(layer) * 0.05)
		mi.rotation_degrees = Vector3(14.0, 0.0, -24.0 + float(layer) * 10.0)
		var w := 2.05 if layer == 0 else 1.78
		var h := 1.05 if layer == 0 else 0.88
		mi.scale = Vector3(w * 0.55, h * 0.55, 1.0)
		holder.add_child(mi)
		var tw := root.create_tween()
		tw.tween_property(mi, "scale", Vector3(w * 1.25, h * 1.25, 1.0), dur).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(mi, "rotation_degrees:z", -95.0 + float(layer) * 14.0, dur).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(m, "albedo_color:a", 0.0, dur)
		if layer == 0:
			tw.finished.connect(holder.queue_free)

	# Incandescent cutting spark spray across impact plane!
	spawn_spark_shower(root, target_pos, Color("#6FFFE9"), 10, Vector3(0, 0.4, 0), 1.35, speed)
	spawn_spark_shower(root, target_pos, Color("#FDE047"), 6, Vector3(0, 0.6, 0), 1.15, speed)


static func spawn_impact_explosion(root: Node3D, pos: Vector3, scale_mult: float = 1.0, tint: Color = Color("#FB923C"), speed: float = 1.0, is_electric: bool = false) -> void:
	_ensure_rng()
	var dur := (0.42 + scale_mult * 0.10) / maxf(0.5, speed)
	var is_violet := (tint.b > tint.r * 0.72 and tint.g < 0.65)

	# 1. Blinding white-gold initial flash starburst (Refs 3, 5 & 7!)
	var flash := MeshInstance3D.new()
	flash.mesh = get_quad_mesh()
	var flash_col := Color(0.92, 0.65, 1.0, 1.0) if is_violet else (Color(0.75, 0.96, 1.0, 1.0) if is_electric else Color(1.0, 0.98, 0.90, 1.0))
	var fm := _make_mat("muzzle_front", flash_col, true, true, 6)
	flash.material_override = fm
	root.add_child(flash)
	flash.global_position = pos
	flash.scale = Vector3(0.45, 0.45, 0.45) * scale_mult
	var ftw := root.create_tween()
	ftw.tween_property(flash, "scale", Vector3(2.3, 2.3, 2.3) * scale_mult, dur * 0.38).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	ftw.parallel().tween_property(fm, "albedo_color:a", 0.0, dur * 0.42)
	ftw.finished.connect(flash.queue_free)

	# 2. Billowing incandescent fireball puffs rising vertically like artillery plumes (Ref Image 5!)
	var fire_count := 5 if scale_mult >= 1.15 else 3
	for i in range(fire_count):
		var fb := MeshInstance3D.new()
		fb.mesh = get_quad_mesh()
		var f_col := Color(0.95, 0.48, 1.0, 0.96) if is_violet else Color(1.0, 0.96, 0.92, 0.96)
		var fbm := _make_mat("fireball", f_col, true, true, 4)
		fb.material_override = fbm
		root.add_child(fb)
		var off := Vector3(_rng.randf_range(-0.28, 0.28), _rng.randf_range(0.0, 0.42), _rng.randf_range(-0.28, 0.28)) * scale_mult
		fb.global_position = pos + off
		var s0 := (0.48 + float(i) * 0.09) * scale_mult
		fb.scale = Vector3(s0, s0, s0)
		var rise := Vector3(_rng.randf_range(-0.18, 0.18), (0.45 + float(i) * 0.24) * scale_mult, _rng.randf_range(-0.18, 0.18))
		var tw := root.create_tween()
		tw.tween_property(fb, "global_position", pos + off + rise, dur * (0.75 + float(i) * 0.08)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(fb, "scale", Vector3(s0 * 2.35, s0 * 2.55, s0 * 2.35), dur * (0.75 + float(i) * 0.08))
		tw.parallel().tween_property(fbm, "albedo_color:a", 0.0, dur * (0.78 + float(i) * 0.08))
		tw.finished.connect(fb.queue_free)

	# 3. Tall rising dark charcoal soot smoke column (exact Ref Image 5 silhouette!)
	var smoke_count := 4 if scale_mult >= 1.1 else 2
	for s_i in range(smoke_count):
		var sm := MeshInstance3D.new()
		sm.mesh = get_quad_mesh()
		var s_col := Color(0.22, 0.16, 0.30, 0.68) if is_violet else Color(0.14, 0.14, 0.16, 0.72)
		var sm_mat := _make_mat("smoke", s_col, false, true, 2)
		sm.material_override = sm_mat
		root.add_child(sm)
		var soff := Vector3(_rng.randf_range(-0.32, 0.32), 0.12 + float(s_i) * 0.16, _rng.randf_range(-0.32, 0.32)) * scale_mult
		sm.global_position = pos + soff
		var ss0 := (0.62 + float(s_i) * 0.12) * scale_mult
		sm.scale = Vector3(ss0, ss0, ss0)
		var sdur := (0.68 + float(s_i) * 0.12) / maxf(0.5, speed)
		var stw := root.create_tween()
		stw.tween_property(sm, "global_position", pos + soff + Vector3(_rng.randf_range(-0.24, 0.24), (0.95 + float(s_i) * 0.32) * scale_mult, _rng.randf_range(-0.24, 0.24)), sdur)
		stw.parallel().tween_property(sm, "scale", Vector3(ss0 * 2.25, ss0 * 2.45, ss0 * 2.25), sdur)
		stw.parallel().tween_property(sm_mat, "albedo_color:a", 0.0, sdur)
		stw.finished.connect(sm.queue_free)

	# 4. Expanding textured shockwave ring
	var ring_col := Color("#C084FC") if is_violet else (Color("#38BDF8") if is_electric else Color("#FDBA74"))
	spawn_shockwave_ring(root, pos, ring_col, 1.35 * scale_mult, true, speed)

	# 5. Blazing radial incandescent spark streaks (plus cyan lightning sparks if electric - Ref Image 3!)
	var spark_col := Color("#E9D5FF") if is_violet else Color("#FDE047")
	spawn_spark_shower(root, pos, spark_col, int(round(10.0 * clampf(scale_mult, 0.7, 1.8))), Vector3(0, 0.85, 0), 1.45 * scale_mult, speed)
	if is_electric:
		spawn_spark_shower(root, pos, Color("#38BDF8"), 8, Vector3(0, 0.55, 0), 1.55 * scale_mult, speed)


static func spawn_smoke_puff(root: Node3D, pos: Vector3, col: Color, scale_mult: float = 1.0, speed: float = 1.0) -> void:
	_ensure_rng()
	var sm := MeshInstance3D.new()
	sm.mesh = get_quad_mesh()
	var sm_mat := _make_mat("smoke", col, false, true, 2)
	sm.material_override = sm_mat
	root.add_child(sm)
	sm.global_position = pos
	var s0 := 0.48 * scale_mult
	sm.scale = Vector3(s0, s0, s0)
	var dur := 0.58 / maxf(0.5, speed)
	var tw := root.create_tween()
	tw.tween_property(sm, "global_position", pos + Vector3(_rng.randf_range(-0.18, 0.18), 0.65 * scale_mult, _rng.randf_range(-0.18, 0.18)), dur)
	tw.parallel().tween_property(sm, "scale", Vector3(s0 * 2.3, s0 * 2.3, s0 * 2.3), dur)
	tw.parallel().tween_property(sm_mat, "albedo_color:a", 0.0, dur)
	tw.finished.connect(sm.queue_free)


static func spawn_shockwave_ring(root: Node3D, pos: Vector3, col: Color, scale_mult: float = 1.0, horizontal: bool = true, speed: float = 1.0) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = get_plane_mesh() if horizontal else get_quad_mesh()
	var m := _make_mat("ring", Color(col.r, col.g, col.b, 0.92), true, not horizontal, 4)
	mi.material_override = m
	root.add_child(mi)
	mi.global_position = pos
	mi.scale = Vector3(0.35, 0.35, 0.35) * scale_mult
	var dur := 0.30 / maxf(0.5, speed)
	var tw := root.create_tween()
	tw.tween_property(mi, "scale", Vector3(2.15, 2.15, 2.15) * scale_mult, dur).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(m, "albedo_color:a", 0.0, dur)
	tw.finished.connect(mi.queue_free)


static func spawn_spark_shower(root: Node3D, pos: Vector3, col: Color, count: int = 10, bias_vel: Vector3 = Vector3.ZERO, spread: float = 1.2, speed: float = 1.0) -> void:
	_ensure_rng()
	for i in range(count):
		var vel := bias_vel + Vector3(_rng.randf_range(-spread, spread), _rng.randf_range(-spread * 0.35, spread * 1.15), _rng.randf_range(-spread, spread))
		if vel.length() < 0.15:
			vel = Vector3(0.4, 0.6, 0.3)
		var end_p := pos + vel
		var mi := MeshInstance3D.new()
		mi.mesh = get_crossed_center_mesh()
		var sc := col if i % 3 != 0 else Color("#FFFFFF")
		var m := _make_mat("spark", sc, true, false, 5)
		mi.material_override = m
		root.add_child(mi)
		mi.global_position = pos
		_safe_look_at(mi, end_p)
		var len_s := _rng.randf_range(0.28, 0.62)
		var w_s := _rng.randf_range(0.06, 0.11)
		mi.scale = Vector3(w_s, w_s, len_s)
		var dur := _rng.randf_range(0.20, 0.38) / maxf(0.5, speed)
		var tw := root.create_tween()
		tw.tween_property(mi, "global_position", end_p, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(mi, "scale", Vector3(w_s * 0.4, w_s * 0.4, len_s * 0.35), dur)
		tw.parallel().tween_property(m, "albedo_color:a", 0.0, dur)
		tw.finished.connect(mi.queue_free)


static func spawn_spark_mote(root: Node3D, pos: Vector3, col: Color, sz: float = 0.20, dur: float = 0.18) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = get_quad_mesh()
	var m := _make_mat("muzzle_front", col, true, true, 4)
	mi.material_override = m
	root.add_child(mi)
	mi.global_position = pos
	mi.scale = Vector3(sz, sz, sz)
	var tw := root.create_tween()
	tw.tween_property(mi, "scale", Vector3(sz * 0.25, sz * 0.25, sz * 0.25), dur)
	tw.parallel().tween_property(m, "albedo_color:a", 0.0, dur)
	tw.finished.connect(mi.queue_free)


static func spawn_thruster_wake(root: Node3D, pos: Vector3, back_dir: Vector3, is_plasma: bool = true, speed: float = 1.0) -> void:
	_ensure_rng()
	var dir := back_dir.normalized() if back_dir.length_squared() > 0.001 else Vector3(0, 0, -1)
	var spark_col := Color("#38BDF8") if is_plasma else Color("#FDBA74")
	var smoke_col := Color(0.58, 0.86, 1.0, 0.34) if is_plasma else Color(0.84, 0.80, 0.76, 0.42)
	spawn_spark_shower(root, pos, spark_col, 3, dir * 1.15 + Vector3(0, -0.18, 0), 0.36, speed)
	spawn_smoke_puff(root, pos + dir * 0.24, smoke_col, 0.42, speed)


static func spawn_armor_ricochet(root: Node3D, hit_pos: Vector3, incoming_dir: Vector3, heavy_deflect: bool = false, speed: float = 1.0) -> void:
	_ensure_rng()
	# Directional white-hot metallic spark fan + bouncing deflected tracer bullet + crisp dust wisp!
	var in_d := incoming_dir.normalized() if incoming_dir.length_squared() > 0.001 else Vector3(0, 0, 1)
	var side := Vector3(-in_d.z, 0.0, in_d.x)
	if side.length_squared() < 0.01:
		side = Vector3.RIGHT
	side = side.normalized()
	var s_sign := -1.0 if _rng.randf() < 0.5 else 1.0
	var plate_nrm := (-in_d * 0.85 + side * (s_sign * _rng.randf_range(0.35, 0.78)) + Vector3(0.0, _rng.randf_range(0.18, 0.52), 0.0)).normalized()
	var bounce_dir := in_d.bounce(plate_nrm).normalized()
	if bounce_dir.dot(-in_d) < -0.15:
		bounce_dir = (-in_d * 0.5 + side * s_sign * 0.75 + Vector3(0.0, 0.42, 0.0)).normalized()
	var spd := maxf(0.4, speed)

	# 1. Blinding white-hot pinpoint contact flash right on the armor plate
	var flash := MeshInstance3D.new()
	flash.mesh = get_quad_mesh()
	var fm := _make_mat("muzzle_front", Color(1.0, 0.96, 0.82, 1.0), true, true, 6)
	flash.material_override = fm
	root.add_child(flash)
	flash.global_position = hit_pos
	var fs0 := 0.42 if heavy_deflect else 0.30
	flash.scale = Vector3(fs0, fs0, fs0)
	var ftw := root.create_tween()
	ftw.tween_property(flash, "scale", Vector3(fs0 * 3.1, fs0 * 3.1, fs0 * 3.1), 0.16 / spd).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	ftw.parallel().tween_property(fm, "albedo_color:a", 0.0, 0.19 / spd)
	ftw.finished.connect(flash.queue_free)

	# 2. Razor-thin directional metallic needle spark cone (tight inner hot cluster + long outward needles!)
	var spark_cnt := 24 if heavy_deflect else 16
	for i in range(spark_cnt):
		var is_inner := (i < 8)
		var cone_dir := (bounce_dir * _rng.randf_range(0.70, 1.25)
			+ side * _rng.randf_range(-0.62, 0.62)
			+ Vector3(0.0, _rng.randf_range(-0.24, 0.65), 0.0)
			- in_d * _rng.randf_range(0.10, 0.55)).normalized()
		var dist := (_rng.randf_range(0.45, 1.15) if is_inner else _rng.randf_range(1.25, 2.85)) * (1.18 if heavy_deflect else 0.95)
		var mid_p := hit_pos + cone_dir * (dist * 0.52) + Vector3(0.0, 0.08, 0.0)
		var end_p := hit_pos + cone_dir * dist + Vector3(0.0, -0.38, 0.0)

		var mi := MeshInstance3D.new()
		mi.mesh = get_crossed_center_mesh()
		var tint := Color(1.0, 0.99, 0.92, 1.0) if (is_inner or i % 3 == 0) else (Color(1.0, 0.88, 0.54, 0.98) if i % 3 == 1 else Color(1.0, 0.64, 0.28, 0.96))
		var sm := _make_mat("ricochet", tint, true, false, 5)
		mi.material_override = sm
		root.add_child(mi)
		mi.global_position = hit_pos
		_safe_look_at(mi, mid_p)
		var w := _rng.randf_range(0.048, 0.086) if is_inner else _rng.randf_range(0.040, 0.072)
		var ln := (_rng.randf_range(0.32, 0.64) if is_inner else _rng.randf_range(0.50, 1.05)) * (1.18 if heavy_deflect else 1.0)
		mi.scale = Vector3(w, w, ln)
		var dur := _rng.randf_range(0.20, 0.38) / spd
		var tw := root.create_tween()
		tw.tween_property(mi, "global_position", mid_p, dur * 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(mi, "scale", Vector3(w * 0.85, w * 0.85, ln * 0.88), dur * 0.45)
		tw.tween_property(mi, "global_position", end_p, dur * 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(mi, "scale", Vector3(w * 0.30, w * 0.30, ln * 0.35), dur * 0.55)
		tw.parallel().tween_property(sm, "albedo_color:a", 0.0, dur * 0.55)
		tw.finished.connect(mi.queue_free)

	# 3. High-velocity deflected ricochet tracer round(s) whining away at sharp oblique angle!
	var tracer_cnt := 2 if heavy_deflect else 1
	for k in range(tracer_cnt):
		var t_dir := (bounce_dir + side * (s_sign * float(k) * 0.35) + Vector3(0.0, _rng.randf_range(0.18, 0.55), 0.0)).normalized()
		var t_dst := hit_pos + t_dir * _rng.randf_range(3.6, 5.4)
		var holder := Node3D.new()
		root.add_child(holder)
		holder.global_position = hit_pos
		_safe_look_at(holder, t_dst)
		var bolt := MeshInstance3D.new()
		bolt.mesh = get_crossed_center_mesh()
		var bm := _make_mat("ricochet", Color(1.0, 0.96, 0.78, 1.0), true, false, 6)
		bolt.material_override = bm
		bolt.scale = Vector3(0.12, 0.12, 1.18)
		holder.add_child(bolt)
		var tdur := 0.18 / spd
		var ttw := root.create_tween()
		ttw.tween_property(holder, "global_position", t_dst, tdur)
		ttw.parallel().tween_property(bm, "albedo_color:a", 0.0, tdur)
		ttw.finished.connect(holder.queue_free)
		spawn_spark_mote(root, hit_pos.lerp(t_dst, 0.28), Color("#FDE047"), 0.18, 0.14 / spd)

	# 4. Crisp small off-white metallic dust / gunpowder wisp curling up from armor plate!
	var dust_cnt := 2 if heavy_deflect else 1
	for d_i in range(dust_cnt):
		var d_off := Vector3(_rng.randf_range(-0.10, 0.10), float(d_i) * 0.12, _rng.randf_range(-0.10, 0.10))
		spawn_smoke_puff(root, hit_pos + d_off, Color(0.84, 0.86, 0.90, 0.56), 0.38 if heavy_deflect else 0.28, spd)


static func spawn_severed_limb(root: Node3D, origin: Vector3, col_primary: Color, col_dark: Color, speed: float = 1.0) -> void:
	_ensure_rng()
	# Sheared low-poly 3D shoulder pauldron + forearm chunk tumbling outward on a parabolic arc with trailing smoke & sparks!
	var spd := maxf(0.4, speed)
	var chunk := Node3D.new()
	root.add_child(chunk)
	chunk.global_position = origin

	var m_pri := StandardMaterial3D.new()
	m_pri.albedo_color = col_primary
	m_pri.roughness = 0.65
	m_pri.metallic = 0.32
	var m_dk := StandardMaterial3D.new()
	m_dk.albedo_color = col_dark
	m_dk.roughness = 0.78
	m_dk.metallic = 0.45

	var pauldron := MeshInstance3D.new()
	pauldron.mesh = MechMeshLib.chamfer_box(Vector3(0.26, 0.22, 0.28), 0.03)
	pauldron.material_override = m_pri
	chunk.add_child(pauldron)

	var forearm := MeshInstance3D.new()
	forearm.mesh = MechMeshLib.chamfer_box(Vector3(0.15, 0.16, 0.42), 0.025)
	forearm.material_override = m_dk
	forearm.position = Vector3(0.0, -0.22, 0.18)
	forearm.rotation_degrees = Vector3(24.0, 0.0, 0.0)
	chunk.add_child(forearm)

	var out_dir := Vector3(_rng.randf_range(-1.4, 1.4), 0.0, _rng.randf_range(-1.4, 1.4))
	if out_dir.length() < 0.45:
		out_dir = Vector3(1.1, 0.0, 0.7)
	out_dir = out_dir.normalized() * _rng.randf_range(1.5, 2.3)
	var peak := origin + out_dir * 0.50 + Vector3(0.0, 1.05, 0.0)
	var land := Vector3(origin.x + out_dir.x, maxf(0.14, origin.y - 0.75), origin.z + out_dir.z)
	var dur := 0.68 / spd

	spawn_spark_shower(root, origin, Color("#FDE047"), 12, Vector3(0.0, 0.6, 0.0), 1.35, spd)
	spawn_smoke_puff(root, origin, Color(0.18, 0.18, 0.22, 0.72), 0.78, spd)
	spawn_smoke_puff(root, peak, Color(0.20, 0.20, 0.24, 0.56), 0.62, spd)

	var tw := root.create_tween()
	tw.tween_property(chunk, "global_position", peak, dur * 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(chunk, "rotation_degrees", Vector3(_rng.randf_range(260, 480), _rng.randf_range(180, 360), _rng.randf_range(-320, 320)), dur)
	tw.tween_property(chunk, "global_position", land, dur * 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(chunk, "scale", Vector3(0.05, 0.05, 0.05), 0.22 / spd)
	tw.finished.connect(chunk.queue_free)


static func spawn_damage_smoke_spark(root: Node3D, pos: Vector3, with_spark: bool = false) -> void:
	_ensure_rng()
	var off := Vector3(_rng.randf_range(-0.22, 0.22), _rng.randf_range(0.0, 0.24), _rng.randf_range(-0.22, 0.22))
	spawn_smoke_puff(root, pos + off, Color(0.16, 0.17, 0.21, 0.54), _rng.randf_range(0.38, 0.58), 0.85)
	if with_spark:
		var scol := Color("#38BDF8") if _rng.randf() < 0.45 else Color("#FDE047")
		spawn_spark_shower(root, pos + off, scol, 4, Vector3(0.0, 0.45, 0.0), 0.62, 1.15)
