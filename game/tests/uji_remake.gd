extends SceneTree
## Kontrak remake bab 1 sampai 9 (REMAKE.md): urutan misi, tokoh, gambar, syarat dan bendera, rahasia, peta, dan simpanan v2.5 serta v3.3.
## ./run.sh headless -s res://tests/uji_remake.gd [-- --hanya=naskah,peta,simpan] [--peta=embun] [--benih=7]
const URUTAN := [
	["pagi", "napas", "sumur", "atap_bocor", "serigala", "tempa", "jurus", "pasang", "peti_timur", "fondasi", "jubah", "raja", "teratai", "perahu"],
	["berlayar", "penari", "juru_hitung", "tikar_pertama", "arwah", "suluh", "papan_pesanan", "festival", "karam", "inti"],
	["kabut", "duel", "dua_pelamar", "boneka", "tugas_pertama", "makam", "wulung", "ambar"],
	["bara", "pagar", "salju", "jiwa", "liontin", "golem", "obor_di_pantai", "naga", "surat"],
	["gurun", "sengat", "airmata", "topeng_pasir", "terkubur", "cacing", "jalur_garam", "dewa"],
	["puncak", "peti", "prajurit", "surat_tiga_ketua", "hampa", "permaisuri", "janji"],
	["asap", "kapal_dari_timur", "serbuan", "teh", "ketua"],
	["naik", "benang", "titik_api", "jembatan", "abadi", "arga", "pagi_lagi"],
	["papan_nama", "muat_perahu", "seberang", "bibi_sun", "puncak_awan", "penyapu", "atap_pertama", "ranjang", "tiga_orang"],
]
## id -> [type, what atau npc, goal, peta]
const BARU := {
	"atap_bocor": ["sekte", "rintis:dapur", 1, "embun"], "peti_timur": ["tempat", "pantai_timur", 1, "embun"], "juru_hitung": ["talk", "baoshan", 1, "lentera"],
	"tikar_pertama": ["sekte", "rintis:laku", 5, "lentera"], "papan_pesanan": ["sekte", "rintis:pesanan", 1, "lentera"], "dua_pelamar": ["talk", "qiaoqiao", 1, "kabut"],
	"tugas_pertama": ["sekte", "rintis:tugas", 2, "embun"], "pagar": ["sekte", "rintis:gerbang", 1, "embun"], "obor_di_pantai": ["sekte", "rintis:bertahan", 1, "embun"],
	"topeng_pasir": ["sekte", "rintis:menyamar", 1, "pasir"], "jalur_garam": ["sekte", "rintis:karavan", 2, ""], "surat_tiga_ketua": ["sekte", "rintis:sekutu", 2, ""],
	"kapal_dari_timur": ["talk", "wei", 1, "embun"], "titik_api": ["tempat", "tepi_timur", 1, "langit"], "muat_perahu": ["talk", "pedagang", 1, "embun"],
}
const BUKA := {"bangun": "atap_bocor", "dagang": "juru_hitung", "murid": "dua_pelamar", "buru": "makam", "menyamar": "topeng_pasir", "karavan": "jalur_garam", "sekutu": "surat_tiga_ketua"}
const NADI := ["karam", "ambar", "naga", "cacing", "permaisuri", "arga"]
const TOKOH := {"baoshan": ["lentera", "w43"], "fangyu": ["lentera", "embun"], "qiaoqiao": ["kabut", "embun"], "wei": ["embun", "w83"]}
const TEMPAT := {"embun": ["pantai_timur", "rintis_dapur", "rintis_kebun", "rintis_bale", "rintis_gerbang", "dermaga_timur"], "langit": ["tepi_timur"], "pasir": ["kemah_void", "pasar", "papan"], "lentera": ["pasar", "papan"], "kabut": ["pasar", "papan"]}
const RAHASIA := ["Yun Cang", "Heavenly Court", "Qi An", "Cloudrest"]
var gagal := 0
var D: GDScript
var GS: Node
var S: Node
var W: Node
var Art: Node
var log_ := preload("res://tests/tamat.gd").Watch.new()

func cek(ok: bool, s: String) -> bool:
	if not ok:
		gagal += 1
		print("GAGAL ", s)
	return ok
func arg(k: String, def := "") -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--%s=" % k): return a.substr(k.length() + 3)
	return def

