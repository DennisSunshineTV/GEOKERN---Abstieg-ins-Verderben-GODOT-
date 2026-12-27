shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Lichthof um die Maschine GEOKERN, immer zur Kamera gedreht (siehe GeokernMachine).

uniform float calm : hint_range(0.0, 1.0) = 0.0;
uniform float strain : hint_range(0.0, 1.0) = 0.4;
uniform float strength = 0.62;

void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * size, INV_VIEW_MATRIX[1] * size, INV_VIEW_MATRIX[2] * size, MODEL_MATRIX[3]);
}

void fragment() {
	float away = length(UV - 0.5) * 2.0;
	// Am hellsten am Rand der Kugel, nach außen weich auslaufend.
	float glow = pow(max(1.0 - away, 0.0), 2.2) * smoothstep(0.0, 0.36, away);
	float beat = 1.0 + 0.16 * strain * sin(TIME * mix(1.4, 5.0, strain));
	vec3 color = mix(vec3(1.0, 0.36, 0.09), vec3(0.10, 0.42, 1.0), calm);
	ALBEDO = color * glow * beat * strength;
}
