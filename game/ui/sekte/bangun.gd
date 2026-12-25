extends "res://ui/sekte/sekte.gd"
## Membangun, menaikkan, memindah, membongkar, mengisi petugas, dan antrean tukang. arg = id jenis bangunan, atau nomor bangunan yang sudah ada.
## Letak bangunan baru dipilihkan denah (logic/sekte/data/denah.gd). Memilih sendiri dilakukan di dunia: panel disembunyikan, actors/tata_letak.gd mengurus bayangannya, papan petunjuk `papan` tetap di layar.
const Tata := preload("res://actors/tata_letak.gd")
const KEL := {"inti": "Inti", "pangan": "Pangan", "produksi": "Produksi", "latihan": "Latihan", "dagang": "Dagang", "pertahanan": "Pertahanan", "kehidupan": "Kehidupan", "agung": "Agung"}
## efek -> [keterangan, kali, akhiran]
const EFEK := {
	"batas_wilayah": ["Daerah luar yang boleh dikuasai", 3, ""], "tempat": ["Tempat tidur murid", 1, ""], "gudang": ["Isi gudang", 1, ""], "brankas": ["Kas aman dari penjarah", 15, "%"],
	"hemat_pangan": ["Hemat makan murid", 100, "%"], "betah": ["Murid betah", 1, ""], "racik": ["Tenaga racik", 1, ""], "tempa": ["Tenaga tempa", 1, ""], "tenun": ["Tenaga tenun", 1, ""],
	"latih": ["Latihan murid lebih cepat", 100, "%"], "qi": ["Qi di rumah saat meditasi", 1, ""], "tempur": ["Kekuatan murid", 100, "%"], "jurus": ["Kitab jurus agung", 1, ""],
	"tahan_petir": ["Sakit petir berkurang", 100, "%"], "kios": ["Kios sekte", 1, ""], "pendatang": ["Orang lewat sehari", 1, ""], "calon": ["Peluang calon murid", 100, "%"],
	"kabar": ["Kabar dari kota lain", 1, ""], "karavan": ["Karavan", 1, ""], "bertahan": ["Pertahanan", 100, "%"], "waspada": ["Musuh terlihat lebih awal", 1, ""], "prajurit": ["Tempat prajurit", 1, ""],
	"sembuh": ["Murid sembuh lebih cepat", 100, "%"], "selamat": ["Selamat dari maut", 100, "%"], "setia": ["Kesetiaan murid", 1, ""], "didik": ["Didikan anak", 100, "%"],
	"nama": ["Nama baik sekte", 1, ""], "keluarga": ["Kamar anak", 1, ""], "regu": ["Regu misi", 1, ""], "diplomasi": ["Bujukan ke sekte lain", 1, ""], "iman": ["Iman sehari", 1, ""],
}
var bagian := "baru"          # baru | punya | antre
var kel := "inti"
var tabs := {}
var saring: HBoxContainer
var alat: HBoxContainer       # tombol untuk semua bangunan sekaligus, hanya di "punya"
var _rencana := ""            # "" | "naik" | "rapi": rincian diganti rencana yang menunggu kepastian
var _sisihkan := true         # bahan Main Hall berikutnya tidak ikut dipakai "Naikkan semua"
var tata: Node2D
var papan: PanelContainer
var alasan: Label
var taruh_: Button
var _bongkar := -1            # nomor bangunan yang menunggu kepastian dibongkar
var _dari := Vector2.ZERO      # tempat jari pertama menyentuh
var _seret := false

