extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const LocationRegistry = preload("res://scripts/district_locations.gd")
const School = preload("res://scripts/school_systems.gd")

var player: CharacterBody3D
var hud: CanvasLayer
var overlay: ColorRect
var menu_panel: PanelContainer
var creator_panel: PanelContainer
var dossier_panel: PanelContainer
var pause_panel: PanelContainer
var actions_panel: PanelContainer
var interaction_panel: PanelContainer
var interaction_button: Button
var interaction_title: Label
var interaction_description: Label
var current_place: Dictionary = {}
var status_label: Label
var dossier_content: VBoxContainer
var first_name_input: LineEdit
var last_name_input: LineEdit
var age_input: SpinBox
var character_data: Dictionary = {}
var game_data: Dictionary = {}
var is_paused := false
var place_scan_timer := 0.0
var city_minimap: Control

const INK := Color("#172321")
const MUTED := Color("#64716b")
const PAPER := Color("#f4f0e6")
const GREEN := Color("#176b4b")

func _process(delta: float) -> void:
	place_scan_timer += delta
	if place_scan_timer >= 0.2:
		place_scan_timer = 0.0
		_update_nearby_place()
		if city_minimap != null and player != null:
			city_minimap.set_player_position(player.global_position)

func _ready() -> void:
	game_data = SaveManager.load_game()
	character_data = game_data.get("character", {})
	if not character_data.is_empty():
		School.ensure_record(character_data)
	_build_world()
	_build_player()
	_build_interface()
	_refresh_hud()
	_show_main_menu()

func _build_world() -> void:
	# La carte procédurale complète d'Ouagadougou remplace l'ancien décor unique.
	var city_builder = load("res://scripts/ouaga_world_builder.gd").new()
	city_builder.name = "OuagadougouWorld"
	add_child(city_builder)
	city_builder.build_city()
	return
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#e8d8b7")
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

	_add_static_box(Vector3(0, -0.18, 0), Vector3(110, 0.3, 110), Color("#c9ad7d"))
	_add_static_box(Vector3(0, -0.005, -8), Vector3(90, 0.08, 8), Color("#444746"))
	_add_static_box(Vector3(0, 0.045, -8), Vector3(90, 0.025, 0.12), Color("#e5d9ad"), false)
	_add_static_box(Vector3(0, 0.02, -13), Vector3(90, 0.12, 1.8), Color("#d8c39b"))
	_add_static_box(Vector3(0, 0.02, -3), Vector3(90, 0.12, 1.8), Color("#d8c39b"))

	for i in range(-4, 5):
		var x := float(i) * 10.0
		_add_building(Vector3(x - 3.0, 0, -23), Vector3(5.8, 4.0 + float((i + 4) % 3), 7.0), _building_color(i))
		_add_building(Vector3(x + 2.0, 0, 13), Vector3(5.5, 3.4 + float((i + 2) % 3) * 0.5, 6.5), _building_color(i + 2))
		_add_street_light(Vector3(x, 0, -2.0))
		_add_tree(Vector3(x + 4.5, 0, -5.0))
	_add_market_stall(Vector3(-5, 0, -5))
	_add_market_stall(Vector3(5, 0, -5))
	_add_sign(Vector3(0, 4.0, -17), "QUARTIER CENTRAL  •  OUAGADOUGOU")
	_add_static_box(Vector3(0, 0.02, 2), Vector3(12, 0.12, 0.25), Color("#a68b62"))
	_build_sahel_district_details()
	_spawn_neighborhood_residents()

