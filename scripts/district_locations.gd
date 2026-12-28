class_name DistrictLocations
extends RefCounted

const CITY_DATA_PATH := "res://data/ouagadougou.json"
const CELL_SIZE := 48.0
const INTERACTION_RADIUS := 19.0
static var _cached_places: Array = []

static func _profile_for_sector(sector_id: String) -> Dictionary:
	match sector_id:
		"centre":
			return {
				"description": "Le cœur de Ouagadougou : commerces, administrations, marchés et circulation.",
				"activities": [
					{"label":"Découvrir le centre-ville","action":"discover"},
					{"label":"Prendre un repas","action":"meal"},
					{"label":"Faire une mission ponctuelle","action":"work"},
					{"label":"Rencontrer des habitants","action":"social"},
					{"label":"Boire de l'eau","action":"water"}
				]
			}
		"zogona":
			return {
				"description": "Un secteur animé par les études, les résidences étudiantes, les restaurants et les rencontres.",
				"activities": [
					{"label":"Découvrir Zogona","action":"discover"},
					{"label":"Étudier à la bibliothèque","action":"study"},
					{"label":"Prendre un repas","action":"meal"},
					{"label":"Rencontrer des étudiants","action":"social"},
					{"label":"Boire de l'eau","action":"water"}
				]
			}
		"kossodo":
			return {
				"description": "Zone d'activités et d'ateliers. Des opportunités de missions ponctuelles peuvent s'y présenter.",
				"activities": [
					{"label":"Découvrir la zone d'activités","action":"discover"},
					{"label":"Faire une mission ponctuelle","action":"work"},
					{"label":"Prendre une pause","action":"rest"},
					{"label":"Boire de l'eau","action":"water"}
				]
			}
		"ouaga_2000":
			return {
				"description": "Quartier de bureaux, de résidences et de services. Les activités professionnelles y sont fréquentes.",
				"activities": [
					{"label":"Découvrir Ouaga 2000","action":"discover"},
					{"label":"Faire une mission ponctuelle","action":"work"},
					{"label":"Prendre un repas","action":"meal"},
					{"label":"Rencontrer des habitants","action":"social"}
				]
			}
		"gounghin", "pissy", "dassasgho", "tampouy", "kilwin":
			return {
				"description": "Un secteur populaire avec des marchés, des commerces et une vie de quartier active.",
				"activities": [
					{"label":"Découvrir le quartier","action":"discover"},
					{"label":"Prendre un repas au marché","action":"meal"},
					{"label":"Rencontrer des habitants","action":"social"},
					{"label":"Faire une pause","action":"rest"},
					{"label":"Boire de l'eau","action":"water"}
				]
			}
		_:
			return {
				"description": "Un quartier résidentiel où se mêlent habitations, petits commerces et vie quotidienne.",
				"activities": [
					{"label":"Découvrir le quartier","action":"discover"},
					{"label":"Prendre un repas","action":"meal"},
					{"label":"Rencontrer des habitants","action":"social"},
					{"label":"Se reposer","action":"rest"},
					{"label":"Boire de l'eau","action":"water"}
				]
			}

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
		var sector_id := str(sector.get("id", ""))
		var profile := _profile_for_sector(sector_id)
		places.append({
			"id": "sector_" + sector_id,
			"sector_id": sector_id,
			"name": str(sector.get("name", "Quartier")),
			"position": position,
			"radius": INTERACTION_RADIUS,
			"description": str(profile["description"]),
			"activities": profile["activities"]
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
