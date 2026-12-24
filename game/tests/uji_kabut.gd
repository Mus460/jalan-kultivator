extends SceneTree
## Lembah Kabut di beberapa benih: kota lereng kering, dan semua tempat, warga, jalur orang, serta sudut rahasia tercapai jalan kaki.
## ./run.sh headless -s res://tests/uji_kabut.gd [-- --benih=7,1]
const N := 256
const WAJIB := ["makam_pedang", "telaga", "paviliun", "bengkel", "pilar", "rumpun", "air_terjun", "pasar", "papan", "meja_teh", "kebun_bara", "atas_air_terjun", "pondok_pertapa", "batu_pandang"]
var gagal := 0
var W: Node
func cek(ok: bool, s: String) -> void:
	if not ok:
		gagal += 1
		print("GAGAL ", s)

func _initialize() -> void:
	await process_frame
	W = root.get_node("World")
	var benih := "7,1,42,99999"
	for a in OS.get_cmdline_user_args(): if a.begins_with("--benih="): benih = a.substr(8)
	var sidik := 0
	for b in benih.split(","):
		_bangun(int(b))
		if sidik == 0: sidik = _sidik()
		_periksa("benih " + b)
	_bangun(int(benih.get_slice(",", 0)))
	cek(sidik == _sidik(), "benih yang sama menghasilkan peta berbeda")
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(mini(gagal, 1))

func _bangun(b: int) -> void:
	W.reset()
	W.peta = "kabut"
	load("res://world/gen_kabut.gd").new().generate(b)

func _sidik() -> int: return hash([W.height, W.ground, W.obj, W.solid, W.tempat, W.spawn])

func _periksa(b: String) -> void:
	var r := PackedByteArray(); r.resize(N * N)
	var q := PackedInt32Array([W.idx(W.spawn)])
	r[q[0]] = 1
	var k := 0
	while k < q.size():
		for st: int in [1, -1, N, -N]:
			var j := q[k] + st
			var p: Vector2 = W.center(Vector2i(j & 255, j >> 8))
			if r[j] or W.blocked(p) or W.depth_at(p) > W.DEEP: continue
			r[j] = 1
			q.append(j)
		k += 1
	var dekat := func(p: Vector2) -> bool:
		var c: Vector2i = W.tile(p)
		for y in range(-2, 3): for x in range(-2, 3): if r[(c.y + y) * N + c.x + x]: return true
		return false
	for t: String in WAJIB: cek(W.tempat.has(t) and dekat.call(W.tempat[t]), "%s: tempat %s" % [b, t])
	for t: String in ["bayu_duel", "ambar"]: cek(dekat.call(W.bos.get(t, Vector2.ZERO)), "%s: bos %s" % [b, t])
	for n: Dictionary in W.warga: cek(r[W.idx(n.pos)] == 1, "%s: warga %s" % [b, n.id])
	cek(dekat.call(W.gerbang), b + ": perahu")
	for m: Dictionary in W.keramaian: for p: Vector2 in (m.jalur if m.has("jalur") else [m.titik]): cek(r[W.idx(p)] == 1, "%s: orang terkurung di %s" % [b, W.tile(p)])
	for y in range(166, 209): for x in range(104, 153): cek(W.base_water[y * N + x] <= 0.0, "%s: air di dalam kota %d,%d" % [b, x, y])
	for t: Array in load("res://world/gen_kabut.gd").TANGGA:      # ketiga tangga utuh dan bisa dinaiki
		for y in range(t[2], t[3] + 1): cek(W.ground[y * N + t[0] + 1] == W.G.BRIDGE and r[y * N + t[0] + 1] == 1, "%s: tangga putus di baris %d" % [b, y])
