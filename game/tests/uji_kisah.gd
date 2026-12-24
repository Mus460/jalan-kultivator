extends SceneTree
## Naskah benua: tokoh, letak, kisah sampingan, dan hadiahnya. ./run.sh headless -s res://tests/uji_kisah.gd
var Tokoh: GDScript
const Wajib := ["gutao", "xiaoman", "heshi", "yuze", "qian7", "bibisun", "lian", "shuo", "zhaoheng", "kun", "fugui", "wuming", "yanzhuo", "lingxiao", "yuncang",
	"jianwuchen", "huomei", "tieshan", "manqiu", "miaoyin", "leiyin", "xinglan", "hanyuxi", "shalang", "liusan", "fengbaobao", "hebairong", "ou", "luheizi", "shidadan"]
var gagal := 0
var menunggu := {}
var D: GDScript
var GS: Node
func _init() -> void: _jalan.call_deferred()
func cek(ok: bool, s: String) -> void:
	if not ok:
		gagal += 1
		print("GAGAL ", s)

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS")
	D = load("res://logic/data.gd")
	Tokoh = load("res://logic/peta/benua_tokoh.gd")
	GS.save_path = "user://save_uji_kisah.json"
	GS.new_game("api", 7)
	var Wil: GDScript = D.Wil
	for id: String in Wajib: cek(D.NPCS.has(id) and not D.NPCS[id].ada.is_empty(), "tokoh " + id)
	for id: String in Tokoh.NPCS:
		var n: Dictionary = D.NPCS[id]
		cek(n.role in ["cerita", "toko", "racik", "jurus"] and n.name != "" and n.art != "", "npc " + id)
		for k: String in n.ada: cek(D.PETA.has(k), "%s ada di %s" % [id, k]); _syarat(id, n.ada[k])
		cek(n.obrol[0][0] == "", id + " tidak punya obrolan dasar")
		for o: Array in n.obrol: _syarat(id, o[0]); _baris(id, o[1])
		for k in ["balas", "balas_suka"]: _baris(id, n.get(k, []))
		for k in n.get("suka", {}): cek(D.ITEMS.has(k) or k == "air_mata", "%s suka %s" % [id, k])
	for w: String in Wil.W:
		if Wil.kota(w): for r in ["toko", "racik", "jurus"]: cek(D.NPCS.has("%s_%s" % [w, r]), "kota %s tanpa %s" % [w, r])

	# kisah
	var per := {}
	var jumlah := 0
	for f in ["benua_kisah", "benua_kisah2"]:
		var side: Dictionary = load("res://logic/peta/%s.gd" % f).get_script_constant_map().SIDE
		for id: String in side:
			jumlah += 1
			_kisah(id, D.SIDE[id], Wil)
			var prov: String = Wil.provinsi(D.SIDE[id].peta)
			per[prov] = per.get(prov, 0) + 1
	cek(jumlah >= 36, "hanya %d kisah" % jumlah)
	for p: String in Wil.PROVINSI: cek(per.get(p, 0) >= 3, "provinsi %s hanya %d kisah" % [p, per.get(p, 0)])
	print("%d tokoh dan warga, %d kisah %s" % [Tokoh.NPCS.size(), jumlah, per])
	if not menunggu.is_empty(): print("menunggu misi yang belum ditulis: ", " ".join(menunggu.keys()))
	print("GAGAL %d" % gagal if gagal else "LULUS")
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	quit(mini(gagal, 1))

