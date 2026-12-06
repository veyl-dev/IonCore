extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const ResourceScript = preload("res://scripts/resource_node.gd")
const RiftmawScript = preload("res://scripts/riftmaw.gd")
const EiraScript = preload("res://scripts/eira_venn.gd")
const BeaconScript = preload("res://scripts/beacon.gd")
const AtmosphereScript = preload("res://scripts/atmosphere_polish.gd")
const WaterSurfaceScript = preload("res://scripts/water_surface.gd")
const FoliageSwayScript = preload("res://scripts/foliage_sway.gd")
const WeatherControllerScript = preload("res://scripts/weather_controller.gd")
const AmbientAudioScript = preload("res://scripts/ambient_audio.gd")
const WorldGeneratorScript = preload("res://scripts/world_generator.gd")
const ChunkStreamerScript = preload("res://scripts/chunk_streamer.gd")
const AmbientParticlesScript = preload("res://scripts/ambient_particles.gd")
const Palette = preload("res://scripts/ion_palette.gd")
const CrystalPulseScript = preload("res://scripts/crystal_pulse.gd")

var world_environment: WorldEnvironment
var sky_material: ProceduralSkyMaterial
var sun: DirectionalLight3D
var rim_light: DirectionalLight3D
var sky_decor_root: Node3D
var day_time := 0.18
var world_generator

func _ready() -> void:
	world_generator = WorldGeneratorScript.new()
	world_generator.configure(8102026)
	_build_environment()
	AtmosphereScript.apply_profile(world_environment, sky_material, sun, rim_light)
	_build_sky_decorations()
	_build_landscape()
	_spawn_resources()
	_spawn_player()
	_spawn_chunk_streamer()
	_spawn_weather()
	_spawn_ambient_particles()
	_spawn_ambient_emitters()
	_spawn_wildlife()
	_spawn_eira()
	_restore_beacons()

func _process(delta: float) -> void:
	day_time = fposmod(day_time + delta / 480.0, 1.0)
	var daylight := clampf(cos(day_time * TAU) * 0.5 + 0.5, 0.08, 1.0)
	if is_instance_valid(sun):
		sun.rotation_degrees = Vector3(-90.0 + day_time * 360.0, -32.0, 0.0)
		sun.light_energy = 0.16 + daylight * 0.78
		sun.light_color = Color("#91b9cf").lerp(Color("#e7c59c"), daylight * 0.42)
	if is_instance_valid(rim_light):
		rim_light.light_energy = 0.16 + daylight * 0.08
	if is_instance_valid(world_environment):
		var environment := world_environment.environment
		environment.ambient_light_energy = 0.42 + daylight * 0.18
		sky_material.sky_top_color = Palette.VOID.lerp(Color("#172b45"), daylight * 0.52)
		sky_material.sky_horizon_color = Color("#143448").lerp(Color("#35566a"), daylight * 0.48)
		sky_material.ground_bottom_color = Color("#080f20").lerp(Color("#101e2c"), daylight * 0.45)
		sky_material.ground_horizon_color = Color("#153545").lerp(Color("#263f50"), daylight * 0.42)
		environment.fog_light_color = Color("#153445").lerp(Color("#29495b"), daylight * 0.42)
	if is_instance_valid(sky_decor_root):
		var player_node := get_tree().get_first_node_in_group("player") as Node3D
		if player_node != null:
			sky_decor_root.global_position = player_node.global_position

func _build_environment() -> void:
	world_environment = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky_material = ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.025, 0.09, 0.16)
	sky_material.sky_horizon_color = Color(0.23, 0.43, 0.48)
	sky_material.ground_bottom_color = Color(0.025, 0.045, 0.05)
	sky_material.ground_horizon_color = Color(0.15, 0.24, 0.23)
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_color = Palette.HORIZON_TEAL
	env.ambient_light_energy = 0.52
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color("#16394a")
	env.fog_density = 0.0042
	env.fog_sun_scatter = 0.16
	env.fog_aerial_perspective = 0.24
	world_environment.environment = env
	add_child(world_environment)
	sun = DirectionalLight3D.new()
	sun.name = "MainMoonlitKey"
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_color = Color("#b6d5df")
	sun.light_energy = 0.95
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 38.0
	add_child(sun)
	rim_light = DirectionalLight3D.new()
	rim_light.name = "CyanRimLight"
	rim_light.rotation_degrees = Vector3(-18.0, 148.0, 0.0)
	rim_light.light_color = Palette.CYAN
	rim_light.light_energy = 0.24
	rim_light.shadow_enabled = false
	add_child(rim_light)

func _build_sky_decorations() -> void:
	sky_decor_root = Node3D.new()
	sky_decor_root.name = "IonCoreSkyDecorations"
	add_child(sky_decor_root)

	var rng := RandomNumberGenerator.new()
	rng.seed = 8102026
	var star_mesh := SphereMesh.new()
	star_mesh.radius = 0.095
	star_mesh.height = 0.19
	star_mesh.radial_segments = 5
	star_mesh.rings = 3
	var star_material := StandardMaterial3D.new()
	star_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	star_material.albedo_color = Color("#b6eaf6")
	star_material.emission_enabled = true
	star_material.emission = Color("#6ba9d4")
	star_material.emission_energy_multiplier = 1.25
	star_mesh.material = star_material
	var star_batch := MultiMesh.new()
	star_batch.transform_format = MultiMesh.TRANSFORM_3D
	star_batch.mesh = star_mesh
	star_batch.instance_count = 110 if OS.has_feature("mobile") else 220
	for index in range(star_batch.instance_count):
		var height := rng.randf_range(0.12, 0.98)
		var angle := rng.randf_range(0.0, TAU)
		var horizontal := sqrt(1.0 - height * height)
		var direction := Vector3(cos(angle) * horizontal, height, sin(angle) * horizontal)
		var scale_value := rng.randf_range(0.55, 1.45)
		star_batch.set_instance_transform(index, Transform3D(Basis().scaled(Vector3.ONE * scale_value), direction * 92.0))
	var stars := MultiMeshInstance3D.new()
	stars.name = "DistantStarField"
	stars.multimesh = star_batch
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky_decor_root.add_child(stars)

	var moon := MeshInstance3D.new()
	moon.name = "AuralithMoon"
	var moon_mesh := SphereMesh.new()
	moon_mesh.radius = 5.0
	moon_mesh.height = 10.0
	moon_mesh.radial_segments = 16
	moon_mesh.rings = 8
	moon.mesh = moon_mesh
	moon.position = Vector3(8.0, 38.0, -82.0)
	var moon_material := StandardMaterial3D.new()
	moon_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	moon_material.albedo_color = Color("#8acbd9")
	moon_material.emission_enabled = true
	moon_material.emission = Color("#397d9c")
	moon_material.emission_energy_multiplier = 0.72
	moon_material.roughness = 1.0
	moon.material_override = moon_material
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky_decor_root.add_child(moon)

	var moon_halo := MeshInstance3D.new()
	moon_halo.name = "MoonAtmosphereHalo"
	var halo_quad := QuadMesh.new()
	halo_quad.size = Vector2(18.0, 18.0)
	moon_halo.mesh = halo_quad
	moon_halo.position = moon.position + Vector3(0, 0, -0.7)
	var halo_shader := Shader.new()
	halo_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform vec4 halo_tint : source_color = vec4(0.16, 0.62, 0.78, 1.0);
