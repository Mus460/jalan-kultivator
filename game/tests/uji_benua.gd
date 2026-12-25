extends SceneTree
## Semua 63 daerah: waktu, keterjangkauan dari tiap sisi, batas cocok dengan tetangga, situs, tempat, warga.
## Penuh kira-kira 2 menit; di laptop lemah jalankan dua baris sekali jalan: --baris=0-1, 1-2, ... 5-6 (batas antarbaris ikut terperiksa).
## ./run.sh headless -s res://tests/uji_benua.gd [-- --only=w33,w63 | --baris=0-1] [--benih=7] [--out=C:/folder] [--rinci]
const N := 256
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Denah := preload("res://logic/sekte/data/denah.gd")
var W: Node
var gagal := 0
var kota := {}      # id -> petak jalan di sekitar alun-alunnya
var tepi := {}      # id -> {sisi: [tinggi, air, tanah, jalan, terjangkau]}
func _init() -> void: _jalan.call_deferred()
func cek(ok: bool, s: String) -> void:
	if not ok:
		gagal += 1
		print("GAGAL: ", s)

func _arg(k: String, d := "") -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--%s=" % k): return a.substr(k.length() + 3)
	return d

func _jalan() -> void:
	await process_frame
	W = root.get_node("World")
	var hanya := _arg("only")
	var baris := _arg("baris", "0-6")
	var benih := int(_arg("benih", "7"))
	var out := _arg("out")
	var lama := 0
	var patah := 0.0
	for id: String in Wil.W:
		if hanya != "" and not id in hanya.split(","): continue
		if Wil.sel(id).y < int(baris.get_slice("-", 0)) or Wil.sel(id).y > int(baris.get_slice("-", 1)): continue
		W.reset()
		W.peta = id
		var t := Time.get_ticks_msec()
		load("res://world/gen_benua.gd").new().generate(benih)
		t = Time.get_ticks_msec() - t
		lama = maxi(lama, t)
		cek(t < 4000, "%s: %d ms" % [id, t])
		_periksa(id, t)
		if out != "": _peta().save_png("%s/%s.png" % [out, id])
	for id: String in tepi:      # garis batas dilihat dari kedua sisi
		for s: Array in [["timur", Vector2i.RIGHT, "barat"], ["selatan", Vector2i.DOWN, "utara"]]:
			var b := Wil.di(Wil.sel(id) + s[1])
			if not tepi.has(b): continue
			var x: Array = tepi[id][s[0]]
			var y: Array = tepi[b][s[2]]
			var beda := 0.0      # rata-rata beda tinggi melintasi batas, dibanding lereng biasa satu petak di kedua sisinya
			var lereng_x := 0.0
			var lereng_y := 0.0
			var air := 0
			var jalan := 0
			for k in N:
				beda += absf(x[0][k] - y[0][k]) / N
				lereng_x += absf(x[0][k] - x[4][k]) / N
				lereng_y += absf(y[0][k] - y[4][k]) / N
				if (x[1][k] > 0.1) != (y[1][k] > 0.1): air += 1
				if (x[2][k] == W.G.PATH) != (y[2][k] == W.G.PATH): jalan += 1
			patah = maxf(patah, beda / maxf(0.15, maxf(lereng_x, lereng_y)))
			cek(beda < 0.1 + 1.5 * maxf(lereng_x, lereng_y), "%s-%s: tinggi melompat %.2f m, lereng biasa %.2f dan %.2f" % [id, b, beda, lereng_x, lereng_y])
			cek(air <= 6, "%s-%s: air berbeda di %d petak" % [id, b, air])
			cek(jalan <= 1 and x[2].count(W.G.PATH) >= 3, "%s-%s: jalan tidak sambung (%d)" % [id, b, jalan])
	for a: String in kota: for b: String in kota:      # tidak ada dua kota yang sejalan
		if a >= b: continue
		var sama := 0
		for p: Vector2i in kota[a]: sama += int(kota[b].has(p))
		var mirip: float = float(sama) / (kota[a].size() + kota[b].size() - sama)
		cek(mirip < 0.55, "%s-%s: tata kotanya kembar (%.0f%%)" % [a, b, mirip * 100.0])
	print("terlama %d ms, lompatan batas terbesar %.2f x lereng biasa" % [lama, patah])
	print("GAGAL %d" % gagal if gagal else "LULUS")
	quit(mini(gagal, 1))

