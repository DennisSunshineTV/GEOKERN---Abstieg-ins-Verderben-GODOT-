shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Glühende Tiefe: Lava, Schmelze oder Energie. Die Farbe steht je Vertex.

uniform sampler2D noise_map : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float strength = 1.05;

varying vec3 world_position;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92,
				lessThan(COLOR.rgb, vec3(0.04045)));
	}
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_position.xz * 0.011;
	float bend = texture(noise_map, p * 0.7 + TIME * 0.0035).r;
	float broad = texture(noise_map, p + bend * 0.35 - TIME * 0.004).r;
	float veins = texture(noise_map, p * 3.0 + bend * 0.5).a;
	float heat = smoothstep(0.32, 0.78, broad * 0.62 + veins * 0.38);
	vec3 hot = mix(COLOR.rgb, vec3(1.0), 0.22);
	ALBEDO = mix(COLOR.rgb * 0.16, mix(COLOR.rgb, hot, heat * heat), heat) * strength;
}
