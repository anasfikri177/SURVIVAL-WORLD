shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.24, 0.55, 0.58, 0.94);
uniform vec4 deep_color : source_color = vec4(0.025, 0.16, 0.23, 0.96);
uniform vec4 foam_color : source_color = vec4(0.72, 0.86, 0.82, 0.82);
uniform float wave_strength : hint_range(0.0, 0.12) = 0.035;

void vertex() {
	float wave_a = sin(VERTEX.z * 0.42 + TIME * 1.35);
	float wave_b = cos(VERTEX.z * 0.83 - VERTEX.x * 0.31 + TIME * 0.82);
	VERTEX.y += (wave_a * 0.6 + wave_b * 0.4) * wave_strength;
}

void fragment() {
	vec2 flow_uv = UV * vec2(3.0, 13.0);
	float ripple_a = sin(flow_uv.y * 2.4 + TIME * 1.7 + flow_uv.x * 1.8);
	float ripple_b = cos(flow_uv.y * 3.6 - TIME * 1.1 - flow_uv.x * 2.3);
	float ripples = (ripple_a + ripple_b) * 0.5;
	float depth_mix = clamp(0.28 + abs(UV.x - 0.5) * 0.9 + ripples * 0.08, 0.0, 1.0);
	vec3 water_color = mix(shallow_color.rgb, deep_color.rgb, depth_mix);
	float foam = smoothstep(0.91, 0.995, abs(UV.x - 0.5)) * (0.55 + 0.45 * sin(UV.y * 95.0 - TIME * 2.0));
	ALBEDO = mix(water_color, foam_color.rgb, foam * 0.48);
	ROUGHNESS = 0.18 + abs(ripples) * 0.12;
	METALLIC = 0.12;
	ALPHA = mix(shallow_color.a, deep_color.a, depth_mix);
}
