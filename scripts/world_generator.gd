extends RefCounted
## Deterministic noise sampler used by future streamed terrain chunks.

var world_seed := 8102026
var height_noise: FastNoiseLite
var detail_noise: FastNoiseLite
var heat_noise: FastNoiseLite
var moisture_noise: FastNoiseLite
var cavern_noise: FastNoiseLite
var river_noise: FastNoiseLite
var cave_volume_noise: FastNoiseLite

func configure(seed_value: int = 8102026) -> void:
	world_seed = seed_value
	height_noise = _make_noise(world_seed, 0.009, 5, 0.48)
	detail_noise = _make_noise(world_seed + 17, 0.038, 3, 0.52)
	heat_noise = _make_noise(world_seed + 31, 0.0022, 3, 0.5)
	moisture_noise = _make_noise(world_seed + 47, 0.0028, 3, 0.5)
	cavern_noise = _make_noise(world_seed + 71, 0.018, 4, 0.5)
	river_noise = _make_noise(world_seed + 83, 0.006, 3, 0.5)
	cave_volume_noise = _make_noise(world_seed + 97, 0.032, 4, 0.52)

func _make_noise(seed_value: int, frequency_value: float, octaves: int, gain: float) -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = frequency_value
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = octaves
	noise.fractal_gain = gain
	noise.fractal_lacunarity = 2.0
	return noise

func sample_base_height(x: float, z: float) -> float:
	if height_noise == null or detail_noise == null:
		configure(world_seed)
	var continents := height_noise.get_noise_2d(x, z)
	var surface_detail := detail_noise.get_noise_2d(x, z)
	var biome_weights := sample_biome_weights(x, z)
	var desert_weight := float(biome_weights.get("desert", 0.0))
	var snow_weight := float(biome_weights.get("snowy_tundra", 0.0))
	var swamp_weight := float(biome_weights.get("swamp", 0.0))
	var volcanic_weight := float(biome_weights.get("volcanic_wasteland", 0.0))
	var mushroom_weight := float(biome_weights.get("mushroom_jungle", 0.0))
	var floating_weight := float(biome_weights.get("floating_islands", 0.0))
	var dune_ripples := sin((x + z) * 0.035) * 0.55 + sin((x - z) * 0.021) * 0.35
	var snow_drifts := sin(x * 0.024) * 0.38 + cos(z * 0.019) * 0.32
	var marsh_mounds := sin(x * 0.027) * 0.28 + cos(z * 0.031) * 0.24
	var volcanic_ridges := absf(sin(x * 0.021 + z * 0.016)) * 0.72 + cos((x - z) * 0.027) * 0.22
	var fungal_mounds := sin(x * 0.031) * 0.42 + cos(z * 0.028) * 0.36
	var skyland_ridges := sin(x * 0.016) * 0.5 + cos(z * 0.019) * 0.46
	return continents * 7.5 + surface_detail * 1.35 + dune_ripples * desert_weight + snow_drifts * snow_weight + marsh_mounds * swamp_weight + volcanic_ridges * volcanic_weight + fungal_mounds * mushroom_weight + skyland_ridges * floating_weight

func sample_river_distance(x: float, z: float) -> float:
	if river_noise == null:
		configure(world_seed)
	var east_river_x := 86.0 + sin(z * 0.015) * 16.0 + river_noise.get_noise_2d(0.0, z) * 12.0
	var northern_river_z := -86.0 + cos(x * 0.014) * 14.0 + river_noise.get_noise_2d(x, 420.0) * 11.0
	return minf(absf(x - east_river_x), absf(z - northern_river_z))

func is_in_river(x: float, z: float) -> bool:
	return sample_river_distance(x, z) < 4.6

func sample_height(x: float, z: float) -> float:
	var base_height := sample_base_height(x, z)
	var river_distance := sample_river_distance(x, z)
	var channel_strength := 1.0 - _smoothstep_range(4.0, 13.0, river_distance)
	return base_height - channel_strength * 3.2

