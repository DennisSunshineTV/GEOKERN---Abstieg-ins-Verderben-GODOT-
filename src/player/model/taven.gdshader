shader_type spatial;
render_mode cull_disabled;
// Ein Material für alles außer dem Kopf. Die Werte je Bauteil stehen in den Vertexdaten
// (siehe MeshSculptor).

#include "res://src/models/figure_light.gdshaderinc"
#include "res://src/models/wear.gdshaderinc"

uniform float emission_strength = 1.15;
uniform vec3 rim_color : source_color = vec3(0.35, 0.75, 0.8);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.30;
// Unter 1 löst sich die Figur in ein Punktraster auf, wenn die Kamera sehr nah ist.
uniform float visibility : hint_range(0.0, 1.0) = 1.0;

// Gewebe: Rot = Helligkeit, Grün = Abrieb, Blau = Tiefe zwischen den Fäden.
uniform sampler2D fabric_map : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D fabric_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float fabric_scale = 3.4;
uniform sampler2D wear_map : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform float wear : hint_range(0.0, 1.0) = 0.0;

// Lage in der Ruhehaltung. Daran haftet das Gewebe, während sich die Figur bewegt.
varying vec3 rest;

void vertex() {
	rest = CUSTOM0.xyz;
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92,
				lessThan(COLOR.rgb, vec3(0.04045)));
	}
}

void fragment() {
	if (visibility < 0.99 && !IN_SHADOW_PASS) {
		float dither = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));
		if (dither >= visibility) {
			discard;
		}
	}
	vec3 color = COLOR.rgb;
	float rough = UV.y;
	float metal = UV.x;
	// 0 = glatt, 1 = Stoff (siehe MeshSculptor.Finish)
	int kind = int(UV2.y + 0.5);
	SPECULAR = 0.5;
	vec3 face = abs(cross(dFdx(rest), dFdy(rest)));
	vec2 spot = face.y > max(face.x, face.z) ? rest.xz : (face.x > face.z ? rest.zy : rest.xy);
	if (kind == 1) {
		vec2 p = spot * fabric_scale;
		vec3 weave = texture(fabric_map, p).rgb;
		vec2 bump = texture(fabric_normal, p).xy * 2.0 - 1.0;
		color *= mix(0.62, 1.38, weave.r) * (1.0 + weave.g * 0.06);
		rough = clamp(rough - weave.g * 0.12, 0.3, 1.0);
		NORMAL = normalize(NORMAL + vec3(bump.x, -bump.y, 0.0) * 0.55);
	}
	if (wear > 0.0 && UV2.x < 0.05 && (kind == 1 || kind == 0 && metal > 0.05)) {
		add_wear(color, rough, metal, wear_map, spot, smoothstep(0.75, 0.0, rest.y), get_bend(NORMAL, VERTEX), wear);
	}
	ALBEDO = color * (1.0 - UV2.x * 0.85);
	METALLIC = metal;
	ROUGHNESS = rough;
	// Feiner Lichtsaum löst die dunkle Figur auch vor dunklem Hintergrund ab.
	float upward = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	EMISSION = COLOR.rgb * UV2.x * emission_strength + rim_color * edge_light(NORMAL, VIEW, upward, rim_strength)
			+ room_fill(ALBEDO, upward, METALLIC);
}
