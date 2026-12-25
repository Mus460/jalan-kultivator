extends Control
## Layar penuh: title (tiga slot simpanan), roots, settings, tombol, bantuan, menu (jeda), loading, dead, ascend, ending, bab, sejauh. ui.gd membuat satu contoh tiap kali dibuka.
const K := preload("res://ui/kit.gd")
const D := preload("res://logic/data.gd")
const Ringkas := preload("res://logic/cerita/ringkas.gd")
const Aktif := preload("res://logic/jurus/aktif.gd")
const MERAH := Color("ff8a70")
## Cara main: [judul, [[tombol atau tempat, penjelasan], ...]]. "[attack]" diganti tombol yang berlaku.
const BANTUAN := [
	["Bertarung", [["[up] [left] [down] [right]", "Berjalan. Panah juga bisa."], ["Klik kiri / [attack]", "Menebas ke arah kursor. Tebasan ketiga paling keras, dan boleh ditahan."], ["[skill1] [skill2] [skill3] [skill4] [skill5]", "Lima petak jurus, ke arah kursor. Awalnya api, es, petir, angin, dan tanah. Isinya bisa kamu ganti di Dao Tree ([pohon])."],
		["[dash]", "Menghindar, kebal sesaat. Keluar dari lingkaran atau jalur merah di tanah."], ["[heal] / [qi]", "Menelan Healing Pill atau Qi Pill."], ["[meditate]", "Bermeditasi sampai Cultivation penuh. Dekat kristal biru jauh lebih cepat."], ["[meditate], lalu [interact]", "Tidur sampai pagi. Bisa di sekte atau kota, sesudah tengah hari."],
		["[breakthrough]", "Menerobos ke lapis berikutnya. Ranah besar butuh pil dan bertahan dari petir."], ["[agung1] [agung2] [agung3] [agung4]", "Jurus agung, terbuka lewat ranah dan Scripture Pavilion."], ["Unsur", "Hujan memadamkan api, angin membesarkannya. Petir merambat di air, jadi jangan berdiri di sana."]]],
	["Jurus dan senjata", [["[pohon]", "Membuka Dao Tree. Tiap naik tahap, bos besar yang kalah, akhir bab, dan Dao Fruit memberi satu Dao Point untuk membuka simpul."], ["Jenis simpul", "Yang kecil menambah angka, yang besar mengubah cara bertarung, dan ada yang memberi jurus baru. Simpul Dao butuh 3 poin: kuat sekali, tapi ada bayarannya."],
		["Bingung memilih", "Buka Susunan siap pakai di Dao Tree, lalu pilih yang cocok dengan gayamu."], ["Petak jurus", "Lima petak di bawah Dao Tree bebas diisi. Jurus senjata cuma keluar kalau senjatanya sedang kamu pegang."], ["Salah pilih", "Simpul bisa dilepas atau diatur ulang. Gratis sampai bab 3, sesudah itu bayar spirit stone. Tingkat jurusmu tidak ikut hilang."],
		["Senjata", "Ada delapan jenis, dipakai lewat Tas. Tiap siluman punya senjata yang ampuh dan yang kurang mempan. Tempaan berlaku untuk semuanya."], ["[ganti]", "Menukar senjata di tangan dengan senjata siaga, mulai bab 4. Pakai senjata jenis lain dari Tas, dan yang lama jadi siaga."]]],
	["Morning Dew", [["[sekte]", "Halaman Morning Dew, terbuka sejak kamu disuruh memperbaiki dapur di bab 1."], ["Bangunan", "Datangi lalu tekan [interact]. Dapur mempercepat meditasi, kebun memberi bahan tiap hari, balai membuat tugas murid lebih banyak hasilnya, gerbang menahan serbuan."],
		["Berjualan", "Mulai bab 2. Lantern Harbor, Misty Valley, dan Dragonbone Desert punya pasar dan papan pesanan."], ["Murid", "Mulai bab 3. Beri tugas, tunggu satu sampai dua hari, lalu terima hasilnya di halaman yang sama."], ["Serbuan", "Kalau kalah, cuma panen kebun yang hilang sehari. Pulihkan diri, lalu coba lagi."],
		["Karavan dan topeng", "Mulai bab 5. Karavan menjualkan barangmu ke pulau lain, dan topeng membuatmu bisa masuk ke tempat musuh."], ["Sahabat", "Mulai bab 6. Kirim hadiah sekali sehari. Pulau yang bersahabat ikut membantumu bertahan."]]],
	["Sekte", [["[sekte]", "Sejak bab 9 ini halaman sektemu sendiri di benua: semua urusan dari satu tempat."], ["Langkah berikutnya", "Saran di kiri halaman sekte. Ikuti ini kalau bingung."], ["Bangunan", "Main Hall dulu. Biayanya dari gudang sekte, jadi setor uang dan bahan ke sana."],
		["Murid", "Terima calon, lalu beri tugas. Yang menganggur pun tetap makan dan digaji."], ["Misi", "Kirim beberapa murid sekaligus. Regu yang kuat lebih mungkin pulang selamat."], ["[interact] di depan gedung", "Membuka urusan gedung itu. [sapa] untuk menyapa orang di dekatnya."], ["[kabar]", "Kabar dan kejadian yang menunggu keputusanmu."]]],
	["Berjualan", [["Pedagang kota", "Bicara dengan [interact] untuk membeli, menjual, atau menggelar lapak."], ["Harga", "Beli di kota yang barangnya melimpah, jual di kota yang kekurangan. Buku dagang mencatat harga yang pernah kamu lihat."],
		["Lapak", "Pasang harga, lalu tawar-menawar. Gerak tangan pembeli lebih jujur daripada wajahnya."], ["Karavan", "Murid mengantar barang ke kota lain. Di benua butuh Cloud Dock yang ada petugasnya."], ["Pesanan", "Dibayar di atas harga umum bila barangnya datang tepat waktu."], ["Lelang", "Tiap tujuh hari. Tentukan batas tawaranmu sebelum mulai."]]],
	["Perjalanan", [["Tanda emas", "Menunjuk tujuan misi. Rinciannya di jurnal, [jurnal]."], ["[jalan]", "Jalan otomatis ke tujuan misi, juga ke bahan yang harus kamu petik. Untuk kisah sampingan, tekan Jalan ke sana di jurnal."], ["[map]", "Peta. Tab menukar peta daerah dan peta benua."], ["Cloud Boat", "Datangi perahunya, lalu tekan [interact] untuk berlayar ke tempat yang sudah terbuka."], ["Menyeberang", "Di benua, jalan terus sampai tepi untuk masuk ke daerah sebelah."],
		["[fly]", "Terbang di atas pedang, mulai Foundation Establishment. Memakan Qi."], ["Angka merah", "Siluman di daerah itu jauh lebih kuat darimu."], ["[bag]", "Tas: barang, perlengkapan, dan pil."]]],
	["Perang", [["Sebelum berangkat", "Lihat perkiraan menangnya di layar Perang. Murid yang gugur tidak kembali."], ["[perintah1]", "Pasukan maju."], ["[perintah2]", "Pasukan bertahan di tempat."], ["[perintah3]", "Mundur. Dihitung kalah, tapi sisa pasukan selamat."],
		["Bertahan", "Tembok, menara, dan penjaga menentukan nasib rumah saat kamu pergi."], ["Merebut daerah", "Daerah milikmu membayar pajak, tapi bisa direbut balik. Taruh penjaga di sana."], ["Topeng", "Lawan yang meremehkanmu lebih mudah dikejutkan. Pakai lewat halaman sekte."]]],
]
const ROOTS := {
	"api": ["火", "Fire Root", "Mulai dengan Fireball. Ledakannya menyulut rumput dan hutan, dan api menjalar mengikuti angin.", "Terkuat di padang kering. Lemah saat hujan."],
	"es": ["冰", "Ice Root", "Mulai dengan Frost Palm. Musuh membeku di tempat, permukaan air berubah jadi jalan licin.", "Mengendalikan medan. Cocok bila suka bertarung tenang."],
	"petir": ["雷", "Thunder Root", "Mulai dengan Heavenly Thunder. Kerusakan terbesar, dan merambat lewat air ke semua yang ada di dalamnya.", "Sangat kuat, boros Qi. Jangan berdiri di air."],
	"angin": ["風", "Wind Root", "Mulai dengan Gale Slash. Menembus barisan, mendorong musuh, dan membesarkan api.", "Cepat dan murah. Jaga jarak, terus bergerak."],
	"tanah": ["土", "Earth Root", "Mulai dengan Earth Wall. Batu yang menahan musuh dan membelokkan arus banjir.", "Paling aman bertahan. Lebih sabar saat menyerang."],
}
## Ranah sesudah ini kalimatnya di logic/sekte/data/ranah.gd.
const REALM_TEXT := [
	"",
	"Fondasi di tubuhmu sudah kokoh. Mulai sekarang Qi-mu punya tempat menetap.",
	"Inti emas menyala di bawah pusarmu, hangat seperti matahari kecil.",
	"Jiwamu lahir untuk kedua kalinya. Sekarang kamu bisa melihat yang dulu tidak kelihatan.",
	"Langit mengujimu sembilan kali, dan kamu lulus semuanya.",
	"Kamu sudah berdamai dengan kekosongan. Tidak ada lagi yang perlu kamu takuti.",
	"Umurmu tidak ada batasnya lagi. Tapi orang rumah tetap tanya kamu pulang jam berapa.",
]
var ui: Node
var kind := ""
var arg: Variant
var first: Control
var armed := ""   # akar yang menunggu tekan kedua
var _t := 0.0
var _slot: Control      # baris tiga slot di layar judul
var _salin := 0         # slot yang sedang disalin
var _yakin := []        # [tombol, detik ditekan] yang menunggu tekan kedua

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	call("_" + kind)
	if first: K.focus(first)

