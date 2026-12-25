extends SceneTree
## Layar lapak, buku, pesanan, dan lelang dimainkan sungguhan lewat tombolnya.
## ./run.sh headless --fixed-fps 30 -s res://tests/uji_lapak.gd [-- --only=sesi,pas,besar,misi,lanjut,rumah,buku,pesanan,lelang]      gambar: ./run.sh win -s ... -- --dir=C:/x [--klasik] [--kecil]
var gagal := 0
var dir := ""
var ui: Node
var main: Node
var GS: Node
var S: Node
var W: Node
var foto := {}
func ok(c: bool, t: String) -> void:
	if not c: gagal += 1
	print("ok   " if c else "GAGAL ", t)
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var only: PackedStringArray = ["sesi", "pas", "besar", "misi", "lanjut", "rumah", "buku", "pesanan", "lelang"]
	for a in args:
		if a.begins_with("--dir="): dir = a.substr(6)
		if a.begins_with("--only="): only = a.substr(7).split(",")
	if dir != "":
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
		root.size = Vector2i(1280, 720) if "--kecil" in args else Vector2i(1600, 900)
	await process_frame
	GS = root.get_node("GS"); S = root.get_node("Sekte"); W = root.get_node("World")
	GS.save_path = "user://save_uji_lapak.json"
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	if "--klasik" in args: W.miring = false
	main.start("api", false)
	GS.stage = 34
	GS.hp = GS.max_hp()                 # darah tahap 0 habis sekali pukul di w73
	GS.bendera["benua"] = true
	S.berdiri = true
	S.hari = 3
	S.rng.seed = 11
	S.lapak.harian(3)
	await _ke("w73")
	ui = main.find_children("*", "CanvasLayer", true, false).filter(func(x: Node) -> bool: return x.get("PANEL_KINDS") != null)[0]
	ui.playing = true
	ui.cfg.petunjuk = false
	for x in [["teh", 60], ["beras", 90], ["herb", 40], ["arak", 24], ["p_heal", 30], ["keramik", 6]]: GS.add_item(x[0], x[1])
	S.pasar.tambah_modal("teh", 60, 700)
	for f in only: await call("_" + f)
	for m in ["kas", "pasar", "lapak"]: ok(S.get(m).periksa().is_empty(), "%s sehat %s" % [m, S.get(m).periksa()])
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	main.queue_free()
	await process_frame
	quit(mini(gagal, 1))

func _ke(peta: String) -> void:
	W.tod = 0.45
	main.pergi(peta)
	if get_first_node_in_group("ramai") == null:      # main.gd belum memanggilnya
		var r: Node = load("res://actors/ramai.gd").new()
		main.root.get_node("Entities").add_child(r)
	for i in 25: await process_frame
	call_group("weather", "force", "cerah", 9999.0)

func _tik(kode: int) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = kode; e.keycode = kode; e.pressed = true
	root.push_input(e, true)
	await process_frame

