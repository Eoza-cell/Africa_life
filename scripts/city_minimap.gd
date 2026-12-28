extends Control
## Mini-carte schématique d'Ouagadougou, légère et non géographique.

const DATA_PATH := "res://data/ouagadougou.json"
const CELL_SIZE := 48.0
const MAP_PADDING := 18.0

var sectors: Array = []
var sector_positions: Dictionary = {}
var player_world_position := Vector3.ZERO

func _ready() -> void:
	custom_minimum_size = Vector2(156, 156)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_load_sectors()
	queue_redraw()

func set_player_position(value: Vector3) -> void:
	player_world_position = value
	queue_redraw()

func _load_sectors() -> void:
	if not FileAccess.file_exists(DATA_PATH):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	sectors = parsed.get("sectors", [])
	for sector in sectors:
		var point: Array = sector.get("map_position", [0, 0])
		sector_positions[String(sector.get("id", ""))] = Vector2(float(point[0]), float(point[1]))

func _map_point(position: Vector2) -> Vector2:
	var min_x := -3.0
	var max_x := 5.0
	var min_y := -4.0
	var max_y := 5.0
	var usable := size - Vector2(MAP_PADDING * 2.0, MAP_PADDING * 2.0)
	return Vector2(
		MAP_PADDING + (position.x - min_x) / (max_x - min_x) * usable.x,
		MAP_PADDING + (max_y - position.y) / (max_y - min_y) * usable.y
	)

func _draw() -> void:
	var panel := Rect2(Vector2.ZERO, size)
	draw_rect(panel, Color(0.055, 0.09, 0.075, 0.88), true)
	draw_rect(panel, Color("#d9c69e"), false, 1.5)
	if sectors.is_empty():
		return
	for sector in sectors:
		var start_id := String(sector.get("id", ""))
		if not sector_positions.has(start_id):
			continue
		var start: Vector2 = _map_point(sector_positions[start_id])
		for target_id in sector.get("connections", []):
			if sector_positions.has(String(target_id)):
				var finish: Vector2 = _map_point(sector_positions[String(target_id)])
				draw_line(start, finish, Color("#a38f6c"), 1.5, true)
	for sector in sectors:
		var sector_id := String(sector.get("id", ""))
		if not sector_positions.has(sector_id):
			continue
		var point: Vector2 = _map_point(sector_positions[sector_id])
		var is_current := _is_player_in_sector(sector_positions[sector_id])
		draw_circle(point, 4.5 if is_current else 3.0, Color("#f1a64a") if is_current else Color("#d8d0b9"))
	var player_grid := Vector2(player_world_position.x / CELL_SIZE, player_world_position.z / CELL_SIZE)
	var player_point := _map_point(player_grid)
	draw_circle(player_point, 5.0, Color("#52d6a0"))
	draw_arc(player_point, 7.0, 0.0, TAU, 20, Color("#eaf7e9"), 1.2)
	draw_string(get_theme_default_font(), Vector2(8, size.y - 7), "OUAGA", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#f6e8c8"))

func _is_player_in_sector(sector_grid: Vector2) -> bool:
	var player_grid := Vector2(player_world_position.x / CELL_SIZE, player_world_position.z / CELL_SIZE)
	return player_grid.distance_to(sector_grid) < 0.45
