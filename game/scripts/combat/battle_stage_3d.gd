class_name BattleStage3D
extends CanvasLayer
## Gritty 1999 PS1 Low-Poly 3D Isometric Tactical Battlefield + Dynamic Over-the-Shoulder 3D Cutaway.
## Runs at native 640x480 with nearest-filtered 64x64 textures & Mali-G31 60 FPS budget.

const TILE_SIZE: float = 1.6
const ELEV_STEP: float = 0.55

var _svc: SubViewportContainer
var _vp: SubViewport
var _world: Node3D
var _env_node: WorldEnvironment
var _sun: DirectionalLight3D
var _fx_light: OmniLight3D
var _cam: Camera3D

var _map_root: Node3D
var _overlay_3d_root: Node3D
var _units_root: Node3D
var _vfx_3d_root: Node3D

var _screen_overlay: Control
var _cutaway_layer: CanvasLayer
var _cutaway_bars: Control
var _cutaway_popups: Control
var _cut_left_portrait: TextureRect
var _cut_right_portrait: TextureRect
var _cut_left_lbl: Label
var _cut_right_lbl: Label
var _cut_banner_bg: ColorRect
var _cut_banner_portrait: TextureRect
var _cut_banner_lbl: Label
var _cut_prompt: PromptBar

var _grid: TacticalGrid = null
var _units_ref: Array[MechUnit] = []
var _rigs: Dictionary = {}              # unit_id -> MechRig3D
var _tile_overlays: Dictionary = {}     # Vector2i -> MeshInstance3D
var _cursor_mesh: MeshInstance3D = null
var _cursor_inner: MeshInstance3D = null
var _pipeline_meshes: Dictionary = {}   # Vector2i -> Node3D
var _pillar_entries: Array[Dictionary] = []  # [{tile: Vector2i, world: Vector3, mat: StandardMaterial3D}]
var _tile_hl_tex: ImageTexture = null
var _water_mats: Array[StandardMaterial3D] = []
var _tex_cache: Dictionary = {}
var _mat_cache: Dictionary = {}

# Tactical Isometric Camera Orbit State (4 discrete 90-deg quadrants via L2 / R2!)
var cam_quadrant: int = 0               # 0=45deg, 1=135deg, 2=225deg, 3=315deg
var _cam_yaw: float = deg_to_rad(45.0)
var _cam_target_yaw: float = deg_to_rad(45.0)
var _cam_focus: Vector3 = Vector3(8.8, 0.5, 8.8)
var _cam_target_focus: Vector3 = Vector3(8.8, 0.5, 8.8)
var _in_cutaway: bool = false
var _cut_skip: bool = false
var _time: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

# Cutaway Live Trailing Red Damage State
var _cut_left_u: MechUnit = null
var _cut_right_u: MechUnit = null
var _left_disp_hp: Dictionary = {}
var _left_trail_hp: Dictionary = {}
var _right_disp_hp: Dictionary = {}
var _right_trail_hp: Dictionary = {}
var _trail_hold: float = 0.0
var _stacked_popups: Array[Dictionary] = []   # {pos: Vector2, text: String, col: Color, age: float, ttl: float, size: int}
var _map_popups_3d: Array[Dictionary] = []    # {world: Vector3, text: String, col: Color, age: float, ttl: float}
var _cam_shake_amp: float = 0.0
var _cut_cam_base_pos: Vector3 = Vector3.ZERO
var _cut_cam_look_at: Vector3 = Vector3.ZERO


func _ready() -> void:
	layer = 1
	_rng.randomize()
	_build_viewport()
	_build_cutaway_hud()


func _build_viewport() -> void:
	_svc = SubViewportContainer.new()
	_svc.position = Vector2.ZERO
	_svc.size = Vector2(640, 480)
	_svc.stretch = true
	_svc.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_svc)

	_vp = SubViewport.new()
	_vp.size = Vector2i(640, 480)
	_vp.own_world_3d = true
	_vp.msaa_3d = Viewport.MSAA_DISABLED
	_vp.transparent_bg = false
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_svc.add_child(_vp)

	_world = Node3D.new()
	_vp.add_child(_world)

	_env_node = WorldEnvironment.new()
	_env_node.environment = Environment.new()
	_world.add_child(_env_node)

	_sun = DirectionalLight3D.new()
	_sun.rotation_degrees = Vector3(-48.0, 32.0, 0.0)
	_sun.light_energy = 1.25
	_sun.shadow_enabled = false
	_world.add_child(_sun)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-25.0, -142.0, 0.0)
	fill.light_color = Color("#7DD3FC")
	fill.light_energy = 0.45
	fill.shadow_enabled = false
	_world.add_child(fill)

	# Pooled dynamic combat impact light (flashes warm gold/cyan/violet on shots & explosions at near-zero Mali-G31 cost!)
	_fx_light = OmniLight3D.new()
	_fx_light.omni_range = 7.0
	_fx_light.light_energy = 0.0
	_fx_light.shadow_enabled = false
	_world.add_child(_fx_light)

	_cam = Camera3D.new()
	_cam.fov = 34.0
	_cam.near = 0.2
	_cam.far = 110.0
	_world.add_child(_cam)

	_map_root = Node3D.new()
	_world.add_child(_map_root)
	_overlay_3d_root = Node3D.new()
	_world.add_child(_overlay_3d_root)
	_units_root = Node3D.new()
	_world.add_child(_units_root)
	_vfx_3d_root = Node3D.new()
	_world.add_child(_vfx_3d_root)

	# 2D screen-space overlay projected from 3D camera (unit HP bars + FM3 floating AP ribbon)
	_screen_overlay = Control.new()
	_screen_overlay.size = Vector2(640, 480)
	_screen_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_overlay.draw.connect(_draw_screen_overlay)
	add_child(_screen_overlay)


func _build_cutaway_hud() -> void:
	_cutaway_layer = CanvasLayer.new()
	_cutaway_layer.layer = 20
	_cutaway_layer.visible = false
	add_child(_cutaway_layer)

	var root := Control.new()
	root.size = Vector2(640, 480)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cutaway_layer.add_child(root)

	# Stacked floating FM3 white black-outlined multi-hit damage numbers layer
	_cutaway_popups = Control.new()
	_cutaway_popups.size = Vector2(640, 480)
	_cutaway_popups.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cutaway_popups.draw.connect(_draw_cutaway_popups)
	root.add_child(_cutaway_popups)

	# Authentic FM3 Bottom Mirrored Dual Combat HUD (Images 2, 5, 6!)
	var bot_scrim := ColorRect.new()
	bot_scrim.color = Color(0.02, 0.03, 0.06, 0.94)
	bot_scrim.position = Vector2(0, 368)
	bot_scrim.size = Vector2(640, 88)
	root.add_child(bot_scrim)

	var top_trim := ColorRect.new()
	top_trim.color = Color(0.76, 0.84, 0.92, 0.65)
	top_trim.position = Vector2(0, 368)
	top_trim.size = Vector2(640, 1)
	root.add_child(top_trim)

	_cut_left_portrait = TextureRect.new()
	_cut_left_portrait.position = Vector2(6, 376)
	_cut_left_portrait.size = Vector2(62, 72)
	_cut_left_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	root.add_child(_cut_left_portrait)

	_cut_right_portrait = TextureRect.new()
	_cut_right_portrait.position = Vector2(572, 376)
	_cut_right_portrait.size = Vector2(62, 72)
	_cut_right_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	root.add_child(_cut_right_portrait)

	_cutaway_bars = Control.new()
	_cutaway_bars.position = Vector2(0, 368)
	_cutaway_bars.size = Vector2(640, 88)
	_cutaway_bars.draw.connect(_draw_cutaway_bars)
	root.add_child(_cutaway_bars)

	_cut_left_lbl = _make_lbl(Vector2(74, 370), Vector2(226, 14), Color("#A5F3FC"), 9)
	root.add_child(_cut_left_lbl)

	_cut_right_lbl = _make_lbl(Vector2(340, 370), Vector2(226, 14), Color("#FEF08A"), 9)
	_cut_right_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	root.add_child(_cut_right_lbl)

	# Top FM3 brushed-silver Skill Chain / Counter Cut-In Banner
	_cut_banner_bg = UiTheme.make_fm3_silver_bar(Vector2(10, 12), Vector2(620, 34), 0.90)
	_cut_banner_bg.visible = false
	root.add_child(_cut_banner_bg)

	_cut_banner_portrait = TextureRect.new()
	_cut_banner_portrait.position = Vector2(8, 2)
	_cut_banner_portrait.size = Vector2(30, 30)
	_cut_banner_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cut_banner_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_cut_banner_bg.add_child(_cut_banner_portrait)

	_cut_banner_lbl = _make_lbl(Vector2(46, 7), Vector2(564, 22), Color("#FFF0B3"), 12)
	_cut_banner_bg.add_child(_cut_banner_lbl)

	_cut_prompt = PromptBar.new()
	_cut_prompt.position = Vector2(0, 456)
	_cut_prompt.size = Vector2(640, 24)
	_cut_prompt.text = "[HOLD A] 2x Fast-Forward    [Y] Skip Cutaway"
	root.add_child(_cut_prompt)


func _make_lbl(pos: Vector2, sz: Vector2, col: Color, fsize: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = sz
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color("#000000"))
	l.add_theme_constant_override("outline_size", 2)
	l.add_theme_font_size_override("font_size", fsize)
	return l


func _input(event: InputEvent) -> void:
	if _in_cutaway and event.is_action_pressed("btn_y"):
		_cut_skip = true


func _tex(fname: String) -> Texture2D:
	if not _tex_cache.has(fname):
		var path := "res://assets/textures_3d/%s.png" % fname
		_tex_cache[fname] = load(path) if ResourceLoader.exists(path) else null
	return _tex_cache[fname]