func _build_sahel_district_details() -> void:
	# Markings, sidewalks and a pedestrian crossing make the street legible.
	for index in range(12):
		_add_static_box(Vector3(-42.0 + index * 7.5, 0.075, -8.0), Vector3(3.2, 0.025, 0.12), Color("#eee5c9"), false)
	for index in range(7):
		_add_static_box(Vector3(-3.0 + index, 0.085, -12.15), Vector3(0.62, 0.025, 1.15), Color("#f4ead2"), false)

	# A shaded public square with benches and planting.
	_add_static_box(Vector3(-17, 0.04, 1), Vector3(13, 0.12, 12), Color("#b7a17b"), false)
	for x in [-21.0, -17.0, -13.0]:
		_add_tree(Vector3(x, 0.05, 3.0))
		_add_static_box(Vector3(x, 0.42, -1.0), Vector3(2.0, 0.18, 0.48), Color("#754d32"), false)
		_add_static_box(Vector3(x, 0.7, -1.22), Vector3(2.0, 0.55, 0.12), Color("#754d32"), false)

	# Distinct local destinations: cafe, health centre, school and transit stop.
	_add_building(Vector3(18, 0, -22), Vector3(8.0, 4.0, 7.0), Color("#d5b48a"))
	_add_static_box(Vector3(18, 1.5, -25.65), Vector3(7.0, 1.1, 0.12), Color("#176b4b"), false)
	_add_sign(Vector3(18, 3.2, -25.75), "CAFÉ • ESPACE DE VIE")

	_add_building(Vector3(29, 0, 13), Vector3(9.0, 3.8, 8.0), Color("#e1d2ad"))
	_add_static_box(Vector3(29, 1.55, 8.85), Vector3(7.4, 1.0, 0.12), Color("#d8eee0"), false)
	_add_sign(Vector3(29, 3.0, 8.7), "CENTRE DE SANTÉ")

	_add_building(Vector3(-29, 0, 13), Vector3(10.0, 4.4, 8.0), Color("#c99a70"))
	_add_static_box(Vector3(-29, 1.6, 8.85), Vector3(8.0, 1.0, 0.12), Color("#176b4b"), false)
	_add_sign(Vector3(-29, 3.2, 8.65), "LYCÉE DU QUARTIER")

	_add_static_box(Vector3(13, 0.12, -3.2), Vector3(8.0, 0.22, 3.2), Color("#c7b18b"), false)
	_add_static_box(Vector3(13, 2.1, -3.2), Vector3(8.0, 0.16, 3.2), Color("#c66b3d"), false)
	for x in [9.5, 16.5]:
		_add_static_box(Vector3(x, 1.1, -3.2), Vector3(0.12, 2.0, 0.12), Color("#5a5146"), false)
	_add_sign(Vector3(13, 3.0, -3.2), "ARRÊT DE BUS")

	# Market frontage with colorful awnings and produce crates.
	for index in range(4):
		var stall_x := -10.0 + index * 4.0
		_add_market_stall(Vector3(stall_x, 0, -5.0))
		_add_static_box(Vector3(stall_x, 0.42, -4.0), Vector3(1.2, 0.55, 0.7), Color("#b66b35"), false)
		_add_static_box(Vector3(stall_x, 0.7, -4.0), Vector3(1.25, 0.08, 0.72), Color("#e3a63e"), false)

	_add_sign(Vector3(-17, 4.0, -17), "MARCHÉ • COMMERCES • SERVICES")

func _spawn_neighborhood_residents() -> void:
	var outfits := [Color("#176b4b"), Color("#d47b35"), Color("#315c85"), Color("#8d4c63"), Color("#b69a43"), Color("#4b6750")]
	var routes := [
		PackedVector3Array([Vector3(-24, 0.1, 0), Vector3(-19, 0.1, 0), Vector3(-16, 0.1, 5), Vector3(-22, 0.1, 6)]),
		PackedVector3Array([Vector3(7, 0.1, -1), Vector3(12, 0.1, -1), Vector3(17, 0.1, 2), Vector3(12, 0.1, 4)]),
		PackedVector3Array([Vector3(-8, 0.1, 4), Vector3(-3, 0.1, 4), Vector3(2, 0.1, 3), Vector3(-2, 0.1, 1)]),
		PackedVector3Array([Vector3(22, 0.1, 5), Vector3(27, 0.1, 5), Vector3(27, 0.1, 9), Vector3(22, 0.1, 9)]),
		PackedVector3Array([Vector3(-32, 0.1, 5), Vector3(-27, 0.1, 5), Vector3(-25, 0.1, 1), Vector3(-30, 0.1, 1)]),
		PackedVector3Array([Vector3(2, 0.1, -1), Vector3(6, 0.1, -1), Vector3(8, 0.1, 3), Vector3(4, 0.1, 5)])
	]
	for index in range(routes.size()):
		var resident = load("res://scripts/npc_roamer.gd").new()
		add_child(resident)
		resident.setup(routes[index], outfits[index], 0.7 + float(index) * 0.08)

func _building_color(seed_value: int) -> Color:
	var palette := [Color("#d9b58a"), Color("#c98f61"), Color("#e0c9a0"), Color("#b97e58"), Color("#d3a878")]
	return palette[posmod(seed_value, palette.size())]

func _add_static_box(pos: Vector3, dimensions: Vector3, color: Color, collision_enabled := true) -> void:
	var root: Node3D = StaticBody3D.new() if collision_enabled else Node3D.new()
	root.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	mesh_instance.material_override = material
	root.add_child(mesh_instance)
	if collision_enabled:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		root.add_child(collision)
	add_child(root)

