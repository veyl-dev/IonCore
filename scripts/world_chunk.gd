extends Node3D

const WaterSurfaceScript = preload("res://scripts/water_surface.gd")
## Low-poly deterministic terrain tile with a single mesh and collision body.

var chunk_coord := Vector2i.ZERO
var chunk_size := 24.0
var resolution := 8
var generator
var river_surface_material: ShaderMaterial
var swamp_water_material: ShaderMaterial
var lava_surface_material: ShaderMaterial

func build_chunk(coord: Vector2i, size_value: float, resolution_value: int, world_generator) -> void:
	chunk_coord = coord
	chunk_size = size_value
	resolution = resolution_value
	generator = world_generator
	river_surface_material = WaterSurfaceScript.create_material(Color(0.035, 0.34, 0.48, 0.82), 0.28)
	swamp_water_material = WaterSurfaceScript.create_material(Color(0.025, 0.22, 0.16, 0.86), 0.18)
	lava_surface_material = WaterSurfaceScript.create_material(Color(0.92, 0.16, 0.025, 0.94), 0.12)
	position = Vector3(float(coord.x) * chunk_size, 0.0, float(coord.y) * chunk_size)
	name = "TerrainChunk_%d_%d" % [coord.x, coord.y]
	set_meta("chunk_coord", coord)

	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step := chunk_size / float(resolution)
	for z in range(resolution):
		for x in range(resolution):
			var x0 := float(x) * step
			var x1 := float(x + 1) * step
			var z0 := float(z) * step
			var z1 := float(z + 1) * step
			var a := _make_point(x0, z0)
			var b := _make_point(x1, z0)
			var c := _make_point(x0, z1)
			var d := _make_point(x1, z1)
			_add_vertex(surface, a)
			_add_vertex(surface, c)
			_add_vertex(surface, b)
			_add_vertex(surface, b)
			_add_vertex(surface, c)
			_add_vertex(surface, d)

			var cell_center_x := (x0 + x1) * 0.5
			var cell_center_z := (z0 + z1) * 0.5
			var global_center_x := position.x + cell_center_x
			var global_center_z := position.z + cell_center_z
			if generator.is_in_river(global_center_x, global_center_z):
				_add_river_surface(cell_center_x, cell_center_z, step, global_center_x, global_center_z)

	surface.generate_normals()
	surface.index()
	var terrain_mesh := surface.commit()
	var terrain_material := StandardMaterial3D.new()
	terrain_material.vertex_color_use_as_albedo = true
	terrain_material.roughness = 0.96
	terrain_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "TerrainSurface"
	mesh_instance.mesh = terrain_mesh
	mesh_instance.material_override = terrain_material
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mesh_instance)

	var body := StaticBody3D.new()
	body.name = "TerrainCollision"
	var collision := CollisionShape3D.new()
	collision.shape = terrain_mesh.create_trimesh_shape()
	body.add_child(collision)
	add_child(body)

	if generator.should_place_cave_entrance(chunk_coord):
		var entrance_offset: Vector2 = generator.get_cave_entrance_offset(chunk_coord, chunk_size)
		_add_cave_entrance(entrance_offset)
	_add_desert_vegetation()
	_add_snowy_tundra_vegetation()
	_add_swamp_vegetation()
	_add_volcanic_features()
	_add_mushroom_jungle_features()
	_add_floating_islands()

