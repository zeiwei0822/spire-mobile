shader_type canvas_item;
// Painterly battle backdrop, rendered once into a SubViewport.
// mode 0 = forest, 1 = ruined city at dusk, 2 = void/crystal.
uniform int mode = 0;
uniform vec3 sky_top : source_color = vec3(0.05, 0.16, 0.16);
uniform vec3 sky_hor : source_color = vec3(0.25, 0.48, 0.40);
uniform vec3 far_col : source_color = vec3(0.12, 0.29, 0.27);
uniform vec3 mid_col : source_color = vec3(0.09, 0.22, 0.20);
uniform vec3 ground_col : source_color = vec3(0.23, 0.29, 0.16);
uniform vec3 ground_dark : source_color = vec3(0.08, 0.12, 0.06);
uniform vec3 fg_col : source_color = vec3(0.02, 0.06, 0.05);
uniform vec3 light_col : source_color = vec3(0.91, 0.94, 0.69);
uniform float horizon = 0.62;
uniform float seed = 0.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	float v = 0.0; float a = 0.5;
	for (int i = 0; i < 5; i++) { v += a * noise(p); p = p * 2.03 + vec2(1.7, 9.2); a *= 0.5; }
	return v;
}

// vertical columns (tree trunks / pillars / spires). Returns coverage, writes shading in sh.
float columns(vec2 p, float freq, float wmin, float wmax, float s, out float sh) {
	float x = p.x * freq + s;
	float cell = floor(x);
	float lx = fract(x);
	float r = hash(vec2(cell, s));
	float present = step(0.25, r);
	float cx = 0.25 + 0.5 * hash(vec2(cell, s + 3.0));
	float lean = (hash(vec2(cell, s + 7.0)) - 0.5) * 0.25;
	float w = mix(wmin, wmax, hash(vec2(cell, s + 5.0)));
	if (mode == 2) { w = max(w, wmin); }
	float y = p.y;
	if (mode == 0) { w *= 1.0 + smoothstep(0.35, 0.0, horizon - y) * 0.9; }   // trunk flare at the roots
	if (mode == 2) { w *= clamp((y - (horizon - 0.55 - r * 0.2)) * 2.2, 0.0, 1.0); } // spires taper upward
	float d = abs(lx - cx - lean * (horizon - y)) ;
	float wobble = (noise(vec2(cell * 3.0, y * 9.0)) - 0.5) * w * 0.5 * float(mode != 1);
	float cov = smoothstep(w + 0.004 * freq, w, d + wobble) * present;
	if (mode == 1) { cov *= step(horizon - 0.62 - r * 0.25, y); }  // broken pillar tops
	sh = (lx - cx) / max(w, 0.001);
	return cov;
}