func _sesi() -> void:
	ui.open("lapak")
	var p: Control = ui.panel
	ok(paused and p.fase == "siap" and p.rows.size() >= 5, "layar siap, %d barang" % p.rows.size())
	await _foto("siap_kosong")
	ok(p._rak.find_child("buka", false, false).disabled, "tikar kosong tidak bisa dibuka")
	p.action.pressed.emit()
	ok(p.taruh.size() == 1, "satu barang di tikar")
	p._rak.find_child("pilihkan", false, false).pressed.emit()
	ok(p.taruh.size() == S.lapak.meja(), "pilihkan mengisi tikar")
	await _foto("siap")
	var uang: int = GS.stones
	var punya := {}
	for id in p.taruh: punya[id] = GS.item_count(id)
	p._rak.find_child("buka", false, false).pressed.emit()
	ok(p.fase == "jaga" and not paused, "lapak buka, dunia berjalan")
	var hasil := {"laku": 0, "pergi": 0, "terlama": 0}
	var no := 0
	var bingkai := 0
	while p.fase in ["jaga", "tawar"] and bingkai < 30000:
		bingkai += 1
		await process_frame
		if p.fase == "tawar" and p._jeda <= 0.0:
			no += 1
			var o: Dictionary = S.lapak.tampak(p._kini)
			await _foto("tawar")
			for b: Control in p.find_children("*", "Button", true, false): if b.is_visible_in_tree() and not root.get_visible_rect().grow(1.0).encloses(b.get_global_rect()): ok(false, "tombol %s keluar layar %s" % [b.name, b.get_global_rect()])
			if no == 1:
				var h: int = p.harga
				await _tik(KEY_LEFT)
				ok(p.harga < h or o.tawar >= o.minta - 1, "panah kiri menurunkan harga %d ke %d" % [h, p.harga])
				await _tik(KEY_2)
				if p._pilih_bonus: await _foto("bonus"); await _tik(KEY_1)
			elif no % 4 == 0: await _tik(KEY_1)
			for i in 9:
				if p.fase != "tawar" or p._jeda > 0.0: break
				o = S.lapak.tampak(p._kini)
				await _foto("raut_" + o.raut)
				if o.cerita != "": await _foto("cerita")
				if o.tawar >= o.minta * 0.85 or i >= 2 or no % 5 == 4: await _tik(KEY_SPACE)
				elif no == 3: p._setel_harga(o.minta); await _tik(KEY_E)
				else: await _tik(KEY_E)
			await _foto("hasil_" + ("laku" if S.lapak.tampak(p._kini).st == "selesai" and p._tamu.size() > hasil.laku else "pergi"), 28)
			hasil.laku = p._tamu.size()
			ok(p._jeda > 0.0 or p.fase == "jaga", "pembeli %d selesai" % no)
		elif p.fase == "jaga" and bingkai % 40 == 39:
			if S.lapak.antrean().size() >= 2 or no >= 3: await _foto("jaga", 1)
			await _tik(KEY_E)
	ok(p.fase == "usai" and paused, "sesi selesai sendiri sesudah %d bingkai, %d dilayani" % [bingkai, no])
	ok(no >= 4 and p._tamu.size() >= 3, "%d pembeli membayar" % p._tamu.size())
	var r: Dictionary = S.lapak.s.terakhir
	ok(GS.stones == uang + r.uang, "uang cocok: +%d" % r.uang)
	for b in r.barang: ok(GS.item_count(b.id) == punya[b.id] - b.laku - b.bonus, "%s cocok" % b.id)
	ok(get_first_node_in_group("player").process_mode == Node.PROCESS_MODE_INHERIT, "pemain bebas lagi")
	await _foto("usai")
	ui.close()

## Harga pas, Esc di tengah, dan tutup paksa: barang selalu kembali.
func _pas() -> void:
	S.lapak.s.buka = 0
	S.lapak.s.belanja = {}
	ui.open("lapak")
	var p: Control = ui.panel
	p._pilihkan()
	for id in p.taruh: p.taruh[id].harga = maxi(1, int(S.lapak.pantas("w73", id) * 0.7))
	var punya := 0
	for id in p.taruh: punya += GS.item_count(id)
	p.pas = true
	p._mulai()
	for i in 200: await process_frame
	await _foto("pas")
	await _tik(KEY_ESCAPE)
	ok(p._tanya_ != null, "Esc bertanya dulu")
	await _foto("tanya")
	await _tik(KEY_ESCAPE)
	ok(p._tanya_ == null and p.fase == "jaga", "Esc lagi melanjutkan")
	p._percepat()
	var r: Dictionary = S.lapak.s.terakhir
	ok(p.fase == "usai" and r.laku > 0, "harga pas: %d laku" % r.laku)
	ui.close()
	await create_timer(0.1).timeout
	ui.open("lapak")
	ok(ui.panel._rak.find_child("buka", false, false).disabled == (S.lapak.s.buka >= 2 or ui.panel.taruh.is_empty()), "jatah sesi dihormati")
	S.lapak.s.buka = 0
	S.lapak.s.belanja = {}
	p = ui.panel
	p._isi_siap(); p._pilihkan()
	punya = 0
	for id in p.taruh: punya += GS.item_count(id)
	p._mulai()
	for i in 60: await process_frame
	var isi: Array = p.taruh.keys()
	ui._drop()
	var kini := 0
	for id in isi: kini += GS.item_count(id)
	var laku := 0
	for b in S.lapak.s.terakhir.barang: laku += b.laku
	ok(S.lapak.s.sesi.is_empty() and kini == punya - laku, "panel tertutup paksa: barang kembali")
	paused = false

func _foto(t: String, tunggu := 14) -> void:
	if dir == "" or foto.has(t): return
	foto[t] = true
	for i in tunggu: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, t])

func _rumah() -> void:
	S.berdiri = false                   # tanpa sekte: tidak ada pilihan gudang, sisanya tetap jalan
	S.lapak.s.buka = 0
	S.lapak.s.belanja = {}
	for k in ["lapak", "pesanan", "buku", "lelang", "pasar"]:
		ui.open(k)
		ok(ui.panel.kind == k and ui.panel.dompet == null, "%s terbuka tanpa sekte" % k)
		if k == "lapak": await _foto("tanpa_sekte")
	ui.close()
	S.berdiri = true

