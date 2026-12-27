class_name BattleStage3D
extends CanvasLayer
## Gritty 1999 PS1 Low-Poly 3D Isometric Tactical Battlefield + Dynamic Over-the-Shoulder 3D Cutaway.
## Runs at native 640x480 with nearest-filtered 64x64 textures & Mali-G31 60 FPS budget.

const TILE_SIZE: float = 1.6
const ELEV_STEP: float = 0.55
const CUTAWAY_ANGLES: Array[String] = [
	"OVER-SHOULDER L",
	"OVER-SHOULDER R",
	"LOW HERO",
	"HIGH TACTICAL",
	"SIDE DUEL",
	"REVERSE IMPACT",
]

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
var _weather_3d_root: Node3D
var _crater_root: Node3D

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
var _cut_cam_badge_bg: ColorRect
var _cut_cam_badge: Label
var _cut_prompt: PromptBar

var _grid: TacticalGrid = null
var _units_ref: Array[MechUnit] = []
var _rigs: Dictionary = {}              # unit_id -> MechRig3D
var _tile_overlays: Dictionary = {}     # Vector2i -> MeshInstance3D
var _cursor_mesh: MeshInstance3D = null
var _cursor_inner: MeshInstance3D = null
var _pipeline_meshes: Dictionary = {}   # Vector2i -> Node3D
var _pillar_entries: Array[Dictionary] = []  # [{tile: Vector2i, world: Vector3, mat: StandardMaterial3D}]
var _animated_landmarks: Array[Dictionary] = []  # [{node: Node3D, kind: String, phase: float}]
var _weather_particles: Array[Dictionary] = []   # [{node: MeshInstance3D, vel: Vector3, phase: float}]
var _weather_3d_mode: String = "CLEAR"
var _tile_hl_tex: ImageTexture = null
var _scorch_tex: ImageTexture = null
var _crater_tiles: Dictionary = {}               # Vector2i -> MeshInstance3D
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
var _cut_cam_target_pos: Vector3 = Vector3.ZERO
var _cut_cam_target_look: Vector3 = Vector3.ZERO
var _cut_cam_target_fov: float = 42.0
var _cut_actor: MechUnit = null
var _cut_target: MechUnit = null
var _cut_weapon_fam: int = -1
var _cut_angle_idx: int = -1
var _cut_zoom_mult: float = 1.0
var _cut_badge_ttl: float = 0.0
var _map_zoom_cur: float = 1.0
var _dmg_smoke_acc: float = 0.0
var _flyover_active: bool = false
var _flyover_skip: bool = false
var _victory_orbit: bool = false
var _victory_center: Vector3 = Vector3(8.8, 0.8, 8.8)
var _victory_angle: float = 0.65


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
	fill.rotation_degrees = Vector3(-22.0, -142.0, 0.0)
	fill.light_color = Color("#7DD3FC")
	fill.light_energy = 0.65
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
	_crater_root = Node3D.new()
	_world.add_child(_crater_root)
	_overlay_3d_root = Node3D.new()
	_world.add_child(_overlay_3d_root)
	_units_root = Node3D.new()
	_world.add_child(_units_root)
	_vfx_3d_root = Node3D.new()
	_world.add_child(_vfx_3d_root)
	_weather_3d_root = Node3D.new()
	_world.add_child(_weather_3d_root)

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

	# Subtle top-right dynamic Camera Angle & Zoom indicator pill during combat cutaways
	_cut_cam_badge_bg = ColorRect.new()
	_cut_cam_badge_bg.color = Color(0.05, 0.08, 0.14, 0.78)
	_cut_cam_badge_bg.position = Vector2(408, 50)
	_cut_cam_badge_bg.size = Vector2(222, 20)
	_cut_cam_badge_bg.visible = false
	root.add_child(_cut_cam_badge_bg)
	_cut_cam_badge = _make_lbl(Vector2(6, 2), Vector2(210, 16), Color("#A5F3FC"), 9)
	_cut_cam_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_cut_cam_badge_bg.add_child(_cut_cam_badge)

	_cut_prompt = PromptBar.new()
	_cut_prompt.position = Vector2(0, 456)
	_cut_prompt.size = Vector2(640, 24)
	_cut_prompt.text = "[HOLD A] 2x   [X] Angle   [L2/R2] Zoom   [Y] Skip"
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
	if _flyover_active and (event.is_action_pressed("btn_a") or event.is_action_pressed("btn_b") or event.is_action_pressed("btn_start")):
		_flyover_skip = true
		get_viewport().set_input_as_handled()
		return
	if not _in_cutaway:
		return
	if event.is_action_pressed("btn_y"):
		_cut_skip = true
	elif event.is_action_pressed("btn_x"):
		cycle_cutaway_angle()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("cam_rot_r") or event.is_action_pressed("ui_up"):
		adjust_cutaway_zoom(-0.14)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("cam_rot_l") or event.is_action_pressed("ui_down"):
		adjust_cutaway_zoom(0.14)
		get_viewport().set_input_as_handled()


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
	for c in _crater_root.get_children():
		c.queue_free()
	for c in _overlay_3d_root.get_children():
		c.queue_free()
	for c in _weather_3d_root.get_children():
		c.queue_free()
	_tile_overlays.clear()
	_pipeline_meshes.clear()
	_pillar_entries.clear()
	_animated_landmarks.clear()
	_weather_particles.clear()
	_crater_tiles.clear()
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

	# Build iconic 3D Brunei Darussalam landmarks & true 3D weather particles!
	_build_horizon_props(_grid.district)
	_build_3d_weather(_grid.district, _grid.weather)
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
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = 0.72
	env.fog_enabled = true
	env.fog_density = 0.012

	var sky_file := "tex_sky_brunei_muara.png"
	match district:
		"TUTONG":
			sky_file = "tex_sky_tutong.png"
			env.background_color = Color("#1B2D34")
			env.ambient_light_color = Color("#86A8A2")
			env.fog_light_color = Color("#4B7375")
			env.fog_density = 0.019 if weather == "MIST" else 0.013
			_sun.light_color = Color("#E6F4EC")
		"BELAIT":
			sky_file = "tex_sky_belait.png"
			env.background_color = Color("#1C1D28")
			env.ambient_light_color = Color("#A8AEBE")
			env.fog_light_color = Color("#5A3E42")
			_sun.light_color = Color("#FFD6A5")
		"TEMBURONG":
			sky_file = "tex_sky_temburong.png"
			env.background_color = Color("#12241E")
			env.ambient_light_color = Color("#86C29E")
			env.fog_light_color = Color("#2C5846")
			env.fog_density = 0.016
			_sun.light_color = Color("#D6F5DE")
		_: # BRUNEI_MUARA (Golden equatorial dusk panoramic sky over Kampong Ayer & Bandar Seri Begawan!)
			sky_file = "tex_sky_brunei_muara.png"
			env.background_color = Color("#162234")
			env.ambient_light_color = Color("#94AEC8")
			env.fog_light_color = Color("#485068")
			_sun.light_color = Color("#FFE4BE")

	var sky_path := "res://assets/textures_3d/" + sky_file
	if ResourceLoader.exists(sky_path):
		var pmat := PanoramaSkyMaterial.new()
		pmat.panorama = load(sky_path)
		pmat.filter = false
		var sky := Sky.new()
		sky.sky_material = pmat
		env.background_mode = Environment.BG_SKY
		env.sky = sky
		env.fog_sky_affect = 0.25
	else:
		env.background_mode = Environment.BG_COLOR