func _initialize() -> void:
	OS.add_logger(log_)
	await process_frame
	GS = root.get_node("GS"); S = root.get_node("Sekte"); W = root.get_node("World"); Art = root.get_node("Art")
	D = GS.D
	GS.save_path = "user://uji_bot_remake_%d.json" % OS.get_process_id()
	GS.set_process(false); S.set_process(false)
	var hanya := arg("hanya", "naskah,peta,simpan").split(",")
	if "naskah" in hanya: _urutan(); _naskah(); _gambar(); _pintu()
	if "peta" in hanya: _peta()
	if "simpan" in hanya: _simpan()
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	for m: String in log_.found.slice(0, 12): cek(false, "LOG " + m)
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	OS.remove_logger(log_)
	quit(mini(gagal, 1))

# ---------------------------------------------------------------- naskah
func _urutan() -> void:
	for i in URUTAN.size():
		var ada: Array = D.QUESTS.filter(func(q: Dictionary) -> bool: return q.bab == i + 1).map(func(q: Dictionary) -> String: return q.id)
		cek(ada == URUTAN[i], "urutan bab %d: kurang %s, lebih %s, isinya %s" % [i + 1, URUTAN[i].filter(func(x: String) -> bool: return not x in ada), ada.filter(func(x: String) -> bool: return not x in URUTAN[i]), ada])
	var lama: Dictionary = _contoh("v25").merged(_contoh("v33"))
	for n: String in lama: cek(lama[n].misi == "" or D.misi(lama[n].misi) >= 0, "misi lama hilang: " + lama[n].misi)
	for id: String in BARU:
		if D.misi(id) < 0: continue
		var q: Dictionary = D.QUESTS[D.misi(id)]
		var b: Array = BARU[id]
		cek(q.type == b[0] and (q.npc if b[0] == "talk" else q.what) == b[1] and q.goal == b[2] and (b[3] == "" or q.peta == b[3]), "%s: %s %s x%d di %s, seharusnya %s" % [id, q.type, q.npc if b[0] == "talk" else q.what, q.goal, q.peta, b])
	for t: Array in [[1, 9], [8, 24]]:
		var top := 0
		for q: Dictionary in D.QUESTS: if q.bab <= t[0] and q.type == "stage": top = maxi(top, q.goal)
		cek(top == t[1], "ranah akhir bab %d: %d" % [t[0], top])

var _pasang := {}      # bendera yang pernah dipasang naskah atau kode
func _naskah() -> void:
	var re := RegEx.create_from_string("\"set\": \"(\\w+)\"|bendera\\[\"(\\w+)\"\\] = ")
	for d: String in ["res://logic", "res://ui", "res://actors", "res://core", "res://world"]: _sumber(d, re)
	for q: Dictionary in D.QUESTS:
		for k in ["title", "desc"]: _teks(q.id, q[k], q.bab < 9)
		_baris(q.id, q.done, q.bab < 9)
		for n: String in q.say: _baris(q.id + " say", q.say[n], q.bab < 9)
	for i in 8: _teks("judul", D.BAB[i].JUDUL, true)
	for p: String in D.PETA_SKRIP:
		var c: Dictionary = D.PETA_SKRIP[p].get_script_constant_map()
		for k in ["nama", "judul", "bangun"]: _teks(p, c.INFO.get(k, ""), true)
		_syarat(p, c.INFO.buka)
		for l: Array in c.INFO.lv: _syarat(p, l[0])
		for id: String in c.NPCS:
			var n: Dictionary = c.NPCS[id]
			_teks(id, n.name + " " + n.title, true)
			for k: String in n.get("ada", {}): _syarat(id, n.ada[k])
			for o: Array in n.obrol: _syarat(id, o[0]); _baris(id, o[1], not _nanti(o[0]))
			for k in ["balas", "balas_suka"]: _baris(id, n.get(k, []), true)
		for id: String in c.SIDE:
			var s: Dictionary = D.SIDE[id]
			cek(s.title == c.SIDE[id].title, "%s: kisah %s tertimpa kisah lain dengan id yang sama (%s)" % [p, id, s.title])
			_syarat(id, s.buka)
			_teks(id, s.title + " " + s.desc, not _nanti(s.buka))
			for k in ["tawar", "say", "done"]: _baris(id, s[k], not _nanti(s.buka))
		for id: String in c.get("ITEMS", {}): _teks(id, str(c.ITEMS[id]), true)
	for id: String in D.ITEMS_DASAR: _teks(id, str(D.ITEMS_DASAR[id]), true)

