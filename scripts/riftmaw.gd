extends CharacterBody3D

@export var creature_kind := "Riftmaw"
@export var move_speed := 2.7
@export var aggro_range := 28.0
@export var max_health := 70.0
@export var attack_damage := 8.0
@export var reward_item := "Ion Shard"
@export var reward_amount := 1

var health := 70.0
var attack_timer := 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var target: Node3D
var name_tag: Label3D
var body_material: StandardMaterial3D
var body_base_color := Color("#0b1a20")

func _ready() -> void:
	add_to_group("hostile")
	health = max_health
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.62
	capsule.height = 1.7
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.85
	add_child(collision)

	var body := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.78
	mesh.height = 1.35
	body.mesh = mesh
	body.scale = Vector3(1.0, 0.92, 1.28)
	body_material = StandardMaterial3D.new()
	body_base_color = Color(0.11, 0.16, 0.2) if creature_kind == "Riftmaw" else Color(0.25, 0.11, 0.07)
	body_material.albedo_color = body_base_color
	body_material.roughness = 0.55
	body.material_override = body_material
	body.position.y = 0.82
	add_child(body)

	var skull := MeshInstance3D.new()
	var skull_mesh := SphereMesh.new()
	skull_mesh.radius = 0.43
	skull_mesh.height = 0.58
	skull.mesh = skull_mesh
	skull.position = Vector3(0, 1.12, -0.62)
	skull.scale = Vector3(1.0, 0.85, 1.15)
	skull.material_override = body_material
	add_child(skull)

	for side in [-1.0, 1.0]:
		var horn := MeshInstance3D.new()
		var horn_mesh := CylinderMesh.new()
		horn_mesh.top_radius = 0.015
		horn_mesh.bottom_radius = 0.17
		horn_mesh.height = 0.62
		horn.mesh = horn_mesh
		horn.position = Vector3(side * 0.29, 1.48, -0.55)
		horn.rotation_degrees = Vector3(-24, 0, side * 24)
		var horn_mat := StandardMaterial3D.new()
		horn_mat.albedo_color = Color("#273944") if creature_kind == "Riftmaw" else Color("#4a2116")
		horn.material_override = horn_mat
		add_child(horn)

	for side in [-1.0, 1.0]:
		var limb := MeshInstance3D.new()
		var limb_mesh := CapsuleMesh.new()
		limb_mesh.radius = 0.16
		limb_mesh.height = 0.78
		limb.mesh = limb_mesh
		limb.position = Vector3(side * 0.53, 0.46, 0.08)
		limb.rotation_degrees.z = side * 18
		limb.material_override = body_material
		add_child(limb)

	var eye := MeshInstance3D.new()
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.12
	eye_mesh.height = 0.24
	eye.mesh = eye_mesh
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.08, 0.85, 1.0) if creature_kind == "Riftmaw" else Color(1.0, 0.26, 0.06)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(0.03, 0.55, 0.9) if creature_kind == "Riftmaw" else Color(0.8, 0.12, 0.015)
	eye.material_override = eye_mat
	eye.position = Vector3(0, 1.17, -0.98)
	add_child(eye)

	var glow := OmniLight3D.new()
	glow.position = Vector3(0, 1.05, -0.98)
	glow.light_color = Color(0.05, 0.65, 0.9) if creature_kind == "Riftmaw" else Color(1.0, 0.2, 0.04)
	glow.light_energy = 0.45
	glow.omni_range = 3.0
	add_child(glow)

	name_tag = Label3D.new()
	name_tag.text = creature_kind
	name_tag.font_size = 18
	name_tag.pixel_size = 0.0045
	name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_tag.outline_size = 6
	name_tag.outline_modulate = Color(0.015, 0.035, 0.045, 0.95)
	name_tag.position.y = 2.0
	name_tag.modulate = Color(0.35, 0.85, 1.0) if creature_kind == "Riftmaw" else Color(1.0, 0.45, 0.2)
	add_child(name_tag)
	name_tag.visible = false

func _physics_process(delta: float) -> void:
	if is_instance_valid(target):
		name_tag.visible = global_position.distance_to(target.global_position) < 11.0
	attack_timer = maxf(0.0, attack_timer - delta)
	if not is_instance_valid(target):
		var players := get_tree().get_nodes_in_group("player")
		if not players.is_empty():
			target = players[0] as Node3D
	if not is_on_floor():
		velocity.y -= gravity * delta
	if is_instance_valid(target):
		var offset := target.global_position - global_position
		offset.y = 0.0
		var distance := offset.length()
		if distance <= aggro_range and distance > 1.5:
			var direction := offset.normalized()
			velocity.x = direction.x * move_speed
			velocity.z = direction.z * move_speed
			look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
		elif distance <= 1.5:
			velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
			if attack_timer <= 0.0:
				GameState.take_damage(attack_damage)
				attack_timer = 1.6
		else:
			velocity.x = move_toward(velocity.x, 0.0, move_speed * 2.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, move_speed * 2.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * delta)
	move_and_slide()

func take_damage(amount: float) -> void:
	health -= amount
	_spawn_hit_sparks()
	_flash_hit()
	if health <= 0.0:
		GameState.add_item(reward_item, reward_amount)
		GameState.message_requested.emit("%s defeated. +%d %s" % [creature_kind, reward_amount, reward_item])
		queue_free()

func _flash_hit() -> void:
	if not is_instance_valid(body_material):
		return
	var flash_tween := create_tween()
	flash_tween.tween_property(body_material, "albedo_color", Color("#e9fbff"), 0.055)
	flash_tween.tween_property(body_material, "albedo_color", body_base_color, 0.16)

func _spawn_hit_sparks() -> void:
	var sparks := CPUParticles3D.new()
	sparks.name = "CreatureHitSparks"
	sparks.amount = 8 if OS.has_feature("mobile") else 14
	sparks.lifetime = 0.28
	sparks.one_shot = true
	sparks.explosiveness = 1.0
	sparks.emitting = true
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3.UP
	process.spread = 180.0
	process.gravity = Vector3(0, -4.5, 0)
	process.initial_velocity_min = 1.2
	process.initial_velocity_max = 3.4
	process.scale_min = 0.55
	process.scale_max = 1.0
	sparks.process_material = process
	var spark_mesh := SphereMesh.new()
	spark_mesh.radius = 0.055
	spark_mesh.height = 0.11
	var spark_material := StandardMaterial3D.new()
	spark_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_material.albedo_color = Color("#63dff2") if creature_kind == "Riftmaw" else Color("#ff9a52")
	spark_material.emission_enabled = true
	spark_material.emission = spark_material.albedo_color
	spark_mesh.material = spark_material
	sparks.draw_pass_1 = spark_mesh
	sparks.position = global_position + Vector3(0, 1.0, 0)
	sparks.finished.connect(sparks.queue_free)
	get_tree().current_scene.add_child(sparks)
