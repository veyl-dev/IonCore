extends CharacterBody3D

const SPEED := 6.0
const JUMP_VELOCITY := 5.2
const LOOK_SENSITIVITY := 0.0025
const Palette = preload("res://scripts/ion_palette.gd")
const IonAudioScript = preload("res://scripts/ion_audio.gd")

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var touch_move := Vector2.ZERO
var camera: Camera3D
var lantern: OmniLight3D
var pitch := 0.0
var camera_rest_position := Vector3.ZERO
var shake_timer := 0.0
var shake_strength := 0.0
var shake_phase := 0.0
var hud
var hand_rig: Node3D
var hand_clock := 0.0
var hand_action_timer := 0.0
var footstep_timer := 0.0

func _ready() -> void:
	add_to_group("player")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_physics_process(false)
	set_process_unhandled_input(false)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.58, 0)
	camera_rest_position = camera.position
	camera.current = true
	add_child(camera)
	lantern = OmniLight3D.new()
	lantern.position = Vector3(0, 0.05, -0.25)
	lantern.light_color = Color(0.45, 0.85, 1.0)
	lantern.light_energy = 1.8
	lantern.omni_range = 13.0
	lantern.visible = false
	camera.add_child(lantern)
	hud = preload("res://scripts/hud.gd").new()
	add_child(hud)
	hud.player = self
	hud.minimap.player_ref = self
	_add_first_person_gloves()

func _process(delta: float) -> void:
	if not is_instance_valid(camera):
		return
	if shake_timer > 0.0:
		shake_timer = maxf(0.0, shake_timer - delta)
		shake_phase += delta * 42.0
		var fade := shake_timer / 0.22
		var offset := Vector3(sin(shake_phase) * shake_strength, cos(shake_phase * 1.31) * shake_strength * 0.62, 0.0) * fade
		camera.position = camera_rest_position + offset
	else:
		camera.position = camera_rest_position
		shake_strength = 0.0
	if is_instance_valid(hand_rig):
		hand_clock += delta
		hand_action_timer = maxf(0.0, hand_action_timer - delta)
		var movement := clampf(Vector2(velocity.x, velocity.z).length() / SPEED, 0.0, 1.0)
		var bob := sin(hand_clock * (4.0 + movement * 7.0)) * 0.012 * movement
		var action_weight := clampf(hand_action_timer / 0.22, 0.0, 1.0)
		hand_rig.position = Vector3(0.0, bob, -action_weight * 0.075)
		hand_rig.rotation.x = action_weight * -0.22

func trigger_camera_shake(strength: float, duration: float = 0.18) -> void:
	shake_strength = maxf(shake_strength, clampf(strength, 0.0, 0.14))
	shake_timer = maxf(shake_timer, clampf(duration, 0.04, 0.5))

func on_damage_feedback(amount: float) -> void:
	trigger_camera_shake(clampf(amount / 90.0, 0.035, 0.12), 0.24)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		apply_look(event.relative)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not OS.has_feature("mobile"):
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_ESCAPE:
				if is_instance_valid(hud) and hud.has_method("open_pause_menu"):
					hud.open_pause_menu()
				else:
					Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_1:
				if is_instance_valid(hud): hud.select_hotbar_slot(0)
				GameState.consume_berry()
			KEY_2:
				if is_instance_valid(hud): hud.select_hotbar_slot(1)
				GameState.craft_field_meal()
			KEY_3:
				if is_instance_valid(hud): hud.select_hotbar_slot(2)
				GameState.craft_flint_edge()
			KEY_4:
				if is_instance_valid(hud): hud.select_hotbar_slot(3)
				GameState.consume_field_meal()
			KEY_R:
				GameState.trigger_resonance()
			KEY_L:
				toggle_lantern()
			KEY_B:
				place_beacon()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	input_vec = (input_vec + touch_move).limit_length(1.0)
	var direction := (transform.basis * Vector3(input_vec.x, 0, input_vec.y)).normalized()
	if direction.length_squared() > 0.001:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * 5.0 * delta)
	move_and_slide()
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and horizontal_speed > 0.75:
		footstep_timer -= delta
		if footstep_timer <= 0.0:
			IonAudioScript.play(self, "step")
			_spawn_footstep_dust()
			footstep_timer = 0.46
	else:
		footstep_timer = minf(footstep_timer, 0.12)
	if Input.is_action_just_pressed("interact"):
		interact()
	if Input.is_action_just_pressed("attack"):
		attack()