func _process(dt: float) -> void:
	_t += dt
	if kind in ["ascend", "title", "roots", "settings", "tombol", "bantuan", "bab"]: queue_redraw()
	if kind == "bab" and _t > 5.0: _tutup_bab()

func _draw() -> void:
	match kind:
		"title", "roots": _draw_title()
		"settings", "tombol", "bantuan" when not ui.playing: _draw_title()
		"loading": draw_rect(Rect2(Vector2.ZERO, size), K.INK)
		"dead": draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.02, 0.02, 0.78))
		"ascend": _draw_ascend()
		"bab": _draw_bab()
		"ending": draw_rect(Rect2(Vector2.ZERO, size), Color(K.INK, 0.90))
		_: draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.04, 0.05, 0.66))

func _col(at: Rect2, gap := 12) -> VBoxContainer:
	var v := K.vbox(gap)
	add_child(v)
	v.set_anchors_preset(PRESET_CENTER)
	v.offset_left = at.position.x; v.offset_top = at.position.y
	v.offset_right = at.end.x; v.offset_bottom = at.end.y
	return v

# ---------- judul ----------
func _draw_title() -> void:
	var t := Art.tex("title", Vector2i(480, 270))
	var s := maxf(size.x / 480.0, size.y / 270.0)
	draw_texture_rect(t, Rect2((size - Vector2(480, 270) * s) * 0.5, Vector2(480, 270) * s), false)
	if kind != "title":
		draw_rect(Rect2(Vector2.ZERO, size), Color(K.INK, 0.72))
		return
	for i in 26:   # kelopak persik hanyut
		var sp := 26.0 + (i * 37 % 40)
		var x := fposmod(i * 173.0 + _t * sp * 1.6, size.x + 80) - 40
		var y := fposmod(i * 97.0 + _t * sp + sin(_t * 0.9 + i) * 26.0, size.y + 40) - 20
		draw_rect(Rect2((Vector2(x, y) / 4).floor() * 4, Vector2(8, 4) if fposmod(_t * 1.3 + i, 2.0) < 1.0 else Vector2(4, 8)), Color(0.95, 0.68, 0.74, 0.85))