func _build_horizon_props(district: String) -> void:
	# Authentic Iconic Brunei Darussalam 3D Landmarks framing North & West skyline edges (Mali-G31 low-poly!)
	var ivory_mat := StandardMaterial3D.new()
	ivory_mat.albedo_color = Color("#ECEFF4")
	ivory_mat.roughness = 0.62
	var dark_bldg := _tile_mat("hz_bldg", "tex_bridge_concrete", Color("#334155"), 0.90)
	var steel_mat := _tile_mat("hz_steel", "tex_steel_offshore", Color("#64748B"), 0.65)
	var wood_mat := _tile_mat("hz_wood", "tex_stilt_wood", Color("#8B5A3C"), 0.88)
	var roof_red := _tile_mat("hz_roof", "tex_stilt_wood", Color("#9A3412"), 0.85)
	var gold_dome := _tile_mat("hz_gold", "tex_pillar_gold", Color("#F3CA52"), 0.35, Color("#E6B84C"), 0.28)
	var solar_mat := _tile_mat("hz_solar", "tex_rooftop_solar", Color("#38BDF8"), 0.35, Color("#0284C7"), 0.18)
	var cyan_cable := _tile_mat("hz_cable", "tex_relay_pad", Color("#6FFFE9"), 0.30, Color("#22D3EE"), 0.65)
	var foliage := _tile_mat("hz_tree", "tex_canopy_bridge", Color("#2D6A4F"), 0.90)
	var foliage_hi := _tile_mat("hz_tree_hi", "tex_canopy_bridge", Color("#40916C"), 0.88)
	var window_glow := _tile_mat("hz_win", "tex_relay_pad", Color("#FEF08A"), 0.20, Color("#F59E0B"), 0.95)

	match district:
		"BRUNEI_MUARA":
			# 1. Omar Ali Saifuddien (SOAS) Mosque Golden Dome & Minarets on North-West lagoon edge!
			var mq := Node3D.new()
			mq.position = Vector3(5.6, 0.0, -4.8)
			_map_root.add_child(mq)
			_add_prop_box(mq, Vector3(6.2, 2.2, 4.4), Vector3(0, 1.1, 0), ivory_mat)
			_add_prop_box(mq, Vector3(5.0, 0.6, 3.4), Vector3(0, 2.5, 0), ivory_mat)
			_add_prop_box(mq, Vector3(4.6, 0.25, 0.12), Vector3(0, 1.35, 2.22), window_glow)
			# Golden main dome + finial spire
			_add_prop_sphere(mq, 1.75, 2.25, Vector3(0, 3.6, 0), gold_dome, 10)
			_add_prop_cyl(mq, 0.04, 0.12, 1.25, Vector3(0, 5.1, 0), gold_dome, 6)
			# Iconic tall Western marble minaret + golden cupola
			_add_prop_cyl(mq, 0.38, 0.48, 5.8, Vector3(-3.8, 2.9, 0.4), ivory_mat, 8)
			_add_prop_sphere(mq, 0.46, 0.65, Vector3(-3.8, 6.0, 0.4), gold_dome, 8)
			# Twin smaller corner cupolas
			for cx in [-2.4, 2.4]:
				_add_prop_cyl(mq, 0.26, 0.30, 1.2, Vector3(cx, 2.8, 1.6), ivory_mat, 6)
				_add_prop_sphere(mq, 0.32, 0.42, Vector3(cx, 3.5, 1.6), gold_dome, 6)
			# Ceremonial Royal Barge (Mahligai) moored beside the mosque lagoon!
			_add_prop_box(mq, Vector3(2.2, 0.45, 0.9), Vector3(4.4, 0.22, 1.2), ivory_mat)
			_add_prop_box(mq, Vector3(1.1, 0.55, 0.7), Vector3(4.4, 0.65, 1.2), gold_dome)

			# 2. Sultan Haji Omar 'Ali Saifuddien (SOAS) Suspension Bridge Twin Cable Towers (North-East!)
			for px in [14.2, 20.6]:
				var py := Node3D.new()
				py.position = Vector3(px, 0.0, -4.4)
				_map_root.add_child(py)
				_add_prop_box(py, Vector3(0.42, 6.4, 0.46), Vector3(-0.75, 3.2, 0), ivory_mat, Vector3(0, 0, -9))
				_add_prop_box(py, Vector3(0.42, 6.4, 0.46), Vector3(0.75, 3.2, 0), ivory_mat, Vector3(0, 0, 9))
				_add_prop_box(py, Vector3(1.6, 0.32, 0.42), Vector3(0, 2.4, 0), ivory_mat)
				_add_prop_box(py, Vector3(0.55, 0.45, 0.50), Vector3(0, 6.2, 0), gold_dome)
				# Glowing cyan cable stays fanning out to the bridge deck
				for side in [-1.0, 1.0]:
					for c_i in range(3):
						_add_prop_box(py, Vector3(0.06, 4.4 + float(c_i) * 0.6, 0.06), Vector3(side * (1.2 + float(c_i) * 0.7), 3.1, 0), cyan_cable, Vector3(0, 0, side * (22 + c_i * 8)))
			_add_prop_box(_map_root, Vector3(11.0, 0.28, 1.2), Vector3(17.4, 1.35, -4.4), steel_mat)

			# 3. Kampong Ayer Stilted Water-Village Houses on West Bank!
			for hz in [2.5, 7.5, 12.8]:
				var kh := Node3D.new()
				kh.position = Vector3(-4.4, 0.0, hz)
				_map_root.add_child(kh)
				_add_prop_box(kh, Vector3(2.4, 0.18, 2.6), Vector3(0, 0.9, 0), wood_mat)
				_add_prop_box(kh, Vector3(2.0, 1.2, 2.2), Vector3(0, 1.6, 0), wood_mat)
				_add_prop_box(kh, Vector3(2.5, 0.55, 2.7), Vector3(0, 2.45, 0), roof_red)
				_add_prop_box(kh, Vector3(0.10, 0.42, 1.3), Vector3(1.02, 1.65, 0), window_glow)

			# 4. Istana Nurul Iman Golden Sweeping-Roof Royal Palace (South-West Hilltop!)
			var ist := Node3D.new()
			ist.position = Vector3(-4.8, 0.0, 15.6)
			_map_root.add_child(ist)
			_add_prop_box(ist, Vector3(3.6, 1.8, 6.8), Vector3(0, 0.9, 0), ivory_mat)
			_add_prop_box(ist, Vector3(3.0, 0.5, 5.8), Vector3(0, 2.0, 0), ivory_mat)
			_add_prop_box(ist, Vector3(0.16, 0.45, 5.2), Vector3(1.82, 1.0, 0), window_glow)
			# Iconic curved golden Malay saddle roof wings + central dome
			_add_prop_box(ist, Vector3(4.2, 0.45, 3.6), Vector3(0, 2.7, -1.6), gold_dome, Vector3(-16, 0, 0))
			_add_prop_box(ist, Vector3(4.2, 0.45, 3.6), Vector3(0, 2.7, 1.6), gold_dome, Vector3(16, 0, 0))
			_add_prop_sphere(ist, 1.05, 1.35, Vector3(0, 3.1, 0), gold_dome, 8)

			# 5. Jame' Asr Hassanil Bolkiah Mosque Multi-Dome Skyline (East Edge!)
			var ja := Node3D.new()
			ja.position = Vector3(20.6, 0.0, 5.2)
			_map_root.add_child(ja)
			_add_prop_box(ja, Vector3(4.4, 2.0, 6.4), Vector3(0, 1.0, 0), ivory_mat)
			_add_prop_box(ja, Vector3(0.14, 0.35, 5.2), Vector3(-2.22, 1.15, 0), cyan_cable)
			_add_prop_sphere(ja, 1.45, 1.85, Vector3(0, 2.9, 0), gold_dome, 8)
			for dz in [-2.2, 2.2]:
				_add_prop_sphere(ja, 0.72, 0.95, Vector3(0, 2.55, dz), gold_dome, 6)
				_add_prop_cyl(ja, 0.28, 0.34, 4.8, Vector3(-1.8, 2.4, dz * 1.35), ivory_mat, 6)
				_add_prop_sphere(ja, 0.36, 0.52, Vector3(-1.8, 4.9, dz * 1.35), gold_dome, 6)

			# 6. Animated Living Brunei: Gliding Kampong Ayer Perahu Tambang Water Taxis!
			for ti in range(2):
				var taxi := Node3D.new()
				taxi.position = Vector3(4.0 + float(ti) * 8.0, 0.10, -2.0 if ti == 0 else 19.6)
				_map_root.add_child(taxi)
				_add_prop_box(taxi, Vector3(1.65, 0.24, 0.58), Vector3(0, 0.12, 0), wood_mat)
				_add_prop_box(taxi, Vector3(0.95, 0.32, 0.54), Vector3(-0.08, 0.38, 0), gold_dome)
				_add_prop_box(taxi, Vector3(0.14, 0.14, 0.14), Vector3(0.76, 0.26, 0), window_glow)
				_animated_landmarks.append({
					"node": taxi, "kind": "taxi", "phase": float(ti) * 3.1,
					"base_z": -2.0 if ti == 0 else 19.6, "dir": 1.0 if ti == 0 else -1.0
				})

			# 6. Mercu Dirgahayu 60 Golden Waterfront Monument Arch (South-East Promenade!)
			var md := Node3D.new()
			md.position = Vector3(20.4, 0.0, 13.8)
			_map_root.add_child(md)
			_add_prop_box(md, Vector3(2.8, 0.45, 2.8), Vector3(0, 0.22, 0), ivory_mat)
			_add_prop_cyl(md, 0.45, 0.55, 4.2, Vector3(0, 2.3, -0.6), gold_dome, 8)
			_add_prop_cyl(md, 0.45, 0.55, 3.6, Vector3(0, 2.0, 0.6), gold_dome, 8)
			_add_prop_box(md, Vector3(0.55, 0.55, 1.9), Vector3(0, 4.2, 0), gold_dome)

		"BELAIT":
			# 1. Seria Animated "Nodding Donkey" Oil Pumpjacks along North & West shoreline!
			var pj_positions: Array[Vector3] = [Vector3(2.6, 0.0, -4.6), Vector3(-4.6, 0.0, 5.8)]
			for p_idx in range(pj_positions.size()):
				var p_pos: Vector3 = pj_positions[p_idx]
				var pj := Node3D.new()
				pj.position = p_pos
				if p_idx == 1:
					pj.rotation_degrees.y = 90.0
				_map_root.add_child(pj)
				_add_prop_box(pj, Vector3(3.2, 0.45, 1.8), Vector3(0, 0.22, 0), steel_mat)
				_add_prop_box(pj, Vector3(0.32, 3.0, 0.32), Vector3(-0.3, 1.7, -0.45), steel_mat, Vector3(0, 0, -10))
				_add_prop_box(pj, Vector3(0.32, 3.0, 0.32), Vector3(0.3, 1.7, -0.45), steel_mat, Vector3(0, 0, 10))
				var beam := Node3D.new()
				beam.position = Vector3(0, 3.1, 0)
				pj.add_child(beam)
				_add_prop_box(beam, Vector3(3.6, 0.32, 0.36), Vector3(0, 0, 0), gold_dome)
				_add_prop_box(beam, Vector3(0.55, 1.15, 0.46), Vector3(1.75, -0.18, 0), roof_red)
				_animated_landmarks.append({"node": beam, "kind": "pumpjack", "phase": float(p_idx) * 2.1})

			# 2. Seria Billionth Barrel Monument (Iconic Arching Golden-Cream Ribs on North Seafront!)
			var bbm := Node3D.new()
			bbm.position = Vector3(10.6, 0.0, -4.5)
			_map_root.add_child(bbm)
			_add_prop_cyl(bbm, 2.8, 3.1, 0.45, Vector3(0, 0.22, 0), ivory_mat, 10)
			for ang_i in range(6):
				var a := float(ang_i) * (TAU / 6.0)
				var rib := Node3D.new()
				rib.rotation.y = a
				bbm.add_child(rib)
				_add_prop_box(rib, Vector3(0.28, 3.8, 0.36), Vector3(1.65, 2.0, 0), ivory_mat, Vector3(0, 0, 22))
				_add_prop_box(rib, Vector3(0.24, 1.8, 0.30), Vector3(0.65, 4.1, 0), gold_dome, Vector3(0, 0, 54))
			_add_prop_cyl(bbm, 0.48, 0.62, 2.2, Vector3(0, 1.5, 0), gold_dome, 8)
			_add_prop_sphere(bbm, 0.56, 0.72, Vector3(0, 4.65, 0), gold_dome, 8)

			# 3. Champion-IX Offshore Flare Stack Derrick + Flickering Gas Flame + LNG Spheres!
			var fl := Node3D.new()
			fl.position = Vector3(17.8, 0.0, -4.2)
			_map_root.add_child(fl)
			_add_prop_cyl(fl, 0.24, 0.58, 6.2, Vector3(0, 3.1, 0), steel_mat, 6)
			var flame_mat := StandardMaterial3D.new()
			flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			flame_mat.albedo_color = Color("#FB923C")
			var flame := _add_prop_sphere(fl, 0.58, 1.25, Vector3(0, 6.55, 0), flame_mat, 6)
			_animated_landmarks.append({"node": flame, "kind": "flare", "phase": 0.0})
			# Add a 2nd animated pumpjack on South-West so Belait always has 3 pumpjacks + flare (4 animated props!)
			var pj3 := Node3D.new()
			pj3.position = Vector3(24.2, 0.0, 4.5)
			_map_root.add_child(pj3)
			_add_prop_box(pj3, Vector3(3.2, 0.45, 1.8), Vector3(0, 0.22, 0), steel_mat)
			_add_prop_box(pj3, Vector3(0.32, 3.0, 0.32), Vector3(-0.3, 1.7, -0.45), steel_mat, Vector3(0, 0, -10))
			_add_prop_box(pj3, Vector3(0.32, 3.0, 0.32), Vector3(0.3, 1.7, -0.45), steel_mat, Vector3(0, 0, 10))
			var beam3 := Node3D.new()
			beam3.position = Vector3(0, 3.1, 0)
			pj3.add_child(beam3)
			_add_prop_box(beam3, Vector3(3.6, 0.32, 0.36), Vector3(0, 0, 0), gold_dome)
			_add_prop_box(beam3, Vector3(0.55, 1.15, 0.46), Vector3(1.75, -0.18, 0), roof_red)
			_animated_landmarks.append({"node": beam3, "kind": "pumpjack", "phase": 4.2})
			# Twin white LNG storage spheres
			_add_prop_sphere(_map_root, 1.65, 3.2, Vector3(-4.8, 1.4, 12.2), ivory_mat, 10)
			_add_prop_sphere(_map_root, 1.45, 2.8, Vector3(-4.8, 1.2, 16.0), ivory_mat, 10)

			# 4. Kuala Belait Port Gantry Crane (East Dockside!)
			var cr := Node3D.new()
			cr.position = Vector3(20.6, 0.0, 12.2)
			_map_root.add_child(cr)
			_add_prop_box(cr, Vector3(0.45, 5.8, 0.45), Vector3(0, 2.9, -1.6), roof_red)
			_add_prop_box(cr, Vector3(0.45, 5.8, 0.45), Vector3(0, 2.9, 1.6), roof_red)
			_add_prop_box(cr, Vector3(5.6, 0.52, 0.65), Vector3(-1.4, 5.6, 0), gold_dome)
			_add_prop_box(cr, Vector3(2.2, 1.4, 3.6), Vector3(0.8, 0.7, 0), dark_bldg)
			# 5. Blinking Aviation Warning Beacons atop Champion-IX Flare Derrick & KB Port Crane!
			var bcn_mat := StandardMaterial3D.new()
			bcn_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			bcn_mat.albedo_color = Color("#EF4444")
			var b1 := _add_prop_sphere(fl, 0.22, 0.22, Vector3(0, 7.2, 0), bcn_mat, 6)
			var b2 := _add_prop_sphere(cr, 0.24, 0.24, Vector3(-3.8, 6.0, 0), bcn_mat, 6)
			_animated_landmarks.append({"node": b1, "kind": "beacon", "phase": 0.0})
			_animated_landmarks.append({"node": b2, "kind": "beacon", "phase": 1.6})

		"TUTONG":
			# 1. Tasek Merimbun Heritage Malay Lake Pavilion & Lantern Jetty (North edge!)
			var pv := Node3D.new()
			pv.position = Vector3(6.5, 0.0, -4.6)
			_map_root.add_child(pv)
			_add_prop_box(pv, Vector3(4.2, 0.24, 3.6), Vector3(0, 1.1, 0), wood_mat)
			for px in [-1.7, 1.7]:
				for pz in [-1.4, 1.4]:
					_add_prop_box(pv, Vector3(0.22, 2.8, 0.22), Vector3(px, 1.4, pz), wood_mat)
			_add_prop_box(pv, Vector3(4.8, 0.65, 4.2), Vector3(0, 3.05, 0), roof_red)
			_add_prop_box(pv, Vector3(2.8, 0.55, 2.4), Vector3(0, 3.65, 0), gold_dome)
			_add_prop_box(pv, Vector3(0.55, 0.55, 0.55), Vector3(0, 2.2, 0), window_glow)
			_add_prop_box(pv, Vector3(1.2, 0.16, 3.0), Vector3(0, 0.9, 3.0), wood_mat)

			# 2. Bukit Ambog Angled Solar Collector Banks (North-East & West ridge!)
			for sp in [Vector3(14.5, 0.0, -4.6), Vector3(-4.6, 0.0, 3.5), Vector3(-4.6, 0.0, 9.5)]:
				var sb := Node3D.new()
				sb.position = sp
				_map_root.add_child(sb)
				_add_prop_box(sb, Vector3(3.4, 0.16, 2.4), Vector3(0, 1.4, 0), solar_mat, Vector3(24, 0, 0))
				_add_prop_box(sb, Vector3(0.32, 1.4, 0.32), Vector3(0, 0.7, 0), steel_mat)

			# 3. Pantai Seri Kenangan Sandspit Lighthouse & Pier (East Coastline!)
			var lh := Node3D.new()
			lh.position = Vector3(20.6, 0.0, 7.6)
			_map_root.add_child(lh)
			_add_prop_box(lh, Vector3(2.8, 0.32, 4.8), Vector3(0, 0.85, 0), wood_mat)
			_add_prop_cyl(lh, 0.45, 0.68, 5.2, Vector3(0, 2.8, -1.2), ivory_mat, 8)
			_add_prop_cyl(lh, 0.52, 0.52, 0.65, Vector3(0, 5.6, -1.2), window_glow, 8)
			_add_prop_sphere(lh, 0.58, 0.62, Vector3(0, 6.1, -1.2), roof_red, 8)

			# 4. Tamu Tutong Traditional Market Hall (South-West Riverbank!)
			var tm := Node3D.new()
			tm.position = Vector3(-4.8, 0.0, 16.5)
			_map_root.add_child(tm)
			_add_prop_box(tm, Vector3(3.0, 1.4, 5.2), Vector3(0, 0.9, 0), wood_mat)
			_add_prop_box(tm, Vector3(3.8, 0.85, 5.8), Vector3(0, 2.0, 0), roof_red)
			_add_prop_box(tm, Vector3(0.14, 0.55, 4.2), Vector3(1.52, 1.0, 0), window_glow)

			# 5. Weeping Peat-Swamp Trees + Circling Bornean Hornbills (Burung Enggang!)
			for tp in [Vector3(-4.8, 0, -3.5), Vector3(19.5, 0, -2.0)]:
				_add_prop_cyl(_map_root, 0.32, 0.52, 3.6, tp + Vector3(0, 1.8, 0), wood_mat, 6)
				_add_prop_sphere(_map_root, 2.0, 2.2, tp + Vector3(0, 3.8, 0), foliage, 7)
			_spawn_ambient_hornbills(ivory_mat, dark_bldg, gold_dome, 2)

		"TEMBURONG":
			# 1. Ulu Temburong Iconic 60m Steel Canopy Observation Tower (North-West!)
			var twr := Node3D.new()
			twr.position = Vector3(5.2, 0.0, -4.6)
			_map_root.add_child(twr)
			for tx in [-1.1, 1.1]:
				for tz in [-1.1, 1.1]:
					_add_prop_box(twr, Vector3(0.20, 7.2, 0.20), Vector3(tx, 3.6, tz), steel_mat)
			for deck_y in [2.2, 4.5, 6.8]:
				_add_prop_box(twr, Vector3(2.8, 0.22, 2.8), Vector3(0, deck_y, 0), wood_mat)
			_add_prop_box(twr, Vector3(0.42, 0.42, 0.42), Vector3(0, 7.35, 0), cyan_cable)

			# 2. Translucent Emerald Geodesic Bio-Dome Sector 4 (North-East!)
			var bio_mat := StandardMaterial3D.new()
			bio_mat.albedo_color = Color(0.18, 0.85, 0.62, 0.42)
			bio_mat.emission_enabled = true
			bio_mat.emission = Color("#10B981")
			bio_mat.emission_energy_multiplier = 0.35
			bio_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			var bd := Node3D.new()
			bd.position = Vector3(15.2, 0.0, -4.8)
			_map_root.add_child(bd)
			_add_prop_cyl(bd, 2.8, 3.0, 0.6, Vector3(0, 0.3, 0), steel_mat, 10)
			_add_prop_sphere(bd, 2.75, 4.4, Vector3(0, 0.6, 0), bio_mat, 10)
			_add_prop_sphere(bd, 1.4, 2.0, Vector3(0, 1.4, 0), foliage_hi, 7)

			# 3. Batang Duri Hanging Suspension Footbridge (West River Gorge!)
			var fb := Node3D.new()
			fb.position = Vector3(-4.8, 0.0, 8.2)
			_map_root.add_child(fb)
			for fz in [-4.0, 4.0]:
				_add_prop_box(fb, Vector3(0.28, 4.8, 0.28), Vector3(-0.75, 2.4, fz), roof_red)
				_add_prop_box(fb, Vector3(0.28, 4.8, 0.28), Vector3(0.75, 2.4, fz), roof_red)
				_add_prop_box(fb, Vector3(1.8, 0.28, 0.28), Vector3(0, 4.5, fz), roof_red)
			_add_prop_box(fb, Vector3(1.4, 0.16, 8.4), Vector3(0, 1.5, 0), wood_mat)
			_add_prop_box(fb, Vector3(0.08, 0.08, 8.2), Vector3(-0.72, 3.2, 0), cyan_cable)
			_add_prop_box(fb, Vector3(0.08, 0.08, 8.2), Vector3(0.72, 3.2, 0), cyan_cable)

			# 4. Bangar Town Waterfront Welcome Arch (East Riverfront!)
			var ba := Node3D.new()
			ba.position = Vector3(20.6, 0.0, 8.5)
			_map_root.add_child(ba)
			_add_prop_box(ba, Vector3(0.65, 4.0, 0.65), Vector3(0, 2.0, -2.0), ivory_mat)
			_add_prop_box(ba, Vector3(0.65, 4.0, 0.65), Vector3(0, 2.0, 2.0), ivory_mat)
			_add_prop_box(ba, Vector3(1.2, 0.85, 5.2), Vector3(0, 4.2, 0), gold_dome)
			_add_prop_sphere(ba, 0.68, 0.85, Vector3(0, 4.95, 0), gold_dome, 8)

			# 5. Towering Bornean Dipterocarp Rainforest Giants + Circling Hornbills (Burung Enggang!)
			for tp in [Vector3(-4.8, 0, -2.5), Vector3(-4.8, 0, 16.5), Vector3(10.5, 0, -5.2), Vector3(21.5, 0, 2.5)]:
				_add_prop_cyl(_map_root, 0.36, 0.62, 5.0, tp + Vector3(0, 2.5, 0), wood_mat, 6)
				_add_prop_sphere(_map_root, 2.3, 2.4, tp + Vector3(0, 5.2, 0), foliage, 7)
				_add_prop_sphere(_map_root, 1.65, 1.7, tp + Vector3(0.9, 6.2, -0.5), foliage_hi, 7)
			_spawn_ambient_hornbills(ivory_mat, dark_bldg, gold_dome, 3)


