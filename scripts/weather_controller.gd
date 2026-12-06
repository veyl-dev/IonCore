extends Node3D
## Local weather emitter. Particle counts are deliberately capped for mobile.

const Palette = preload("res://scripts/ion_palette.gd")

var follow_target: Node3D
var world_environment: WorldEnvironment
var world_generator
var particles: GPUParticles3D
var weather_name := "clear"
var weather_timer := 105.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()

func setup(target: Node3D, environment_node: WorldEnvironment, generator_ref = null) -> void:
	follow_target = target
	world_environment = environment_node
	world_generator = generator_ref
	_create_emitter()
	set_weather("clear")

func _process(delta: float) -> void:
	if is_instance_valid(follow_target):
		global_position = follow_target.global_position + Vector3(0, 6.0, 0)
	weather_timer -= delta
	if weather_timer <= 0.0:
		var biome_key := "lush_forest"
		if is_instance_valid(follow_target) and world_generator != null:
			biome_key = world_generator.sample_biome(follow_target.global_position.x, follow_target.global_position.z)
		var choices := ["clear", "clear", "rain", "storm"]
		if biome_key == "snowy_tundra":
			choices = ["clear", "snow", "snow", "storm"]
		set_weather(choices[rng.randi_range(0, choices.size() - 1)])

func _create_emitter() -> void:
	particles = GPUParticles3D.new()
	particles.name = "WeatherParticles"
	particles.amount = 36 if OS.has_feature("mobile") else 96
	particles.lifetime = 2.0
	particles.emitting = false
	particles.local_coords = false
	particles.visibility_aabb = AABB(Vector3(-18, -10, -18), Vector3(36, 22, 36))
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(particles)

func set_weather(next_weather: String) -> void:
	if not is_instance_valid(particles):
		return
	weather_name = next_weather
	weather_timer = rng.randf_range(95.0, 165.0)

	if next_weather == "clear":
		particles.emitting = false
		if is_instance_valid(world_environment) and world_environment.environment != null:
			world_environment.environment.fog_density = 0.0038
			world_environment.environment.fog_light_color = Palette.MIDNIGHT_TEAL
		return

	var is_snow := next_weather == "snow"
	var is_storm := next_weather == "storm"
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(15.0, 1.0, 15.0)
	process.direction = Vector3(-0.12, -1.0, 0.08)
	process.spread = 8.0 if is_snow else 3.0
	process.gravity = Vector3(0, -0.7, 0) if is_snow else Vector3(0, -3.5 if is_storm else -2.2, 0)
	process.initial_velocity_min = 1.1 if is_snow else (17.0 if is_storm else 12.0)
	process.initial_velocity_max = 2.4 if is_snow else (23.0 if is_storm else 17.0)
	process.scale_min = 0.65 if is_snow else 0.8
	process.scale_max = 1.25 if is_snow else 1.1
	process.damping_min = 0.0
	process.damping_max = 0.15 if is_snow else 0.0
	particles.process_material = process
	particles.amount = 28 if OS.has_feature("mobile") and is_snow else (44 if OS.has_feature("mobile") else (72 if is_snow else 150))
	particles.lifetime = 5.0 if is_snow else 1.7
	particles.position = Vector3(0, 1.0, 0)

	var quad := QuadMesh.new()
	quad.size = Vector2(0.09, 0.09) if is_snow else Vector2(0.025, 0.38)
	var particle_material := StandardMaterial3D.new()
	particle_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	particle_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	particle_material.albedo_color = Color("#e5f5ff") if is_snow else Color(0.48, 0.78, 0.88, 0.58)
	particle_material.roughness = 1.0
	quad.material = particle_material
	particles.draw_pass_1 = quad
	particles.emitting = true

	if is_instance_valid(world_environment) and world_environment.environment != null:
		world_environment.environment.fog_density = 0.0065 if is_storm else (0.0052 if is_snow else 0.0048)
		world_environment.environment.fog_light_color = Palette.DEEP_INDIGO if is_storm else (Color("#405c72") if is_snow else Palette.HORIZON_TEAL)
