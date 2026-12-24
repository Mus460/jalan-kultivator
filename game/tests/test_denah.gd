extends SceneTree
## Denah sekte: semua petak yang dijanjikan sah dan terjangkau di tiap benih dan tingkat Main Hall, membangun dari jauh, merapikan, menaikkan semua.
## WAKTU=170 ./run.sh headless -s res://tests/test_denah.gd [-- --benih=7,42]
const D := preload("res://logic/sekte/data/bangunan.gd")
const Denah := preload("res://logic/sekte/data/denah.gd")
const N := 256
var gagal := 0
var W: Node
var S: Node
var B: RefCounted
func cek(ok: bool, t: String) -> void:
	if ok: return
	gagal += 1
	print("GAGAL ", t)
func _init() -> void: _jalan.call_deferred()
func _jalan() -> void:
	await process_frame
	W = root.get_node("World"); S = root.get_node("Sekte")
	root.get_node("GS").save_path = "user://save_uji_denah.json"
	B = S.bangunan
	S.berdiri = true
	_angka()
	var benih := "836111,7,42,1001,31337,555"
	for a in OS.get_cmdline_user_args(): if a.begins_with("--benih="): benih = a.substr(8)
	for b in benih.split(","): _benih(int(b))
	_jauh()
	_rapikan()
	_naik()
	_lama()
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(int(gagal > 0))

func _dunia(benih: int) -> void:
	W.peta = "w63"
	W.reset()
	load("res://world/gen_benua.gd").new().generate(benih)
func _kosong() -> void:
	S.kas.baru()
	B.baru()
	B.s.spawn = [128, 129]
func _taruh(id: String, p: Vector2i, lv: int) -> Dictionary:
	var b := {"no": B.s.no, "id": id, "x": p.x, "y": p.y, "lv": lv, "sisa": 0, "rusak": 0.0, "pindah": false}
	B.s.no += 1
	B.s.b.append(b)
	return b

func _angka() -> void:
	for id: String in D.B:
		var p: Array = Denah.slot(id)
		cek(p.size() == D.B[id][5], "%s: %d petak untuk %d bangunan" % [id, p.size(), D.B[id][5]])
		cek(B.butuh_aula(id, p[0]) <= D.B[id][4], "%s: petak pertamanya menunggu Main Hall %d" % [id, B.butuh_aula(id, p[0])])
		for k in range(1, p.size()): cek(B.butuh_aula(id, p[k]) >= B.butuh_aula(id, p[k - 1]), "%s: petak ke-%d lebih dekat dari sebelumnya" % [id, k + 1])
		cek(B.butuh_aula(id, p[-1]) <= 9, id + ": petak terakhir terlalu jauh")

func _bahan() -> int:
	var n := 0
	for o in W.obj: n += int(W.HARVEST.has(o))
	return n

func _benih(benih: int) -> void:
	_kosong()
	_dunia(benih)
	cek(W.tile(W.spawn) == Denah.PUSAT, "%d: spawn pindah ke %s" % [benih, W.tile(W.spawn)])
	_terjangkau("%d kosong" % benih)
	var bahan := _bahan()
	for L in 11:
		if B.s.b: B.satu(1).lv = maxi(1, L)
		B.call("_lupa")
		for id: String in D.B:
			if D.B[id][4] > L: continue
			while B.s.b.filter(func(b: Dictionary) -> bool: return b.id == id).size() < D.B[id][5]:
				var c: Dictionary = B.letak(id)
				if not c.ok: break
				cek(c.petak in Denah.slot(id), "%d tingkat %d: %s dapat letak di luar denah" % [benih, L, id])
				var t: Dictionary = B.boleh_tempat(id, c.petak)
				cek(t.ok, "%d tingkat %d: %s di %s ditolak: %s" % [benih, L, id, c.petak - Denah.PUSAT, t.why])
				_taruh(id, c.petak, mini(maxi(1, L), D.B[id][3]))
		B.call("_ubah")
		if L == 0: B.satu(1).lv = 1
		if L in [1, 2, 3, 5, 8, 10]: _terjangkau("%d tingkat %d" % [benih, L])
	cek(B.s.b.size() == 122, "%d: hanya %d bangunan berdiri" % [benih, B.s.b.size()])
	cek(_bahan() == bahan, "%d: bahan di alam %d jadi %d" % [benih, bahan, _bahan()])
	cek(B.periksa().is_empty(), "%d: %s" % [benih, B.periksa()])
	var tanah: PackedByteArray = W.ground.duplicate()
	B.pasang()
	cek(tanah == W.ground, "%d: dipasang dua kali hasilnya beda" % benih)
	_dunia(benih)      # pulang dari daerah lain: dunia dibuat ulang dengan lahan penuh
	_terjangkau("%d dibuat ulang" % benih)
	cek(absi(_bahan() - bahan) < 40, "%d: bahan sesudah pulang %d, dulu %d" % [benih, _bahan(), bahan])

