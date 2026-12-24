extends SceneTree
## Nine Snows Peak di banyak benih: semua tempat, tokoh, dan sarang bos tercapai jalan kaki tanpa berenang, dan benih yang sama menghasilkan peta yang sama.
## ./run.sh headless -s res://tests/uji_puncak.gd
const N := 256
var gagal := 0
func _initialize() -> void: _jalan.call_deferred()
func _jalan() -> void:
	await process_frame
	var W: Node = root.get_node("World")
	var Gen: GDScript = load("res://world/gen_puncak.gd")
	var isi := []
	for benih: int in [7, 1, 42, 1234, 99999, 7]:
		W.reset(); W.peta = "puncak"
		var t := Time.get_ticks_msec()
		Gen.new().generate(benih + 7919 * 4)
		print("benih %d: %d ms, %d bangunan" % [benih, Time.get_ticks_msec() - t, W.buildings.size()])
		var r := PackedByteArray(); r.resize(N * N)
		var q := PackedInt32Array([W.idx(W.spawn)])
		r[q[0]] = 1
		var k := 0
		while k < q.size():
			for st: int in [1, -1, N, -N]:
				var j := q[k] + st
				if r[j] or W.blocked(W.center(Vector2i(j & 255, j >> 8))) or W.depth_at(W.center(Vector2i(j & 255, j >> 8))) > W.SHALLOW: continue
				r[j] = 1
				q.append(j)
			k += 1
		var titik: Dictionary = W.tempat.merged(W.bos)
		titik["gerbang"] = W.gerbang
		for n: Dictionary in W.warga: titik[n.id] = n.pos
		for g: Vector2 in W.situs[-1].gerbang: titik["gerbang dusun %s" % g] = g
		for id: String in titik: if not r[W.idx(titik[id])]: gagal += 1; print("GAGAL benih %d: %s di %s tak terjangkau" % [benih, id, W.tile(titik[id])])
		for v: Vector2 in W.crystals.slice(0, 6):      # sisanya urat liar, boleh dicapai sambil berenang
			var i: int = W.idx(v)
			if not (r[i + 1] or r[i - 1] or r[i + N] or r[i - N]): gagal += 1; print("GAGAL benih %d: urat roh di %s" % [benih, W.tile(v)])
		if benih == 7:
			if isi.is_empty(): isi = [W.height, W.obj, W.ground, W.solid]
			elif isi != [W.height, W.obj, W.ground, W.solid]: gagal += 1; print("GAGAL peta tidak tetap")
	print("GAGAL %d" % gagal if gagal else "LULUS")
	quit(mini(gagal, 1))
