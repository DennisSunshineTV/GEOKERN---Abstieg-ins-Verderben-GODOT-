shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Lava als See (fall = 0) oder als Fall (fall = 1). Beim Fall läuft UV.y nach unten.

uniform sampler2D noise : repeat_enable, filter_linear;
uniform float fall = 0.0;
uniform vec3 core = vec3(9.5, 6.0, -46.0);
uniform float power = 1.0;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec3 melt(float heat) {
	vec3 color = mix(vec3(0.055, 0.014, 0.010), vec3(0.62, 0.095, 0.012), smoothstep(0.18, 0.46, heat));
	color = mix(color, vec3(1.25, 0.42, 0.07), smoothstep(0.42, 0.68, heat));
	return mix(color, vec3(2.0, 1.25, 0.50), smoothstep(0.68, 0.98, heat));
}

void fragment() {
	vec3 color;
	float cover = 1.0;
	if (fall > 0.5) {
		float side = abs(UV.x * 2.0 - 1.0);
		float a = texture(noise, vec2(UV.x * 0.55, UV.y * 0.55 - TIME * 0.075) + world.x * 0.03).r;
		float b = texture(noise, vec2(UV.x * 1.6, UV.y * 0.9 - TIME * 0.16) + world.x * 0.07).r;
		float heat = 0.50 + (a - 0.5) * 1.6 + (b - 0.5) * 1.1 - side * side * 0.32 + (1.0 - UV.y) * 0.12;
		color = melt(heat);
		cover = smoothstep(1.0, 0.72, side + (a - 0.5) * 0.9);
	} else {
		vec2 p = world.xz * 0.013;
		vec2 bend = vec2(texture(noise, p * 0.7 + TIME * 0.004).r, texture(noise, p * 0.7 + 0.5 - TIME * 0.003).r) - 0.5;
		float a = texture(noise, p + bend * 0.35 + vec2(TIME * 0.006, 0.0)).r;
		float b = texture(noise, p * 2.6 - bend * 0.5).r;
		float crack = 1.0 - smoothstep(0.0, 0.10, abs(a - 0.5) + (b - 0.5) * 0.10);
		float heat = 0.12 + crack * 0.52 + (b - 0.5) * 0.35;
		// Spiegelbild des Kerns als flirrender Streifen auf den Betrachter zu
		vec2 axis = normalize(core.xz - CAMERA_POSITION_WORLD.xz);
		vec2 off = world.xz - core.xz;
		float aside = abs(off.x * axis.y - off.y * axis.x);
		float shine = exp(-aside * aside * 0.010) * (0.55 + 0.9 * b);
		color = melt(heat) + vec3(1.0, 0.42, 0.11) * shine * 0.40 * power;
	}
	color *= mix(1.0, power, 0.5);
	float depth = 1.0 - exp(-max(length(world - CAMERA_POSITION_WORLD) - 20.0, 0.0) * 0.009);
	ALBEDO = mix(color, vec3(0.34, 0.095, 0.030) * power, clamp(depth, 0.0, 0.6));
	ALPHA = cover;
}