void fragment() {
	vec2 centered = UV - vec2(0.5);
	float distance_from_center = length(centered);
	float alpha = (1.0 - smoothstep(0.08, 0.5, distance_from_center)) * 0.15;
	ALBEDO = halo_tint.rgb;
	EMISSION = halo_tint.rgb * 1.4;
	ALPHA = alpha;
}
"""
	var halo_material := ShaderMaterial.new()
	halo_material.shader = halo_shader
	halo_material.set_shader_parameter("halo_tint", Color("#3d9db8"))
	moon_halo.material_override = halo_material
	moon_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky_decor_root.add_child(moon_halo)

	var aurora_shader := Shader.new()
	aurora_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform vec4 aurora_tint : source_color = vec4(0.18, 0.78, 0.78, 1.0);
uniform float motion_speed = 0.16;
void vertex() {
	VERTEX.x += sin(UV.y * 7.0 + TIME * motion_speed) * 0.9;
	VERTEX.y += sin(UV.x * 8.0 + TIME * motion_speed * 1.3) * 0.55;
}
void fragment() {
	float wave = 0.5 + 0.5 * sin(UV.x * 9.0 + UV.y * 4.0 + TIME * motion_speed);
	float vertical_fade = smoothstep(0.0, 0.2, UV.y) * (1.0 - smoothstep(0.68, 1.0, UV.y));
	float ribbon = smoothstep(0.18, 0.82, wave);
	float alpha = vertical_fade * (0.055 + ribbon * 0.19);
	ALBEDO = aurora_tint.rgb;
	EMISSION = aurora_tint.rgb * 1.55;
	ALPHA = alpha;
}
"""
	for index in range(2):
		var aurora := MeshInstance3D.new()
		aurora.name = "NebulaRibbon_%d" % index
		var ribbon_mesh := QuadMesh.new()
		ribbon_mesh.size = Vector2(58.0, 15.0 if index == 0 else 11.0)
		aurora.mesh = ribbon_mesh
		aurora.position = Vector3(-10.0 + float(index) * 25.0, 25.0 + float(index) * 5.0, -77.0 - float(index) * 4.0)
		aurora.rotation_degrees.y = -12.0 + float(index) * 35.0
		var ribbon_material := ShaderMaterial.new()
		ribbon_material.shader = aurora_shader
		ribbon_material.set_shader_parameter("aurora_tint", Color("#42c9c5") if index == 0 else Color("#8064cf"))
		aurora.material_override = ribbon_material
		aurora.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sky_decor_root.add_child(aurora)

func _build_landscape() -> void:
	_build_hub_ground()
	_add_cliff_formation("Basalt Ridge", Vector3(-18, 0, -24), 7, Vector2(10.0, 4.0), 7.0, 3114)
	_add_cliff_formation("Murkglass Shelf", Vector3(25, 0, 17), 7, Vector2(11.0, 6.0), 4.2, 3115)
	_add_cliff_formation("North Horizon Cliffs", Vector3(0, 0, -50), 7, Vector2(46.0, 1.4), 8.0, 3116)
	_add_cliff_formation("South Horizon Cliffs", Vector3(0, 0, 50), 7, Vector2(46.0, 1.4), 7.0, 3117)
	_add_cliff_formation("East Horizon Cliffs", Vector3(50, 0, 0), 7, Vector2(1.4, 46.0), 7.5, 3118)
	_add_cliff_formation("West Horizon Cliffs", Vector3(-50, 0, 0), 7, Vector2(1.4, 46.0), 7.0, 3119)
	_add_water(Vector3(10, -0.02, -12), Vector3(13, 0.12, 9))
	_build_shardsfall_ruins()
	_build_trail_markers()
	_build_cinderfold_cavern()
	_build_auralith_canopy()
	_build_murkglass_fen()
	_build_ground_details()
	_build_bioluminescent_groundlife()
	for i in range(10 if OS.has_feature("mobile") else 18):
		var x := randf_range(-43, 43)
		var z := randf_range(-43, 43)
		if Vector2(x, z).length() < 9.0:
			continue
		_add_auralith_growth(Vector3(x, 0, z), randf_range(1.4, 3.2))
	for i in range(26):
		var x := randf_range(-46, 46)
		var z := randf_range(-46, 46)
		if Vector2(x, z).length() > 11.0:
			_add_tree(Vector3(x, 0, z), randf_range(0.75, 1.3))

