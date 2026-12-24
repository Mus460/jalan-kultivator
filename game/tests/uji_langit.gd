extends SceneTree
## Fallen Sky City: semua tempat, warga, sarang bos, dan spirit vein tercapai dengan berjalan (tanpa menginjak awan), dan benua terlihat dari balkon.
## ./run.sh headless -s res://tests/uji_langit.gd
const N := 256
var gagal := 0
func _initialize() -> void: _jalan.call_deferred()
func cek(ok: bool, s: String) -> void:
	if not ok:
		gagal += 1
		print("GAGAL: ", s)

func _jalan() -> void:
	await process_frame
	var W: Node = root.get_node("World")
	for benih: int in [1, 7, 42, 99, 1234, 12345, 777777]:
		W.reset(); W.peta = "langit"
		load("res://world/gen_langit.gd").new().generate(benih)
		var r := {W.tile(W.spawn): true}
		var q: Array = r.keys()
		while not q.is_empty():
			var c: Vector2i = q.pop_back()
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var t := c + d
				var i := t.y * N + t.x
				if r.has(t) or W.blocked(W.center(t)) or W.water[i] > W.SHALLOW and W.ground[i] != W.G.BRIDGE: continue
				r[t] = true
				q.append(t)
		for k in ["lonceng", "pagoda", "bola_langit", "meja_teh", "anak_tangga", "jembatan_patah", "tepi_timur", "rumah_lama"]: cek(W.tempat.has(k), "%d: tempat %s tidak ada" % [benih, k])
		var semua: Dictionary = W.tempat.merged(W.bos).merged({"gerbang": W.gerbang})
		for w: Dictionary in W.warga: semua[w.id] = w.pos
		for k: String in semua: cek(r.has(W.tile(semua[k])), "%d: %s tidak tercapai" % [benih, k])
		for p: Vector2 in W.crystals: cek([Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].any(func(d: Vector2i) -> bool: return r.has(W.tile(p) + d)), "%d: spirit vein %s tidak tercapai" % [benih, W.tile(p)])
		var b: Vector2i = W.tile(W.tempat.tepi_timur)
		var gelap := 0
		for x in range(b.x + 8, b.x + 18): gelap += int(W.water[b.y * N + x] > 4.0)
		for t: Vector2i in r: if t.x > 236: cek(false, "%d: daratan %s masuk Storm Wall" % [benih, t]); break
		cek(gelap >= 3, "%d: benua tidak terlihat dari balkon (%d petak)" % [benih, gelap])
	print("GAGAL %d" % gagal if gagal else "LULUS")
	quit(mini(gagal, 1))
