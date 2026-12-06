extends StaticBody3D
@export var resource_name := "Driftwood"
@export_range(1, 20) var yield_amount := 2
@export var respawn_seconds := 18.0
var available := true
var mesh_node: MeshInstance3D
var material: StandardMaterial3D
var glow_node: OmniLight3D

func _ready() -> void:
	add_to_group("harvestable")
	if resource_name in ["Mireglass", "Cinder Ore", "Auralith Bloom"]:
		add_to_group("rare_resource")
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
	material = StandardMaterial3D.new()
	match resource_name:
		"Driftwood": material.albedo_color = Color(0.38, 0.22, 0.12)
		"Basalt Shard": material.albedo_color = Color(0.28, 0.34, 0.39)
		"Ion Shard":
			material.albedo_color = Color(0.1, 0.85, 1.0)
			material.emission_enabled = true
			material.emission = Color(0.05, 0.65, 1.0)
		"Glowberry":
			material.albedo_color = Color(0.75, 0.18, 0.9)
			material.emission_enabled = true
			material.emission = Color(0.35, 0.05, 0.5)
		"Mireglass":
			material.albedo_color = Color(0.12, 0.72, 0.57)
			material.emission_enabled = true
			material.emission = Color(0.03, 0.28, 0.19)
		"Cinder Ore":
			material.albedo_color = Color(0.8, 0.26, 0.08)
			material.emission_enabled = true
			material.emission = Color(0.45, 0.08, 0.015)
		"Auralith Bloom":
			material.albedo_color = Color(0.65, 0.35, 0.95)
			material.emission_enabled = true
			material.emission = Color(0.3, 0.08, 0.55)
	material.roughness = 0.42
	mesh.material = material
	add_child(mesh_node)
	glow_node = OmniLight3D.new()
	glow_node.light_color = material.albedo_color
	glow_node.light_energy = 0.5 if resource_name in ["Ion Shard", "Glowberry", "Mireglass", "Cinder Ore", "Auralith Bloom"] else 0.0
	glow_node.omni_range = 4.0
	add_child(glow_node)

func reveal() -> void:
	if not available:
		return
	material.emission_enabled = true
	material.emission = material.albedo_color * 1.3
	glow_node.light_energy = 1.8
	glow_node.omni_range = 8.0
	await get_tree().create_timer(5.0).timeout
	if is_instance_valid(self) and available:
		glow_node.light_energy = 0.5
		glow_node.omni_range = 4.0

func harvest() -> bool:
	if not available:
		return false
	available = false
	mesh_node.visible = false
	glow_node.visible = false
	GameState.add_item(resource_name, yield_amount)
	GameState.message_requested.emit("+%d %s" % [yield_amount, resource_name])
	await get_tree().create_timer(respawn_seconds).timeout
	if not is_instance_valid(self):
		return false
	available = true
	mesh_node.visible = true
	glow_node.visible = true
	return true
