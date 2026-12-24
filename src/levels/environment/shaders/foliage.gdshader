shader_type spatial;
render_mode cull_disabled;
// Gras und Ranken. Alpha der Vertexfarbe = wie stark der Wind das Blatt bewegt.

#include "baked_light.gdshaderinc"

void vertex() {
	COLOR.rgb = vertex_color(COLOR.rgb, OUTPUT_IS_SRGB);
	baked = CUSTOM0;
	baked_direction = vec4((VIEW_MATRIX * vec4(CUSTOM1.xyz, 0.0)).xyz, CUSTOM1.w);
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float gust = sin(TIME * 1.9 + world.x * 0.5 + world.z * 0.3) + 0.5 * sin(TIME * 4.7 + world.x * 1.7);
	VERTEX.xz += vec2(0.05, 0.03) * gust * COLOR.a;
}

void fragment() {
	vec3 normal = FRONT_FACING ? NORMAL : -NORMAL;
	NORMAL = normal;
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.6;
	AO = baked.a;
	EMISSION = shade_baked(baked, baked_direction.xyz, normal, normal, VIEW, ALBEDO, 0.6, 0.0, 1.0);
}
