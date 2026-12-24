extends SceneTree
## Lantern Harbor: semua titik cerita, warga, dan sudut rahasia tercapai tanpa berenang di beberapa benih, dan benih yang sama selalu memberi peta yang sama.
## ./run.sh headless -s res://tests/uji_lentera.gd
const N := 256
var gagal := 0
func _initialize() -> void: _jalan.call_deferred()
func cek(ok: bool, s: String) -> void:
	if ok: return
	gagal += 1
	print("GAGAL: ", s)

func _jalan() -> void:
	await process_frame
	var W: Node = root.get_node("World")
	W.peta = "lentera"
	var sidik := 0
	for benih: int in [7, 1, 42, 9001, 7]:
		W.reset()
		load("res://world/gen_lentera.gd").new().generate(benih)
		var r := PackedByteArray(); r.resize(N * N)
		var q := PackedInt32Array([W.idx(W.spawn)])
		r[q[0]] = 1
		var k := 0
		while k < q.size():
			for st: int in [1, -1, N, -N]:
				var j := q[k] + st
				var p: Vector2 = W.center(Vector2i(j & 255, j >> 8))
				if r[j] or W.blocked(p) or W.depth_at(p) > W.SHALLOW: continue
				r[j] = 1
				q.append(j)
			k += 1
		var titik := {"gerbang": W.gerbang}
		titik.merge(W.tempat); titik.merge(W.bos)
		for w: Dictionary in W.warga: titik[w.id] = w.pos
		for nama: String in ["panggung", "suar", "makam", "teratai", "rawa", "kampung", "pasar", "papan", "pandang", "karam", "baoshan", "fangyu", "sumi", "lodra", "laras"]: cek(titik.has(nama), "%d: %s tidak ada" % [benih, nama])
		for nama: String in titik: cek(r[W.idx(titik[nama])] == 1, "%d: %s tak tercapai jalan kaki" % [benih, nama])
		for c: Array in [[Vector2i(238, 78), W.O.ORE], [Vector2i(89, 182), W.O.FLAMEFLOWER], [Vector2i(34, 143), W.O.HERB], [Vector2i(154, 32), W.O.HERB]]:
			var ada := 0
			for y in range(-6, 7): for x in range(-6, 7):
				var i: int = (c[0].y + y) * N + c[0].x + x
				ada += int(W.obj[i] == c[1] and [1, -1, N, -N].any(func(st: int) -> bool: return r[i + st] == 1))
			cek(ada >= 3, "%d: sudut rahasia %s kosong (%d)" % [benih, c[0], ada])
		cek(W.situs[0].jenis == "pelabuhan" and W.aman(W.tempat.pasar), "%d: pasar tidak aman" % benih)
		var s: int = hash([W.height, W.obj, W.ground, W.solid, W.water])
		if benih == 7:
			cek(sidik == 0 or sidik == s, "benih sama, peta berbeda")
			sidik = s
	print("GAGAL %d" % gagal if gagal else "LULUS")
	quit(mini(gagal, 1))
