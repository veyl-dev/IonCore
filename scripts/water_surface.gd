extends RefCounted
## Shared animated alien-water material. One cached shader serves every streamed river and pool.

static var _shared_water_shader: Shader

static func create_material(tint: Color, wave_strength: float = 1.0, glow_strength: float = 0.62) -> ShaderMaterial:
	if _shared_water_shader == null:
		_shared_water_shader = Shader.new()
		_shared_water_shader.code = """
shader_type spatial;
render_mode blend_mix, cull_disabled;

uniform vec4 water_tint : source_color = vec4(0.035, 0.34, 0.48, 0.82);
uniform float wave_strength = 1.0;
uniform float glow_strength = 0.62;

void vertex() {
	float wave_a = sin(UV.x * 17.0 + TIME * 0.72);
	float wave_b = cos(UV.y * 13.0 - TIME * 0.58);
	float wave_c = sin((UV.x + UV.y) * 22.0 + TIME * 0.36);
	VERTEX.y += (wave_a * 0.032 + wave_b * 0.022 + wave_c * 0.012) * wave_strength;
}

void fragment() {
	float ripple_a = sin(UV.x * 31.0 + TIME * 0.68);
	float ripple_b = cos(UV.y * 27.0 - TIME * 0.52);
	float ripple = (ripple_a + ripple_b) * 0.5;
	float caustic_wave = sin(UV.x * 13.0 + UV.y * 9.0 + TIME * 0.42);
	float caustic = pow(max(caustic_wave, 0.0), 7.0);
	float fresnel = pow(1.0 - max(dot(normalize(NORMAL), normalize(VIEW)), 0.0), 3.0);

	vec3 deep_color = water_tint.rgb * 0.32;
	vec3 surface_color = water_tint.rgb * 0.92 + vec3(0.025, 0.09, 0.12);
	float surface_mix = clamp(0.48 + ripple * 0.11 + caustic * 0.16 + fresnel * 0.12, 0.0, 1.0);
	ALBEDO = mix(deep_color, surface_color, surface_mix);
	ROUGHNESS = 0.17;
	METALLIC = 0.12;
	SPECULAR = 0.72;
	ALPHA = water_tint.a;
	EMISSION = water_tint.rgb * (0.08 + caustic * 0.42 + fresnel * 0.48) * glow_strength;
}
"""
	var material := ShaderMaterial.new()
	material.shader = _shared_water_shader
	material.set_shader_parameter("water_tint", Color(tint.r, tint.g, tint.b, tint.a))
	material.set_shader_parameter("wave_strength", wave_strength)
	material.set_shader_parameter("glow_strength", glow_strength)
	return material
