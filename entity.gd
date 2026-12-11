extends CharacterBody3D

signal caught_player

@export var inactive_speed: float = 0.0
@export var chase_speed: float = 3.35
@export var gravity: float = 20.0
@export var catch_distance: float = 1.35

var active := false
var target: CharacterBody3D
var _has_caught := false


func _ready() -> void:
	name = "TheWatcher"
	floor_snap_length = 0.25

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 2.0
	collision.shape = capsule
	collision.position.y = 1.0
	add_child(collision)

	var visual := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.42
	mesh.height = 2.0
	visual.mesh = mesh
	visual.position.y = 1.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.035, 0.025, 0.035)
	material.emission_enabled = true
	material.emission = Color(0.22, 0.008, 0.025)
	material.roughness = 0.9
	visual.material_override = material
	add_child(visual)

	var eye_light := OmniLight3D.new()
	eye_light.position = Vector3(0, 1.45, -0.32)
	eye_light.light_color = Color(1.0, 0.025, 0.035)
	eye_light.light_energy = 0.65
	eye_light.omni_range = 2.2
	add_child(eye_light)

	target = get_tree().get_first_node_in_group("player") as CharacterBody3D
	if target == null:
		# Main scene adds the player before this entity; defer one frame for group lookup.
		await get_tree().process_frame
		target = get_tree().get_first_node_in_group("player") as CharacterBody3D


func activate() -> void:
	active = true


func _physics_process(delta: float) -> void:
	if not active or _has_caught:
		if not is_on_floor():
			velocity.y -= gravity * delta
			move_and_slide()
		return

	if not is_instance_valid(target):
		target = get_tree().get_first_node_in_group("player") as CharacterBody3D
		if not is_instance_valid(target):
			return

	var offset := target.global_position - global_position
	offset.y = 0.0
	var distance := offset.length()

	if distance <= catch_distance:
		_has_caught = true
		caught_player.emit()
		return

	var direction := offset.normalized()
	velocity.x = direction.x * chase_speed
	velocity.z = direction.z * chase_speed
	if direction.length() > 0.01:
		look_at(global_position + direction, Vector3.UP)

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	move_and_slide()