func _smoothstep_range(edge_start: float, edge_end: float, value: float) -> float:
	var t := clampf((value - edge_start) / (edge_end - edge_start), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

func sample_cave_density(x: float, y: float, z: float) -> float:
	if cave_volume_noise == null:
		configure(world_seed)
	return cave_volume_noise.get_noise_3d(x, y, z)

func is_cave_void(x: float, y: float, z: float) -> bool:
	return y < sample_height(x, z) - 3.0 and sample_cave_density(x, y, z) > 0.34

func should_place_cave_entrance(chunk_coord: Vector2i) -> bool:
	var selector := posmod(chunk_coord.x * 37 + chunk_coord.y * 53 + world_seed, 17)
	return selector == 0

func get_cave_entrance_offset(chunk_coord: Vector2i, size_value: float) -> Vector2:
	var x_step := posmod(chunk_coord.x * 19 + chunk_coord.y * 7 + world_seed, 5)
	var z_step := posmod(chunk_coord.x * 11 + chunk_coord.y * 23 + world_seed, 5)
	var offset := Vector2(5.0 + float(x_step) * 3.0, 5.0 + float(z_step) * 3.0)
	if sample_river_distance(float(chunk_coord.x) * size_value + offset.x, float(chunk_coord.y) * size_value + offset.y) < 9.0:
		offset = Vector2(size_value * 0.5, size_value * 0.5)
	return offset

func sample_biome_weights(x: float, z: float, depth: float = 0.0) -> Dictionary:
	if heat_noise == null or moisture_noise == null or cavern_noise == null:
		configure(world_seed)
	if depth > 12.0 and cavern_noise.get_noise_2d(x, z) > 0.12:
		return {"crystal_caves": 1.0}

	var heat := heat_noise.get_noise_2d(x, z)
	var moisture := moisture_noise.get_noise_2d(x, z)
	var snow := 1.0 - _smoothstep_range(-0.62, -0.18, heat)
	var desert := _smoothstep_range(0.22, 0.68, heat) * (1.0 - _smoothstep_range(-0.12, 0.42, moisture))
	var volcanic := _smoothstep_range(0.36, 0.78, heat) * _smoothstep_range(-0.16, 0.38, moisture)
	var swamp := _smoothstep_range(0.28, 0.72, moisture) * _smoothstep_range(-0.18, 0.42, heat)
	var mushroom := _smoothstep_range(0.16, 0.58, moisture) * (1.0 - _smoothstep_range(0.22, 0.64, heat))
	var floating := _smoothstep_range(0.3, 0.72, -heat) * _smoothstep_range(0.3, 0.72, -moisture)
	var strongest := maxf(maxf(snow, desert), maxf(volcanic, maxf(swamp, maxf(mushroom, floating))))
	var forest := maxf(0.08, 1.0 - strongest * 0.92)
	var weights := {
		"lush_forest": forest,
		"desert": desert,
		"snowy_tundra": snow,
		"swamp": swamp,
		"volcanic_wasteland": volcanic,
		"mushroom_jungle": mushroom,
		"floating_islands": floating
	}
	var total := 0.0
	for key in weights.keys():
		total += float(weights[key])
	if total > 0.0:
		for key in weights.keys():
			weights[key] = float(weights[key]) / total
	return weights

func sample_biome(x: float, z: float, depth: float = 0.0) -> String:
	var weights := sample_biome_weights(x, z, depth)
	var dominant := "lush_forest"
	var strongest := -1.0
	for key in weights.keys():
		var weight := float(weights[key])
		if weight > strongest:
			strongest = weight
			dominant = String(key)
	return dominant

func get_blended_biome_color(x: float, z: float, depth: float = 0.0) -> Color:
	var weights := sample_biome_weights(x, z, depth)
	var blended := Color(0, 0, 0, 1)
	for key in weights.keys():
		var profile: Dictionary = get_biome_profile(String(key))
		var tint: Color = profile.get("ground_color", Color("#385b42"))
		blended += tint * float(weights[key])
	return blended

func get_biome_profile(biome_key: String) -> Dictionary:
	var profiles := {
		"lush_forest": {"ground_color": Color("#385b42"), "rock_color": Color("#53615a"), "ambient_frequency": 72.0},
		"desert": {"ground_color": Color("#b38a55"), "rock_color": Color("#8a704f"), "plant_color": Color("#66885b"), "ambient_frequency": 48.0},
		"snowy_tundra": {"ground_color": Color("#b8d1d7"), "rock_color": Color("#7b969f"), "plant_color": Color("#e2f2f3"), "ambient_frequency": 62.0},
		"swamp": {"ground_color": Color("#334d3d"), "rock_color": Color("#46564a"), "plant_color": Color("#718b4e"), "water_color": Color("#17453b"), "ambient_frequency": 38.0},
		"volcanic_wasteland": {"ground_color": Color("#49322f"), "rock_color": Color("#57413d"), "heat_color": Color("#ff6a2e"), "ambient_frequency": 29.0},
		"mushroom_jungle": {"ground_color": Color("#624a69"), "rock_color": Color("#64516a"), "plant_color": Color("#b85f89"), "cap_color": Color("#a74c79"), "ambient_frequency": 84.0},
		"floating_islands": {"ground_color": Color("#637e78"), "rock_color": Color("#718b91"), "plant_color": Color("#80a78a"), "ambient_frequency": 96.0},
		"crystal_caves": {"ground_color": Color("#293f5b"), "rock_color": Color("#496b88"), "ambient_frequency": 112.0}
	}
	return profiles.get(biome_key, profiles["lush_forest"])
