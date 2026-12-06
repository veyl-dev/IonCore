extends RefCounted
## Applies a cohesive, low-cost visual profile to the existing world environment.
## Kept separate from world generation so the current landscape and gameplay stay intact.

static func apply_profile(world_environment: WorldEnvironment, sky_material: ProceduralSkyMaterial, sun: DirectionalLight3D) -> void:
	if world_environment == null or world_environment.environment == null or sky_material == null or sun == null:
		push_warning("IonCore atmosphere profile skipped: required environment node is missing.")
		return

	var environment := world_environment.environment
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 1.025
	environment.adjustment_contrast = 1.08
	environment.adjustment_saturation = 1.12
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#9bbbc5")
	environment.ambient_light_energy = 1.12
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	environment.fog_enabled = true
	environment.fog_light_color = Color("#8caeb4")
	environment.fog_density = 0.0038
	environment.fog_sun_scatter = 0.22
	environment.fog_aerial_perspective = 0.18

	sky_material.sky_top_color = Color("#102c43")
	sky_material.sky_horizon_color = Color("#7caaa7")
	sky_material.ground_bottom_color = Color("#182c2c")
	sky_material.ground_horizon_color = Color("#526e62")
	sky_material.sun_angle_max = 18.0
	sky_material.sun_curve = 0.12

	sun.light_color = Color("#ffe1b0")
	sun.light_energy = 1.65
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 48.0
	sun.shadow_bias = 0.08
	sun.shadow_normal_bias = 1.2