func _sumber(d: String, re: RegEx) -> void:
	for f in DirAccess.get_files_at(d):
		if not f.ends_with(".gd"): continue
		for m in re.search_all(FileAccess.get_file_as_string(d + "/" + f)): _pasang[m.get_string(1) + m.get_string(2)] = true
	for k in DirAccess.get_directories_at(d): _sumber(d + "/" + k, re)

## Syarat yang baru terpenuhi di bab 9 atau sesudahnya boleh menyebut nama yang dirahasiakan.
func _nanti(s: String) -> bool:
	if s == "": return false
	for atau in s.split("|"):
		var x := false
		for b in atau.split("&"):
			var p := b.strip_edges().split(":")
			x = x or p[0] in ["benua", "tamat2", "sekte"] or p[0] in ["misi", "sesudah"] and D.misi(p[1]) >= D.misi("papan_nama")
		if not x: return false
	return true

func _teks(di: String, t: String, rahasia: bool) -> void:
	cek(not "\u2014" in t and not "\u2013" in t, "%s: tanda pisah panjang: %s" % [di, t.left(60)])
	if rahasia: for k: String in RAHASIA: cek(RegEx.create_from_string("\\b%s\\b" % k).search(t) == null, "%s membocorkan %s: %s" % [di, k, t.left(80)])

func _baris(di: String, l: Array, rahasia: bool) -> void:
	for b: Variant in l:
		if b is String: b = {"t": b}
		if b.has("t"): _teks(di, b.t, rahasia)
		var w: String = b.get("w", "")
		if not w in ["", "kau"] and cek(D.NPCS.has(w) or D.ENEMIES.has(w), "%s: penutur %s" % [di, w]): cek(Art.has("wajah_" + w) or Art.has(D.NPCS.get(w, {}).get("art", "npc_" + w)), "%s: %s tidak punya wajah atau gambar badan" % [di, w])
		if b.has("r"): cek(b.r in ["biasa", "senyum", "sedih", "marah", "kaget"], "%s: raut %s" % [di, b.r])
		if b.get("gambar", "") != "": cek(Art.has(b.gambar), "%s: gambar %s tidak ada" % [di, b.gambar])
		if b.has("jika"): _syarat(di, b.jika)
		for k: String in b.get("beri", {}): cek(D.ITEMS.has(k), "%s: memberi %s" % [di, k])
		if b.has("ambil"): cek(D.SIDE.has(b.ambil), "%s: kisah %s" % [di, b.ambil])
		for k in ["isi", "lain", "pilih"]: _baris(di, b.get(k, []), rahasia)

func _syarat(di: String, s: String) -> void:
	for a in s.split("|", false): for b in a.split("&"):
		var p := b.strip_edges().trim_prefix("!").split(":")
		match p[0]:
			"misi", "sesudah", "sebelum": cek(D.misi(p[1]) >= 0, "%s: misi %s tidak ada" % [di, p[1]])
			"hati", "pasangan", "teman", "stage", "": pass
			"peta": cek(D.PETA.has(p[1]), "%s: peta %s" % [di, p[1]])
			"sampingan": cek(D.SIDE.has(p[1]), "%s: kisah %s" % [di, p[1]])
			"dao": cek(GS.dao.cabang().has(p[1]), "%s: cabang %s tidak ada" % [di, p[1]])
			"senjata": cek(D.Senjata.SENJATA.has(p[1]), "%s: senjata %s tidak ada" % [di, p[1]])
			"sekte": S.hitung(":".join(p.slice(1, -1)))      # kunci asing masuk catatan galat
			_: cek(_pasang.has(p[0]) or p[0].begins_with("teman_") or p[0].begins_with("tiba_"), "%s: bendera %s dibaca tetapi tidak pernah dipasang" % [di, p[0]])

