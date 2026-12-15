shader_type canvas_item;
// Film/paper grain over the whole screen, plus a faint warm/cold colour wash.
uniform float amount = 0.07;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	float n = hash(floor(FRAGCOORD.xy * 0.5)) - 0.5;
	COLOR = vec4(vec3(n > 0.0 ? 1.0 : 0.0), abs(n) * amount * 2.0);
}
