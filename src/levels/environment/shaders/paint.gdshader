shader_type spatial;
// Abgenutzte Farbe auf Boden und Wänden. Alpha der Vertexfarbe unter 0,5 zeichnet
// gelb-schwarze Warnstreifen statt einer Fläche.

#include "baked_light.gdshaderinc"

uniform sampler2D noise_map : hint_default_white, filter_linear_mipmap, repeat_enable;

varying vec3 world_position;

void vertex() {
	COLOR.rgb = vertex_color(COLOR.rgb, OUTPUT_IS_SRGB);
	baked = CUSTOM0;
	baked_direction = vec4((VIEW_MATRIX * vec4(CUSTOM1.xyz, 0.0)).xyz, CUSTOM1.w);
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Farbe liegt immer über dem Boden, auch wenn der selbst Vorrang hat.
	POSITION = pull_forward(MODELVIEW_MATRIX * vec4(VERTEX, 1.0), PROJECTION_MATRIX, 7.0);
}

void fragment() {
	vec2 spot = world_position.xz * 0.31 + world_position.y * vec2(0.37, 0.23);
	float worn = texture(noise_map, spot).a * 0.6 + texture(noise_map, spot * 3.7).a * 0.4;
	if (worn > 0.62) {
		discard;
	}
	vec3 color = COLOR.rgb;
	if (COLOR.a < 0.5) {
		color = mix(vec3(0.02), color, step(0.5, fract((UV.x + UV.y) * 1.25)));
	}
	float wetness = baked_direction.w;
	ALBEDO = color * (0.55 + worn * 0.7) * (1.0 - wetness * 0.3);
	ROUGHNESS = mix(0.75, 0.32, wetness);
	AO = baked.a;
	EMISSION = shade_baked(baked, baked_direction.xyz, NORMAL, NORMAL, VIEW, ALBEDO, ROUGHNESS, 0.0, 0.5);
}