func _add_floating_islands() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(chunk_coord.x * 83492791 + chunk_coord.y * 19349663 + 2302026)
	var candidates := 2 if OS.has_feature("mobile") else 4
	var created_island := false
	for index in range(candidates):
		var local_x := rng.randf_range(4.0, chunk_size - 4.0)
		var local_z := rng.randf_range(4.0, chunk_size - 4.0)
		var global_x := position.x + local_x
		var global_z := position.z + local_z
		if generator.sample_biome(global_x, global_z) != "floating_islands":
			continue
		var ground_height: float = generator.sample_height(global_x, global_z)
		var island_y := ground_height + rng.randf_range(7.0, 10.0)
		var island := MeshInstance3D.new()
		island.name = "FloatingSkyland"
		var island_mesh := SphereMesh.new()
		island_mesh.radius = 3.0
		island_mesh.height = 1.3
		island_mesh.radial_segments = 9
		island_mesh.rings = 5
		island.mesh = island_mesh
		island.position = Vector3(local_x, island_y, local_z)
		island.scale = Vector3(1.25, 0.9, 1.25)
		var island_material := StandardMaterial3D.new()
		island_material.albedo_color = Color("#637e78")
		island_material.roughness = 0.9
		island.material_override = island_material
		add_child(island)

		var underside := MeshInstance3D.new()
		var underside_mesh := CylinderMesh.new()
		underside_mesh.top_radius = 0.12
		underside_mesh.bottom_radius = 1.45
		underside_mesh.height = 4.2
		underside_mesh.radial_segments = 7
		underside.mesh = underside_mesh
		underside.position = Vector3(local_x, island_y - 2.45, local_z)
		var underside_material := StandardMaterial3D.new()
		underside_material.albedo_color = Color("#435b59")
		underside_material.roughness = 0.98
		underside.material_override = underside_material
		add_child(underside)

		var anchor_crystal := MeshInstance3D.new()
		var crystal_mesh := PrismMesh.new()
		crystal_mesh.size = Vector3(0.48, 1.5, 0.48)
		anchor_crystal.mesh = crystal_mesh
		anchor_crystal.position = Vector3(local_x, island_y + 1.05, local_z)
		var crystal_material := StandardMaterial3D.new()
		crystal_material.albedo_color = Color("#7fd8d1")
		crystal_material.emission_enabled = true
		crystal_material.emission = Color("#277f85")
		anchor_crystal.material_override = crystal_material
		anchor_crystal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(anchor_crystal)

		var platform_body := StaticBody3D.new()
		platform_body.name = "SkylandPlatformCollision"
		platform_body.position = island.position
		var platform_shape := CollisionShape3D.new()
		var platform_box := BoxShape3D.new()
		platform_box.size = Vector3(7.0, 1.0, 7.0)
		platform_shape.shape = platform_box
		platform_body.add_child(platform_shape)
		add_child(platform_body)
		created_island = true

	if created_island and not OS.has_feature("mobile"):
		var sky_light := OmniLight3D.new()
		sky_light.position = Vector3(chunk_size * 0.5, 9.0, chunk_size * 0.5)
		sky_light.light_color = Color("#65c9c7")
		sky_light.light_energy = 0.22
		sky_light.omni_range = 7.0
		add_child(sky_light)