func _tile_mat(key: String, tex_name: String, tint: Color = Color.WHITE, rough: float = 0.86, emission_col: Color = Color.BLACK, emit_e: float = 0.0, uv_scale: Vector3 = Vector3.ONE) -> StandardMaterial3D:
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	var t := _tex(tex_name)
	if t != null:
		m.albedo_texture = t
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.roughness = rough
	m.uv1_scale = uv_scale
	if emit_e > 0.0:
		m.emission_enabled = true
		m.emission = emission_col
		m.emission_energy_multiplier = emit_e
	_mat_cache[key] = m
	return m


func build_map(p_grid: TacticalGrid) -> void:
	_grid = p_grid
	for c in _map_root.get_children():
		c.queue_free()
	for c in _overlay_3d_root.get_children():
		c.queue_free()
	_tile_overlays.clear()
	_pipeline_meshes.clear()
	_pillar_entries.clear()
	_water_mats.clear()

	_configure_district_environment(_grid.district, _grid.weather)
	var hl_tex := _get_highlight_tex()

	var mat_water := _tile_mat("water", "tex_water_brunei", Color("#7CB6D4"), 0.38, Color("#0E3A53"), 0.15, Vector3(1.0, 1.0, 1.0))
	_water_mats.append(mat_water)
	var mat_stilt := _tile_mat("stilt", "tex_stilt_wood", Color("#D8C2A6"), 0.90)
	var mat_stilt_leg := _tile_mat("stilt_leg", "tex_stilt_wood", Color("#6B4E37"), 0.95)
	var mat_bridge := _tile_mat("bridge", "tex_bridge_concrete", Color("#C8D2DC"), 0.85)
	var mat_roof := _tile_mat("rooftop", "tex_rooftop_solar", Color("#CBD5E1"), 0.65)
	var mat_bldg_side := _tile_mat("bldg_side", "tex_bridge_concrete", Color("#5B6878"), 0.90)
	var mat_relay := _tile_mat("relay", "tex_relay_pad", Color("#E0F2FE"), 0.50, Color("#22D3EE"), 0.45)
	var mat_pillar := _tile_mat("pillar", "tex_pillar_gold", Color("#F3D17A"), 0.45, Color("#E6B84C"), 0.12)
	var mat_mangrove := _tile_mat("mangrove", "tex_mangrove_mud", Color("#9CB384"), 0.92)
	var mat_steel := _tile_mat("steel", "tex_steel_offshore", Color("#9FB0C2"), 0.72)
	var mat_pipe := _tile_mat("pipeline", "tex_pipeline_h2", Color("#F59E0B"), 0.55, Color("#EA580C"), 0.18)
	var mat_canopy := _tile_mat("canopy", "tex_canopy_bridge", Color("#9FD19B"), 0.82)
	var mat_biodome := _tile_mat("biodome", "tex_biodome_glass", Color("#A7F3D0"), 0.35, Color("#10B981"), 0.20)

	# Large dark tactical water/terrain apron surrounding the 12x12 battlefield so low-angle cutaways never see void!
	var sea_plane := MeshInstance3D.new()
	var spm := PlaneMesh.new()
	spm.size = Vector2(96.0, 96.0)
	sea_plane.mesh = spm
	var apron_mat := StandardMaterial3D.new()
	apron_mat.albedo_texture = _tex("tex_water_brunei" if _grid.district != "TEMBURONG" else "tex_mangrove_mud")
	apron_mat.albedo_color = Color("#3A637A") if _grid.district != "TEMBURONG" else Color("#284632")
	apron_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	apron_mat.uv1_scale = Vector3(28, 28, 1)
	apron_mat.roughness = 0.65
	sea_plane.material_override = apron_mat
	sea_plane.position = Vector3(9.6, -0.08, 9.6)
	_map_root.add_child(sea_plane)

	# Build 12x12 extruded Brunei terrain blocks
	for y in range(TacticalGrid.GRID_H):
		for x in range(TacticalGrid.GRID_W):
			var c := Vector2i(x, y)
			var cell := _grid.get_cell(c)
			var kind: TacticalGrid.TileKind = cell["kind"]
			var elev: int = int(cell["elev"])
			var top_y := float(elev) * ELEV_STEP
			var wx := float(x) * TILE_SIZE
			var wz := float(y) * TILE_SIZE

			if kind == TacticalGrid.TileKind.WATER:
				_add_tile_block(Vector3(wx, 0.0, wz), TILE_SIZE - 0.03, 0.08, mat_water)
			elif kind == TacticalGrid.TileKind.STILT:
				# Elevated Kampong Ayer timber walkway deck + 4 wooden stilt posts down to the river!
				_add_tile_block(Vector3(wx, top_y - 0.08, wz), TILE_SIZE - 0.04, 0.16, mat_stilt)
				for sx in [-0.58, 0.58]:
					for sz in [-0.58, 0.58]:
						_add_tile_block(Vector3(wx + sx, top_y * 0.5 - 0.08, wz + sz), 0.14, top_y, mat_stilt_leg)
			elif kind == TacticalGrid.TileKind.PILLAR:
				# Base deck + sleek translucent Golden Pillar & Dome so cover never blocks units or highlights!
				_add_tile_block(Vector3(wx, ELEV_STEP * 0.5, wz), TILE_SIZE - 0.04, ELEV_STEP, mat_stilt)
				var p_mat := StandardMaterial3D.new()
				p_mat.albedo_color = Color(0.95, 0.82, 0.48, 0.48)
				var p_tex := _tex("tex_pillar_gold")
				if p_tex != null:
					p_mat.albedo_texture = p_tex
					p_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
				p_mat.roughness = 0.42
				p_mat.emission_enabled = true
				p_mat.emission = Color("#E6B84C")
				p_mat.emission_energy_multiplier = 0.16
				p_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				p_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
				p_mat.render_priority = 2
				var col_mi := MeshInstance3D.new()
				var cyl := CylinderMesh.new()
				cyl.top_radius = 0.42
				cyl.bottom_radius = 0.48
				cyl.height = 1.25
				cyl.radial_segments = 8
				col_mi.mesh = cyl
				col_mi.material_override = p_mat
				col_mi.position = Vector3(wx, ELEV_STEP + 0.625, wz)
				_map_root.add_child(col_mi)
				var dome := MeshInstance3D.new()
				var sph := SphereMesh.new()
				sph.radius = 0.44
				sph.height = 0.52
				sph.radial_segments = 8
				sph.rings = 4
				dome.mesh = sph
				dome.material_override = p_mat
				dome.position = Vector3(wx, ELEV_STEP + 1.28, wz)
				_map_root.add_child(dome)
				_pillar_entries.append({"tile": c, "world": Vector3(wx, ELEV_STEP + 0.75, wz), "mat": p_mat})
			elif kind == TacticalGrid.TileKind.PIPELINE:
				# Steel deck + pressurized Belait Hydrogen Pipeline cylinder (blasts cleanly on detonation!)
				_add_tile_block(Vector3(wx, top_y * 0.5, wz), TILE_SIZE - 0.04, top_y, mat_steel)
				var p_holder := Node3D.new()
				p_holder.position = Vector3(wx, top_y, wz)
				var p_mi := MeshInstance3D.new()
				var pcyl := CylinderMesh.new()
				pcyl.top_radius = 0.36
				pcyl.bottom_radius = 0.36
				pcyl.height = 1.48
				pcyl.radial_segments = 8
				p_mi.mesh = pcyl
				p_mi.material_override = mat_pipe
				p_mi.position = Vector3(0, 0.44, 0)
				p_mi.rotation_degrees = Vector3(0, 0, 90)
				p_holder.add_child(p_mi)
				_map_root.add_child(p_holder)
				_pipeline_meshes[c] = p_holder
			elif kind == TacticalGrid.TileKind.ROOFTOP or kind == TacticalGrid.TileKind.CANOPY:
				# Multi-story architectural block with weathered concrete walls + solar/canopy rooftop cap
				var wall_h := maxf(0.25, top_y - 0.14)
				_add_tile_block(Vector3(wx, wall_h * 0.5, wz), TILE_SIZE - 0.04, wall_h, mat_bldg_side if kind == TacticalGrid.TileKind.ROOFTOP else mat_stilt_leg)
				_add_tile_block(Vector3(wx, top_y - 0.07, wz), TILE_SIZE - 0.02, 0.14, mat_roof if kind == TacticalGrid.TileKind.ROOFTOP else mat_canopy)
			else:
				var m_use := mat_bridge
				match kind:
					TacticalGrid.TileKind.RELAY: m_use = mat_relay
					TacticalGrid.TileKind.MANGROVE: m_use = mat_mangrove
					TacticalGrid.TileKind.STEEL: m_use = mat_steel
					TacticalGrid.TileKind.BIODOME: m_use = mat_biodome
				var bh := maxf(0.16, top_y)
				_add_tile_block(Vector3(wx, bh * 0.5, wz), TILE_SIZE - 0.04, bh, m_use)

			# Pre-create glowing FM3 tile highlight quad cleanly ABOVE the exact physical surface of every tile!
			var surf_y := get_tile_surface_y(c)
			var ov := MeshInstance3D.new()
			var pm := PlaneMesh.new()
			pm.size = Vector2(TILE_SIZE - 0.06, TILE_SIZE - 0.06)
			ov.mesh = pm
			var omat := StandardMaterial3D.new()
			omat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			omat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			omat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
			omat.render_priority = 4
			omat.albedo_texture = hl_tex
			omat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			omat.albedo_color = Color(0.16, 0.92, 0.88, 0.82)
			ov.material_override = omat
			ov.position = Vector3(wx, surf_y + 0.045, wz)
			ov.visible = false
			_overlay_3d_root.add_child(ov)
			_tile_overlays[c] = ov

	# Build iconic glowing FM3 emerald-green 3D cursor tile ring
	_cursor_mesh = _make_cursor_quad(TILE_SIZE - 0.02, Color(0.18, 0.96, 0.50, 0.92), hl_tex, 6)
	_cursor_inner = _make_cursor_quad(TILE_SIZE - 0.34, Color(0.86, 1.0, 0.92, 0.28), null, 5)
	_overlay_3d_root.add_child(_cursor_mesh)
	_overlay_3d_root.add_child(_cursor_inner)

	# Build atmospheric distant Brunei horizon props (skyline towers, SOAS bridge pylons, Temburong trees)
	_build_horizon_props(_grid.district)
	snap_camera_to_tile(_grid.cursor_tile)