func _gambar() -> void:
	for id: String in TOKOH:
		if not cek(D.NPCS.has(id), "tokoh %s belum ada" % id): continue
		for p: String in TOKOH[id]: cek(D.NPCS[id].get("ada", {}).has(p), "%s tidak pernah di %s" % [id, p])
		for a in ["npc_", "wajah_"]: _ukuran(a + id, a + "tetua")
	for q: Dictionary in D.QUESTS: if q.bab <= 9 and q.npc != "": cek(Art.has(D.NPCS.get(q.npc, {}).get("art", "")), "%s: gambar tokoh %s" % [q.id, q.npc])
	for id in ["dapur", "kebun", "bale", "gerbang"]: for lv in 4: cek(Art.has("rintis_%s_%d" % [id, lv]), "gambar rintis_%s_%d tidak ada" % [id, lv])
	for a in ["peta_dunia", "peta_badai"]: if cek(Art.has(a), "gambar %s tidak ada" % a): cek(Art.tex(a).get_size() == Vector2(480, 270), "%s berukuran %s" % [a, Art.tex(a).get_size()])
func _ukuran(a: String, contoh: String) -> void:
	if cek(Art.has(a), "gambar %s tidak ada" % a): cek(Art.tex(a).get_size() == Art.tex(contoh).get_size(), "%s berukuran %s, %s %s" % [a, Art.tex(a).get_size(), contoh, Art.tex(contoh).get_size()])

## Tiap fitur terbuka tepat saat misinya mulai, dan badai menipis satu tingkat tiap nadi.
func _pintu() -> void:
	var R: Variant = S.get("rintis")
	if not cek(R != null and "rintis" in S.URUTAN, "Sekte.rintis belum ada"): return
	GS.new_game("api", 7)
	for f: String in BUKA:
		if D.misi(BUKA[f]) < 0: continue
		GS.quest = D.misi(BUKA[f]) - 1
		cek(not R.terbuka(f), "%s sudah terbuka sebelum %s" % [f, BUKA[f]])
		GS.quest += 1
		cek(R.terbuka(f), "%s belum terbuka saat %s" % [f, BUKA[f]])
	for i in D.misi("papan_nama") + 1:
		GS.quest = i
		var n: int = NADI.filter(func(x: String) -> bool: return D.misi(x) < i).size()
		cek(R.nadi() == n and absf(R.badai() - (1.0 - n / 6.0)) < 0.001, "misi %d: nadi %d badai %.2f, seharusnya %d" % [i, R.nadi(), R.badai(), n])
	for k in ["dapur", "kebun", "bale", "gerbang", "laku", "pesanan", "tugas", "bertahan", "menyamar", "karavan", "sekutu", "nadi"]: cek(R.hitung("rintis:" + k) >= 0, "hitungan rintis:" + k)

# ---------------------------------------------------------------- peta
func _peta() -> void:
	var benih := int(arg("benih", "7"))
	for id: String in D.PETA_SKRIP:
		if arg("peta") != "" and not id in arg("peta").split(","): continue
		GS.new_game("api", benih)
		GS.peta = id
		var t := Time.get_ticks_msec()
		_bangun(id, benih)
		t = Time.get_ticks_msec() - t
		var sidik := _sidik()
		var ruang := _ruang(W.tile(W.spawn))
		var bisa := func(p: Vector2) -> bool:
			for y in range(-3, 4): for x in range(-3, 4): if ruang.has(W.tile(p) + Vector2i(x, y)): return true
			return false
		var tempat: Array = TEMPAT.get(id, []).duplicate()
		for q: Dictionary in D.QUESTS + D.SIDE.values():
			if q.peta != id: continue
			if q.type == "tempat" and not q.what in tempat: tempat.append(q.what)
			if q.type == "kill" and D.ENEMIES[q.what].get("boss", false): cek(W.bos.has(q.what) and (q.what == "naga" or bisa.call(W.bos[q.what])), "%s: bos %s" % [id, q.what])
		for x: String in tempat: if cek(W.tempat.has(x), "%s: tempat %s tidak ada" % [id, x]): cek(bisa.call(W.tempat[x]), "%s: tempat %s tidak terjangkau" % [id, x])
		cek(W.gerbang != Vector2.ZERO and bisa.call(W.gerbang), id + ": gerbang")
		var warga := {}
		for n: Dictionary in W.warga: warga[n.id] = n.pos
		for n: String in D.NPCS:
			if not D.NPCS[n].get("ada", {id: ""} if D.PETA_SKRIP[id].NPCS.has(n) else {}).has(id): continue
			if cek(warga.has(n), "%s: warga %s tidak punya tempat" % [id, n]): cek(bisa.call(warga[n]), "%s: warga %s tidak terjangkau" % [id, n])
		for b in ["dapur", "kebun", "bale", "gerbang"] if id == "embun" else []:
			if not W.tempat.has("rintis_" + b): continue
			var t0: Vector2i = W.tile(W.tempat["rintis_" + b])
			var isi := []
			for y in 4: for x in 5:
				var i: int = (t0.y - y) * W.N + t0.x + x - 2
				if W.cliff[i] or W.solid[i] or W.obj[i] or W.water[i] > 0.05: isi.append([x - 2, -y])
			cek(isi.is_empty(), "tapak %s tidak kosong di %s" % [b, isi])
		_bangun(id, benih)
		cek(_sidik() == sidik, id + ": benih yang sama menghasilkan peta berbeda")
		print("%s benih %d: %d ms, %d tempat, %d warga" % [id, benih, t, W.tempat.size(), warga.size()])

