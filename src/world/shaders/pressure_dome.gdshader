shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Schutzfeld gegen den Druck: Kuppel aus leuchtenden Waben. Der Rand am Boden bleibt
// auch ausgeschaltet schwach sichtbar.

instance uniform vec4 tint : source_color = vec4(0.18, 0.55, 1.0, 1.0);
instance uniform float power : hint_range(0.0, 1.0) = 1.0;
// Druck, der gerade auf der Kuppel lastet.
instance uniform float strain : hint_range(0.0, 1.0) = 0.0;
instance uniform float size = 3.5;

varying vec3 local;

// Abstand zum Rand der nächsten Wabe, 0 = Kante.
float comb(vec2 p) {
	const vec2 s = vec2(1.0, 1.7320508);
	vec2 a = mod(p, s) - s * 0.5;
	vec2 b = mod(p - s * 0.5, s) - s * 0.5;
	vec2 g = dot(a, a) < dot(b, b) ? a : b;
	g = abs(g);
	return 0.5 - max(dot(g, s * 0.5), g.x);
}

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec3 n = normalize(local);
	float rim = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 2.5);
	// Flächentreue Abwicklung von oben: Die Waben bleiben überall gleich groß.
	vec2 plan = n.xz * inversesqrt(max(1.0 + n.y, 0.02)) * size * 1.5;
	float line = 1.0 - smoothstep(0.02, 0.075, comb(plan));
	float wave = pow(0.5 + 0.5 * sin(length(plan) * 2.2 - TIME * 3.0), 6.0);
	float foot = 1.0 - smoothstep(0.0, 0.16, abs(n.y));
	float glow = rim * 0.42 + line * (0.10 + wave * 0.16 + rim * 0.20 + strain * 0.45) + strain * 0.07 + foot * 0.30;
	ALBEDO = tint.rgb * (glow * power + foot * 0.10 * (1.0 - power));
}