func _bangun() -> void:
	_frame(Vector2(1600, 960), "Bangunan", "建")
	var b: Dictionary = Sekte.bangunan.satu(arg) if arg is int else {}
	if b: bagian = "punya"
	elif arg is String and Bgn.B.has(arg): kel = Bgn.B[arg][1]
	var h := K.hbox(10)
	var g := ButtonGroup.new()
	for p: String in ["baru", "punya", "antre"]:
		tabs[p] = _tab("", g, p == bagian, func() -> void: bagian = p; sel = 0; _bongkar = -1; _rencana = ""; _segar(), 260.0)
		h.add_child(tabs[p])
	h.add_child(K.gap())
	h.add_child(K.pic(Art.tex("b_s_gudang"), Vector2(44, 44)))
	h.add_child(K.label("", 24, K.GOLD))
	body.add_child(h)
	saring = K.hbox(8)
	var g2 := ButtonGroup.new()
	for k: String in Bgn.KELOMPOK:
		var t := _tab(KEL[k], g2, k == kel, func() -> void: kel = k; sel = 0; _segar(), 160.0)
		t.add_theme_font_size_override("font_size", 20)
		t.custom_minimum_size.y = 46
		saring.add_child(t)
	body.add_child(saring)
	alat = K.hbox(12)
	body.add_child(alat)
	_split()
	_buat_papan()
	_segar()
	for i in rows.size(): if rows[i].id is String and rows[i].id == str(arg) or rows[i].id is int and arg is int and rows[i].id == arg: K.focus(list.get_child(i))

func _segar(to_action := false) -> void:
	var B: RefCounted = Sekte.bangunan
	tabs.baru.text = "Bangun baru"
	tabs.punya.text = "Bangunanmu (%d)" % B.daftar().size()
	tabs.antre.text = "Antrean tukang (%d)" % B.s.antre.size()
	(tabs.antre.get_parent().get_child(-1) as Label).text = "Kas %s" % K.num(Sekte.kas.isi())
	saring.visible = bagian == "baru"
	alat.visible = bagian == "punya"
	if alat.visible: _isi_alat()
	_fill(call("_daftar_" + bagian), {"baru": "", "punya": "Belum ada bangunan. Mulai dari Main Hall di Bangun baru.", "antre": "Tukang sedang menganggur."}[bagian], to_action)

func _daftar_baru() -> Array:
	return Bgn.B.keys().filter(func(id: String) -> bool: return Bgn.B[id][1] == kel).map(func(id: String) -> Dictionary:
		var why := _kenapa(id)
		var ada: int = Sekte.bangunan.daftar().filter(func(b: Dictionary) -> bool: return b.id == id).size()
		return {"id": id, "icon": Art.tex(Bgn.B[id][9]), "name": Bgn.B[id][0], "sub": "Bisa dibangun" if why == "" else _pendek(why), "right": "%d/%d" % [ada, Bgn.B[id][5]], "dim": why != ""})

func _pendek(why: String) -> String: return "Bahan kurang" if why.begins_with("Bahannya") else why
func _lengkap(why: String) -> String: return "Bahannya belum cukup. Yang kurang tertulis merah di atas." if why.begins_with("Bahannya") else why + "." if why else ""
func _kenapa(id: String) -> String: return Sekte.bangunan.boleh(id).why
## Sama, untuk yang ditaruh sendiri: alasan selain letak. boleh() memeriksa letak paling akhir, jadi alasannya sama dengan boleh_tempat bila yang lain beres.
func _kenapa_sendiri(id: String) -> String:
	var B: RefCounted = Sekte.bangunan
	var c: Dictionary = B.boleh(id, Vector2i.ZERO)
	if not c.ok and c.why != B.boleh_tempat(id, Vector2i.ZERO).why: return c.why
	return "" if B.di_rumah() else "Pulang dulu ke Cloudrest Peak untuk memilih tempatnya"

func _daftar_punya() -> Array:
	var B: RefCounted = Sekte.bangunan
	return B.daftar().map(func(b: Dictionary) -> Dictionary:
		var butuh: int = B.butuh_petugas(b.no)
		var sub := "Selesai %s" % _hari(_kapan(b.no)).to_lower() if b.sisa > 0 else "Rusak %d%%" % roundi(b.rusak * 100.0) if b.rusak > 0.005 else "Petugas %d dari %d" % [B.petugas(b.no), butuh] if butuh > 0 else "Berjalan baik"
		return {"id": b.no, "icon": _rupa(b), "name": B.nama(b), "sub": sub, "right": "Tingkat %d" % b.lv if b.lv > 0 else "Baru", "right_col": MERAH if b.rusak > 0.3 or B.petugas(b.no) < butuh else K.GOLD})