func _title() -> void:
	var v := K.vbox(0)
	add_child(v)
	v.set_anchors_preset(PRESET_TOP_LEFT)
	v.offset_left = 96; v.offset_top = 64
	var h := K.hbox(26)
	h.add_child(K.seal("修", 96))
	var l := K.label("Jalan Kultivator", 100, K.PAPER, "judul")
	h.add_child(l)
	v.add_child(h)
	var sub := K.label("Laut terus naik, sekte tinggal berlima, dan kamu murid barunya.", 26)
	v.add_child(sub)
	for x in [l, sub]:
		x.add_theme_color_override("font_outline_color", K.INK)
		x.add_theme_constant_override("outline_size", 20 if x == l else 10)
	_susun_slot()
	var row := K.hbox(22)
	add_child(row)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.set_anchors_preset(PRESET_BOTTOM_WIDE)
	row.offset_left = 0; row.offset_right = 0; row.offset_top = -104; row.offset_bottom = -40
	row.add_child(K.button("Pengaturan", func(): ui.open("settings", null, "title")))
	row.add_child(K.button("Cara main", func(): ui.open("bantuan", null, "title")))
	row.add_child(K.button("Keluar", func(): get_tree().quit()))
	for b in row.get_children(): _besar(b, 300, 64)

func _besar(b: Button, lebar: int, tinggi: int) -> void:
	b.custom_minimum_size = Vector2(lebar, tinggi)
	b.add_theme_font_override("font", K.font("judul"))
	b.add_theme_font_size_override("font_size", 30)

func _lama(t: float) -> String: return "%d jam %02d menit" % [int(t / 3600.0), int(fmod(t, 3600.0) / 60.0)]

## fokus = slot yang tombol pertamanya dipegang; 0 = yang terakhir dimainkan.
func _susun_slot(fokus := 0) -> void:
	if _slot: remove_child(_slot); _slot.queue_free()
	_yakin = []
	var isi := range(1, GS.SLOT + 1).map(GS.ringkas)
	var akhir := GS.slot_terakhir(isi)
	_slot = K.hbox(24)
	add_child(_slot)
	_slot.set_anchors_preset(PRESET_BOTTOM_WIDE)
	_slot.offset_left = 96; _slot.offset_right = -96; _slot.offset_top = -548; _slot.offset_bottom = -132
	_slot.grow_vertical = GROW_DIRECTION_BEGIN
	for n in range(1, GS.SLOT + 1):
		var x: Dictionary = isi[n - 1]
		var p := PanelContainer.new()
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		p.add_theme_stylebox_override("panel", K.box(Color(K.INK, 0.92), K.GOLD if n == akhir and not x.is_empty() else K.LINE, 3, Vector2(24, 18)))
		_slot.add_child(p)
		var v := K.vbox(6)
		p.add_child(v)
		var h := K.hbox(12)
		h.add_child(K.label("Slot %d" % n, 24, K.GOLD))
		h.add_child(K.gap())
		if n == akhir and x.get("rusak") == false: h.add_child(K.label("Terakhir dimainkan", 20, K.JADE))
		v.add_child(h)
		var ket := K.para("", 21, MERAH)
		if x.is_empty(): v.add_child(K.label("Belum dipakai", 32, K.MUTED, "judul"))
		elif x.rusak:
			v.add_child(K.label("Tidak terbaca", 32, MERAH, "judul"))
			ket.text = "Berkas simpanan dan cadangannya rusak."
		else:
			for t: Array in [[x.ranah, 30, K.PAPER], [x.bab, 23, K.PAPER], ["%s, hari %d" % [x.tempat, x.hari], 21, K.MUTED], ["Bermain " + _lama(x.lama), 21, K.MUTED]]:
				var l := K.label(t[0], t[1], t[2], "judul" if t[1] == 30 else "isi")
				l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				v.add_child(l)
			if x.cadangan: ket.text = "Berkas utamanya rusak. Yang dipakai cadangannya, mungkin mundur sedikit."
		v.add_child(ket)
		v.add_child(K.gap())
		var b: Button
		if _salin == n: b = K.button("Batal menyalin", func() -> void: _salin = 0; _susun_slot(n))
		elif _salin > 0:
			var tempel := func() -> void:
				var dari := _salin
				_salin = 0
				if not GS.salin_slot(dari, n): Bus.toast.emit("Gagal menyalin simpanan")
				_susun_slot(n)
			b = K.button("Salin slot %d ke sini" % _salin, tempel) if x.is_empty() else _dua_kali("Timpa dengan slot %d" % _salin, ket, "Isi slot %d akan hilang, diganti salinan slot %d. Tekan sekali lagi bila yakin." % [n, _salin], tempel)
		elif x.is_empty() or x.rusak: b = K.button("Perjalanan baru", func() -> void: ui.open("roots", n), x.is_empty() and n == akhir)
		else: b = K.button("Lanjutkan", func() -> void: ui.continue_game(n), n == akhir)
		_besar(b, 0, 60)
		v.add_child(b)
		if n == (fokus if fokus > 0 else akhir):
			first = b
			if fokus > 0: K.focus(b)
		if _salin > 0 or x.is_empty(): continue
		var alat := K.hbox(10)
		if not x.rusak:
			alat.add_child(K.button("Mulai baru", func() -> void: ui.open("roots", n)))
			alat.add_child(K.button("Salin", func() -> void: _salin = n; _susun_slot(n % GS.SLOT + 1)))
		alat.add_child(_dua_kali("Hapus", ket, "Slot %d akan dihapus selamanya. Tekan sekali lagi bila yakin." % n, func() -> void: GS.hapus_slot(n); _susun_slot(n)))
		for a: Button in alat.get_children():
			a.size_flags_horizontal = SIZE_EXPAND_FILL
			a.custom_minimum_size.y = 48
			a.add_theme_font_size_override("font_size", 21)
		v.add_child(alat)
		b.focus_neighbor_bottom = b.get_path_to(alat.get_child(0))
		for i in range(1, alat.get_child_count()):      # tebakan Godot melompat ke tombol lebar di atasnya
			var kiri: Button = alat.get_child(i - 1)
			var kanan: Button = alat.get_child(i)
			kiri.focus_neighbor_right = kiri.get_path_to(kanan)
			kanan.focus_neighbor_left = kanan.get_path_to(kiri)