func _add_mushroom_jungle_features() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(chunk_coord.x * 73856093 + chunk_coord.y * 83492791 + 2202026)
	var stem_transforms: Array[Transform3D] = []
	var cap_transforms: Array[Transform3D] = []
	var spot_transforms: Array[Transform3D] = []
	var candidates := 8 if OS.has_feature("mobile") else 16
	for index in range(candidates):
		var local_x := rng.randf_range(2.0, chunk_size - 2.0)
		var local_z := rng.randf_range(2.0, chunk_size - 2.0)
		var global_x := position.x + local_x
		var global_z := position.z + local_z
		if generator.sample_biome(global_x, global_z) != "mushroom_jungle":
			continue
		if generator.sample_river_distance(global_x, global_z) < 7.0:
			continue
		var scale_value := rng.randf_range(0.78, 1.3)
		var height: float = generator.sample_height(global_x, global_z)
		var rotation := rng.randf_range(0.0, TAU)
		var stem_basis := Basis(Vector3.UP, rotation).scaled(Vector3(0.48, 1.5, 0.48) * scale_value)
		var cap_basis := Basis(Vector3.UP, rotation).scaled(Vector3(1.22, 0.58, 1.22) * scale_value)
		stem_transforms.append(Transform3D(stem_basis, Vector3(local_x, height + 1.0 * scale_value, local_z)))
		cap_transforms.append(Transform3D(cap_basis, Vector3(local_x, height + 2.35 * scale_value, local_z)))
		for spot_index in range(3):
			var spot_angle := float(spot_index) * TAU / 3.0 + rotation
			var spot_position := Vector3(local_x + cos(spot_angle) * 0.48 * scale_value, height + 2.62 * scale_value, local_z + sin(spot_angle) * 0.48 * scale_value)
			spot_transforms.append(Transform3D(Basis().scaled(Vector3.ONE * scale_value), spot_position))
	if stem_transforms.is_empty():
		return

	var stem_mesh := CylinderMesh.new()
	stem_mesh.top_radius = 0.24
	stem_mesh.bottom_radius = 0.34
	stem_mesh.height = 1.9
	stem_mesh.radial_segments = 7
	var stem_material := StandardMaterial3D.new()
	stem_material.albedo_color = Color("#e5c9bc")
	stem_material.roughness = 0.96
	stem_mesh.material = stem_material
	_add_multimesh_batch("GiantMushroomStems", stem_mesh, stem_material, stem_transforms)

	var cap_mesh := SphereMesh.new()
	cap_mesh.radius = 1.12
	cap_mesh.height = 0.82
	cap_mesh.radial_segments = 9
	cap_mesh.rings = 5
	var cap_material := StandardMaterial3D.new()
	cap_material.albedo_color = Color("#a74c79")
	cap_material.roughness = 0.78
	cap_material.emission_enabled = true
	cap_material.emission = Color("#351025")
	cap_mesh.material = cap_material
	_add_multimesh_batch("GiantMushroomCaps", cap_mesh, cap_material, cap_transforms)

	var spot_mesh := SphereMesh.new()
	spot_mesh.radius = 0.12
	spot_mesh.height = 0.12
	spot_mesh.radial_segments = 5
	spot_mesh.rings = 3
	var spot_material := StandardMaterial3D.new()
	spot_material.albedo_color = Color("#f4d5a1")
	spot_material.emission_enabled = true
	spot_material.emission = Color("#9b5a38")
	spot_mesh.material = spot_material
	_add_multimesh_batch("MushroomGlowSpots", spot_mesh, spot_material, spot_transforms)
func _add_volcanic_features() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(chunk_coord.x * 19349663 + chunk_coord.y * 73856093 + 7102026)
	var spire_transforms: Array[Transform3D] = []
	var candidates := 14 if OS.has_feature("mobile") else 28
	for index in range(candidates):
		var local_x := rng.randf_range(1.0, chunk_size - 1.0)
		var local_z := rng.randf_range(1.0, chunk_size - 1.0)
		var global_x := position.x + local_x
		var global_z := position.z + local_z
		if generator.sample_biome(global_x, global_z) != "volcanic_wasteland":
			continue
		if generator.sample_river_distance(global_x, global_z) < 8.0:
			continue
		var scale_value := rng.randf_range(0.65, 1.35)
		var height: float = generator.sample_height(global_x, global_z)
		var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(scale_value, scale_value, scale_value))
		spire_transforms.append(Transform3D(basis, Vector3(local_x, height + 0.9 * scale_value, local_z)))
	if not spire_transforms.is_empty():
		var spire_mesh := PrismMesh.new()
		spire_mesh.size = Vector3(0.82, 1.8, 0.82)
		var spire_material := StandardMaterial3D.new()
		spire_material.albedo_color = Color("#3b2929")
		spire_material.roughness = 0.88
		spire_material.emission_enabled = true
		spire_material.emission = Color("#40180f")
		_add_multimesh_batch("ObsidianSpireBatch", spire_mesh, spire_material, spire_transforms)

	var fissure_candidates := 3 if OS.has_feature("mobile") else 6
	var added_light := false
	for index in range(fissure_candidates):
		var local_x := rng.randf_range(2.0, chunk_size - 2.0)
		var local_z := rng.randf_range(2.0, chunk_size - 2.0)
		var global_x := position.x + local_x
		var global_z := position.z + local_z
		if generator.sample_biome(global_x, global_z) != "volcanic_wasteland":
			continue
		var fissure_mesh := PlaneMesh.new()
		fissure_mesh.size = Vector2(rng.randf_range(2.0, 3.8), rng.randf_range(0.55, 1.2))
		fissure_mesh.subdivide_width = 3
		fissure_mesh.subdivide_depth = 2
		var fissure := MeshInstance3D.new()
		fissure.name = "LavaFissure"
		fissure.mesh = fissure_mesh
		fissure.position = Vector3(local_x, generator.sample_height(global_x, global_z) + 0.035, local_z)
		fissure.rotation.y = rng.randf_range(0.0, TAU)
		fissure.material_override = lava_surface_material
		fissure.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fissure)
		if not added_light and not OS.has_feature("mobile"):
			var heat_light := OmniLight3D.new()
			heat_light.position = fissure.position + Vector3(0, 0.35, 0)
			heat_light.light_color = Color("#ff5a24")
			heat_light.light_energy = 0.38
			heat_light.omni_range = 4.2
			add_child(heat_light)
			added_light = true