func _build_hub_ground() -> void:
	# Keep the original 100m hub footprint and collision coverage, but replace its flat top with a gentle noise-shaped surface.
	var terrain_body := StaticBody3D.new()
	terrain_body.name = "Shardsfall Ground"
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var resolution := 34 if OS.has_feature("mobile") else 48
	var half_size := 50.0
	var step := 100.0 / float(resolution)
	for z_index in range(resolution):
		for x_index in range(resolution):
			var x0 := -half_size + float(x_index) * step
			var x1 := x0 + step
			var z0 := -half_size + float(z_index) * step
			var z1 := z0 + step
			var a := Vector3(x0, _hub_ground_height(x0, z0), z0)
			var b := Vector3(x1, _hub_ground_height(x1, z0), z0)
			var c := Vector3(x0, _hub_ground_height(x0, z1), z1)
			var d := Vector3(x1, _hub_ground_height(x1, z1), z1)
			_add_hub_ground_vertex(surface, a)
			_add_hub_ground_vertex(surface, c)
			_add_hub_ground_vertex(surface, b)
			_add_hub_ground_vertex(surface, b)
			_add_hub_ground_vertex(surface, c)
			_add_hub_ground_vertex(surface, d)
	surface.generate_normals()
	surface.index()
	var terrain_mesh := surface.commit()
	var terrain_visual := MeshInstance3D.new()
	terrain_visual.name = "LayeredMineralSoil"
	terrain_visual.mesh = terrain_mesh
	var terrain_material := StandardMaterial3D.new()
	terrain_material.vertex_color_use_as_albedo = true
	terrain_material.roughness = 0.94
	terrain_material.metallic = 0.035
	terrain_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	terrain_visual.material_override = terrain_material
	terrain_visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	terrain_body.add_child(terrain_visual)
	var collision := CollisionShape3D.new()
	collision.name = "ShardsfallTerrainCollision"
	collision.shape = terrain_mesh.create_trimesh_shape()
	terrain_body.add_child(collision)
	add_child(terrain_body)

func _hub_ground_height(x: float, z: float) -> float:
	var broad: float = world_generator.sample_base_height(x, z)
	var detail: float = world_generator.detail_noise.get_noise_2d(x * 1.35, z * 1.35)
	return clampf(broad * 0.065 + detail * 0.12, -0.48, 0.48)

func _add_hub_ground_vertex(surface: SurfaceTool, point: Vector3) -> void:
	var biome_weights: Dictionary = world_generator.sample_biome_weights(point.x, point.z)
	var moss_weight := float(biome_weights.get("lush_forest", 0.0)) * 0.22
	moss_weight += float(biome_weights.get("swamp", 0.0)) * 0.38
	moss_weight += float(biome_weights.get("mushroom_jungle", 0.0)) * 0.2
	var height_tint := clampf((point.y + 0.48) / 0.96, 0.0, 1.0)
	var color := Palette.SOIL.lerp(Palette.SOIL_MID, height_tint * 0.62)
	color = color.lerp(Palette.MOSS, moss_weight)
	var vein_noise: float = world_generator.detail_noise.get_noise_2d(point.x * 2.4, point.z * 2.4)
	var vein_signal := absf(sin((point.x + point.z * 0.58) * 0.19 + vein_noise * 2.1))
	if vein_signal < 0.045:
		color = color.lerp(Palette.CYAN_DEEP, 0.48)
	elif vein_signal < 0.075:
		color = color.lerp(Palette.MOSS_GLOW, 0.18)
	surface.set_color(color)
	surface.add_vertex(point)

func _build_bioluminescent_groundlife() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 935170
	var moss_transforms: Array[Transform3D] = []
	var grass_transforms: Array[Transform3D] = []
	var mushroom_stem_transforms: Array[Transform3D] = []
	var mushroom_cap_transforms: Array[Transform3D] = []
	var rock_transforms: Array[Transform3D] = []
	var mobile := OS.has_feature("mobile")
	var candidates := 82 if mobile else 150
	for index in range(candidates):
		var x := rng.randf_range(-45.0, 45.0)
		var z := rng.randf_range(-45.0, 45.0)
		if Vector2(x, z).length() < 10.0:
			continue
		if absf(x) < 2.2 and z > 0.0 and z < 20.0:
			continue
		if x > 21.0 and absf(z) < 6.0:
			continue
		var ground_y := _hub_ground_height(x, z)
		var scale_value := rng.randf_range(0.62, 1.3)
		var rotation := rng.randf_range(0.0, TAU)
		var ground_position := Vector3(x, ground_y, z)

		if index % 2 == 0:
			var moss_scale := rng.randf_range(0.75, 1.6)
			var moss_basis := Basis(Vector3.UP, rotation).scaled(Vector3(moss_scale, 0.025, moss_scale * rng.randf_range(0.65, 1.2)))
			moss_transforms.append(Transform3D(moss_basis, ground_position + Vector3(0, 0.025, 0)))

		if index % 3 == 0:
			var grass_basis := Basis(Vector3.UP, rotation).scaled(Vector3(scale_value, scale_value, scale_value))
			grass_transforms.append(Transform3D(grass_basis, ground_position + Vector3(0, 0.24 * scale_value, 0)))

		if index % 7 == 0:
			var stem_scale := rng.randf_range(0.7, 1.25)
			var stem_basis := Basis(Vector3.UP, rotation).scaled(Vector3(stem_scale, stem_scale, stem_scale))
			var cap_basis := Basis(Vector3.UP, rotation).scaled(Vector3(stem_scale, stem_scale * 0.62, stem_scale))
			mushroom_stem_transforms.append(Transform3D(stem_basis, ground_position + Vector3(0, 0.34 * stem_scale, 0)))
			mushroom_cap_transforms.append(Transform3D(cap_basis, ground_position + Vector3(0, 0.76 * stem_scale, 0)))

		if index % 4 == 0:
			var rock_scale := rng.randf_range(0.45, 0.9)
			var rock_basis := Basis(Vector3.UP, rotation).scaled(Vector3(rock_scale * 1.2, rock_scale * 0.7, rock_scale))
			rock_transforms.append(Transform3D(rock_basis, ground_position + Vector3(0, 0.22 * rock_scale, 0)))

	# All repeated ground life is batched into a handful of low-poly MultiMeshes.
	var moss_mesh := CylinderMesh.new()
	moss_mesh.top_radius = 0.72
	moss_mesh.bottom_radius = 0.72
	moss_mesh.height = 0.035
	moss_mesh.radial_segments = 7
	var moss_material := _material(Palette.MOSS)
	moss_material.roughness = 1.0
	_add_world_multimesh("BioluminescentMoss", moss_mesh, moss_material, moss_transforms)

	var grass_mesh := PrismMesh.new()
	grass_mesh.size = Vector3(0.11, 0.52, 0.1)
	var grass_material := _material(Color("#315e59"))
	grass_material.roughness = 0.9
	grass_material.emission_enabled = true
	grass_material.emission = Color("#164f4c")
	grass_material.emission_energy_multiplier = 0.22
	_add_world_multimesh("AlienGrassBlades", grass_mesh, grass_material, grass_transforms)

	var stem_mesh := CylinderMesh.new()
	stem_mesh.top_radius = 0.07
	stem_mesh.bottom_radius = 0.11
	stem_mesh.height = 0.68
	stem_mesh.radial_segments = 5
	var stem_material := _material(Color("#a5b6a8"))
	_add_world_multimesh("GlowMushroomStems", stem_mesh, stem_material, mushroom_stem_transforms)

	var cap_mesh := SphereMesh.new()
	cap_mesh.radius = 0.46
	cap_mesh.height = 0.42
	cap_mesh.radial_segments = 7
	cap_mesh.rings = 4
	var cap_material := _material(Palette.ION_VIOLET)
	cap_material.roughness = 0.3
	cap_material.emission_enabled = true
	cap_material.emission = Palette.VIOLET_DEEP
	cap_material.emission_energy_multiplier = 0.72
	_add_world_multimesh("VioletGlowMushroomCaps", cap_mesh, cap_material, mushroom_cap_transforms)

	var rock_mesh := SphereMesh.new()
	rock_mesh.radius = 0.48
	rock_mesh.height = 0.62
	rock_mesh.radial_segments = 6
	rock_mesh.rings = 3
	var rock_material := _material(Palette.BASALT)
	rock_material.roughness = 0.98
	_add_world_multimesh("LowPolyBasaltScatter", rock_mesh, rock_material, rock_transforms)