func _spawn_ambient_hornbills(ivory_mat: Material, dark_mat: Material, gold_mat: Material, count: int) -> void:
	for hi in range(count):
		var bird := Node3D.new()
		_map_root.add_child(bird)
		# Sleek black body, white tail, golden hornbill casque beak & twin flapping wings
		_add_prop_box(bird, Vector3(0.18, 0.14, 0.52), Vector3.ZERO, dark_mat)
		_add_prop_box(bird, Vector3(0.14, 0.08, 0.32), Vector3(0, 0.0, -0.34), ivory_mat)
		_add_prop_box(bird, Vector3(0.10, 0.14, 0.26), Vector3(0, 0.06, 0.34), gold_mat)
		var lw := Node3D.new()
		lw.position = Vector3(-0.08, 0.04, 0.04)
		bird.add_child(lw)
		_add_prop_box(lw, Vector3(0.72, 0.04, 0.32), Vector3(-0.36, 0, 0), dark_mat)
		_add_prop_box(lw, Vector3(0.28, 0.042, 0.16), Vector3(-0.48, 0, -0.06), ivory_mat)
		var rw := Node3D.new()
		rw.position = Vector3(0.08, 0.04, 0.04)
		bird.add_child(rw)
		_add_prop_box(rw, Vector3(0.72, 0.04, 0.32), Vector3(0.36, 0, 0), dark_mat)
		_add_prop_box(rw, Vector3(0.28, 0.042, 0.16), Vector3(0.48, 0, -0.06), ivory_mat)
		_animated_landmarks.append({
			"node": bird, "kind": "hornbill", "lw": lw, "rw": rw,
			"phase": float(hi) * 2.1, "radius": 6.4 + float(hi) * 2.2, "alt": 6.0 + float(hi) * 0.7
		})


