extends Control
## Root: swaps full-screen "screens" (scripts in scripts/ui/) as the run progresses.

var current: Control

func _ready() -> void:
	Game.main = self
	theme = Theme.new()
	theme.default_font_size = 24
	var meta := Game.load_meta()
	Sfx.muted = bool(meta.muted)
	Sfx.sfx_level = int(meta.get("sfx_level", 8))
	Sfx.music_level = int(meta.get("music_level", 8))
	Sfx.apply_levels()
	Sfx.music("calm")
	go.call_deferred("title_screen")

func go(screen: String) -> void:
	Sfx.music("battle" if screen == "battle_ui" else "calm")
	if current:
		current.queue_free()
	current = Control.new()
	current.set_script(load("res://scripts/ui/%s.gd" % screen))
	current.set_anchors_preset(PRESET_FULL_RECT)
	current.modulate.a = 0.0
	add_child(current)
	create_tween().tween_property(current, "modulate:a", 1.0, 0.18)
