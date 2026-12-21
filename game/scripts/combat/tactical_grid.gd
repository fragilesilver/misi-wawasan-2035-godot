class_name TacticalGrid
extends Node2D
## Multi-District 2.5D Isometric Tactical Grid (64x32 diamond tiles, 16px height steps).
## Supports Brunei-Muara, Tutong, Belait (destructible Hydrogen Pipelines!), and Temburong.

enum TileKind { WATER, STILT, BRIDGE, ROOFTOP, RELAY, PILLAR, MANGROVE, STEEL, PIPELINE, CANOPY, BIODOME }

const TILE_W: int = 64
const TILE_H: int = 32
const ELEV_PX: int = 16
const GRID_W: int = 12
const GRID_H: int = 12

var district: String = "BRUNEI_MUARA"
var weather: String = "RAIN"

var tiles: Array = []
var origin: Vector2 = Vector2(320.0, 74.0)

var _tile_textures: Dictionary = {}
var _tile_root: Node2D
var _overlay_node: Node2D
var _water_sprites: Array[Sprite2D] = []
var _pipeline_nodes: Dictionary = {}  # Vector2i -> Sprite2D
var _water_timer: float = 0.0
var _water_frame: int = 0

var highlight_move: Dictionary = {}
var highlight_path: Array[Vector2i] = []
var highlight_range: Array[Vector2i] = []
var highlight_attack: Array[Vector2i] = []
var highlight_threat: Array[Vector2i] = []
var highlight_deploy: Array[Vector2i] = []
var cursor_tile: Vector2i = Vector2i(4, 10)
var float_ap_visible: bool = false
var float_ap_tile: Vector2i = Vector2i.ZERO
var float_ap_cur: int = 0
var float_ap_cost: int = 0
var _pulse: float = 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tile_root = Node2D.new()
	add_child(_tile_root)
	_overlay_node = Node2D.new()
	_overlay_node.z_index = 400
	_overlay_node.draw.connect(_draw_overlays)
	add_child(_overlay_node)
	_load_textures()
	if tiles.is_empty():
		load_mission_map("BRUNEI_MUARA", 1, "RAIN")


func _load_textures() -> void:
	_tile_textures[TileKind.STILT] = load("res://assets/tilesets/tile_stilt.png")
	_tile_textures[TileKind.WATER] = load("res://assets/tilesets/tile_water_sheet.png")
	_tile_textures[TileKind.ROOFTOP] = load("res://assets/tilesets/tile_rooftop.png")
	_tile_textures[TileKind.RELAY] = load("res://assets/tilesets/tile_relay.png")
	_tile_textures[TileKind.BRIDGE] = load("res://assets/tilesets/tile_bridge.png")
	_tile_textures[TileKind.PILLAR] = load("res://assets/tilesets/tile_pillar.png")
	_tile_textures[TileKind.MANGROVE] = load("res://assets/tilesets/tile_mangrove.png")
	_tile_textures[TileKind.STEEL] = load("res://assets/tilesets/tile_steel.png")
	_tile_textures[TileKind.PIPELINE] = load("res://assets/tilesets/tile_pipeline.png")
	_tile_textures[TileKind.CANOPY] = load("res://assets/tilesets/tile_canopy.png")
	_tile_textures[TileKind.BIODOME] = load("res://assets/tilesets/tile_biodome.png")


func load_mission_map(p_district: String, variant: int, p_weather: String) -> void:
	district = p_district
	weather = p_weather
	var rows := CampaignDatabase.get_map_template(district, variant)
	tiles.clear()
	for y in range(GRID_H):
		var row_arr: Array = []
		var line := rows[y]
		for x in range(GRID_W):
			var ch := line.substr(x, 1)
			var kind := TileKind.WATER
			var elev := 0
			match ch:
				"S": kind = TileKind.STILT; elev = 1
				"B": kind = TileKind.BRIDGE; elev = 1
				"R": kind = TileKind.ROOFTOP; elev = 2
				"P": kind = TileKind.RELAY; elev = 1
				"C": kind = TileKind.PILLAR; elev = 2
				"M": kind = TileKind.MANGROVE; elev = 0
				"D": kind = TileKind.STEEL; elev = 1
				"H": kind = TileKind.PIPELINE; elev = 1
				"K": kind = TileKind.CANOPY; elev = 2
				"G": kind = TileKind.BIODOME; elev = 1
				_: kind = TileKind.WATER; elev = 0
			row_arr.append({"kind": kind, "elev": elev})
		tiles.append(row_arr)
	if _tile_root != null:
		_spawn_tile_nodes()


