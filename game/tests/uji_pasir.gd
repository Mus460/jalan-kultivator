extends SceneTree
## Gurun: semua tempat, warga, dan urat roh terjangkau jalan kaki di kedua cermin; tempat aman dan sudut rahasia utuh; benih sama = peta sama.
## ./run.sh headless -s res://tests/uji_pasir.gd [-- --benih=7,8]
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
	var benih := PackedStringArray(["7", "8", "42", "1235", "777776"])
	for a in OS.get_cmdline_user_args(): if a.begins_with("--benih="): benih = a.substr(8).split(",")
	for b in benih:
		var t := Time.get_ticks_msec()
		_bangun(W, int(b))
		t = Time.get_ticks_msec() - t
		var r := _jangkau(W)
		for k: String in ["gerbang_kubur", "kapal", "suar", "pasar", "papan", "kemah_void", "garam", "telaga_karang", "batu_anak", "ruang_jaga", "sarang_elang", "oase_kecil"]:
			cek(W.tempat.has(k) and r[W.idx(W.tempat[k])] == 1, "benih %s: tempat %s" % [b, k])
		for n: Dictionary in W.warga: cek(r[W.idx(n.pos)] == 1, "benih %s: warga %s" % [b, n.id])
		cek(r[W.idx(W.gerbang)] == 1 and W.gerbang.distance_to(W.spawn) < 320.0, "benih %s: perahu" % b)
		cek(r[W.idx(W.bos.cacing)] == 1 and not W.aman(W.bos.cacing), "benih %s: sarang cacing" % b)
		for c: Vector2 in W.crystals: cek([1, -1, N, -N].any(func(st: int) -> bool: return r[W.idx(c) + st] == 1), "benih %s: kristal %s" % [b, W.tile(c)])
		for k: Dictionary in W.keramaian: if k.has("titik"): cek(r[W.idx(k.titik)] == 1, "benih %s: orang berdiri di %s" % [b, W.tile(k.titik)])
		cek(W.aman(W.tempat.pasar) and W.aman(W.tempat.papan), "benih %s: pasar tidak aman" % b)
		var batu := 0
		var lapak: int = W.buildings.filter(func(q: Dictionary) -> bool: return q.art.begins_with("b_k_lapak")).size()
		var p: Vector2i = W.tile(W.tempat.batu_anak) + Vector2i(7 if int(b) % 2 else -7, -7)
		for y in range(-6, 7): for x in range(-6, 7): batu += int(W.obj[(p.y + y) * N + p.x + x] == W.O.ROCK)
		cek(batu == 41, "benih %s: batu anak %d" % [b, batu])
		cek(lapak >= 10, "benih %s: lapak %d" % [b, lapak])
		print("benih %s: %d ms, %d bangunan, %d lapak" % [b, t, W.buildings.size(), lapak])
	var a: Array = [W.height, W.obj, W.ground, W.solid, W.buildings.duplicate(true), W.keramaian.duplicate(true)]
	_bangun(W, int(benih[-1]))
	cek(a == [W.height, W.obj, W.ground, W.solid, W.buildings, W.keramaian], "benih sama, peta berbeda")
	print("GAGAL %d" % gagal if gagal else "LULUS")
	quit(mini(gagal, 1))

func _bangun(W: Node, b: int) -> void:
	W.reset(); W.peta = "pasir"
	load("res://world/gen_pasir.gd").new().generate(b)

func _jangkau(W: Node) -> PackedByteArray:
	var r := PackedByteArray(); r.resize(N * N)
	var q := PackedInt32Array([W.idx(W.spawn)])
	r[q[0]] = 1
	var k := 0
	while k < q.size():
		for st: int in [1, -1, N, -N]:
			var j := q[k] + st
			if r[j] or W.blocked(W.center(Vector2i(j & 255, j >> 8))): continue
			r[j] = 1
			q.append(j)
		k += 1
	return r
