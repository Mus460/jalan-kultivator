extends "res://ui/sekte/sekte.gd"
## Menunggu di rumah: sampai pagi atau beberapa hari sekaligus, tanpa Cultivation. arg = hasil menunggu {hari, sebab, awal, kas, bekal} untuk ditampilkan, atau null untuk memilih.

func _tunggu() -> void:
	_frame(Vector2(1480, 860), "Tunggu", "待")
	if arg is Dictionary: return _hasil()
	_split()
	var pagi := "Pagi ini juga" if World.tod < Sekte.FAJAR else "Besok, hari %d" % (World.day + 1)
	_fill([{"id": 0, "icon": "p_latih", "name": "Sampai pagi", "sub": pagi}] + range(1, 4).map(func(n: int) -> Dictionary: return {"id": n, "icon": "p_latih", "name": "%d hari" % n, "sub": "Sampai hari %d" % (World.day + n)}), "")

func _detail_tunggu(n: int) -> void:
	_title_block("p_latih", "Sampai pagi" if n == 0 else "Tunggu %d hari" % n, "Tidak menambah Cultivation", "Kamu mengurus hal-hal kecil di rumah. Murid tetap bekerja, barang di kios tetap terjual, dan gaji tetap dibayar.")
	detail.add_child(K.para("Kalau ada serangan, tamu penting, atau kabar besar, kamu berhenti menunggu.", 23, K.MUTED))
	for t: String in _peringatan(n if n > 0 or World.tod < Sekte.FAJAR else 1): detail.add_child(K.para(t, 23, MERAH))
	var tolak: String = Sekte.tolak_tunggu()
	_act("Tunggu", tolak == "", tolak + ".", func() -> void:
		var h := {"awal": World.day, "kas": Sekte.kas.isi(), "bekal": Sekte.kas.bekal()}
		ui.open("tunggu", Sekte.tunggu(n).merged(h), "sekte"))

## Yang bisa kurang dalam n hari ke depan, dihitung seolah tidak ada pemasukan.
func _peringatan(n: int) -> Array:
	var out := []
	if n < 1: return out
	var a := _ancaman_dekat()
	if a and a.tiba - Sekte.hari <= n: out.append("Awas, pasukan %s tiba %s." % [Sekte.perang.nama_faksi(a.faksi), K.hari(a.tiba - Sekte.hari)])
	var b: Dictionary = Sekte.murid.biaya_harian()
	var bekal: int = Sekte.kas.bekal()
	var kurang := maxi(0, int(b.porsi) * n - bekal)
	if kurang > 0: out.append("Makanan di gudang %s. Kekurangannya dibeli mendadak dari kas, lebih mahal." % ("tidak cukup untuk sehari" if bekal < b.porsi else "cuma cukup %d hari" % (bekal / int(b.porsi))))
	var butuh: int = (int(b.gaji) + Sekte.bangunan.perawatan() + Sekte.perang.upah_harian()) * n + kurang * Sekte.murid.HARGA_PORSI
	if Sekte.kas.isi() < butuh: out.append("Kas %s, padahal pengeluarannya sekitar %s. Murid dan prajurit yang tidak dibayar bisa pergi." % [K.num(Sekte.kas.isi()), K.num(butuh)])
	return out

func _hasil() -> void:
	_purse.text = K.num(GS.stones)
	body.add_child(K.label("%d hari berlalu" % arg.hari if arg.hari > 0 else "Hari sudah pagi", 36, K.GOLD, "judul"))
	if arg.sebab != "": body.add_child(K.para("Kamu berhenti menunggu: %s." % arg.sebab, 25, MERAH))
	var h := K.hbox(12)
	for x: Array in [["Kas", Sekte.kas.isi(), arg.kas], ["Makanan di gudang", Sekte.kas.bekal(), arg.bekal]]:
		var beda: int = x[1] - x[2]
		h.add_child(_petak(x[0], K.num(x[1]), "Tidak berubah" if beda == 0 else "%s %s" % ["Bertambah" if beda > 0 else "Berkurang", K.num(absi(beda))], K.GOLD, beda < 0))
	body.add_child(h)
	var P: RefCounted = Sekte.pengurus
	var usul: int = P.usulan().size()
	var kerja: Array = P.laporan(arg.awal + 1) if arg.hari > 0 else []      # shortcut: catatan paling banyak 150, naikkan CATAT_MAKS kalau tiga hari bisa lebih
	if arg.hari > 0 and (P.aktif() or kerja):
		h.add_child(_petak("Pengurus", "%d pekerjaan" % kerja.size(), "%d usulan menunggu jawabanmu" % usul if usul > 0 else "Tidak ada usulan", K.GOLD))
		if kerja: body.add_child(K.para(_ringkas_kerja(kerja), 21, K.JADE))
	body.add_child(K.label("Selama kamu menunggu", 28, K.GOLD, "judul"))
	body.add_child(_kabar(arg.awal + 1))
	var kaki := K.hbox(12)
	var urus := [["Lihat %d usulan" % usul, func() -> void: ui.open("pengurus", "usulan", "tunggu")]] if usul > 0 else [["Laporan pengurus", func() -> void: ui.open("pengurus", "laporan", "tunggu")]] if kerja else []
	for x: Array in [["Tunggu lagi", func() -> void: ui.open("tunggu", null, "sekte")]] + urus + [["Selesai", ui.close]]:
		var b := K.button(x[0], x[1], x[0] == "Selesai")
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		kaki.add_child(b)
	body.add_child(kaki)
	K.focus(kaki.get_child(-1))

## Berapa pekerjaan tiap bidang dan berapa habisnya, satu kalimat.
func _ringkas_kerja(kerja: Array) -> String:
	var n := {}
	var habis := 0
	for x: Dictionary in kerja:
		n[x.b] = n.get(x.b, 0) + 1
		habis += x.biaya
	return "%s. %s." % [", ".join(n.keys().map(func(b: String) -> String: return "%s %d" % [Sekte.pengurus.bidang(b).NAMA, n[b]])), "Habis %s spirit stone" % K.num(habis) if habis > 0 else "Tanpa biaya"]