func _get_highlight_tex() -> ImageTexture:
	if _tile_hl_tex != null:
		return _tile_hl_tex
	# Procedural 32x32 crisp FM3 glowing tile border + translucent luminous center (zero disk/VRAM cost!)
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for py in range(32):
		for px in range(32):
			var edge := mini(mini(px, 31 - px), mini(py, 31 - py))
			var col := Color(1.0, 1.0, 1.0, 0.56)
			if edge <= 1:
				col = Color(1.0, 1.0, 1.0, 1.0)
			elif edge == 2:
				col = Color(1.0, 1.0, 1.0, 0.84)
			elif edge == 3:
				col = Color(1.0, 1.0, 1.0, 0.68)
			img.set_pixel(px, py, col)
	_tile_hl_tex = ImageTexture.create_from_image(img)
	return _tile_hl_tex


func _make_cursor_quad(sz: float, col: Color, tex: Texture2D = null, prio: int = 5) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(sz, sz)
	mi.mesh = pm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.render_priority = prio
	if tex != null:
		m.albedo_texture = tex
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.albedo_color = col
	mi.material_override = m
	return mi


func _add_tile_block(center: Vector3, w: float, h: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(w, h, w)
	mi.mesh = b
	mi.material_override = mat
	mi.position = center
	_map_root.add_child(mi)
	return mi


func _configure_district_environment(district: String, weather: String) -> void:
	var env := _env_node.environment
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = 0.72
	env.fog_enabled = true
	env.fog_density = 0.014

	match district:
		"TUTONG":
			env.background_color = Color("#1B2D34")
			env.ambient_light_color = Color("#86A8A2")
			env.fog_light_color = Color("#2C474C")
			env.fog_density = 0.022 if weather == "MIST" else 0.015
			_sun.light_color = Color("#D8ECE4")
		"BELAIT":
			env.background_color = Color("#1C1D28")
			env.ambient_light_color = Color("#9EA8BE")
			env.fog_light_color = Color("#342C36")
			_sun.light_color = Color("#F5CFA0")
		"TEMBURONG":
			env.background_color = Color("#12241E")
			env.ambient_light_color = Color("#7FB896")
			env.fog_light_color = Color("#1E3C2F")
			env.fog_density = 0.020
			_sun.light_color = Color("#CCF0D6")
		_: # BRUNEI_MUARA (Gritty PS1 coastal dusk over Kampong Ayer & Bandar Seri Begawan)
			env.background_color = Color("#162234")
			env.ambient_light_color = Color("#8EA6C2")
			env.fog_light_color = Color("#203248")
			_sun.light_color = Color("#FFE4BE")


func _build_horizon_props(district: String) -> void:
	var dark_bldg := _tile_mat("hz_bldg", "tex_bridge_concrete", Color("#334155"), 0.90)
	var gold_dome := _tile_mat("hz_gold", "tex_pillar_gold", Color("#E6B84C"), 0.45, Color("#E6B84C"), 0.18)
	var foliage := _tile_mat("hz_tree", "tex_canopy_bridge", Color("#2D5A3F"), 0.92)
	var tower_positions: Array[Vector3] = [
		Vector3(-6.0, 0, -5.0), Vector3(4.0, 0, -7.0), Vector3(14.0, 0, -6.5),
		Vector3(24.0, 0, -4.0), Vector3(25.0, 0, 8.0), Vector3(-6.5, 0, 10.0),
		Vector3(24.0, 0, 21.0), Vector3(-5.5, 0, 22.0), Vector3(10.0, 0, 25.0),
	]
	for idx in range(tower_positions.size()):
		var p := tower_positions[idx]
		if district == "TEMBURONG":
			var trunk := MeshInstance3D.new()
			var tc := CylinderMesh.new()
			tc.top_radius = 0.35; tc.bottom_radius = 0.55; tc.height = 4.2; tc.radial_segments = 6
			trunk.mesh = tc; trunk.material_override = dark_bldg; trunk.position = p + Vector3(0, 2.1, 0)
			_map_root.add_child(trunk)
			var crown := MeshInstance3D.new()
			var cs := SphereMesh.new()
			cs.radius = 2.2; cs.height = 2.6; cs.radial_segments = 7; cs.rings = 4
			crown.mesh = cs; crown.material_override = foliage; crown.position = p + Vector3(0, 4.4, 0)
			_map_root.add_child(crown)
		else:
			var h := 3.6 + float((idx * 17) % 5) * 1.15
			var b := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(2.8, h, 2.6)
			b.mesh = bm; b.material_override = dark_bldg; b.position = p + Vector3(0, h * 0.5 - 0.2, 0)
			_map_root.add_child(b)
			if district == "BRUNEI_MUARA" and idx == 1:
				# Iconic Bandar Seri Begawan Golden Mosque Dome silhouette on horizon!
				var dm := MeshInstance3D.new()
				var ds := SphereMesh.new()
				ds.radius = 1.45; ds.height = 1.9; ds.radial_segments = 10; ds.rings = 5
				dm.mesh = ds; dm.material_override = gold_dome; dm.position = p + Vector3(0, h + 0.5, 0)
				_map_root.add_child(dm)


func get_tile_surface_y(c: Vector2i) -> float:
	if _grid == null:
		return 0.0
	var cell := _grid.get_cell(c)
	var kind: TacticalGrid.TileKind = cell["kind"]
	var elev: int = int(cell["elev"])
	if kind == TacticalGrid.TileKind.WATER:
		return 0.04
	if kind == TacticalGrid.TileKind.MANGROVE:
		return 0.16
	if kind == TacticalGrid.TileKind.PILLAR:
		return ELEV_STEP
	return maxf(0.16, float(elev) * ELEV_STEP)


func grid_to_world_3d(c: Vector2i) -> Vector3:
	return Vector3(float(c.x) * TILE_SIZE, get_tile_surface_y(c), float(c.y) * TILE_SIZE)


func sync_units(units: Array[MechUnit], rebuild_rigs: bool = false) -> void:
	_units_ref = units
	var live_ids: Dictionary = {}
	for u in units:
		live_ids[u.unit_id] = true
		var rig: MechRig3D = _rigs.get(u.unit_id, null)
		if rig == null or not is_instance_valid(rig):
			rig = MechRig3D.new()
			_units_root.add_child(rig)
			_rigs[u.unit_id] = rig
			rig.build_from_unit(u)
		elif rebuild_rigs:
			rig.build_from_unit(u)
		rig.visible = u.is_alive()
		if rig.visible:
			rig.position = grid_to_world_3d(u.grid_pos)
			rig.set_facing_grid(u.facing)
	# Remove obsolete rigs
	for uid in _rigs.keys().duplicate():
		if not live_ids.has(uid):
			var r: MechRig3D = _rigs[uid]
			if is_instance_valid(r):
				r.queue_free()
			_rigs.erase(uid)


func rebuild_unit_rig(u: MechUnit) -> void:
	var rig: MechRig3D = _rigs.get(u.unit_id, null)
	if rig != null and is_instance_valid(rig):
		rig.build_from_unit(u)
		rig.visible = u.is_alive()
		rig.position = grid_to_world_3d(u.grid_pos)
		rig.set_facing_grid(u.facing)


func animate_unit_walk_3d(u: MechUnit, step_tile: Vector2i, step_dur: float) -> void:
	var rig: MechRig3D = _rigs.get(u.unit_id, null)
	if rig == null or not is_instance_valid(rig):
		return
	rig.set_facing_grid(u.facing)
	var dst := grid_to_world_3d(step_tile)
	focus_tile(step_tile)
	var total := step_dur * 2.6
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(rig, "position", dst, total)
	var elapsed := 0.0
	while elapsed < total:
		rig.animate_walk(_time + elapsed)
		await get_tree().process_frame
		elapsed += get_process_delta_time()
	rig.position = dst
	rig.reset_pose()


func remove_pipeline_3d(c: Vector2i) -> void:
	if _pipeline_meshes.has(c):
		var n: Node3D = _pipeline_meshes[c]
		if is_instance_valid(n):
			n.queue_free()
		_pipeline_meshes.erase(c)
	_spawn_3d_explosion(grid_to_world_3d(c) + Vector3(0, 0.6, 0), 1.65)


func spawn_map_popup_3d(tile: Vector2i, text: String, col: Color) -> void:
	_map_popups_3d.append({
		"world": grid_to_world_3d(tile) + Vector3(0, 1.35, 0),
		"text": text, "col": col, "age": 0.0, "ttl": 0.90
	})


func rotate_camera(dir: int) -> void:
	cam_quadrant = (cam_quadrant + dir + 4) % 4
	_cam_target_yaw = deg_to_rad(45.0 + float(cam_quadrant) * 90.0)


func transform_dpad(raw_dir: Vector2i) -> Vector2i:
	# Maps screen D-Pad (Up/Down/Left/Right) into intuitive isometric grid motion for each 90° camera quadrant!
	var rx := raw_dir.x
	var ry := raw_dir.y
	match cam_quadrant:
		0: return Vector2i(rx, ry)
		1: return Vector2i(-ry, rx)
		2: return Vector2i(-rx, -ry)
		3: return Vector2i(ry, -rx)
	return raw_dir


func focus_tile(c: Vector2i) -> void:
	_cam_target_focus = grid_to_world_3d(c)


func snap_camera_to_tile(c: Vector2i) -> void:
	_cam_target_focus = grid_to_world_3d(c)
	_cam_focus = _cam_target_focus
	_cam_yaw = _cam_target_yaw
	_update_tactical_camera()


func _update_tactical_camera() -> void:
	var dist := 14.6
	var height := 10.6
	var offset := Vector3(sin(_cam_yaw) * dist, height, cos(_cam_yaw) * dist)
	_cam.position = _cam_focus + offset
	_cam.look_at(_cam_focus + Vector3(0, 0.35, 0), Vector3.UP)


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta

	# Scroll Brunei River water texture subtly
	for wm in _water_mats:
		wm.uv1_offset.x = fmod(_time * 0.14, 1.0)
		wm.uv1_offset.y = fmod(_time * 0.07, 1.0)

	# Idle animation on all live 3D Wanzer rigs
	for uid in _rigs.keys():
		var rig: MechRig3D = _rigs[uid]
		if is_instance_valid(rig) and rig.visible:
			rig.animate_idle(_time + float(uid.hash() % 11) * 0.3)

	if _in_cutaway:
		# Smoothly drain FM3 crimson-red trailing damage bars after a brief impact hold!
		if _trail_hold > 0.0:
			_trail_hold = maxf(0.0, _trail_hold - delta)
		else:
			var changed := false
			for d_pair in [[_left_disp_hp, _left_trail_hp], [_right_disp_hp, _right_trail_hp]]:
				var disp: Dictionary = d_pair[0]
				var trl: Dictionary = d_pair[1]
				for k in disp.keys():
					var target_v: float = float(disp[k])
					var cur_v: float = float(trl.get(k, target_v))
					if cur_v > target_v + 0.25:
						trl[k] = maxf(target_v, cur_v - delta * 24.0)
						changed = true
			if changed and _cutaway_bars != null:
				_cutaway_bars.queue_redraw()

		# Camera shake decay during cutaway hits
		if _cam_shake_amp > 0.005:
			_cam_shake_amp = maxf(0.0, _cam_shake_amp - delta * 1.4)
			var jitter := Vector3(
				_rng.randf_range(-_cam_shake_amp, _cam_shake_amp),
				_rng.randf_range(-_cam_shake_amp, _cam_shake_amp),
				0.0
			)
			_cam.position = _cut_cam_base_pos + jitter
			_cam.look_at(_cut_cam_look_at, Vector3.UP)

		# Update stacked white multi-hit damage numbers
		for i in range(_stacked_popups.size() - 1, -1, -1):
			var p: Dictionary = _stacked_popups[i]
			p["age"] = float(p["age"]) + delta
			p["pos"] = (p["pos"] as Vector2) + Vector2(0, -14.0 * delta)
			if float(p["age"]) >= float(p["ttl"]):
				_stacked_popups.remove_at(i)
		if _cutaway_popups != null:
			_cutaway_popups.queue_redraw()
		_update_pillar_translucency(delta)
		return

	# Smooth tactical camera orbit & focus follow
	_cam_focus = _cam_focus.lerp(_cam_target_focus, minf(1.0, delta * 9.0))
	var yaw_diff := wrapf(_cam_target_yaw - _cam_yaw, -PI, PI)
	_cam_yaw += yaw_diff * minf(1.0, delta * 10.0)
	_update_tactical_camera()

	# Sync 3D glowing FM3 tile overlays & dynamic translucent cover pillars
	_sync_tile_overlays()
	_update_pillar_translucency(delta)

	# Update 3D-projected map popups
	for i in range(_map_popups_3d.size() - 1, -1, -1):
		var mp: Dictionary = _map_popups_3d[i]
		mp["age"] = float(mp["age"]) + delta
		mp["world"] = (mp["world"] as Vector3) + Vector3(0, 0.65 * delta, 0)
		if float(mp["age"]) >= float(mp["ttl"]):
			_map_popups_3d.remove_at(i)

	if _screen_overlay != null:
		_screen_overlay.queue_redraw()


func _sync_tile_overlays() -> void:
	if _grid == null:
		return
	var range_set: Dictionary = {}
	for t in _grid.highlight_range:
		range_set[t] = true
	var atk_set: Dictionary = {}
	for t in _grid.highlight_attack:
		atk_set[t] = true
	var threat_set: Dictionary = {}
	for t in _grid.highlight_threat:
		threat_set[t] = true
	var deploy_set: Dictionary = {}
	for t in _grid.highlight_deploy:
		deploy_set[t] = true
	var path_set: Dictionary = {}
	for t in _grid.highlight_path:
		path_set[t] = true

	var pulse_a := 0.08 * sin(_time * 5.0)
	for c in _tile_overlays.keys():
		var mi: MeshInstance3D = _tile_overlays[c]
		var mat: StandardMaterial3D = mi.material_override
		if atk_set.has(c):
			mi.visible = true
			mat.albedo_color = Color(1.0, 0.45, 0.14, 0.92 + pulse_a)
		elif range_set.has(c):
			mi.visible = true
			# Iconic FM3 luminous orange weapon-range grid tiles (Image 3!)
			mat.albedo_color = Color(1.0, 0.54, 0.16, 0.80 + pulse_a * 0.5)
		elif path_set.has(c):
			mi.visible = true
			mat.albedo_color = Color(1.0, 0.94, 0.65, 0.90)
		elif _grid.highlight_move.has(c):
			mi.visible = true
			# Iconic FM3 glowing aqua-cyan movement grid tiles (Image 1!)
			mat.albedo_color = Color(0.16, 0.96, 0.94, 0.82 + pulse_a * 0.5)
		elif deploy_set.has(c):
			mi.visible = true
			mat.albedo_color = Color(0.28, 0.72, 1.0, 0.82)
		elif threat_set.has(c):
			mi.visible = true
			mat.albedo_color = Color(0.96, 0.24, 0.30, 0.72)
		else:
			mi.visible = false

	# Emerald-green pulsing active tile cursor (Images 1 & 3!)
	if _cursor_mesh != null and _grid.in_bounds(_grid.cursor_tile):
		var cp := grid_to_world_3d(_grid.cursor_tile) + Vector3(0, 0.068, 0)
		var sc := 1.0 + 0.04 * sin(_time * 6.0)
		_cursor_mesh.visible = true
		_cursor_mesh.position = cp
		_cursor_mesh.scale = Vector3(sc, 1.0, sc)
		_cursor_inner.visible = true
		_cursor_inner.position = cp + Vector3(0, 0.01, 0)


func _update_pillar_translucency(delta: float) -> void:
	if _pillar_entries.is_empty() or _cam == null:
		return
	var cam_p := _cam.position
	# Collect key 3D points that pillars must NEVER obstruct (active cursor + all live units!)
	var watch_pts: Array[Vector3] = []
	if _in_cutaway:
		for u in [_cut_left_u, _cut_right_u]:
			if u != null and _rigs.has(u.unit_id):
				var r: MechRig3D = _rigs[u.unit_id]
				if is_instance_valid(r):
					watch_pts.append(r.position + Vector3(0, 0.7, 0))
	else:
		if _grid != null and _grid.in_bounds(_grid.cursor_tile):
			watch_pts.append(grid_to_world_3d(_grid.cursor_tile) + Vector3(0, 0.5, 0))
		for u in _units_ref:
			if u.is_alive():
				watch_pts.append(grid_to_world_3d(u.grid_pos) + Vector3(0, 0.65, 0))

	for entry in _pillar_entries:
		var p_world: Vector3 = entry["world"]
		var mat: StandardMaterial3D = entry["mat"]
		var target_a := 0.14 if _in_cutaway else 0.48
		if not _in_cutaway and not _cam.is_position_behind(p_world):
			var p_dist := cam_p.distance_to(p_world)
			var p_2d := _cam.unproject_position(p_world)
			for wp in watch_pts:
				if not _cam.is_position_behind(wp) and cam_p.distance_to(wp) > p_dist - 0.35:
					if p_2d.distance_to(_cam.unproject_position(wp)) < 58.0:
						target_a = 0.20
						break
		mat.albedo_color.a = lerpf(mat.albedo_color.a, target_a, minf(1.0, delta * 10.0))


func _draw_screen_overlay() -> void:
	if _in_cutaway or _grid == null or _cam == null:
		return
	# 1. Crisp mini HP bars + AP pips projected under every live 3D Wanzer (matches FM3 Images 1 & 3!)
	for u in _units_ref:
		if not u.is_alive():
			continue
		var rig: MechRig3D = _rigs.get(u.unit_id, null)
		var wpos := rig.position if (rig != null and is_instance_valid(rig)) else grid_to_world_3d(u.grid_pos)
		if _cam.is_position_behind(wpos):
			continue
		var foot_2d := _cam.unproject_position(wpos + Vector3(0, 0.05, 0))
		if foot_2d.y > 372.0 or foot_2d.y < 28.0:
			continue
		var bar_w := 28.0
		var bp := Vector2(roundf(foot_2d.x - bar_w * 0.5), roundf(foot_2d.y + 4.0))
		var body_r := float(u.parts["body"]["hp"]) / maxf(1.0, float(u.parts["body"]["max_hp"]))
		var t_col := Color("#4CE0D2") if u.team == MechUnit.Team.PLAYER else Color("#E63946")
		if u.is_convoy:
			t_col = Color("#FFD166")
		elif u.faction == "MERIDIAN" and u.team == MechUnit.Team.ENEMY:
			t_col = Color("#F97316")
		if u.pilot_ejected:
			t_col = Color("#E6B84C")
		_screen_overlay.draw_rect(Rect2(bp, Vector2(bar_w, 5)), Color("#080E1A"))
		_screen_overlay.draw_rect(Rect2(bp, Vector2(bar_w, 5)), Color(t_col.r, t_col.g, t_col.b, 0.65), false, 1.0)
		if body_r > 0.01:
			_screen_overlay.draw_rect(Rect2(bp + Vector2(1, 1), Vector2((bar_w - 2.0) * body_r, 3)), t_col)
		if u.hex_shield_hp > 0:
			var hr := float(u.hex_shield_hp) / maxf(1.0, float(u.hex_shield_max))
			_screen_overlay.draw_rect(Rect2(bp + Vector2(0, -4), Vector2(bar_w, 3)), Color("#120824"))
			_screen_overlay.draw_rect(Rect2(bp + Vector2(1, -3), Vector2((bar_w - 2.0) * hr, 1.5)), Color("#C084FC"))
		if u.pilot_ejected:
			var head_2d := _cam.unproject_position(wpos + Vector3(0, 1.4, 0))
			UiTheme.draw_shadow_text(_screen_overlay, head_2d + Vector2(-24, 0), "EJECTED!", 9, UiTheme.GOLD_HI)

	# 2. Iconic FM3 slanted dark-blue "AP 12 -4" floating ribbon over selected 3D mech (Image 3!)
	if _grid.float_ap_visible and _grid.in_bounds(_grid.float_ap_tile):
		var ap_w := grid_to_world_3d(_grid.float_ap_tile) + Vector3(0, 1.15, 0)
		if not _cam.is_position_behind(ap_w):
			var ap_2d := _cam.unproject_position(ap_w)
			UiTheme.draw_fm3_floating_ap(_screen_overlay, ap_2d + Vector2(0, 32.0), _grid.float_ap_cur, _grid.float_ap_cost)

	# 3. 3D-projected floating map popups
	for mp in _map_popups_3d:
		var wp: Vector3 = mp["world"]
		if _cam.is_position_behind(wp):
			continue
		var p2 := _cam.unproject_position(wp)
		var col: Color = mp["col"]
		col.a = clampf(1.0 - float(mp["age"]) / float(mp["ttl"]), 0.0, 1.0)
		UiTheme.draw_shadow_text(_screen_overlay, p2 + Vector2(-36, 0), String(mp["text"]), 11, col)


# =========================================================================
# DYNAMIC LOW-ANGLE OVER-THE-SHOULDER 3D COMBAT CUTAWAY (FM3 IMAGES 2 & 6!)
# =========================================================================

static func snapshot_unit_hp(u: MechUnit) -> Dictionary:
	return {
		"body": int(u.parts["body"]["hp"]),
		"l_arm": int(u.parts["l_arm"]["hp"]),
		"r_arm": int(u.parts["r_arm"]["hp"]),
		"legs": int(u.parts["legs"]["hp"]),
		"hex": int(u.hex_shield_hp),
	}


func play_exchange_3d(
	attacker: MechUnit, defender: MechUnit, weapon: WeaponData,
	atk_result: Dictionary, counter_weapon: WeaponData, counter_result: Dictionary,
	counter_ap_spent: int, pre_atk_hp: Dictionary, pre_def_hp: Dictionary
) -> void:
	var cmode := String(SaveMgr.settings.get("cutaway_mode", "FULL"))
	if cmode == "SKIP":
		AudioMgr.play_sfx(weapon.sfx_fire)
		await get_tree().create_timer(0.18).timeout
		return

	_in_cutaway = true
	_cut_skip = false
	_stacked_popups.clear()
	_overlay_3d_root.visible = false
	_screen_overlay.visible = false
	_cutaway_layer.visible = true
	_cut_banner_bg.visible = false
	AudioMgr.duck_bgm(true)

	# Player always on Left HUD (Blue-Cyan), Enemy always on Right Mirrored HUD (Red-Gold), exact FM3 layout!
	var atk_is_left := (attacker.team == MechUnit.Team.PLAYER)
	_cut_left_u = attacker if atk_is_left else defender
	_cut_right_u = defender if atk_is_left else attacker
	_left_disp_hp = (pre_atk_hp if atk_is_left else pre_def_hp).duplicate()
	_left_trail_hp = _left_disp_hp.duplicate()
	_right_disp_hp = (pre_def_hp if atk_is_left else pre_atk_hp).duplicate()
	_right_trail_hp = _right_disp_hp.duplicate()

	_cut_left_lbl.text = "%s  (%s)" % [_cut_left_u.pilot_name, _cut_left_u.callsign]
	_cut_right_lbl.text = "%s  (%s)" % [_cut_right_u.pilot_name, _cut_right_u.callsign]
	if ResourceLoader.exists(_cut_left_u.portrait_path):
		_cut_left_portrait.texture = load(_cut_left_u.portrait_path)
	if ResourceLoader.exists(_cut_right_u.portrait_path):
		_cut_right_portrait.texture = load(_cut_right_u.portrait_path)
	_cutaway_bars.queue_redraw()

	# Save camera and swoop smoothly to dynamic low-angle over-the-shoulder shot!
	await _swoop_cutaway_camera(attacker, defender)
	await _wait(0.28)

	# 1. Attacker Volley
	await _animate_volley_3d(attacker, defender, weapon, atk_result, _right_disp_hp if atk_is_left else _left_disp_hp)
	# Ensure post-volley HP matches exact authoritative outcome
	if atk_is_left:
		_right_disp_hp = snapshot_unit_hp(defender)
	else:
		_left_disp_hp = snapshot_unit_hp(defender)
	_cutaway_bars.queue_redraw()
	await _wait(0.32)

	# 2. Defender Counter-Attack (swoops camera over defender's shoulder!)
	if not counter_result.is_empty() and counter_weapon != null and not _cut_skip:
		await _show_cut_banner(defender, "COUNTER-ATTACK!  (-%d AP)" % counter_ap_spent, Color("#F4A261"))
		AudioMgr.play_sfx("sfx_ui_tab")
		await _swoop_cutaway_camera(defender, attacker)
		await _wait(0.45)
		await _animate_volley_3d(defender, attacker, counter_weapon, counter_result, _left_disp_hp if atk_is_left else _right_disp_hp)
		if atk_is_left:
			_left_disp_hp = snapshot_unit_hp(attacker)
		else:
			_right_disp_hp = snapshot_unit_hp(attacker)
		_cutaway_bars.queue_redraw()

	await _wait(0.55)
	for u_end in [attacker, defender]:
		var r_end: MechRig3D = _rigs.get(u_end.unit_id, null)
		if r_end != null and is_instance_valid(r_end) and r_end.visible:
			r_end.reset_pose()
	_cut_banner_bg.visible = false
	_cutaway_layer.visible = false
	_overlay_3d_root.visible = true
	_screen_overlay.visible = true
	_in_cutaway = false
	_cam.fov = 34.0
	AudioMgr.duck_bgm(false)
	snap_camera_to_tile(attacker.grid_pos)


func _swoop_cutaway_camera(actor: MechUnit, target: MechUnit) -> void:
	var a_rig: MechRig3D = _rigs.get(actor.unit_id, null)
	var t_rig: MechRig3D = _rigs.get(target.unit_id, null)
	var a_pos := a_rig.position if (a_rig != null and is_instance_valid(a_rig)) else grid_to_world_3d(actor.grid_pos)
	var t_pos := t_rig.position if (t_rig != null and is_instance_valid(t_rig)) else grid_to_world_3d(target.grid_pos)

	# Face both 3D rigs directly toward each other along true 3D vector!
	var flat_dir := Vector3(t_pos.x - a_pos.x, 0.0, t_pos.z - a_pos.z)
	if flat_dir.length() < 0.01:
		flat_dir = Vector3(0, 0, 1)
	flat_dir = flat_dir.normalized()
	if a_rig != null and is_instance_valid(a_rig):
		a_rig.rotation.y = atan2(flat_dir.x, flat_dir.z)
	if t_rig != null and is_instance_valid(t_rig):
		t_rig.rotation.y = atan2(-flat_dir.x, -flat_dir.z)

	var side := Vector3(-flat_dir.z, 0.0, flat_dir.x)
	# Dynamic low-angle 3/4 over-the-shoulder FM3 perspective framing (Images 2 & 6 — both Wanzers clearly framed!)
	var cam_pos := a_pos - flat_dir * 2.80 + side * 1.95 + Vector3(0.0, 1.58, 0.0)
	var look_pos := a_pos.lerp(t_pos, 0.56) + Vector3(0.0, 0.72, 0.0)
	_cut_cam_base_pos = cam_pos
	_cut_cam_look_at = look_pos

	var dur := 0.36 / _speed()
	var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_cam, "position", cam_pos, dur)
	tw.parallel().tween_property(_cam, "fov", 42.0, dur)
	var elapsed := 0.0
	while elapsed < dur and not _cut_skip:
		_cam.look_at(look_pos, Vector3.UP)
		await get_tree().process_frame
		elapsed += get_process_delta_time()
	_cam.position = cam_pos
	_cam.fov = 42.0
	_cam.look_at(look_pos, Vector3.UP)


