extends CharacterBody3D

@export var move_speed: float = 4.6
@export var acceleration: float = 18.0
@export var gravity_strength: float = 20.0
@export var rotation_speed: float = 10.0

var touch_direction := Vector2.ZERO
var movement_enabled := false

func _physics_process(delta: float) -> void:
	if not movement_enabled:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
		if not is_on_floor():
			velocity.y -= gravity_strength * delta
		move_and_slide()
		return

	var keyboard := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var input_direction := (keyboard + touch_direction).limit_length(1.0)
	var direction := Vector3(input_direction.x, 0.0, input_direction.y)

	if direction.length_squared() > 0.0025:
		velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
		var target_transform := global_transform.looking_at(global_position + direction, Vector3.UP)
		global_transform.basis = global_transform.basis.slerp(target_transform.basis, rotation_speed * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

	if not is_on_floor():
		velocity.y -= gravity_strength * delta
	else:
		velocity.y = 0.0

	move_and_slide()

func set_touch_direction(value: Vector2) -> void:
	touch_direction = value.limit_length(1.0)

func set_movement_enabled(value: bool) -> void:
	movement_enabled = value
	if not value:
		touch_direction = Vector2.ZERO
