shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Vögel auf Kreisbahnen. Vertexfarbe = Zufallswerte je Vogel.

uniform float radius = 46.0;
uniform vec3 color : source_color = vec3(0.07, 0.065, 0.07);

void vertex() {
	float pace = 0.10 + COLOR.g * 0.05;
	float angle = TIME * pace + COLOR.r * TAU * 0.6;
	float reach = radius * (0.55 + COLOR.b * 0.75);
	float flap = sin(TIME * (6.0 + COLOR.a * 3.0) + COLOR.r * 40.0) * smoothstep(-0.2, 0.5, sin(TIME * 0.7 + COLOR.b * 30.0));
	VERTEX.y += abs(VERTEX.x) * (0.25 + flap * 0.75);
	vec2 turn = vec2(cos(angle), sin(angle));
	VERTEX = vec3(VERTEX.x * turn.x + VERTEX.z * turn.y, VERTEX.y, VERTEX.x * turn.y - VERTEX.z * turn.x);
	VERTEX += vec3(turn.x * reach, sin(angle * 2.0 + COLOR.g * 9.0) * 5.0 + COLOR.a * 14.0, turn.y * reach);
}

void fragment() {
	ALBEDO = color;
}
