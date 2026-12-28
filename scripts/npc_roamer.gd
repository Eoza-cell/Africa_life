class_name NPCRoamer
extends Node3D

var route: PackedVector3Array = PackedVector3Array()
var route_index := 0
var walk_speed := 1.0
var phase := 0.0
var body_mesh: MeshInstance3D
var head_mesh: MeshInstance3D

func setup(points: PackedVector3Array, outfit: Color, speed: float = 1.0) -> void:
	route = points
	walk_speed = speed
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.28
	capsule.height = 1.35
	body.mesh = capsule
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = outfit
	body.material_override = body_material
	body.position.y = 0.78
	add_child(body)
	body_mesh = body

	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.22
	sphere.height = 0.44
	head.mesh = sphere
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color("#8b573a")
	head.material_override = skin
	head.position.y = 1.58
	add_child(head)
	head_mesh = head
	if not route.is_empty():
		global_position = route[0]

func _process(delta: float) -> void:
	if route.size() < 2:
		return
	phase += delta * 7.0
	var target := route[route_index]
	var offset := target - global_position
	offset.y = 0.0
	if offset.length() < 0.35:
		route_index = (route_index + 1) % route.size()
		return
	var direction := offset.normalized()
	global_position += direction * walk_speed * delta
	rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), delta * 5.0)
	if body_mesh:
		body_mesh.position.y = 0.78 + absf(sin(phase)) * 0.035
	if head_mesh:
		head_mesh.position.y = 1.58 + absf(sin(phase)) * 0.02