func _add_building(pos: Vector3, dimensions: Vector3, color: Color) -> void:
	_add_static_box(pos + Vector3(0, dimensions.y * 0.5, 0), dimensions, color)
	_add_static_box(pos + Vector3(0, dimensions.y + 0.13, 0), Vector3(dimensions.x + 0.35, 0.26, dimensions.z + 0.35), Color("#75503b"), false)
	for floor_index in range(maxi(1, int(dimensions.y / 1.7))):
		for side in [-1.0, 1.0]:
			_add_static_box(pos + Vector3(side * dimensions.x * 0.24, 1.1 + floor_index * 1.65, -dimensions.z * 0.505), Vector3(0.9, 0.72, 0.06), Color("#7c9b9b"), false)
	_add_static_box(pos + Vector3(0, 0.75, -dimensions.z * 0.51), Vector3(1.15, 1.5, 0.08), Color("#65432f"), false)

func _add_tree(pos: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.13
	trunk_mesh.bottom_radius = 0.2
	trunk_mesh.height = 1.8
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0, 0.9, 0)
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color("#69452c")
	trunk.material_override = trunk_mat
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.25
	crown_mesh.height = 2.1
	crown.mesh = crown_mesh
	crown.position = pos + Vector3(0, 2.25, 0)
	var crown_mat := StandardMaterial3D.new()
	crown_mat.albedo_color = Color("#537247")
	crown.material_override = crown_mat
	add_child(crown)

func _add_street_light(pos: Vector3) -> void:
	_add_static_box(pos + Vector3(0, 2.0, 0), Vector3(0.12, 4.0, 0.12), Color("#343c3a"), false)
	_add_static_box(pos + Vector3(0.35, 3.8, 0), Vector3(0.85, 0.12, 0.22), Color("#343c3a"), false)

func _add_market_stall(pos: Vector3) -> void:
	_add_static_box(pos + Vector3(0, 0.65, 0), Vector3(2.4, 1.3, 1.4), Color("#a36b42"), false)
	_add_static_box(pos + Vector3(0, 1.45, 0), Vector3(2.8, 0.16, 1.8), Color("#b64e36"), false)

func _add_sign(pos: Vector3, text_value: String) -> void:
	var sign_label := Label3D.new()
	sign_label.text = text_value
	sign_label.position = pos
	sign_label.font_size = 38
	sign_label.modulate = Color("#fff1cf")
	sign_label.outline_size = 8
	add_child(sign_label)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1.0, 2)
	player.set_script(PlayerScript)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	player.add_child(collision)
	var body_mesh := MeshInstance3D.new()
	var capsule_mesh := CapsuleMesh.new()
	capsule_mesh.radius = 0.38
	capsule_mesh.height = 1.8
	body_mesh.mesh = capsule_mesh
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color("#245b82")
	body_mesh.material_override = body_material
	player.add_child(body_mesh)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 4.0, 7.8)
	camera.rotation_degrees = Vector3(-20, 0, 0)
	camera.current = true
	camera.fov = 68
	player.add_child(camera)
	add_child(player)

