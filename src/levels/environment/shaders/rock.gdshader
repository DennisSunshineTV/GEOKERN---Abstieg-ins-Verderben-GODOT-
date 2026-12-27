shader_type spatial;
// Fels und Lavagestein. Die Textur wird von den Seiten und von oben aufprojiziert, dadurch
// gibt es weder Nähte noch verzerrte Stellen. Gezeichnet wird meist nur eine Richtung.

#include "baked_light.gdshaderinc"

uniform sampler2D albedo_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_map : hint_default_white, filter_linear_mipmap, repeat_enable;
// Kantenlänge einer Texturkachel in Metern.
uniform float tile_size = 6.0;
uniform float normal_strength = 1.3;
uniform float brightness : hint_range(0.5, 4.0) = 1.9;
// Ab hier wechselt der Fels auf eine größere Kachel. So bleiben ferne Wände strukturiert,
// ohne dass sich das Muster sichtbar wiederholt.
uniform float far_start = 13.0;
uniform float far_end = 30.0;
uniform float far_scale = 0.217;
// Glut in den tiefen Rissen, für Fels im Erdmantel. 0 = kalter Stein.
uniform float ember : hint_range(0.0, 4.0) = 0.0;
uniform vec3 ember_color : source_color = vec3(1.0, 0.33, 0.05);
// Was sich auf waagerechten Flächen ablagert: Moos, Staub, Asche. Alpha = Menge.
instance uniform vec4 ground_cover : source_color = vec4(0.0);

varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	POSITION = pull_forward(MODELVIEW_MATRIX * vec4(VERTEX, 1.0), PROJECTION_MATRIX, (1.0 - COLOR.a) * 10.0);
	COLOR.rgb = vertex_color(COLOR.rgb * 2.0, OUTPUT_IS_SRGB);
	baked = CUSTOM0;
	baked_direction = vec4((VIEW_MATRIX * vec4(CUSTOM1.xyz, 0.0)).xyz, CUSTOM1.w);
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = MODEL_NORMAL_MATRIX * NORMAL;
}

void add_side(vec2 uv, vec2 dx, vec2 dy, float weight, float distant, inout vec4 surface, out vec2 bump) {
	vec4 color = vec4(0.0);
	bump = vec2(0.0);
	if (distant < 1.0) {
		color = textureGrad(albedo_map, uv, dx, dy) * (1.0 - distant);
		bump = (textureGrad(normal_map, uv, dx, dy).xy * 2.0 - 1.0) * (1.0 - distant);
	}
	if (distant > 0.0) {
		vec2 wide = uv * far_scale + 0.43;
		color += textureGrad(albedo_map, wide, dx * far_scale, dy * far_scale) * distant;
		bump += (textureGrad(normal_map, wide, dx * far_scale, dy * far_scale).xy * 2.0 - 1.0) * distant * 0.75;
	}
	surface += color * weight;
	bump *= weight;
}

