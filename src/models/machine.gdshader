shader_type spatial;
// Ein Material für alle Waffen, Gegner und Geräte. Werte je Bauteil in den Vertexdaten
// wie bei Taven (siehe MeshSculptor), dazu feine Gebrauchsspuren aus einer Textur.

uniform sampler2D detail_map : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float detail_scale = 0.9;
uniform vec3 rim_color : source_color = vec3(0.6, 0.75, 0.85);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.14;

// Weißes Aufleuchten bei Treffern.
instance uniform float flash : hint_range(0.0, 1.0) = 0.0;
// Verstärkt alle Leuchtteile, zum Beispiel beim Aufladen eines Angriffs.
instance uniform float charge : hint_range(0.0, 4.0) = 0.0;
// Färbt die Leuchtteile um. Alpha = Stärke.
instance uniform vec4 glow_tint : source_color = vec4(0.0);
// Erscheinen und Verschwinden: 0 = vollständig, 1 = unsichtbar.
instance uniform float dissolve : hint_range(0.0, 1.0) = 0.0;

varying vec3 local_position;
varying vec3 local_normal;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92,
				lessThan(COLOR.rgb, vec3(0.04045)));
	}
	local_position = VERTEX;
	local_normal = abs(NORMAL);
}

void fragment() {
	vec2 p = local_normal.y > max(local_normal.x, local_normal.z) ? local_position.xz
			: (local_normal.x > local_normal.z ? local_position.zy : local_position.xy);
	vec3 detail = texture(detail_map, p * detail_scale).rgb;
	float wear = dot(detail, vec3(0.333));
	float edge = 0.0;
	if (dissolve > 0.001) {
		float cell = fract(sin(dot(floor(local_position * 14.0), vec3(12.9898, 78.233, 37.719))) * 43758.5453);
		float limit = cell - dissolve * 1.05;
		if (limit < 0.0) {
			discard;
		}
		edge = (1.0 - smoothstep(0.0, 0.12, limit)) * dissolve;
	}
	float light = UV2.x;
	vec3 glow = mix(COLOR.rgb, glow_tint.rgb, glow_tint.a);
	ALBEDO = mix(COLOR.rgb * mix(0.72, 1.22, wear), vec3(1.0), flash * 0.7) * (1.0 - light * 0.85);
	METALLIC = UV.x;
	ROUGHNESS = clamp(UV.y + (0.5 - wear) * 0.35, 0.08, 1.0);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * rim_strength;
	EMISSION = glow * light * (1.0 + charge) + rim_color * rim + vec3(1.0) * flash * 0.55
			+ vec3(0.3, 0.9, 1.0) * edge * 2.0;
}
