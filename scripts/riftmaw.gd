extends CharacterBody3D

const Palette = preload("res://scripts/ion_palette.gd")
const IonAudioScript = preload("res://scripts/ion_audio.gd")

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
var body_base_color := Palette.DEEP_INDIGO
var torso_visual: MeshInstance3D
var head_visual: MeshInstance3D
var limb_visuals: Array[MeshInstance3D] = []
var core_material: StandardMaterial3D
var animation_clock := 0.0
var attack_pose := 0.0
var is_dead := false
var ai_state := "idle"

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

	var is_ash := creature_kind == "Ash Stalker"
	body_base_color = Palette.BASALT if is_ash else Palette.MIDNIGHT_TEAL
	var core_color := Palette.CRYSTAL_AMBER if is_ash else Palette.CRYSTAL_CYAN
	var glow_color := Palette.AMBER_DARK if is_ash else Palette.CYAN_DEEP

	# Broad shoulder silhouette, tapered low-poly torso, and plated back.
	torso_visual = MeshInstance3D.new()
	torso_visual.name = "ArmoredTorso"
	var torso_mesh := SphereMesh.new()
	torso_mesh.radius = 0.78
	torso_mesh.height = 1.42
	torso_mesh.radial_segments = 8
	torso_mesh.rings = 5
	torso_visual.mesh = torso_mesh
	torso_visual.scale = Vector3(1.0, 0.88, 1.3)
	torso_visual.position.y = 0.82
	body_material = StandardMaterial3D.new()
	body_material.albedo_color = body_base_color
	body_material.roughness = 0.72
	body_material.metallic = 0.08
	torso_visual.material_override = body_material
	add_child(torso_visual)

	for side in [-1.0, 1.0]:
		var shoulder := MeshInstance3D.new()
		var shoulder_mesh := PrismMesh.new()
		shoulder_mesh.size = Vector3(0.48, 0.38, 0.58)
		shoulder.mesh = shoulder_mesh
		shoulder.position = Vector3(side * 0.62, 1.12, -0.1)
		shoulder.rotation_degrees = Vector3(0, side * 12.0, side * -9.0)
		var armor_material := StandardMaterial3D.new()
		armor_material.albedo_color = Palette.DEEP_INDIGO if not is_ash else Color("#4a302c")
		armor_material.roughness = 0.58
		shoulder.material_override = armor_material
		add_child(shoulder)

	# Four jointed limbs create a readable, grounded creature gait.
	for limb_index in range(4):
		var side := -1.0 if limb_index % 2 == 0 else 1.0
		var front := -0.34 if limb_index < 2 else 0.38
		var limb := MeshInstance3D.new()
		limb.name = "Leg_%d" % limb_index
		var limb_mesh := CapsuleMesh.new()
		limb_mesh.radius = 0.16 if limb_index < 2 else 0.19
		limb_mesh.height = 0.76
		limb_mesh.radial_segments = 6
		limb.mesh = limb_mesh
		limb.position = Vector3(side * 0.48, 0.43, front)
		limb.rotation_degrees.z = side * 13.0
		limb.material_override = body_material
		add_child(limb)
		limb_visuals.append(limb)

	# Head, split jaw, backward horns, and twin luminous eyes.
	head_visual = MeshInstance3D.new()
	head_visual.name = "CrestedHead"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.46
	head_mesh.height = 0.62
	head_mesh.radial_segments = 8
	head_mesh.rings = 5
	head_visual.mesh = head_mesh
	head_visual.position = Vector3(0, 1.18, -0.68)
	head_visual.scale = Vector3(1.05, 0.86, 1.18)
	head_visual.material_override = body_material
	add_child(head_visual)

	var jaw := MeshInstance3D.new()
	var jaw_mesh := PrismMesh.new()
	jaw_mesh.size = Vector3(0.52, 0.22, 0.42)
	jaw.mesh = jaw_mesh
	jaw.position = Vector3(0, 0.91, -0.99)
	jaw.material_override = body_material
	add_child(jaw)

	for side in [-1.0, 1.0]:
		var horn := MeshInstance3D.new()
		var horn_mesh := PrismMesh.new()
		horn_mesh.size = Vector3(0.2, 0.72, 0.22)
		horn.mesh = horn_mesh
		horn.position = Vector3(side * 0.31, 1.55, -0.42)
		horn.rotation_degrees = Vector3(-24.0, 0.0, side * 25.0)
		var horn_material := StandardMaterial3D.new()
		horn_material.albedo_color = Palette.SOIL_MID if not is_ash else Palette.AMBER_DARK
		horn_material.roughness = 0.82
		horn.material_override = horn_material
		add_child(horn)

		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.105
		eye_mesh.height = 0.2
		eye_mesh.radial_segments = 6
		eye_mesh.rings = 3
		eye.mesh = eye_mesh
		var eye_material := StandardMaterial3D.new()
		eye_material.albedo_color = core_color
		eye_material.emission_enabled = true
		eye_material.emission = core_color
		eye_material.emission_energy_multiplier = 2.2
		eye.material_override = eye_material
		eye.position = Vector3(side * 0.2, 1.25, -1.055)
		add_child(eye)

	# A visible chest core makes the hostile readable at distance.
	var core := MeshInstance3D.new()
	core.name = "ResonanceCore"
	var core_mesh := PrismMesh.new()
	core_mesh.size = Vector3(0.36, 0.52, 0.2)
	core.mesh = core_mesh
	core.position = Vector3(0, 0.88, -0.78)
	core_material = StandardMaterial3D.new()
	core_material.albedo_color = core_color
	core_material.roughness = 0.16
	core_material.emission_enabled = true
	core_material.emission = glow_color
	core_material.emission_energy_multiplier = 1.7
	core.material_override = core_material
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(core)

	# Tail spines break the round silhouette and reinforce the alien design.
	for index in range(3):
		var spine := MeshInstance3D.new()
		var spine_mesh := PrismMesh.new()
		spine_mesh.size = Vector3(0.2, 0.48, 0.22)
		spine.mesh = spine_mesh
		spine.position = Vector3(0, 1.28 + float(index % 2) * 0.12, 0.35 + float(index) * 0.34)
		spine.rotation_degrees.x = 18.0
		spine.material_override = core_material
		add_child(spine)

	if not OS.has_feature("mobile"):
		var glow := OmniLight3D.new()
		glow.name = "CreatureCoreLight"
		glow.position = Vector3(0, 0.98, -0.82)
		glow.light_color = core_color
		glow.light_energy = 0.42
		glow.omni_range = 3.2
		glow.shadow_enabled = false
		add_child(glow)

	name_tag = Label3D.new()
	name_tag.text = creature_kind
	name_tag.font_size = 18
	name_tag.pixel_size = 0.0045
	name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_tag.outline_size = 6
	name_tag.outline_modulate = Color(0.015, 0.035, 0.045, 0.95)
	name_tag.position.y = 2.0
	name_tag.modulate = core_color
	add_child(name_tag)
	name_tag.visible = false

