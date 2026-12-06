extends Node3D
## Low-poly deterministic terrain tile with a single mesh and collision body.

var chunk_coord := Vector2i.ZERO
var chunk_size := 24.0
var resolution := 8
var generator

func build_chunk(coord: Vector2i, size_value: float, resolution_value: int, world_generator) -> void:
	chunk_coord = coord
	chunk_size = size_value
	resolution = resolution_value
	generator = world_generator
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
	var biome_key: String = generator.sample_biome(global_x, global_z)
	var profile: Dictionary = generator.get_biome_profile(biome_key)
	var tint: Color = profile.get("ground_color", Color("#385b42"))
	surface.set_color(tint)
	surface.add_vertex(point)