## Tombol yang baru berjalan pada tekan kedua; di antaranya ket menyebut akibatnya. Klik ganda yang tak sengaja tidak dihitung.
func _dua_kali(teks: String, ket: Label, akibat: String, cb: Callable) -> Button:
	var b := K.button(teks, func() -> void: pass)
	var asal := ket.text
	b.pressed.connect(func() -> void:
		if _yakin and _yakin[0] == b:
			if _t - _yakin[1] > 0.4: cb.call()
			return
		_yakin = [b, _t]
		b.text = "Ya, lanjut"
		ket.text = akibat
		Sfx.play("denied"))
	b.focus_exited.connect(func() -> void:
		if _yakin.is_empty() or _yakin[0] != b: return
		_yakin = []
		b.text = teks
		ket.text = asal)
	return b

# ---------- akar roh ----------
func _roots() -> void:
	var v := _col(Rect2(-860, -470, 1720, 940), 22)
	var t := K.label("Pilih akar rohmu", 60, K.PAPER, "judul")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var warn := "Akar menentukan jurus pertamamu dan jurus mana yang paling kuat. Empat jurus lain tetap bisa dipelajari."
	var slot: int = arg if arg is int else GS.slot
	var lama := GS.ringkas(slot)
	var saved: bool = lama.get("rusak") == false
	warn += "\nDisimpan di slot %d. " % slot + ("Isi lamanya (%s, %s) akan tertimpa." % [lama.ranah, lama.bab] if saved else "Slot ini masih kosong.")
	var s := K.para(warn, 24)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	var row := K.hbox(20)
	row.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(row)
	for id in ROOTS:
		var r: Array = ROOTS[id]
		var col: Color = K.EL_COLOR[id]
		var b := K.button("", func():
			if saved and armed != id:      # simpanan lama hilang: minta tekan dua kali
				armed = id
				s.text = "Tekan %s sekali lagi untuk memulai.\nIsi slot %d akan hilang." % [r[1], slot]
				s.add_theme_color_override("font_color", MERAH)
				Sfx.play("denied")
				return
			ui.begin(id, slot))
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.size_flags_vertical = SIZE_EXPAND_FILL
		b.tooltip_text = ""
		b.add_theme_stylebox_override("normal", K.box(Color(K.INK, 0.94), Color(col, 0.55), 3))
		b.add_theme_stylebox_override("hover", K.box(K.INK2, col, 5))
		b.mouse_entered.connect(b.grab_focus)
		var c := K.vbox(14)
		c.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 24)
		var han := K.label(r[0], 128, col, "segel")
		han.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(han)
		var n := K.label(r[1], 36, K.PAPER, "judul")
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(n)
		c.add_child(K.pic(K.icon(id), Vector2(72, 72)))
		c.add_child(K.para(r[2], 23))
		c.add_child(K.gap())
		c.add_child(K.para(r[3], 21, col))
		b.add_child(c)
		b.focus_entered.connect(func(): b.add_theme_stylebox_override("normal", b.get_theme_stylebox("hover")))
		b.focus_exited.connect(func(): b.add_theme_stylebox_override("normal", K.box(Color(K.INK, 0.94), Color(col, 0.55), 3)))
		row.add_child(b)
		if first == null: first = b
	var foot := K.hbox(20)
	foot.add_child(K.button("Kembali", ui.close))
	foot.add_child(K.gap())
	var hint := K.label("Ketuk untuk memulai" if Bus.sentuh else "Panah kiri/kanan memilih, Enter memulai", 22, K.MUTED)
	foot.add_child(hint)
	v.add_child(foot)

func _loading() -> void:
	var v := _col(Rect2(-500, -120, 1000, 240), 16)
	var t := K.label(str(arg), 48, K.PAPER, "judul")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var tip: String = ["Petir merambat di air. Lihat dulu kakimu berdiri di mana.", "Bermeditasi di dekat spirit vein jauh lebih cepat, apalagi malam hari.",
		"Hujan memadamkan api. Angin membesarkannya.", "Air yang dibekukan bisa diseberangi, asal tidak buru-buru.",
		"Earth Wall bisa membelokkan sungai."].pick_random()
	var l := K.para(tip, 26, K.JADE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)

