shader_type canvas_item;
render_mode unshaded;
// Letzter Schritt vor der Anzeige: Sonnenstrahlen, Farbstimmung, Schärfe, dunkler Rand
// und feines Korn. Rechnet auf dem fertigen Bild, die Anzeigen liegen darüber.

uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 sun_position = vec2(0.5, 0.3);
uniform float shafts : hint_range(0.0, 2.0) = 0.0;
uniform vec3 shaft_color : source_color = vec3(1.0, 0.75, 0.45);
uniform vec3 shadow_tint : source_color = vec3(0.46, 0.50, 0.54);
uniform vec3 light_tint : source_color = vec3(0.54, 0.50, 0.45);
uniform float contrast = 1.0;
uniform float vignette : hint_range(0.0, 1.0) = 0.35;
uniform float grain : hint_range(0.0, 0.2) = 0.03;
uniform float sharpness : hint_range(0.0, 1.0) = 0.35;

const int STEPS = 14;

float random(vec2 p) {
	return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 color = texture(screen, uv).rgb;
	vec2 px = SCREEN_PIXEL_SIZE * 0.85;
	vec3 around = (texture(screen, uv + px).rgb + texture(screen, uv - px).rgb
			+ texture(screen, uv + vec2(px.x, -px.y)).rgb + texture(screen, uv + vec2(-px.x, px.y)).rgb) * 0.25;
	color = max(color + clamp(color - around, -0.09, 0.09) * sharpness * 2.0, 0.0);

	if (shafts > 0.002) {
		// Helligkeit von der Sonne her nach außen ziehen. Was davor steht, wirft Schatten.
		vec2 stride = (sun_position - uv) / float(STEPS) * 0.85;
		vec2 at = uv + stride * random(FRAGCOORD.xy);
		float light = 0.0;
		float weight = 1.0;
		for (int k = 0; k < STEPS; k++) {
			vec3 s = texture(screen, clamp(at, 0.001, 0.999)).rgb;
			light += smoothstep(0.62, 1.0, max(s.r, s.g)) * weight;
			weight *= 0.93;
			at += stride;
		}
		light /= float(STEPS) * 0.62;
		vec2 spread = (uv - sun_position) * vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0);
		vec3 rays = shaft_color * light * shafts * exp(-dot(spread, spread) * 1.1);
		color = 1.0 - (1.0 - min(color, 1.0)) * (1.0 - min(rays, 0.85));
	}

	float luma = dot(color, vec3(0.299, 0.587, 0.114));
	color *= mix(shadow_tint, light_tint, smoothstep(0.05, 0.70, luma)) * 2.0;
	color = mix(vec3(0.42), color, contrast);
	vec2 off = (uv - 0.5) * vec2(1.05, 1.0);
	color *= 1.0 - vignette * smoothstep(0.18, 0.78, dot(off, off) * 2.0);
	color += (random(FRAGCOORD.xy + fract(TIME) * 317.0) - 0.5) * grain * (1.0 - luma * 0.6);
	COLOR = vec4(max(color, 0.0), 1.0);
}