func _bangun(id: String, benih: int) -> void:
	W.reset(); W.peta = id
	load(D.PETA[id].gen).new().generate(benih + 7919 * D.PETA.keys().find(id))
func _sidik() -> int: return hash([W.height, W.ground, W.obj, W.solid, W.tempat, W.warga, W.spawn])

func _ruang(dari: Vector2i) -> Dictionary:
	var g := {dari: true}
	var q: Array[Vector2i] = [dari]
	while not q.is_empty():
		var c: Vector2i = q.pop_back()
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n := c + d
			if g.has(n) or not W.inside(n) or W.solid[n.y * W.N + n.x] > 0 or W.depth_at(W.center(n)) > 1.2: continue
			g[n] = true
			q.append(n)
	return g

# ---------------------------------------------------------------- simpanan lama
func _contoh(v: String) -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string("res://tests/simpanan_%s.json" % v))

func _simpan() -> void:
	var R: Variant = S.get("rintis")
	for v in ["v25", "v33"]:
		var semua := _contoh(v)
		for n: String in semua:
			var d: Dictionary = semua[n]
			FileAccess.open(GS.save_path, FileAccess.WRITE).store_string(JSON.stringify(d))
			if not cek(GS.load_game(), "%s %s tidak bisa dimuat" % [v, n]): continue
			cek((v == "v25" and d.misi == "" or GS.quest == (D.misi(d.misi) if d.misi != "" else D.QUESTS.size())) and GS.stage == d.stage and GS.stones == d.stones, "%s %s: jadi misi %d" % [v, n, GS.quest])
			if R == null: continue
			for id: String in BARU:      # yang sudah lewat dianggap selesai
				if BARU[id][0] == "sekte" and D.misi(id) >= 0 and D.misi(id) < GS.quest: cek(S.hitung(BARU[id][1]) >= BARU[id][2], "%s %s: %s baru %d" % [v, n, BARU[id][1], S.hitung(BARU[id][1])])
			var rusak: Array = S.periksa().filter(func(x: String) -> bool: return x.begins_with("rintis"))
			cek(rusak.is_empty(), "%s %s: %s" % [v, n, rusak])
			if D.misi("penyapu") >= 0 and GS.quest > D.misi("penyapu"):
				var was := [GS.stones, GS.inv.duplicate(), S.kas.isi(), S.murid.jumlah(), S.lapak.nama_dagang()]
				S.terap({"warisan": true})
				cek(was == [GS.stones, GS.inv, S.kas.isi(), S.murid.jumlah(), S.lapak.nama_dagang()], "%s %s: warisan diterima dua kali" % [v, n])
			var foto := JSON.stringify(S.simpan(), "", true, true)
			cek(GS.save_game() and GS.load_game(), "%s %s: tidak bisa disimpan ulang" % [v, n])
			var a: Dictionary = JSON.parse_string(foto)
			var b: Dictionary = JSON.parse_string(JSON.stringify(S.simpan(), "", true, true))
			var beda := a.keys().filter(func(k: String) -> bool: return a[k] != b[k])
			cek(beda.is_empty(), "%s %s: simpan dan muat lagi mengubah %s" % [v, n, beda.map(func(k: String) -> String: return "%s: %s jadi %s" % [k, str(a[k]).left(150), str(b[k]).left(150)])])
		print("%s: %d simpanan" % [v, semua.size()])