# ---------- jeda & pengaturan ----------
func _framed(sz: Vector2, title: String, ch: String) -> VBoxContainer:
	var f := Control.new()
	f.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(f)
	f.set_anchors_preset(PRESET_CENTER)
	f.offset_left = -sz.x / 2; f.offset_right = sz.x / 2; f.offset_top = -sz.y / 2; f.offset_bottom = sz.y / 2
	f.draw.connect(func(): K.draw_frame(f, Rect2(Vector2.ZERO, f.size)))
	var v := K.vbox(14)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 48)
	f.add_child(v)
	var h := K.hbox(18)
	h.add_child(K.seal(ch))
	h.add_child(K.label(title, 44, K.PAPER, "judul"))
	v.add_child(h)
	return v

func _menu() -> void:
	var v := _framed(Vector2(1120, 800), "Jeda", "止")
	var h := K.hbox(48)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(h)
	var l := K.vbox(12)
	l.custom_minimum_size.x = 400
	h.add_child(l)
	first = K.button("Lanjutkan", ui.close, true)
	l.add_child(first)
	var save := K.button("Simpan permainan", func():
		if not GS.save_game(): return
		Sfx.play("save")
		get_viewport().gui_get_focus_owner().text = "Tersimpan")
	save.disabled = GS.tribulation
	l.add_child(save)
	l.add_child(K.button("Pohon jurus%s" % (" (%d)" % GS.dao.poin() if GS.dao.poin() > 0 else ""), func(): ui.open("pohon", null, "menu")))
	l.add_child(K.button("Cara main", func(): ui.open("bantuan", null, "menu")))
	l.add_child(K.button("Pengaturan", func(): ui.open("settings", null, "menu")))
	l.add_child(K.button("Simpan, lalu ke layar judul", ui.to_title))
	l.add_child(K.button("Simpan, lalu keluar", ui.save_quit))
	l.add_child(K.gap())
	l.add_child(K.para("Slot %d, bermain %s" % [GS.slot, _lama(GS.play_time)], 20, K.MUTED))
	l.add_child(K.para("Musik: Kevin MacLeod (incompetech.com) dan Shane Ivers (silvermansound.com), CC BY 4.0", 18, K.MUTED))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 28)
	g.add_theme_constant_override("v_separation", 6)
	h.add_child(g)
	for p in [["[up] [left] [down] [right]", "Berjalan"], ["[attack] / klik kiri", "Menebas"], ["[skill1] [skill2] [skill3] [skill4] [skill5]", "Jurus, ke arah kursor"], ["[ganti]", "Ganti senjata siaga (mulai bab 4)"], ["[dash]", "Menghindar"], ["[meditate]", "Bermeditasi (ketuk atau tahan)"],
			["[breakthrough]", "Menerobos ranah"], ["[fly]", "Terbang (dari Foundation)"], ["[jalan]", "Jalan otomatis ke misi"], ["[interact]", "Bicara, petik, tambang"], ["[heal] / [qi]", "Healing Pill / Qi Pill"], ["[bag] / [map] / [jurnal]", "Tas / Peta / Jurnal"], ["[pohon]", "Pohon jurus, senjata, petak"], ["[menu]", "Jeda, tutup panel"]] + ([["[sekte] / [kabar]", "Sekte / Kabar"], ["[agung1] [agung2] [agung3] [agung4]", "Jurus agung"]] if Sekte.berdiri else []):
		g.add_child(K.label(Bus.isi_judul(p[0]), 23, K.GOLD))
		g.add_child(K.label(Bus.isi_tombol(p[1]), 23))

func _settings() -> void:
	var v := _framed(Vector2(1040, 1010), "Pengaturan", "調")
	v.add_theme_constant_override("separation", 8)
	for p in [["master", "Volume utama"], ["music", "Musik"], ["sfx", "Efek suara"]]:
		var h := K.hbox(20)
		var l := K.label(p[1], 25); l.custom_minimum_size.x = 260
		h.add_child(l)
		var s := HSlider.new()
		s.max_value = 100; s.step = 5
		s.value = ui.cfg[p[0]] * 100.0
		s.size_flags_horizontal = SIZE_EXPAND_FILL
		s.custom_minimum_size = Vector2(0, 48)
		s.add_theme_stylebox_override("focus", K.box(Color.TRANSPARENT, K.GOLD, 3))
		var n := K.label("%d%%" % int(s.value), 24, K.JADE); n.custom_minimum_size.x = 80
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		s.value_changed.connect(func(x: float): n.text = "%d%%" % int(x); ui.set_cfg(p[0], x / 100.0); Sfx.play("click"))
		s.focus_entered.connect(func(): l.add_theme_color_override("font_color", K.GOLD))
		s.focus_exited.connect(func(): l.add_theme_color_override("font_color", K.PAPER))
		h.add_child(s); h.add_child(n)
		v.add_child(h)
		if first == null: first = s
	_choice(v, "Gaya gambar", "gaya", [[2, "3D (contoh: Cloudrest Peak)"], [1, "2,5D"], [0, "Klasik (ringan)"]])
	if not Bus.sentuh: _choice(v, "Tampilan", "full", [[false, "Jendela"], [true, "Layar penuh"]])
	_choice(v, "Kilat & guncangan", "kurangi", [[false, "Penuh"], [true, "Dikurangi"]])
	_choice(v, "Petunjuk pemula", "petunjuk", [[true, "Tampil"], [false, "Sembunyi"]])
	_choice(v, "Ringkasan cerita", "ringkas", [[true, "Saat melanjutkan"], [false, "Hanya di jurnal"]])
	if not Bus.sentuh: _choice(v, "Jendela ditinggal", "jeda", [[true, "Jeda sendiri"], [false, "Jalan terus"]])
	_choice(v, "Skala mutu", "quality", [[0, "Hemat"], [1, "Sedang"], [2, "Tinggi"]])
	if ui.playing: _choice(v, "Kesulitan", "", [["santai", "Santai"], ["biasa", "Biasa"], ["berat", "Berat"]], GS.kesulitan, func(x: String) -> void: GS.kesulitan = x)
	v.add_child(K.para("Santai: luka yang kamu terima 0,6 kali dan mati tidak mengurangi kultivasi. Berat: luka 1,4 kali. Hadiahnya sama saja." if ui.playing else "Tingkat kesulitan dipilih di sini sesudah permainan berjalan, karena tersimpan di tiap slot.", 20, K.MUTED))
	v.add_child(K.para("Hemat: 30 bingkai per detik, pakai bila perangkat panas. Sedang: 60. Tinggi: mengikuti layar.", 20, K.MUTED))
	v.add_child(K.gap())
	var kaki := K.hbox(12)
	if not Bus.sentuh: kaki.add_child(K.button("Ubah tombol", func(): ui.open("tombol", null, "settings")))
	kaki.add_child(K.button("Selesai", ui.close, true))
	for b in kaki.get_children(): b.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_child(kaki)

