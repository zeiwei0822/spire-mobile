extends Node
## Renders every SVG in an art folder as a grid and saves a PNG.
##   godot --path . res://tools/gallery.tscn -- <subfolder> <out.png> [columns] [cell_w] [cell_h]

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var sub: String = a[0]
	var out: String = a[1]
	var cols := int(a[2]) if a.size() > 2 else 4
	var cw := int(a[3]) if a.size() > 3 else 170
	var ch := int(a[4]) if a.size() > 4 else 170
	var bg := ColorRect.new()
	bg.color = Color(0.2, 0.22, 0.3)
	bg.size = Vector2(720, 1280)
	add_child(bg)
	var files := DirAccess.get_files_at("res://assets/art/" + sub)
	files.sort()
	var i := 0
	for f in files:
		if not f.ends_with(".svg"):
			continue
		var t := TextureRect.new()
		t.texture = load("res://assets/art/%s/%s" % [sub, f])
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.size = Vector2(cw - 6, ch - 22)
		t.position = Vector2((i % cols) * cw + 3, (i / cols) * ch + 18)
		add_child(t)
		var l := Label.new()
		l.text = f.get_basename()
		l.add_theme_font_size_override("font_size", 14)
		l.position = Vector2((i % cols) * cw + 3, (i / cols) * ch)
		add_child(l)
		i += 1
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()
