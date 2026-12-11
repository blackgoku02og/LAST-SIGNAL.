extends CharacterBody3D

@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6.2
@export var acceleration: float = 18.0
@export var gravity: float = 20.0
@export var mouse_sensitivity: float = 0.0022
@export var touch_sensitivity: float = 0.0035

var camera: Camera3D
var pitch := 0.0
var _touch_look_id := -1


func _ready() -> void:
	name = "Player"
	add_to_group("player")
	floor_snap_length = 0.25
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.36
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	camera = Camera3D.new()
	camera.name = "FirstPersonCamera"
	camera.position = Vector3(0, 1.58, 0)
	camera.current = true
	camera.fov = 78.0
	add_child(camera)

	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	var input_vector := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	).normalized()

	var direction := (global_transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	var target_speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var target_velocity := direction * target_speed

	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_look(event.relative, mouse_sensitivity)
	elif event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.38:
			_touch_look_id = event.index
		elif not event.pressed and event.index == _touch_look_id:
			_touch_look_id = -1
	elif event is InputEventScreenDrag and event.index == _touch_look_id:
		_rotate_look(event.relative, touch_sensitivity)


func _rotate_look(relative: Vector2, sensitivity: float) -> void:
	rotate_y(-relative.x * sensitivity)
	pitch = clampf(pitch - relative.y * sensitivity, deg_to_rad(-78.0), deg_to_rad(78.0))
	camera.rotation.x = pitch
