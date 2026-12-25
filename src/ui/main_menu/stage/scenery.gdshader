shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
// Fels und Bauwerke der Bühne. Das Licht des Erdkerns und des Lavasees rechnet der Shader
// selbst, dazu Dunst mit der Entfernung. COLOR.rgb ist der Farbton, COLOR.a die Leuchtkraft.

uniform sampler2D surface : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec3 core = vec3(9.5, 6.0, -46.0);
uniform float lake = -5.0;
uniform float texture_scale = 0.09;
// 1 = Fels mit Schichten und Glutadern, 0 = Metall.
uniform float rock = 1.0;
// Helligkeit des Kerns, steigt beim Ausbruch.
uniform float power = 1.0;

varying vec3 world;
varying vec3 facing;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = MODEL_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	vec3 n = normalize(facing) * (FRONT_FACING ? 1.0 : -1.0);
	vec3 weight = pow(abs(n), vec3(4.0));
	weight /= weight.x + weight.y + weight.z;
	vec3 p = world * texture_scale;
	vec3 grain = texture(surface, p.zy).rgb * weight.x + texture(surface, p.xz).rgb * weight.y + texture(surface, p.xy).rgb * weight.z;
	float broad = texture(noise, world.xy * 0.017 + world.z * 0.011).r;
	vec3 albedo = COLOR.rgb * grain * 1.9;
	// Gesteinsschichten, wie im Schnitt durch die Erde
	float layer = sin(world.y * 1.15 + broad * 9.0 + world.x * 0.05);
	albedo *= mix(1.0, 0.72 + 0.5 * smoothstep(-0.3, 0.5, layer), rock);

	vec3 to_core = core - world;
	float reach = length(to_core);
	to_core /= reach;
	float direct = max(dot(n, to_core) * 0.85 + 0.15, 0.0) / (1.0 + reach * reach * 0.0016);
	vec3 light = vec3(1.0, 0.46, 0.17) * direct * 3.0 * power;
	float above = max(world.y - lake, 0.0);
	light += vec3(1.0, 0.28, 0.06) * (0.6 - 0.4 * n.y) * exp(-above * 0.16) * 1.1 * power;
	light += vec3(0.16, 0.42, 0.50) * (0.35 + 0.65 * max(n.y, 0.0)) * smoothstep(-4.0, 16.0, world.y) * 1.25;
	light += vec3(0.07, 0.12, 0.15);
	vec3 color = albedo * light;

	// Glutadern im Fels, unten dichter
	float vein = 1.0 - smoothstep(0.0, 0.028, abs(texture(noise, p.xy * 0.42 + p.z * 0.31).r - 0.5));
	color += vec3(1.0, 0.30, 0.05) * vein * exp(-above * 0.13) * rock * 1.5 * (0.7 + 0.3 * sin(TIME * 0.8 + world.x)) * power;
	color += COLOR.rgb * COLOR.a * 1.15;

	// Dunst: zum Kern hin glühend, sonst kühl
	vec3 view = normalize(world - CAMERA_POSITION_WORLD);
	float toward = pow(max(dot(view, normalize(core - CAMERA_POSITION_WORLD)), 0.0), 26.0);
	vec3 haze = mix(vec3(0.016, 0.070, 0.090), vec3(0.42, 0.115, 0.030) * power, toward);
	float depth = 1.0 - exp(-max(length(world - CAMERA_POSITION_WORLD) - 14.0, 0.0) * 0.0135);
	ALBEDO = mix(color, haze, clamp(depth, 0.0, 0.82) * (1.0 - COLOR.a * 0.6));
}
