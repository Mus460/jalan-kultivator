extends "res://ui/sekte/pasar.gd"
## Papan pesanan: kertas di papan kota ini, lalu pesanan yang sudah kamu sanggupi di kota lain. Aturannya di Sekte.lapak.

func _pesanan() -> void:
	kota = arg if arg is String and Wil.ada(arg) else World.peta
	_frame(Vector2(1600, 940), "Papan pesanan " + Wil.nama(kota), "單")
	strip = K.hbox(34)
	body.add_child(strip)
	if Sekte.berdiri:
		var g := ButtonGroup.new()
		dompet = K.hbox(10)
		dompet.add_child(_tab("Tas sendiri", g, true, func() -> void: sekte_bayar = false; _segar()))
		dompet.add_child(_tab("Gudang sekte", g, false, func() -> void: sekte_bayar = true; _segar()))
		body.add_child(dompet)
	_split()
	_segar()

func _segar(to_action := false) -> void:
	for c in strip.get_children(): strip.remove_child(c); c.queue_free()
	var janji: Array = Sekte.lapak.sanggupan()
	for x: Array in [["Kamu sanggupi", "%d dari %d" % [janji.size(), Sekte.lapak.pesanan_maks()]], ["Namamu di sini", Sekte.lapak.gelar(kota)]] + ([["Kas sekte", K.num(Sekte.kas.isi())]] if Sekte.berdiri else []):
		var h := K.hbox(10)
		h.add_child(K.label(x[0], 22, K.MUTED)); h.add_child(K.label(x[1], 24, K.JADE))
		strip.add_child(h)
	var r := []
	for p: Dictionary in Sekte.lapak.papan(kota).map(func(x: Dictionary) -> Dictionary: return x.merged({"kota": kota})) + janji.filter(func(x: Dictionary) -> bool: return x.kota != kota):
		var sisa: int = p.sampai - Sekte.hari
		r.append({"id": p, "icon": p.barang, "name": "%d %s" % [p.n, _nama(p.barang)], "right": K.num(p.bayar), "right_col": K.JADE if p.ambil else K.GOLD,
			"sub": ("Kamu sanggupi. " if p.ambil else p.pemesan + ". ") + (Wil.nama(p.kota) + ", " if p.kota != kota else "") + _sisa(sisa)})
	_fill(r, "Papannya kosong. Kertas baru biasanya ditempel beberapa hari sekali.", to_action)

static func _sisa(n_: int) -> String: return "hari ini terakhir" if n_ <= 0 else "besok terakhir" if n_ == 1 else "%d hari lagi" % n_

func _detail_pesanan(p: Dictionary) -> void:
	var L: RefCounted = Sekte.lapak
	var kertas := PanelContainer.new()
	kertas.add_theme_stylebox_override("panel", K.box(K.PAPER, Color("8a6a48"), 3, Vector2(26, 18)))
	var v := K.vbox(6)
	v.add_child(K.label(p.pemesan, 30, Color("8f2f26"), "judul"))
	v.add_child(K.para(p.teks, 25, Color("33251f")))
	kertas.add_child(v)
	detail.add_child(kertas)
	_need_line(p.barang, _nama(p.barang), _punya(p.barang), p.n)
	_stat("Bayaran", K.num(p.bayar))
	var umum: int = Sekte.pasar.harga_jual(p.kota, p.barang, 1) * p.n
	if umum > 0 and p.bayar > umum: _stat("Dibanding dijual di pasar", "lebih %s" % K.num(p.bayar - umum))
	elif umum == 0: detail.add_child(K.para("Pedagang di kota itu tidak membeli barang ini, jadi hanya laku lewat pesanan atau lapak.", 21, K.MUTED))
	_stat("Tenggat", _sisa(p.sampai - Sekte.hari))
	_stat("Uang jaminan", K.num(p.jaminan))
	detail.add_child(K.para("Jaminannya kembali saat barang diantar, dan hangus kalau lewat tenggat." if not p.ambil else "Antar sendiri ke %s, atau titipkan di karavan sekte yang menuju ke sana." % Wil.nama(p.kota), 21, K.MUTED))
	_ingat(p.barang)
	var c: Dictionary = L.boleh_antar(p.no, sekte_bayar) if p.ambil else L.boleh_sanggupi(p.no, sekte_bayar)
	_act("Serahkan barang" if p.ambil else "Sanggupi", c.ok, c.why, func() -> void:
		var h: Dictionary = L.antar(p.no, sekte_bayar) if p.ambil else L.sanggupi(p.no, sekte_bayar)
		Sfx.play(("quest_done" if p.ambil else "page") if h.ok else "denied")
		_segar(true))
