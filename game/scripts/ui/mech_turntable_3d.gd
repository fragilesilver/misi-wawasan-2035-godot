class_name MechTurntable3D
extends SubViewportContainer
## Reusable 1999 PS1 Rotating 3D Wanzer Turntable Display for Title, Hangar & Mech Encyclopedia.
## Zero extra VRAM cost: shares MechRig3D + tex_mech_armor.png inside a crisp nearest-filtered SubViewport.

var _vp: SubViewport
var _world: Node3D
var _turntable: Node3D
var _rig: MechRig3D
var _cam: Camera3D
var _time: float = 0.0
var spin_speed: float = 0.58


func _ready() -> void:
	stretch = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_scene()


func _build_scene() -> void:
	if _vp != null:
		return
	_vp = SubViewport.new()
	_vp.size = Vector2i(maxi(64, int(size.x)), maxi(64, int(size.y)))
	_vp.own_world_3d = true
	_vp.msaa_3d = Viewport.MSAA_DISABLED
	_vp.transparent_bg = false
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vp)

	_world = Node3D.new()
	_vp.add_child(_world)

	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#08101C")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#7A94B0")
	env.ambient_light_energy = 0.78
	env_node.environment = env
	_world.add_child(env_node)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-38.0, 34.0, 0.0)
	key_light.light_color = Color("#FFF0D6")
	key_light.light_energy = 1.35
	key_light.shadow_enabled = false
	_world.add_child(key_light)

	var rim_light := DirectionalLight3D.new()
	rim_light.rotation_degrees = Vector3(-16.0, -140.0, 0.0)
	rim_light.light_color = Color("#4CE0D2")
	rim_light.light_energy = 0.80
	rim_light.shadow_enabled = false
	_world.add_child(rim_light)

	_cam = Camera3D.new()
	_cam.fov = 34.0
	_cam.position = Vector3(0.0, 1.32, 3.40)
	_world.add_child(_cam)
	_cam.look_at(Vector3(0.0, 0.56, 0.0), Vector3.UP)

	# Illuminated industrial hangar pedestal turntable (dark steel top + crisp glowing cyan rim!)
	_turntable = Node3D.new()
	_world.add_child(_turntable)

	var ring_mi := MeshInstance3D.new()
	var ring_cyl := CylinderMesh.new()
	ring_cyl.top_radius = 0.88
	ring_cyl.bottom_radius = 0.94
	ring_cyl.height = 0.08
	ring_cyl.radial_segments = 16
	ring_mi.mesh = ring_cyl
	var ring_mat := StandardMaterial3D.new()
	ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_mat.albedo_color = Color("#38BDF8")
	ring_mi.material_override = ring_mat
	ring_mi.position = Vector3(0.0, -0.06, 0.0)
	_turntable.add_child(ring_mi)

	var ped_mi := MeshInstance3D.new()
	var ped_cyl := CylinderMesh.new()
	ped_cyl.top_radius = 0.82
	ped_cyl.bottom_radius = 0.84
	ped_cyl.height = 0.10
	ped_cyl.radial_segments = 16
	ped_mi.mesh = ped_cyl
	var ped_mat := StandardMaterial3D.new()
	ped_mat.albedo_color = Color("#1E293B")
	ped_mat.metallic = 0.45
	ped_mat.roughness = 0.65
	if ResourceLoader.exists("res://assets/textures_3d/tex_steel_offshore.png"):
		ped_mat.albedo_texture = load("res://assets/textures_3d/tex_steel_offshore.png")
		ped_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	ped_mi.material_override = ped_mat
	ped_mi.position = Vector3(0.0, -0.045, 0.0)
	_turntable.add_child(ped_mi)

	_rig = MechRig3D.new()
	_turntable.add_child(_rig)
	_turntable.rotation.y = deg_to_rad(28.0)


func set_mech_config(cfg: Dictionary) -> void:
	_build_scene()
	if _rig != null:
		_rig.build_from_config(cfg)


func rotate_manual(delta_deg: float) -> void:
	if _turntable != null:
		_turntable.rotation.y += deg_to_rad(delta_deg)


func _process(delta: float) -> void:
	if not visible or _turntable == null:
		return
	_time += delta
	_turntable.rotation.y += delta * spin_speed
	if _rig != null:
		_rig.animate_idle(_time)