func _spawn_tile_nodes() -> void:
	for c in _tile_root.get_children():
		c.queue_free()
	_water_sprites.clear()
	_pipeline_nodes.clear()

	for y in range(GRID_H):
		for x in range(GRID_W):
			var cell: Dictionary = tiles[y][x]
			var kind: TileKind = cell["kind"]
			var pos := grid_to_world(Vector2i(x, y))
			var z := (x + y) * 10

			if kind == TileKind.PILLAR:
				var base := Sprite2D.new()
				base.texture = _tile_textures[TileKind.STILT]
				base.centered = false
				base.position = (grid_to_world(Vector2i(x, y), 1) - Vector2(32, 16)).round()
				base.z_index = z
				_tile_root.add_child(base)

				var pil := Sprite2D.new()
				pil.texture = _tile_textures[TileKind.PILLAR]
				pil.centered = false
				pil.position = (grid_to_world(Vector2i(x, y), 1) - Vector2(32, 42)).round()
				pil.z_index = z + 2
				_tile_root.add_child(pil)
			elif kind == TileKind.PIPELINE:
				var base_s := Sprite2D.new()
				base_s.texture = _tile_textures[TileKind.STEEL]
				base_s.centered = false
				base_s.position = (pos - Vector2(32, 16)).round()
				base_s.z_index = z
				_tile_root.add_child(base_s)

				var pipe := Sprite2D.new()
				pipe.texture = _tile_textures[TileKind.PIPELINE]
				pipe.centered = false
				pipe.position = (pos - Vector2(32, 34)).round()
				pipe.z_index = z + 2
				_tile_root.add_child(pipe)
				_pipeline_nodes[Vector2i(x, y)] = pipe
			elif kind == TileKind.WATER:
				var spr := Sprite2D.new()
				spr.texture = _tile_textures[TileKind.WATER]
				spr.hframes = 4
				spr.frame = (x + y) % 4
				spr.centered = false
				spr.position = (pos - Vector2(32, 16)).round()
				spr.z_index = z - 4
				_tile_root.add_child(spr)
				_water_sprites.append(spr)
			else:
				var spr := Sprite2D.new()
				spr.texture = _tile_textures[kind]
				spr.centered = false
				spr.position = (pos - Vector2(32, 16)).round()
				spr.z_index = z
				_tile_root.add_child(spr)


func is_pipeline(c: Vector2i) -> bool:
	return in_bounds(c) and int(tiles[c.y][c.x]["kind"]) == TileKind.PIPELINE


func detonate_pipeline(c: Vector2i) -> Array[Vector2i]:
	if not is_pipeline(c):
		return []
	tiles[c.y][c.x]["kind"] = TileKind.STEEL
	if _pipeline_nodes.has(c):
		var n: Sprite2D = _pipeline_nodes[c]
		if is_instance_valid(n):
			n.queue_free()
		_pipeline_nodes.erase(c)
	var blast: Array[Vector2i] = []
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var t := c + Vector2i(dx, dy)
			if in_bounds(t):
				blast.append(t)
	return blast


func _process(delta: float) -> void:
	_water_timer += delta
	if _water_timer >= 0.28:
		_water_timer = 0.0
		_water_frame = (_water_frame + 1) % 4
		for i in range(_water_sprites.size()):
			_water_sprites[i].frame = (_water_frame + i) % 4
	_pulse += delta * 5.0
	if _overlay_node != null:
		_overlay_node.queue_redraw()


func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.x < GRID_W and c.y >= 0 and c.y < GRID_H


func get_cell(c: Vector2i) -> Dictionary:
	if not in_bounds(c):
		return {"kind": TileKind.PILLAR, "elev": 99}
	return tiles[c.y][c.x]


func get_elevation(c: Vector2i) -> int:
	return int(get_cell(c)["elev"])


func is_relay_tile(c: Vector2i) -> bool:
	return int(get_cell(c)["kind"]) == TileKind.RELAY