func _add_world_multimesh(batch_name: String, source_mesh: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
	if transforms.is_empty():
		return
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = source_mesh
	multimesh.instance_count = transforms.size()
	for index in range(transforms.size()):
		multimesh.set_instance_transform(index, transforms[index])
	var instance := MultiMeshInstance3D.new()
	instance.name = batch_name
	instance.multimesh = multimesh
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)

func _add_cliff_formation(label: String, center: Vector3, requested_count: int, spread: Vector2, max_height: float, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var count := maxi(3, requested_count - 2) if OS.has_feature("mobile") else requested_count
	var rock_palette: Array[Color] = [Palette.BASALT, Palette.MIDNIGHT_TEAL, Palette.SOIL_MID, Color("#354554")]
	for index in range(count):
		var rock_mesh := PrismMesh.new()
		rock_mesh.size = Vector3(rng.randf_range(2.8, 5.8), rng.randf_range(2.0, max_height), rng.randf_range(2.4, 5.8))
		var body := StaticBody3D.new()
		body.name = "%s_%02d" % [label.replace(" ", ""), index]
		body.position = Vector3(center.x + rng.randf_range(-spread.x, spread.x), center.y + rock_mesh.size.y * 0.45, center.z + rng.randf_range(-spread.y, spread.y))
		body.rotation_degrees = Vector3(rng.randf_range(-13.0, 13.0), rng.randf_range(0.0, 180.0), rng.randf_range(-11.0, 11.0))
		var rock := MeshInstance3D.new()
		rock.name = "FacetedBasalt"
		rock.mesh = rock_mesh
		var rock_material := _material(rock_palette[index % rock_palette.size()])
		rock_material.roughness = 0.94
		rock_material.emission_enabled = true
		rock_material.emission = Palette.CYAN_DEEP
		rock_material.emission_energy_multiplier = 0.035
		rock.material_override = rock_material
		body.add_child(rock)
		var collision := CollisionShape3D.new()
		collision.shape = rock_mesh.create_convex_shape()
		body.add_child(collision)
		if index % 3 == 0:
			var mineral_spike := MeshInstance3D.new()
			mineral_spike.name = "ExposedIonSeam"
			var spike_mesh := PrismMesh.new()
			spike_mesh.size = Vector3(0.24, rng.randf_range(0.65, 1.25), 0.24)
			mineral_spike.mesh = spike_mesh
			mineral_spike.position = Vector3(rng.randf_range(-0.65, 0.65), rock_mesh.size.y * 0.32, rng.randf_range(-0.65, 0.65))
			var spike_material := _material(Palette.CYAN)
			spike_material.emission_enabled = true
			spike_material.emission = Palette.CYAN_DEEP
			spike_material.emission_energy_multiplier = 1.35
			spike_material.roughness = 0.18
			mineral_spike.material_override = spike_material
			mineral_spike.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			body.add_child(mineral_spike)
		add_child(body)

func _build_ground_details() -> void:
	# Small, low-poly surface accents break up the large flat ground without heavy draw calls.
	var rng := RandomNumberGenerator.new()
	rng.seed = 72419
	var pebble_count := 34 if OS.has_feature("mobile") else 72
	var pebble_colors := [Color("#46534e"), Color("#59615a"), Color("#6a6254"), Color("#354b4b")]
	for i in range(pebble_count):
		var x := rng.randf_range(-46.0, 46.0)
		var z := rng.randf_range(-46.0, 46.0)
		if Vector2(x, z).length() < 10.0:
			continue
		if x > 22.0 and x < 49.0 and absf(z) < 5.8:
			continue
		var pebble := MeshInstance3D.new()
		var pebble_mesh := SphereMesh.new()
		pebble_mesh.radius = rng.randf_range(0.16, 0.42)
		pebble_mesh.height = pebble_mesh.radius * rng.randf_range(0.55, 1.1)
		pebble_mesh.radial_segments = 6
		pebble_mesh.rings = 3
		pebble.mesh = pebble_mesh
		var sampled_biome: String = world_generator.sample_biome(x, z)
		var biome_profile: Dictionary = world_generator.get_biome_profile(sampled_biome)
		var noise_height: float = world_generator.sample_height(x, z)
		pebble.position = Vector3(x, 0.015 + pebble_mesh.height * 0.28 + noise_height * 0.012, z)
		pebble.rotation_degrees = Vector3(rng.randf_range(-18, 18), rng.randf_range(0, 180), rng.randf_range(-18, 18))
		pebble.scale = Vector3(rng.randf_range(0.8, 1.5), rng.randf_range(0.65, 1.0), rng.randf_range(0.8, 1.4))
		pebble.material_override = _material(biome_profile.get("rock_color", pebble_colors[rng.randi_range(0, pebble_colors.size() - 1)]))
		pebble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(pebble)

	var patch_count := 12 if OS.has_feature("mobile") else 24
	for i in range(patch_count):
		var x := rng.randf_range(-43.0, 43.0)
		var z := rng.randf_range(-43.0, 43.0)
		if Vector2(x, z).length() < 12.0:
			continue
		var patch := MeshInstance3D.new()
		var patch_mesh := CylinderMesh.new()
		patch_mesh.top_radius = rng.randf_range(0.8, 1.8)
		patch_mesh.bottom_radius = patch_mesh.top_radius
		patch_mesh.height = 0.035
		patch_mesh.radial_segments = 7
		patch.mesh = patch_mesh
		patch.position = Vector3(x, -0.075, z)
		patch.rotation_degrees.y = rng.randf_range(0.0, 180.0)
		patch.material_override = _material(Color("#344d3d") if i % 2 == 0 else Color("#46513b"))
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(patch)

	# A few angular outcrops frame the route and make the horizon less box-like.
	for cluster in [Vector3(-39, 0, -12), Vector3(-39, 0, 16), Vector3(12, 0, -42), Vector3(-12, 0, 42)]:
		for rock_index in range(3):
			var rock := MeshInstance3D.new()
			var rock_mesh := PrismMesh.new()
			rock_mesh.size = Vector3(rng.randf_range(1.4, 2.8), rng.randf_range(1.0, 2.6), rng.randf_range(1.4, 2.8))
			rock.mesh = rock_mesh
			rock.position = cluster + Vector3(rng.randf_range(-1.4, 1.4), rock_mesh.size.y * 0.48, rng.randf_range(-1.4, 1.4))
			rock.rotation_degrees = Vector3(rng.randf_range(-12, 12), rng.randf_range(0, 180), rng.randf_range(-12, 12))
			rock.material_override = _material(Color("#303e40") if rock_index == 0 else Color("#465252"))
			rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(rock)

func _add_box(label: String, pos: Vector3, dimensions: Vector3, color: Color, collision: bool) -> void:
	var body := StaticBody3D.new() if collision else Node3D.new()
	body.name = label
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(color)
	body.add_child(mesh_instance)
	if collision:
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = dimensions
		shape.shape = box
		body.add_child(shape)
	add_child(body)

func _add_water(pos: Vector3, dimensions: Vector3) -> void:
	var area := Area3D.new()
	area.position = pos + Vector3(0, 1.2, 0)
	area.add_to_group("water")
	var mesh_instance := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(dimensions.x, dimensions.z)
	mesh.subdivide_width = 24 if OS.has_feature("mobile") else 40
	mesh.subdivide_depth = 24 if OS.has_feature("mobile") else 40
	mesh_instance.position.y = -1.15
	mesh_instance.mesh = mesh
	mesh_instance.material_override = WaterSurfaceScript.create_material(Color(0.05, 0.42, 0.55, 0.78), 1.0)
	area.add_child(mesh_instance)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(dimensions.x, 2.5, dimensions.z)
	shape.shape = box
	area.add_child(shape)
	add_child(area)

func _add_tree(pos: Vector3, scale_value: float) -> void:
	var trunk := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.22 * scale_value
	cylinder.bottom_radius = 0.38 * scale_value
	cylinder.height = 3.0 * scale_value
	trunk.mesh = cylinder
	trunk.position = pos + Vector3(0, 1.5 * scale_value, 0)
	trunk.material_override = _material(Color(0.25, 0.16, 0.11))
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.45 * scale_value
	sphere.height = 2.6 * scale_value
	crown.mesh = sphere
	crown.position = pos + Vector3(0, 3.25 * scale_value, 0)
	crown.material_override = _material(Color(0.16, 0.36, 0.3))
	crown.set_script(FoliageSwayScript)
	add_child(crown)

	# Overlapping canopy lobes give each tree a layered silhouette at very low cost.
	for side in [-1.0, 1.0]:
		var lobe := MeshInstance3D.new()
		var lobe_mesh := SphereMesh.new()
		lobe_mesh.radius = 0.92 * scale_value
		lobe_mesh.height = 1.75 * scale_value
		lobe.mesh = lobe_mesh
		lobe.position = Vector3(side * 0.78 * scale_value, -0.28 * scale_value, 0.16 * scale_value)
		lobe.material_override = _material(Color(0.12, 0.31, 0.26) if side < 0.0 else Color(0.19, 0.4, 0.31))
		lobe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		crown.add_child(lobe)

func _add_auralith_growth(pos: Vector3, scale_value: float) -> void:
	var crystal_group := Node3D.new()
	crystal_group.name = "AuralithCrystalCluster"
	crystal_group.position = pos
	crystal_group.set_script(CrystalPulseScript)
	crystal_group.base_emission_energy = 1.9
	crystal_group.base_light_energy = 0.78

	var ground_glow := MeshInstance3D.new()
	ground_glow.name = "CrystalGroundBounce"
	var glow_mesh := CylinderMesh.new()
	glow_mesh.top_radius = 1.05 * scale_value
	glow_mesh.bottom_radius = 1.05 * scale_value
	glow_mesh.height = 0.025
	glow_mesh.radial_segments = 20
	ground_glow.mesh = glow_mesh
	ground_glow.position.y = 0.025
	var glow_material := StandardMaterial3D.new()
	glow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow_material.albedo_color = Color(Palette.CYAN.r, Palette.CYAN.g, Palette.CYAN.b, 0.16)
	glow_material.emission_enabled = true
	glow_material.emission = Palette.CYAN_DEEP
	glow_material.emission_energy_multiplier = 0.72
	glow_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	ground_glow.material_override = glow_material
	ground_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crystal_group.add_child(ground_glow)

	var main_crystal := MeshInstance3D.new()
	main_crystal.name = "IonHeart"
	var main_mesh := PrismMesh.new()
	main_mesh.size = Vector3(0.82, 2.9, 0.82) * scale_value
	main_crystal.mesh = main_mesh
	main_crystal.position = Vector3(0, 1.42 * scale_value, 0)
	main_crystal.rotation_degrees = Vector3(0, 18.0, 4.0)
	var main_material := _material(Palette.CRYSTAL_CYAN)
	main_material.roughness = 0.18
	main_material.metallic = 0.16
	main_material.emission_enabled = true
	main_material.emission = Color("#16aebd")
	main_material.emission_energy_multiplier = 1.9
	main_crystal.material_override = main_material
	crystal_group.add_child(main_crystal)

	for index in range(3):
		var side := -1.0 if index % 2 == 0 else 1.0
		var facet := MeshInstance3D.new()
		facet.name = "PrismFacet_%d" % index
		var facet_mesh := PrismMesh.new()
		facet_mesh.size = Vector3(0.38, 1.65 + float(index % 2) * 0.35, 0.38) * scale_value
		facet.mesh = facet_mesh
		facet.position = Vector3(side * (0.46 + float(index) * 0.08) * scale_value, (0.72 + float(index % 2) * 0.25) * scale_value, -0.12 * scale_value)
		facet.rotation_degrees = Vector3(0, side * (18.0 + float(index) * 13.0), side * 9.0)
		var facet_material := _material(Palette.CYAN_BRIGHT if index == 0 else Palette.CYAN_DEEP.lerp(Palette.ION_VIOLET, float(index) * 0.18))
		facet_material.roughness = 0.16
		facet_material.metallic = 0.12
		facet_material.emission_enabled = true
		facet_material.emission = Palette.CYAN_DEEP.lerp(Palette.ION_VIOLET, float(index) * 0.16)
		facet_material.emission_energy_multiplier = 1.55
		facet.material_override = facet_material
		facet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		crystal_group.add_child(facet)

	# A translucent shell fakes a soft bloom halo on low-end Compatibility devices.
	var halo := MeshInstance3D.new()
	halo.name = "CrystalBloomShell"
	var halo_mesh := SphereMesh.new()
	halo_mesh.radius = 1.08 * scale_value
	halo_mesh.height = 3.8 * scale_value
	halo_mesh.radial_segments = 10
	halo_mesh.rings = 6
	halo.mesh = halo_mesh
	halo.position.y = 1.45 * scale_value
	var halo_material := StandardMaterial3D.new()
	halo_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_material.albedo_color = Color(0.18, 0.82, 0.95, 0.055)
	halo_material.emission_enabled = true
	halo_material.emission = Color("#087f9b")
	halo_material.emission_energy_multiplier = 0.4
	halo_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	halo.material_override = halo_material
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crystal_group.add_child(halo)

	# One colored light per large landmark on desktop; mobile uses the emissive shell and ground bounce.
	if not OS.has_feature("mobile"):
		var light := OmniLight3D.new()
		light.name = "CrystalGlowLight"
		light.position = Vector3(0, 1.4 * scale_value, 0)
		light.light_color = Palette.CYAN
		light.light_energy = 0.78
		light.omni_range = 6.8 * scale_value
		light.shadow_enabled = false
		crystal_group.add_child(light)
	add_child(crystal_group)

func _spawn_resources() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var definitions := [
		["Driftwood", 18, 2],
		["Basalt Shard", 16, 2],
		["Ion Shard", 7, 1],
		["Glowberry", 12, 2],
		["Mireglass", 5, 1],
		["Cinder Ore", 5, 1],
		["Auralith Bloom", 3, 1]
	]
	for definition in definitions:
		for i in range(definition[1]):
			var node = StaticBody3D.new()
			node.set_script(ResourceScript)
			node.resource_name = definition[0]
			node.yield_amount = definition[2]
			var x: float
			var z: float
			if definition[0] == "Mireglass":
				x = rng.randf_range(24.0, 42.0)
				z = rng.randf_range(-42.0, -18.0)
			elif definition[0] in ["Cinder Ore", "Auralith Bloom"]:
				x = rng.randf_range(27.0, 45.0)
				z = rng.randf_range(-2.8, 2.8)
			else:
				x = rng.randf_range(-42.0, 42.0)
				z = rng.randf_range(-42.0, 42.0)
				while Vector2(x, z).length() < 8.0 or (x > 24.0 and absf(z) < 5.0):
					x = rng.randf_range(-42.0, 42.0)
					z = rng.randf_range(-42.0, 42.0)
			node.position = Vector3(x, 0.75, z)
			add_child(node)

func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PlayerScript)
	player.position = GameState.player_position
	player.rotation.y = GameState.player_yaw
	add_child(player)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.88
	return mat