func _build_interface() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(root)

	var top := PanelContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 14
	top.offset_top = 12
	top.offset_right = -14
	top.offset_bottom = 72
	top.add_theme_stylebox_override("panel", _panel_style(Color("#172321"), 0.92, 18))
	root.add_child(top)
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 5)
	top.add_child(top_row)
	var brand := Label.new()
	brand.text = "AFRICA LIFE"
	brand.add_theme_font_size_override("font_size", 20)
	brand.add_theme_color_override("font_color", Color("#fff5df"))
	top_row.add_child(brand)
	status_label = Label.new()
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.add_theme_color_override("font_color", Color("#e4d6b7"))
	top_row.add_child(status_label)
	var dossier_button := _button("DOSSIER", false)
	dossier_button.custom_minimum_size = Vector2(74, 42)
	dossier_button.pressed.connect(_toggle_dossier)
	top_row.add_child(dossier_button)
	var save_button := _button("SAUVER", true)
	save_button.custom_minimum_size = Vector2(74, 42)
	save_button.pressed.connect(_save_game)
	top_row.add_child(save_button)
	var actions_button := _button("ACTIONS", false)
	actions_button.custom_minimum_size = Vector2(78, 42)
	actions_button.pressed.connect(_toggle_actions)
	top_row.add_child(actions_button)
	interaction_button = _button("INTERAGIR", true)
	interaction_button.custom_minimum_size = Vector2(90, 42)
	interaction_button.disabled = true
	interaction_button.pressed.connect(_open_nearby_place)
	top_row.add_child(interaction_button)
	var pause_button := _button("Ⅱ", false)
	pause_button.custom_minimum_size = Vector2(48, 42)
	pause_button.pressed.connect(_toggle_pause)
	top_row.add_child(pause_button)

	dossier_panel = PanelContainer.new()
	dossier_panel.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	dossier_panel.offset_left = -340
	dossier_panel.offset_top = -245
	dossier_panel.offset_right = -14
	dossier_panel.offset_bottom = 245
	dossier_panel.visible = false
	dossier_panel.add_theme_stylebox_override("panel", _panel_style(PAPER, 0.98, 18))
	root.add_child(dossier_panel)
	var dossier_box := VBoxContainer.new()
	dossier_box.add_theme_constant_override("separation", 10)
	dossier_panel.add_child(dossier_box)
	var dossier_title := Label.new()
	dossier_title.text = "MON DOSSIER"
	dossier_title.add_theme_font_size_override("font_size", 22)
	dossier_title.add_theme_color_override("font_color", INK)
	dossier_box.add_child(dossier_title)
	dossier_content = VBoxContainer.new()
	dossier_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dossier_box.add_child(dossier_content)
	var close_dossier := _button("FERMER", true)
	close_dossier.pressed.connect(_toggle_dossier)
	dossier_box.add_child(close_dossier)

	var controls := HBoxContainer.new()
	controls.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	controls.offset_left = 18
	controls.offset_top = -154
	controls.offset_right = 238
	controls.offset_bottom = -18
	controls.add_theme_constant_override("separation", 6)
	root.add_child(controls)
	var left_column := VBoxContainer.new()
	left_column.add_theme_constant_override("separation", 5)
	controls.add_child(left_column)
	var up := _button("▲", false)
	up.custom_minimum_size = Vector2(62, 58)
	up.button_down.connect(_set_move.bind(Vector2(0, -1)))
	up.button_up.connect(_set_move.bind(Vector2.ZERO))
	left_column.add_child(up)
	var horizontal := HBoxContainer.new()
	horizontal.add_theme_constant_override("separation", 5)
	left_column.add_child(horizontal)
	var left := _button("◀", false)
	left.custom_minimum_size = Vector2(62, 58)
	left.button_down.connect(_set_move.bind(Vector2(-1, 0)))
	left.button_up.connect(_set_move.bind(Vector2.ZERO))
	horizontal.add_child(left)
	var down := _button("▼", false)
	down.custom_minimum_size = Vector2(62, 58)
	down.button_down.connect(_set_move.bind(Vector2(0, 1)))
	down.button_up.connect(_set_move.bind(Vector2.ZERO))
	horizontal.add_child(down)
	var right := _button("▶", false)
	right.custom_minimum_size = Vector2(62, 58)
	right.button_down.connect(_set_move.bind(Vector2(1, 0)))
	right.button_up.connect(_set_move.bind(Vector2.ZERO))
	horizontal.add_child(right)

	overlay = ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.04, 0.07, 0.06, 0.72)
	root.add_child(overlay)
	_build_menu()
	_build_creator()
	_build_pause_panel()
	_build_actions_panel()
	_build_interaction_panel()
	_build_city_minimap()

func _build_city_minimap() -> void:
	var minimap_script = load("res://scripts/city_minimap.gd")
	if minimap_script == null:
		return
	city_minimap = Control.new()
	city_minimap.set_script(minimap_script)
	city_minimap.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	city_minimap.offset_left = -170
	city_minimap.offset_top = -180
	city_minimap.offset_right = -14
	city_minimap.offset_bottom = -14
	city_minimap.z_index = 5
	get_node("CanvasLayer/Control").add_child(city_minimap)

func _panel_style(color: Color, alpha: float, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color.r, color.g, color.b, alpha)
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	return style

func _button(caption: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(104, 46)
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color("#fff8e9"))
	button.add_theme_stylebox_override("normal", _panel_style(GREEN if primary else Color("#394844"), 1.0, 10))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#27835e") if primary else Color("#53645e"), 1.0, 10))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#0e4e37"), 1.0, 10))
	return button

func _center_panel(parent: Control, dimensions: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	var viewport_size := get_viewport().get_visible_rect().size
	var panel_width := minf(dimensions.x, viewport_size.x - 28.0)
	var panel_height := minf(dimensions.y, viewport_size.y - 36.0)
	panel.offset_left = -panel_width / 2.0
	panel.offset_top = -panel_height / 2.0
	panel.offset_right = panel_width / 2.0
	panel.offset_bottom = panel_height / 2.0
	panel.add_theme_stylebox_override("panel", _panel_style(PAPER, 1.0, 22))
	parent.add_child(panel)
	return panel

func _build_menu() -> void:
	menu_panel = _center_panel(overlay, Vector2(430, 360))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	menu_panel.add_child(box)
	var title := Label.new()
	title.text = "AFRICA LIFE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", INK)
	box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "UNE VIE. MILLE POSSIBILITÉS."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_color", MUTED)
	box.add_child(subtitle)
	var continue_button := _button("CONTINUER MA VIE", true)
	continue_button.visible = SaveManager.has_save()
	continue_button.pressed.connect(_continue_game)
	box.add_child(continue_button)
	var new_button := _button("COMMENCER UNE NOUVELLE VIE", false)
	new_button.pressed.connect(_show_creator)
	box.add_child(new_button)
	var note := Label.new()
	note.text = "Ouagadougou, Burkina Faso  •  Version fondation"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 12)
	note.add_theme_color_override("font_color", MUTED)
	box.add_child(note)