# ---------- tombol & bantuan ----------
var _tunggu := ""            # tindakan yang sedang diganti tombolnya
var _tombol_ := {}           # tindakan -> Button
var _ket: Label
func _tombol() -> void:
	var v := _framed(Vector2(1720, 940), "Ubah tombol", "鍵")
	_ket = K.para("", 23)
	v.add_child(_ket)
	var h := K.hbox(36)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(h)
	var semua := Bus.KEYS.keys()
	var tinggi := ceili(semua.size() / 3.0)
	for i in semua.size():
		if i % tinggi == 0:
			h.add_child(K.vbox(6))
			h.get_child(-1).size_flags_horizontal = SIZE_EXPAND_FILL
		var a: String = semua[i]
		var r := K.hbox(12)
		var l := K.label(Bus.nama(a), 23); l.size_flags_horizontal = SIZE_EXPAND_FILL
		var b := K.button("", func() -> void:
			_batal_tunggu()
			_tunggu = a
			_tombol_[a].text = "Tekan..."
			_kata("Tekan tombol baru untuk %s. Esc untuk batal." % Bus.nama(a), K.GOLD))
		b.custom_minimum_size = Vector2(170, 50)
		b.focus_exited.connect(_batal_tunggu)
		_tombol_[a] = b
		r.add_child(l); r.add_child(b)
		h.get_child(-1).add_child(r)
		if first == null: first = b
	var kaki := K.hbox(12)
	kaki.add_child(K.button("Kembalikan ke bawaan", func() -> void:
		ui.set_cfg("tombol", {})
		_batal_tunggu()
		_kata("Semua tombol kembali ke bawaan.", K.JADE)))
	kaki.add_child(K.button("Selesai", ui.close, true))
	for b in kaki.get_children(): b.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_child(kaki)
	_batal_tunggu()

func _kata(t: String, warna := K.MUTED) -> void:
	_ket.text = t
	_ket.add_theme_color_override("font_color", warna)

func _batal_tunggu() -> void:
	_tunggu = ""
	for a: String in _tombol_: _tombol_[a].text = Bus.tombol(a)
	_kata("Pilih tindakan, lalu tekan tombol barunya. Tombol panah, klik kiri, dan Esc selalu berlaku.")

## Tombol yang sudah dipakai ditukar tempat, jadi tidak pernah ada dua tindakan di satu tombol.
func _ganti_tombol(k: int) -> void:
	var a := _tunggu
	var punya: Variant = Bus.KEYS.keys().filter(func(b: String) -> bool: return b != a and Bus.kode(b) == k).pop_back()
	if Bus.terlarang(k) or punya and Bus.kode(a) == KEY_ESCAPE:
		Sfx.play("denied")
		_kata("Tombol %s %s" % [Bus.nama_tombol(k), "dipakai untuk %s. Ganti yang itu dulu." % Bus.nama(punya) if punya else "dipakai layar permainan. Pilih tombol lain."], MERAH)
		return
	var baru: Dictionary = ui.cfg.tombol.duplicate()
	if punya: baru[punya] = Bus.kode(a)
	baru[a] = k
	ui.set_cfg("tombol", baru)
	Sfx.play("click")
	_batal_tunggu()
	_kata("%s sekarang untuk %s.%s" % [Bus.tombol(a), Bus.nama(a), " %s pindah ke %s." % [Bus.nama(punya), Bus.tombol(punya)] if punya else ""], K.JADE)

func _bantuan() -> void:
	var v := _framed(Vector2(1560, 900), "Cara main", "知")
	var h := K.hbox(40)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(h)
	var kiri := K.vbox(12)
	kiri.custom_minimum_size.x = 280
	h.add_child(kiri)
	var isi := K.vbox(16)
	isi.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(isi)
	for x: Array in BANTUAN:
		var b := K.button(x[0], func() -> void: pass)
		b.focus_entered.connect(func() -> void:
			for c in isi.get_children(): isi.remove_child(c); c.queue_free()
			for y: Array in x[1]:
				var r := K.hbox(20)
				var l := K.para(Bus.isi_judul(y[0]), 23, K.GOLD)
				l.size_flags_horizontal = SIZE_FILL
				l.size_flags_vertical = SIZE_SHRINK_BEGIN
				l.custom_minimum_size.x = 270
				r.add_child(l)
				r.add_child(K.para(Bus.isi_tombol(y[1]), 23))
				isi.add_child(r)
			for c in kiri.get_children(): c.modulate = Color.WHITE if c == b else Color(0.7, 0.7, 0.75))
		kiri.add_child(b)
		if first == null: first = b
	v.add_child(K.button("Selesai", ui.close, true))

