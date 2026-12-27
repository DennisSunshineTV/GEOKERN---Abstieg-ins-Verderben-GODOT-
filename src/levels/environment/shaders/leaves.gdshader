shader_type spatial;
render_mode cull_disabled;
// Pflanzen aus der gezeichneten Blättertafel. Alpha der Vertexfarbe = wie stark der Wind
// die Stelle bewegt.

#include "baked_light.gdshaderinc"

uniform sampler2D leaf_map : source_color, filter_linear_mipmap, repeat_disable;

void vertex() {
	COLOR.rgb = vertex_color(COLOR.rgb, OUTPUT_IS_SRGB);
	baked = CUSTOM0;
	baked_direction = vec4((VIEW_MATRIX * vec4(CUSTOM1.xyz, 0.0)).xyz, CUSTOM1.w);
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float gust = sin(TIME * 1.3 + world.x * 0.35 + world.z * 0.22) + 0.45 * sin(TIME * 3.9 + world.x * 1.7 + world.y);
	VERTEX.xz += vec2(0.085, 0.05) * gust * COLOR.a;
}

void fragment() {
	vec4 leaf = texture(leaf_map, UV);
	ALPHA = leaf.a;
	ALPHA_SCISSOR_THRESHOLD = 0.42;
	// Die Normale zeigt nach außen, egal von welcher Seite man schaut. So bleiben beide
	// Seiten einer Karte gleich hell.
	vec3 normal = normalize(NORMAL) * (FRONT_FACING ? 1.0 : -1.0);
	NORMAL = normal;
	vec3 albedo = leaf.rgb * COLOR.rgb;
	ALBEDO = albedo;
	ROUGHNESS = 0.72;
	// Mehr Glanz bleicht das Laub im Gegenlicht aus.
	SPECULAR = 0.06;
	// Tief stehende Sonne scheint durch die Blätter.
	BACKLIGHT = albedo * vec3(1.15, 1.10, 0.45);
	AO = mix(0.18, 1.0, baked.a);
	EMISSION = baked.rgb * albedo * 0.9;
}