func _build_creator() -> void:
	creator_panel = _center_panel(overlay, Vector2(440, 440))
	creator_panel.visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	creator_panel.add_child(box)
	var title := Label.new()
	title.text = "CRÉER TON PERSONNAGE"
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", INK)
	box.add_child(title)
	box.add_child(_field_label("Prénom"))
	first_name_input = LineEdit.new()
	first_name_input.placeholder_text = "Ex. Amadou"
	box.add_child(first_name_input)
	box.add_child(_field_label("Nom"))
	last_name_input = LineEdit.new()
	last_name_input.placeholder_text = "Ex. Traoré"
	box.add_child(last_name_input)
	box.add_child(_field_label("Âge au début de l'histoire"))
	age_input = SpinBox.new()
	age_input.min_value = 16
	age_input.max_value = 35
	age_input.value = 18
	age_input.custom_minimum_size.y = 44
	box.add_child(age_input)
	var info := Label.new()
	info.text = "Nationalité : Burkinabè\nVille de départ : Ouagadougou"
	info.add_theme_color_override("font_color", MUTED)
	box.add_child(info)
	var start := _button("VALIDER ET COMMENCER", true)
	start.pressed.connect(_create_character)
	box.add_child(start)
	var back := _button("RETOUR", false)
	back.pressed.connect(_show_main_menu)
	box.add_child(back)

func _build_pause_panel() -> void:
	pause_panel = _center_panel(overlay, Vector2(360, 260))
	pause_panel.visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	pause_panel.add_child(box)
	var title := Label.new()
	title.text = "PAUSE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", INK)
	box.add_child(title)
	var resume := _button("REPRENDRE", true)
	resume.pressed.connect(_toggle_pause)
	box.add_child(resume)
	var save := _button("SAUVEGARDER", false)
	save.pressed.connect(_save_game)
	box.add_child(save)
	var menu := _button("MENU PRINCIPAL", false)
	menu.pressed.connect(_show_main_menu)
	box.add_child(menu)

func _build_interaction_panel() -> void:
	interaction_panel = _center_panel(get_node("CanvasLayer/Control"), Vector2(430, 600))
	interaction_panel.visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	interaction_panel.add_child(box)
	interaction_title = _field_label("LIEU")
	interaction_title.add_theme_font_size_override("font_size", 23)
	box.add_child(interaction_title)
	interaction_description = _field_label("")
	interaction_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(interaction_description)
	var close_button := _button("FERMER", false)
	close_button.pressed.connect(func(): interaction_panel.visible = false)
	box.add_child(close_button)

func _update_nearby_place() -> void:
	if interaction_button == null or player == null:
		return
	if character_data.is_empty() or is_paused or overlay.visible:
		interaction_button.disabled = true
		return
	current_place = LocationRegistry.nearest_place(player.global_position)
	interaction_button.disabled = current_place.is_empty()
	if current_place.is_empty():
		interaction_button.text = "INTERAGIR"
	else:
		interaction_button.text = "VISITER : " + str(current_place.get("name", "LIEU"))

func _open_nearby_place() -> void:
	if current_place.is_empty():
		return
	interaction_panel.visible = true
	interaction_title.text = str(current_place.get("name", "Lieu"))
	interaction_description.text = str(current_place.get("description", ""))
	dossier_panel.visible = false
	actions_panel.visible = false
	for child in interaction_panel.get_child(0).get_children():
		if child is Button and child.text != "FERMER":
			child.queue_free()
	var box: VBoxContainer = interaction_panel.get_child(0)
	for activity in current_place.get("activities", []):
		var action_button := _button(str(activity), true)
		action_button.pressed.connect(_perform_place_activity.bind(str(current_place.get("id", ""))))
		box.add_child(action_button)
	box.move_child(box.get_child(box.get_child_count() - 1), 2)

