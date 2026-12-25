shader_type spatial;
render_mode cull_disabled;
// Aufschriften, Schilder und Banner aus der Schildertafel. Alpha der Vertexfarbe: 0 = fest
// auf der Wand und verwittert, darüber = Stoff, der im Wind schwingt.

#include "baked_light.gdshaderinc"

uniform sampler2D sign_map : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D noise_map : hint_default_white, filter_linear_mipmap, repeat_enable;

varying vec3 world_position;
varying float cloth;

void vertex() {
	cloth = COLOR.a;
	COLOR.rgb = vertex_color(COLOR.rgb, OUTPUT_IS_SRGB);
	baked = CUSTOM0;
	baked_direction = vec4((VIEW_MATRIX * vec4(CUSTOM1.xyz, 0.0)).xyz, CUSTOM1.w);
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float swing = sin(TIME * 1.1 + world_position.y * 0.9 + world_position.x) + 0.4 * sin(TIME * 3.1 + world_position.y * 2.3);
	vec3 moved = VERTEX + NORMAL * swing * 0.09 * cloth;
	POSITION = pull_forward(MODELVIEW_MATRIX * vec4(moved, 1.0), PROJECTION_MATRIX, cloth > 0.0 ? 0.0 : 8.0);
}

void fragment() {
	vec4 paint = texture(sign_map, UV);
	vec2 spot = vec2(world_position.x + world_position.z, world_position.y) * 0.23;
	vec4 fine = texture(noise_map, spot * 3.1);
	float worn = texture(noise_map, spot).a * 0.55 + fine.a * 0.45;
	float soft = fwidth(worn) + 0.02;
	float keep = 1.0 - smoothstep(0.67 - soft, 0.67 + soft, worn);
	if (cloth > 0.0) {
		// Zerrissener Saum statt abgeblätterter Farbe
		float tear = (1.0 - fract(UV.y * 4.0 - 0.0001)) * 7.0 - 1.0 + fine.g * 1.6 - texture(noise_map, vec2(UV.x * 3.0, 0.3)).r * 1.8;
		keep = smoothstep(0.0, 0.12, tear);
	}
	ALPHA = paint.a * keep;
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	vec3 normal = normalize(NORMAL);
	float streak = texture(noise_map, vec2((world_position.x + world_position.z) * 0.6, world_position.y * 0.04)).g;
	vec3 albedo = paint.rgb * COLOR.rgb * (0.45 + 0.75 * smoothstep(0.25, 0.75, streak * 0.6 + worn * 0.5));
	ALBEDO = albedo;
	ROUGHNESS = 0.82;
	SPECULAR = 0.3;
	BACKLIGHT = albedo * cloth * 0.9;
	AO = baked.a;
	EMISSION = shade_baked(baked, baked_direction.xyz, normal, normal, VIEW, albedo, 0.82, 0.0, 0.4);
}