func _periksa(id: String, ms: int) -> void:
	var r := _jangkau()
	var bisa := func(p: Vector2) -> bool: return r[W.idx(p)] == 1
	var darat := 0
	var sampai := 0
	var naik := 0
	var hit := {}
	for i in N * N:
		hit[W.ground[i]] = hit.get(W.ground[i], 0) + 1
		if W.base_water[i] > 0.0:
			for st: int in [1, -1, N, -N]:
				var j := i + st
				if j >= 0 and j < N * N and W.base_water[j] <= 0.0 and W.height[i] + W.base_water[i] > W.height[j] + 0.02: naik += 1
			continue
		if W.cliff[i] or W.solid[i] or W.obj[i] or W.ground[i] == W.G.LAVA or (i & 255) < 3 or (i & 255) > N - 4 or i < 3 * N or i > N * N - 3 * N: continue
		darat += 1
		sampai += r[i]
	cek(sampai > darat * 0.97, "%s: darat terjangkau %d dari %d" % [id, sampai, darat])
	cek(naik < 40, "%s: air lebih tinggi dari tepinya di %d sisi" % [id, naik])
	cek(not W.blocked(W.spawn) and W.depth_at(W.spawn) <= 0.0, id + ": spawn")
	tepi[id] = {}
	for s: Array in [["barat", 0, N], ["timur", N - 1, N], ["utara", 0, 1], ["selatan", N * (N - 1), 1]]:
		var a := [[], [], [], 0, []]
		var dalam: int = {"barat": 3, "timur": -3, "utara": 3 * N, "selatan": -3 * N}[s[0]]
		for k in N:
			var i: int = s[1] + k * s[2]
			a[0].append(W.height[i]); a[1].append(W.base_water[i]); a[2].append(W.ground[i])
			a[4].append(W.height[i + dalam / 3])
			a[3] += r[i + dalam] if k > 3 and k < N - 4 else 0
		tepi[id][s[0]] = a
		var b := Wil.di(Wil.sel(id) + {"barat": Vector2i.LEFT, "timur": Vector2i.RIGHT, "utara": Vector2i.UP, "selatan": Vector2i.DOWN}[s[0]])
		if b == "": cek(a[1].min() > 0.7, "%s: tepi %s harus laut" % [id, s[0]])
		else:
			cek(W.masuk.has(s[0]) and bisa.call(W.masuk[s[0]]), "%s: jalan masuk %s" % [id, s[0]])
			cek(a[3] > 90, "%s: tepi %s hanya terbuka %d petak" % [id, s[0], a[3]])
	var jenis := {}
	for t: Dictionary in W.situs:
		jenis[t.jenis + (":" + t.faksi if t.jenis == "markas" else "")] = true
		cek(bisa.call(W.center(_dekat(r, W.tile(t.pusat), 4))) , "%s: %s tidak terjangkau" % [id, t.jenis])
	for z: String in Wil.situs(id): cek(jenis.has(z) or z.begins_with("markas:") and W.tempat.has("markas_" + z.get_slice(":", 1)), "%s: situs %s tidak ada" % [id, z])
	for k: String in W.tempat: cek(bisa.call(W.tempat[k]), "%s: tempat %s" % [id, k])
	for k: String in {"w82": ["gua_kabut"], "w16": ["sumur_bulan"], "w36": ["altar_air"]}.get(id, []): cek(W.tempat.has(k), "%s: tempat %s tidak ada" % [id, k])
	for k: String in W.bos: cek(bisa.call(W.bos[k]), "%s: bos %s" % [id, k])
	var D: Variant = load("res://logic/data.gd")
	for q: Dictionary in D.QUESTS + D.SIDE.values():
		if q.peta != id: continue
		if q.type == "tempat": cek(W.tempat.has(q.what), "%s: tempat %s tidak ada" % [id, q.what])
		if q.type == "kill" and D.ENEMIES.get(q.what, {}).get("boss", false): cek(W.bos.has(q.what), "%s: bos %s tidak ada" % [id, q.what])
	for n: String in D.NPCS: if D.NPCS[n].get("ada", {}).has(id): cek(W.warga.any(func(w: Dictionary) -> bool: return w.id == n), "%s: warga %s tidak ada" % [id, n])
	for w: Dictionary in W.warga: cek(bisa.call(w.pos), "%s: warga %s terkurung" % [id, w.id])
	cek(W.crystals.size() >= 4, "%s: urat roh %d" % [id, W.crystals.size()])
	cek(W.keramaian.size() >= 2, id + ": keramaian")
	var macet := 0
	for k: Dictionary in W.keramaian:
		for p: Vector2 in (k.jalur if k.has("jalur") else [k.titik]): macet += int(not bisa.call(p))
	cek(macet == 0, "%s: %d titik keramaian terkurung" % [id, macet])
	cek(W.medan.has("pusat") and not W.medan.serang.is_empty() and W.medan.serang.all(bisa) and W.medan.bertahan.all(func(p: Vector2) -> bool: return bisa.call(W.center(_dekat(r, W.tile(p), 2)))), id + ": medan pertempuran")
	if id == Wil.RUMAH:
		var rusak := 0
		for y in range(-85, 86): for x in range(-85, 86):
			var i := (128 + y) * N + 128 + x
			if x * x + y * y < 85 * 85: rusak += int(W.cliff[i] > 0 or W.base_water[i] > 0.0)
		cek(rusak == 0, "lahan sekte tidak rata di %d petak" % rusak)
		_puing()
	for t: Dictionary in W.situs: if t.jenis in ["kota", "ibukota"]:
		var j := {}
		var c: Vector2i = W.tile(t.pusat)
		for y in range(-24, 25): for x in range(-32, 33): if W.ground[(c.y + y) * N + c.x + x] == W.G.PATH: j[Vector2i(x, y)] = true
		kota[id] = j
	if "--rinci" in OS.get_cmdline_user_args(): print("%s %s: %d ms, bangunan %d, darat %d (%.1f%%), tanah %s, situs %s" % [id, Wil.nama(id), ms, W.buildings.size(), darat, 100.0 * sampai / darat, hit, jenis.keys()])