func _perform_place_activity(place_id: String) -> void:
	if place_id.begins_with("sector_"):
		var history: Array = character_data.get("life_history", [])
		history.append("Découverte du quartier : " + str(current_place.get("name", "Ouagadougou")))
		character_data["life_history"] = history
		_set_status("Tu découvres " + str(current_place.get("name", "ce quartier")) + ".")
		_save_game()
		_refresh_dossier()
		interaction_panel.visible = false
		return
	var action_id := ""
	match place_id:
		"market", "cafe":
			action_id = "meal"
		"clinic":
			action_id = "rest"
		"school":
			action_id = "study"
		"bus":
			_set_status("Les lignes et déplacements en bus seront ajoutés dans une prochaine version.")
			return
	if action_id.is_empty():
		return
	var result: Dictionary = LifeSystems.perform_action(character_data, action_id)
	_set_status(str(result.get("message", "Action terminée.")))
	if bool(result.get("ok", false)):
		var history: Array = character_data.get("life_history", [])
		history.append("%s : %s" % [str(current_place.get("name", "Lieu")), str(result.get("history", ""))])
		character_data["life_history"] = history
		_save_game()
		_refresh_hud()
		_refresh_dossier()
	interaction_panel.visible = false

func _build_actions_panel() -> void:
	actions_panel = _center_panel(get_node("CanvasLayer/Control"), Vector2(390, 390))
	actions_panel.visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	actions_panel.add_child(box)
	var title := _field_label("ORGANISER MA JOURNÉE")
	title.add_theme_font_size_override("font_size", 23)
	box.add_child(title)
	var description := _field_label("Tes choix font avancer le temps et influencent tes besoins.")
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(description)
	for item in [
		["Manger un repas", "meal"],
		["Se reposer", "rest"],
		["Étudier", "study"],
		["Faire une mission ponctuelle", "work"],
		["Sortir et rencontrer du monde", "social"]
	]:
		var action_button := _button(item[0], item[1] == "study")
		action_button.pressed.connect(_run_life_action.bind(item[1]))
		box.add_child(action_button)
	var school_button := _button("DOSSIER SCOLAIRE / BAC", true)
	school_button.pressed.connect(_open_school_menu)
	box.add_child(school_button)
	var close_button := _button("FERMER", false)
	close_button.pressed.connect(_toggle_actions)
	box.add_child(close_button)

func _open_school_menu() -> void:
	School.ensure_record(character_data)
	interaction_panel.visible = true
	interaction_title.text = "PARCOURS SCOLAIRE"
	interaction_description.text = School.report(character_data)
	actions_panel.visible = false
	dossier_panel.visible = false
	var box: VBoxContainer = interaction_panel.get_child(0)
	for child in box.get_children():
		if child is Button and child.text != "FERMER":
			child.queue_free()
	var record: Dictionary = character_data["school_record"]
	var enroll_button := _button("S'INSCRIRE AU LYCÉE", true)
	enroll_button.disabled = bool(record["enrolled"])
	enroll_button.pressed.connect(_school_action.bind("enroll"))
	box.add_child(enroll_button)
	var timetable_button := _button("EMPLOI DU TEMPS & PROFESSEURS", false)
	timetable_button.disabled = not bool(record["enrolled"])
	timetable_button.pressed.connect(_show_timetable)
	box.add_child(timetable_button)
	var attend_button := _button("ASSISTER À UN COURS", true)
	attend_button.disabled = not bool(record["enrolled"]) or bool(record["exam_attempted"])
	attend_button.pressed.connect(_school_action.bind("attend"))
	box.add_child(attend_button)
	var revise_button := _button("RÉVISER", false)
	revise_button.disabled = not bool(record["enrolled"]) or bool(record["exam_attempted"])
	revise_button.pressed.connect(_school_action.bind("revise"))
	box.add_child(revise_button)
	var bac_button := _button("COMMENCER LES ÉPREUVES DU BAC", true)
	bac_button.disabled = not bool(record["enrolled"]) or int(record["study_points"]) < 60 or bool(record["exam_attempted"])
	if bool(record["exam_active"]):
		bac_button.text = "REPRENDRE L'ÉPREUVE DU BAC"
		bac_button.disabled = false
		bac_button.pressed.connect(_show_bac_question)
	else:
		bac_button.pressed.connect(_start_bac_exam)
	box.add_child(bac_button)
	if str(character_data.get("bac_result","")) == "Admis":
		for branch in ["Sciences et technologies","Économie et gestion","Lettres et sciences humaines","Arts et communication"]:
			var orientation_button := _button("Choisir : " + branch, false)
			orientation_button.pressed.connect(_school_action.bind("orientation:" + branch))
			box.add_child(orientation_button)
	box.move_child(box.get_child(box.get_child_count()-1),2)