func is_walkable(c: Vector2i) -> bool:
	if not in_bounds(c):
		return false
	var k := int(get_cell(c)["kind"])
	return k != TileKind.PILLAR and k != TileKind.PIPELINE


func get_terrain_name(c: Vector2i) -> String:
	match int(get_cell(c)["kind"]):
		TileKind.WATER: return "River/Sea Water (Hover 1AP)"
		TileKind.STILT: return "Stilt Walkway"
		TileKind.BRIDGE: return "Cyber-Bridge"
		TileKind.ROOFTOP: return "Solar Rooftop (+Elev)"
		TileKind.RELAY: return "Power Relay (+2 AP)"
		TileKind.PILLAR: return "Golden Pillar (Cover)"
		TileKind.MANGROVE: return "Mangrove Mud (+Cover)"
		TileKind.STEEL: return "Offshore Steel Deck"
		TileKind.PIPELINE: return "Hydrogen Pipeline (Explosive!)"
		TileKind.CANOPY: return "Canopy Skybridge (+Elev)"
		TileKind.BIODOME: return "Bio-Dome Glass Floor"
		_: return "Unknown"


func get_cover_bonuses(c: Vector2i) -> Dictionary:
	var def_b := 0.0
	var eva_b := 0
	match int(get_cell(c)["kind"]):
		TileKind.STILT: eva_b = 5
		TileKind.WATER: eva_b = -10
		TileKind.ROOFTOP, TileKind.CANOPY: def_b = 0.10; eva_b = 10
		TileKind.MANGROVE: def_b = 0.10; eva_b = 10
	for dir in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var n: Vector2i = c + dir
		if in_bounds(n) and int(get_cell(n)["kind"]) == TileKind.PILLAR:
			def_b += 0.20
			eva_b += 15
			break
	return {"def": def_b, "eva": eva_b}


func get_move_cost(from_c: Vector2i, to_c: Vector2i, leg_class: String, legs_broken: bool) -> int:
	if not is_walkable(to_c):
		return 999
	var elev_delta: int = absi(get_elevation(to_c) - get_elevation(from_c))
	var max_step := 1 if legs_broken else (2 if leg_class != "HEAVY" else 1)
	if elev_delta > max_step:
		return 999
	var kind: TileKind = get_cell(to_c)["kind"]
	if legs_broken:
		return 3 if (kind == TileKind.WATER or kind == TileKind.MANGROVE) else 2
	match leg_class:
		"HOVER":
			return 1 + (1 if elev_delta > 1 else 0)
		"HEAVY":
			if kind == TileKind.WATER or kind == TileKind.MANGROVE:
				return 3
			return 2
		_:
			if kind == TileKind.WATER or kind == TileKind.MANGROVE:
				return 2
			return 1 + (1 if elev_delta > 1 else 0)


func compute_reachable(start: Vector2i, available_ap: int, leg_class: String, legs_broken: bool, occupied: Dictionary) -> Dictionary:
	var max_tiles := 1 if legs_broken else 99
	var dist: Dictionary = {start: 0}
	var steps: Dictionary = {start: 0}
	var queue: Array[Vector2i] = [start]

	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		var cur_cost: int = dist[cur]
		var cur_steps: int = steps[cur]
		if cur_steps >= max_tiles:
			continue
		for dir in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var nxt: Vector2i = cur + dir
			if not is_walkable(nxt):
				continue
			if occupied.has(nxt) and nxt != start:
				continue
			var step_cost := get_move_cost(cur, nxt, leg_class, legs_broken)
			if step_cost >= 999:
				continue
			var new_cost := cur_cost + step_cost
			if new_cost <= available_ap and (not dist.has(nxt) or new_cost < dist[nxt]):
				dist[nxt] = new_cost
				steps[nxt] = cur_steps + 1
				queue.append(nxt)
	return dist


