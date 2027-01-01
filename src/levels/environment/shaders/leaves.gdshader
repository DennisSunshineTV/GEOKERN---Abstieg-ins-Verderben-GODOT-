shader_type spatial;
render_mode cull_disabled;
// Pflanzen aus der gezeichneten Blättertafel. Alpha der Vertexfarbe = wie stark der Wind
// die Stelle bewegt.

#include "baked_light.gdshaderinc"

// Ort der Spielfigur, w = wie schnell sie läuft (0 bis 1). Setzt Undergrowth.
global uniform vec4 walker;
uniform sampler2D leaf_map : source_color, filter_linear_mipmap, repeat_disable;

void vertex() {
	COLOR.rgb = vertex_color(COLOR.rgb, OUTPUT_IS_SRGB);
	baked = CUSTOM0;
	baked_direction = vec4((VIEW_MATRIX * vec4(CUSTOM1.xyz, 0.0)).xyz, CUSTOM1.w);
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float gust = sin(TIME * 1.3 + world.x * 0.35 + world.z * 0.22) + 0.45 * sin(TIME * 3.9 + world.x * 1.7 + world.y);
	VERTEX.xz += vec2(0.085, 0.05) * gust * COLOR.a;
	// Pflanzen weichen der Figur aus und zittern, solange sie läuft. Efeu an Wänden
	// (wenig Wind) und Baumkronen bleiben ruhig.
	vec3 away = world - walker.xyz;
	float near = 1.0 - smoothstep(0.3, 1.6, length(away.xz));
	near *= smoothstep(0.15, 0.3, COLOR.a) * step(-0.6, away.y) * (1.0 - smoothstep(1.9, 2.6, away.y));
	VERTEX.xz += away.xz / max(length(away.xz), 0.05) * near * 0.45;
	VERTEX.y -= near * 0.2;
	VERTEX.xz += vec2(sin(TIME * 21.0 + world.x * 9.0), cos(TIME * 17.0 + world.z * 8.0)) * near * walker.w * 0.06;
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
