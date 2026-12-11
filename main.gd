extends Node3D

const PLAYER_SCENE_SCRIPT := preload("res://scripts/player.gd")
const ENTITY_SCENE_SCRIPT := preload("res://scripts/entity.gd")

var player: CharacterBody3D
var entity: CharacterBody3D
var clue: Node3D
var exit_marker: Marker3D
var objective_label: Label
var status_label: Label
var interaction_label: Label
var ended := false
var clue_found := false
var mobile_controls: Control


func _ready() -> void:
	_setup_input()
	_build_environment()
	_build_world()
	_build_player()
	_build_clue()
	_build_entity()
	_build_exit()
	_build_ui()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not OS.has_feature("mobile") else Input.MOUSE_MODE_VISIBLE


func _process(_delta: float) -> void:
	if ended or not is_instance_valid(player):
		return

	var clue_distance := player.global_position.distance_to(clue.global_position)
	var exit_distance := player.global_position.distance_to(exit_marker.global_position)

	if not clue_found and clue_distance <= 2.4:
		interaction_label.text = "E / INTERACT  —  Pick up the note"
	else:
		interaction_label.text = ""

	if Input.is_action_just_pressed("interact") and not clue_found and clue_distance <= 2.4:
		_collect_clue()

	if clue_found and exit_distance <= 2.8:
		_finish_game(true)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if not OS.has_feature("mobile"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventKey and event.pressed and event.keycode == KEY_R and ended:
		get_tree().reload_current_scene()


func _setup_input() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("interact", KEY_E)
	_add_key_action("sprint", KEY_SHIFT)


func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action_name, event)


func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.20, 0.24, 0.25)
	environment.ambient_light_energy = 0.42
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.20, 0.25, 0.27)
	environment.fog_density = 0.025
	environment.fog_sky_affect = 0.7
	world_environment.environment = environment
	add_child(world_environment)

	var moonlight := DirectionalLight3D.new()
	moonlight.rotation_degrees = Vector3(-35.0, -25.0, 0.0)
	moonlight.light_color = Color(0.56, 0.63, 0.72)
	moonlight.light_energy = 0.38
	moonlight.shadow_enabled = true
	add_child(moonlight)


func _build_world() -> void:
	_add_box("Ground", Vector3(0, -0.25, 0), Vector3(44, 0.5, 48), Color(0.105, 0.13, 0.115))
	_add_box("Village road", Vector3(0, 0.015, 0), Vector3(4.0, 0.04, 43), Color(0.24, 0.22, 0.18), false)

	_add_house(Vector3(-6.0, 0, 2.0), Color(0.25, 0.22, 0.19))
	_add_house(Vector3(6.0, 0, -5.0), Color(0.22, 0.25, 0.22))
	_add_house(Vector3(-6.5, 0, -11.0), Color(0.28, 0.23, 0.19))

	var tree_positions: Array[Vector3] = [
		Vector3(-12, 0, 9), Vector3(12, 0, 8), Vector3(-13, 0, -4),
		Vector3(13, 0, -13), Vector3(-11, 0, -17), Vector3(10, 0, 17),
		Vector3(-17, 0, 2), Vector3(17, 0, -4), Vector3(15, 0, 15)
	]
	for tree_position in tree_positions:
		_add_tree(tree_position)

	_add_box("North boundary", Vector3(0, 1.2, -23.5), Vector3(44, 2.4, 0.5), Color(0.08, 0.10, 0.09))
	_add_box("South boundary", Vector3(0, 1.2, 23.5), Vector3(44, 2.4, 0.5), Color(0.08, 0.10, 0.09))
	_add_box("West boundary", Vector3(-21.5, 1.2, 0), Vector3(0.5, 2.4, 48), Color(0.08, 0.10, 0.09))
	_add_box("East boundary", Vector3(21.5, 1.2, 0), Vector3(0.5, 2.4, 48), Color(0.08, 0.10, 0.09))


func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCENE_SCRIPT)
	player.position = Vector3(0, 0, 15)
	add_child(player)


func _build_clue() -> void:
	clue = Node3D.new()
	clue.name = "Missing girl's note"
	clue.position = Vector3(-6.0, 0.85, 1.2)
	add_child(clue)

	var note := MeshInstance3D.new()
	var note_mesh := BoxMesh.new()
	note_mesh.size = Vector3(0.42, 0.58, 0.07)
	note.mesh = note_mesh
	var note_material := StandardMaterial3D.new()
	note_material.albedo_color = Color(0.78, 0.68, 0.48)
	note_material.emission_enabled = true
	note_material.emission = Color(0.16, 0.10, 0.035)
	note.material_override = note_material
	clue.add_child(note)

	var glow := OmniLight3D.new()
	glow.position = Vector3(0, 0.2, 0)
	glow.light_color = Color(1.0, 0.65, 0.28)
	glow.light_energy = 0.45
	glow.omni_range = 3.0
	clue.add_child(glow)


func _build_entity() -> void:
	entity = CharacterBody3D.new()
	entity.name = "The Watcher"
	entity.set_script(ENTITY_SCENE_SCRIPT)
	entity.position = Vector3(0, 0, -10)
	add_child(entity)
	entity.connect("caught_player", Callable(self, "_on_player_caught"))


