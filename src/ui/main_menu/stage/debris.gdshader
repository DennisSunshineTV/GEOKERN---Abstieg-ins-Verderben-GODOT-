shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Felsbrocken, die in Zeitlupe aus der Explosion fliegen. Die Bewegung rechnet die
// Grafikkarte. INSTANCE_CUSTOM: Winkel, Startzeit, Tempo, Größe.

uniform float speed = 0.05;
uniform float reach = 46.0;
uniform float burst = 100.0;
uniform vec3 hot : source_color = vec3(1.0, 0.42, 0.10);
uniform vec3 cold : source_color = vec3(0.10, 0.24, 0.27);

varying float travel;
varying vec3 center;

mat3 spin(vec3 axis, float angle) {
	float s = sin(angle);
	float c = cos(angle);
	vec3 t = axis * (1.0 - c);
	return mat3(
		vec3(t.x * axis.x + c, t.x * axis.y + s * axis.z, t.x * axis.z - s * axis.y),
		vec3(t.y * axis.x - s * axis.z, t.y * axis.y + c, t.y * axis.z + s * axis.x),
		vec3(t.z * axis.x + s * axis.y, t.z * axis.y - s * axis.x, t.z * axis.z + c));
}

void vertex() {
	float angle = INSTANCE_CUSTOM.x * TAU;
	float phase = INSTANCE_CUSTOM.y;
	travel = fract(TIME * speed * (0.5 + INSTANCE_CUSTOM.z) + phase);
	float far = pow(travel, 0.8);
	vec3 way = normalize(vec3(cos(angle), sin(angle) + 0.18, 0.28 + 0.5 * fract(phase * 7.3)));
	vec3 at = way * (3.0 + far * reach);
	at.y -= travel * travel * 7.0;
	float grow = smoothstep(0.0, 0.12, travel) * INSTANCE_CUSTOM.w;
	vec3 axis = normalize(vec3(fract(phase * 3.1) - 0.5, fract(phase * 5.7) - 0.5, 0.6));
	VERTEX = spin(axis, TIME * (0.25 + INSTANCE_CUSTOM.z * 0.7) + phase * TAU) * VERTEX * grow + at;
	center = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
}

void fragment() {
	// Kantiges Licht: Die Flächen zum Feuer glühen, der Rest bleibt kühl und dunkel.
	vec3 normal = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	normal *= sign(dot(normal, -VERTEX));
	float lit = max(dot(normal, normalize(center - VERTEX)), 0.0);
	float near = exp(-travel * 2.2);
	vec3 color = cold * (0.10 + 0.22 * max(normal.y, 0.0));
	color += hot * (lit * (0.35 + near * 1.6) + near * near * 0.7) * (1.0 + exp(-burst));
	ALBEDO = color;
}