func compute_path(start: Vector2i, goal: Vector2i, available_ap: int, leg_class: String, legs_broken: bool, occupied: Dictionary) -> Array[Vector2i]:
	if start == goal:
		return []
	var max_tiles := 1 if legs_broken else 99
	var dist: Dictionary = {start: 0}
	var steps: Dictionary = {start: 0}
	var parent: Dictionary = {}
	var queue: Array[Vector2i] = [start]

	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		var cur_cost: int = dist[cur]
		var cur_steps: int = steps[cur]
		if cur_steps >= max_tiles:
			continue
		for dir in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var nxt: Vector2i = cur + dir
			if not is_walkable(nxt):
				continue
			if occupied.has(nxt) and nxt != start:
				continue
			var step_cost := get_move_cost(cur, nxt, leg_class, legs_broken)
			if step_cost >= 999:
				continue
			var new_cost := cur_cost + step_cost
			if new_cost <= available_ap and (not dist.has(nxt) or new_cost < dist[nxt]):
				dist[nxt] = new_cost
				steps[nxt] = cur_steps + 1
				parent[nxt] = cur
				queue.append(nxt)

	if not parent.has(goal):
		return []
	var path: Array[Vector2i] = []
	var cur := goal
	while cur != start:
		path.append(cur)
		cur = parent[cur]
	path.reverse()
	return path


func compute_weapon_range(center: Vector2i, min_r: int, max_r: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(GRID_H):
		for x in range(GRID_W):
			var d: int = absi(x - center.x) + absi(y - center.y)
			if d >= min_r and d <= max_r:
				out.append(Vector2i(x, y))
	return out


func grid_to_world(c: Vector2i, elev_override: int = -1) -> Vector2:
	var elev := elev_override if elev_override >= 0 else get_elevation(c)
	var wx := (c.x - c.y) * (TILE_W * 0.5)
	var wy := (c.x + c.y) * (TILE_H * 0.5) - elev * ELEV_PX
	return (origin + Vector2(wx, wy)).round()


func _draw_overlays() -> void:
	for tile in highlight_deploy:
		_draw_diamond(tile, Color(0.18, 0.62, 0.98, 0.42), Color("#93C5FD"), 1.8)
	for tile in highlight_threat:
		_draw_diamond(tile, Color(0.90, 0.22, 0.27, 0.34), Color(1.0, 0.35, 0.38, 0.88), 1.5)
	# Iconic FM3 glowing translucent aqua-cyan movement tiles (Image 1!)
	for tile in highlight_move.keys():
		_draw_diamond(tile, Color(0.16, 0.92, 0.88, 0.46), Color("#A5F3FC"), 1.6)
	if highlight_path.size() >= 2:
		var pts := PackedVector2Array()
		for t in highlight_path:
			pts.append(grid_to_world(t))
		_overlay_node.draw_polyline(pts, Color("#FFF0B3"), 2.5, false)
	# Iconic FM3 glowing luminous orange weapon-range tiles (Image 3!)
	for tile in highlight_range:
		_draw_diamond(tile, Color(0.98, 0.46, 0.14, 0.44), Color("#FDBA74"), 1.6)
	for tile in highlight_attack:
		_draw_diamond(tile, Color(1.0, 0.38, 0.12, 0.62), Color("#FEF08A"), 2.5)

	# Iconic FM3 emerald-green active tile cursor frame (Images 1 & 3!)
	if in_bounds(cursor_tile):
		var expand := 1.5 if sin(_pulse) > 0.0 else 0.0
		_draw_diamond(cursor_tile, Color(0.13, 0.82, 0.42, 0.24), Color("#22C55E"), 2.8, expand)
		_draw_diamond(cursor_tile, Color(0, 0, 0, 0), Color("#DCFCE7"), 1.0, expand - 2.0)

	# Iconic FM3 slanted dark-blue "AP 12 -4" floating ribbon over selected mech (Image 3!)
	if float_ap_visible and in_bounds(float_ap_tile):
		UiTheme.draw_fm3_floating_ap(_overlay_node, grid_to_world(float_ap_tile), float_ap_cur, float_ap_cost)


func _draw_diamond(c: Vector2i, fill_col: Color, border_col: Color, width: float = 1.0, expand: float = 0.0) -> void:
	var center := grid_to_world(c)
	var hw := TILE_W * 0.5 + expand
	var hh := TILE_H * 0.5 + expand * 0.5
	var pts := PackedVector2Array([
		center + Vector2(0, -hh),
		center + Vector2(hw, 0),
		center + Vector2(0, hh),
		center + Vector2(-hw, 0),
	])
	_overlay_node.draw_colored_polygon(pts, fill_col)
	var loop := PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]])
	_overlay_node.draw_polyline(loop, border_col, width, false)
