class_name Art
extends RefCounted
## Loads generated SVG art (see tools/gen_art.py) with a small cache.

static var _cache: Dictionary = {}

static func tex(sub: String, name: String) -> Texture2D:
	var key := sub + "/" + name
	if not _cache.has(key):
		var path := "res://assets/art/%s/%s.svg" % [sub, name]
		_cache[key] = load(path) if ResourceLoader.exists(path) else null
	return _cache[key]

static func card(id: String) -> Texture2D:
	return tex("cards", id.trim_suffix("+"))

static func enemy(id: String) -> Texture2D:
	return tex("enemies", id)

static func icon(name: String) -> Texture2D:
	return tex("icons", name)

static func bg(name: String) -> Texture2D:
	return tex("bg", name)

static var _lit: ShaderMaterial = null

## Shared material giving sprites a lit/shaded finish.
static func lit() -> ShaderMaterial:
	if _lit == null:
		_lit = ShaderMaterial.new()
		_lit.shader = load("res://assets/shaders/sprite_lit.gdshader")
	return _lit
