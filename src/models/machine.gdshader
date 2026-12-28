shader_type spatial;
// Ein Material für alle Waffen, Gegner und Geräte. Werte je Bauteil in den Vertexdaten
// wie bei Taven (siehe MeshSculptor), dazu feine Gebrauchsspuren aus einer Textur.

#include "figure_light.gdshaderinc"
#include "wear.gdshaderinc"

// Außenhaut: Rot = Helligkeit, Grün = blanke Stellen, Blau = Fugen.
uniform sampler2D detail_map : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D detail_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
// Kacheln je Meter.
uniform float detail_scale = 0.625;
uniform sampler2D wear_map : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform float wear : hint_range(0.0, 1.0) = 0.0;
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
// Unter 1 löst sich das Teil in ein Punktraster auf, wenn die Kamera sehr nah ist (wie bei Taven).
instance uniform float visibility : hint_range(0.0, 1.0) = 1.0;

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
	if (visibility < 0.99 && !IN_SHADOW_PASS) {
		float dither = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));
		if (dither >= visibility) {
			discard;
		}
	}
	vec2 p = local_normal.y > max(local_normal.x, local_normal.z) ? local_position.xz
			: (local_normal.x > local_normal.z ? local_position.zy : local_position.xy);
	vec2 spot = p;
	p = p * detail_scale + 0.13;
	float light = UV2.x;
	float solid = 1.0 - clamp(light * 2.0, 0.0, 1.0);
	vec3 detail = mix(vec3(0.5, 0.0, 0.0), texture(detail_map, p).rgb, solid);
	vec2 bump = (texture(detail_normal, p).xy * 2.0 - 1.0) * solid;
	bump.y = -bump.y;
	vec3 lean = local_normal.y > max(local_normal.x, local_normal.z) ? vec3(bump.x, 0.0, bump.y)
			: (local_normal.x > local_normal.z ? vec3(0.0, bump.y, bump.x) : vec3(bump, 0.0));
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * (mat3(MODEL_MATRIX) * lean));
	float edge = 0.0;
	if (dissolve > 0.001) {
		float cell = fract(sin(dot(floor(local_position * 14.0), vec3(12.9898, 78.233, 37.719))) * 43758.5453);
		float limit = cell - dissolve * 1.05;
		if (limit < 0.0) {
			discard;
		}
		edge = (1.0 - smoothstep(0.0, 0.12, limit)) * dissolve;
	}
	vec3 glow = mix(COLOR.rgb, glow_tint.rgb, glow_tint.a);
	vec3 paint = COLOR.rgb * mix(0.55, 1.45, detail.r) * (1.0 - detail.b * 0.60);
	paint = mix(paint, max(paint * 1.5, vec3(0.42, 0.43, 0.45)), detail.g * 0.55);
	float rough = clamp(UV.y + (0.5 - detail.r) * 0.6 - detail.g * 0.12 + detail.b * 0.25, 0.08, 1.0);
	if (wear > 0.0 && light < 0.05) {
		add_wear(paint, rough, max(UV.x, 0.3), wear_map, spot, 0.0, get_bend(NORMAL, VERTEX), wear);
	}
	ALBEDO = mix(paint, vec3(1.0), flash * 0.7) * (1.0 - light * 0.85);
	METALLIC = clamp(UV.x + detail.g * 0.25, 0.0, 1.0);
	ROUGHNESS = rough;
	float upward = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	EMISSION = glow * light * (1.25 + charge) + rim_color * edge_light(NORMAL, VIEW, upward, rim_strength)
			+ room_fill(ALBEDO, upward, METALLIC) + vec3(1.0) * flash * 0.55
			+ vec3(0.3, 0.9, 1.0) * edge * 2.0;
}
