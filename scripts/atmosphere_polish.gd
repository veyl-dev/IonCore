extends RefCounted
## Applies the locked IonCore bioluminescent-night look without changing world gameplay.

const Palette = preload("res://scripts/ion_palette.gd")

static func apply_profile(world_environment: WorldEnvironment, sky_material: ProceduralSkyMaterial, sun: DirectionalLight3D, rim_light: DirectionalLight3D = null) -> void:
	if world_environment == null or world_environment.environment == null or sky_material == null or sun == null:
		push_warning("IonCore atmosphere profile skipped: required environment node is missing.")
		return

	var environment := world_environment.environment
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 0.98
	environment.adjustment_contrast = 1.16
	environment.adjustment_saturation = 1.18

	# Let the sky provide the ambient tint so the horizon and shaded surfaces agree.
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_color = Palette.HORIZON_TEAL
	environment.ambient_light_energy = 0.52
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_BG

	# Fog deliberately shares the horizon hue; this removes the hard gray cut-off.
	environment.fog_enabled = true
	environment.fog_light_color = Color("#16394a")
	environment.fog_density = 0.0042
	environment.fog_sun_scatter = 0.16
	environment.fog_aerial_perspective = 0.24

	# Compatibility renderer devices still get emissive materials and fake light halos.
	# Native glow is an extra when supported by the active renderer/device.
	environment.glow_enabled = true
	environment.glow_intensity = 0.78
	environment.glow_strength = 1.05
	environment.glow_bloom = 0.12
	environment.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	environment.glow_hdr_threshold = 0.82
	environment.glow_levels = PackedFloat32Array([0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 1.0])

	sky_material.sky_top_color = Palette.VOID
	sky_material.sky_horizon_color = Color("#1b4053")
	sky_material.ground_bottom_color = Color("#080f20")
	sky_material.ground_horizon_color = Color("#153545")
	sky_material.sun_angle_max = 14.0
	sky_material.sun_curve = 0.16

	sun.light_color = Color("#b6d5df")
	sun.light_energy = 0.95
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 38.0
	sun.shadow_bias = 0.055
	sun.shadow_normal_bias = 0.85

	if rim_light != null:
		rim_light.light_color = Palette.CYAN
		rim_light.light_energy = 0.24
		rim_light.shadow_enabled = false
		rim_light.rotation_degrees = Vector3(-18.0, 148.0, 0.0)
