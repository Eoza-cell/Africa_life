extends CharacterBody3D

@export var move_speed: float = 4.2
@export var gravity_strength: float = 18.0

var touch_direction := Vector2.ZERO

func _physics_process(delta: float) -> void:
	var keyboard := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(keyboard.x, 0.0, keyboard.y)
	direction += Vector3(touch_direction.x, 0.0, touch_direction.y)
	direction = direction.limit_length(1.0)

	if direction.length() > 0.05:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		look_at(global_position + Vector3(direction.x, 0.0, direction.z), Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)

	if not is_on_floor():
		velocity.y -= gravity_strength * delta
	else:
		velocity.y = 0.0

	move_and_slide()

func set_touch_direction(value: Vector2) -> void:
	touch_direction = value
