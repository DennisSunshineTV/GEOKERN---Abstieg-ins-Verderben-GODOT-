shader_type canvas_item;
// Schriftzug: oben kühles Metall, unten glühend, darüber wandert ab und zu ein Glanz.

uniform float height = 140.0;

varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	float t = clamp(at.y / height, 0.0, 1.0);
	vec3 metal = mix(vec3(0.97, 0.99, 1.0), vec3(0.74, 0.82, 0.88), smoothstep(0.25, 0.55, t));
	vec3 color = mix(metal, vec3(1.0, 0.52, 0.16), smoothstep(0.52, 0.86, t));
	float sweep = at.x + at.y * 0.6 - mod(TIME * 420.0, 4200.0);
	color += vec3(1.0, 0.9, 0.75) * exp(-sweep * sweep * 0.0006) * 0.6;
	COLOR = vec4(color, COLOR.a * texture(TEXTURE, UV).a);
}