func _spawn_footstep_dust() -> void:
	var dust := CPUParticles3D.new()
	dust.name = "IonSoilFootstepDust"
	dust.amount = 3 if OS.has_feature("mobile") else 5
	dust.lifetime = 0.22
	dust.one_shot = true
	dust.explosiveness = 0.9
	dust.emitting = true
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3.UP
	process.spread = 65.0
	process.gravity = Vector3(0, -0.55, 0)
	process.initial_velocity_min = 0.18
	process.initial_velocity_max = 0.48
	process.scale_min = 0.35
	process.scale_max = 0.7
	process.color = Color("#6c9a9a")
	dust.process_material = process
	var mote_mesh := SphereMesh.new()
	mote_mesh.radius = 0.035
	mote_mesh.height = 0.07
	var mote_material := StandardMaterial3D.new()
	mote_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mote_material.albedo_color = Color("#8eb6b5")
	mote_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mote_mesh.material = mote_material
	dust.draw_pass_1 = mote_mesh
	dust.position = Vector3(0, 0.12, 0.1)
	add_child(dust)
	dust.finished.connect(dust.queue_free)

func apply_look(delta_pixels: Vector2) -> void:
	rotate_y(-delta_pixels.x * LOOK_SENSITIVITY)
	pitch = clampf(pitch - delta_pixels.y * LOOK_SENSITIVITY, -1.45, 1.45)
	camera.rotation.x = pitch

func _camera_ray(max_distance: float) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(
		camera.global_position,
		camera.global_position - camera.global_transform.basis.z * max_distance
	)
	query.exclude = [get_rid()]
	query.collide_with_areas = true
	return get_world_3d().direct_space_state.intersect_ray(query)

func interact() -> void:
	var hit := _camera_ray(4.5)
	if hit.is_empty():
		GameState.message_requested.emit("Nothing within reach.")
		return
	var target = hit.get("collider")
	if target != null and target.is_in_group("player_structure") and target.has_method("dismantle"):
		target.dismantle()
	elif target != null and target.is_in_group("harvestable") and target.has_method("harvest"):
		target.harvest()
	elif target != null and target.is_in_group("npc") and target.has_method("interact"):
		target.interact()
	elif target != null and target.is_in_group("water"):
		IonAudioScript.play(self, "pickup")
		GameState.thirst = minf(100.0, GameState.thirst + 25.0)
		GameState.stats_changed.emit()
		GameState.message_requested.emit("You drank clean spring water.")

func place_beacon() -> void:
	var cost := {"Driftwood": 4, "Basalt Shard": 3, "Ion Shard": 1}
	if not GameState.has_items(cost):
		GameState.message_requested.emit("Field Beacon needs 4 Driftwood, 3 Basalt Shards, and 1 Ion Shard.")
		return
	var forward := -global_transform.basis.z
	var target_position := global_position + forward * 3.0
	var query := PhysicsRayQueryParameters3D.create(target_position + Vector3(0, 2, 0), target_position + Vector3(0, -8, 0))
	query.exclude = [get_rid()]
	query.collide_with_areas = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		GameState.message_requested.emit("There is no stable ground for a beacon here.")
		return
	var surface = hit.get("collider")
	if surface != null and (surface.is_in_group("harvestable") or surface.is_in_group("hostile") or surface.is_in_group("npc") or surface.is_in_group("player_structure")):
		GameState.message_requested.emit("Choose a clear patch of ground.")
		return
	var placement: Vector3 = hit.position + Vector3(0, 0.05, 0)
	for existing in GameState.placed_beacons:
		if existing.distance_to(placement) < 4.0:
			GameState.message_requested.emit("Field Beacons need more space between them.")
			return
	GameState.spend_items(cost)
	var beacon = StaticBody3D.new()
	beacon.set_script(preload("res://scripts/beacon.gd"))
	beacon.position = placement
	get_tree().current_scene.add_child(beacon)
	GameState.register_beacon(placement)
	IonAudioScript.play(self, "confirm")
	GameState.message_requested.emit("Field Beacon deployed. Interact with it to dismantle it.")

func toggle_lantern() -> void:
	if int(GameState.inventory.get("Ion Lantern", 0)) <= 0:
		GameState.message_requested.emit("You have not earned an Ion Lantern yet.")
		return
	lantern.visible = not lantern.visible
	IonAudioScript.play(self, "tap")
	GameState.message_requested.emit("Ion Lantern " + ("on." if lantern.visible else "off."))