func _daftar_antre() -> Array:
	var B: RefCounted = Sekte.bangunan
	var r := []
	for i in B.s.antre.size():
		var b: Dictionary = B.satu(B.s.antre[i])
		r.append({"id": b.no, "icon": _rupa(b), "name": B.nama(b), "sub": ("Sedang dipindah" if b.pindah else "Dibangun" if b.lv == 0 else "Naik ke tingkat %d" % (b.lv + 1)) + ("" if i < B.tukang() else ", menunggu tukang"), "right": _hari(_kapan(b.no)), "dim": i >= B.tukang()})
	return r

func _rupa(b: Dictionary) -> Texture2D: return Art.tex(Bgn.B[b.id][9] + ("_3" if b.lv >= 7 else "_2" if b.lv >= 4 else ""))

## Berapa hari lagi selesai, dengan tukang yang sekarang.
func _kapan(no: int) -> int:
	var B: RefCounted = Sekte.bangunan
	var sisa := {}
	for x: int in B.s.antre: sisa[x] = B.satu(x).sisa
	var hari := 0
	while sisa.has(no):
		hari += 1
		for x: int in sisa.keys().slice(0, B.tukang()):
			sisa[x] -= 1
			if sisa[x] <= 0: sisa.erase(x)
	return hari

# ---------- rincian ----------
func _detail_bangun(id: Variant) -> void:
	if _rencana != "": _rinci_rencana()
	elif id is String: _rinci_baru(id)
	else: _rinci_punya(id)

func _judul(gambar: Texture2D, nama_: String, sub: String, ket: String) -> void:
	var h := K.hbox(22)
	h.add_child(K.pic(gambar, Vector2(160, 92)))
	var v := K.vbox(2)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_child(K.label(nama_, 34, K.PAPER, "judul"))
	v.add_child(K.label(sub, 21, K.JADE))
	v.add_child(K.para(ket, 21, K.MUTED))
	h.add_child(v)
	detail.add_child(h)

## Kegunaan di tingkat lv; bila lv > 1 dibandingkan dengan tingkat sebelumnya.
func _guna(id: String, lv: int, banding: bool) -> void:
	for e: String in Bgn.B[id][10]:
		var x: Array = EFEK.get(e, [])
		if e.begins_with("hasil:"): x = [_nama(e.substr(6)) + " sehari", 1, ""]
		_stat(x[0], ("%s%s  →  " % [_satuan(Bgn.nilai_efek(id, e, lv - 1) * x[1]), x[2]] if banding else "") + _satuan(Bgn.nilai_efek(id, e, lv) * x[1]) + x[2])

func _rinci_baru(id: String) -> void:
	var x: Array = Bgn.B[id]
	detail.add_theme_constant_override("separation", 8)
	_judul(Art.tex(x[9]), x[0], "Tapak %d x %d petak" % [x[2][0], x[2][1]], x[11])
	_guna(id, 1, false)
	if x[8] > 0: _stat("Petugas yang dibutuhkan", "%d murid" % x[8])
	_stat("Lama membangun", "%d hari" % Bgn.hari(id, 1))
	var letak: Dictionary = Sekte.bangunan.letak(id)
	if letak.ok: _stat("Letaknya", _arah(id, letak.petak))
	_bahan(Bgn.biaya(id, 1), true)
	var why := _kenapa(id)
	if Sekte.berdiri and not why.ends_with("sudah sebanyak yang boleh"):
		var h := K.hbox(12)
		var tolak := _kenapa_sendiri(id)
		h.add_child(_tombol_alasan("Pilih tempat sendiri", _pendek(tolak) if tolak != why else "", tolak == "", func() -> void: _mulai(id, -1)))
		h.add_child(_tombol_kejar(id))
		detail.add_child(h)
	_act("Bangun", why == "", _lengkap(why), func() -> void:
		if Sekte.bangunan.bangun(id):
			Sfx.play("palu")
			Bus.toast.emit("%s mulai dibangun" % x[0])
		_segar(true))

