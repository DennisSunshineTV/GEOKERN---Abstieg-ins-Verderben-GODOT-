shader_type spatial;
// Beton, Stahl, Boden und Fels. Das Lampenlicht ist je Vertex vorberechnet, dadurch
// sind beliebig viele Lampen möglich.

#include "baked_light.gdshaderinc"

uniform sampler2D albedo_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_map : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_map : hint_default_white, filter_linear_mipmap, repeat_enable;
// Kantenlänge einer Texturkachel in Metern. Die UVs zählen in Metern.
uniform float tile_size = 4.0;
uniform float normal_strength = 1.0;
// Wie stark sich Wasser in Senken sammelt (nur auf waagerechten Flächen).
uniform float puddles : hint_range(0.0, 1.0) = 0.0;
// Wie glatt die Oberfläche durch Nässe wird. Rauer Fels bleibt matter.
uniform float shine : hint_range(0.0, 1.0) = 1.0;
// Hellt dunkle Texturen auf, ohne die Spiegelung zu verstärken.
uniform float brightness : hint_range(0.5, 4.0) = 1.0;
// Wie deutlich sich die Umgebung in Böden spiegelt. Wirkt bei flachem Blick quadratisch:
// Der halbe Wert ergibt ein Viertel der Spiegelung.
uniform float mirror : hint_range(0.0, 1.0) = 0.13;

// Glut in den tiefen Rissen, für Fels im Erdmantel. 0 = kalter Stein.
uniform float ember : hint_range(0.0, 4.0) = 0.0;
uniform vec3 ember_color : source_color = vec3(1.0, 0.33, 0.05);

varying vec3 world_position;
varying float upward;

void vertex() {
	POSITION = pull_forward(MODELVIEW_MATRIX * vec4(VERTEX, 1.0), PROJECTION_MATRIX, (1.0 - COLOR.a) * 10.0);
	COLOR.rgb = vertex_color(COLOR.rgb * 2.0, OUTPUT_IS_SRGB);
	baked = CUSTOM0;
	baked_direction = vec4((VIEW_MATRIX * vec4(CUSTOM1.xyz, 0.0)).xyz, CUSTOM1.w);
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	upward = smoothstep(0.85, 0.98, (MODEL_NORMAL_MATRIX * NORMAL).y);
}

// Ein Ring, der sich um einen zufälligen Tropfenpunkt ausbreitet.
vec2 ripple(vec2 p, float time) {
	vec2 cell = floor(p);
	vec3 h = fract(vec3(cell.xyx) * vec3(0.1031, 0.1030, 0.0973));
	h += dot(h, h.yzx + 33.33);
	h = fract((h.xxy + h.yzz) * h.zyx);
	float age = fract(time + h.z);
	vec2 d = fract(p) - 0.3 - 0.4 * h.xy;
	float r = length(d);
	float wave = sin((r - age * 0.42) * 62.0) * smoothstep(0.09, 0.0, abs(r - age * 0.42));
	return d / max(r, 0.001) * wave * (1.0 - age);
}

void fragment() {
	vec2 uv = UV / tile_size;
	vec4 surface = texture(albedo_map, uv);
	vec3 orm = texture(orm_map, uv).rgb;
	vec2 bump = (texture(normal_map, uv).xy * 2.0 - 1.0) * normal_strength;
	// Großflächige Helligkeit bricht die Wiederholung der Kacheln.
	float variation = texture(noise_map, world_position.xz * 0.021 + world_position.y * 0.013).r;
	vec3 albedo = surface.rgb * COLOR.rgb * brightness * (0.62 + variation * 0.76);
	float roughness = orm.g;

	float wetness = baked_direction.w;
	float specular = 0.5;
	if (wetness > 0.01) {
		float level = texture(noise_map, world_position.xz * 0.043).r;
		float water = puddles * upward * wetness
				* smoothstep(0.02, 0.10, level * 0.62 + 0.24 - surface.a * 0.42 - (1.0 - wetness) * 0.2);
		// Nasser Boden wird dunkel und glänzt, senkrechte Flächen nur wenig.
		float film = wetness * mix(0.35, 1.0, upward);
		albedo *= 1.0 - film * 0.18 - water * 0.16;
		roughness = mix(roughness, roughness * 0.7, film * shine);
		roughness = mix(roughness, 0.34, water);
		specular = mix(0.5, mirror, upward);
		bump *= 1.0 - water * 0.96;
		float near = 1.0 - smoothstep(9.0, 16.0, -VERTEX.z);
		if (water * near > 0.05 && wetness > 0.85) {
			bump += (ripple(world_position.xz * 1.5, TIME * 1.1)
					+ ripple(world_position.xz * 1.9 + 7.3, TIME * 1.4 + 0.4)) * 0.10 * water * near;
		}
	}

	vec3 normal = normalize(NORMAL);
	vec3 detailed = normalize(TANGENT * bump.x + BINORMAL * bump.y
			+ normal * sqrt(max(1.0 - dot(bump, bump), 0.05)));
	NORMAL = detailed;
	ALBEDO = albedo;
	METALLIC = orm.b;
	ROUGHNESS = roughness;
	SPECULAR = specular;
	AO = orm.r * baked.a;
	AO_LIGHT_AFFECT = 0.0;

	EMISSION = shade_baked(baked, baked_direction.xyz, normal, detailed, VIEW, albedo,
			roughness, orm.b, specular * 2.0) * orm.r;
	if (ember > 0.0) {
		vec2 drift = world_position.xz * 0.013 + world_position.y * vec2(0.017, 0.029);
		float area = smoothstep(0.50, 0.68, texture(noise_map, drift).r);
		float crack = 1.0 - smoothstep(0.40, 0.56, surface.a);
		float pulse = 0.8 + 0.2 * sin(TIME * 0.7 + drift.x * 9.0);
		vec3 hot = mix(ember_color, vec3(1.0, 0.72, 0.28), crack * area);
		EMISSION += hot * (crack * area * 1.4 + area * area * 0.045) * ember * pulse;
	}
}
