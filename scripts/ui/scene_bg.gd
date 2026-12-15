class_name SceneBg
## Painterly backdrop drawn by assets/shaders/scene_bg.gdshader, baked once into a SubViewport texture.

const PALETTES := [
	# forest
	{"mode": 0, "sky_top": Color("0b2324"), "sky_hor": Color("4a8a72"), "far_col": Color("1e4a44"), "mid_col": Color("123430"),
	 "ground_col": Color("41512c"), "ground_dark": Color("141c0c"), "fg_col": Color("06110d"), "light_col": Color("eef3b8")},
	# ruined city at dusk
	{"mode": 1, "sky_top": Color("24152a"), "sky_hor": Color("c07a4c"), "far_col": Color("5a3838"), "mid_col": Color("3a2428"),
	 "ground_col": Color("5e4a34"), "ground_dark": Color("1c120c"), "fg_col": Color("120909"), "light_col": Color("ffd590")},
	# void
	{"mode": 2, "sky_top": Color("07061a"), "sky_hor": Color("3c2c70"), "far_col": Color("261e52"), "mid_col": Color("2a2060"),
	 "ground_col": Color("2c2648"), "ground_dark": Color("0a0816"), "fg_col": Color("04030a"), "light_col": Color("bca4ff")},
]

static func make(act: int, kind: String = "battle") -> TextureRect:
	var pal: Dictionary = PALETTES[clampi(act, 0, PALETTES.size() - 1)].duplicate()
	if kind == "elite":
		pal.light_col = Color("ff9a70")
		pal.sky_hor = (pal.sky_hor as Color).lerp(Color("a0402a"), 0.35)
	elif kind == "boss":
		pal.light_col = Color("ff6a5a")
		pal.sky_top = (pal.sky_top as Color).darkened(0.4)
		pal.sky_hor = (pal.sky_hor as Color).lerp(Color("70202a"), 0.45)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/scene_bg.gdshader")
	for k in pal:
		mat.set_shader_parameter(k, pal[k])
	mat.set_shader_parameter("seed", float(act * 13 + kind.length()))
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	vp.disable_3d = true
	var r := ColorRect.new()
	r.size = Vector2(1280, 720)
	r.material = mat
	vp.add_child(r)
	var t := TextureRect.new()
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.add_child(vp)
	t.texture = vp.get_texture()
	return t