func _build_exit() -> void:
	exit_marker = Marker3D.new()
	exit_marker.name = "Village Gate Exit"
	exit_marker.position = Vector3(0, 0, -21)
	add_child(exit_marker)

	_add_box("Gate left post", Vector3(-2.4, 1.6, -21), Vector3(0.35, 3.2, 0.4), Color(0.20, 0.15, 0.11))
	_add_box("Gate right post", Vector3(2.4, 1.6, -21), Vector3(0.35, 3.2, 0.4), Color(0.20, 0.15, 0.11))
	_add_box("Gate top beam", Vector3(0, 3.1, -21), Vector3(5.1, 0.4, 0.5), Color(0.20, 0.15, 0.11))


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	objective_label = Label.new()
	objective_label.position = Vector2(24, 18)
	objective_label.size = Vector2(900, 48)
	objective_label.text = "OBJECTIVE: Search the abandoned house for the girl's note."
	objective_label.add_theme_font_size_override("font_size", 22)
	objective_label.add_theme_color_override("font_color", Color(0.94, 0.92, 0.84))
	root.add_child(objective_label)

	status_label = Label.new()
	status_label.position = Vector2(24, 57)
	status_label.size = Vector2(900, 36)
	status_label.text = "WASD / LEFT STICK: Move   •   Mouse / RIGHT SIDE: Look   •   E: Interact"
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override("font_color", Color(0.72, 0.78, 0.78))
	root.add_child(status_label)

	interaction_label = Label.new()
	interaction_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	interaction_label.position = Vector2(-210, -105)
	interaction_label.size = Vector2(420, 40)
	interaction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interaction_label.add_theme_font_size_override("font_size", 19)
	interaction_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.52))
	root.add_child(interaction_label)

	var crosshair := Label.new()
	crosshair.text = "+"
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.position = Vector2(-8, -17)
	crosshair.add_theme_font_size_override("font_size", 26)
	crosshair.add_theme_color_override("font_color", Color(0.9, 0.9, 0.86, 0.8))
	root.add_child(crosshair)

	if OS.has_feature("mobile"):
		_add_touch_button(root, "▲", "move_forward", 24, -214)
		_add_touch_button(root, "▼", "move_back", 24, -94)
		_add_touch_button(root, "◀", "move_left", -36, -154)
		_add_touch_button(root, "▶", "move_right", 84, -154)
		_add_touch_button(root, "E", "interact", -112, -132, true)
		_add_touch_button(root, "RUN", "sprint", -112, -220, true)


func _add_touch_button(root: Control, caption: String, action_name: String, x_offset: float, y_offset: float, right_side := false) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(64, 64)
	button.add_theme_font_size_override("font_size", 20)
	button.modulate = Color(1, 1, 1, 0.78)
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	if right_side:
		button.anchor_left = 1.0
		button.anchor_right = 1.0
		button.offset_left = x_offset
		button.offset_right = x_offset + 64
	else:
		button.offset_left = x_offset + 28
		button.offset_right = x_offset + 92
	button.offset_top = y_offset
	button.offset_bottom = y_offset + 64
	button.button_down.connect(func() -> void: Input.action_press(action_name))
	button.button_up.connect(func() -> void: Input.action_release(action_name))
	root.add_child(button)


func _add_house(center: Vector3, wall_color: Color) -> void:
	# A simple open-front blockout house. The front gap is the doorway.
	_add_box("House rear wall", center + Vector3(0, 1.25, -2.0), Vector3(5.2, 2.5, 0.25), wall_color)
	_add_box("House left wall", center + Vector3(-2.5, 1.25, 0), Vector3(0.25, 2.5, 4.2), wall_color)
	_add_box("House right wall", center + Vector3(2.5, 1.25, 0), Vector3(0.25, 2.5, 4.2), wall_color)
	_add_box("House front left", center + Vector3(-1.9, 1.25, 2.0), Vector3(1.4, 2.5, 0.25), wall_color)
	_add_box("House front right", center + Vector3(1.9, 1.25, 2.0), Vector3(1.4, 2.5, 0.25), wall_color)
	_add_box("House roof", center + Vector3(0, 2.8, 0), Vector3(5.8, 0.35, 4.8), Color(0.13, 0.10, 0.085))


func _add_tree(at: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.18
	trunk_mesh.bottom_radius = 0.30
	trunk_mesh.height = 2.8
	trunk.mesh = trunk_mesh
	trunk.position = at + Vector3(0, 1.4, 0)
	_set_material(trunk, Color(0.17, 0.12, 0.085))
	add_child(trunk)

	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.35
	crown_mesh.height = 2.3
	crown.mesh = crown_mesh
	crown.position = at + Vector3(0, 3.0, 0)
	_set_material(crown, Color(0.075, 0.13, 0.09))
	add_child(crown)


func _add_box(label: String, at: Vector3, dimensions: Vector3, color: Color, solid := true) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var box_mesh := BoxMesh.new()
	box_mesh.size = dimensions
	mesh_instance.mesh = box_mesh
	_set_material(mesh_instance, color)
	mesh_instance.position = at
	add_child(mesh_instance)

	if solid:
		var body := StaticBody3D.new()
		body.name = label + " Collision"
		body.position = at
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		body.add_child(collision)
		add_child(body)


func _set_material(mesh_instance: MeshInstance3D, color: Color) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	mesh_instance.material_override = material


func _collect_clue() -> void:
	clue_found = true
	clue.visible = false
	entity.call("activate")
	objective_label.text = "OBJECTIVE: The note mentions the village gate. Escape!"
	status_label.text = "You found her note. Something has awakened in the village."


func _finish_game(success: bool) -> void:
	ended = true
	if success:
		objective_label.text = "PROTOTYPE COMPLETE"
		status_label.text = "You escaped the village with the note. Press R to restart."
	else:
		objective_label.text = "TEST FAILED"
		status_label.text = "The Watcher caught you. Press R to try again."


func _on_player_caught() -> void:
	if not ended:
		_finish_game(false)