func _add_prop_box(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = sz
	mi.mesh = b; mi.material_override = mat; mi.position = pos; mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_prop_cyl(parent: Node3D, top_r: float, bot_r: float, h: float, pos: Vector3, mat: Material, segs: int = 8) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = top_r; c.bottom_radius = bot_r; c.height = h; c.radial_segments = segs; c.rings = 1
	mi.mesh = c; mi.material_override = mat; mi.position = pos
	parent.add_child(mi)
	return mi


func _add_prop_sphere(parent: Node3D, r: float, h: float, pos: Vector3, mat: Material, segs: int = 8) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = r; s.height = h; s.radial_segments = segs; s.rings = 4
	mi.mesh = s; mi.material_override = mat; mi.position = pos
	parent.add_child(mi)
	return mi


func _get_scorch_tex() -> ImageTexture:
	if _scorch_tex != null:
		return _scorch_tex
	# Procedural 32x32 charred radial crater decal with warm glowing ember cracks (zero disk cost!)
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for py in range(32):
		for px in range(32):
			var dx := (float(px) - 15.5) / 15.5
			var dy := (float(py) - 15.5) / 15.5
			var d := sqrt(dx * dx + dy * dy)
			if d > 0.95:
				img.set_pixel(px, py, Color(0, 0, 0, 0))
			elif d < 0.36:
				var ember := ((px * 7 + py * 13) % 11 == 0)
				img.set_pixel(px, py, Color(0.95, 0.38, 0.08, 0.85) if ember else Color(0.05, 0.04, 0.05, 0.90))
			else:
				var a := clampf((0.95 - d) / 0.59, 0.0, 1.0) * 0.78
				img.set_pixel(px, py, Color(0.08, 0.07, 0.09, a))
	_scorch_tex = ImageTexture.create_from_image(img)
	return _scorch_tex


func spawn_scorch_crater(c: Vector2i, big: bool = false) -> void:
	if _grid == null or not _grid.in_bounds(c):
		return
	if int(_grid.get_cell(c)["kind"]) == TacticalGrid.TileKind.WATER:
		spawn_water_ripple(c)
		return
	if _crater_tiles.has(c):
		var old_c: MeshInstance3D = _crater_tiles[c]
		if is_instance_valid(old_c):
			old_c.queue_free()
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	var sz := (TILE_SIZE * 0.92) if big else (TILE_SIZE * 0.64)
	pm.size = Vector2(sz, sz)
	mi.mesh = pm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.render_priority = 1
	m.albedo_texture = _get_scorch_tex()
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mi.material_override = m
	mi.position = Vector3(float(c.x) * TILE_SIZE, get_tile_surface_y(c) + 0.022, float(c.y) * TILE_SIZE)
	mi.rotation_degrees.y = _rng.randf_range(0.0, 360.0)
	_crater_root.add_child(mi)
	_crater_tiles[c] = mi


func spawn_water_ripple(c: Vector2i) -> void:
	if _grid == null or not _grid.in_bounds(c):
		return
	var mi := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 0.42; cy.bottom_radius = 0.42; cy.height = 0.02; cy.radial_segments = 10
	mi.mesh = cy
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.68, 0.96, 1.0, 0.72)
	mi.material_override = m
	mi.position = Vector3(float(c.x) * TILE_SIZE, get_tile_surface_y(c) + 0.03, float(c.y) * TILE_SIZE)
	_vfx_3d_root.add_child(mi)
	var tw := create_tween()
	tw.tween_property(mi, "scale", Vector3(2.2, 1.0, 2.2), 0.45)
	tw.parallel().tween_property(m, "albedo_color:a", 0.0, 0.45)
	tw.finished.connect(mi.queue_free)


