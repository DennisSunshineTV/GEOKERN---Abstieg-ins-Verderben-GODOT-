// Gebrauchsspuren für Figur, Waffen und Maschinen: Staub, Schrammen und blanke Kanten.

// [p] Lage auf der Oberfläche in Metern, [low] 1 = nah am Boden, [bend] Krümmung aus
// get_bend(), [metal] 0 = Stoff, dort gibt es nur Staub.
void add_wear(inout vec3 color, inout float rough, float metal, sampler2D map, vec2 p, float low,
		float bend, float amount) {
	float broad = texture(map, p * 0.55 + 0.31).r;
	float fine = texture(map, p * 2.7).a;
	float luma = dot(color, vec3(0.299, 0.587, 0.114));
	color = mix(color, vec3(luma), 0.30 * amount) * (1.0 - 0.22 * amount);
	float hard = smoothstep(0.15, 0.45, metal);
	// Lack: abgegriffene Kanten und Kratzer legen das Metall frei.
	float edge = bend * smoothstep(0.36, 0.62, fine * 0.65 + broad * 0.45);
	float scratch = smoothstep(0.70, 0.76, texture(map, p * vec2(7.5, 0.9) + broad * 0.05).a)
			+ smoothstep(0.71, 0.77, texture(map, p.yx * vec2(6.2, 0.7) + 0.4).a);
	float chips = smoothstep(0.60, 0.66, fine * 0.7 + broad * 0.36);
	float bare = clamp(edge + scratch * 0.55 + chips * 0.45, 0.0, 1.0) * hard * amount;
	color = mix(color, vec3(0.34, 0.33, 0.32), bare * 0.80);
	rough = mix(rough, 0.34, bare * 0.6);
	// Staub und Ruß in Flecken, nach unten mehr.
	float dust = smoothstep(0.40, 0.72, broad * 0.62 + fine * 0.38 + low * 0.20) * (1.0 - edge * 0.7);
	color = mix(color, vec3(0.115, 0.092, 0.070), dust * (0.50 + low * 0.25) * amount);
	rough = mix(rough, 0.92, dust * 0.75 * amount);
}

// 1 an Kanten, 0 auf Flächen. Aus der Ferne blendet der Effekt aus.
float get_bend(vec3 normal, vec3 position) {
	float turn = length(fwidth(normal));
	float way = length(fwidth(position));
	return smoothstep(18.0, 70.0, turn / max(way, 0.0001)) * smoothstep(0.012, 0.004, way);
}
