extends Node3D
## Local ambient motes. Small particle budgets and unlit emissive quads keep the effect readable on phones.

const Palette = preload("res://scripts/ion_palette.gd")

var follow_target: Node3D
var world_generator
var biome_timer := 0.0
var emitters: Array[GPUParticles3D] = []

func setup(target: Node3D, generator_ref = null) -> void:
	follow_target = target
	world_generator = generator_ref
	_create_ambient_emitters()

func _process(delta: float) -> void:
	if is_instance_valid(follow_target):
		global_position = follow_target.global_position
	biome_timer -= delta
	if biome_timer <= 0.0:
		biome_timer = 4.0
		_update_biome_tint()

func _create_ambient_emitters() -> void:
	var mobile := OS.has_feature("mobile")
	var spores := _make_emitter(
		"DriftingSpores",
		12 if mobile else 28,
		8.0,
		Vector3(15.0, 5.0, 15.0),
		Vector3(0.12, 0.8, 0.05),
		0.08, 0.28, 0.055, 0.12,
		Color(0.22, 0.82, 0.78, 0.58),
		Color("#167d83"),
		18.0,
		false
	)
	add_child(spores)
	emitters.append(spores)

	var fireflies := _make_emitter(
		"SlowFireflies",
		8 if mobile else 18,
		6.5,
		Vector3(11.0, 3.5, 11.0),
		Vector3(0.0, 0.12, 0.0),
		0.04, 0.2, 0.045, 0.085,
		Color(0.58, 0.72, 1.0, 0.9),
		Color("#7d65df"),
		180.0,
		true
	)
	add_child(fireflies)
	emitters.append(fireflies)

	var sparkles := _make_emitter(
		"CrystalSparkles",
		6 if mobile else 14,
		3.4,
		Vector3(8.0, 2.0, 8.0),
		Vector3(0.0, 1.0, 0.0),
		0.18, 0.65, 0.035, 0.07,
		Color(0.58, 0.95, 1.0, 0.88),
		Color("#38c9e3"),
		22.0,
		false
	)
	sparkles.position = Vector3(0, 1.2, 0)
	add_child(sparkles)
	emitters.append(sparkles)

func _make_emitter(emitter_name: String, particle_count: int, duration: float, extents: Vector3, direction_value: Vector3, velocity_min: float, velocity_max: float, scale_minimum: float, scale_maximum: float, tint: Color, emission_tint: Color, spread_value: float, use_sphere: bool) -> GPUParticles3D:
	var particles := GPUParticles3D.new()
	particles.name = emitter_name
	particles.amount = particle_count
	particles.lifetime = duration
	particles.local_coords = true
	particles.emitting = true
	particles.visibility_aabb = AABB(Vector3(-19, -8, -19), Vector3(38, 18, 38))
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var process_material := ParticleProcessMaterial.new()
	process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process_material.emission_box_extents = extents
	process_material.direction = direction_value
	process_material.spread = spread_value
	process_material.gravity = Vector3(0.0, 0.025, 0.0)
	process_material.initial_velocity_min = velocity_min
	process_material.initial_velocity_max = velocity_max
	process_material.damping_min = 0.02
	process_material.damping_max = 0.12
	process_material.scale_min = scale_minimum
	process_material.scale_max = scale_maximum
	process_material.color = tint
	particles.process_material = process_material

	var particle_mesh: Mesh
	if use_sphere:
		var sphere := SphereMesh.new()
		sphere.radius = 0.09
		sphere.height = 0.18
		sphere.radial_segments = 5
		sphere.rings = 3
		particle_mesh = sphere
	else:
		var quad := QuadMesh.new()
		quad.size = Vector2(0.12, 0.12)
		particle_mesh = quad
	var particle_material := StandardMaterial3D.new()
	particle_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	particle_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	particle_material.albedo_color = tint
	particle_material.emission_enabled = true
	particle_material.emission = emission_tint
	particle_material.emission_energy_multiplier = 1.15
	particle_material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	particle_mesh.surface_set_material(0, particle_material)
	particles.draw_pass_1 = particle_mesh
	return particles

func _update_biome_tint() -> void:
	if world_generator == null or not is_instance_valid(follow_target) or emitters.size() < 2:
		return
	var biome: String = world_generator.sample_biome(follow_target.global_position.x, follow_target.global_position.z)
	var firefly_material := Color("#7d65df")
	var spore_material := Color("#167d83")
	match biome:
		"volcanic_wasteland":
			firefly_material = Color("#c4774e")
			spore_material = Color("#8b493c")
		"snowy_tundra":
			firefly_material = Color("#8ac8e8")
			spore_material = Color("#9acbd7")
		"mushroom_jungle":
			firefly_material = Palette.CRYSTAL_VIOLET
			spore_material = Palette.MOSS_GLOW
		"swamp":
			firefly_material = Palette.MOSS_GLOW
			spore_material = Color("#4b9d72")
	var firefly_process := emitters[1].process_material as ParticleProcessMaterial
	if firefly_process != null:
		firefly_process.color = Color(firefly_material.r, firefly_material.g, firefly_material.b, 0.9)
	var spore_process := emitters[0].process_material as ParticleProcessMaterial
	if spore_process != null:
		spore_process.color = Color(spore_material.r, spore_material.g, spore_material.b, 0.58)