func _add_swamp_vegetation() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(chunk_coord.x * 83492791 + chunk_coord.y * 73856093 + 3102026)
	var reed_transforms: Array[Transform3D] = []
	var head_transforms: Array[Transform3D] = []
	var candidates := 18 if OS.has_feature("mobile") else 36
	for index in range(candidates):
		var local_x := rng.randf_range(1.0, chunk_size - 1.0)
		var local_z := rng.randf_range(1.0, chunk_size - 1.0)
		var global_x := position.x + local_x
		var global_z := position.z + local_z
		if generator.sample_biome(global_x, global_z) != "swamp":
			continue
		var scale_value := rng.randf_range(0.75, 1.25)
		var height: float = generator.sample_height(global_x, global_z)
		var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(scale_value, scale_value, scale_value))
		reed_transforms.append(Transform3D(basis, Vector3(local_x, height + 0.55 * scale_value, local_z)))
		head_transforms.append(Transform3D(basis, Vector3(local_x, height + 1.12 * scale_value, local_z)))
	if not reed_transforms.is_empty():
		var reed_mesh := CylinderMesh.new()
		reed_mesh.top_radius = 0.035
		reed_mesh.bottom_radius = 0.065
		reed_mesh.height = 1.1
		reed_mesh.radial_segments = 4
		var reed_material := StandardMaterial3D.new()
		reed_material.albedo_color = Color("#718b4e")
		reed_material.roughness = 0.98
		reed_mesh.material = reed_material
		_add_multimesh_batch("SwampReeds", reed_mesh, reed_material, reed_transforms)

		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.075
		head_mesh.height = 0.22
		head_mesh.radial_segments = 5
		head_mesh.rings = 3
		var head_material := StandardMaterial3D.new()
		head_material.albedo_color = Color("#76523b")
		head_material.roughness = 0.9
		head_mesh.material = head_material
		_add_multimesh_batch("SwampReedHeads", head_mesh, head_material, head_transforms)

	var pool_candidates := 3 if OS.has_feature("mobile") else 6
	for index in range(pool_candidates):
		var local_x := rng.randf_range(2.0, chunk_size - 2.0)
		var local_z := rng.randf_range(2.0, chunk_size - 2.0)
		var global_x := position.x + local_x
		var global_z := position.z + local_z
		if generator.sample_biome(global_x, global_z) != "swamp":
			continue
		var pool_mesh := PlaneMesh.new()
		pool_mesh.size = Vector2(rng.randf_range(2.0, 4.0), rng.randf_range(2.0, 3.6))
		pool_mesh.subdivide_width = 3
		pool_mesh.subdivide_depth = 3
		var pool := MeshInstance3D.new()
		pool.name = "MarshPool"
		pool.mesh = pool_mesh
		pool.position = Vector3(local_x, generator.sample_height(global_x, global_z) + 0.035, local_z)
		pool.material_override = swamp_water_material
		pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(pool)
