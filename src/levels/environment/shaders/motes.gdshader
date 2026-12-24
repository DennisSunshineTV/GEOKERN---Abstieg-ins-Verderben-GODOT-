shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Staub, Funken oder Energieteilchen in einem Würfel um die Kamera. Verlässt ein
// Teilchen den Würfel, taucht es auf der anderen Seite wieder auf.

uniform vec3 color : source_color = vec3(1.0);
uniform float opacity = 0.4;
uniform float size = 0.012;
uniform vec3 drift = vec3(0.1, 0.05, 0.0);
uniform float reach = 14.0;

varying float fade;

void vertex() {
	vec3 camera = INV_VIEW_MATRIX[3].xyz;
	vec3 seed = VERTEX;
	vec3 sway = sin(TIME * (0.3 + seed.zxy * 0.5) + seed * 40.0) * 0.35;
	vec3 offset = fract(seed + (drift * TIME * (0.5 + seed.y) + sway - camera) / (reach * 2.0)) * 2.0 - 1.0;
	float distance_to_edge = length(offset);
	vec3 center = camera + offset * reach;
	float twinkle = 0.55 + 0.45 * sin(TIME * (1.0 + UV2.x * 3.0) + UV2.x * 60.0);
	fade = smoothstep(1.0, 0.7, distance_to_edge) * smoothstep(0.05, 0.16, distance_to_edge) * twinkle;
	vec2 corner = (UV - 0.5) * size * (0.5 + UV2.x * 1.4);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(center, 1.0) + vec4(corner, 0.0, 0.0));
}

void fragment() {
	float dot_shape = smoothstep(0.5, 0.0, length(UV - 0.5));
	ALBEDO = color * dot_shape * fade * opacity;
}