func _kisah(id: String, s: Dictionary, Wil: GDScript) -> void:
	cek(s.type in ["kill", "collect", "tempat"] and s.title != "" and s.desc != "", id + ": bentuk")
	for x: String in [s.dari, s.npc]: cek(D.NPCS.has(x), "%s: npc %s" % [id, x])
	if not D.NPCS.has(s.dari) or not D.NPCS.has(s.npc) or not Wil.ada(s.peta): cek(false, id + ": acuan rusak"); return
	cek(D.NPCS[s.npc].ada.has(s.lapor), "%s: %s tidak pernah di %s" % [id, s.npc, s.lapor])
	_syarat(id, s.buka)
	for b in [s.tawar, s.say, s.done]: cek(not b.is_empty(), id + ": adegan kosong"); _baris(id, b)
	match s.type:
		"kill": cek(D.ENEMIES.has(s.what) and D.spawn_di(s.peta).values().any(func(t: Dictionary) -> bool: return t.has(s.what)), "%s: %s tidak hidup di %s" % [id, s.what, s.peta])
		"collect": cek(D.ITEMS.has(s.what), id + ": barang " + s.what)
	if s.type != "tempat": cek((D.ENEMIES[s.what] if s.type == "kill" else D.ITEMS[s.what]).name in s.desc and str(s.goal) in s.desc, "%s: keterangan tidak menyebut %s x%d" % [id, s.what, s.goal])
	# hadiah menurut tingkat daerah
	var tk: int = Wil.tingkat(s.peta)
	GS.stage = Wil.TK_LV[tk] + 2
	var bagian: float = s.reward.xp / GS.xp_need()
	cek(bagian > 0.05 and bagian < 0.2, "%s: xp %.2f tahap" % [id, bagian])
	var nilai := 0
	for k: String in s.reward:
		if k == "stone": nilai += s.reward.stone
		elif k != "xp": cek(D.ITEMS.has(k) and D.Barang.harga(k) > 0, "%s: hadiah %s" % [id, k]); nilai += D.Barang.harga(k) * s.reward[k]
	nilai += _beri(s.done)
	cek(nilai > 0 and nilai <= 1500.0 * pow(1.55, tk - 1), "%s: nilai hadiah %d di tingkat %d" % [id, nilai, tk])
	# jalan ceritanya: tawar, terima, kerjakan, lapor
	GS.new_game("api", 7)
	GS.quest = D.QUESTS.size()
	for l: String in D.SIDE: GS.sampingan[l] = -1
	GS.sampingan.erase(id)
	if menunggu.is_empty(): cek(GS.sampingan_status(id) == "tawar", id + ": tidak ditawarkan sesudah tamat")
	GS.mulai_sampingan(id)
	cek(GS.sampingan_status(id) == "jalan", id + ": tidak berjalan")
	match s.type:
		"kill": GS.counts[s.what] = GS.counts.get(s.what, 0) + s.goal
		"collect": GS.add_item(s.what, s.goal)
		"tempat": GS.bendera["tiba_" + id] = true
	GS._talk_key = []
	GS.on_talk(s.npc)
	cek(GS.sampingan_status(id) == "selesai" and GS.dialog(s.npc) == s.done, id + ": tidak bisa dilaporkan")

## Nilai barang terbanyak yang bisa didapat dari satu jalan adegan.
func _beri(l: Array) -> int:
	var n := 0
	for b in l:
		if b is String: continue
		for k: String in b.get("beri", {}): n += D.Barang.harga(k) * int(b.beri[k]) if k != "stone" else int(b.beri[k])
		if b.has("pilih"): n += b.pilih.map(func(o: Dictionary) -> int: return _beri([o])).max()
		n += maxi(_beri(b.get("isi", [])), _beri(b.get("lain", [])))
	return n

func _syarat(di: String, s: String) -> void:
	for a in s.split("|", false):
		for b in a.split("&"):
			var p := b.strip_edges().trim_prefix("!").split(":")
			if p[0] in ["misi", "sesudah", "sebelum"] and D.misi(p[1]) < 0: menunggu[p[1]] = true
			if p[0] == "sampingan": cek(D.SIDE.has(p[1]), "%s: kisah %s" % [di, p[1]])
			if p[0] == "peta": cek(D.PETA.has(p[1]), "%s: peta %s" % [di, p[1]])

func _baris(di: String, l: Array) -> void:
	for b in l:
		if b is String: b = {"t": b}
		if b.has("t"):
			cek(b.t.length() <= 300 and not "\u2014" in b.t, "%s: panjang %d atau tanda pisah: %s" % [di, b.t.length(), b.t.left(50)])
			for kata: String in b.t.to_lower().replace(",", " ").replace(".", " ").replace("?", " ").replace("!", " ").split(" ", false): cek(not kata in ["kau", "gue", "lo"], "%s: kata '%s'" % [di, kata])
		if b.has("w"): cek(b.w in ["", "kau"] or D.NPCS.has(b.w), "%s: penutur %s" % [di, b.w])
		if b.has("jika"): _syarat(di, b.jika)
		if b.has("r"): cek(b.r in ["biasa", "senyum", "sedih", "marah", "kaget"], "%s: raut %s" % [di, b.r])
		for k in ["isi", "lain"]: _baris(di, b.get(k, []))
		for o: Dictionary in b.get("pilih", []):
			cek(o.t.length() <= 110, di + ": pilihan terlalu panjang")
			_baris(di, [o])
