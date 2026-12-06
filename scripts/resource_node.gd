extends StaticBody3D

const Palette = preload("res://scripts/ion_palette.gd")
const CrystalPulseScript = preload("res://scripts/crystal_pulse.gd")
const IonAudioScript = preload("res://scripts/ion_audio.gd")

@export var resource_name := "Driftwood"
@export_range(1, 20) var yield_amount := 2
@export var respawn_seconds := 18.0

var available := true
var mesh_node: MeshInstance3D
var material: StandardMaterial3D
var glow_node: OmniLight3D

func _ready() -> void:
	add_to_group("harvestable")
	var is_crystal := resource_name in ["Ion Shard", "Mireglass", "Cinder Ore", "Auralith Bloom"]
	if resource_name in ["Mireglass", "Cinder Ore", "Auralith Bloom"]:
		add_to_group("rare_resource")

	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.88 if is_crystal else 0.72
	shape.shape = sphere
	shape.position.y = 0.58
	add_child(shape)

	mesh_node = MeshInstance3D.new()
	mesh_node.name = "ResourceVisual"
	if is_crystal:
		var prism := PrismMesh.new()
		match resource_name:
			"Ion Shard": prism.size = Vector3(0.58, 1.42, 0.58)
			"Mireglass": prism.size = Vector3(0.72, 1.08, 0.72)
			"Cinder Ore": prism.size = Vector3(0.82, 1.18, 0.82)
			"Auralith Bloom": prism.size = Vector3(0.54, 1.62, 0.54)
		mesh_node.mesh = prism
		mesh_node.position.y = 0.72
		mesh_node.rotation_degrees.y = 17.0
	else:
		var sphere_mesh := SphereMesh.new()
		sphere_mesh.radius = 0.55
		sphere_mesh.height = 1.0
		sphere_mesh.radial_segments = 8
		sphere_mesh.rings = 5
		mesh_node.mesh = sphere_mesh
		mesh_node.position.y = 0.5

	material = StandardMaterial3D.new()
	material.roughness = 0.24 if is_crystal else 0.82
	material.metallic = 0.12 if is_crystal else 0.0
	match resource_name:
		"Driftwood":
			material.albedo_color = Color("#5a4038")
		"Basalt Shard":
			material.albedo_color = Palette.BASALT
		"Ion Shard":
			material.albedo_color = Palette.CRYSTAL_CYAN
			material.emission = Palette.CYAN_DEEP
		"Mireglass":
			material.albedo_color = Palette.MOSS_GLOW
			material.emission = Color("#147f75")
		"Cinder Ore":
			material.albedo_color = Palette.CRYSTAL_AMBER
			material.emission = Palette.AMBER_DARK
		"Auralith Bloom":
			material.albedo_color = Palette.CRYSTAL_VIOLET
			material.emission = Palette.VIOLET_DEEP
		"Glowberry":
			material.albedo_color = Palette.ION_VIOLET
			material.emission = Palette.VIOLET_DEEP
	if is_crystal or resource_name == "Glowberry":
		material.emission_enabled = true
		material.emission_energy_multiplier = 1.45 if is_crystal else 0.72
	mesh_node.material_override = material
	add_child(mesh_node)

	if is_crystal:
		_add_crystal_facets()
		_add_ground_glow()

	glow_node = OmniLight3D.new()
	glow_node.name = "CrystalGlowLight"
	glow_node.light_color = Palette.crystal_color(resource_name) if is_crystal else Palette.ION_VIOLET
	glow_node.light_energy = 0.62 if is_crystal and not OS.has_feature("mobile") else (0.28 if resource_name == "Glowberry" and not OS.has_feature("mobile") else 0.0)
	glow_node.omni_range = 4.8 if is_crystal else 2.6
	glow_node.position.y = 0.82
	glow_node.shadow_enabled = false
	if not OS.has_feature("mobile"):
		add_child(glow_node)

	if is_crystal:
		var pulse := Node3D.new()
		pulse.name = "CrystalPulseController"
		pulse.set_script(CrystalPulseScript)
		pulse.base_emission_energy = 1.65
		pulse.base_light_energy = 0.62
		add_child(pulse)