func _build_3d_weather(district: String, weather: String) -> void:
	_weather_3d_mode = weather
	if weather == "CLEAR" and district == "TEMBURONG":
		_weather_3d_mode = "FIREFLIES"
	if _weather_3d_mode == "CLEAR":
		return
	var count := 38 if _weather_3d_mode == "RAIN" else (24 if _weather_3d_mode == "GALE" else (18 if _weather_3d_mode == "MIST" else 26))
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var mesh: Mesh
	match _weather_3d_mode:
		"RAIN":
			var b := BoxMesh.new()
			b.size = Vector3(0.03, 0.62, 0.03)
			mesh = b
			mat.albedo_color = Color(0.68, 0.92, 1.0, 0.48)
		"GALE":
			var b2 := BoxMesh.new()
			b2.size = Vector3(1.15, 0.035, 0.04)
			mesh = b2
			mat.albedo_color = Color(0.78, 0.94, 1.0, 0.42)
		"MIST":
			var p := PlaneMesh.new()
			p.size = Vector2(4.6, 4.6)
			mesh = p
			var m_img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
			for my in range(32):
				for mx in range(32):
					var mdx := (float(mx) - 15.5) / 15.5
					var mdy := (float(my) - 15.5) / 15.5
					var md := sqrt(mdx * mdx + mdy * mdy)
					var ma := pow(clampf(1.0 - md, 0.0, 1.0), 1.6) * 0.24
					m_img.set_pixel(mx, my, Color(0.76, 0.92, 0.90, ma))
			mat.albedo_texture = ImageTexture.create_from_image(m_img)
			mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
			mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_: # FIREFLIES (Temburong Rainforest!)
			var s := SphereMesh.new()
			s.radius = 0.08; s.height = 0.16; s.radial_segments = 5; s.rings = 3
			mesh = s
			mat.albedo_color = Color(0.72, 1.0, 0.56, 0.88)

	for i in range(count):
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = mat
		var px := _rng.randf_range(-2.0, 20.0)
		var pz := _rng.randf_range(-2.0, 20.0)
		var py := _rng.randf_range(0.5, 1.2) if _weather_3d_mode == "MIST" else _rng.randf_range(0.6, 6.8)
		mi.position = Vector3(px, py, pz)
		if _weather_3d_mode == "RAIN":
			mi.rotation_degrees = Vector3(12.0, 0.0, -14.0)
		_weather_3d_root.add_child(mi)
		var vel := Vector3(-1.8, -11.0, 0.0) if _weather_3d_mode == "RAIN" else (Vector3(10.5, -0.4, 2.2) if _weather_3d_mode == "GALE" else (Vector3(0.7, 0.0, 0.4) if _weather_3d_mode == "MIST" else Vector3(0.35, 0.25, -0.25)))
		_weather_particles.append({"node": mi, "vel": vel, "phase": float(i) * 0.7})


func _update_3d_landmarks_and_weather(delta: float) -> void:
	for lm in _animated_landmarks:
		var n: Node3D = lm["node"]
		if not is_instance_valid(n):
			continue
		var ph: float = float(lm["phase"])
		var kind := String(lm["kind"])
		if kind == "pumpjack":
			n.rotation_degrees.z = sin(_time * 1.9 + ph) * 18.0
		elif kind == "flare":
			var fl_sc := 0.88 + 0.24 * sin(_time * 11.0)
			n.scale = Vector3(fl_sc, 0.9 + 0.3 * cos(_time * 9.0), fl_sc)
		elif kind == "taxi":
			var dir_x := float(lm.get("dir", 1.0))
			var x_pos := wrapf(8.5 + (_time * 1.35 * dir_x) + ph * 3.0, -3.5, 22.0)
			n.position = Vector3(x_pos, 0.10 + sin(_time * 3.4 + ph) * 0.04, float(lm.get("base_z", -2.0)))
			n.rotation.y = 0.0 if dir_x > 0.0 else PI
		elif kind == "beacon":
			n.visible = (fmod(_time * 1.8 + ph, 1.0) < 0.45)
		elif kind == "hornbill":
			var ang := _time * 0.34 + ph
			var rad := float(lm.get("radius", 7.0))
			var alt := float(lm.get("alt", 6.4))
			var cx := 8.8 + cos(ang) * rad
			var cz := 8.8 + sin(ang) * rad
			n.position = Vector3(cx, alt + sin(_time * 1.6 + ph) * 0.35, cz)
			n.rotation.y = -ang
			n.rotation.z = -0.18
			var flap := sin(_time * 7.2 + ph) * 0.46
			var lw: Node3D = lm.get("lw", null)
			var rw: Node3D = lm.get("rw", null)
			if lw != null and is_instance_valid(lw):
				lw.rotation.z = flap
			if rw != null and is_instance_valid(rw):
				rw.rotation.z = -flap

	for wp in _weather_particles:
		var mi: MeshInstance3D = wp["node"]
		if not is_instance_valid(mi):
			continue
		var vel: Vector3 = wp["vel"]
		var ph: float = float(wp["phase"])
		if _weather_3d_mode == "FIREFLIES":
			mi.position.x = wrapf(mi.position.x + cos(_time * 0.8 + ph) * delta * 0.65, -1.5, 20.0)
			mi.position.z = wrapf(mi.position.z + sin(_time * 0.7 + ph) * delta * 0.65, -1.5, 20.0)
			mi.position.y = clampf(mi.position.y + sin(_time * 2.4 + ph) * delta * 0.45, 0.7, 4.2)
		else:
			mi.position += vel * delta
			if _weather_3d_mode == "RAIN" and mi.position.y < 0.05:
				mi.position.y = _rng.randf_range(5.5, 7.5)
				mi.position.x = _rng.randf_range(-1.5, 20.5)
				mi.position.z = _rng.randf_range(-1.5, 20.5)
			elif _weather_3d_mode == "GALE" and mi.position.x > 21.0:
				mi.position.x = -2.0
				mi.position.y = _rng.randf_range(0.8, 5.5)
				mi.position.z = _rng.randf_range(-1.5, 20.0)
			elif _weather_3d_mode == "MIST":
				mi.position.x = wrapf(mi.position.x, -2.0, 21.0)
				mi.position.z = wrapf(mi.position.z, -2.0, 21.0)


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
	var back_dir := (rig.position - dst).normalized()
	if back_dir.length_squared() < 0.01:
		back_dir = -rig.global_transform.basis.z
	rig.set_thruster_flare(true, 1.28 if rig._is_hover else 1.08)
	AudioMgr.play_sfx("sfx_mech_thruster_boost", 0.08, 0.14 if rig._is_hover else -0.06)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(rig, "position", dst, total)
	var elapsed := 0.0
	var wake_acc := 0.09
	while elapsed < total:
		rig.animate_walk(_time + elapsed)
		var dt := get_process_delta_time()
		wake_acc += dt
		if wake_acc >= 0.11:
			wake_acc = 0.0
			Vfx3DLib.spawn_thruster_wake(_vfx_3d_root, rig.get_thruster_world_pos(), back_dir, rig.uses_plasma_thrusters(), 1.15)
		await get_tree().process_frame
		elapsed += dt
	rig.position = dst
	rig.reset_pose()
	if _grid != null:
		var tk := int(_grid.get_cell(step_tile)["kind"])
		if tk == TacticalGrid.TileKind.WATER or tk == TacticalGrid.TileKind.MANGROVE:
			spawn_water_ripple(step_tile)


func remove_pipeline_3d(c: Vector2i) -> void:
	if _pipeline_meshes.has(c):
		var n: Node3D = _pipeline_meshes[c]
		if is_instance_valid(n):
			n.queue_free()
		_pipeline_meshes.erase(c)
	_spawn_3d_explosion(grid_to_world_3d(c) + Vector3(0, 0.6, 0), 1.65)
	spawn_scorch_crater(c, true)
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		spawn_scorch_crater(c + d, false)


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
	_victory_orbit = false
	_cam_target_focus = grid_to_world_3d(c)
	_cam_focus = _cam_target_focus
	_cam_yaw = _cam_target_yaw
	_update_tactical_camera()


func play_intro_flyover(target_tile: Vector2i) -> void:
	if not visible or String(SaveMgr.settings.get("cutaway_mode", "FULL")) == "SKIP":
		snap_camera_to_tile(target_tile)
		return
	_flyover_active = true
	_flyover_skip = false
	var end_focus := grid_to_world_3d(target_tile)
	var start_pos := Vector3(16.5, 9.2, -1.5)
	var start_look := Vector3(8.5, 2.2, 2.5)
	var end_dist := 14.6 * get_zoom_preset_mult(String(SaveMgr.settings.get("cam_zoom", "NORMAL")))
	var end_h := 10.6 * get_zoom_preset_mult(String(SaveMgr.settings.get("cam_zoom", "NORMAL")))
	var end_pos := end_focus + Vector3(sin(_cam_yaw) * end_dist, end_h, cos(_cam_yaw) * end_dist)
	var end_look := end_focus + Vector3(0.0, 0.35, 0.0)
	var dur := 1.25 / (1.8 if String(SaveMgr.settings.get("cutaway_mode", "FULL")) == "FAST" else 1.0)
	var el := 0.0
	while el < dur and not _flyover_skip:
		var t := clampf(el / maxf(0.01, dur), 0.0, 1.0)
		var sm := t * t * (3.0 - 2.0 * t)
		_cam.position = start_pos.lerp(end_pos, sm)
		_cam.look_at(start_look.lerp(end_look, sm), Vector3.UP)
		await get_tree().process_frame
		el += get_process_delta_time()
	_flyover_active = false
	snap_camera_to_tile(target_tile)


func start_victory_orbit(units: Array[MechUnit]) -> void:
	var sum := Vector3.ZERO
	var cnt := 0
	for u in units:
		if u.team == MechUnit.Team.PLAYER and u.is_alive():
			var rig: MechRig3D = _rigs.get(u.unit_id, null)
			if rig != null and is_instance_valid(rig):
				rig.pose_victory()
				sum += rig.position
				cnt += 1
	if cnt > 0:
		_victory_center = sum / float(cnt) + Vector3(0.0, 0.9, 0.0)
	_victory_angle = _cam_yaw
	_victory_orbit = true
	_overlay_3d_root.visible = false
	_screen_overlay.visible = false


func stop_victory_orbit() -> void:
	_victory_orbit = false
	_overlay_3d_root.visible = true
	_screen_overlay.visible = true


