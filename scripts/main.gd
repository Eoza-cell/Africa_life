extends Node3D

const PlayerScript = preload("res://scripts/player.gd")

var player: CharacterBody3D
var hud: CanvasLayer
var dossier_panel: PanelContainer
var intro_panel: PanelContainer
var status_label: Label
var move_vector := Vector2.ZERO

func _ready() -> void:
	_build_world()
	_build_player()
	_build_interface()
	_set_game_active(false)

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.82, 0.88)
	env.ambient_light_energy = 0.8
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	add_child(sun)

	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(90, 90)
	ground.mesh = ground_mesh
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.72, 0.61, 0.43)
	ground_mat.roughness = 1.0
	ground.material_override = ground_mat
	add_child(ground)
	var ground_body := StaticBody3D.new()
	ground_body.position.y = -0.12
	var ground_collision := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = Vector3(90, 0.2, 90)
	ground_collision.shape = ground_shape
	ground_body.add_child(ground_collision)
	add_child(ground_body)

	_add_box(Vector3(0, 0.08, -8), Vector3(18, 0.15, 2.2), Color(0.34, 0.32, 0.28))
	_add_building(Vector3(-9, 0, -13), Vector3(7, 4.2, 6), Color(0.77, 0.57, 0.37))
	_add_building(Vector3(9, 0, -15), Vector3(8, 5.0, 7), Color(0.84, 0.72, 0.53))
	_add_building(Vector3(-15, 0, 4), Vector3(6, 3.6, 7), Color(0.71, 0.48, 0.31))
	_add_building(Vector3(15, 0, 5), Vector3(7, 4.0, 7), Color(0.82, 0.66, 0.46))
	_add_tree(Vector3(-5, 0, -5))
	_add_tree(Vector3(6, 0, -4))
	_add_tree(Vector3(18, 0, -7))
	_add_tree(Vector3(-18, 0, -8))

	var sign_label := Label3D.new()
	sign_label.text = "OUAGADOUGOU  •  BURKINA FASO"
	sign_label.position = Vector3(0, 3.8, -19)
	sign_label.font_size = 42
	sign_label.modulate = Color(0.22, 0.13, 0.08)
	add_child(sign_label)

func _add_box(pos: Vector3, dimensions: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh_instance.material_override = mat
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _add_building(pos: Vector3, dimensions: Vector3, color: Color) -> void:
	_add_box(pos + Vector3(0, dimensions.y / 2.0, 0), dimensions, color)
	_add_box(pos + Vector3(0, dimensions.y + 0.12, 0), Vector3(dimensions.x + 0.35, 0.25, dimensions.z + 0.35), Color(0.38, 0.22, 0.15))

func _add_tree(pos: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.16
	trunk_mesh.bottom_radius = 0.22
	trunk_mesh.height = 1.8
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0, 0.9, 0)
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.31, 0.19, 0.11)
	trunk.material_override = trunk_mat
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.15
	crown_mesh.height = 2.0
	crown.mesh = crown_mesh
	crown.position = pos + Vector3(0, 2.25, 0)
	var crown_mat := StandardMaterial3D.new()
	crown_mat.albedo_color = Color(0.23, 0.39, 0.19)
	crown.material_override = crown_mat
	add_child(crown)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1.1, 1)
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
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.18, 0.31, 0.55)
	body_mesh.material_override = body_mat
	player.add_child(body_mesh)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 3.2, 7.5)
	camera.rotation_degrees = Vector3(-14, 0, 0)
	camera.current = true
	player.add_child(camera)
	add_child(player)

func _build_interface() -> void:
	hud = CanvasLayer.new()
	add_child(hud)

	var top := Label.new()
	top.text = "AFRICA LIFE   |   OUAGADOUGOU"
	top.position = Vector2(24, 18)
	top.add_theme_font_size_override("font_size", 25)
	top.add_theme_color_override("font_color", Color(1, 1, 1))
	hud.add_child(top)

	status_label = Label.new()
	status_label.text = "Prototype — début de parcours"
	status_label.position = Vector2(25, 55)
	status_label.add_theme_color_override("font_color", Color(1, 1, 1))
	hud.add_child(status_label)

	var dossier_button := _make_button("DOSSIERS", Vector2(-180, 18), Vector2(155, 52))
	dossier_button.anchor_left = 1.0
	dossier_button.anchor_right = 1.0
	dossier_button.pressed.connect(_toggle_dossiers)
	hud.add_child(dossier_button)

	dossier_panel = PanelContainer.new()
	dossier_panel.position = Vector2(25, 105)
	dossier_panel.size = Vector2(390, 390)
	dossier_panel.visible = false
	hud.add_child(dossier_panel)
	var dossier_text := Label.new()
	dossier_text.text = "DOSSIER PERSONNEL\n\nIdentité : à compléter\nNationalité : Burkinabè\nVille de départ : Ouagadougou\n\nÉTUDES\nNiveau : candidat au BAC\nRésultat : en attente\nOrientation : à déterminer\n\nFINANCES\nSolde : à définir\nRevenus : aucun\n\nPARCOURS\nVotre histoire commencera à la création du personnage."
	dossier_text.add_theme_font_size_override("font_size", 18)
	dossier_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dossier_panel.add_child(dossier_text)

	var controls := HBoxContainer.new()
	controls.position = Vector2(24, -95)
	controls.anchor_top = 1.0
	controls.anchor_bottom = 1.0
	controls.add_theme_constant_override("separation", 8)
	hud.add_child(controls)
	var directions := [
		["◀", Vector2(-1, 0)],
		["▲", Vector2(0, -1)],
		["▼", Vector2(0, 1)],
		["▶", Vector2(1, 0)]
	]
	for item in directions:
		var button := Button.new()
		button.text = item[0]
		button.custom_minimum_size = Vector2(64, 64)
		button.button_down.connect(_set_move.bind(item[1]))
		button.button_up.connect(_set_move.bind(Vector2.ZERO))
		controls.add_child(button)

	intro_panel = PanelContainer.new()
	intro_panel.set_anchors_preset(Control.PRESET_CENTER)
	intro_panel.position = Vector2(-260, -155)
	intro_panel.size = Vector2(520, 310)
	hud.add_child(intro_panel)
	var intro_box := VBoxContainer.new()
	intro_box.add_theme_constant_override("separation", 14)
	intro_panel.add_child(intro_box)
	var intro_title := Label.new()
	intro_title.text = "BIENVENUE DANS AFRICA LIFE"
	intro_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_title.add_theme_font_size_override("font_size", 26)
	intro_box.add_child(intro_title)
	var intro_desc := Label.new()
	intro_desc.text = "Une nouvelle vie commence à Ouagadougou.\nExplorez cette première zone et consultez votre dossier."
	intro_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_box.add_child(intro_desc)
	var start_button := Button.new()
	start_button.text = "COMMENCER"
	start_button.custom_minimum_size = Vector2(0, 58)
	start_button.pressed.connect(_start_game)
	intro_box.add_child(start_button)

func _make_button(caption: String, pos: Vector2, dimensions: Vector2) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = dimensions
	return button

func _set_move(direction: Vector2) -> void:
	if player and player.has_method("set_touch_direction"):
		player.set_touch_direction(direction)

func _start_game() -> void:
	intro_panel.visible = false
	_set_game_active(true)
	status_label.text = "Jour 1  •  Ouagadougou, Burkina Faso"

func _set_game_active(active: bool) -> void:
	if player:
		player.set_physics_process(active)

func _toggle_dossiers() -> void:
	dossier_panel.visible = not dossier_panel.visible