func _show_timetable() -> void:
	interaction_title.text = "EMPLOI DU TEMPS"
	interaction_description.text = School.timetable_text()
	var box: VBoxContainer = interaction_panel.get_child(0)
	for child in box.get_children():
		if child is Button and child.text != "FERMER":
			child.queue_free()
	var back_button := _button("RETOUR AU DOSSIER SCOLAIRE", true)
	back_button.pressed.connect(_open_school_menu)
	box.add_child(back_button)
	box.move_child(back_button,2)

func _start_bac_exam() -> void:
	var result: Dictionary = School.begin_exam(character_data)
	_set_status(str(result.get("message","")))
	if bool(result.get("ok",false)):
		_save_game()
		_show_bac_question()

func _show_bac_question() -> void:
	var question: Dictionary = School.current_question(character_data)
	if question.is_empty():
		_open_school_menu()
		return
	interaction_title.text = "ÉPREUVE DU BAC — %s/%s" % [str(character_data["school_record"]["exam_index"]+1),"12"]
	interaction_description.text = "%s\n\n%s" % [str(question["subject"]),str(question["question"])]
	var box: VBoxContainer = interaction_panel.get_child(0)
	for child in box.get_children():
		if child is Button and child.text != "FERMER":
			child.queue_free()
	var choices: Array = question["choices"]
	for index in range(choices.size()):
		var answer_button := _button(str(choices[index]), index == 0)
		answer_button.pressed.connect(_answer_bac_question.bind(index))
		box.add_child(answer_button)
	box.move_child(box.get_child(box.get_child_count()-1),2)

func _answer_bac_question(choice: int) -> void:
	var result: Dictionary = School.answer_question(character_data,choice)
	if not bool(result.get("ok",false)):
		_set_status(str(result.get("message","Réponse impossible.")))
		return
	_set_status("Bonne réponse." if result["correct"] else "Réponse incorrecte.")
	if bool(result["finished"]):
		var final_result: Dictionary = School.finish_exam(character_data)
		_set_status(str(final_result.get("message","Épreuve terminée.")))
		_save_game()
		_refresh_dossier()
		_open_school_menu()
	else:
		_save_game()
		_show_bac_question()


func _school_action(action: String) -> void:
	var result: Dictionary = {}
	if action == "enroll":
		result = School.enroll(character_data)
	elif action == "revise":
		result = School.revise(character_data)
	elif action == "attend":
		result = School.attend_class(character_data)
	elif action == "bac":
		result = School.take_bac(character_data)
	elif action.begins_with("orientation:"):
		result = School.choose_orientation(character_data,action.trim_prefix("orientation:"))
	_set_status(str(result.get("message","Action scolaire terminée.")))
	if bool(result.get("ok",false)):
		var history: Array = character_data.get("life_history",[])
		history.append(str(result.get("message","Événement scolaire")))
		character_data["life_history"] = history
		_save_game()
		_refresh_hud()
		_refresh_dossier()
	_open_school_menu()

func _toggle_actions() -> void:
	if character_data.is_empty() or is_paused:
		return
	actions_panel.visible = not actions_panel.visible
	dossier_panel.visible = false
	if actions_panel.visible:
		_refresh_hud()

func _run_life_action(action_id: String) -> void:
	var result: Dictionary = LifeSystems.perform_action(character_data, action_id)
	_set_status(str(result.get("message", "Action terminée.")))
	if bool(result.get("ok", false)):
		var history: Array = character_data.get("life_history", [])
		history.append("Jour %s — %s" % [str(character_data.get("day", 1)), str(result.get("history", result.get("message", "")))])
		while history.size() > 30:
			history.pop_front()
		character_data["life_history"] = history
		_save_game()
		_refresh_hud()
		_refresh_dossier()

func _needs_summary() -> String:
	var needs: Dictionary = character_data.get("needs", {})
	return "Énergie : %s/100\nFaim : %s/100\nHydratation : %s/100\nSocial : %s/100" % [
		str(needs.get("energy", 85)), str(needs.get("hunger", 80)),
		str(needs.get("hydration", 80)), str(needs.get("social", 45))
	]

func _field_label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_color_override("font_color", INK)
	return label

func _show_main_menu() -> void:
	overlay.visible = true
	menu_panel.visible = true
	creator_panel.visible = false
	pause_panel.visible = false
	player.set_movement_enabled(false)
	is_paused = true

func _show_creator() -> void:
	menu_panel.visible = false
	creator_panel.visible = true
	pause_panel.visible = false
	first_name_input.text = ""
	last_name_input.text = ""