func attack() -> void:
	IonAudioScript.play(self, "strike")
	hand_action_timer = 0.22
	var hit := _camera_ray(3.0)
	if hit.is_empty():
		GameState.message_requested.emit("Your strike hits nothing useful.")
		return
	var target = hit.get("collider")
	if target != null and target.is_in_group("hostile") and target.has_method("take_damage"):
		target.take_damage(45.0 if GameState.flint_edge_unlocked else 25.0)
		trigger_camera_shake(0.018, 0.1)
	else:
		GameState.message_requested.emit("Your strike hits nothing useful.")

func _add_first_person_gloves() -> void:
	hand_rig = Node3D.new()
	hand_rig.name = "IonCoreExpeditionGauntlets"
	camera.add_child(hand_rig)

	var skin_colors := [Color("#58c9d8"), Color("#d99b65"), Color("#b88be8"), Color("#83c69a"), Color("#e2d9c5"), Color("#d66d76")]
	var skin_material := StandardMaterial3D.new()
	skin_material.albedo_color = skin_colors[clampi(GameState.player_skin_index, 0, skin_colors.size() - 1)]
	skin_material.roughness = 0.64
	var armor_material := StandardMaterial3D.new()
	armor_material.albedo_color = Palette.DEEP_INDIGO
	armor_material.roughness = 0.38
	armor_material.metallic = 0.24
	var trim_material := StandardMaterial3D.new()
	trim_material.albedo_color = Palette.CYAN_DEEP
	trim_material.roughness = 0.22
	trim_material.metallic = 0.12
	trim_material.emission_enabled = true
	trim_material.emission = Palette.CYAN_DEEP
	trim_material.emission_energy_multiplier = 1.25

	for side in [-1.0, 1.0]:
		var hand := Node3D.new()
		hand.name = "LeftGauntlet" if side < 0.0 else "RightGauntlet"
		hand.position = Vector3(side * 0.34, -0.42, -0.56)
		hand.rotation_degrees.y = side * -5.0
		hand_rig.add_child(hand)

		var forearm := MeshInstance3D.new()
		var forearm_mesh := CapsuleMesh.new()
		forearm_mesh.radius = 0.105
		forearm_mesh.height = 0.44
		forearm_mesh.radial_segments = 6
		forearm.mesh = forearm_mesh
		forearm.rotation_degrees.x = 90.0
		forearm.position = Vector3(0, -0.005, 0.17)
		forearm.material_override = armor_material
		hand.add_child(forearm)

		var shell := MeshInstance3D.new()
		var shell_mesh := PrismMesh.new()
		shell_mesh.size = Vector3(0.25, 0.18, 0.34)
		shell.mesh = shell_mesh
		shell.position = Vector3(0, 0.005, -0.055)
		shell.material_override = armor_material
		hand.add_child(shell)

		var palm := MeshInstance3D.new()
		var palm_mesh := BoxMesh.new()
		palm_mesh.size = Vector3(0.18, 0.1, 0.22)
		palm.mesh = palm_mesh
		palm.position = Vector3(0, -0.105, -0.19)
		palm.material_override = skin_material
		hand.add_child(palm)

		for finger_index in range(4):
			var finger := MeshInstance3D.new()
			var finger_mesh := BoxMesh.new()
			finger_mesh.size = Vector3(0.034, 0.055, 0.12)
			finger.mesh = finger_mesh
			finger.position = Vector3(-0.064 + float(finger_index) * 0.043, -0.145, -0.31)
			finger.material_override = armor_material
			hand.add_child(finger)

		var dorsal_plate := MeshInstance3D.new()
		var plate_mesh := PrismMesh.new()
		plate_mesh.size = Vector3(0.19, 0.045, 0.2)
		dorsal_plate.mesh = plate_mesh
		dorsal_plate.position = Vector3(0, 0.105, -0.055)
		dorsal_plate.material_override = skin_material
		hand.add_child(dorsal_plate)

		var ion_inlay := MeshInstance3D.new()
		var inlay_mesh := BoxMesh.new()
		inlay_mesh.size = Vector3(0.14, 0.022, 0.045)
		ion_inlay.mesh = inlay_mesh
		ion_inlay.position = Vector3(0, 0.135, -0.06)
		ion_inlay.material_override = trim_material
		hand.add_child(ion_inlay)

		var wrist_ring := MeshInstance3D.new()
		var ring_mesh := CylinderMesh.new()
		ring_mesh.top_radius = 0.13
		ring_mesh.bottom_radius = 0.13
		ring_mesh.height = 0.055
		ring_mesh.radial_segments = 8
		wrist_ring.mesh = ring_mesh
		wrist_ring.rotation_degrees.x = 90.0
		wrist_ring.position = Vector3(0, 0, 0.28)
		wrist_ring.material_override = trim_material
		hand.add_child(wrist_ring)