## Letak petak itu dilihat dari alun-alun, menurut arah peta.
func _arah(id: String, petak: Vector2i) -> String:
	var d := Vector2(petak) + Vector2(Bgn.B[id][2][0], Bgn.B[id][2][1]) * 0.5 - Vector2(World.tile(World.spawn) if Sekte.bangunan.di_rumah() else Sekte.bangunan.Denah.PUSAT)
	return "%d langkah di %s alun-alun" % [roundi(d.length()), ["timur", "tenggara", "selatan", "barat daya", "barat", "barat laut", "utara", "timur laut"][posmod(roundi(d.angle() / (PI / 4.0)), 8)]]

## Tombol selebar jatahnya dengan alasan di bawahnya bila mati.
func _tombol_alasan(t: String, why: String, hidup: bool, cb: Callable) -> Control:
	var v := K.vbox(2)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	var b := K.button(t, cb)
	b.disabled = not hidup
	b.focus_mode = FOCUS_ALL if hidup else FOCUS_NONE
	v.add_child(b)
	if why != "": v.add_child(K.para(why, 20, K.MUTED))
	return v

# ---------- semua sekaligus ----------
func _isi_alat() -> void:
	for c in alat.get_children(): alat.remove_child(c); c.queue_free()
	var B: RefCounted = Sekte.bangunan
	var kosong := "Belum ada bangunan" if B.daftar().is_empty() else ""
	var kurang: bool = B.daftar().any(func(b: Dictionary) -> bool: return b.id != "aula" and B.boleh_naik(b.no).why.begins_with("Bahannya"))
	var naik := kosong if kosong or B.rencana_naik(false).no else "Bahannya belum cukup" if kurang else "Tidak ada yang bisa dinaikkan selain Main Hall"
	var rapi: String = kosong if kosong else B.rencana_rapi().why
	for x: Array in [["Naikkan semua yang bisa", naik, "naik"], ["Rapikan sekte", rapi, "rapi"]]:
		alat.add_child(_tombol_alasan(x[0], x[1], x[1] == "", func() -> void: _rencana = x[2]; _bongkar = -1; _sisihkan = true; _select(sel); K.focus(body.find_child("jangan", true, false))))

func _rinci_rencana() -> void:
	var B: RefCounted = Sekte.bangunan
	detail.add_theme_constant_override("separation", 10)
	var n := 0
	if _rencana == "rapi":
		n = B.rencana_rapi().petak.size()
		detail.add_child(K.label("Rapikan sekte", 34, K.PAPER, "judul"))
		detail.add_child(K.para("%d bangunan dipindah ke tempatnya menurut denah: Main Hall di utara alun-alun, asrama berderet, bengkel satu gang, pasar dekat gerbang." % n, 25))
		detail.add_child(K.para("Gratis dan selesai besok. Tingkat, petugas, kerusakan, dan pekerjaan tukang tidak berubah. Sesudah ini letak yang lama tidak bisa dikembalikan sekaligus.", 23, K.MUTED))
	else:
		var r: Dictionary = B.rencana_naik(_sisihkan)
		n = r.no.size()
		detail.add_child(K.label("Naikkan %d bangunan" % n, 34, K.PAPER, "judul"))
		if n: detail.add_child(K.para(", ".join(r.no.slice(0, 6).map(func(no: int) -> String: return "%s ke %d" % [Bgn.B[B.satu(no).id][0], B.satu(no).lv + 1])) + (", dan %d lagi" % (n - 6) if n > 6 else ""), 22, K.MUTED))
		else: detail.add_child(K.para("Bahannya hanya cukup kalau jatah Main Hall ikut dipakai.", 23, MERAH))
		if n: detail.add_child(K.label("Biaya semuanya", 24, K.JADE))
		_bahan(r.biaya, true)
		var orang: int = r.no.reduce(func(a: int, no: int) -> int: return a + int(Bgn.B[B.satu(no).id][8]), 0)
		var luang := _luang().size()
		if orang > luang: detail.add_child(K.para("Sesudah naik butuh %d petugas lagi, padahal yang menganggur %s. Tanpa tambahan petugas, hasilnya tetap segitu." % [orang, "%d orang" % luang if luang else "tidak ada"], 22, K.GOLD))
		if B.rencana_naik().cadangan:
			detail.add_child(K.para("Bahan untuk Main Hall berikutnya disisihkan." if _sisihkan else "Bahan untuk Main Hall berikutnya ikut terpakai.", 22, K.MUTED if _sisihkan else K.GOLD))
			var b := K.button("Pakai juga jatah Main Hall" if _sisihkan else "Sisihkan jatah Main Hall", func() -> void: _sisihkan = not _sisihkan; _ulang("jatah"))
			b.name = "jatah"
			detail.add_child(b)
	detail.add_child(K.gap())
	var h := K.hbox(12)
	var tidak := K.button("Jangan", func() -> void: _rencana = ""; _select(sel); K.focus(list.get_child(sel)))
	tidak.name = "jangan"
	h.add_child(tidak)
	action = K.button("Ya, rapikan" if _rencana == "rapi" else "Naikkan %d bangunan" % n, func() -> void:
		if B.rapikan() if _rencana == "rapi" else B.naik_semua(_sisihkan) > 0: Sfx.play("palu")
		_rencana = ""
		_segar(), true)
	action.disabled = n == 0
	action.focus_mode = FOCUS_ALL if n else FOCUS_NONE
	h.add_child(action)
	for b: Button in h.get_children(): b.size_flags_horizontal = SIZE_EXPAND_FILL
	detail.add_child(h)