func _add_snowy_tundra_vegetation() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(chunk_coord.x * 19349663 + chunk_coord.y * 83492791 + 5102026)
	var trunk_transforms: Array[Transform3D] = []
	var canopy_transforms: Array[Transform3D] = []
	var candidates := 14 if OS.has_feature("mobile") else 26
	for index in range(candidates):
		var local_x := rng.randf_range(1.5, chunk_size - 1.5)
		var local_z := rng.randf_range(1.5, chunk_size - 1.5)
		var global_x := position.x + local_x
		var global_z := position.z + local_z
		if generator.sample_biome(global_x, global_z) != "snowy_tundra":
			continue
		if generator.sample_river_distance(global_x, global_z) < 9.0:
			continue
		var scale_value := rng.randf_range(0.78, 1.28)
		var height: float = generator.sample_height(global_x, global_z)
		var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(scale_value, scale_value, scale_value))
		trunk_transforms.append(Transform3D(basis, Vector3(local_x, height + 0.58 * scale_value, local_z)))
		canopy_transforms.append(Transform3D(basis, Vector3(local_x, height + 1.75 * scale_value, local_z)))
	if trunk_transforms.is_empty():
		return

	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.1
	trunk_mesh.bottom_radius = 0.2
	trunk_mesh.height = 1.15
	trunk_mesh.radial_segments = 6
	var trunk_material := StandardMaterial3D.new()
	trunk_material.albedo_color = Color("#46545a")
	trunk_material.roughness = 0.96
	trunk_mesh.material = trunk_material
	_add_multimesh_batch("SnowPineTrunks", trunk_mesh, trunk_material, trunk_transforms)

	var canopy_mesh := CylinderMesh.new()
	canopy_mesh.top_radius = 0.04
	canopy_mesh.bottom_radius = 0.78
	canopy_mesh.height = 2.8
	canopy_mesh.radial_segments = 5
	var canopy_material := StandardMaterial3D.new()
	canopy_material.albedo_color = Color("#d4e8eb")
	canopy_material.roughness = 0.92
	canopy_mesh.material = canopy_material
	_add_multimesh_batch("SnowPineCanopies", canopy_mesh, canopy_material, canopy_transforms)

func _add_multimesh_batch(batch_name: String, source_mesh: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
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
func _add_desert_vegetation() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(chunk_coord.x * 73856093 + chunk_coord.y * 19349663 + 8102026)
	var transforms: Array[Transform3D] = []
	var candidates := 18 if OS.has_feature("mobile") else 34
	for index in range(candidates):
		var local_x := rng.randf_range(1.0, chunk_size - 1.0)
		var local_z := rng.randf_range(1.0, chunk_size - 1.0)
		var global_x := position.x + local_x
		var global_z := position.z + local_z
		if generator.sample_biome(global_x, global_z) != "desert":
			continue
		if generator.sample_river_distance(global_x, global_z) < 8.0:
			continue
		var scale_value := rng.randf_range(0.72, 1.28)
		var height: float = generator.sample_height(global_x, global_z)
		var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(scale_value, scale_value, scale_value))
		transforms.append(Transform3D(basis, Vector3(local_x, height + 0.65 * scale_value, local_z)))
	if transforms.is_empty():
		return

	var plant_mesh := CylinderMesh.new()
	plant_mesh.top_radius = 0.11
	plant_mesh.bottom_radius = 0.24
	plant_mesh.height = 1.3
	plant_mesh.radial_segments = 6
	var plant_material := StandardMaterial3D.new()
	plant_material.albedo_color = Color("#66885b")
	plant_material.roughness = 0.94
	plant_mesh.material = plant_material
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = plant_mesh
	multimesh.instance_count = transforms.size()
	for index in range(transforms.size()):
		multimesh.set_instance_transform(index, transforms[index])
	var plants := MultiMeshInstance3D.new()
	plants.name = "DesertSucculents"
	plants.multimesh = multimesh
	plants.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(plants)
