shader_type canvas_item;
uniform float strength = 0.55;
void fragment() {
	vec2 d = UV - vec2(0.5, 0.45);
	d.x *= 1.1;
	float v = smoothstep(0.35, 0.95, length(d));
	COLOR = vec4(0.02, 0.01, 0.05, v * strength);
}
