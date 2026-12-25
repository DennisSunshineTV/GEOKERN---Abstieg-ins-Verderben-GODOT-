shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Felsbrocken, die den Erdkern umkreisen. Ein Ausbruch stößt sie nach außen, danach sinken
// sie zurück. INSTANCE_CUSTOM: Winkel, Zufallswert, Tempo, Größe.

uniform float inner = 11.0;
uniform float outer = 21.0;
uniform float burst = 100.0;
uniform vec3 hot : source_color = vec3(1.0, 0.42, 0.10);
uniform vec3 cold : source_color = vec3(0.10, 0.24, 0.27);

varying float heat;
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
	float own = INSTANCE_CUSTOM.y;
	float angle = INSTANCE_CUSTOM.x * TAU + TIME * (0.012 + INSTANCE_CUSTOM.z * 0.03);
	float push = smoothstep(0.15, 1.1, burst) * exp(-max(burst - 1.1, 0.0) * 0.55);
	float reach = mix(inner, outer, fract(own * 7.3)) + push * (2.0 + 5.0 * fract(own * 3.7));
	// Leicht gekippte Bahnen in drei Höhen
	float tilt = (fract(own * 5.1) - 0.5) * 1.3;
	vec3 at = vec3(cos(angle) * reach, sin(angle) * reach * sin(tilt), sin(angle) * reach * cos(tilt));
	at.y += (fract(own * 11.7) - 0.4) * 7.0 + sin(TIME * 0.4 + own * 40.0) * 0.3;
	vec3 axis = normalize(vec3(fract(own * 3.1) - 0.5, fract(own * 5.7) - 0.5, 0.6));
	VERTEX = spin(axis, TIME * (0.10 + INSTANCE_CUSTOM.z * 0.3) + own * TAU) * VERTEX * INSTANCE_CUSTOM.w + at;
	heat = exp(-(reach - inner) * 0.16);
	center = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
}

void fragment() {
	// Kantiges Licht: Die Flächen zum Kern glühen, der Rest bleibt kühl und dunkel.
	vec3 normal = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	normal *= sign(dot(normal, -VERTEX));
	float lit = max(dot(normal, normalize(center - VERTEX)), 0.0);
	vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	vec3 color = cold * (0.10 + 0.30 * max(dot(normal, up), 0.0));
	color += hot * lit * (0.35 + heat * 1.2) * (1.0 + exp(-burst));
	color += hot * vec3(0.10, 0.07, 0.05);
	ALBEDO = color;
}