void fragment() {
	vec3 n = normalize(world_normal);
	vec3 weight = pow(abs(n), vec3(7.0));
	weight = max(weight / (weight.x + weight.y + weight.z) - 0.06, 0.0);
	weight /= weight.x + weight.y + weight.z;
	vec3 p = world_position / tile_size;
	vec3 dx = dFdx(p);
	vec3 dy = dFdy(p);
	// Gesteinsschichten und große Flecken, damit sich die Kachel nicht wiederholt
	vec4 broad = texture(noise_map, vec2(world_position.x + world_position.z, world_position.y * 1.7) * 0.017);
	float distant = smoothstep(far_start, far_end, length(VERTEX) + (broad.a - 0.5) * 14.0);
	vec4 surface = vec4(0.0);
	vec3 offset = vec3(0.0);
	vec2 bump;
	if (weight.x > 0.0) {
		add_side(vec2(p.z, -p.y), vec2(dx.z, -dx.y), vec2(dy.z, -dy.y), weight.x, distant, surface, bump);
		offset += vec3(0.0, bump.y, bump.x);
	}
	if (weight.y > 0.0) {
		add_side(p.xz, dx.xz, dy.xz, weight.y, distant, surface, bump);
		offset += vec3(bump.x, 0.0, -bump.y);
	}
	if (weight.z > 0.0) {
		add_side(vec2(p.x, -p.y) + 0.37, vec2(dx.x, -dx.y), vec2(dy.x, -dy.y), weight.z, distant, surface, bump);
		offset += vec3(bump.x, bump.y, 0.0);
	}
	float height = surface.a;

	float layer = texture(noise_map, vec2(0.37, world_position.y * 0.047 + broad.g * 0.16)).r;
	vec3 albedo = surface.rgb * COLOR.rgb * brightness;
	albedo *= 0.50 + layer * 0.62 + broad.r * 0.36;
	albedo *= mix(vec3(1.05, 1.0, 0.94), vec3(0.98, 1.0, 1.02), smoothstep(0.35, 0.65, broad.b));

	float wetness = baked_direction.w;
	float roughness = mix(0.96, 0.70, height);
	// Nass wird Stein dunkel, Rinnsale glänzen
	float trickle = smoothstep(0.52, 0.68, texture(noise_map, vec2((world_position.x - world_position.z) * 0.11, world_position.y * 0.012)).g);
	float film = wetness * mix(0.35, 1.0, trickle);
	albedo *= 1.0 - film * 0.34;
	roughness = mix(roughness, 0.42, film * 0.7);

	float cover = ground_cover.a * smoothstep(0.42, 0.72, n.y + (broad.a - 0.5) * 0.5 + (0.5 - height) * 0.35)
			* smoothstep(0.18, 0.5, baked.a);
	if (cover > 0.01) {
		// Kies und Staub statt glatter Farbe
		float grit = texture(noise_map, world_position.xz * 0.71).a * 0.6 + texture(noise_map, world_position.zx * 2.3).a * 0.4;
		albedo = mix(albedo, ground_cover.rgb * (0.30 + grit * 0.95 + height * 0.35), cover * smoothstep(0.15, 0.45, grit + cover * 0.3));
	}
	roughness = mix(roughness, 0.95, cover);

	vec3 normal = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	vec3 rough = normalize(n + offset * normal_strength * (1.0 - cover * 0.5));
	vec3 detailed = normalize((VIEW_MATRIX * vec4(rough, 0.0)).xyz);
	float cavity = mix(0.60, 1.0, smoothstep(0.18, 0.48, height));
	// Von oben kommt mehr Umgebungslicht als von unten, sonst wirken Höhlen flach
	float dome = mix(0.42, 1.15, smoothstep(-0.9, 0.9, rough.y + n.y * 0.4));
	NORMAL = detailed;
	ALBEDO = albedo;
	METALLIC = 0.0;
	ROUGHNESS = roughness;
	SPECULAR = 0.35;
	AO = cavity * dome * mix(0.10, 1.0, baked.a);
	AO_LIGHT_AFFECT = 0.25;
	EMISSION = shade_baked(baked, baked_direction.xyz, normal, detailed, VIEW, albedo, roughness, 0.0, 0.7) * cavity;
	if (ember > 0.0) {
		vec2 drift = world_position.xz * 0.013 + world_position.y * vec2(0.017, 0.029);
		float area = smoothstep(0.50, 0.68, texture(noise_map, drift).r);
		float crack = 1.0 - smoothstep(0.22, 0.42, height);
		float pulse = 0.8 + 0.2 * sin(TIME * 0.7 + drift.x * 9.0);
		vec3 hot = mix(ember_color, vec3(1.0, 0.72, 0.28), crack * area);
		EMISSION += hot * (crack * area * 1.4 + area * area * 0.045) * ember * pulse;
	}
}
