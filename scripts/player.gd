extends CharacterBody3D
const SPEED := 6.0
const JUMP_VELOCITY := 5.2
const LOOK_SENSITIVITY := 0.0025
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var touch_move := Vector2.ZERO
var touch_look := Vector2.ZERO
var look_delta := Vector2.ZERO
var camera: Camera3D\nvar lantern: OmniLight3D
var pitch := 0.0
var hud

func _ready() -> void:
	add_to_group("player")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not OS.has_feature("mobile") else Input.MOUSE_MODE_VISIBLE
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.58, 0)
	camera.current = true
	add_child(camera)
	hud = preload("res://scripts/hud.gd").new()
	add_child(hud)
	hud.player = self

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * LOOK_SENSITIVITY)
		pitch = clampf(pitch - event.relative.y * LOOK_SENSITIVITY, -1.45, 1.45)
		camera.rotation.x = pitch
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not OS.has_feature("mobile"):
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		if Input.is_action_just_pressed("jump"):
			velocity.y = JUMP_VELOCITY
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	input_vec += touch_move
	input_vec = input_vec.limit_length(1.0)
	var direction := (transform.basis * Vector3(input_vec.x, 0, input_vec.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * 5.0 * delta)
	move_and_slide()
	if Input.is_action_just_pressed("interact"):
		interact()
	if Input.is_action_just_pressed("attack"):
		attack()

func apply_look(delta_pixels: Vector2) -> void:
	rotate_y(-delta_pixels.x * LOOK_SENSITIVITY)
	pitch = clampf(pitch - delta_pixels.y * LOOK_SENSITIVITY, -1.45, 1.45)
	camera.rotation.x = pitch

func interact() -> void:
	var query := PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 4.5)
	query.collide_with_areas = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		GameState.message_requested.emit("Nothing within reach.")
		return
	var target = hit.get("collider")
	if target != null and target.is_in_group("harvestable") and target.has_method("harvest"):
		target.harvest()
	elif target != null and target.is_in_group("npc") and target.has_method("interact"):\n\t\ttarget.interact()\n\telif target != null and target.is_in_group("water"):
		GameState.thirst = minf(100.0, GameState.thirst + 25.0)
		GameState.stats_changed.emit()
		GameState.message_requested.emit("You drank clean spring water.")

func toggle_lantern() -> void:\n\tif not GameState.inventory.has("Ion Lantern") or int(GameState.inventory.get("Ion Lantern", 0)) <= 0:\n\t\tGameState.message_requested.emit("You have not earned an Ion Lantern yet.")\n\t\treturn\n\tlantern.visible = not lantern.visible\n\tGameState.message_requested.emit("Ion Lantern " + ("on." if lantern.visible else "off."))\n\nfunc attack() -> void:
	var query := PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 3.0)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var target = hit.get("collider")
		if target != null and target.is_in_group("hostile") and target.has_method("take_damage"):
			target.take_damage(45.0 if GameState.flint_edge_unlocked else 25.0)
		else:
			GameState.message_requested.emit("Your strike hits nothing useful.")
