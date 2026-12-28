class_name DistrictLocations
extends RefCounted

const CITY_DATA_PATH := "res://data/ouagadougou.json"
const CELL_SIZE := 48.0
const INTERACTION_RADIUS := 15.0
static var _cached_places: Array = []

static func _sector_places() -> Array:
	if not _cached_places.is_empty():
		return _cached_places
	if not FileAccess.file_exists(CITY_DATA_PATH):
		return []
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(CITY_DATA_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		return []
	var places: Array = []
	for sector in parsed.get("sectors", []):
		var map_position: Array = sector.get("map_position", [0, 0])
		var position := Vector3(float(map_position[0]) * CELL_SIZE, 0.0, float(map_position[1]) * CELL_SIZE)
		var identity := str(sector.get("identity", "Vie de quartier"))
		places.append({
			"id": "sector_" + str(sector.get("id", "")),
			"name": str(sector.get("name", "Quartier")),
			"position": position,
			"radius": INTERACTION_RADIUS,
			"description": "Bienvenue dans " + str(sector.get("name", "ce quartier")) + ".\nAmbiance : " + identity + ".\nLes services et lieux propres à ce secteur seront progressivement rendus interactifs.",
			"activities": ["Découvrir le quartier", "Consulter les services"]
		})
	_cached_places = places
	return _cached_places

static func nearest_place(world_position: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var best_distance := INF
	for place in _sector_places():
		var target: Vector3 = place["position"]
		var distance := Vector2(world_position.x - target.x, world_position.z - target.z).length()
		if distance <= float(place["radius"]) and distance < best_distance:
			best = place
			best_distance = distance
	return best