func _create_character() -> void:
	var first_name := first_name_input.text.strip_edges()
	var last_name := last_name_input.text.strip_edges()
	if first_name.is_empty() or last_name.is_empty():
		_set_status("Renseigne le prénom et le nom pour continuer.")
		return
	character_data = {
		"first_name": first_name,
		"last_name": last_name,
		"age": int(age_input.value),
		"nationality": "Burkinabè",
		"birth_city": "Ouagadougou",
		"current_city": "Ouagadougou",
		"family_status": "À découvrir",
		"education_level": "Candidat au BAC",
		"bac_result": "En attente",
		"university": "Non inscrit",
		"balance": 15000,
		"currency": "XOF",
		"day": 1,
		"hour": 7.0,
		"life_history": ["Début d'une nouvelle étape de vie à Ouagadougou."],
		"needs": {"energy": 85, "hunger": 80, "hydration": 80, "social": 45},
		"study_progress": 0,
		"work_experience": 0,
		"employment": "Sans emploi",
		"school_record": {}
	}
	game_data = {"character": character_data, "world": {"district": "Quartier central", "day": 1}}
	_save_game()
	_enter_world()

func _continue_game() -> void:
	game_data = SaveManager.load_game()
	character_data = game_data.get("character", {})
	if character_data.is_empty():
		_show_creator()
		return
	_enter_world()

func _enter_world() -> void:
	overlay.visible = false
	menu_panel.visible = false
	creator_panel.visible = false
	pause_panel.visible = false
	actions_panel.visible = false
	interaction_panel.visible = false
	is_paused = false
	player.set_movement_enabled(true)
	_refresh_hud()
	_refresh_dossier()
	_set_status("Jour %s  •  Ouagadougou" % str(character_data.get("day", 1)))

func _toggle_dossier() -> void:
	dossier_panel.visible = not dossier_panel.visible
	if dossier_panel.visible:
		_refresh_dossier()

func _refresh_dossier() -> void:
	for child in dossier_content.get_children():
		child.queue_free()
	School.ensure_record(character_data)
	var sections := [
		["IDENTITÉ", "%s %s\nÂge : %s ans\nNationalité : %s\nVille : %s" % [character_data.get("first_name", "—"), character_data.get("last_name", ""), str(character_data.get("age", "—")), character_data.get("nationality", "—"), character_data.get("current_city", "—")]],
		["ÉTUDES", "Niveau : %s\nBAC : %s\nUniversité : %s\nPréparation : %s/100\nCours suivis : %s" % [character_data.get("education_level", "—"), character_data.get("bac_result", "—"), character_data.get("university", "—"), str(character_data.get("school_record", {}).get("study_points", 0)), str(character_data.get("school_record", {}).get("attended_classes", 0))]],
		["FINANCES", "Solde : %s %s\nSituation : %s" % [str(character_data.get("balance", 0)), character_data.get("currency", "XOF"), character_data.get("employment", "Sans emploi")]],
		["QUOTIDIEN", _needs_summary()],
		["PARCOURS", "Jour %s\n%s" % [str(character_data.get("day", 1)), _latest_history()]]
	]
	for section in sections:
		var heading := Label.new()
		heading.text = section[0]
		heading.add_theme_font_size_override("font_size", 15)
		heading.add_theme_color_override("font_color", GREEN)
		dossier_content.add_child(heading)
		var content := Label.new()
		content.text = section[1]
		content.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		content.add_theme_color_override("font_color", INK)
		dossier_content.add_child(content)

func _latest_history() -> String:
	var history: Array = character_data.get("life_history", [])
	if history.is_empty():
		return "Aucun événement enregistré."
	return str(history[history.size() - 1])

func _refresh_hud() -> void:
	if status_label == null:
		return
	if character_data.is_empty():
		status_label.text = "OUAGADOUGOU  •  NOUVELLE VIE"
	else:
		status_label.text = "%s %s  •  %s XOF  •  J%s %s" % [character_data.get("first_name", ""), character_data.get("last_name", ""), str(character_data.get("balance", 0)), str(character_data.get("day", 1)), LifeSystems.format_hour(float(character_data.get("hour", 7.0)))]

func _save_game() -> void:
	if character_data.is_empty():
		_set_status("Crée d'abord ton personnage.")
		return
	game_data["character"] = character_data
	game_data["world"] = {"district": "Quartier central", "day": character_data.get("day", 1)}
	if SaveManager.save_game(game_data):
		_set_status("Sauvegarde effectuée.")
	else:
		_set_status("Erreur : sauvegarde impossible.")

func _toggle_pause() -> void:
	if character_data.is_empty():
		return
	is_paused = not is_paused
	overlay.visible = is_paused
	pause_panel.visible = is_paused
	menu_panel.visible = false
	creator_panel.visible = false
	player.set_movement_enabled(not is_paused)

func _set_move(direction: Vector2) -> void:
	if player:
		player.set_touch_direction(direction)

func _set_status(message: String) -> void:
	if status_label:
		status_label.text = message
