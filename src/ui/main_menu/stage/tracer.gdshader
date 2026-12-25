shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Leuchtspur ferner Flugabwehr. INSTANCE_CUSTOM: Zeitversatz, Helligkeit. Die Flugbahn
// steckt in der Lage der Instanz: -Z ist die Schussrichtung.

const float PERIOD = 9.0;
const float FLIGHT = 1.7;
varying float shine;

void vertex() {
	float t = mod(TIME + INSTANCE_CUSTOM.x * PERIOD, PERIOD) / FLIGHT;
	float at = t * 190.0;
	vec3 head = (MODEL_MATRIX * vec4(0.0, -at * at * 0.0006, -at, 1.0)).xyz;
	vec3 tail = (MODEL_MATRIX * vec4(0.0, -(at - 7.0) * (at - 7.0) * 0.0006, -(at - 7.0), 1.0)).xyz;
	vec3 view_head = (VIEW_MATRIX * vec4(head, 1.0)).xyz;
	vec3 view_tail = (VIEW_MATRIX * vec4(tail, 1.0)).xyz;
	vec2 along = normalize(view_head.xy / view_head.z - view_tail.xy / view_tail.z + 0.00001);
	vec3 place = mix(view_tail, view_head, UV.y) + vec3(-along.y, along.x, 0.0) * (UV.x - 0.5) * 0.34;
	POSITION = t > 1.0 ? vec4(2.0, 2.0, 2.0, 1.0) : PROJECTION_MATRIX * vec4(place, 1.0);
	shine = INSTANCE_CUSTOM.y * smoothstep(1.0, 0.5, t) * smoothstep(0.0, 0.03, t);
}

void fragment() {
	float core = 1.0 - abs(UV.x - 0.5) * 2.0;
	ALBEDO = vec3(1.0, 0.50, 0.18) * core * UV.y * shine * 3.0;
}