func _rinci_punya(no: int) -> void:
	var B: RefCounted = Sekte.bangunan
	var b: Dictionary = B.satu(no)
	detail.add_theme_constant_override("separation", 6)      # Sky Palace yang rusak punya baris paling banyak
	var x: Array = Bgn.B[b.id]
	_judul(_rupa(b), x[0], "Tingkat %d dari %d" % [b.lv, x[3]] if b.lv > 0 else "Belum jadi", x[11])
	if _bongkar == no:
		_pasti(no, b)
		return
	if b.rusak > 0.005: _stat("Rusak", "%d%%, diperbaiki tukang tiap hari selama kas cukup" % roundi(b.rusak * 100.0))
	if b.sisa > 0:
		_stat("Sedang dipindah" if b.pindah else "Sedang dibangun" if b.lv == 0 else "Naik ke tingkat %d" % (b.lv + 1), "Selesai " + _hari(_kapan(no)).to_lower())
		if b.lv > 0 and not b.pindah: detail.add_child(K.para("Selama dinaikkan, bangunan ini tetap bekerja.", 21, K.MUTED))
	var butuh: int = B.butuh_petugas(no)
	if butuh > 0: _petugas_(no, butuh)
	var c: Dictionary = B.boleh_naik(no)
	if b.sisa == 0 and b.lv < x[3]:
		_guna(b.id, b.lv + 1, true)
		_stat("Lama menaikkan", "%d hari" % c.hari + (", lalu butuh %d petugas" % (x[8] * (b.lv + 1)) if x[8] > 0 else ""))
		_bahan(c.biaya, true)
	elif b.sisa == 0: _guna(b.id, b.lv, false)
	var h := K.hbox(12)
	var tolak_pindah := "Masih dikerjakan tukang" if b.sisa > 0 else "" if B.di_rumah() else "Pulang dulu"
	var tolak_bongkar := "Main Hall tidak bisa dibongkar" if b.id == "aula" and b.lv > 0 else ""
	for t: Array in [["Pindahkan", tolak_pindah, func() -> void: _mulai(b.id, no)], ["Batalkan" if b.lv == 0 else "Bongkar", tolak_bongkar, func() -> void: _bongkar = no; _select(sel); K.focus(body.find_child("jangan", true, false))]]:
		h.add_child(_tombol_alasan(t[0], t[1], t[1] == "", t[2]))
	if b.sisa == 0 and b.lv < x[3]: h.add_child(_tombol_kejar(b.id, no))
	detail.add_child(K.gap())
	detail.add_child(h)
	if bagian == "antre": return
	if c.why != "": detail.add_child(K.para(_lengkap(c.why), 21, K.GOLD if b.lv >= x[3] else MERAH))
	action = K.button("Naikkan ke tingkat %d" % (b.lv + 1) if b.lv < x[3] else "Sudah paling tinggi", func() -> void:
		if B.naik(no): Sfx.play("palu")
		_segar(true), true)
	action.disabled = not c.ok
	action.focus_mode = FOCUS_ALL if c.ok else FOCUS_NONE
	action.custom_minimum_size.y = 60
	detail.add_child(action)

