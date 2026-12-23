extends Node
## Art.tex("nama") -> Texture2D dari res://art/nama.png; kotak pengganti bila belum ada.
## Bila tema (id peta) terisi dan ada nama_<tema>.png, gambar itu yang dipakai.
var _cache := {}
var tema := "":
	set(v):
		if v != tema: _cache.clear()
		tema = v

func has(n: String) -> bool:
	var p := "res://art/%s.png" % n
	return ResourceLoader.exists(p) or FileAccess.file_exists(p)

func tex(n: String, fallback := Vector2i(16, 16)) -> Texture2D:
	if _cache.has(n): return _cache[n]
	var p := "res://art/%s.png" % (n + "_" + tema if tema != "" and has(n + "_" + tema) else n)
	var t: Texture2D
	if ResourceLoader.exists(p):
		t = load(p)
	elif FileAccess.file_exists(p):
		t = ImageTexture.create_from_image(Image.load_from_file(p))   # tetap res://, supaya jalan juga dari dalam exe
	else:
		push_warning("art belum ada: " + n)
		var im := Image.create(fallback.x, fallback.y, false, Image.FORMAT_RGBA8)
		im.fill(Color(1, 0, 1))
		t = ImageTexture.create_from_image(im)
	_cache[n] = t
	return t