func _buku() -> void:
	for h in range(1, 20): S.lapak.s.catat.push_front({"hari": S.hari - h, "uang": 120 + h * 13 % 70, "laba": [60, 120, -35, 0, 210, 90, 15][h % 7], "jalur": {"lapak": 40}})
	S.hari += 24
	for c in S.lapak.s.catat: c.hari += 24
	S.lapak._tulis_harga("w53", "teh"); S.lapak._tulis_harga("w33", "teh"); S.lapak._tulis_harga("w53", "arak")
	ui.open("buku")
	var p: Control = ui.panel
	await _foto("buku_untung")
	p.body.find_child("grafik", false, false).grab_focus()
	var h0: int = p._tunjuk
	await _tik(KEY_LEFT)
	ok(p._tunjuk == h0 - 1, "panah memilih hari di grafik")
	for t in ["harga", "langganan", "nama"]:
		p.bagian = t; p.sel = 0; p._segar()
		ok(p.rows.size() > 0, "buku %s berisi %d" % [t, p.rows.size()])
		await _foto("buku_" + t)
	ui.close()

func _pesanan() -> void:
	if W.peta != "w73": await _ke("w73")
	S.lapak.s.pesanan = {"w73": [], "w53": []}
	for i in 3: S.lapak._pesanan_baru("w73", S.hari)
	GS.add_item("stone", 5000)
	ui.open("pasar", "w73")
	await _foto("pasar_kota")
	ui.panel.body.find_child("ke_pesanan", true, false).pressed.emit()
	var p: Control = ui.panel
	ok(p.kind == "pesanan" and p.rows.size() == S.lapak.papan("w73").size() and p.rows.size() > 0, "papan berisi %d kertas" % p.rows.size())
	await _foto("pesanan")
	var o: Dictionary = p.rows[0].id
	var uang: int = GS.stones
	p.action.pressed.emit()
	ok(GS.stones == uang - o.jaminan and S.lapak.sanggupan().size() == 1, "disanggupi, jaminan %d" % o.jaminan)
	GS.add_item(o.barang, o.n)
	p._select(0)
	await _foto("pesanan_antar")
	p.action.pressed.emit()
	ok(GS.stones == uang + o.bayar and S.lapak.sanggupan().is_empty(), "diantar, dibayar %d" % o.bayar)
	ui.close()
	ok(ui.kind == "pasar", "Esc kembali ke pasar")
	ui.close()

func _lelang() -> void:
	S.lapak.s.nama = S.lapak.s.nama if S.lapak.tingkat() >= 1 else {"w73": 80}
	await _ke("w33")
	GS.add_item("stone", 20000)
	var langka: Array = GS.D.ITEMS.keys().filter(func(id: String) -> bool: return S.lapak.Barang.dagang(id) and S.lapak.Barang.tk(id) >= 3)
	GS.add_item(langka[0], 3)
	S.lapak.s.lelang = {}
	ui.open("lelang", "w33")
	var p: Control = ui.panel
	await _foto("lelang_titip")
	p._ganti(true)
	await _foto("lelang_jadwal")
	p._ganti(false)
	p.action.pressed.emit()
	ok(S.lapak.s.titip.size() == 1, "titip satu barang: %s" % langka[0])
	S.lapak._lelang_baru("w33", S.hari)
	ui.open("lelang", "w33")
	p = ui.panel
	ok(p.kursi, "ruang lelang hidup")
	await _foto("lelang_ruang")
	var putaran := 0
	while S.lapak.lelang().i >= 0 and putaran < 80:
		putaran += 1
		var l: Dictionary = S.lapak.lelang()
		var nama_: String = "diam" if l.lot[l.i].titipan else "tawar" if l.i % 2 == 1 or putaran % 3 == 0 else "lepas"
		var b := p._ruang.find_child(nama_, true, false) as Button
		if b == null or b.disabled: b = p._ruang.find_child("lepas", true, false)
		b.pressed.emit()
		await _foto("lelang_tawar", 30)
		while not p._antri.is_empty(): 
			if p._seru.begins_with("Terjual"): await _foto("lelang_terjual", 4)
			if p._seru.begins_with("Dua"): await _foto("lelang_dua", 4)
			await _tik(KEY_E)
	ok(S.lapak.lelang().i < 0, "lelang selesai dalam %d putaran, menang %d" % [putaran, S.lapak.s.jumlah.lelang])
	await _foto("lelang_usai")
	S.lapak._lelang_baru("w33", S.hari)
	ui.open("lelang", "w33")
	var h: int = S.lapak.lelang().berikut
	ui.panel._tawar(h)
	ok(S.lapak.lelang().lot[0].harga == 0, "tawaran belum jalan selama palu diketuk")
	ui.close()
	ok(S.lapak.lelang().lot[0].harga >= h, "panel ditutup: tawarannya tetap berlaku")
	ui.open("lelang", "w33")
	ui.close()

