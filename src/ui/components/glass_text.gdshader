shader_type canvas_item;
// Schrift aus orangefarbenem Glas: durchscheinende Füllung, helle geschliffene Kanten, Glanz
// von oben links und ein Lichtstreif, der hindurchwandert. Für eine CanvasGroup.

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform vec3 tint : source_color = vec3(1.0, 0.50, 0.12);
/// Breite der geschliffenen Kante in Pixeln der Oberfläche.
uniform float bevel = 6.0;
/// Höhe des ganzen Textes in denselben Pixeln.
uniform float height = 300.0;
/// Deckkraft, mit der die Schrift in der Gruppe ankommt.
uniform float opacity = 1.0;

const int RINGS = 4;
const int STEPS = 14;

varying vec2 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	vec2 unit = SCREEN_PIXEL_SIZE / max(fwidth(place), vec2(0.0001));
	float ink = min(texture(screen_texture, SCREEN_UV).a / opacity, 1.0);
	// Nachbarschaft abtasten: Wie tief im Buchstaben, und wohin fällt die Kante ab?
	float depth = 0.0;
	float glow = 0.0;
	vec2 slope = vec2(0.0);
	for (int ring = 1; ring <= RINGS; ring++) {
		float reach = float(ring) / float(RINGS);
		for (int k = 0; k < STEPS; k++) {
			float angle = TAU * (float(k) + 0.5 * float(ring)) / float(STEPS);
			vec2 side = vec2(cos(angle), sin(angle));
			float near = texture(screen_texture, SCREEN_UV + side * unit * bevel * reach).a / opacity;
			depth += near;
			slope -= side * near;
			glow += texture(screen_texture, SCREEN_UV + side * unit * bevel * 3.0 * reach).a / opacity;
		}
	}
	float count = float(RINGS * STEPS);
	depth /= count;
	glow /= count;
	slope *= 3.2 / count;
	float edge = clamp((1.0 - depth) * 1.9, 0.0, 1.0);

	// Füllung: oben klar und hell, zur Mitte dunkler, unten sammelt sich das Licht.
	float line = fract(place.y / (height / 3.0));
	float body = mix(0.78, 0.50, smoothstep(0.25, 0.55, line)) + 0.50 * smoothstep(0.55, 0.85, line);
	vec3 color = tint * body;
	color += tint * edge * edge * 0.75;
	// Licht von oben links auf der Kante, Gegenlicht unten rechts.
	float lit = dot(slope, normalize(vec2(-0.5, -0.85)));
	color += vec3(1.0, 0.90, 0.74) * pow(clamp(lit, 0.0, 1.0), 1.5) * 1.25;
	color += vec3(1.0, 0.66, 0.30) * pow(clamp(-lit, 0.0, 1.0), 1.8) * 0.65;
	// Spiegelung mit scharfer Unterkante wie auf einer Scheibe.
	float gloss = smoothstep(0.50, 0.47, line + 0.03 * sin(place.x * 0.012));
	color += vec3(1.0, 0.62, 0.26) * gloss * (1.0 - edge * 0.6) * 0.42;
	float sweep = (place.x + place.y * 0.4 - mod(TIME * 420.0, 2600.0) + 300.0) / 60.0;
	color += vec3(1.0, 0.90, 0.72) * exp(-sweep * sweep) * 0.5;

	float fill = ink * mix(0.90, 1.0, edge);
	float halo = glow * 0.30 * (1.0 - ink);
	COLOR = vec4(mix(tint, color, ink), fill + halo) * vec4(1.0, 1.0, 1.0, COLOR.a);
}
