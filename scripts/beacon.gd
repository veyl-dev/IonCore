extends StaticBody3D

func _ready() -> void:
	add_to_group("player_structure")
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.72
	shape.height = 1.35
	collision.shape = shape
	collision.position.y = 0.68
	add_child(collision)

	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 0.55
	base_mesh.bottom_radius = 0.8
	base_mesh.height = 0.42
	base.mesh = base_mesh
	var base_mat := StandardMaterial3D.new()
	base_mat.albedo_color = Color(0.16, 0.23, 0.27)
	base_mat.metallic = 0.45
	base_mat.roughness = 0.42
	base.material_override = base_mat
	base.position.y = 0.22
	add_child(base)

	var crystal := MeshInstance3D.new()
	var crystal_mesh := PrismMesh.new()
	crystal_mesh.size = Vector3(0.55, 1.25, 0.55)
	crystal.mesh = crystal_mesh
	var crystal_mat := StandardMaterial3D.new()
	crystal_mat.albedo_color = Color(0.1, 0.75, 0.9)
	crystal_mat.emission_enabled = true
	crystal_mat.emission = Color(0.03, 0.42, 0.65)
	crystal_mat.metallic = 0.18
	crystal.material_override = crystal_mat
	crystal.position.y = 1.0
	add_child(crystal)

	var beacon_light := OmniLight3D.new()
	beacon_light.position.y = 1.1
	beacon_light.light_color = Color(0.08, 0.72, 1.0)
	beacon_light.light_energy = 1.1
	beacon_light.omni_range = 9.0
	add_child(beacon_light)

	var label := Label3D.new()
	label.text = "FIELD BEACON"
	label.font_size = 28
	label.pixel_size = 0.009
	label.position.y = 2.0
	label.modulate = Color(0.55, 0.9, 1.0)
	add_child(label)

func dismantle() -> void:
	GameState.unregister_beacon(global_position)
	GameState.add_item("Driftwood", 2)
	GameState.add_item("Basalt Shard", 1)
	GameState.message_requested.emit("Field Beacon dismantled. Some materials recovered.")
	queue_free()