func _animate_volley_3d(actor: MechUnit, target: MechUnit, weapon: WeaponData, res: Dictionary, target_disp_hp: Dictionary) -> void:
	if _cut_skip:
		return
	var a_rig: MechRig3D = _rigs.get(actor.unit_id, null)
	var t_rig: MechRig3D = _rigs.get(target.unit_id, null)
	if a_rig == null or t_rig == null:
		return

	# Skill Chain Cut-In Banner (held long enough to read clearly!)
	var skills: Array = res.get("triggered_skills", [])
	if not skills.is_empty():
		var chain_txt := " >> " + " -> ".join(skills) + (" (CHAIN x%d!)" % skills.size() if skills.size() > 1 else "!")
		await _show_cut_banner(actor, chain_txt, Color("#FFF0B3"))
		AudioMgr.play_sfx("sfx_ui_skill_chain", 0.02, float(skills.size() - 1) * 0.12)
		_spawn_3d_ring(a_rig.get_center_world_pos(), Color("#6FFFE9"), 1.2)
		await _wait(0.78)

	var is_left_wpn := (actor.l_weapon == weapon and actor.r_weapon != weapon)
	var is_heavy_wpn := (weapon.family == WeaponData.Family.MELEE or weapon.family == WeaponData.Family.RAIL or weapon.family == WeaponData.Family.MISSILE)

	# Heavy Wanzer Pre-Shot Aiming Stance & Hydraulic Brace (authentic FM3 anticipation!)
	a_rig.pose_aim_stance(is_left_wpn, int(weapon.family), 0.32 / _speed())
	AudioMgr.play_sfx("sfx_mech_step_wood", 0.04, -0.18)
	if weapon.family == WeaponData.Family.RAIL:
		_spawn_3d_rail_charge(a_rig.get_muzzle_world_pos(is_left_wpn))
	await _wait(0.42)

	var orig_pos := a_rig.position
	if weapon.family == WeaponData.Family.MELEE and not _cut_skip:
		var dir := (t_rig.position - a_rig.position).normalized()
		var lunge_pos := t_rig.position - dir * 1.12
		a_rig.set_thruster_flare(true)
		AudioMgr.play_sfx("sfx_mech_hover", 0.04, 0.15)
		_spawn_3d_smoke_puff(a_rig.position + Vector3(0, 0.15, 0), Color("#CBD5E1"), 0.75)
		var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(a_rig, "position", lunge_pos, 0.28 / _speed())
		await tw.finished
		_spawn_3d_smoke_puff(lunge_pos + Vector3(0, 0.12, 0), Color("#94A3B8"), 0.85)
		a_rig.set_thruster_flare(false)
		# Heavy melee backswing anticipation before cleave!
		a_rig.play_melee_windup(0.22 / _speed())
		await _wait(0.24)

	var hits: Array = res.get("hit_events", [])
	var max_vis := mini(hits.size(), 6)
	for i in range(max_vis):
		if _cut_skip:
			break
		var ev: Dictionary = hits[i]
		AudioMgr.play_sfx(weapon.sfx_fire)
		var m_pos := a_rig.get_muzzle_world_pos(is_left_wpn)
		var t_pos := t_rig.get_center_world_pos() + Vector3(_rng.randf_range(-0.22, 0.22), _rng.randf_range(-0.18, 0.24), _rng.randf_range(-0.22, 0.22))

		if weapon.family == WeaponData.Family.MELEE:
			if i > 0:
				a_rig.play_melee_windup(0.16 / _speed())
				await _wait(0.18)
			a_rig.play_melee_heavy_slash(0.15 / _speed())
			_spawn_3d_keris_arc(t_pos, a_rig.position)
			_flash_fx_light(t_pos, Color("#6FFFE9"), 4.2, 0.18)
			await _wait(0.08)
		elif weapon.family == WeaponData.Family.EMP:
			a_rig.play_heavy_recoil(is_left_wpn, true, _speed())
			_spawn_3d_muzzle_flash(m_pos, weapon)
			_spawn_3d_emp_arc(m_pos, t_rig.get_center_world_pos())
			_spawn_3d_ring(t_rig.get_center_world_pos(), Color("#22D3EE"), 1.55)
			_spawn_3d_ring(t_rig.get_center_world_pos() + Vector3(0, 0.25, 0), Color("#A855F7"), 1.15)
			_flash_fx_light(t_pos, Color("#38BDF8"), 4.8, 0.26)
			await _wait(0.14)
		elif weapon.family == WeaponData.Family.RAIL:
			a_rig.play_heavy_recoil(is_left_wpn, true, _speed())
			_spawn_3d_muzzle_flash(m_pos, weapon)
			_spawn_3d_rail_beam(m_pos, t_pos)
			_flash_fx_light(t_pos, Color("#6FFFE9"), 5.5, 0.24)
			await _wait(0.11)
		elif weapon.family == WeaponData.Family.MISSILE:
			a_rig.play_heavy_recoil(is_left_wpn, true, _speed())
			_spawn_3d_muzzle_flash(m_pos, weapon)
			await _spawn_3d_missile_salvo(m_pos, t_pos)
		else:
			a_rig.play_heavy_recoil(is_left_wpn, is_heavy_wpn, _speed())
			_spawn_3d_muzzle_flash(m_pos, weapon)
			if weapon.sfx_fire != "sfx_wpn_plasma_invader":
				_spawn_3d_shell_casing(m_pos, a_rig.global_transform.basis.x * (-1.0 if is_left_wpn else 1.0))
			await _spawn_3d_projectile(m_pos, t_pos, weapon)

		var screen_pt := _cam.unproject_position(t_rig.get_center_world_pos()) if not _cam.is_position_behind(t_rig.get_center_world_pos()) else Vector2(320, 180)
		var stack_pt := screen_pt + Vector2(_rng.randf_range(-16.0, 16.0), -26.0 - float(i) * 14.0)

		if bool(ev.get("hit", false)):
			var dmg: int = int(ev.get("dmg", 0))
			var is_hex := bool(ev.get("hex_hit", false))
			var shielded := bool(ev.get("shielded", false))
			var pkey := String(ev.get("part", "body"))
			if is_hex:
				target_disp_hp["hex"] = maxi(0, int(target_disp_hp.get("hex", 0)) - dmg)
				AudioMgr.play_sfx("sfx_hit_shield_shatter" if bool(ev.get("hex_shattered", false)) else "sfx_hit_shield_metal")
				_spawn_3d_ring(t_rig.get_center_world_pos(), Color("#C084FC"), 1.45)
				_spawn_3d_debris(t_pos, Color("#E9D5FF"), 9 if bool(ev.get("hex_shattered", false)) else 5)
				_flash_fx_light(t_pos, Color("#C084FC"), 4.6, 0.22)
				_add_stacked_popup(stack_pt, "SHATTER!" if bool(ev.get("hex_shattered", false)) else "%d" % dmg, Color("#E9D5FF"), 15)
				t_rig.play_heavy_knockback(bool(ev.get("hex_shattered", false)), _speed())
			elif shielded:
				target_disp_hp["l_arm"] = maxi(0, int(target_disp_hp.get("l_arm", 0)) - dmg)
				AudioMgr.play_sfx("sfx_hit_shield_metal")
				_spawn_3d_explosion(t_pos, 0.62)
				_spawn_3d_ring(t_pos, Color("#6FFFE9"), 0.85)
				_spawn_3d_debris(t_pos, Color("#6FFFE9"), 6)
				_flash_fx_light(t_pos, Color("#6FFFE9"), 3.5, 0.16)
				_add_stacked_popup(stack_pt, "%d" % dmg, Color("#6FFFE9"), 15)
				t_rig.pose_shield_brace(_speed())
			else:
				if target_disp_hp.has(pkey):
					target_disp_hp[pkey] = maxi(0, int(target_disp_hp[pkey]) - dmg)
				AudioMgr.play_sfx("sfx_hit_armor")
				var is_plasma := (weapon.sfx_fire == "sfx_wpn_plasma_invader")
				_spawn_3d_explosion(t_pos, 1.18 if is_heavy_wpn else 0.78, Color("#C084FC") if is_plasma else Color("#FB923C"))
				if is_heavy_wpn or is_plasma:
					_spawn_3d_ring(t_pos, Color("#C084FC") if is_plasma else (Color("#6FFFE9") if weapon.family == WeaponData.Family.RAIL else Color("#FDBA74")), 1.15)
				_spawn_3d_smoke_puff(t_pos + Vector3(0, 0.22, 0), Color("#334155"), 1.05 if is_heavy_wpn else 0.70)
				_spawn_3d_debris(t_pos, Color("#E9D5FF") if is_plasma else (Color("#6FFFE9") if weapon.family == WeaponData.Family.MELEE or weapon.family == WeaponData.Family.RAIL else Color("#FDE047")), 9 if is_heavy_wpn else 5)
				_flash_fx_light(t_pos, Color("#C084FC") if is_plasma else Color("#FDBA74"), 5.2 if is_heavy_wpn else 3.4, 0.20)
				# Iconic FM3 crisp bold white black-outlined stacked damage numbers ("14", "14", "13" — Images 2 & 6!)
				_add_stacked_popup(stack_pt, "%d" % dmg, Color("#FFFFFF"), 16)
				t_rig.play_heavy_knockback(is_heavy_wpn, _speed())
			_trail_hold = 0.48
			_cutaway_bars.queue_redraw()
			t_rig.set_hit_flash(true)
			_cam_shake_amp = 0.20 if is_heavy_wpn else 0.09
			# Punchy impact hit-stop & weighty cadence between rounds!
			await _wait(0.11 if is_heavy_wpn else 0.075)
			t_rig.set_hit_flash(false)
			await _wait(0.18 if is_heavy_wpn else 0.095)
		else:
			AudioMgr.play_sfx("sfx_hit_miss_whiz")
			_add_stacked_popup(stack_pt, "MISS", Color("#CBD5E1"), 13)
			await _wait(0.14)

	# Return melee attacker smoothly with thruster settle
	if weapon.family == WeaponData.Family.MELEE and not _cut_skip:
		await _wait(0.18)
		a_rig.set_thruster_flare(true)
		var tw2 := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw2.tween_property(a_rig, "position", orig_pos, 0.28 / _speed())
		await tw2.finished
		a_rig.set_thruster_flare(false)
	a_rig.reset_pose(0.20 / _speed())
	if t_rig.visible and not bool(res.get("target_destroyed", false)):
		t_rig.reset_pose(0.22 / _speed())

	# Part Destruction / Ejection / Total Explosion drama (weighty pauses & flying armor debris!)
	var broken: Array = res.get("broken_parts", [])
	for bp in broken:
		AudioMgr.play_sfx("sfx_part_break")
		_spawn_3d_explosion(t_rig.get_center_world_pos(), 1.35)
		_spawn_3d_debris(t_rig.get_center_world_pos(), Color("#94A3B8"), 10)
		t_rig.play_heavy_knockback(true, _speed())
		var sp := _cam.unproject_position(t_rig.get_center_world_pos())
		_add_stacked_popup(sp + Vector2(-46, -52), "%s DESTROYED!" % String(bp).to_upper(), Color("#EF4444"), 13)
		_cam_shake_amp = 0.22
		await _wait(0.55)

	if bool(res.get("pilot_ejected", false)):
		AudioMgr.play_sfx("sfx_pilot_eject")
		_spawn_3d_ring(t_rig.get_center_world_pos() + Vector3(0, 0.8, 0), Color("#E6B84C"), 1.4)
		await _show_cut_banner(target, "PILOT EJECTED!  INTACT FRAME READY FOR SALVAGE!", Color("#E6B84C"))
		await _wait(0.95)

	if bool(res.get("target_destroyed", false)):
		AudioMgr.play_sfx("sfx_mech_explode")
		t_rig.play_collapse_ko(0.45 / _speed())
		_spawn_3d_explosion(t_rig.get_center_world_pos(), 1.85)
		_spawn_3d_debris(t_rig.get_center_world_pos(), Color("#FB923C"), 14)
		_cam_shake_amp = 0.26
		await _wait(0.32)
		_spawn_3d_explosion(t_rig.get_center_world_pos() + Vector3(0, 0.3, 0), 2.45)
		_spawn_3d_debris(t_rig.get_center_world_pos(), Color("#64748B"), 10)
		_cam_shake_amp = 0.28
		t_rig.visible = false
		await _wait(0.68)