func _spawn_chunk_streamer() -> void:
	var player_node := get_tree().get_first_node_in_group("player") as Node3D
	if player_node == null:
		push_warning("Chunk streamer could not find the player.")
		return
	var streamer: Node3D = ChunkStreamerScript.new()
	streamer.name = "ChunkStreamer"
	add_child(streamer)
	streamer.call("setup", player_node, world_generator)

func _spawn_weather() -> void:
	var weather_controller := Node3D.new()
	weather_controller.name = "WeatherController"
	weather_controller.set_script(WeatherControllerScript)
	add_child(weather_controller)
	var player_node := get_tree().get_first_node_in_group("player") as Node3D
	weather_controller.setup(player_node, world_environment, world_generator)

func _spawn_ambient_particles() -> void:
	var particle_controller := Node3D.new()
	particle_controller.name = "AmbientParticleController"
	particle_controller.set_script(AmbientParticlesScript)
	add_child(particle_controller)
	var player_node := get_tree().get_first_node_in_group("player") as Node3D
	particle_controller.setup(player_node, world_generator)

func _spawn_ambient_emitters() -> void:
	var regions := [
		["Shardsfall", Vector3(0, 2, 0), 52.0, 0.004],
		["Auralith Canopy", Vector3(-31, 2, -29), 84.0, 0.003],
		["Murkglass Fen", Vector3(34, 2, -31), 38.0, 0.007],
		["Cinderfold", Vector3(36, 2, 0), 29.0, 0.005]
	]
	for region in regions:
		var emitter := AudioStreamPlayer3D.new()
		emitter.name = String(region[0]).replace(" ", "") + "Ambience"
		emitter.set_script(AmbientAudioScript)
		emitter.set("biome_key", String(region[0]).to_lower().replace(" ", "_"))
		emitter.set("base_frequency", float(region[2]))
		emitter.set("noise_amount", float(region[3]))
		emitter.position = region[1]
		add_child(emitter)

