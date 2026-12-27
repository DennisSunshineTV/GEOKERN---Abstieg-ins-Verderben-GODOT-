shader_type spatial;
render_mode unshaded, shadows_disabled;
// Glühendes Innere der Maschine GEOKERN: aufgewühltes Plasma, am Ende ruhiges blaues Licht.

uniform sampler2D noise_map : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float calm : hint_range(0.0, 1.0) = 0.0;
uniform float strain : hint_range(0.0, 1.0) = 0.4;

varying vec3 direction;

vec4 cloud(vec3 p, vec3 weight) {
	return texture(noise_map, p.yz) * weight.x + texture(noise_map, p.zx) * weight.y + texture(noise_map, p.xy) * weight.z;
}

void vertex() {
	direction = normalize(VERTEX);
}

void fragment() {
	vec3 n = normalize(direction);
	vec3 weight = pow(abs(n), vec3(4.0));
	weight /= weight.x + weight.y + weight.z;
	float flow = TIME * mix(0.012, 0.004, calm) * (1.0 + strain);
	vec4 bend = cloud(n * 0.5 + vec3(flow, -flow * 0.7, flow * 0.4), weight);
	vec4 broad = cloud(n * 0.9 + (bend.rgb - 0.5) * 0.5 - flow * 0.6, weight);
	vec4 fine = cloud(n * 2.6 + (broad.rgb - 0.5) * 0.4 + flow, weight);
	float heat = smoothstep(0.25, 0.80, broad.r * 0.65 + fine.a * 0.35);
	float beat = 0.5 + 0.5 * sin(TIME * mix(0.8, 4.6, strain) + broad.r * 5.0);
	heat = clamp(heat + (beat - 0.4) * 0.30 * strain, 0.0, 1.0);
	vec3 hot = mix(mix(vec3(0.42, 0.035, 0.0), vec3(1.25, 0.30, 0.02), smoothstep(0.0, 0.55, heat)), vec3(1.9, 1.15, 0.45), smoothstep(0.55, 1.0, heat));
	vec3 cold = mix(mix(vec3(0.0, 0.05, 0.20), vec3(0.03, 0.34, 0.92), smoothstep(0.0, 0.6, heat)), vec3(0.62, 1.12, 1.5), smoothstep(0.6, 1.0, heat));
	// Zum Rand hin dunkler, dadurch wirkt die Kugel rund.
	float edge = mix(0.42, 1.0, pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 0.7));
	ALBEDO = mix(hot, cold, calm) * edge;
}