func _flash_fx_light(pos: Vector3, col: Color, energy: float = 4.0, dur: float = 0.18) -> void:
	if _fx_light == null:
		return
	_fx_light.position = pos + Vector3(0, 0.25, 0)
	_fx_light.light_color = col
	_fx_light.light_energy = energy
	var tw := create_tween()
	tw.tween_property(_fx_light, "light_energy", 0.0, dur / _speed())


func _spawn_3d_muzzle_flash(pos: Vector3, weapon: WeaponData) -> void:
	# Multi-petal 3D star muzzle flare + dynamic OmniLight flash!
	var col := Color("#6FFFE9") if (weapon.family == WeaponData.Family.RAIL or weapon.family == WeaponData.Family.EMP) else (Color("#E879F9") if weapon.sfx_fire == "sfx_wpn_plasma_invader" else Color("#FEF08A"))
	_flash_fx_light(pos, col, 3.8, 0.12)
	var holder := Node3D.new()
	holder.position = pos
	_vfx_3d_root.add_child(holder)
	var m_core := StandardMaterial3D.new()
	m_core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m_core.albedo_color = Color("#FFFFFF")
	var m_petal := StandardMaterial3D.new()
	m_petal.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m_petal.albedo_color = col
	var core := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.18; s.height = 0.36; s.radial_segments = 6; s.rings = 3
	core.mesh = s; core.material_override = m_core
	holder.add_child(core)
	for rot_z in [0.0, 60.0, 120.0]:
		var petal := MeshInstance3D.new()
		var pb := BoxMesh.new()
		pb.size = Vector3(0.56, 0.09, 0.12)
		petal.mesh = pb; petal.material_override = m_petal
		petal.rotation_degrees = Vector3(0.0, _rng.randf_range(0, 45), rot_z)
		holder.add_child(petal)
	var tw := create_tween()
	tw.tween_property(holder, "scale", Vector3(1.65, 1.65, 1.65), 0.075 / _speed())
	tw.finished.connect(holder.queue_free)