func _spawn_wildlife() -> void:
	for spawn_position in [Vector3(14, 0.2, -4), Vector3(-21, 0.2, -17)]:
		var creature = CharacterBody3D.new()
		creature.name = "Riftmaw"
		creature.set_script(RiftmawScript)
		creature.position = spawn_position
		add_child(creature)

	var ash_stalker = CharacterBody3D.new()
	ash_stalker.name = "Ash Stalker"
	ash_stalker.set_script(RiftmawScript)
	ash_stalker.creature_kind = "Ash Stalker"
	ash_stalker.move_speed = 3.6
	ash_stalker.max_health = 95.0
	ash_stalker.attack_damage = 13.0
	ash_stalker.reward_item = "Cinder Ore"
	ash_stalker.reward_amount = 2
	ash_stalker.position = Vector3(39, 0.2, 1.5)
	add_child(ash_stalker)

func _build_cinderfold_cavern() -> void:
	# Jagged basalt ribs form a walkable mineral tunnel instead of four giant box slabs.
	_add_cliff_formation("CinderfoldLeftRibs", Vector3(35, 0, -4.2), 7, Vector2(11.5, 0.55), 5.0, 4211)
	_add_cliff_formation("CinderfoldRightRibs", Vector3(35, 0, 4.2), 7, Vector2(11.5, 0.55), 5.0, 4212)

	var roof_rng := RandomNumberGenerator.new()
	roof_rng.seed = 4213
	var roof_count := 4 if OS.has_feature("mobile") else 6
	for index in range(roof_count):
		var roof_mesh := PrismMesh.new()
		roof_mesh.size = Vector3(roof_rng.randf_range(4.0, 6.8), roof_rng.randf_range(1.2, 2.0), roof_rng.randf_range(6.8, 8.2))
		var roof_body := StaticBody3D.new()
		roof_body.name = "CinderfoldOverhang_%02d" % index
		roof_body.position = Vector3(24.0 + float(index) * (23.0 / float(maxi(1, roof_count - 1))), 5.0 + roof_rng.randf_range(-0.35, 0.35), roof_rng.randf_range(-0.45, 0.45))
		roof_body.rotation_degrees = Vector3(roof_rng.randf_range(-8, 8), roof_rng.randf_range(-12, 12), roof_rng.randf_range(-8, 8))
		var roof_visual := MeshInstance3D.new()
		roof_visual.mesh = roof_mesh
		roof_visual.material_override = _material(Palette.BASALT)
		roof_visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		roof_body.add_child(roof_visual)
		var roof_collision := CollisionShape3D.new()
		roof_collision.shape = roof_mesh.create_convex_shape()
		roof_body.add_child(roof_collision)
		add_child(roof_body)

	for index in range(3):
		var back_mesh := PrismMesh.new()
		back_mesh.size = Vector3(2.8, 4.8, 3.2)
		var back_body := StaticBody3D.new()
		back_body.name = "CinderfoldEndstone_%d" % index
		back_body.position = Vector3(49.0, 2.25, -3.0 + float(index) * 3.0)
		var back_visual := MeshInstance3D.new()
		back_visual.mesh = back_mesh
		back_visual.material_override = _material(Palette.SOIL_MID)
		back_body.add_child(back_visual)
		var back_collision := CollisionShape3D.new()
		back_collision.shape = back_mesh.create_convex_shape()
		back_body.add_child(back_collision)
		add_child(back_body)

	_add_box("Cinderfold Signpost", Vector3(20.5, 1.5, -6.0), Vector3(0.25, 3.0, 0.25), Palette.AMBER_DARK, true)
	var sign := Label3D.new()
	sign.text = "CINDERFOLD  →"
	sign.font_size = 48
	sign.pixel_size = 0.008
	sign.position = Vector3(20.5, 3.3, -6.0)
	sign.rotation_degrees.y = 90
	sign.modulate = Palette.AMBER
	add_child(sign)

	if not OS.has_feature("mobile"):
		for point in [Vector3(29, 2.8, 0), Vector3(43, 2.8, 0)]:
			var lamp := OmniLight3D.new()
			lamp.position = point
			lamp.light_color = Palette.AMBER
			lamp.light_energy = 0.62
			lamp.omni_range = 7.0
			lamp.shadow_enabled = false
			add_child(lamp)

	var vent_count := 3 if OS.has_feature("mobile") else 7
	for i in range(vent_count):
		var vent := MeshInstance3D.new()
		var vent_mesh := CylinderMesh.new()
		vent_mesh.top_radius = 0.65
		vent_mesh.bottom_radius = 0.9
		vent_mesh.height = 0.5
		vent.mesh = vent_mesh
		vent.position = Vector3(randf_range(27, 45), 0.25, randf_range(-2.8, 2.8))
		var vent_material := _material(Palette.SOIL_MID)
		vent_material.emission_enabled = true
		vent_material.emission = Palette.AMBER_DARK
		vent_material.emission_energy_multiplier = 0.42
		vent.material_override = vent_material
		add_child(vent)
		if not OS.has_feature("mobile"):
			var vent_light := OmniLight3D.new()
			vent_light.position = vent.position + Vector3(0, 0.5, 0)
			vent_light.light_color = Palette.AMBER
			vent_light.light_energy = 0.52
			vent_light.omni_range = 2.8
			vent_light.shadow_enabled = false
			add_child(vent_light)

