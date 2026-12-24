extends SceneTree
## Menyeberang di titik mana pun di tepi daerah, bukan hanya di jalan: mendaratnya harus di tempat yang tersambung ke gerbang daerah itu.
## Juga: bos dan tempat misi terjangkau jalan kaki. ./run.sh headless -s res://tests/uji_tepi.gd -- --baris=0-3
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const DATANG := 76.0
const N := 256
var gagal := 0
var W: Node
func _initialize() -> void: _jalan.call_deferred()
func cek(ok: bool, s: String) -> void:
	if ok: return
	gagal += 1
	print("GAGAL: ", s)

func _jalan() -> void:
	await process_frame
	W = root.get_node("World")
	var D: GDScript = root.get_node("GS").D
	var baris := PackedStringArray(["0", "6"])
	var benih := 7
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--baris="): baris = a.substr(8).split("-")
		if a.begins_with("--benih="): benih = int(a.substr(8))
	var keluar := {}      # id -> sisi -> [terjangkau, basah] tiap petak tepi
	var masuk := {}       # id -> sisi -> [mendarat kering sampai, mendarat berenang sampai]
	for id: String in Wil.W:
		var s := Wil.sel(id)
		if s.y < int(baris[0]) or s.y > int(baris[1]): continue
		W.reset(); W.peta = id
		load("res://world/gen_benua.gd").new().generate(benih)
		var r := _jangkau()
		keluar[id] = {}
		masuk[id] = {}
		for sisi: String in ["barat", "timur", "utara", "selatan"]:
			var tegak := sisi in ["barat", "timur"]
			var a := 0 if sisi in ["barat", "utara"] else N * 16
			var k0 := [[], []]
			var m := [[], []]
			for k in N:
				var j := k * 16.0 + 8.0
				var pinggir: float = absf(a - 50.0)
				var p := Vector2(pinggir, j) if tegak else Vector2(j, pinggir)
				k0[0].append(r[W.idx(p)] == 1)
				k0[1].append(W.depth_at(p) > W.SHALLOW)
				var q := Vector2(absf(a - DATANG), j) if tegak else Vector2(j, absf(a - DATANG))
				for basah in 2: m[basah].append(_sampai(r, W.lapang(q, basah == 0)))
			keluar[id][sisi] = k0
			masuk[id][sisi] = m
		for b: String in W.bos:
			cek(r[W.idx(W.bos[b])] == 1, "%s: bos %s tak terjangkau" % [id, b])
		for t: String in W.tempat: cek(_sampai(r, W.lapang(W.tempat[t], false)), "%s: tempat %s tak terjangkau" % [id, t])
		await process_frame
	var titik := 0
	for id: String in keluar:
		for s: Array in [["timur", Vector2i.RIGHT, "barat"], ["barat", Vector2i.LEFT, "timur"], ["selatan", Vector2i.DOWN, "utara"], ["utara", Vector2i.UP, "selatan"]]:
			var ke := Wil.di(Wil.sel(id) + s[1])
			if not masuk.has(ke): continue
			var jebak := []
			for k in range(4, N - 4):
				if not keluar[id][s[0]][0][k]: continue
				titik += 1
				if not masuk[ke][s[2]][int(keluar[id][s[0]][1][k])][k]: jebak.append(k)
			cek(jebak.is_empty(), "%s ke %s (%s): terjebak dari petak %s" % [id, ke, s[0], jebak])
	print("daerah %d, titik tepi %d" % [keluar.size(), titik])
	print("GAGAL %d" % gagal if gagal else "LULUS")
	quit(mini(gagal, 1))

## Berdiri di sudut petak pohon (tengahnya saja yang tertutup) dihitung lewat petak sebelahnya.
func _sampai(r: PackedByteArray, p: Vector2) -> bool:
	var i: int = W.idx(p)
	return r[i] == 1 or W.obj[i] != 0 and not W.solid[i] and [1, -1, N, -N].any(func(st: int) -> bool: return r[i + st] == 1)

func _jangkau() -> PackedByteArray:
	var r := PackedByteArray(); r.resize(N * N)
	var q := PackedInt32Array([W.idx(W.spawn)])
	r[q[0]] = 1
	var k := 0
	while k < q.size():
		for st: int in [1, -1, N, -N]:
			var j := q[k] + st
			if r[j] or W.ground[j] == W.G.LAVA or W.blocked(W.center(Vector2i(j & 255, j >> 8))): continue
			r[j] = 1
			q.append(j)
		k += 1
	return r