func _add_crystal_facets() -> void:
	var tint := Palette.crystal_color(resource_name)
	for index in range(2):
		var facet := MeshInstance3D.new()
		facet.name = "ShardFacet_%d" % index
		var prism := PrismMesh.new()
		prism.size = Vector3(0.3, 0.82 + float(index) * 0.18, 0.3)
		facet.mesh = prism
		facet.position = Vector3(-0.28 if index == 0 else 0.3, 0.43, 0.12)
		facet.rotation_degrees = Vector3(0, -22.0 if index == 0 else 28.0, -9.0 if index == 0 else 8.0)
		var facet_material := StandardMaterial3D.new()
		facet_material.albedo_color = tint.lightened(0.18 if index == 0 else 0.02)
		facet_material.roughness = 0.18
		facet_material.metallic = 0.12
		facet_material.emission_enabled = true
		facet_material.emission = Palette.glow_color(resource_name)
		facet_material.emission_energy_multiplier = 1.25
		facet.material_override = facet_material
		facet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(facet)

func _add_ground_glow() -> void:
	var glow := MeshInstance3D.new()
	glow.name = "CrystalGroundGlow"
	var disc := CylinderMesh.new()
	disc.top_radius = 0.72
	disc.bottom_radius = 0.72
	disc.height = 0.018
	disc.radial_segments = 16
	glow.mesh = disc
	glow.position.y = 0.025
	var glow_material := StandardMaterial3D.new()
	glow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var tint := Palette.crystal_color(resource_name)
	glow_material.albedo_color = Color(tint.r, tint.g, tint.b, 0.13)
	glow_material.emission_enabled = true
	glow_material.emission = Palette.glow_color(resource_name)
	glow_material.emission_energy_multiplier = 0.58
	glow.material_override = glow_material
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glow)

func _spawn_harvest_sparks() -> void:
	var sparks := CPUParticles3D.new()
	sparks.name = "ResourceHarvestSparkles"
	sparks.amount = 5 if OS.has_feature("mobile") else 9
	sparks.lifetime = 0.32
	sparks.one_shot = true
	sparks.explosiveness = 1.0
	sparks.emitting = true
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3.UP
	process.spread = 180.0
	process.gravity = Vector3(0, -1.2, 0)
	process.initial_velocity_min = 0.7
	process.initial_velocity_max = 1.8
	process.scale_min = 0.45
	process.scale_max = 0.9
	process.color = Palette.crystal_color(resource_name)
	sparks.process_material = process
	var spark_mesh := SphereMesh.new()
	spark_mesh.radius = 0.045
	spark_mesh.height = 0.09
	var spark_material := StandardMaterial3D.new()
	spark_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_material.albedo_color = Palette.crystal_color(resource_name)
	spark_material.emission_enabled = true
	spark_material.emission = Palette.glow_color(resource_name)
	spark_material.emission_energy_multiplier = 1.3
	spark_mesh.material = spark_material
	sparks.draw_pass_1 = spark_mesh
	sparks.global_position = global_position + Vector3(0, 0.8, 0)
	get_tree().current_scene.add_child(sparks)
	sparks.finished.connect(sparks.queue_free)

func reveal() -> void:
	if not available:
		return
	material.emission_enabled = true
	material.emission_energy_multiplier = 2.6
	glow_node.light_energy = 1.15 if not OS.has_feature("mobile") else 0.0
	glow_node.omni_range = 6.0
	await get_tree().create_timer(5.0).timeout
	if is_instance_valid(self) and available:
		material.emission_energy_multiplier = 1.45
		glow_node.light_energy = 0.62 if not OS.has_feature("mobile") else 0.0
		glow_node.omni_range = 4.8

func harvest() -> bool:
	if not available:
		return false
	available = false
	IonAudioScript.play(self, "pickup")
	_spawn_harvest_sparks()
	mesh_node.visible = false
	for facet in find_children("ShardFacet_*", "MeshInstance3D", true, false):
		facet.visible = false
	for visual in find_children("CrystalGroundGlow", "MeshInstance3D", true, false):
		visual.visible = false
	glow_node.visible = false
	GameState.add_item(resource_name, yield_amount)
	GameState.message_requested.emit("+%d %s" % [yield_amount, resource_name])
	await get_tree().create_timer(respawn_seconds).timeout
	if not is_instance_valid(self):
		return false
	available = true
	mesh_node.visible = true
	for facet in find_children("ShardFacet_*", "MeshInstance3D", true, false):
		facet.visible = true
	for visual in find_children("CrystalGroundGlow", "MeshInstance3D", true, false):
		visual.visible = true
	glow_node.visible = true
	return true