func _spawn_eira() -> void:
	var eira := StaticBody3D.new()
	eira.name = "Eira Venn"
	eira.set_script(EiraScript)
	eira.position = Vector3(-5, 0, 4)
	add_child(eira)

func _build_auralith_canopy() -> void:
	var center := Vector3(-31, 0, -29)
	var crystal_count := 6 if OS.has_feature("mobile") else 8
	for i in range(crystal_count):
		var angle := TAU * float(i) / float(crystal_count)
		var radius := 8.0 + float(i % 2) * 2.0
		var position := center + Vector3(cos(angle) * radius, 0, sin(angle) * radius)
		_add_auralith_growth(position, 3.0 if i % 2 == 0 else 2.2)
	var canopy_sign := Label3D.new()
	canopy_sign.text = "AURALITH CANOPY"
	canopy_sign.font_size = 44
	canopy_sign.pixel_size = 0.008
	canopy_sign.position = Vector3(-31, 3.2, -17)
	canopy_sign.modulate = Color(0.45, 0.9, 1.0)
	add_child(canopy_sign)
	if not OS.has_feature("mobile"):
		var heart := OmniLight3D.new()
		heart.position = center + Vector3(0, 2.0, 0)
		heart.light_color = Palette.CYAN
		heart.light_energy = 1.1
		heart.omni_range = 18.0
		add_child(heart)