func _petugas_(no: int, butuh: int) -> void:
	var M: RefCounted = Sekte.murid
	var di: Array = M.petugas(no)
	var luang := _luang()
	_setel("petugas", "Petugas, %d murid menganggur" % luang.size(), "%d / %d" % [di.size(), butuh], [["-1", -1], ["+1", 1], ["Penuhi", butuh]], func(d: int) -> void:
		if d < 0:
			if di: M.beri_tugas(di[-1].no, "")
		else: for m: Dictionary in luang.slice(0, mini(d, butuh - di.size())): M.beri_tugas(m.no, "b:%d" % no)
		_segar_baris())
	var sakit: int = di.size() - Sekte.bangunan.petugas(no)
	if di.is_empty(): return
	# satu baris saja: rincian Sky Palace yang rusak pas setinggi panel
	var l := K.para("%d petugas masih terluka, jadi belum bisa bekerja." % sakit if sakit > 0 else ", ".join(di.slice(0, 6).map(func(m: Dictionary) -> String: return m.nama)) + ("" if di.size() <= 6 else ", dan %d lagi" % (di.size() - 6)), 20, K.GOLD if sakit > 0 else K.MUTED)
	l.max_lines_visible = 1
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	detail.add_child(l)

## Yang bakatnya kecil bekerja dulu, sama seperti isi_otomatis().
func _luang() -> Array:
	var out: Array = Sekte.murid.semua().filter(func(m: Dictionary) -> bool: return m.tugas == "" and m.luka <= 0)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.no < b.no if a.bakat == b.bakat else a.bakat < b.bakat)
	return out

## Isi baris ikut berubah tanpa memindah pilihan; fokusnya dikembalikan _ulang().
func _segar_baris() -> void:
	var g := scroll.scroll_vertical
	_segar()
	scroll.scroll_vertical = g

func _pasti(no: int, b: Dictionary) -> void:
	var B: RefCounted = Sekte.bangunan
	detail.add_child(K.para("Yakin mau %s %s? Yang kembali cuma sekitar empat dari sepuluh bagian biayanya, dan petugasnya pulang ke asrama." % ["membatalkan" if b.lv == 0 else "membongkar", B.nama(b)], 25))
	detail.add_child(K.gap())
	var h := K.hbox(12)
	var tidak := K.button("Jangan", func() -> void: _bongkar = -1; _select(sel); K.focus(list.get_child(sel)))
	tidak.name = "jangan"
	tidak.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(tidak)
	action = K.button("Ya, bongkar", func() -> void:
		_bongkar = -1
		if B.bongkar(no): Sfx.play("wall_crumble")
		_segar(), true)
	action.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(action)
	detail.add_child(h)

func _select(i: int) -> void:
	if i != sel:
		_bongkar = -1
		_rencana = ""
	super(i)

# ---------- menaruh di dunia ----------
func _buat_papan() -> void:
	papan = PanelContainer.new()
	papan.add_theme_stylebox_override("panel", K.box(Color(K.INK, 0.94), K.JADE_DK, 3, Vector2(28, 16)))
	papan.set_anchors_and_offsets_preset(PRESET_CENTER_TOP, PRESET_MODE_MINSIZE, 56)      # bawah layar dipakai pesan
	papan.grow_horizontal = GROW_DIRECTION_BOTH
	papan.custom_minimum_size.x = 1180
	papan.visible = false
	add_child(papan)
	var v := K.vbox(8)
	papan.add_child(v)
	alasan = K.label("", 26)
	alasan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alasan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(alasan)
	var h := K.hbox(16)
	var t := K.para("Ketuk tempatnya, lalu Taruh. Geser jari untuk melihat sekeliling." if Bus.sentuh else "Tetikus atau panah untuk menggeser. Tahan klik kanan untuk melihat sekeliling.", 21, K.MUTED)
	t.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(t)
	taruh_ = K.button(Bus.awalan("interact") + "Taruh", _taruh, true)
	h.add_child(taruh_)
	h.add_child(K.button(Bus.awalan("menu") + "Kembali", _selesai))
	for b in [h.get_child(1), h.get_child(2)]: b.focus_mode = FOCUS_NONE      # papan tombol dipakai menggeser bayangan
	v.add_child(h)

