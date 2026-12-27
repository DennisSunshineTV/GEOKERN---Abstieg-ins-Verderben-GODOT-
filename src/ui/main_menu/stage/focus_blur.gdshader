shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Tiefenunschärfe: Alles hinter der Figur wird mit der Entfernung weicher. Der
// Compatibility-Renderer hat dafür keinen eigenen Effekt.

uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D depth_map : hint_depth_texture, filter_nearest, repeat_disable;
uniform float near_focus = 4.2; // ab hier beginnt die Unschärfe, in Metern
uniform float full_blur = 40.0;
uniform float strength = 5.0; // Radius in Pixeln bei 1080 Zeilen

// Bei bis zu 5 Pixeln Radius decken die Proben die Fläche lückenlos ab. Mehr Radius ergibt
// auf hellen Stellen ein Raster.
const int TAPS = 20;

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

float get_distance(vec2 uv, mat4 inverse_projection) {
	float depth = texture(depth_map, uv).r;
	vec4 view = inverse_projection * vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
	return min(-view.z / max(view.w, 0.0001), 1000.0);
}

float get_softness(float away) {
	return smoothstep(near_focus, full_blur, away) * 0.75 + smoothstep(near_focus, near_focus * 1.6, away) * 0.25;
}

void fragment() {
	float here = get_distance(SCREEN_UV, INV_PROJECTION_MATRIX);
	float radius = get_softness(here) * strength * VIEWPORT_SIZE.y / 1080.0;
	vec3 color = texture(screen, SCREEN_UV).rgb;
	if (radius > 0.4) {
		float weight = 1.0;
		float turn = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) * 6.2831;
		for (int k = 1; k <= TAPS; k++) {
			float r = sqrt(float(k) / float(TAPS)) * radius;
			float a = float(k) * 2.39996 + turn * 0.12;
			vec2 at = SCREEN_UV + vec2(cos(a), sin(a)) * r / VIEWPORT_SIZE;
			// Scharfe Flächen im Vordergrund dürfen nicht in den Hintergrund auslaufen.
			float share = smoothstep(near_focus * 0.85, near_focus * 1.1, get_distance(at, INV_PROJECTION_MATRIX));
			vec3 sample_color = texture(screen, at).rgb;
			// Helle Stellen zeichnen Lichtscheiben.
			share *= 1.0 + 1.4 * smoothstep(0.75, 1.0, max(sample_color.r, sample_color.g));
			color += sample_color * share;
			weight += share;
		}
		color /= weight;
	}
	ALBEDO = color;
}