## Semua pintu, keempat sisi peta, tokoh, dan tempat terjangkau, dan tidak ada petak lahan yang jadi kurungan.
func _terjangkau(apa: String) -> void:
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
	for b: Dictionary in B.s.b:
		var t := Vector2i(b.x + D.B[b.id][2][0] / 2, b.y + D.B[b.id][2][1])
		cek(r[t.y * N + t.x] == 1, "%s: pintu %s di %s tertutup" % [apa, b.id, t - Denah.PUSAT])
	cek(W.masuk.size() == 4, apa + ": sisi peta kurang")
	for s: String in W.masuk: cek(r[W.idx(W.masuk[s])] == 1, "%s: jalan %s terputus" % [apa, s])
	for w: Dictionary in W.warga: cek(r[W.idx(w.pos)] == 1, "%s: %s terkurung" % [apa, w.id])
	for t: String in W.tempat: cek(r[W.idx(W.tempat[t])] == 1, "%s: tempat %s tertutup" % [apa, t])
	for p: Vector2 in W.crystals: cek([1, -1, N, -N].any(func(st: int) -> bool: return r[W.idx(p) + st] == 1), apa + ": urat roh terkurung")
	var kurung := 0
	for y in range(-88, 89): for x in range(-88, 89):
		var i := (129 + y) * N + 128 + x
		if x * x + y * y < 7744 and not r[i] and not W.blocked(W.center(Vector2i(128 + x, 129 + y))) and [1, -1, N, -N].any(func(st: int) -> bool: return not W.blocked(W.center(Vector2i((i + st) & 255, (i + st) >> 8)))): kurung += 1
	cek(kurung == 0, "%s: %d petak terkurung" % [apa, kurung])

func _kaya() -> void:
	S.kas.s.isi = 900000000
	for k in ["kayu", "batu", "ore", "giok", "kertas", "herb", "sutra", "daging", "formasi"]: S.kas.s.gudang[k] = 900000

## Dari daerah lain, tanpa peta rumah: hasilnya sama dengan di rumah.
func _jauh() -> void:
	_kosong(); _kaya()
	W.peta = "w62"
	cek(B.bangun("aula") and Vector2i(B.s.b[0].x, B.s.b[0].y) == Denah.slot("aula")[0], "Main Hall tidak bisa dibangun dari jauh")
	cek(not B.boleh("asrama").ok, "asrama mendahului Main Hall")
	B.harian(1)
	for k in 2: cek(B.bangun("asrama"), "asrama ke-%d dari jauh: %s" % [k + 1, B.boleh("asrama").why])
	cek(B.boleh("asrama").why == "Petak berikutnya butuh Main Hall tingkat 2", "alasan asrama ke-3: " + B.boleh("asrama").why)
	var kas: int = S.kas.isi()
	cek(not B.bangun("asrama") and S.kas.isi() == kas, "asrama tanpa petak tetap dibayar")
	_taruh("taman", Denah.slot("sawah")[0] + Vector2i(2, 1), 1)      # petak sawah tertimpa
	cek(not B.boleh("sawah").ok, "dari jauh petak yang tertimpa tetap dipakai")
	W.peta = "w63"
	_dunia(7)
	var c: Dictionary = B.boleh("sawah")
	cek(c.ok and not c.petak in Denah.slot("sawah") and B.boleh_tempat("sawah", c.petak).ok, "di rumah tidak dicarikan tempat rapi: " + str(c))
	cek(B.bangun("sawah") and B.periksa().is_empty(), "sawah pengganti: " + str(B.periksa()))