func _mulai(id: String, no: int) -> void:
	get_viewport().gui_release_focus()
	frame.visible = false
	papan.visible = true
	tata = Tata.new()
	tata.id = id
	tata.no = no
	tata.berubah.connect(_tulis_alasan)
	get_tree().get_first_node_in_group("player").get_node("../..").add_child(tata)
	ui.hud.place_toasts()
	queue_redraw()

func _tulis_alasan() -> void:
	var nama_: String = Bgn.B[tata.id][0]
	alasan.text = "%s muat di sini. %s" % [nama_, "Pindahnya gratis, selesai sehari." if tata.no >= 0 else "Selesai kira-kira %d hari." % Bgn.hari(tata.id, 1)] if tata.cek.ok else tata.cek.why + "."
	alasan.add_theme_color_override("font_color", K.JADE if tata.cek.ok else MERAH)
	taruh_.disabled = not tata.cek.ok

func _taruh() -> void:
	if not tata.cek.ok:
		Sfx.play("denied")
		return
	var B: RefCounted = Sekte.bangunan
	var baru: bool = tata.no < 0
	if not (B.bangun(tata.id, tata.petak) if baru else B.pindah(tata.no, tata.petak)): return
	Sfx.play("palu")
	if baru and _kenapa_sendiri(tata.id) == "": tata.periksa()      # masih boleh dan sanggup: langsung taruh satu lagi
	else: _selesai(true)

func _selesai(jadi := false) -> void:
	if tata == null: return
	tata.free()
	tata = null
	papan.visible = false
	frame.visible = true
	ui.hud.place_toasts()
	queue_redraw()
	_segar(not jadi)

func _exit_tree() -> void: if is_instance_valid(tata): tata.free()

func _draw() -> void: if tata == null: super()

func _input(e: InputEvent) -> void:
	if tata == null or not e is InputEventKey or not e.pressed: return
	var arah := Vector2(int(e.is_action("ui_right")) - int(e.is_action("ui_left")), int(e.is_action("ui_down")) - int(e.is_action("ui_up")))
	if arah != Vector2.ZERO: tata.langkah(arah)
	elif e.is_echo(): pass
	elif e.is_action("ui_accept"): _taruh()
	elif e.is_action("menu"): _selesai()
	elif e.keycode == KEY_F11 or e.alt_pressed: return
	get_viewport().set_input_as_handled()

## Jari: geser = melihat sekeliling, ketuk = memindahkan bayangan. Menaruh hanya lewat tombolnya.
func _sentuh(e: InputEvent) -> void:
	var skala: float = tata.get_viewport().get_parent().stretch_shrink / scale.x
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		if not _seret and _dari.distance_to(e.position) < 24.0: return
		_seret = true
		tata.gulir(-e.relative / skala, true)
	elif e is InputEventMouseButton and e.pressed: _dari = e.position
	elif e is InputEventMouseButton:
		if not _seret: tata.arahkan(e.position / skala)
		_seret = false

func _gui_input(e: InputEvent) -> void:
	if tata == null: return
	if Bus.sentuh: return _sentuh(e)
	var skala: float = tata.get_viewport().get_parent().stretch_shrink      # dunia digambar sekian kali lebih kecil dari antarmuka
	if e is InputEventMouseMotion:
		if _seret: tata.gulir(-e.relative / skala, true)
		tata.arahkan(e.position / skala)
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_RIGHT: _seret = e.pressed
		elif e.button_index == MOUSE_BUTTON_LEFT and e.pressed: _taruh()