## Reruntuhan awal ada, menghalangi langkah, tidak menghalangi pembangunan, dan hilang begitu ditimpa.
func _puing() -> void:
	var S: Node = root.get_node("Sekte")
	var B: Object = S.bangunan
	var puing: Array = W.buildings.filter(func(b: Dictionary) -> bool: return b.has("puing"))
	cek(puing.size() >= 12, "puing di lahan hanya %d" % puing.size())
	var aula: Dictionary = {}
	for b: Dictionary in puing:
		cek(W.blocked(W.center(b.puing.get_center())), "puing %s tembus dilewati" % b.art)
		if b.art == "b_k_aula_runtuh": aula = b
	if aula.is_empty(): cek(false, "balairung runtuh tidak ada"); return
	var sp: Vector2i = W.tile(W.spawn)
	S.berdiri = true
	B.s.b.clear(); B.s.spawn = [sp.x, sp.y]
	var p: Vector2i = aula.puing.position
	cek(B.boleh_tempat("aula", p).ok, "Main Hall tidak boleh di atas balairung runtuh: %s" % str(B.boleh_tempat("aula", p)))
	B.s.b.append({"no": 1, "id": "aula", "x": p.x, "y": p.y, "lv": 1, "sisa": 0, "rusak": 0.0, "pindah": false})
	B.call("_ubah")
	cek(W.buildings.filter(func(b: Dictionary) -> bool: return b.has("puing")).size() in range(8, puing.size()) and not W.buildings.has(aula), "puing yang tertimpa hilang, sebagian besar yang lain tetap ada")
	for t: Vector2i in Denah.susun().jalan: if Denah.jauh(t) > 8.6 and Denah.jauh(t) <= B.jari(): cek(W.obj[t.y * N + t.x] != W.O.PUING, "puing menutup jalan sekte di %s" % t)
	var sisa := 0
	for y in range(aula.puing.position.y, aula.puing.end.y): for x in range(aula.puing.position.x, aula.puing.end.x): sisa += int(W.obj[y * N + x] == W.O.PUING)
	cek(sisa == 0, "sisa puing tak terlihat di %d petak" % sisa)

func _dekat(r: PackedByteArray, t: Vector2i, n: int) -> Vector2i:
	for y in range(-n, n + 1): for x in range(-n, n + 1): if r[(t.y + y) * N + t.x + x]: return t + Vector2i(x, y)
	return t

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

func _peta() -> Image:
	var pal := [Color("e3cf94"), Color("7fb554"), Color("4a8542"), Color("eef4fa"), Color("8f8f98"), Color("5a4c50"), Color("cbb089"), Color("2f6fae"), Color("332a26"), Color("9a5a2c"), Color("ff6a1c"), Color("9bbf4e")]
	var im := Image.create(N * 2, N * 2, false, Image.FORMAT_RGB8)
	for y in N:
		for x in N:
			var i := y * N + x
			var c: Color = pal[W.ground[i]]
			var w: float = W.base_water[i]
			if w > 0.0 and W.ground[i] != W.G.BRIDGE: c = Color("6cc3d8").lerp(Color("174a86"), clampf(w / 2.5, 0, 1)) if W.ice[i] <= 0.0 else Color("cdeefa")
			else: c = c.darkened(clampf(0.25 - W.height[i] * 0.025, 0.0, 0.3))
			if W.obj[i] in W.TREES: c = c.darkened(0.35)
			if W.cliff[i]: c = Color("4b3a35")
			if W.solid[i]: c = Color("a02c2c")
			im.fill_rect(Rect2i(x * 2, y * 2, 2, 2), c)
	for p: Vector2 in W.crystals: im.fill_rect(Rect2i(Vector2i(p / 8.0) - Vector2i(2, 2), Vector2i(5, 5)), Color("4dfff0"))
	for p: Vector2 in W.bos.values(): im.fill_rect(Rect2i(Vector2i(p / 8.0) - Vector2i(3, 3), Vector2i(7, 7)), Color.MAGENTA)
	for w: Dictionary in W.warga: im.fill_rect(Rect2i(Vector2i(w.pos / 8.0) - Vector2i(1, 1), Vector2i(3, 3)), Color.YELLOW)
	return im
