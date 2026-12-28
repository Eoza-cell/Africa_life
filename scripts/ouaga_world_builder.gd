extends Node3D
## Générateur procédural léger de la première carte jouable d'Ouagadougou.
## Les positions du JSON sont des coordonnées de jeu, jamais des coordonnées GPS.

const CITY_DATA_PATH := "res://data/ouagadougou.json"
const CELL_SIZE := 48.0
const ROAD_WIDTH := 7.5
const ROAD_COLOR := Color("#414744")
const SIDEWALK_COLOR := Color("#cdb58d")

var sectors: Array = []
var sector_by_id: Dictionary = {}
var rng := RandomNumberGenerator.new()
var material_cache: Dictionary = {}

func _ready() -> void:
	rng.seed = 20261228

func build_city() -> void:
	_load_city_data()
	_build_environment()
	_build_ground()
	_build_roads()
	_build_sectors()
	_build_city_edges()
	_build_residents()

func _load_city_data() -> void:
	if not FileAccess.file_exists(CITY_DATA_PATH):
		push_error("Données Ouagadougou introuvables: " + CITY_DATA_PATH)
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(CITY_DATA_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Format invalide pour ouagadougou.json")
		return
	sectors = parsed.get("sectors", [])
	for sector in sectors:
		sector_by_id[String(sector.get("id", ""))] = sector

func _world_position(sector: Dictionary) -> Vector3:
	var p: Array = sector.get("map_position", [0, 0])
	return Vector3(float(p[0]) * CELL_SIZE, 0.0, float(p[1]) * CELL_SIZE)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#e8d8b7")
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = false
	add_child(sun)

func _build_ground() -> void:
	_add_box(Vector3(0, -0.35, 0), Vector3(650, 0.5, 650), Color("#c9ad7d"), true)
	# Grandes zones de terre et végétation discrète pour éviter une carte vide.
	for i in range(42):
		var x := rng.randf_range(-205.0, 205.0)
		var z := rng.randf_range(-205.0, 205.0)
		_add_tree(Vector3(x, 0, z), rng.randf_range(0.75, 1.15))

func _build_roads() -> void:
	var drawn := {}
	for sector in sectors:
		var start: Vector3 = _world_position(sector)
		for target_id in sector.get("connections", []):
			var key := [String(sector.id), String(target_id)]
			key.sort()
			var edge_key := String(key[0]) + "__" + String(key[1])
			if drawn.has(edge_key) or not sector_by_id.has(String(target_id)):
				continue
			drawn[edge_key] = true
			var finish: Vector3 = _world_position(sector_by_id[String(target_id)])
			_add_road_between(start, finish)

func _add_road_between(a: Vector3, b: Vector3) -> void:
	var midpoint := (a + b) * 0.5
	var direction := b - a
	var length := Vector2(direction.x, direction.z).length() + ROAD_WIDTH
	var angle := atan2(direction.x, direction.z)
	var road := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(ROAD_WIDTH, 0.12, length)
	road.mesh = mesh
	road.position = midpoint + Vector3(0, -0.02, 0)
	road.rotation.y = angle
	road.material_override = _material(ROAD_COLOR)
	add_child(road)
	# Ligne centrale discontinue, limitée en nombre de pièces.
	var pieces := int(length / 12.0)
	for i in range(pieces):
		var t := (float(i) + 0.5) / maxf(1.0, float(pieces))
		var point := a.lerp(b, t) + Vector3(0, 0.07, 0)
		var mark := MeshInstance3D.new()
		var mark_mesh := BoxMesh.new()
		mark_mesh.size = Vector3(0.18, 0.025, 3.0)
		mark.mesh = mark_mesh
		mark.position = point
		mark.rotation.y = angle
		mark.material_override = _material(Color("#e8dfc6"))
		add_child(mark)

func _build_sectors() -> void:
	for sector in sectors:
		_build_sector(sector)

func _build_sector(sector: Dictionary) -> void:
	var center := _world_position(sector)
	var sector_name := String(sector.get("name", "Quartier"))
	var identity := String(sector.get("identity", "Vie de quartier"))
	# Deux rues secondaires délimitent chaque secteur et créent des îlots.
	_add_box(center + Vector3(0, 0.015, -18), Vector3(35, 0.1, 4.0), ROAD_COLOR, false)
	_add_box(center + Vector3(-18, 0.015, 0), Vector3(4.0, 0.1, 35), ROAD_COLOR, false)
	_add_box(center + Vector3(0, 0.08, -15.0), Vector3(35, 0.12, 1.5), SIDEWALK_COLOR, false)
	_add_box(center + Vector3(-15.0, 0.08, 0), Vector3(1.5, 0.12, 35), SIDEWALK_COLOR, false)

	var palette := _palette_for_sector(String(sector.get("id", "")))
	var offsets := [
		Vector3(-13, 0, -11), Vector3(11, 0, -12),
		Vector3(-12, 0, 11), Vector3(12, 0, 11),
		Vector3(0, 0, 17)
	]
	for i in range(offsets.size()):
		var dimensions := Vector3(rng.randf_range(7.0, 10.0), rng.randf_range(3.5, 6.5), rng.randf_range(6.0, 9.0))
		_add_building(center + offsets[i], dimensions, palette[i % palette.size()], i == 0)
	# Un repère de quartier, une petite place et des arbres.
	_add_box(center + Vector3(0, 0.08, 0), Vector3(10, 0.12, 8), Color("#b8a17b"), false)
	_add_tree(center + Vector3(-3.0, 0.1, 1.5), 0.9)
	_add_tree(center + Vector3(3.0, 0.1, 1.5), 0.85)
	_add_sign(center + Vector3(0, 7.2, -20), sector_name.to_upper())
	_add_sign(center + Vector3(0, 4.5, 20), _short_identity(identity))
	_add_stall(center + Vector3(-5.0, 0, -4.0))
	_add_stall(center + Vector3(5.0, 0, -4.0))
	_add_lights(center)
	_add_sector_identity_props(sector, center)

func _add_sector_identity_props(sector: Dictionary, center: Vector3) -> void:
	var sector_id := String(sector.get("id", ""))
	var anchors: Array = sector.get("anchors", [])
	if not anchors.is_empty():
		_add_sign(center + Vector3(0, 3.2, 25), String(anchors[0]).to_upper())
	match sector_id:
		"centre":
			for i in range(4):
				_add_stall(center + Vector3(-9.0 + float(i) * 6.0, 0, -8.0))
			_add_box(center + Vector3(0, 2.5, 27), Vector3(10, 5, 5), Color("#d5c29c"), true)
		"zogona":
			_add_box(center + Vector3(-5, 0.55, 25), Vector3(3.2, 0.16, 0.55), Color("#76543a"), false)
			_add_box(center + Vector3(5, 0.55, 25), Vector3(3.2, 0.16, 0.55), Color("#76543a"), false)
			_add_sign(center + Vector3(0, 4.0, 27), "CAMPUS ET VIE ÉTUDIANTE")
		"ouaga_2000":
			_add_box(center + Vector3(-5, 5.0, 25), Vector3(8, 10, 7), Color("#d7d4c8"), true)
			_add_box(center + Vector3(7, 4.0, 25), Vector3(7, 8, 7), Color("#b8c7c4"), true)
			_add_sign(center + Vector3(0, 11.0, 30), "QUARTIER DES BUREAUX")
		"kossodo":
			for i in range(3):
				_add_box(center + Vector3(-8.0 + float(i) * 8.0, 2.0, 25), Vector3(6, 4, 8), Color("#a98662"), true)
			_add_sign(center + Vector3(0, 5.0, 31), "ATELIERS ET ACTIVITÉS")

func _build_city_edges() -> void:
	# Panneau d'accueil au centre et repères visuels sur les grands axes.
	_add_sign(Vector3(0, 10, 0), "OUAGADOUGOU • BURKINA FASO")
	_add_box(Vector3(0, 0.1, -5), Vector3(24, 0.12, 2), Color("#d8c39b"), false)

func _build_residents() -> void:
	var outfits := [Color("#176b4b"), Color("#d47b35"), Color("#315c85"), Color("#8d4c63"), Color("#b69a43"), Color("#4b6750")]
	var resident_script = load("res://scripts/npc_roamer.gd")
	if resident_script == null:
		return
	for sector_index in range(sectors.size()):
		var center := _world_position(sectors[sector_index])
		for resident_index in range(2):
			var resident = resident_script.new()
			add_child(resident)
			var x := float(resident_index) * 5.0 - 2.5
			var route := PackedVector3Array([
				center + Vector3(x - 4, 0.1, 4),
				center + Vector3(x + 4, 0.1, 4),
				center + Vector3(x + 4, 0.1, 10),
				center + Vector3(x - 4, 0.1, 10)
			])
			resident.setup(route, outfits[(sector_index + resident_index) % outfits.size()], 0.65 + float(resident_index) * 0.12)

func _palette_for_sector(sector_id: String) -> Array:
	if sector_id == "ouaga_2000":
		return [Color("#e4d6bd"), Color("#d2c3a5"), Color("#b9c5bb")]
	if sector_id == "kossodo":
		return [Color("#b8a17b"), Color("#a98662"), Color("#c5b18e")]
	if sector_id == "zogona":
		return [Color("#d7b88c"), Color("#c98e65"), Color("#e0c9a0")]
	if sector_id == "centre":
		return [Color("#d9b58a"), Color("#c98f61"), Color("#e0c9a0")]
	return [Color("#d9b58a"), Color("#c98f61"), Color("#e0c9a0"), Color("#b97e58")]

func _short_identity(value: String) -> String:
	var words := value.split(",")
	return words[0].strip_edges().to_upper() if not words.is_empty() else "VIE DE QUARTIER"

func _add_building(pos: Vector3, dimensions: Vector3, color: Color, landmark: bool) -> void:
	_add_box(pos + Vector3(0, dimensions.y * 0.5, 0), dimensions, color, true)
	_add_box(pos + Vector3(0, dimensions.y + 0.14, 0), Vector3(dimensions.x + 0.45, 0.28, dimensions.z + 0.45), Color("#75503b"), false)
	var floors := maxi(1, int(dimensions.y / 1.8))
	for floor_index in range(floors):
		for side in [-1.0, 1.0]:
			_add_box(pos + Vector3(side * dimensions.x * 0.23, 1.1 + float(floor_index) * 1.55, -dimensions.z * 0.505), Vector3(0.85, 0.65, 0.06), Color("#7c9b9b"), false)
	_add_box(pos + Vector3(0, 0.78, -dimensions.z * 0.51), Vector3(1.1, 1.55, 0.08), Color("#65432f"), false)
	if landmark:
		_add_box(pos + Vector3(0, dimensions.y + 0.7, dimensions.z * 0.51), Vector3(dimensions.x * 0.72, 0.7, 0.12), Color("#176b4b"), false)

func _add_box(pos: Vector3, dimensions: Vector3, color: Color, collision_enabled: bool) -> void:
	var root: Node3D = StaticBody3D.new() if collision_enabled else Node3D.new()
	root.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(color)
	root.add_child(mesh_instance)
	if collision_enabled:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		root.add_child(collision)
	add_child(root)

func _material(color: Color) -> StandardMaterial3D:
	var key := color.to_html()
	if material_cache.has(key):
		return material_cache[key]
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	material_cache[key] = material
	return material

func _add_tree(pos: Vector3, scale_value: float) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.12 * scale_value
	trunk_mesh.bottom_radius = 0.19 * scale_value
	trunk_mesh.height = 1.7 * scale_value
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0, 0.85 * scale_value, 0)
	trunk.material_override = _material(Color("#69452c"))
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.1 * scale_value
	crown_mesh.height = 1.9 * scale_value
	crown.mesh = crown_mesh
	crown.position = pos + Vector3(0, 2.0 * scale_value, 0)
	crown.material_override = _material(Color("#537247"))
	add_child(crown)

func _add_stall(pos: Vector3) -> void:
	_add_box(pos + Vector3(0, 0.6, 0), Vector3(2.2, 1.2, 1.4), Color("#a36b42"), false)
	_add_box(pos + Vector3(0, 1.35, 0), Vector3(2.7, 0.16, 1.8), Color("#b64e36"), false)

func _add_lights(center: Vector3) -> void:
	for offset in [Vector3(-16, 0, -7), Vector3(16, 0, 7)]:
		_add_box(center + offset + Vector3(0, 2.0, 0), Vector3(0.12, 4.0, 0.12), Color("#343c3a"), false)
		_add_box(center + offset + Vector3(0.35, 3.8, 0), Vector3(0.85, 0.12, 0.22), Color("#343c3a"), false)

func _add_sign(pos: Vector3, value: String) -> void:
	var label := Label3D.new()
	label.text = value
	label.position = pos
	label.font_size = 34
	label.modulate = Color("#fff1cf")
	label.outline_size = 7
	add_child(label)