func _spawn_3d_shell_casing(pos: Vector3, side_dir: Vector3) -> void:
	# Spinning golden brass shell casing ejecting out the side of Wanzer rifles!
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.028; c.bottom_radius = 0.028; c.height = 0.09; c.radial_segments = 6
	mi.mesh = c
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("#FACC15")
	mi.material_override = m
	mi.position = pos
	_vfx_3d_root.add_child(mi)
	var out_v := side_dir.normalized() * _rng.randf_range(0.55, 0.95)
	var peak := pos + out_v * 0.5 + Vector3(0, 0.45, 0)
	var land := pos + out_v + Vector3(0, -0.55, 0)
	var dur := 0.34 / _speed()
	var tw := create_tween()
	tw.tween_property(mi, "position", peak, dur * 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(mi, "rotation_degrees", Vector3(420, 310, 190), dur)
	tw.tween_property(mi, "position", land, dur * 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.finished.connect(mi.queue_free)


func _spawn_3d_rail_charge(pos: Vector3) -> void:
	# Converging cyan energy rings around the Railgun barrel during aiming windup!
	_flash_fx_light(pos, Color("#38BDF8"), 3.2, 0.34)
	for k in range(2):
		var mi := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.48; c.bottom_radius = 0.48; c.height = 0.08; c.radial_segments = 8
		mi.mesh = c
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(0.44, 1.0, 0.92, 0.80)
		mi.material_override = m
		mi.position = pos
		mi.rotation_degrees = Vector3(90, float(k) * 45.0, 0)
		_vfx_3d_root.add_child(mi)
		var tw := create_tween()
		tw.tween_property(mi, "scale", Vector3(0.15, 0.15, 0.15), (0.34 - float(k) * 0.08) / _speed())
		tw.parallel().tween_property(m, "albedo_color:a", 0.0, 0.34 / _speed())
		tw.finished.connect(mi.queue_free)


func _spawn_3d_rail_beam(from_p: Vector3, to_p: Vector3) -> void:
	# Blinding dual-core full-length 3D Railgun accelerator beam + concentric Mach shockwave rings!
	var span := from_p.distance_to(to_p)
	if span < 0.05:
		return
	var mid := (from_p + to_p) * 0.5
	var holder := Node3D.new()
	holder.position = mid
	_vfx_3d_root.add_child(holder)
	holder.look_at(to_p, Vector3.UP)

	var core_mi := MeshInstance3D.new()
	var cb := BoxMesh.new()
	cb.size = Vector3(0.09, 0.09, span)
	core_mi.mesh = cb
	var cm := StandardMaterial3D.new()
	cm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cm.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	core_mi.material_override = cm
	holder.add_child(core_mi)

	var glow_mi := MeshInstance3D.new()
	var gb := BoxMesh.new()
	gb.size = Vector3(0.24, 0.24, span)
	glow_mi.mesh = gb
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.albedo_color = Color(0.22, 0.95, 0.98, 0.65)
	glow_mi.material_override = gm
	holder.add_child(glow_mi)

	var dur := 0.24 / _speed()
	var tw := create_tween()
	tw.tween_property(glow_mi, "scale", Vector3(2.2, 2.2, 1.0), dur)
	tw.parallel().tween_property(gm, "albedo_color:a", 0.0, dur)
	tw.parallel().tween_property(cm, "albedo_color:a", 0.0, dur)
	tw.finished.connect(holder.queue_free)

	for t_frac in [0.25, 0.55, 0.85]:
		_spawn_3d_ring(from_p.lerp(to_p, t_frac), Color("#6FFFE9"), 0.72)


func _spawn_3d_emp_arc(from_p: Vector3, to_p: Vector3) -> void:
	# Crackling jagged 3D electric lightning arc chaining from Petir emitter to target!
	var segs := 6
	var prev := from_p
	for s_idx in range(1, segs + 1):
		var frac := float(s_idx) / float(segs)
		var nxt := from_p.lerp(to_p, frac)
		if s_idx < segs:
			nxt += Vector3(_rng.randf_range(-0.32, 0.32), _rng.randf_range(-0.24, 0.34), _rng.randf_range(-0.32, 0.32))
		var dist := prev.distance_to(nxt)
		if dist > 0.02:
			var mi := MeshInstance3D.new()
			var b := BoxMesh.new()
			b.size = Vector3(0.06, 0.06, dist)
			mi.mesh = b
			var m := StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color("#A5F3FC") if s_idx % 2 == 0 else Color("#38BDF8")
			mi.material_override = m
			mi.position = (prev + nxt) * 0.5
			_vfx_3d_root.add_child(mi)
			mi.look_at(nxt, Vector3.UP)
			var tw := create_tween()
			tw.tween_property(m, "albedo_color:a", 0.0, 0.24 / _speed())
			tw.finished.connect(mi.queue_free)
		prev = nxt


func _spawn_3d_missile_salvo(from_p: Vector3, to_p: Vector3) -> void:
	# Multi-warhead arching missile salvo with trailing 3D white-gray smoke puffs!
	var travel := 0.22 / _speed()
	var main_tw: Tween = null
	for k in range(2):
		var mi := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.04; c.bottom_radius = 0.07; c.height = 0.36; c.radial_segments = 6
		mi.mesh = c
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color("#FEF08A") if k == 0 else Color("#FB923C")
		mi.material_override = m
		mi.position = from_p + Vector3(0.0, float(k) * 0.14, 0.0)
		_vfx_3d_root.add_child(mi)
		var side_off := Vector3((0.45 if k == 0 else -0.45), 1.35 + float(k) * 0.25, 0.0)
		var apex := (from_p + to_p) * 0.5 + side_off
		_spawn_3d_smoke_puff(from_p, Color("#CBD5E1"), 0.65)
		_spawn_3d_smoke_puff(from_p.lerp(apex, 0.6), Color("#CBD5E1"), 0.55)
		_spawn_3d_smoke_puff(apex, Color("#94A3B8"), 0.60)
		var tw := create_tween()
		tw.tween_property(mi, "position", apex, travel * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(mi, "position", to_p, travel * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.finished.connect(mi.queue_free)
		if k == 0:
			main_tw = tw
	if main_tw != null:
		await main_tw.finished


func _spawn_3d_projectile(from_p: Vector3, to_p: Vector3, weapon: WeaponData) -> void:
	var is_plasma := (weapon.sfx_fire == "sfx_wpn_plasma_invader")
	var mi := MeshInstance3D.new()
	if is_plasma:
		var s := SphereMesh.new()
		s.radius = 0.16; s.height = 0.32; s.radial_segments = 8; s.rings = 4
		mi.mesh = s
	else:
		var b := BoxMesh.new()
		b.size = Vector3(0.07, 0.07, 0.72)
		mi.mesh = b
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("#E879F9") if is_plasma else Color("#FEF08A")
	mi.material_override = m
	mi.position = from_p
	_vfx_3d_root.add_child(mi)
	if (to_p - from_p).length() > 0.05:
		mi.look_at(to_p, Vector3.UP)
	var travel := 0.10 / _speed()
	var tw := create_tween()
	tw.tween_property(mi, "position", to_p, travel)
	await tw.finished
	if is_instance_valid(mi):
		mi.queue_free()


func _spawn_3d_keris_arc(pos: Vector3, from_pos: Vector3) -> void:
	# Sweeping curved cyan-gold Malay Vibro-Keris crescent energy ribbon + impact cross flash!
	var holder := Node3D.new()
	holder.position = pos
	_vfx_3d_root.add_child(holder)
	if pos.distance_to(from_pos) > 0.05:
		holder.look_at(from_pos, Vector3.UP)
	var m_cyan := StandardMaterial3D.new()
	m_cyan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m_cyan.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_cyan.albedo_color = Color(0.44, 1.0, 0.92, 0.95)
	var m_gold := StandardMaterial3D.new()
	m_gold.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m_gold.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_gold.albedo_color = Color(1.0, 0.90, 0.45, 0.90)
	for seg in range(5):
		var ang := deg_to_rad(-60.0 + float(seg) * 30.0)
		var seg_mi := MeshInstance3D.new()
		var sb := BoxMesh.new()
		sb.size = Vector3(0.42, 0.09, 0.16)
		seg_mi.mesh = sb
		seg_mi.material_override = m_cyan if seg % 2 == 0 else m_gold
		seg_mi.position = Vector3(sin(ang) * 0.72, cos(ang) * 0.36 - 0.12, 0.15)
		seg_mi.rotation_degrees = Vector3(0, 0, -rad_to_deg(ang) * 0.8 - 22.0)
		holder.add_child(seg_mi)
	var dur := 0.22 / _speed()
	var tw := create_tween()
	tw.tween_property(holder, "rotation:z", -1.15, dur).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(holder, "scale", Vector3(1.55, 1.55, 1.55), dur)
	tw.parallel().tween_property(m_cyan, "albedo_color:a", 0.0, dur)
	tw.parallel().tween_property(m_gold, "albedo_color:a", 0.0, dur)
	tw.finished.connect(holder.queue_free)


func _spawn_3d_smoke_puff(pos: Vector3, col: Color, scale_mult: float = 1.0) -> void:
	# Lingering rising PS1 smoke cloud for missile trails, boost-dashes, and armor impacts!
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.24 * scale_mult; s.height = s.radius * 2.0; s.radial_segments = 6; s.rings = 3
	mi.mesh = s
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(col.r, col.g, col.b, 0.68)
	mi.material_override = m
	mi.position = pos
	_vfx_3d_root.add_child(mi)
	var dur := 0.55 / _speed()
	var tw := create_tween()
	tw.tween_property(mi, "position", pos + Vector3(_rng.randf_range(-0.2, 0.2), 0.75 * scale_mult, _rng.randf_range(-0.2, 0.2)), dur)
	tw.parallel().tween_property(mi, "scale", Vector3(2.0, 2.0, 2.0), dur)
	tw.parallel().tween_property(m, "albedo_color:a", 0.0, dur)
	tw.finished.connect(mi.queue_free)


func _spawn_3d_debris(pos: Vector3, col: Color, count: int = 6) -> void:
	# Tumbling low-poly PS1 armor shards & glowing impact sparks flying off hits/part breaks!
	for i in range(count):
		var mi := MeshInstance3D.new()
		var b := BoxMesh.new()
		var sz := _rng.randf_range(0.05, 0.13)
		b.size = Vector3(sz, sz * 0.7, sz * 1.4)
		mi.mesh = b
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = col if i % 2 == 0 else Color("#334155")
		mi.material_override = m
		mi.position = pos
		_vfx_3d_root.add_child(mi)
		var burst_dir := Vector3(_rng.randf_range(-1.1, 1.1), _rng.randf_range(0.45, 1.45), _rng.randf_range(-1.1, 1.1))
		var end_pos := pos + burst_dir * Vector3(1.1, -0.35, 1.1)
		var peak_pos := pos + burst_dir * 0.55
		var dur := _rng.randf_range(0.32, 0.52) / _speed()
		var tw := create_tween()
		tw.tween_property(mi, "position", peak_pos, dur * 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(mi, "rotation_degrees", Vector3(360, 270, 180), dur)
		tw.tween_property(mi, "position", end_pos, dur * 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(mi, "scale", Vector3(0.1, 0.1, 0.1), dur * 0.55)
		tw.finished.connect(mi.queue_free)


func _spawn_3d_slash(pos: Vector3) -> void:
	_spawn_3d_keris_arc(pos, pos + Vector3(0, 0, 1))


func _spawn_3d_explosion(pos: Vector3, scale_mult: float = 1.0, tint: Color = Color("#FB923C")) -> void:
	# Gritty PS1 multi-puff fireball + shockwave core + dark smoke burst!
	var colors := [Color("#FEF08A"), tint, tint.darkened(0.22), Color("#334155")]
	for i in range(4):
		var mi := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = (0.28 + float(i) * 0.08) * scale_mult
		s.height = s.radius * 2.0
		s.radial_segments = 6
		s.rings = 3
		mi.mesh = s
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = colors[i]
		mi.material_override = m
		mi.position = pos + Vector3(_rng.randf_range(-0.24, 0.24), _rng.randf_range(-0.12, 0.30), _rng.randf_range(-0.24, 0.24)) * scale_mult
		_vfx_3d_root.add_child(mi)
		var tw := create_tween()
		tw.tween_property(mi, "scale", Vector3(2.2, 2.2, 2.2), (0.24 + float(i) * 0.07) / _speed())
		tw.parallel().tween_property(m, "albedo_color:a", 0.0, (0.24 + float(i) * 0.07) / _speed())
		tw.finished.connect(mi.queue_free)


func _spawn_3d_ring(pos: Vector3, col: Color, scale_mult: float) -> void:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.65 * scale_mult; c.bottom_radius = 0.65 * scale_mult; c.height = 0.14; c.radial_segments = 8
	mi.mesh = c
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(col.r, col.g, col.b, 0.72)
	mi.material_override = m
	mi.position = pos
	_vfx_3d_root.add_child(mi)
	var tw := create_tween()
	tw.tween_property(mi, "scale", Vector3(1.8, 0.4, 1.8), 0.24 / _speed())
	tw.parallel().tween_property(m, "albedo_color:a", 0.0, 0.24 / _speed())
	tw.finished.connect(mi.queue_free)


func _show_cut_banner(unit: MechUnit, msg: String, col: Color) -> void:
	_cut_banner_bg.visible = true
	_cut_banner_lbl.text = "%s // %s" % [unit.callsign, msg]
	_cut_banner_lbl.add_theme_color_override("font_color", col)
	if ResourceLoader.exists(unit.portrait_path):
		_cut_banner_portrait.texture = load(unit.portrait_path)


func _add_stacked_popup(pos: Vector2, text: String, col: Color, fsize: int = 16) -> void:
	_stacked_popups.append({
		"pos": Vector2(clampf(pos.x, 40.0, 560.0), clampf(pos.y, 48.0, 340.0)),
		"text": text, "col": col, "age": 0.0, "ttl": 1.15, "size": fsize
	})


func _draw_cutaway_bars() -> void:
	if _cut_left_u != null:
		UiTheme.draw_fm3_part_stack(_cutaway_bars, Vector2(76, 18), _cut_left_u, false, _left_disp_hp, _left_trail_hp)
	if _cut_right_u != null:
		UiTheme.draw_fm3_part_stack(_cutaway_bars, Vector2(348, 18), _cut_right_u, true, _right_disp_hp, _right_trail_hp)


func _draw_cutaway_popups() -> void:
	var f := UiTheme.get_font()
	for p in _stacked_popups:
		var alpha := clampf(1.0 - maxf(0.0, float(p["age"]) - 0.80) / 0.35, 0.0, 1.0)
		var pos: Vector2 = p["pos"]
		var txt: String = p["text"]
		var sz: int = int(p["size"])
		var col: Color = p["col"]
		col.a = alpha
		var blk := Color(0.0, 0.0, 0.0, alpha)
		# Crisp 2px all-around PS1 black outline around bold white damage numbers (FM3 Images 2 & 6!)
		for ox in [-2, 0, 2]:
			for oy in [-2, 0, 2]:
				if ox != 0 or oy != 0:
					_cutaway_popups.draw_string(f, pos + Vector2(ox, oy), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, blk)
		_cutaway_popups.draw_string(f, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)


func _speed() -> float:
	var base := 2.0 if String(SaveMgr.settings.get("cutaway_mode", "FULL")) == "FAST" else 1.0
	return maxf(base, 2.0 if Input.is_action_pressed("btn_a") else base)


func _wait(sec: float) -> void:
	if _cut_skip:
		return
	await get_tree().create_timer(sec / _speed()).timeout