func _process(delta: float) -> void:
	if is_dead:
		return
	animation_clock += delta
	attack_pose = maxf(0.0, attack_pose - delta)
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var moving := horizontal_speed > 0.18
	var gait_speed := 8.2 if moving else 2.1
	var bob_amount := 0.075 if moving else 0.025
	var bob := sin(animation_clock * gait_speed) * bob_amount
	if is_instance_valid(torso_visual):
		torso_visual.position.y = 0.82 + bob
		torso_visual.rotation.z = sin(animation_clock * 2.0) * 0.025
		torso_visual.rotation.x = -0.24 * clampf(attack_pose / 0.22, 0.0, 1.0)
	if is_instance_valid(head_visual):
		head_visual.position.y = 1.18 + bob * 0.65
	for index in range(limb_visuals.size()):
		var phase := 0.0 if index % 2 == 0 else PI
		limb_visuals[index].rotation.x = sin(animation_clock * gait_speed + phase) * (0.48 if moving else 0.035)
	if is_instance_valid(core_material):
		core_material.emission_energy_multiplier = 1.45 + sin(animation_clock * 2.4) * 0.28
	if is_instance_valid(name_tag) and is_instance_valid(target):
		name_tag.visible = global_position.distance_to(target.global_position) < 11.0

func _physics_process(delta: float) -> void:
	if is_dead:
		return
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
			ai_state = "chase"
			var direction := offset.normalized()
			velocity.x = direction.x * move_speed
			velocity.z = direction.z * move_speed
			look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
		elif distance <= 1.5:
			ai_state = "attack"
			velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
			if attack_timer <= 0.0:
				GameState.take_damage(attack_damage)
				attack_timer = 1.6
				attack_pose = 0.24
		else:
			ai_state = "idle"
			velocity.x = move_toward(velocity.x, 0.0, move_speed * 2.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, move_speed * 2.0 * delta)
	else:
		ai_state = "idle"
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * delta)
	move_and_slide()

func take_damage(amount: float) -> void:
	if is_dead:
		return
	health = maxf(0.0, health - amount)
	IonAudioScript.play(self, "hit")
	_spawn_hit_sparks()
	_flash_hit()
	if health <= 0.0:
		_die()

func _die() -> void:
	if is_dead:
		return
	is_dead = true
	ai_state = "death"
	IonAudioScript.play(self, "quest")
	remove_from_group("hostile")
	GameState.add_item(reward_item, reward_amount)
	GameState.message_requested.emit("%s defeated. +%d %s" % [creature_kind, reward_amount, reward_item])
	var death_tween := create_tween()
	death_tween.set_parallel(true)
	death_tween.tween_property(self, "scale", Vector3(0.08, 0.08, 0.08), 0.26)
	death_tween.tween_property(self, "rotation:z", deg_to_rad(22.0), 0.26)
	death_tween.finished.connect(queue_free)

func _flash_hit() -> void:
	if not is_instance_valid(body_material):
		return
	var flash_tween := create_tween()
	flash_tween.tween_property(body_material, "albedo_color", Palette.CYAN_BRIGHT, 0.055)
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
	spark_material.albedo_color = Palette.CYAN if creature_kind == "Riftmaw" else Palette.AMBER
	spark_material.emission_enabled = true
	spark_material.emission = spark_material.albedo_color
	spark_material.emission_energy_multiplier = 1.4
	spark_mesh.material = spark_material
	sparks.draw_pass_1 = spark_mesh
	sparks.position = global_position + Vector3(0, 1.0, 0)
	sparks.finished.connect(sparks.queue_free)
	get_tree().current_scene.add_child(sparks)
