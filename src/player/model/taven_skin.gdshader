shader_type spatial;
// Haut und Augen von Taven. Farbe, Falten und Bart kommen aus den Texturen, die
// tools/bake_face.gd malt. COLOR dunkelt ab, UV2.y trennt Haut (2) und Augapfel (4).

#include "res://src/models/figure_light.gdshaderinc"

// Farbe mit Rauheit im Alphakanal.
uniform sampler2D face_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
// Neigung der Haut, Blau = Behaarung, Alpha = Offenheit (gegen 0 tief in einer Falte).
uniform sampler2D face_relief : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D eye_map : source_color, filter_linear_mipmap, repeat_disable;
uniform float relief_strength : hint_range(0.0, 2.0) = 0.75;
uniform vec3 rim_color : source_color = vec3(0.35, 0.75, 0.8);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.22;
// Unter 1 löst sich die Figur in ein Punktraster auf, wenn die Kamera sehr nah ist.
uniform float visibility : hint_range(0.0, 1.0) = 1.0;

// Wie weit das Licht unter die Haut dringt: 1 = glatte Haut, 0 = Auge oder Bart.
varying float soft;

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
	// Tangenten aus der Lage der Textur, das Mesh hat keine.
	vec3 step_x = dFdx(VERTEX);
	vec3 step_y = dFdy(VERTEX);
	vec2 map_x = dFdx(UV);
	vec2 map_y = dFdy(UV);
	float turn = sign(map_x.x * map_y.y - map_y.x * map_x.y);
	vec3 along = normalize((step_x * map_y.y - step_y * map_x.y) * turn + 1e-9);
	vec3 up = normalize((step_x * map_y.x - step_y * map_x.x) * turn + 1e-9);
	METALLIC = 0.0;
	vec3 glint = vec3(0.0);
	float rim = rim_strength;
	float open = 1.0;
	if (UV2.y > 3.0) {
		vec2 p = UV * 2.0 - 1.0;
		float inside = smoothstep(0.52, 0.38, length(p));
		// Die Iris liegt hinter der gewölbten Hornhaut.
		vec2 shift = vec2(dot(VIEW, along), -dot(VIEW, up)) * 0.075 * inside;
		ALBEDO = texture(eye_map, UV - shift).rgb * COLOR.rgb;
		ROUGHNESS = 0.12;
		SPECULAR = 0.5;
		soft = 0.25;
		rim = 0.0;
		// Heller Himmel spiegelt sich im Auge, damit der Blick auch im Schatten lebt.
		vec3 cornea = normalize(NORMAL + (along * p.x - up * p.y) * 0.55 * inside);
		vec3 back = reflect(-VIEW, cornea);
		float window = smoothstep(0.955, 0.985, dot(back, normalize(vec3(-0.42, 0.60, 0.68))));
		glint = vec3(0.80, 0.90, 1.0) * (window * 0.55 + 0.05 * smoothstep(0.0, 1.0, back.y)) * COLOR.r;
	} else {
		vec4 skin = texture(face_albedo, UV);
		vec4 detail = texture(face_relief, UV);
		vec2 slope = detail.xy * 2.0 - 1.0;
		ALBEDO = skin.rgb * COLOR.rgb;
		ROUGHNESS = skin.a;
		// Barthaare werfen Schatten aufeinander: Streiflicht darf den Bart nicht überstrahlen.
		float graze = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
		ALBEDO *= 1.0 - detail.z * 0.35 * graze;
		SPECULAR = mix(0.40, 0.12, detail.z);
		soft = 1.0 - detail.z * 0.8;
		open = smoothstep(0.15, 0.95, detail.a);
		rim *= mix(1.0, 0.45, detail.z);
		NORMAL = normalize(NORMAL - (along * slope.x + up * slope.y) * relief_strength);
	}
	float upward = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	EMISSION = glint + rim_color * edge_light(NORMAL, VIEW, upward, rim) + room_fill(ALBEDO, upward, 0.0) * 1.2 * open;
	AO = open;
	AO_LIGHT_AFFECT = 0.15;
}

void light() {
	float facing = dot(NORMAL, LIGHT);
	vec3 power = tame_light(LIGHT_COLOR) * ATTENUATION;
	// Helle Haut brennt früher aus als dunkler Stoff.
	power /= 1.0 + 0.10 * max(power.r, max(power.g, power.b));
	// Unter der Haut streut das Licht, Rot am weitesten: Schattengrenzen werden warm und weich.
	vec3 wrap = vec3(0.17, 0.135, 0.115) * soft;
	vec3 lit = clamp((facing + wrap) / ((1.0 + wrap) * (1.0 + wrap)), 0.0, 1.0);
	DIFFUSE_LIGHT += lit * power / PI;
	if (facing > 0.0) {
		vec3 middle = normalize(LIGHT + VIEW);
		float nh = clamp(dot(NORMAL, middle), 0.0, 1.0);
		float nv = clamp(dot(NORMAL, VIEW), 0.05, 1.0);
		float fresnel = mix(0.028, 1.0, pow(1.0 - clamp(dot(LIGHT, middle), 0.0, 1.0), 5.0));
		// Zwei Glanzlichter: breit von der Haut, schmal vom Fettfilm darauf
		float gloss = 0.0;
		for (int k = 0; k < 2; k++) {
			float a = ROUGHNESS * ROUGHNESS * (k == 0 ? 1.0 : 0.42);
			float a2 = a * a;
			float d = nh * nh * (a2 - 1.0) + 1.0;
			float hidden = 0.5 / mix(2.0 * facing * nv, facing + nv, a);
			gloss += (k == 0 ? 0.75 : 0.25) * a2 / (PI * d * d) * hidden;
		}
		SPECULAR_LIGHT += gloss * fresnel * 0.65 * facing * SPECULAR_AMOUNT * power;
	}
}
