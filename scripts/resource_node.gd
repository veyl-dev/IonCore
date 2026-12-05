extends StaticBody3D
@export var resource_name := "Driftwood"
@export_range(1, 20) var yield_amount := 2
@export var respawn_seconds := 18.0
var available := true
var mesh_node: MeshInstance3D

func _ready() -> void:
	add_to_group("harvestable")
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.0
	shape.shape = sphere
	add_child(shape)
	mesh_node = MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.65
	mesh.height = 1.3
	mesh_node.mesh = mesh
	var mat := StandardMaterial3D.new()
	match resource_name:
		"Driftwood": mat.albedo_color = Color(0.38, 0.22, 0.12)
		"Basalt Shard": mat.albedo_color = Color(0.28, 0.34, 0.39)
		"Ion Shard": 
			mat.albedo_color = Color(0.1, 0.85, 1.0)
			mat.emission_enabled = true
			mat.emission = Color(0.05, 0.65, 1.0)
		"Glowberry":
			mat.albedo_color = Color(0.75, 0.18, 0.9)
			mat.emission_enabled = true
			mat.emission = Color(0.35, 0.05, 0.5)
	mesh.material = mat
	add_child(mesh_node)
	var glow := OmniLight3D.new()
	glow.light_color = mat.albedo_color
	glow.light_energy = 0.45 if resource_name in ["Ion Shard", "Glowberry"] else 0.0
	glow.omni_range = 4.0
	add_child(glow)

func harvest() -> bool:
	if not available:
		return false
	available = false
	mesh_node.visible = false
	for child in get_children():
		if child is OmniLight3D:
			child.visible = false
	GameState.add_item(resource_name, yield_amount)
	GameState.message_requested.emit("+%d %s" % [yield_amount, resource_name])
	await get_tree().create_timer(respawn_seconds).timeout
	available = true
	mesh_node.visible = true
	for child in get_children():
		if child is OmniLight3D:
			child.visible = true
	return true