func _add_cave_entrance(local_offset: Vector2) -> void:
	var global_x := position.x + local_offset.x
	var global_z := position.z + local_offset.y
	var surface_y: float = generator.sample_height(global_x, global_z)
	var orientation := float(posmod(chunk_coord.x * 11 + chunk_coord.y * 17, 4)) * PI * 0.5

	var portal_ring := MeshInstance3D.new()
	portal_ring.name = "CaveEntranceRim"
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 1.35
	ring_mesh.outer_radius = 1.82
	ring_mesh.rings = 28
	ring_mesh.ring_segments = 10
	portal_ring.mesh = ring_mesh
	portal_ring.position = Vector3(local_offset.x, surface_y + 1.72, local_offset.y)
	portal_ring.rotation.y = orientation
	var ring_material := StandardMaterial3D.new()
	ring_material.albedo_color = Color("#344b56")
	ring_material.roughness = 0.82
	ring_material.emission_enabled = true
	ring_material.emission = Color("#123b50")
	portal_ring.material_override = ring_material
	add_child(portal_ring)

	var portal_face := MeshInstance3D.new()
	portal_face.name = "CaveDarkness"
	var face_mesh := QuadMesh.new()
	face_mesh.size = Vector2(2.65, 3.35)
	portal_face.mesh = face_mesh
	portal_face.position = portal_ring.position + Vector3(0, 0, 0.09).rotated(Vector3.UP, orientation)
	portal_face.rotation.y = orientation
	var face_material := StandardMaterial3D.new()
	face_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	face_material.albedo_color = Color("#050d17")
	face_material.emission_enabled = true
	face_material.emission = Color("#071b2a")
	portal_face.material_override = face_material
	add_child(portal_face)

	for side in [-1.0, 1.0]:
		var crystal := MeshInstance3D.new()
		var crystal_mesh := PrismMesh.new()
		crystal_mesh.size = Vector3(0.42, 1.25, 0.42)
		crystal.mesh = crystal_mesh
		crystal.position = portal_ring.position + Vector3(side * 2.0, -0.72, 0.0).rotated(Vector3.UP, orientation)
		var crystal_material := StandardMaterial3D.new()
		crystal_material.albedo_color = Color("#278ca7")
		crystal_material.emission_enabled = true
		crystal_material.emission = Color("#0d6684")
		crystal.material_override = crystal_material
		crystal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(crystal)

	var entrance_label := Label3D.new()
	entrance_label.text = "CAVE DESCENT"
	entrance_label.font_size = 22
	entrance_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	entrance_label.modulate = Color("#a7eaf0")
	entrance_label.position = portal_ring.position + Vector3(0, 2.65, 0)
	add_child(entrance_label)

	var entrance_area := Area3D.new()
	entrance_area.name = "CaveEntranceTrigger"
	entrance_area.add_to_group("cave_entrance")
	entrance_area.position = portal_ring.position
	var trigger_shape := CollisionShape3D.new()
	var trigger_sphere := SphereShape3D.new()
	trigger_sphere.radius = 2.35
	trigger_shape.shape = trigger_sphere
	entrance_area.add_child(trigger_shape)
	add_child(entrance_area)

func _make_point(local_x: float, local_z: float) -> Vector3:
	var global_x := position.x + local_x
	var global_z := position.z + local_z
	var sampled_height: float = generator.sample_height(global_x, global_z)
	var outside_distance := maxf(absf(global_x) - 50.0, absf(global_z) - 50.0)
	var edge_blend := clampf(outside_distance / 24.0, 0.0, 1.0)
	return Vector3(local_x, sampled_height * edge_blend, local_z)

func _add_vertex(surface: SurfaceTool, point: Vector3) -> void:
	var global_x := position.x + point.x
	var global_z := position.z + point.z
	var tint: Color = generator.get_blended_biome_color(global_x, global_z)
	var river_distance: float = generator.sample_river_distance(global_x, global_z)
	var shore_t := clampf((12.0 - river_distance) / 8.0, 0.0, 1.0)
	shore_t = shore_t * shore_t * (3.0 - 2.0 * shore_t)
	tint = tint.lerp(Color("#9b906e"), shore_t * 0.48)
	surface.set_color(tint)
	surface.add_vertex(point)

func _add_river_surface(local_x: float, local_z: float, step: float, global_x: float, global_z: float) -> void:
	var water_mesh := PlaneMesh.new()
	water_mesh.size = Vector2(step * 1.04, step * 1.04)
	water_mesh.subdivide_width = 3
	water_mesh.subdivide_depth = 3
	var water := MeshInstance3D.new()
	water.name = "RiverWater"
	water.mesh = water_mesh
	var water_level: float = generator.sample_base_height(global_x, global_z) - 1.0
	water.position = Vector3(local_x, water_level, local_z)
	water.material_override = swamp_water_material if generator.sample_biome(global_x, global_z) == "swamp" else river_surface_material
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