func _restore_beacons() -> void:
	for saved_position in GameState.placed_beacons:
		var beacon = StaticBody3D.new()
		beacon.set_script(BeaconScript)
		beacon.position = saved_position
		add_child(beacon)

func _build_murkglass_fen() -> void:
	_add_fen_pool(Vector3(29, 0.02, -27), Vector3(12, 0.08, 9))
	_add_fen_pool(Vector3(39, 0.02, -36), Vector3(9, 0.08, 7))
	var fen_sign := Label3D.new()
	fen_sign.text = "MURKGLASS FEN"
	fen_sign.font_size = 44
	fen_sign.pixel_size = 0.008
	fen_sign.position = Vector3(24, 2.8, -17)
	fen_sign.modulate = Color(0.35, 0.95, 0.72)
	add_child(fen_sign)
	var reed_count := 8 if OS.has_feature("mobile") else 18
	for i in range(reed_count):
		var reed := MeshInstance3D.new()
		var reed_mesh := CylinderMesh.new()
		reed_mesh.top_radius = 0.025
		reed_mesh.bottom_radius = 0.07
		reed_mesh.height = randf_range(0.8, 1.7)
		reed.mesh = reed_mesh
		reed.position = Vector3(randf_range(22, 44), reed_mesh.height * 0.5, randf_range(-43, -17))
		reed.rotation_degrees.z = randf_range(-12, 12)
		reed.material_override = _material(Color(0.15, 0.38, 0.27))
		add_child(reed)
	if not OS.has_feature("mobile"):
		var fen_glow := OmniLight3D.new()
		fen_glow.position = Vector3(34, 1.8, -31)
		fen_glow.light_color = Palette.MOSS_GLOW
		fen_glow.light_energy = 0.8
		fen_glow.omni_range = 10.0
		add_child(fen_glow)

func _add_fen_pool(position: Vector3, dimensions: Vector3) -> void:
	var water := MeshInstance3D.new()
	var water_mesh := PlaneMesh.new()
	water_mesh.size = Vector2(dimensions.x, dimensions.z)
	water_mesh.subdivide_width = 18 if OS.has_feature("mobile") else 28
	water_mesh.subdivide_depth = 18 if OS.has_feature("mobile") else 28
	water.mesh = water_mesh
	water.material_override = WaterSurfaceScript.create_material(Color(0.035, 0.27, 0.22, 0.76), 0.72)
	water.position = position + Vector3(0, 0.045, 0)
	add_child(water)

func _build_shardsfall_ruins() -> void:
	# A readable landmark frames the starting camp and gives the player a visual anchor.
	var stone := Color(0.29, 0.36, 0.39)
	for x in [-4.8, 4.8]:
		for z in [-8.0, -2.0]:
			_add_box("Ruined Beacon Pillar", Vector3(x, 2.0, z), Vector3(0.85, 4.0, 0.85), stone, true)
			_add_box("Pillar Cap", Vector3(x, 4.15, z), Vector3(1.25, 0.35, 1.25), Color(0.42, 0.52, 0.53), false)
	_add_box("Ruined Beacon Lintel", Vector3(0, 4.0, -8.0), Vector3(10.2, 0.75, 0.9), stone, true)
	_add_box("Beacon Pedestal", Vector3(0, 0.45, -5.0), Vector3(2.4, 0.9, 2.4), Color(0.22, 0.31, 0.34), true)
	var core := MeshInstance3D.new()
	var core_mesh := PrismMesh.new()
	core_mesh.size = Vector3(0.75, 1.9, 0.75)
	core.mesh = core_mesh
	core.position = Vector3(0, 1.8, -5.0)
	var core_mat := _material(Color(0.08, 0.65, 0.8))
	core_mat.emission_enabled = true
	core_mat.emission = Color(0.02, 0.42, 0.62)
	core.material_override = core_mat
	add_child(core)
	var beacon_light := OmniLight3D.new()
	beacon_light.position = Vector3(0, 2.1, -5.0)
	beacon_light.light_color = Color(0.08, 0.72, 1.0)
	beacon_light.light_energy = 1.4
	beacon_light.omni_range = 12.0
	add_child(beacon_light)

func _build_trail_markers() -> void:
	var path_mat := _material(Color(0.34, 0.38, 0.35))
	for i in range(9):
		var slab := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(2.8, 0.12, 1.6)
		slab.mesh = mesh
		slab.material_override = path_mat
		slab.position = Vector3(0, 0.02, 1.5 + float(i) * 2.1)
		slab.rotation_degrees.y = randf_range(-5.0, 5.0)
		add_child(slab)
	for point in [Vector3(-13, 0, -13), Vector3(13, 0, -13), Vector3(-13, 0, 13), Vector3(13, 0, 13)]:
		_add_rock_cluster(point)
	
func _add_rock_cluster(center: Vector3) -> void:
	for i in range(4):
		var rock := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = randf_range(0.5, 1.1)
		mesh.height = mesh.radius * 1.4
		rock.mesh = mesh
		rock.position = center + Vector3(randf_range(-1.5, 1.5), mesh.height * 0.35, randf_range(-1.5, 1.5))
		rock.scale = Vector3(1.0, randf_range(0.7, 1.3), 1.0)
		rock.material_override = _material(Color(0.24, 0.29, 0.31))
		add_child(rock)