static func get_zoom_preset_mult(zoom_name: String) -> float:
	match zoom_name:
		"CLOSE": return 0.78
		"WIDE": return 1.24
		_: return 1.0


func _update_tactical_camera() -> void:
	var dist := 14.6 * _map_zoom_cur
	var height := 10.6 * _map_zoom_cur
	var offset := Vector3(sin(_cam_yaw) * dist, height, cos(_cam_yaw) * dist)
	_cam.position = _cam_focus + offset
	_cam.look_at(_cam_focus + Vector3(0, 0.35, 0), Vector3.UP)


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta

	# Scroll Brunei River water texture subtly + animate 3D Brunei landmarks & weather
	for wm in _water_mats:
		wm.uv1_offset.x = fmod(_time * 0.14, 1.0)
		wm.uv1_offset.y = fmod(_time * 0.07, 1.0)
	_update_3d_landmarks_and_weather(delta)

	# Idle animation + persistent battle damage smoke & short-circuit sparks on live damaged rigs!
	_dmg_smoke_acc += delta
	var emit_dmg := (_dmg_smoke_acc >= 0.46)
	if emit_dmg:
		_dmg_smoke_acc = 0.0
	for uid in _rigs.keys():
		var rig: MechRig3D = _rigs[uid]
		if is_instance_valid(rig) and rig.visible:
			rig.animate_idle(_time + float(uid.hash() % 11) * 0.3)
			if emit_dmg and rig.is_battle_damaged():
				Vfx3DLib.spawn_damage_smoke_spark(_vfx_3d_root, rig.get_center_world_pos() + Vector3(0, 0.15, 0), _rng.randf() < 0.42)

	if _flyover_active:
		return

	if _victory_orbit:
		_victory_angle += delta * 0.42
		_cam.position = _victory_center + Vector3(sin(_victory_angle) * 6.8, 3.2, cos(_victory_angle) * 6.8)
		_cam.look_at(_victory_center, Vector3.UP)
		return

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

		# Smoothly track live cutaway zoom/angle changes + camera shake decay during hits!
		_cut_cam_base_pos = _cut_cam_base_pos.lerp(_cut_cam_target_pos, minf(1.0, delta * 9.0))
		_cut_cam_look_at = _cut_cam_look_at.lerp(_cut_cam_target_look, minf(1.0, delta * 9.0))
		_cam.fov = lerpf(_cam.fov, _cut_cam_target_fov, minf(1.0, delta * 9.0))
		var jitter := Vector3.ZERO
		if _cam_shake_amp > 0.005:
			_cam_shake_amp = maxf(0.0, _cam_shake_amp - delta * 1.4)
			jitter = Vector3(
				_rng.randf_range(-_cam_shake_amp, _cam_shake_amp),
				_rng.randf_range(-_cam_shake_amp, _cam_shake_amp),
				0.0
			)
		_cam.position = _cut_cam_base_pos + jitter
		if _cam.position.distance_squared_to(_cut_cam_look_at) > 0.01:
			_cam.look_at(_cut_cam_look_at, Vector3.UP)
		if _cut_badge_ttl > 0.0:
			_cut_badge_ttl = maxf(0.0, _cut_badge_ttl - delta)
			if _cut_badge_ttl <= 0.0 and _cut_cam_badge_bg != null:
				_cut_cam_badge_bg.visible = false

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

	# Smooth tactical camera orbit, zoom & focus follow
	var target_z := get_zoom_preset_mult(String(SaveMgr.settings.get("cam_zoom", "NORMAL")))
	_map_zoom_cur = lerpf(_map_zoom_cur, target_z, minf(1.0, delta * 8.0))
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

	# Save camera and swoop smoothly to dynamic random / weapon-tailored FM3 cutaway shot!
	_cut_zoom_mult = get_zoom_preset_mult(String(SaveMgr.settings.get("cam_zoom", "NORMAL")))
	await _swoop_cutaway_camera(attacker, defender, int(weapon.family))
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
		await _swoop_cutaway_camera(defender, attacker, int(counter_weapon.family))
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
	if _cut_cam_badge_bg != null:
		_cut_cam_badge_bg.visible = false
	_cutaway_layer.visible = false
	_overlay_3d_root.visible = true
	_screen_overlay.visible = true
	_in_cutaway = false
	_cam.fov = 34.0
	AudioMgr.duck_bgm(false)
	snap_camera_to_tile(attacker.grid_pos)


func compute_cutaway_camera_pose(a_pos: Vector3, t_pos: Vector3, angle_idx: int, zoom_mult: float, weapon_family: int = -1) -> Dictionary:
	var flat_dir := Vector3(t_pos.x - a_pos.x, 0.0, t_pos.z - a_pos.z)
	if flat_dir.length() < 0.01:
		flat_dir = Vector3(0, 0, 1)
	flat_dir = flat_dir.normalized()
	var side := Vector3(-flat_dir.z, 0.0, flat_dir.x)
	var zm := clampf(zoom_mult, 0.68, 1.36)
	var cam_pos := a_pos - flat_dir * 2.80 + side * 1.95 + Vector3(0.0, 1.58, 0.0)
	var look_pos := a_pos.lerp(t_pos, 0.56) + Vector3(0.0, 0.72, 0.0)
	var fov := 42.0

	match angle_idx:
		0: # OVER-SHOULDER L (Classic FM3 over attacker's left shoulder)
			cam_pos = a_pos - flat_dir * (2.75 * zm) + side * (1.98 * zm) + Vector3(0.0, 1.56 * lerpf(0.92, 1.08, zm - 0.68), 0.0)
			look_pos = a_pos.lerp(t_pos, 0.56) + Vector3(0.0, 0.74, 0.0)
			fov = 42.0 * lerpf(0.86, 1.12, (zm - 0.68) / 0.68)
		1: # OVER-SHOULDER R (Mirror over attacker's right weapon arm)
			cam_pos = a_pos - flat_dir * (2.68 * zm) - side * (2.05 * zm) + Vector3(0.0, 1.52 * lerpf(0.92, 1.08, zm - 0.68), 0.0)
			look_pos = a_pos.lerp(t_pos, 0.56) + Vector3(0.0, 0.76, 0.0)
			fov = 42.0 * lerpf(0.86, 1.12, (zm - 0.68) / 0.68)
		2: # LOW HERO (Monumental low-angle upward shot showcasing mech & weapon silhouette!)
			var s_sign := 1.0 if weapon_family == WeaponData.Family.RAIL else -1.0
			cam_pos = a_pos - flat_dir * (2.35 * zm) + side * (2.15 * s_sign * zm) + Vector3(0.0, 1.18, 0.0)
			look_pos = a_pos.lerp(t_pos, 0.58) + Vector3(0.0, 0.86, 0.0)
			fov = 40.0 * lerpf(0.88, 1.12, (zm - 0.68) / 0.68)
		3: # HIGH TACTICAL (Elevated sweeping camera tracking arched missile curves & squad context!)
			cam_pos = a_pos - flat_dir * (3.55 * zm) + side * (2.60 * zm) + Vector3(0.0, 2.55 * zm, 0.0)
			look_pos = a_pos.lerp(t_pos, 0.52) + Vector3(0.0, 0.92, 0.0)
			fov = 47.0 * lerpf(0.88, 1.12, (zm - 0.68) / 0.68)
		4: # SIDE DUEL (Dramatic anime broadside profile framing attacker & defender face-to-face!)
			var mid := a_pos.lerp(t_pos, 0.50)
			var span := maxf(2.4, a_pos.distance_to(t_pos))
			cam_pos = mid + side * (maxf(3.6, span * 1.18) * zm) + Vector3(0.0, 1.52 * lerpf(0.92, 1.08, zm - 0.68), 0.0)
			look_pos = mid + Vector3(0.0, 0.82, 0.0)
			fov = 46.0 * lerpf(0.85, 1.14, (zm - 0.68) / 0.68)
		5: # REVERSE IMPACT (Angled behind/beside defender looking back toward incoming fire!)
			cam_pos = t_pos + flat_dir * (2.55 * zm) - side * (2.18 * zm) + Vector3(0.0, 1.54 * lerpf(0.92, 1.08, zm - 0.68), 0.0)
			look_pos = t_pos.lerp(a_pos, 0.54) + Vector3(0.0, 0.76, 0.0)
			fov = 42.0 * lerpf(0.86, 1.12, (zm - 0.68) / 0.68)

	return {"pos": cam_pos, "look": look_pos, "fov": clampf(fov, 28.0, 58.0)}


func _pick_cutaway_angle(weapon_family: int) -> int:
	if String(SaveMgr.settings.get("battle_cam", "DYNAMIC")) == "CLASSIC":
		if weapon_family == WeaponData.Family.RAIL:
			return 2
		if weapon_family == WeaponData.Family.MISSILE:
			return 3
		if weapon_family == WeaponData.Family.MELEE:
			return 4
		return 0
	var pool: Array[int] = [0, 1, 2, 3, 4, 5]
	if weapon_family == WeaponData.Family.MISSILE:
		pool = [3, 4, 0, 1, 5]
	elif weapon_family == WeaponData.Family.MELEE:
		pool = [4, 2, 0, 1, 5]
	if pool.size() > 1 and pool.has(_cut_angle_idx):
		pool.erase(_cut_angle_idx)
	return pool[_rng.randi() % pool.size()]