func _choice(v: Control, title: String, key: String, opts: Array, kini: Variant = ui.cfg.get(key), pilih := Callable()) -> void:
	var h := K.hbox(12)
	var l := K.label(title, 25); l.custom_minimum_size.x = 260
	h.add_child(l)
	var grp := ButtonGroup.new()
	for o in opts:
		var b := K.button(o[1], pilih.bind(o[0]) if pilih else ui.set_cfg.bind(key, o[0]))
		b.toggle_mode = true
		b.button_group = grp
		b.button_pressed = kini == o[0]
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.add_theme_stylebox_override("normal", K.box(K.INK3, K.LINE, 2))
		b.add_theme_stylebox_override("pressed", K.btn_box(Color(1.25, 1.25, 1.25)))
		b.add_theme_stylebox_override("hover_pressed", K.btn_box(Color(1.35, 1.35, 1.35)))
		h.add_child(b)
		if h.get_child_count() > 2:      # barisnya rapat: tebakan Godot bisa melompat ke baris sebelah
			var kiri: Button = h.get_child(-2)
			kiri.focus_neighbor_right = kiri.get_path_to(b)
			b.focus_neighbor_left = b.get_path_to(kiri)
	v.add_child(h)

# ---------- mati, naik ranah, tamat ----------
func _dead() -> void:
	var v := _col(Rect2(-500, -230, 1000, 460), 20)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var s := K.seal("死", 96); s.size_flags_horizontal = SIZE_SHRINK_CENTER
	v.add_child(s)
	var t := K.label("Ragamu tumbang", 72, K.PAPER, "judul")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var p := K.para(str(arg), 26)
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(p)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.6)

func _ascend() -> void:
	var r: int = clampi(int(arg), 0, D.Ranah.R.size() - 1)
	var v := _col(Rect2(-560, 90, 1120, 420), 12)
	var t := K.label(D.Ranah.R[r][0], 78, K.PAPER, "judul")
	var s := K.para(REALM_TEXT[r] if r < REALM_TEXT.size() else D.Ranah.R[r][2], 28, K.GOLD)
	var gains := "Darah %s     Qi %s     Serangan %s" % [K.num(GS.max_hp()), K.num(GS.max_qi()), K.num(GS.atk())]
	var g := K.label(gains, 26, K.JADE)
	for l in [t, s, g]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	if r == 1:
		var f := K.label("Tekan %s untuk terbang di atas pedang" % Bus.tombol("fly"), 24)
		f.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(f)
	first = K.button("Buka mata", ui.close, true)
	first.size_flags_horizontal = SIZE_SHRINK_CENTER
	first.custom_minimum_size = Vector2(280, 60)
	v.add_child(first)
	v.modulate.a = 0.0
	create_tween().tween_property(v, "modulate:a", 1.0, 0.8).set_delay(0.7)

func _draw_ascend() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(K.INK, minf(_t * 1.6, 0.88)))
	var c := size * 0.5 + Vector2(0, -170)
	var r: int = clampi(int(arg), 0, D.Ranah.R.size() - 1)
	for i in 36:   # sinar tinta
		var a := TAU * i / 36.0 + _t * 0.05
		var l := (330.0 + 110.0 * sin(i * 2.7 + _t)) * clampf(_t - 0.3, 0.0, 1.0)
		if l > 215.0: draw_line(c + Vector2.from_angle(a) * 215.0, c + Vector2.from_angle(a) * l, Color(K.GOLD, 0.22), 6.0)
	var end := clampf(_t / 0.9, 0.0, 1.0) * TAU * 0.94   # enso: satu sapuan kuas
	var n := int(end / TAU * 90.0)
	var prev := PackedVector2Array()
	for i in n:
		var d := Vector2.from_angle(-PI * 0.65 + TAU * i / 90.0)
		var w := 14.0 * (1.0 - 0.75 * i / 90.0) + 1.6 * sin(i * 0.9)
		var now := PackedVector2Array([c + d * (180.0 + w), c + d * (180.0 - w)])
		if prev: draw_colored_polygon(PackedVector2Array([prev[0], now[0], now[1], prev[1]]), K.CIN)
		prev = now
	var z := clampf((_t - 0.5) * 3.0, 0.0, 1.0)
	if z > 0.0: K.text_mid(self, "segel", D.Ranah.R[r][1], c, int(lerpf(320, 200, z)), Color(K.PAPER, z))

# ---------- judul bab ----------
func _bab() -> void:
	var v := _col(Rect2(-760, 60, 1520, 260), 6)
	for p in [["Bab %d" % arg, 30, K.GOLD], [D.BAB[arg - 1].JUDUL, 64, K.PAPER]]:
		var l := K.para(p[0], p[1], p[2])
		l.add_theme_font_override("font", K.font("judul"))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	v.modulate.a = 0.0
	create_tween().tween_property(v, "modulate:a", 1.0, 0.8).set_delay(0.5)
	Sfx.play("gong", Vector2.INF, -8.0)

## 1..39 dalam aksara Han.
static func _angka(n: int) -> String:
	var s := "" if n % 10 == 0 else "一二三四五六七八九"[n % 10 - 1]
	return s if n < 10 else ("" if n < 20 else "一二三"[n / 10 - 1]) + "十" + s

## Goresan kuas di bawah angka bab, seperti sampul gulungan.
func _draw_bab() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), K.INK)
	var c := size * 0.5 + Vector2(0, -90)
	K.text_mid(self, "segel", _angka(int(arg)), c + Vector2(0, -60), 230 if int(arg) <= 10 else 180, Color(K.PAPER, clampf(_t * 1.4, 0.0, 1.0)))
	var n := int(clampf(_t / 0.7, 0.0, 1.0) * 120.0)
	for i in n:
		var u := i / 119.0
		var h := 13.0 * sin(PI * pow(u, 0.55)) + 1.5 * sin(i * 1.7) + 2.0
		draw_rect(Rect2(c.x - 330 + u * 660, c.y + 112 - h * 0.5 - 10.0 * sin(PI * u), 6.0, h), K.CIN if (i * 7) % 11 or u < 0.6 else K.CIN_DK)

