shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled, fog_disabled;
// Regen als ein einziges Mesh. Alle Tropfen liegen in einem Würfel, der sich um die
// Kamera herum wiederholt. Die Höhenkarte stoppt sie an Dächern und Böden.
//
// VERTEX = Startpunkt des Tropfens (0 bis 1), UV = Ecke, UV2.x = Zufallswert,
// UV2.y = 0 fallender Tropfen, 1 Aufprall auf dem Boden

uniform sampler2D cover_map : filter_nearest, repeat_disable;
uniform vec4 cover_area; // Position und Größe in Metern
uniform vec3 volume = vec3(26.0, 16.0, 26.0);
uniform vec3 velocity = vec3(1.6, -21.0, 0.8);
uniform vec3 tint : source_color = vec3(0.62, 0.70, 0.78);
uniform float opacity = 0.16;

varying float strength;
varying float is_splash;

float get_cover(vec2 position) {
	return textureLod(cover_map, (position - cover_area.xy) / cover_area.zw, 0.0).r;
}

void vertex() {
	vec3 camera = CAMERA_POSITION_WORLD;
	vec3 origin = camera - volume * vec3(0.5, 0.42, 0.5);
	is_splash = UV2.y;
	strength = 0.0;
	vec3 world = camera - vec3(0.0, 1000.0, 0.0);
	if (UV2.y < 0.5) {
		vec3 p = VERTEX * volume + velocity * TIME * (0.85 + UV2.x * 0.3);
		p = origin + mod(p - origin, volume);
		if (p.y > get_cover(p.xz)) {
			vec3 along = normalize(velocity);
			vec3 side = normalize(cross(along, camera - p));
			float distance_to_camera = distance(camera, p);
			float size = 0.006 + distance_to_camera * 0.0009;
			world = p + side * (UV.x - 0.5) * size * 2.0 - along * UV.y * (0.55 + UV2.x * 0.55);
			strength = smoothstep(0.6, 2.5, distance_to_camera)
					* (1.0 - smoothstep(volume.x * 0.34, volume.x * 0.5, distance_to_camera));
		}
	} else {
		float age = fract(TIME * (2.0 + UV2.x) + UV2.x * 17.0);
		float cycle = floor(TIME * (2.0 + UV2.x) + UV2.x * 17.0);
		vec3 p = VERTEX * volume + fract(cycle * vec3(0.7548, 0.0, 0.5698)) * volume;
		p = origin + mod(p - origin, volume);
		p.y = get_cover(p.xz);
		if (abs(p.y - camera.y) < 9.0) {
			vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), camera - p));
			float size = 0.03 + 0.09 * age;
			world = p + side * (UV.x - 0.5) * size * 2.0 + vec3(0.0, UV.y * size * 1.1, 0.0);
			strength = (1.0 - age) * 1.6 * (1.0 - smoothstep(volume.x * 0.3, volume.x * 0.5, distance(camera, p)));
		}
	}
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(world, 1.0);
}

void fragment() {
	// Weich an den Seiten, zum oberen Ende hin auslaufend
	float shape = (1.0 - abs(UV.x * 2.0 - 1.0)) * smoothstep(1.0, 0.25, UV.y) * smoothstep(0.0, 0.06, UV.y);
	if (is_splash > 0.5) {
		float arc = abs(UV.x * 2.0 - 1.0);
		shape = smoothstep(0.35, 0.0, abs(UV.y - arc * 0.8)) * (1.0 - arc);
	}
	ALBEDO = tint;
	ALPHA = shape * strength * opacity;
}
