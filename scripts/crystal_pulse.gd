extends Node3D
## Tiny shared animator for emissive crystal groups. Keeps the pulse material-driven on mobile.

@export_range(0.1, 4.0, 0.05) var pulse_speed := 1.35
@export_range(0.1, 4.0, 0.05) var base_emission_energy := 1.65
@export_range(0.0, 2.0, 0.05) var base_light_energy := 0.72

var _clock := 0.0
var _phase := 0.0
var _materials: Array[StandardMaterial3D] = []
var _glow_light: OmniLight3D

func _ready() -> void:
	_phase = global_position.x * 0.13 + global_position.z * 0.19
	var search_root: Node = get_parent() if get_parent() != null else self
	for node in search_root.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		var material := mesh_node.material_override as StandardMaterial3D
		if material == null and mesh_node.mesh != null:
			material = mesh_node.mesh.surface_get_material(0) as StandardMaterial3D
		if material != null and material.emission_enabled and not _materials.has(material):
			_materials.append(material)
	_glow_light = search_root.find_child("CrystalGlowLight", true, false) as OmniLight3D

func _process(delta: float) -> void:
	_clock += delta * pulse_speed
	var pulse := 0.82 + 0.18 * (0.5 + 0.5 * sin(_clock + _phase))
	for material in _materials:
		if is_instance_valid(material):
			material.emission_energy_multiplier = base_emission_energy * pulse
	if is_instance_valid(_glow_light):
		_glow_light.light_energy = base_light_energy * (0.78 + pulse * 0.34)