## Nama besar, enam barang, malam: antrean panjang dibiarkan menunggu.
func _besar() -> void:
	for id in ["teh", "beras", "herb", "arak", "p_heal", "keramik"]: GS.add_item(id, 20)      # sesi sebelumnya bisa menghabiskan satu macam
	var lama: Dictionary = S.lapak.s.nama
	S.lapak.s.nama = {"w73": 2400}
	S.lapak.s.buka = 0
	S.lapak.s.belanja = {}
	W.tod = 0.9
	ui.open("lapak")
	var p: Control = ui.panel
	p._pilihkan()
	ok(p.taruh.size() == 6, "enam tempat di tikar")
	await _foto("besar_siap")
	p._mulai()
	for i in 900:
		await process_frame
		if S.lapak.antrean().size() >= 4: break
	await _foto("besar_jaga")
	if not is_instance_valid(p): return ok(false, "lapak dibuang di tengah berjualan, layar kini '%s'" % ui.kind)      # tanpa debugger, memanggil simpul yang sudah bebas = signal 11
	ok(S.lapak.antrean().size() >= 2, "antrean %d orang" % S.lapak.antrean().size())
	p._gulung()
	await _foto("besar_usai")
	ui.close()
	S.lapak.s.nama = lama
	W.tod = 0.45

## Laba mencapai sasaran misi saat masih melayani: adegannya menunggu tikar digulung. Lalu ditutup di tengah jualan dan dimuat lagi.
func _misi() -> void:
	var L: RefCounted = S.lapak
	L.s.buka = 0
	L.s.belanja = {}
	var misi: int = GS.quest
	var laba: int = S.pasar.s.laba
	GS.quest = GS.D.misi("lapak")
	ok(L.buka("w73", [{"id": "teh", "n": 5, "harga": 11, "gudang": false}], false).ok, "sesi untuk misi")
	ui.open("lapak")
	S.pasar.s.laba = 5000
	ok(GS.quest_ready(), "misi laba siap")
	for i in 40: await process_frame
	ok(ui.kind == "lapak" and GS.quest == GS.D.misi("lapak"), "adegan misi menunggu lapak tutup")
	GS.save_game()
	var teh: int = GS.item_count("teh")
	ui.open("loading")      # seperti dari layar judul: panel lama tidak ada saat simpanan dimuat
	main.start("", true)
	for i in 10: await process_frame
	ok(ui.kind == "lapak" and ui.panel.fase in ["jaga", "tawar"], "dimuat di tengah jualan: lapak terbuka lagi (%s)" % ui.kind)
	ui.panel._gulung()
	ok(L.s.sesi.is_empty() and GS.item_count("teh") > teh, "barang kembali sesudah dimuat")
	ui.close()
	for i in 60: await process_frame
	ok(GS.quest > GS.D.misi("lapak"), "sesudah tikar digulung misinya selesai (%d)" % GS.quest)
	while ui.kind == "talk":
		if ui.panel._memilih: ui.panel._choices.get_child(0).pressed.emit()
		elif not ui.panel.lewati(): ui.close()
	GS.quest = misi
	S.pasar.s.laba = laba
	await _ke("w73")

## Permainan ditutup di tengah tawar-menawar, tanpa keramaian; lalu perang datang; lalu ditinggal ke kota lain.
func _lanjut() -> void:
	var L: RefCounted = S.lapak
	var r: Node = get_first_node_in_group("ramai")
	r.free()
	for cara in ["perang", "pindah"]:
		L.s.buka = 0
		L.s.belanja = {}
		ok(L.buka("w73", [{"id": "teh", "n": 20, "harga": 11, "gudang": false}, {"id": "herb", "n": 20, "harga": 3, "gudang": false}]).ok, "sesi tersimpan")
		while L.antrean().is_empty() and not L.habis(): L.maju(1.0)
		if L.antrean(): L.layani(L.antrean()[0])
		var n: int = GS.item_count("teh")
		if cara == "pindah": await _ke("w33")
		ui.open("lapak")
		var p: Control = ui.panel
		if cara == "perang":
			ok(p.fase == ("tawar" if L.s.sesi.aktif >= 0 else "jaga"), "melanjutkan di tengah tawar-menawar")
			for i in 10: await process_frame
			root.get_node("Bus").pertempuran.emit({})
		ok(p.fase == "usai" and L.s.sesi.is_empty() and GS.item_count("teh") > n, "%s: tikar digulung, barang kembali" % cara)
		ui.close()
	await _ke("w73")