func _rapikan() -> void:
	_kosong(); _kaya()
	_dunia(42)
	_taruh("aula", Vector2i(140, 140), 3)
	B.call("_ubah")
	var acak := RandomNumberGenerator.new(); acak.seed = 5
	for id: String in ["asrama", "asrama", "asrama", "asrama", "asrama", "asrama", "asrama", "sawah", "sawah", "pasar", "dapur", "menara", "tembok", "dermaga", "alkimia", "kolam"]:
		for z in 400:
			var p := Denah.PUSAT + Vector2i(acak.randi_range(-40, 40), acak.randi_range(-40, 40))
			if B.boleh_tempat(id, p).ok: _taruh(id, p, 1 + z % 3); break
	B.call("_ubah")
	B.satu(2).rusak = 0.4
	B.satu(3).sisa = 2
	B.s.antre.append(3)
	var rincian := func() -> Array: return B.s.b.map(func(b: Dictionary) -> Array: return [b.no, b.id, b.lv, b.sisa, b.rusak, b.pindah])
	var dulu: Array = rincian.call()
	var hasil: float = B.efek("hasil:beras") + B.efek("tempat") + B.efek("bertahan")
	var kas: Dictionary = S.kas.s.duplicate(true)
	cek(B.rapikan(), "tidak bisa dirapikan: " + B.rencana_rapi().why)
	cek(dulu == rincian.call() and B.s.antre == [3] and str(kas) == str(S.kas.s), "merapikan mengubah selain letak")
	cek(is_equal_approx(hasil, B.efek("hasil:beras") + B.efek("tempat") + B.efek("bertahan")), "hasil berubah selama dirapikan")
	cek(B.periksa().is_empty(), "sesudah rapi: " + str(B.periksa()))
	var luar: Array = B.s.b.filter(func(b: Dictionary) -> bool: return not Vector2i(b.x, b.y) in Denah.slot(b.id)).map(func(b: Dictionary) -> String: return b.id)
	cek(luar.size() == 2 and luar.all(func(id: String) -> bool: return id == "asrama" ), "di luar denah hanya asrama yang petaknya menunggu lahan: " + str(luar))
	for a: Dictionary in B.s.b: for b: Dictionary in B.s.b: if a.no < b.no: cek(not Denah.tapak(a.id, Vector2i(a.x, a.y)).grow(1).intersects(Denah.tapak(b.id, Vector2i(b.x, b.y))), "%s rapat dengan %s" % [a.id, b.id])
	_terjangkau("rapi")
	var lahan := func() -> int: return W.buildings.filter(func(b: Dictionary) -> bool: return b.art == "b_s_lahan").size()
	cek(lahan.call() > 5 and W.gerbang != Vector2.ZERO, "perancah tidak terlihat, atau perahu kehilangan dermaganya")
	B.harian(1)
	cek(lahan.call() == 0 and B.s.rapi.is_empty(), "besoknya masih perancah")
	cek(not B.rencana_rapi().ok, "dirapikan dua kali: " + str(B.rencana_rapi().petak))

func _naik() -> void:
	_kosong()
	for x: Array in [["aula", 3], ["asrama", 1], ["gudang", 1], ["dapur", 2], ["klinik", 3], ["kedai_teh", 1]]: _taruh(x[0], Denah.slot(x[0])[0], x[1])
	B.call("_lupa")
	var au := D.biaya("aula", 4)
	S.kas.s.isi = au.stone + 3000
	S.kas.s.gudang = {"kayu": au.kayu + 100, "batu": au.batu + 60, "herb": 50}
	var r: Dictionary = B.rencana_naik()
	cek(not r.no.is_empty() and not 1 in r.no and not 5 in r.no, "yang ikut naik: " + str(r.no))      # Main Hall tidak ikut, Klinik setingkat Main Hall
	cek(B.satu(r.no[0]).id == "gudang", "bukan mulai dari yang termurah: " + B.satu(r.no[0]).id)
	var kas: int = S.kas.isi()
	cek(B.naik_semua() == r.no.size() and S.kas.isi() == kas - r.biaya.stone, "bayarannya tidak sama dengan yang ditulis")
	cek(S.kas.cukup(au).ok, "bahan Main Hall ikut terpakai")
	cek(B.s.antre == r.no and B.naik_semua() == B.rencana_naik().no.size() and B.periksa().is_empty(), "antreannya kacau")
	_kosong()
	for x: Array in [["aula", 3], ["asrama", 1]]: _taruh(x[0], Denah.slot(x[0])[0], x[1])
	S.kas.s.isi = 900; S.kas.s.gudang = {"kayu": 60, "batu": 20}
	B.call("_lupa")
	cek(B.rencana_naik().no.is_empty() and B.rencana_naik(false).no == [2], "bahan Main Hall hanya dipakai bila pemain setuju")

## Simpanan v3.0 belum punya "rapi"; bangunan di luar denah tetap di tempatnya.
func _lama() -> void:
	_kosong()
	_taruh("aula", Vector2i(140, 140), 2)
	var d: Dictionary = B.s.duplicate(true)
	d.erase("rapi")
	B.muat(S.bulat(JSON.parse_string(JSON.stringify(d))))
	cek(B.s.rapi == [] and B.satu(1).x == 140 and B.lv("aula") == 2 and B.periksa().is_empty(), "simpanan lama berubah: " + str(B.s))
	cek(B.rapikan(), "simpanan lama tidak bisa dirapikan")
	B.muat(S.bulat(JSON.parse_string(JSON.stringify(B.s))))
	cek(B.s.rapi == [1] and B.periksa().is_empty(), "perancahnya hilang sesudah dimuat")