func _input(e: InputEvent) -> void:
	if _tunggu != "" and e is InputEventKey and e.pressed and not e.echo:
		get_viewport().set_input_as_handled()
		if e.keycode == KEY_ESCAPE: _batal_tunggu()
		else: _ganti_tombol(e.physical_keycode if e.physical_keycode else e.keycode)
		return
	if not kind in ["bab", "sejauh"] or not e.is_pressed() or e.is_echo() or not (e is InputEventKey or e is InputEventMouseButton): return
	get_viewport().set_input_as_handled()
	if _t > 0.5 or kind == "sejauh": _tutup_bab()

func _tutup_bab() -> void:
	if ui.panel == self: ui.close()

# ---------- sejauh ini ----------
## Pengingat singkat saat melanjutkan simpanan. Tombol atau klik apa pun menutupnya.
func _sejauh() -> void:
	var v := _framed(Vector2(1160, 600), "Sejauh ini", "憶")
	v.minimum_size_changed.connect(func() -> void:      # bingkainya mengikuti panjang cerita
		var t := v.get_combined_minimum_size().y * 0.5 + 60.0
		v.get_parent().offset_top = -t
		v.get_parent().offset_bottom = t)
	v.add_child(K.label(GS.bab_sekarang(), 24, K.JADE))
	for t: String in Ringkas.sejauh_ini(): v.add_child(K.para(t, 26))
	if Ringkas.bersama() != "": v.add_child(K.para(Ringkas.bersama(), 24, K.JADE))
	v.add_child(K.gap())
	var q := GS.quest_info()
	v.add_child(K.label("Kamu sekarang di %s, hari %d." % [D.PETA[World.peta].nama, World.day], 24, K.MUTED))
	v.add_child(K.label("Tujuanmu: " + q.title, 28, K.GOLD, "judul"))
	v.add_child(K.para(q.desc, 24))
	var l := K.label("Ketuk layar untuk mulai" if Bus.sentuh else "Tekan tombol apa saja untuk mulai", 22, K.JADE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(l)

func _ending() -> void:
	var dua: bool = arg == "tamat2"
	var v := _framed(Vector2(1100, 880 if dua else 800), "Tamat" if dua else "Akhir babak pertama", "終")
	v.add_child(K.para("Langit tidak lagi menagih siapa pun. Hujan turun pelan di Cloudrest, dan di bangku yang miring itu selalu ada yang mau bergeser." if dua else "Langit yang robek sudah menutup, sembilan nadi hidup lagi, dan bangku di beranda masih saja basah.", 28))
	if dua: v.add_child(K.para("%s berdiri dengan %d murid, %d daerah, dan %d anak yang memanggilmu pulang untuk makan." % [Sekte.nama, Sekte.murid.jumlah(), Sekte.wilayah.milik("kita").size(), Sekte.keluarga.anak().size()] if not Sekte.keluarga.anak().is_empty() else "%s berdiri dengan %d murid dan %d daerah. Semua orang hafal di mana cangkirmu ditaruh." % [Sekte.nama, Sekte.murid.jumlah(), Sekte.wilayah.milik("kita").size()], 28, K.JADE))
	if not dua or GS.pasangan != "": v.add_child(K.para({"laras": "Hong Ling masih menghitung lentera setiap malam. Kalau hitungannya kebetulan benar, kalian berdua pura-pura tidak sadar.", "bayu": "Lin Feng menulis buku lelucon. Sekte tetangga memakainya untuk melatih kesabaran murid.",
		"kirana": "Bai Xue selalu bangun sebelum matahari terbit karena takut ketinggalan pagi. Sampai sekarang belum pernah ketinggalan.",
		"lian": "Zhao Lian masih mencatat semua pengeluaran rumah. Di halaman terakhir ada satu baris tanpa angka: tidak ada yang perlu dikurangi.",
		"shuo": "Yan Shuo memasak buat satu sekte setiap malam. Masakannya tetap keasinan sedikit, tapi belum pernah ada sisa."}.get(GS.pasangan, "Rumahmu selalu ramai, dan semua orang di dalamnya hafal di mana cangkirmu ditaruh."), 28))
	if dua: v.add_child(K.para("Siang hari kamu jadi langit. Malamnya kamu tetap pulang." if GS.bendera.has("akhir_takhta") else "Semua sekte bergiliran menahan langit. Jadwalnya ditempel di sebelah jadwal cuci piring." if GS.bendera.has("akhir_pilar") else "Pintu langit sekarang terbuka dua arah."))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 60)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	var kills := 0
	for k in GS.counts: if D.ENEMIES.has(k): kills += int(GS.counts[k])
	for p in [["Akar roh", ROOTS.get(GS.root_element, ["", "-"])[1]], ["Hari dilalui", str(World.day)], ["Waktu bermain", _lama(GS.play_time)],
			["Musuh dikalahkan", str(kills)], ["Tempaan senjata", "+%d" % GS.sword], ["Jurus dikuasai", "%d dari %d" % [GS.skills.size() + GS.dao.jurus_terbuka().size(), D.SKILLS.size() + Aktif.AKTIF.size()]], ["Kisah sampingan", "%d dari %d" % [GS.sampingan.values().count(-1), D.SIDE.size()]]]:
		g.add_child(K.label(p[0], 25, K.GOLD)); g.add_child(K.label(p[1], 25))
	v.add_child(K.gap())
	first = K.button("Lanjut bermain", ui.close, true)
	v.add_child(first)
	v.add_child(K.button("Simpan, lalu ke layar judul", ui.to_title))
