shader_type spatial;
render_mode cull_back;

uniform vec4 foliage_color : source_color = vec4(0.1, 0.25, 0.1, 1.0);\nuniform float wind_strength : hint_range(0.0, 0.3) = 0.08;
uniform float wind_speed : hint_range(0.1, 4.0) = 1.35;

void vertex() {
	float height_weight = clamp(UV.y, 0.0, 1.0);
	float phase = TIME * wind_speed + VERTEX.x * 0.7 + VERTEX.z * 0.45;
	float sway = sin(phase) * wind_strength * height_weight;
	VERTEX.x += sway;
	VERTEX.z += cos(phase * 0.82) * wind_strength * 0.45 * height_weight;
}
void fragment() {
	ALBEDO = foliage_color.rgb;\n\tALPHA = foliage_color.a;
	ROUGHNESS = 1.0;
}
