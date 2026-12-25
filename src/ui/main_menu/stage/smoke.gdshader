shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Rauchsäule über der zerstörten Stadt. Steht senkrecht, dreht sich zur Kamera und
// treibt mit dem Wind. Zur Sonne hin ist der Rauch heller, unten glimmt das Feuer.

uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec3 shade : source_color = vec3(0.20, 0.17, 0.16);
uniform vec3 light : source_color = vec3(0.86, 0.60, 0.40);
uniform vec3 fire : source_color = vec3(1.0, 0.36, 0.08);
uniform vec3 air : source_color = vec3(0.62, 0.48, 0.38);
instance uniform float shift = 0.0;
instance uniform float haze = 0.4;
instance uniform float heat = 1.0;
instance uniform float lean = 0.35;

void vertex() {
	vec3 axis = MODEL_MATRIX[3].xyz;
	vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[3].xyz - axis));
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	float up = 1.0 - UV.y;
	vec3 at = axis + side * ((UV.x - 0.5 + lean * up * up) * size.x) + vec3(0.0, up * size.y, 0.0);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(at, 1.0));
}

void fragment() {
	float up = 1.0 - UV.y;
	vec2 p = vec2(UV.x * 0.55, UV.y * 0.8) + shift;
	float drift = TIME * 0.022;
	vec2 bend = texture(noise_map, p * 0.6 + vec2(0.0, drift)).ra - 0.5;
	float body = texture(noise_map, p * 0.75 + bend * 0.12 + vec2(drift * 0.2, drift)).r * 0.6
			+ texture(noise_map, p * 1.9 + bend * 0.2 + vec2(-drift * 0.3, drift * 1.7)).a * 0.4;
	float wide = mix(0.10, 0.44, pow(up, 0.62));
	float across = abs(UV.x - 0.5 + bend.x * 0.16 * up) / wide;
	float density = smoothstep(1.0, 0.15, across + (0.5 - body) * 1.7);
	density *= smoothstep(1.0, 0.45, up) * smoothstep(0.0, 0.03, up);
	float to_sun = texture(noise_map, p * 0.75 + bend * 0.12 + vec2(drift * 0.2 - 0.03, drift + 0.02)).r;
	float lit = clamp(0.35 + (body - to_sun * 0.75) * 1.3 + (0.5 - UV.x) * 0.5, 0.0, 1.0);
	vec3 color = mix(shade, light, lit * lit * 0.8);
	color = mix(color, air, haze);
	float glow = heat * smoothstep(0.22, 0.0, up) * (0.7 + 0.3 * sin(TIME * 5.0 + shift * 40.0));
	ALBEDO = color + fire * glow * body * 2.4;
	ALPHA = clamp(density * 0.92, 0.0, 1.0) * (1.0 - haze * 0.35);
}