func _show_cam_badge() -> void:
	if _cut_cam_badge_bg == null or _cut_cam_badge == null:
		return
	var aname := CUTAWAY_ANGLES[clampi(_cut_angle_idx, 0, CUTAWAY_ANGLES.size() - 1)]
	_cut_cam_badge.text = "CAM: %s  |  %.2fx" % [aname, 1.0 / maxf(0.5, _cut_zoom_mult)]
	_cut_cam_badge_bg.visible = true
	_cut_badge_ttl = 1.8


func cycle_cutaway_angle() -> void:
	if not _in_cutaway or _cut_actor == null or _cut_target == null:
		return
	_cut_angle_idx = (_cut_angle_idx + 1) % CUTAWAY_ANGLES.size()
	_apply_cutaway_cam_targets()
	_show_cam_badge()
	AudioMgr.play_ui("sfx_ui_cursor")


func adjust_cutaway_zoom(delta_zoom: float) -> void:
	if not _in_cutaway or _cut_actor == null or _cut_target == null:
		return
	_cut_zoom_mult = clampf(_cut_zoom_mult + delta_zoom, 0.68, 1.36)
	_apply_cutaway_cam_targets()
	_show_cam_badge()


func _apply_cutaway_cam_targets() -> void:
	var a_rig: MechRig3D = _rigs.get(_cut_actor.unit_id, null)
	var t_rig: MechRig3D = _rigs.get(_cut_target.unit_id, null)
	var a_pos := a_rig.position if (a_rig != null and is_instance_valid(a_rig)) else grid_to_world_3d(_cut_actor.grid_pos)
	var t_pos := t_rig.position if (t_rig != null and is_instance_valid(t_rig)) else grid_to_world_3d(_cut_target.grid_pos)
	var pose := compute_cutaway_camera_pose(a_pos, t_pos, _cut_angle_idx, _cut_zoom_mult, _cut_weapon_fam)
	_cut_cam_target_pos = pose["pos"]
	_cut_cam_target_look = pose["look"]
	_cut_cam_target_fov = float(pose["fov"])


func _swoop_cutaway_camera(actor: MechUnit, target: MechUnit, weapon_family: int = -1, forced_angle: int = -1) -> void:
	_cut_actor = actor
	_cut_target = target
	_cut_weapon_fam = weapon_family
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

	_cut_angle_idx = forced_angle if forced_angle >= 0 else _pick_cutaway_angle(weapon_family)
	var pose := compute_cutaway_camera_pose(a_pos, t_pos, _cut_angle_idx, _cut_zoom_mult, weapon_family)
	var cam_pos: Vector3 = pose["pos"]
	var look_pos: Vector3 = pose["look"]
	var target_fov: float = float(pose["fov"])
	_cut_cam_target_pos = cam_pos
	_cut_cam_target_look = look_pos
	_cut_cam_target_fov = target_fov
	_cut_cam_base_pos = cam_pos
	_cut_cam_look_at = look_pos
	_show_cam_badge()

	var dur := 0.36 / _speed()
	var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_cam, "position", cam_pos, dur)
	tw.parallel().tween_property(_cam, "fov", target_fov, dur)
	var elapsed := 0.0
	while elapsed < dur and not _cut_skip:
		_cam.look_at(look_pos, Vector3.UP)
		await get_tree().process_frame
		elapsed += get_process_delta_time()
	_cam.position = _cut_cam_target_pos
	_cam.fov = _cut_cam_target_fov
	_cut_cam_base_pos = _cut_cam_target_pos
	_cut_cam_look_at = _cut_cam_target_look
	_cam.look_at(_cut_cam_look_at, Vector3.UP)


func _animate_volley_3d(actor: MechUnit, target: MechUnit, weapon: WeaponData, res: Dictionary, target_disp_hp: Dictionary) -> void:
	if _cut_skip:
		return
	var a_rig: MechRig3D = _rigs.get(actor.unit_id, null)
	var t_rig: MechRig3D = _rigs.get(target.unit_id, null)
	if a_rig == null or t_rig == null:
		return

	# Skill Chain Cut-In Banner (with expressive pilot radio callout!)
	var skills: Array = res.get("triggered_skills", [])
	if not skills.is_empty():
		var callout := _pilot_chain_callout(actor, skills.size())
		var chain_txt := " >> " + " -> ".join(skills) + (" (CHAIN x%d!)" % skills.size() if skills.size() > 1 else "!") + callout
		await _show_cut_banner(actor, chain_txt, Color("#FFF0B3"))
		AudioMgr.play_sfx("sfx_ui_skill_chain", 0.02, float(skills.size() - 1) * 0.12)
		_spawn_3d_ring(a_rig.get_center_world_pos(), Color("#6FFFE9"), 1.2)
		await _wait(0.84)

	var is_left_wpn := (actor.l_weapon == weapon and actor.r_weapon != weapon)
	var is_heavy_wpn := (weapon.family == WeaponData.Family.MELEE or weapon.family == WeaponData.Family.RAIL or weapon.family == WeaponData.Family.MISSILE)

	# Heavy Wanzer Pre-Shot Aiming Stance & Hydraulic Servo Lock!
	a_rig.pose_aim_stance(is_left_wpn, int(weapon.family), 0.32 / _speed())
	AudioMgr.play_sfx("sfx_mech_servo_aim", 0.06, -0.06 if is_heavy_wpn else 0.06)
	if weapon.family == WeaponData.Family.RAIL:
		_spawn_3d_rail_charge(a_rig.get_muzzle_world_pos(is_left_wpn), t_rig.get_center_world_pos())
	await _wait(0.42)

	var orig_pos := a_rig.position
	if weapon.family == WeaponData.Family.MELEE and not _cut_skip:
		var dir := (t_rig.position - a_rig.position).normalized()
		var lunge_pos := t_rig.position - dir * 1.12
		a_rig.set_thruster_flare(true, 1.65)
		AudioMgr.play_sfx("sfx_mech_thruster_boost", 0.04, 0.18)
		Vfx3DLib.spawn_thruster_wake(_vfx_3d_root, a_rig.get_thruster_world_pos(), -dir, a_rig.uses_plasma_thrusters(), _speed())
		_spawn_3d_smoke_puff(a_rig.position + Vector3(0, 0.15, 0), Color("#CBD5E1"), 0.75)
		var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(a_rig, "position", lunge_pos, 0.28 / _speed())
		await tw.finished
		Vfx3DLib.spawn_thruster_wake(_vfx_3d_root, a_rig.get_thruster_world_pos(), -dir, a_rig.uses_plasma_thrusters(), _speed())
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
			_spawn_3d_muzzle_flash(m_pos, t_pos, weapon)
			_spawn_3d_emp_arc(m_pos, t_rig.get_center_world_pos())
			_flash_fx_light(t_pos, Color("#38BDF8"), 5.4, 0.28)
			await _wait(0.15)
		elif weapon.family == WeaponData.Family.RAIL:
			a_rig.play_heavy_recoil(is_left_wpn, true, _speed())
			_spawn_3d_muzzle_flash(m_pos, t_pos, weapon)
			_spawn_3d_rail_beam(m_pos, t_pos)
			_flash_fx_light(t_pos, Color("#6FFFE9"), 6.0, 0.28)
			await _wait(0.13)
		elif weapon.family == WeaponData.Family.MISSILE:
			a_rig.play_heavy_recoil(is_left_wpn, true, _speed())
			_spawn_3d_muzzle_flash(m_pos, t_pos, weapon)
			await _spawn_3d_missile_salvo(m_pos, t_pos, 3 if i == 0 else 2)
		else:
			a_rig.play_heavy_recoil(is_left_wpn, is_heavy_wpn, _speed())
			_spawn_3d_muzzle_flash(m_pos, t_pos, weapon)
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
				AudioMgr.play_sfx("sfx_hit_ricochet", 0.08, 0.06)
				Vfx3DLib.spawn_armor_ricochet(_vfx_3d_root, t_pos, t_pos - m_pos, true, _speed())
				_spawn_3d_ring(t_pos, Color("#6FFFE9"), 0.85)
				_spawn_3d_debris(t_pos, Color("#6FFFE9"), 5)
				_flash_fx_light(t_pos, Color("#FEF08A"), 4.2, 0.16)
				_add_stacked_popup(stack_pt, "%d" % dmg, Color("#6FFFE9"), 15)
				t_rig.pose_shield_brace(_speed())
			else:
				if target_disp_hp.has(pkey):
					target_disp_hp[pkey] = maxi(0, int(target_disp_hp[pkey]) - dmg)
				AudioMgr.play_sfx("sfx_hit_armor")
				var is_plasma := (weapon.sfx_fire == "sfx_wpn_plasma_invader")
				var is_electric := (weapon.family == WeaponData.Family.RAIL or weapon.family == WeaponData.Family.EMP)
				var is_kinetic_bullet := (not is_plasma) and (weapon.family == WeaponData.Family.ASSAULT or weapon.family == WeaponData.Family.RAIL)
				if is_kinetic_bullet:
					var heavy_armor_ping: bool = (dmg <= 18 or target.coating == "STEEL" or i % 2 == 0)
					Vfx3DLib.spawn_armor_ricochet(_vfx_3d_root, t_pos, t_pos - m_pos, heavy_armor_ping, _speed())
					if dmg <= 18 or target.coating == "STEEL":
						AudioMgr.play_sfx("sfx_hit_ricochet", 0.10, -0.04)
				_spawn_3d_explosion(t_pos, 1.32 if is_heavy_wpn else 0.72, Color("#C084FC") if is_plasma else Color("#FB923C"), is_electric)
				_spawn_3d_debris(t_pos, Color("#E9D5FF") if is_plasma else (Color("#6FFFE9") if weapon.family == WeaponData.Family.MELEE or is_electric else Color("#FDE047")), 9 if is_heavy_wpn else 5)
				_flash_fx_light(t_pos, Color("#C084FC") if is_plasma else (Color("#38BDF8") if is_electric else Color("#FDBA74")), 5.6 if is_heavy_wpn else 3.8, 0.22)
				# Iconic FM3 crisp bold white black-outlined stacked damage numbers ("14", "14", "13" - Images 2 & 6!)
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
			var is_ballistic_miss := (weapon.sfx_fire != "sfx_wpn_plasma_invader") and (weapon.family == WeaponData.Family.ASSAULT or weapon.family == WeaponData.Family.RAIL)
			if is_ballistic_miss:
				AudioMgr.play_sfx("sfx_hit_ricochet", 0.12, 0.10)
				var glance_pt := t_pos + Vector3(_rng.randf_range(-0.36, 0.36), _rng.randf_range(-0.18, 0.28), _rng.randf_range(-0.26, 0.26))
				Vfx3DLib.spawn_armor_ricochet(_vfx_3d_root, glance_pt, glance_pt - m_pos, false, _speed())
				_flash_fx_light(glance_pt, Color("#FEF08A"), 3.2, 0.12)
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

	# Part Destruction / Severed Flying 3D Limb / Ejection / Total Explosion drama!
	var broken: Array = res.get("broken_parts", [])
	for bp in broken:
		var bp_str := String(bp)
		AudioMgr.play_sfx("sfx_limb_shear")
		AudioMgr.play_sfx("sfx_part_break")
		var limb_off := Vector3(-0.48 if bp_str == "l_arm" else (0.48 if bp_str == "r_arm" else 0.0), 0.18 if bp_str != "legs" else -0.35, 0.0)
		var limb_origin := t_rig.get_center_world_pos() + limb_off
		Vfx3DLib.spawn_severed_limb(_vfx_3d_root, limb_origin, t_rig.get_primary_color(), t_rig.get_dark_color(), _speed())
		_spawn_3d_explosion(limb_origin, 1.35)
		_spawn_3d_debris(limb_origin, Color("#94A3B8"), 10)
		# Immediately rebuild rig so the severed arm/legs visibly detach right as the chunk flies away!
		t_rig.build_from_unit(target)
		t_rig.play_heavy_knockback(true, _speed())
		var sp := _cam.unproject_position(t_rig.get_center_world_pos())
		_add_stacked_popup(sp + Vector2(-46, -52), "%s SEVERED!" % bp_str.to_upper(), Color("#EF4444"), 13)
		_cam_shake_amp = 0.24
		await _wait(0.58)

	if bool(res.get("pilot_ejected", false)):
		AudioMgr.play_sfx("sfx_pilot_eject")
		t_rig.build_from_unit(target)
		_spawn_3d_ring(t_rig.get_center_world_pos() + Vector3(0, 0.8, 0), Color("#E6B84C"), 1.4)
		var ej_note := _pilot_eject_callout(actor)
		await _show_cut_banner(target, "PILOT EJECTED!  INTACT SALVAGE READY!%s" % ej_note, Color("#E6B84C"))
		await _wait(0.95)

	if bool(res.get("target_destroyed", false)):
		AudioMgr.play_sfx("sfx_mech_explode")
		t_rig.play_collapse_ko(0.48 / _speed())
		var ko_center := t_rig.get_center_world_pos()
		_spawn_3d_explosion(ko_center, 1.85)
		_spawn_3d_debris(ko_center, Color("#FB923C"), 14)
		spawn_scorch_crater(target.grid_pos, true)
		_cam_shake_amp = 0.26
		# Dramatic orbital KO camera sweep around collapsing burning Wanzer!
		var orbit_dur := 0.55 / _speed()
		var orbit_off := _cam.position - ko_center
		var orbit_r := clampf(Vector2(orbit_off.x, orbit_off.z).length(), 2.4, 4.0)
		var start_ang := atan2(orbit_off.z, orbit_off.x)
		var el_ko := 0.0
		var burst2 := false
		while el_ko < orbit_dur and not _cut_skip:
			var frac := el_ko / maxf(0.01, orbit_dur)
			if frac >= 0.55 and not burst2:
				burst2 = true
				_spawn_3d_explosion(ko_center + Vector3(0, 0.3, 0), 2.45)
				_spawn_3d_debris(ko_center, Color("#64748B"), 10)
				_cam_shake_amp = 0.28
				t_rig.visible = false
			var ang := start_ang + frac * 0.68
			_cut_cam_base_pos = ko_center + Vector3(cos(ang) * orbit_r, lerpf(1.45, 1.95, frac), sin(ang) * orbit_r)
			_cut_cam_look_at = ko_center
			_cut_cam_target_pos = _cut_cam_base_pos
			_cut_cam_target_look = ko_center
			_cam.position = _cut_cam_base_pos
			_cam.look_at(ko_center, Vector3.UP)
			await get_tree().process_frame
			el_ko += get_process_delta_time()
		if not burst2:
			_spawn_3d_explosion(ko_center + Vector3(0, 0.3, 0), 2.45)
			t_rig.visible = false
		await _wait(0.35)