void fragment() {
	vec2 uv = UV;
	float asp = 16.0 / 9.0;
	vec2 p = vec2(uv.x * asp, uv.y);

	// sky + light source
	vec3 col = mix(sky_top, sky_hor, smoothstep(0.0, horizon, uv.y));
	vec2 sun = vec2(0.58 * asp, 0.22);
	float gl = exp(-length((p - sun) * vec2(0.9, 1.3)) * 2.6);
	col += light_col * gl * 0.45;
	if (mode == 2) {
		float st = step(0.996, hash(floor(p * 240.0)));
		col += vec3(st) * 0.7 * (1.0 - uv.y / horizon);
		col += vec3(0.5, 0.3, 0.9) * fbm(p * 2.0 + seed) * 0.25 * (1.0 - uv.y);
	} else {
		col *= 0.9 + 0.2 * fbm(p * vec2(3.0, 6.0) + seed);   // clouds / haze
	}

	// far silhouette band (hills / skyline / floating rocks)
	float hfar = horizon - 0.12 - fbm(vec2(p.x * 1.6 + seed, seed)) * 0.22;
	if (mode == 1) { hfar = horizon - 0.1 - step(0.5, noise(vec2(floor(p.x * 9.0 + seed), 2.0))) * 0.12 - noise(vec2(floor(p.x * 4.0), 5.0)) * 0.18; }
	float far = smoothstep(hfar, hfar + 0.006, uv.y);
	col = mix(col, mix(far_col, sky_hor, 0.45), far);

	// far columns, fogged
	float sh;
	float c1 = columns(p, 5.0, 0.05, 0.11, seed + 11.0, sh) * smoothstep(horizon + 0.03, horizon - 0.02, uv.y);
	col = mix(col, mix(far_col, sky_hor, 0.3) * (1.0 + sh * 0.12), c1 * 0.85);

	// canopy (forest) or hanging ruins / void mist
	if (mode == 0) {
		float cn = fbm(p * vec2(2.2, 3.4) + seed + 4.0);
		float cm = smoothstep(0.5, 0.53, cn + (0.42 - uv.y) * 1.3);
		vec3 cc = mid_col * (0.8 + 0.6 * fbm(p * 9.0 + seed));
		cc += light_col * 0.12 * smoothstep(0.55, 0.75, fbm(p * 5.0 + 2.0));
		col = mix(col, cc, cm);
	}

	// near columns
	float c2 = columns(p, 2.3, 0.06, 0.13, seed + 21.0, sh) * smoothstep(horizon + 0.06, horizon - 0.01, uv.y);
	vec3 trunk = mid_col * (0.75 - sh * 0.35) * (0.85 + 0.3 * noise(vec2(p.x * 40.0, p.y * 6.0)));
	if (mode == 2) { trunk = mix(mid_col, light_col, 0.25 + 0.25 * sh); }
	col = mix(col, trunk, c2);

	// light shafts
	float ray = pow(max(0.0, sin((p.x - uv.y * 0.55) * 14.0 + noise(vec2(p.x * 3.0, 1.0)) * 3.0)), 10.0);
	col += light_col * ray * 0.14 * smoothstep(horizon + 0.1, 0.0, uv.y);

	// ground
	if (uv.y > horizon) {
		float g = (uv.y - horizon) / (1.0 - horizon);
		vec3 gc = mix(ground_col, ground_dark, smoothstep(0.0, 1.0, g));
		gc *= 0.8 + 0.4 * fbm(vec2(p.x * 5.0, uv.y * 28.0) + seed);
		// stage light pool where the fighters stand
		float pool = exp(-pow((uv.x - 0.52) * 1.6, 2.0) * 3.0 - pow((g - 0.18) * 4.0, 2.0));
		gc += light_col * pool * 0.22;
		float edge = smoothstep(0.0, 0.12, g);
		col = mix(mix(col, gc, 0.55), gc, edge);
		if (mode == 0) {  // grass tufts along the horizon
			float tuft = step(0.62, noise(vec2(p.x * 70.0, 0.0))) * smoothstep(0.05, 0.0, g);
			col = mix(col, mid_col * 1.2, tuft * 0.6);
		}
		if (mode == 1) {  // flagstones
			vec2 q = vec2(p.x * 4.0 / (0.3 + g), g * 9.0);
			float seam = min(smoothstep(0.0, 0.06, fract(q.y)), smoothstep(0.0, 0.03, fract(q.x + floor(q.y) * 0.5)));
			col *= 0.75 + 0.25 * seam;
		}
	}

	// atmospheric fog near the horizon
	float fog = exp(-pow((uv.y - horizon) * 7.0, 2.0));
	col = mix(col, sky_hor * 1.1 + light_col * 0.1, fog * 0.35);

	// dark foreground framing (leaves / rubble / rocks)
	float edgeL = smoothstep(0.30, 0.0, uv.x);
	float edgeR = smoothstep(0.80, 1.0, uv.x);
	float edgeT = smoothstep(0.22, 0.0, uv.y) * (mode == 0 ? 1.0 : 0.4);
	float fm = fbm(p * vec2(3.5, 3.0) + seed + 9.0) + (edgeL + edgeR + edgeT) * 0.55;
	float fgm = smoothstep(0.86, 0.88, fm);
	vec3 fgc = fg_col * (0.7 + 0.6 * noise(p * 18.0));
	fgc += light_col * 0.08 * smoothstep(0.88, 0.95, fm) * (1.0 - uv.y);
	col = mix(col, fgc, fgm);

	// motes
	float mote = step(0.9985, hash(floor(p * 160.0 + seed)));
	col += light_col * mote * 0.6 * (1.0 - fgm);

	// brush texture + vignette
	vec2 bp = vec2(p.x * 0.8 + p.y * 0.4, p.y - p.x * 0.3) * vec2(70.0, 12.0);
	col *= 0.93 + 0.14 * noise(bp);
	float vig = smoothstep(1.15, 0.45, length((uv - vec2(0.5, 0.45)) * vec2(1.2, 1.0)));
	col *= mix(0.55, 1.0, vig);
	COLOR = vec4(col, 1.0);
}
