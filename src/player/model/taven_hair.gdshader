shader_type spatial;
render_mode cull_disabled, alpha_to_coverage;
// Haare von Taven: schmale Bänder mit Strähnen aus hair_strands.png. COLOR trägt den Ton
// der Strähne. Der Glanz läuft wie bei echtem Haar quer zu den Strähnen.

#include "res://src/models/figure_light.gdshaderinc"

// Rot = Helligkeit, Alpha = Deckung.
uniform sampler2D hair_strands : filter_linear_mipmap, repeat_enable;
uniform vec3 rim_color : source_color = vec3(0.35, 0.75, 0.8);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.14;
// Unter 1 löst sich die Figur in ein Punktraster auf, wenn die Kamera sehr nah ist.
uniform float visibility : hint_range(0.0, 1.0) = 1.0;

varying vec3 strand_way;
varying float shine;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045)));
	}
}

void fragment() {
	if (visibility < 0.99 && !IN_SHADOW_PASS) {
		float dither = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));
		if (dither >= visibility) {
			discard;
		}
	}
	vec4 strand = texture(hair_strands, UV);
	ALPHA = strand.a;
	ALPHA_SCISSOR_THRESHOLD = 0.42;
	ALPHA_ANTIALIASING_EDGE = 0.20;
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(hair_strands, 0));
	// Die Bänder sind von beiden Seiten zu sehen, sollen aber immer wie von außen leuchten.
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	vec2 map_x = dFdx(UV);
	vec2 map_y = dFdy(UV);
	strand_way = normalize((dFdy(VERTEX) * map_x.x - dFdx(VERTEX) * map_y.x) * sign(map_x.x * map_y.y - map_y.x * map_x.y) + 1e-9);
	shine = strand.r;
	// Jede Strähne fängt das Licht ein wenig anders.
	NORMAL = normalize(NORMAL + cross(strand_way, NORMAL) * (strand.r - 0.45) * 0.9);
	ALBEDO = COLOR.rgb * (0.30 + 1.45 * strand.r);
	ROUGHNESS = 0.6;
	SPECULAR = 0.2;
	float upward = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	EMISSION = rim_color * edge_light(NORMAL, VIEW, upward, rim_strength * strand.r) + room_fill(ALBEDO, upward, 0.0);
}

void light() {
	float facing = dot(NORMAL, LIGHT);
	vec3 power = tame_light(LIGHT_COLOR) * ATTENUATION;
	DIFFUSE_LIGHT += clamp((facing + 0.45) / 2.1, 0.0, 1.0) * power / PI;
	vec3 middle = normalize(LIGHT + VIEW);
	// Zwei Glanzbänder: vorn hell vom Licht, dahinter breiter in der Farbe des Haars
	float first = dot(normalize(strand_way - NORMAL * (0.10 + 0.12 * shine)), middle);
	float second = dot(normalize(strand_way + NORMAL * (0.14 + 0.12 * shine)), middle);
	float sharp = pow(sqrt(max(1.0 - first * first, 0.0)), 90.0) * 0.030;
	float broad = pow(sqrt(max(1.0 - second * second, 0.0)), 22.0) * 0.26;
	float reach = smoothstep(-0.15, 0.45, facing);
	SPECULAR_LIGHT += (vec3(sharp) + ALBEDO * broad) * (0.12 + 1.3 * shine * shine) * reach * power;
}
