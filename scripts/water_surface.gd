extends RefCounted
## Small, low-cost water shader shared by surface pools.
## PlaneMesh subdivisions provide enough vertices for gentle wave displacement.

static func create_material(tint: Color, wave_strength: float = 1.0) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode blend_mix, cull_disabled;

uniform vec4 water_tint : source_color = vec4(0.05, 0.42, 0.55, 0.78);
uniform float wave_strength = 1.0;

void vertex() {
	float wave_a = sin(UV.x * 17.0 + TIME * 0.85);
	float wave_b = cos(UV.y * 13.0 - TIME * 0.62);
	float wave_c = sin((UV.x + UV.y) * 22.0 + TIME * 0.42);
	VERTEX.y += (wave_a * 0.035 + wave_b * 0.025 + wave_c * 0.012) * wave_strength;
}

void fragment() {
	float ripple_a = sin(UV.x * 32.0 + TIME * 0.75);
	float ripple_b = cos(UV.y * 26.0 - TIME * 0.58);
	float shimmer = (ripple_a + ripple_b) * 0.035;
	vec3 deep_color = water_tint.rgb * 0.72;
	vec3 surface_color = water_tint.rgb * 1.12;
	ALBEDO = mix(deep_color, surface_color, clamp(0.5 + shimmer, 0.0, 1.0));
	ROUGHNESS = 0.2;
	METALLIC = 0.08;
	SPECULAR = 0.65;
	ALPHA = water_tint.a;
	EMISSION = water_tint.rgb * (0.025 + max(shimmer, 0.0) * 0.12);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("water_tint", Color(tint.r, tint.g, tint.b, tint.a))
	material.set_shader_parameter("wave_strength", wave_strength)
	return material
