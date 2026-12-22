class_name MechMeshLib
extends RefCounted
## Cached Procedural Low-Poly Beveled / Tapered Armor Geometry Library for v7.0 MechRig3D.
## Generates crisp flat-shaded faceted ArrayMeshes with clean UVs once and shares them across all rigs!

static var _cache: Dictionary = {}


static func _make_mesh_from_tris(verts: PackedVector3Array, uvs: PackedVector2Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0, verts.size(), 3):
		var a := verts[i]
		var b := verts[i + 1]
		var c := verts[i + 2]
		var n := (c - a).cross(b - a).normalized()
		if n.length_squared() < 0.0001:
			n = Vector3.UP
		st.set_normal(n); st.set_uv(uvs[i]); st.add_vertex(a)
		st.set_normal(n); st.set_uv(uvs[i + 1]); st.add_vertex(b)
		st.set_normal(n); st.set_uv(uvs[i + 2]); st.add_vertex(c)
	return st.commit()


static func _push_quad(verts: PackedVector3Array, uvs: PackedVector2Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	verts.append(a); verts.append(b); verts.append(c)
	verts.append(a); verts.append(c); verts.append(d)
	uvs.append(Vector2(0, 0)); uvs.append(Vector2(1, 0)); uvs.append(Vector2(1, 1))
	uvs.append(Vector2(0, 0)); uvs.append(Vector2(1, 1)); uvs.append(Vector2(0, 1))


static func taper_box(top_sz: Vector2, bot_sz: Vector2, h: float, shear_z: float = 0.0, shear_x: float = 0.0) -> ArrayMesh:
	# Sloped trapezoidal low-poly armor block (chests, pauldrons, shin greaves, helmets, blades!)
	var key := "tb_%.3f_%.3f_%.3f_%.3f_%.3f_%.3f_%.3f" % [top_sz.x, top_sz.y, bot_sz.x, bot_sz.y, h, shear_z, shear_x]
	if _cache.has(key):
		return _cache[key]
	var hy := h * 0.5
	var tx := top_sz.x * 0.5
	var tz := top_sz.y * 0.5
	var bx := bot_sz.x * 0.5
	var bz := bot_sz.y * 0.5
	# Top 4 corners (y = +hy) shifted by shear
	var t0 := Vector3(-tx + shear_x, hy, -tz + shear_z)
	var t1 := Vector3(tx + shear_x, hy, -tz + shear_z)
	var t2 := Vector3(tx + shear_x, hy, tz + shear_z)
	var t3 := Vector3(-tx + shear_x, hy, tz + shear_z)
	# Bottom 4 corners (y = -hy)
	var b0 := Vector3(-bx, -hy, -bz)
	var b1 := Vector3(bx, -hy, -bz)
	var b2 := Vector3(bx, -hy, bz)
	var b3 := Vector3(-bx, -hy, bz)

	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	# Top & Bottom
	_push_quad(verts, uvs, t0, t1, t2, t3)
	_push_quad(verts, uvs, b3, b2, b1, b0)
	# Front (+Z), Back (-Z), Right (+X), Left (-X)
	_push_quad(verts, uvs, t3, t2, b2, b3)
	_push_quad(verts, uvs, t1, t0, b0, b1)
	_push_quad(verts, uvs, t2, t1, b1, b2)
	_push_quad(verts, uvs, t0, t3, b3, b0)

	var m := _make_mesh_from_tris(verts, uvs)
	_cache[key] = m
	return m


static func chamfer_box(sz: Vector3, bevel: float = 0.04) -> ArrayMesh:
	# Faceted beveled armor chest/pauldron/cannon block with crisp light-catching 45-deg edge chamfers!
	var b := minf(bevel, minf(sz.x, minf(sz.y, sz.z)) * 0.28)
	var key := "cb_%.3f_%.3f_%.3f_%.3f" % [sz.x, sz.y, sz.z, b]
	if _cache.has(key):
		return _cache[key]
	var hx := sz.x * 0.5
	var hy := sz.y * 0.5
	var hz := sz.z * 0.5
	var ix := hx - b
	var iy := hy - b
	var iz := hz - b

	# 4 horizontal rings: top cap (+hy), upper shoulder (+iy), lower shoulder (-iy), bottom cap (-hy)
	var ring := func(rx: float, ry: float, rz: float) -> Array[Vector3]:
		return [
			Vector3(-rx, ry, -rz),
			Vector3(rx, ry, -rz),
			Vector3(rx, ry, rz),
			Vector3(-rx, ry, rz),
		]
	var r_top: Array[Vector3] = ring.call(ix, hy, iz)
	var r_hi: Array[Vector3] = ring.call(hx, iy, hz)
	var r_lo: Array[Vector3] = ring.call(hx, -iy, hz)
	var r_bot: Array[Vector3] = ring.call(ix, -hy, iz)

	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	# Top & bottom caps
	_push_quad(verts, uvs, r_top[0], r_top[1], r_top[2], r_top[3])
	_push_quad(verts, uvs, r_bot[3], r_bot[2], r_bot[1], r_bot[0])
	# Connect 3 vertical bands (top bevel, main vertical side, bottom bevel)
	for i in range(4):
		var j := (i + 1) % 4
		_push_quad(verts, uvs, r_top[j], r_top[i], r_hi[i], r_hi[j])
		_push_quad(verts, uvs, r_hi[j], r_hi[i], r_lo[i], r_lo[j])
		_push_quad(verts, uvs, r_lo[j], r_lo[i], r_bot[i], r_bot[j])

	var m := _make_mesh_from_tris(verts, uvs)
	_cache[key] = m
	return m


static func blade_mesh(length: float, width: float, thick: float) -> ArrayMesh:
	# Heavy industrial tactical cleaver / Vibro-Keris beveled sword blade with angled tip!
	var key := "bl_%.3f_%.3f_%.3f" % [length, width, thick]
	if _cache.has(key):
		return _cache[key]
	var ht := thick * 0.5
	var hw := width * 0.5
	var tip_z := length
	var back_z := length * 0.78
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	# Spine vertices (top +Y = +hw), mid ridge, razor edge (bottom -Y = -hw)
	var s0 := Vector3(-ht, hw, 0.0)
	var s1 := Vector3(ht, hw, 0.0)
	var s2 := Vector3(ht, hw * 0.85, back_z)
	var s3 := Vector3(-ht, hw * 0.85, back_z)
	var e0 := Vector3(0.0, -hw, 0.0)
	var e1 := Vector3(0.0, -hw * 0.82, tip_z)
	var t_pt := Vector3(0.0, hw * 0.15, tip_z)
	# Flat spine top
	_push_quad(verts, uvs, s0, s1, s2, s3)
	# Left beveled face & right beveled face down to razor edge
	_push_quad(verts, uvs, s3, s0, e0, e1)
	_push_quad(verts, uvs, s1, s2, e1, e0)
	# Angled tip bevel triangles
	verts.append_array([s3, e1, t_pt, s2, t_pt, e1, s2, s3, t_pt])
	for _k in range(3):
		uvs.append_array([Vector2(0, 0), Vector2(1, 0), Vector2(0.5, 1)])
	# Back hilt cap
	verts.append_array([s0, e0, s1])
	uvs.append_array([Vector2(0, 0), Vector2(0.5, 1), Vector2(1, 0)])
	var m := _make_mesh_from_tris(verts, uvs)
	_cache[key] = m
	return m


static func hex_cyl(top_r: float, bot_r: float, h: float, segs: int = 8) -> CylinderMesh:
	var key := "hc_%.3f_%.3f_%.3f_%d" % [top_r, bot_r, h, segs]
	if _cache.has(key):
		return _cache[key]
	var c := CylinderMesh.new()
	c.top_radius = top_r
	c.bottom_radius = bot_r
	c.height = h
	c.radial_segments = segs
	c.rings = 1
	_cache[key] = c
	return c
