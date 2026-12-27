shader_type spatial;
// Beton, Stahl, Boden, Erde und Blech. Das Lampenlicht ist je Vertex vorberechnet, dadurch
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
uniform float mirror : hint_range(0.0, 1.0) = 0.13; // bei Pfützen

// Rauheit stehender Pfützen. Kleine Werte zeigen das Spiegelbild scharf.
uniform float water_roughness : hint_range(0.02, 1.0) = 0.34;
// Was sich in Fugen und Senken ablagert: Erde, Moos, Staub. Alpha = Menge.
instance uniform vec4 ground_cover : source_color = vec4(0.0);

varying vec3 world_position;
varying float upward;
varying float dome;

void vertex() {
	POSITION = pull_forward(MODELVIEW_MATRIX * vec4(VERTEX, 1.0), PROJECTION_MATRIX, (1.0 - COLOR.a) * 10.0);
	COLOR.rgb = vertex_color(COLOR.rgb * 2.0, OUTPUT_IS_SRGB);
	baked = CUSTOM0;
	baked_direction = vec4((VIEW_MATRIX * vec4(CUSTOM1.xyz, 0.0)).xyz, CUSTOM1.w);
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float up = (MODEL_NORMAL_MATRIX * NORMAL).y;
	upward = smoothstep(0.85, 0.98, up);
	// Von oben kommt mehr Umgebungslicht als von unten.
	dome = mix(0.62, 1.08, smoothstep(-1.0, 1.0, up));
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
	// Aus der Ferne verschwimmen die Flecken einer Kachel, sonst sieht man ihre Wiederholung.
	float distant = smoothstep(12.0, 42.0, -VERTEX.z);
	if (distant > 0.0) {
		surface = mix(surface, textureLod(albedo_map, uv, 10.0), distant * 0.86);
		orm.r = mix(orm.r, 0.92, distant);
	}
	vec2 bump = (texture(normal_map, uv).xy * 2.0 - 1.0) * normal_strength;
	// Großflächige Helligkeit bricht die Wiederholung der Kacheln.
	vec4 broad = texture(noise_map, world_position.xz * 0.021 + world_position.y * 0.013);
	vec3 albedo = surface.rgb * COLOR.rgb * brightness * (0.80 + broad.r * 0.40);
	float roughness = orm.g;
	// Wände: lange Wasserläufer über mehrere Tafeln hinweg. Winkel ohne Himmel sind schmutzig.
	float across = world_position.x + world_position.z;
	float streak = texture(noise_map, vec2(across * 0.039, world_position.y * 0.0090)).g * 0.50
			+ texture(noise_map, vec2(across * 0.083, world_position.y * 0.0071 + 0.3)).a * 0.50;
	float soot = smoothstep(0.52, 0.74, streak) * (1.0 - upward);
	albedo *= 1.0 - soot * 0.36;
	albedo *= mix(vec3(0.74, 0.71, 0.67), vec3(1.0), smoothstep(0.05, 0.55, baked.a));
	// Erde und Moos wandern von den Senken her über den Boden
	float cover = 0.0;
	if (ground_cover.a > 0.0) {
		vec4 patches = texture(noise_map, world_position.xz * 0.037 + 0.21);
		float crumbs = texture(noise_map, world_position.xz * 0.83).a;
		cover = smoothstep(0.0, 0.16, patches.r * 0.62 + patches.a * 0.30 + (crumbs - 0.5) * 0.20
				+ (0.5 - surface.a) * 0.26 - 0.86 + ground_cover.a * 0.52) * upward;
		albedo = mix(albedo, ground_cover.rgb * (0.45 + crumbs * 1.1), cover * 0.90);
		roughness = mix(roughness, 0.95, cover);
	}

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
		albedo = mix(albedo, albedo * 0.45, water * step(water_roughness, 0.3));
		roughness = mix(roughness, water_roughness, water);
		specular = mix(0.5, mix(0.13, mirror, water), upward) * (1.0 - cover * (1.0 - water) * 0.6);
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
	METALLIC = orm.b * (1.0 - cover);
	ROUGHNESS = roughness;
	SPECULAR = specular;
	// Ein Rest Streulicht erreicht jede Ecke, völlig schwarze Decken wirken wie Löcher.
	AO = orm.r * dome * mix(0.13, 1.0, baked.a);
	AO_LIGHT_AFFECT = 0.0;

	EMISSION = shade_baked(baked, baked_direction.xyz, normal, detailed, VIEW, albedo,
			roughness, orm.b * (1.0 - cover), specular * 2.0) * orm.r;
}