func _flash_fx_light(pos: Vector3, col: Color, energy: float = 4.0, dur: float = 0.18) -> void:
	if _fx_light == null:
		return
	_fx_light.position = pos + Vector3(0, 0.25, 0)
	_fx_light.light_color = col
	_fx_light.light_energy = energy
	var tw := create_tween()
	tw.tween_property(_fx_light, "light_energy", 0.0, dur / _speed())


func _spawn_3d_muzzle_flash(pos: Vector3, aim_target: Vector3, weapon: WeaponData) -> void:
	var col := Color("#6FFFE9") if (weapon.family == WeaponData.Family.RAIL or weapon.family == WeaponData.Family.EMP) else (Color("#E879F9") if weapon.sfx_fire == "sfx_wpn_plasma_invader" else Color("#FDBA74"))
	_flash_fx_light(pos, col, 4.4, 0.14)
	Vfx3DLib.spawn_muzzle_flash(_vfx_3d_root, pos, aim_target, weapon, _speed())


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


func _spawn_3d_rail_charge(pos: Vector3, aim_target: Vector3 = Vector3.ZERO) -> void:
	_flash_fx_light(pos, Color("#38BDF8"), 3.6, 0.34)
	var tgt := aim_target if aim_target.distance_squared_to(pos) > 0.01 else (pos + Vector3(0, 0, -1))
	Vfx3DLib.spawn_rail_charge(_vfx_3d_root, pos, tgt, _speed())


func _spawn_3d_rail_beam(from_p: Vector3, to_p: Vector3) -> void:
	Vfx3DLib.spawn_rail_beam(_vfx_3d_root, from_p, to_p, _speed())


func _spawn_3d_emp_arc(from_p: Vector3, to_p: Vector3) -> void:
	Vfx3DLib.spawn_emp_discharge(_vfx_3d_root, from_p, to_p, _speed())


func _spawn_3d_missile_salvo(from_p: Vector3, to_p: Vector3, count: int = 3) -> void:
	await Vfx3DLib.spawn_missile_salvo(_vfx_3d_root, from_p, to_p, count, _speed())


func _spawn_3d_projectile(from_p: Vector3, to_p: Vector3, weapon: WeaponData) -> void:
	await Vfx3DLib.spawn_tracer_volley(_vfx_3d_root, from_p, to_p, weapon, _speed())


func _spawn_3d_keris_arc(pos: Vector3, from_pos: Vector3) -> void:
	Vfx3DLib.spawn_keris_slash(_vfx_3d_root, pos, from_pos, _speed())


func _spawn_3d_smoke_puff(pos: Vector3, col: Color, scale_mult: float = 1.0) -> void:
	Vfx3DLib.spawn_smoke_puff(_vfx_3d_root, pos, Color(col.r, col.g, col.b, 0.68), scale_mult, _speed())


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


func _spawn_3d_explosion(pos: Vector3, scale_mult: float = 1.0, tint: Color = Color("#FB923C"), is_electric: bool = false) -> void:
	Vfx3DLib.spawn_impact_explosion(_vfx_3d_root, pos, scale_mult, tint, _speed(), is_electric)


func _spawn_3d_ring(pos: Vector3, col: Color, scale_mult: float) -> void:
	Vfx3DLib.spawn_shockwave_ring(_vfx_3d_root, pos, col, scale_mult, true, _speed())


func _pilot_chain_callout(u: MechUnit, chain_n: int) -> String:
	if chain_n < 2 or u.team != MechUnit.Team.PLAYER:
		return ""
	match u.unit_id:
		"hadi": return "  'Locking in the chain!'"
		"nura": return "  'Keeping the pressure on!'"
		"surya": return "  'Steel on steel, full salvo!'"
		"meiling": return "  'Harmonic sync confirmed!'"
		"iskandar": return "  'Royal Guard precision!'"
		"zaki": return "  'Canopy sightline locked!'"
	return ""


func _pilot_eject_callout(u: MechUnit) -> String:
	if u.team != MechUnit.Team.PLAYER:
		return ""
	match u.unit_id:
		"hadi": return "  [Hadi: 'Clean disable!']"
		"nura": return "  [Nura: 'Salvage claw ready!']"
		"surya": return "  [Surya: 'Chassis intact!']"
		"meiling": return "  [Mei-Ling: 'No casualties!']"
		"iskandar": return "  [Iskandar: 'Secured!']"
		"zaki": return "  [Zaki: 'Target neutralized!']"
	return ""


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
