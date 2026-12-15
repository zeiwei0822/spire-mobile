shader_type canvas_item;
// Cheap "painted" finish for flat vector sprites: top-left key light, dark underside,
// rim light on the lit edge, a touch of contrast. Works on any sprite with alpha.
uniform vec3 rim_color : source_color = vec3(1.0, 0.92, 0.75);
uniform float rim_strength = 0.55;
uniform float shade_strength = 0.38;
uniform float flash = 0.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE * 5.0;
	// alpha toward the light (up-left) vs away from it decides the rim
	float a_light = texture(TEXTURE, UV + vec2(-px.x, -px.y)).a;
	float a_dark = texture(TEXTURE, UV + vec2(px.x, px.y)).a;
	float rim = clamp(c.a - a_light, 0.0, 1.0) * 0.0 + clamp(a_dark - 0.0, 0.0, 1.0) * clamp(c.a - a_light + 0.0, 0.0, 1.0);
	rim = clamp((1.0 - a_light) * c.a, 0.0, 1.0);
	float shade = smoothstep(0.25, 1.0, UV.y) * shade_strength + (UV.x - 0.3) * 0.12;
	vec3 col = c.rgb;
	col = (col - 0.5) * 1.08 + 0.5;
	col *= 1.0 - shade;
	col += rim_color * rim * rim_strength;
	col += vec3(0.9, 0.95, 1.0) * smoothstep(0.5, 0.0, UV.y) * 0.10 * c.a;
	// painterly mottling: broad blotches + diagonal brush streaks, muted a little
	vec2 q = UV * vec2(9.0, 9.0);
	float blot = vnoise(q * 1.3) * 0.6 + vnoise(q * 3.1) * 0.4;
	vec2 st = vec2(UV.x * 0.7 + UV.y * 0.5, UV.y * 0.9 - UV.x * 0.3) * vec2(46.0, 5.0);
	float streak = vnoise(st);
	col *= 0.86 + blot * 0.26 + (streak - 0.5) * 0.10;
	float lum = dot(col, vec3(0.3, 0.59, 0.11));
	col = mix(vec3(lum), col, 0.9);
	col = mix(col, vec3(1.0), flash);
	COLOR = vec4(col, c.a);
}
