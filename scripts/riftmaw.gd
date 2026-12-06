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
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.62
	mesh.height = 1.7
	body.mesh = mesh
	var hide_mat := StandardMaterial3D.new()
	hide_mat.albedo_color = Color(0.11, 0.16, 0.2) if creature_kind == "Riftmaw" else Color(0.25, 0.11, 0.07)
	hide_mat.roughness = 0.55
	body.material_override = hide_mat
	body.position.y = 0.85
	add_child(body)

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
	eye.position = Vector3(0, 1.08, -0.54)
	add_child(eye)

	var glow := OmniLight3D.new()
	glow.position = Vector3(0, 1.0, -0.65)
	glow.light_color = Color(0.05, 0.65, 0.9) if creature_kind == "Riftmaw" else Color(1.0, 0.2, 0.04)
	glow.light_energy = 0.45
	glow.omni_range = 3.0
	add_child(glow)

	var name_tag := Label3D.new()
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
	if health <= 0.0:
		GameState.add_item(reward_item, reward_amount)
		GameState.message_requested.emit("%s defeated. +%d %s" % [creature_kind, reward_amount, reward_item])
		queue_free()
