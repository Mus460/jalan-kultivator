extends "res://logic/sekte/modul.gd"
## Prajurit dan perang sekte pemain. s.p = rombongan yang berjalan atau bertempur:
## {no, wilayah, menyerang, faksi, berangkat, tiba, tempur (hari mulai, 0 = belum), kita {prajurit, murid}, lawan {prajurit, jago, dp}, cerita, ulang, panji, bekal, balik {no: tugas sebelum berangkat}}.
## Undian memakai satu rumus untuk semua: ramalan() persis peluang yang dipakai selesaikan().
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Ranah := preload("res://logic/sekte/data/ranah.gd")
const HARGA := 20           # merekrut satu prajurit
const UPAH := 1             # per prajurit per hari, sama untuk semua faksi
const BEKAL := 4            # per prajurit yang berangkat menyerang
const BEKAL_MURID := 20
const DASAR_MUAT := 10      # tempat prajurit tanpa barak
const PEMAIN := 2.0         # ketua yang hadir sendiri bernilai dua orang seranahnya
const NAMA_LAIN := {"langit": "Heavenly Court", "kun": "Pasukan Pangeran Kun", "": "Perampok"}      # penyerang yang bukan faksi benua

func baru() -> void: s = {"prajurit": 0, "no": 0, "p": [], "menang": 0, "bertahan": 0, "kalah": 0, "gagal": 0, "tenang": 0, "rampok": 0, "mulai": 0, "usai": [], "misi": "", "bertahan_misi": 0}

func siap() -> void:
	if not Bus.pertempuran_usai.is_connected(_usai): Bus.pertempuran_usai.connect(_usai)
func _usai(h: Dictionary) -> void: selesaikan(int(h.get("no", -1)), h)

# ---------- Rumus bersama ----------
static func daya_pasukan(p: Dictionary) -> float:
	var n: float = p.prajurit * p.get("dp", 25.0)
	for j: Dictionary in p.jago: n += Ranah.daya(j.tahap)
	return n
static func peluang(a: float, b: float) -> float:
	if a <= 0.0: return 0.0
	return clampf(1.0 / (1.0 + pow(maxf(b, 0.001) / a, 2.2)), 0.02, 0.98)
## Prajurit yang gugur. Makin timpang, makin berat bagi yang kalah dan makin ringan bagi yang menang; tidak pernah nol.
static func korban(n: int, menang: bool, p: float) -> int:
	if n <= 0: return 0
	return clampi(roundi(n * (0.08 + 0.3 * (1.0 - p) if menang else 0.35 + 0.3 * (1.0 - p))), 1, n)

func nama_faksi(id: String) -> String:
	return Sekte.faksi.F[id].nama if Sekte.faksi.F.has(id) else NAMA_LAIN.get(id, "Pasukan asing")

# ---------- Prajurit ----------
func prajurit() -> int: return s.prajurit
func kapasitas() -> int: return DASAR_MUAT + int(Sekte.bangunan.efek("prajurit"))
func daya_satu() -> float: return Sekte.wilayah.daya_prajurit()
func tambah(n: int) -> void: s.prajurit = maxi(0, s.prajurit + n)      # pulang dari tugas, hadiah cerita; boleh melewati daya tampung
func kurang(n: int) -> bool:
	if n < 0 or n > s.prajurit: return false
	s.prajurit -= n
	return true

func rekrut(n: int) -> Dictionary:
	if not Sekte.berdiri: return _tolak("Sektemu belum berdiri")
	if n < 1: return _tolak("Pilih jumlahnya dulu")
	if s.prajurit + n > kapasitas(): return _tolak("Barak cuma muat %d prajurit" % kapasitas())
	if not Sekte.kas.bayar(n * HARGA, "perang"): return _tolak("Kas sekte kurang untuk merekrut %d prajurit" % n)
	s.prajurit += n
	Bus.sekte_berubah.emit()
	return {"ok": true, "why": ""}
func _tolak(why: String) -> Dictionary: return {"ok": false, "why": why}

func _di_luar() -> int:
	var n := 0
	for w: String in Sekte.wilayah.milik("kita"): if w != Wil.RUMAH: n += Sekte.wilayah.s.w[w].prajurit      # info() ikut menghitung kepala daerah
	for p: Dictionary in s.p: if p.menyerang: n += p.kita.prajurit
	return n
func _garnisun(w: String) -> Dictionary: return Sekte.wilayah.info(w).get("garnisun", {})

func muat_wilayah(tambahan := 1) -> bool:
	return Sekte.wilayah.luar() + tambahan + s.p.filter(func(p: Dictionary) -> bool: return p.menyerang).size() <= Sekte.wilayah.batas()

# ---------- Murid ----------
## Murid yang membela daerah w kalau diserang sekarang.
func _pembela(w: String) -> Array:
	var out := []
	for m: Dictionary in Sekte.murid.semua():
		if (m.tugas == "garnisun:" + w or w == Wil.RUMAH and not m.tugas.begins_with("garnisun:") and (m.tugas != "ikut" or _pemain_di(w))) and Sekte.murid.boleh_tempur(m): out.append(m.no)
	return out
func _daya_murid(daftar: Array) -> float:
	var n := 0.0
	for no: int in daftar: if not Sekte.murid.satu(no).is_empty(): n += Sekte.murid.daya(no)
	return n

# ---------- Daya ----------
func daya_total() -> float:
	return (s.prajurit + _di_luar()) * daya_satu() + Ranah.daya(GS.stage) * PEMAIN + Sekte.murid.daya_semua()

func _penolong(w: String) -> Array:
	return Sekte.faksi.kawan_kita().filter(func(id: String) -> bool: return Sekte.wilayah.milik(id).any(func(x: String) -> bool: return Wil.jarak(x, w) <= 3))
func _bantuan(w: String, dasar: float) -> float:
	var n := 0.0
	for id: String in _penolong(w): n += Sekte.faksi.daya(id) * 0.08
	return minf(n, dasar * 0.4)
func _bela(w: String) -> Dictionary: return {"prajurit": s.prajurit if w == Wil.RUMAH else int(_garnisun(w).get("prajurit", 0)), "murid": _pembela(w)}
## Daya bertahan satu daerah kita tanpa kehadiran pemain, sudah termasuk kawan yang datang menolong. Rumah hanya menghitung murid yang benar-benar ada di sana (20 = penghuni biasa).
func daya_jaga(w: String) -> float:
	var n: float = (20.0 + s.prajurit * daya_satu() + _daya_murid(_pembela(w))) * (1.0 + Sekte.bangunan.efek("bertahan")) if w == Wil.RUMAH else Sekte.wilayah.daya_tahan(w)
	return n + _bantuan(w, n)

## Tokoh yang sedang bertempur di peta ini digambar medan_perang.gd, jadi warga bernama sama jangan ikut berdiri di sana.
func tokoh_tempur(id: String) -> bool:
	return s.p.any(func(p: Dictionary) -> bool: return p.tempur > 0 and p.wilayah == GS.peta and p.kita.murid.any(func(no: int) -> bool: return Sekte.murid.satu(no).get("tokoh", "") == id))

func _pemain_di(w: String) -> bool: return GS.playing and GS.peta == w and GS.hp > 0.0

func _satu(no: int) -> Dictionary:
	for p: Dictionary in s.p: if p.no == no: return p
	return {}
## Susunan dua pihak saat ini; sesudah pertempuran mulai susunannya beku.
func _susun(p: Dictionary) -> void:
	if p.tempur > 0: return
	if p.menyerang:
		p.kita.murid = p.kita.murid.filter(func(no: int) -> bool: return not Sekte.murid.satu(no).is_empty())
		p.lawan = Sekte.faksi.jaga(p.wilayah)
	else: p.kita = _bela(p.wilayah)

func _daya_dua(p: Dictionary) -> Array:
	_susun(p)
	var a: float = daya_jaga(p.wilayah) if not p.menyerang else (p.kita.prajurit * daya_satu() + _daya_murid(p.kita.murid)) * (1.1 if p.panji else 1.0)
	var b: float = Sekte.wilayah.daya_tahan(p.wilayah) if p.menyerang else daya_pasukan(p.lawan)
	if _pemain_di(p.wilayah): a += Ranah.daya(GS.stage) * PEMAIN
	return [a, b]

func ramalan(no: int) -> float:
	var p := _satu(no)
	if p.is_empty(): return 0.0
	var d := _daya_dua(p)
	return peluang(d[0], d[1])

## Ramalan sebelum berangkat, untuk panel perang.
func taksir(w: String, n: int, murid: Array) -> float:
	var a: float = n * daya_satu() + _daya_murid(murid) + (Ranah.daya(GS.stage) * PEMAIN if _pemain_di(w) else 0.0)
	return peluang(a * (1.1 if Sekte.kas.gudang("panji") > 0 else 1.0), Sekte.wilayah.daya_tahan(w))

func jalan() -> Array: return s.p.duplicate(true)
func ancaman() -> Array:
	var out := []
	for p: Dictionary in s.p: if not p.menyerang: out.append({"no": p.no, "id": p.wilayah, "faksi": p.faksi, "tiba": p.tiba, "tempur": p.tempur > 0, "daya": daya_pasukan(p.lawan)})
	return out

## Satu kalimat untuk satu serangan, sama di kabar dan di HUD. a = isi ancaman().
func kalimat(a: Dictionary) -> String:
	var n: int = a.tiba - Sekte.hari
	return "%s menuju %s, tiba %s" % [nama_faksi(a.faksi), Wil.nama(a.id), "hari ini" if n <= 0 else "besok" if n == 1 else "%d hari lagi" % n]

# ---------- Menyerang ----------
func boleh_serang(w: String, n: int, murid: Array) -> Dictionary:
	if not Sekte.berdiri: return _tolak("Sektemu belum berdiri")
	if not Wil.ada(w): return _tolak("Daerah itu tidak ada")
	var pemilik: String = Sekte.wilayah.pemilik(w)
	if pemilik == "kita": return _tolak("Daerah ini sudah milikmu")
	if not Sekte.wilayah.bertetangga_kita(w): return _tolak("Terlalu jauh. Ambil dulu daerah di sebelahnya")
	if pemilik != "" and Sekte.faksi.status(pemilik) != "perang": return _tolak("Nyatakan perang dulu pada %s" % nama_faksi(pemilik))
	if s.p.any(func(p: Dictionary) -> bool: return p.menyerang and p.wilayah == w): return _tolak("Pasukanmu sudah menuju ke sana")
	if not muat_wilayah(): return _tolak("Main Hall belum sanggup mengurus daerah lagi. Naikkan tingkatnya dulu")
	if bertempur(): return _tolak("Tunggu pertempurannya selesai dulu")
	if n < 0 or n > s.prajurit: return _tolak("Prajurit di rumah cuma %d" % s.prajurit)
	for no: int in murid:
		var m: Dictionary = Sekte.murid.satu(no)
		if m.is_empty() or not Sekte.murid.boleh_tempur(m) or m.tugas.begins_with("garnisun:"): return _tolak("%s belum bisa ikut bertempur" % m.get("nama", "Murid itu"))
	if n == 0 and murid.is_empty(): return _tolak("Pilih dulu siapa yang berangkat")
	if Sekte.kas.isi() < bekal(n, murid.size()): return _tolak("Bekalnya %d spirit stone, kas sekte tidak cukup" % bekal(n, murid.size()))
	return {"ok": true, "why": ""}

static func bekal(n: int, murid: int) -> int: return n * BEKAL + murid * BEKAL_MURID

func serang(w: String, n: int, murid: Array) -> Dictionary:
	var ikut := []
	for no: int in murid: if not no in ikut: ikut.append(no)
	var c := boleh_serang(w, n, ikut)
	if not c.ok: return c
	Sekte.kas.bayar(bekal(n, ikut.size()), "perang")
	s.prajurit -= n
	var p := _baru(w, Sekte.wilayah.pemilik(w), true, Sekte.hari + 1)
	for no: int in ikut:      # tugasnya dulu, baru dicatat: yang sudah tercatat di medan ditolak beri_tugas()
		p.balik[str(no)] = Sekte.murid.satu(no).tugas
		Sekte.murid.beri_tugas(no, "perang", true)      # satu isyarat di akhir: tiap isyarat menghitung ulang seluruh sekte
	p.kita = {"prajurit": n, "murid": ikut}
	p.bekal = bekal(n, ikut.size())
	p.panji = Sekte.kas.ambil_barang("panji", 1)
	Sekte.kabar("Pasukan kita berangkat ke %s." % Wil.nama(w), "perang")
	if _pemain_di(w) and not bertempur(): _mulai(p)      # ketua sudah menunggu di sana
	Bus.sekte_berubah.emit()
	return {"ok": true, "why": ""}

## Yang pulang kembali ke pekerjaan lamanya bila masih bisa.
func _pulang(p: Dictionary) -> void:
	for no: int in p.kita.murid:
		if not p.menyerang or Sekte.murid.satu(no).get("tugas", "") != "perang": continue
		Sekte.murid.beri_tugas(no, "", true)
		Sekte.murid.beri_tugas(no, p.balik.get(str(no), ""), true)
	Bus.sekte_berubah.emit()

func _baru(w: String, faksi: String, menyerang: bool, tiba: int) -> Dictionary:
	s.no += 1
	var p := {"no": s.no, "wilayah": w, "menyerang": menyerang, "faksi": faksi, "berangkat": Sekte.hari, "tiba": tiba, "tempur": 0,
		"kita": {"prajurit": 0, "murid": []}, "lawan": {"prajurit": 0, "jago": [], "dp": 25.0}, "cerita": false, "ulang": 0, "panji": false, "bekal": 0, "balik": {}}
	s.p.append(p)
	return p

# ---------- Diserang ----------
func _peringatan() -> int: return clampi(1 + (int(Sekte.bangunan.efek("waspada")) + 1) / 3, 1, 3)
## Sekte sudah cukup besar untuk dilirik orang lain. Sebelum ini hanya cerita yang boleh menyerang.
func matang() -> bool: return Sekte.berdiri and s.mulai > 0 and Sekte.hari - s.mulai >= 8 and (GS.stage >= 30 or Sekte.bangunan.lv("aula") >= 3)
func _boleh_datang() -> bool: return matang() and Sekte.hari >= s.tenang and s.p.all(func(p: Dictionary) -> bool: return p.menyerang)

## Dipanggil faksi yang sedang berperang dengan kita. Mereka mengirim secukupnya untuk menang, bukan seluruh tentara, dan mundur bila tidak sanggup.
func serbu(faksi: String, tanah: Array, kita: Array) -> bool:
	if not _boleh_datang(): return false
	var calon := kita.filter(func(w: String) -> bool: return tanah.any(func(t: String) -> bool: return Wil.jarak(w, t) <= 2))
	if calon.is_empty(): calon = [Wil.RUMAH]
	var luar := calon.filter(func(w: String) -> bool: return w != Wil.RUMAH)
	if not luar.is_empty() and Sekte.rng.randf() < 0.75: calon = luar
	var w: String = calon[Sekte.rng.randi() % calon.size()]
	var bela := daya_jaga(w)
	var kirim := minf(_daya_serbu(w) * Sekte.rng.randf_range(0.7, 1.15) * pow(0.88, s.gagal), Sekte.faksi.daya(faksi) * 0.45)
	if kirim < bela * 0.35: return false
	_kirim(w, faksi, kirim, _peringatan())
	return true

## Daerah kosong pun didatangi rombongan yang pantas, bukan satu orang.
func _daya_acuan(w: String) -> float: return maxf(daya_jaga(w), 80.0 + Ranah.daya(GS.stage) * 0.8)
## Ukuran pasukan faksi dan perampok. Di luar rumah patokannya penduduk setempat, dan penjagaan di atas patokan hanya dibalas separuhnya, supaya garnisun, benteng, dan tembok benar-benar menaikkan peluang bertahan.
func _daya_serbu(w: String) -> float:
	var patok := 80.0 + Ranah.daya(GS.stage) * 0.8
	if w != Wil.RUMAH: patok = minf(patok, Ranah.daya(Wil.TK_LV[Wil.tingkat(w)]) * 2.0)
	return sqrt(patok * maxf(patok, daya_jaga(w)))

func _kirim(w: String, faksi: String, daya: float, hari: int) -> Dictionary:
	var p := _baru(w, faksi, false, Sekte.hari + hari)
	p.lawan = _pasukan(faksi, w, daya)
	Sekte.faksi.rugi(faksi, p.lawan.prajurit, 0)      # pasukan yang berangkat keluar dari barak mereka; sisanya pulang nanti
	var t := kalimat({"faksi": faksi, "id": w, "tiba": p.tiba}) + "."
	Sekte.kabar(t, "perang")      # tanpa pesan singkat: HUD sudah memajang hitungan harinya selama mereka di jalan
	Sekte.bangunkan(t)
	return p

func _pasukan(faksi: String, w: String, daya: float) -> Dictionary:
	var ada: bool = Sekte.faksi.F.has(faksi)
	var dp: float = Sekte.faksi.daya_prajurit(faksi) if ada else 25.0 * pow(1.04, Wil.tingkat(w))
	var n := maxi(3, roundi(daya * 0.55 / dp))
	if ada and Sekte.faksi.s.f[faksi].prajurit > 0: n = mini(n, Sekte.faksi.s.f[faksi].prajurit)
	return {"prajurit": n, "jago": Sekte.faksi.jago(faksi, w + str(s.no), maxf(daya * 0.2, daya - n * dp)), "dp": dp}

## Perampok lewat sesekali tidak peduli diplomasi.
func _perampok(hari: int) -> void:
	if not _boleh_datang(): return
	if s.rampok == 0: s.rampok = hari + 10
	if hari < s.rampok: return
	s.rampok = hari + Sekte.rng.randi_range(14, 22)
	var kita: Array = Sekte.wilayah.milik("kita")
	var w: String = kita[Sekte.rng.randi() % kita.size()] if not kita.is_empty() else Wil.RUMAH
	_kirim(w, "", _daya_serbu(w) * maxf(0.25, Sekte.rng.randf_range(0.5, 0.8) * pow(0.85, s.gagal)), _peringatan())

func _misi_bertahan() -> bool:
	if GS.quest >= GS.D.QUESTS.size(): return false
	var q: Dictionary = GS.D.QUESTS[GS.quest]
	return q.type == "sekte" and q.what == "bertahan_misi" and hitung("bertahan_misi") < q.goal

## Hanya serangan cerita selama misinya berjalan yang dihitung, supaya kemenangan lama atau perampok lewat tidak melompati pertempurannya.
func _catat_misi() -> void:
	if not _misi_bertahan(): return
	if s.misi != GS.D.QUESTS[GS.quest].id: s.bertahan_misi = 0
	s.misi = GS.D.QUESTS[GS.quest].id
	s.bertahan_misi += 1

## Misi bertahan tidak boleh buntu: kalau tidak ada lagi serangan cerita di jalan, penyerangnya dikirim ulang.
func _tagih_misi() -> void:
	if _misi_bertahan() and not s.p.any(func(p: Dictionary) -> bool: return p.cerita and not p.menyerang):
		_ancam({"faksi": GS.D.QUESTS[GS.quest].get("musuh", ""), "hari": 3, "daya": 0.6})

# ---------- Pertempuran ----------
func bertempur() -> bool: return s.p.any(func(p: Dictionary) -> bool: return p.tempur > 0)

func _mulai(p: Dictionary) -> void:
	_susun(p)
	if not _pemain_di(p.wilayah) or Sekte.sedang_semedi() or GS.tribulation or Sekte.get_tree().get_first_node_in_group("player") == null:
		selesaikan(p.no)
		return
	p.tempur = maxi(1, Sekte.hari)
	Bus.pertempuran.emit(nyata(p.no))

func nyata(no: int) -> Dictionary:
	var p := _satu(no)
	if p.is_empty(): return {}
	_susun(p)
	var tujuan := "Rebut %s dari %s" % [Wil.nama(p.wilayah), nama_faksi(p.faksi)] if p.menyerang else "Pertahankan %s dari %s" % [Wil.nama(p.wilayah), nama_faksi(p.faksi)]
	return {"no": no, "wilayah": p.wilayah, "menyerang": p.menyerang, "faksi": p.faksi, "kita": p.kita.duplicate(true),
		"lawan": {"prajurit": p.lawan.prajurit, "jago": p.lawan.jago.duplicate(true)}, "tujuan": tujuan}

## hasil kosong = undian. Hasil dari luar hanya diterima untuk pertempuran yang memang sedang berlangsung, sekali, dan dijepit ke jumlah awal.
func selesaikan(no: int, hasil := {}) -> Dictionary:
	var p := _satu(no)
	if p.is_empty(): return {}
	if p.tempur == 0 and (not hasil.is_empty() or p.tiba > Sekte.hari and not _pemain_di(p.wilayah)): return {}
	if not hasil.is_empty() and not hasil.get("menang") is bool: return {}
	var r := ramalan(no)
	s.p.erase(p)      # dihapus dulu: kabar dan sinyal di bawah tidak bisa menyelesaikannya dua kali
	var out := {"no": no, "wilayah": p.wilayah, "menyerang": p.menyerang, "faksi": p.faksi, "hari": Sekte.hari, "peluang": r, "gugur": [], "luka": []}
	var awal: int = p.kita.prajurit
	var awal_lawan: int = p.lawan.prajurit
	var jago_gugur := 0
	if hasil.is_empty():
		out.menang = Sekte.rng.randf() < r
		out.sisa_kita = awal - korban(awal, out.menang, r)
		out.sisa_lawan = awal_lawan - korban(awal_lawan, not out.menang, 1.0 - r)
		for x: int in p.kita.murid:
			var nasib: String = Sekte.murid.undi_maut(x, 0.35 if out.menang else 1.0)
			if nasib != "" and (nasib == "luka" or out.gugur.size() < ceili(p.kita.murid.size() / 4.0)): out[nasib].append(x)      # satu malam buruk tidak menghabiskan sekte
	else:
		out.menang = hasil.menang
		out.sisa_kita = clampi(int(hasil.get("sisa_kita", 0)), 0, maxi(0, awal - 1))
		out.sisa_lawan = clampi(int(hasil.get("sisa_lawan", 0)), 0, maxi(0, awal_lawan - 1))
		for x: Variant in hasil.get("gugur", []): if int(x) in p.kita.murid and not int(x) in out.gugur: out.gugur.append(int(x))
		for x: Variant in hasil.get("luka", []): if int(x) in p.kita.murid and not int(x) in out.gugur + out.luka: out.luka.append(int(x))
	jago_gugur = int(p.lawan.jago.size() * (0.5 if out.menang else 0.15))
	_terapkan_murid(p, out, not hasil.is_empty())
	if Sekte.faksi.F.has(p.faksi):
		if p.menyerang: Sekte.faksi.rugi(p.faksi, awal_lawan - out.sisa_lawan, jago_gugur)
		else: Sekte.faksi.rugi(p.faksi, -out.sisa_lawan if Sekte.faksi._hidup(p.faksi) else 0, jago_gugur)
	if p.menyerang: _usai_serang(p, out)
	else: _usai_bertahan(p, out)
	s.usai.append(out)
	s.usai = s.usai.slice(-10)
	Bus.sekte_berubah.emit()
	return out

func laporan() -> Array: return s.usai.duplicate(true)

## Tokoh cerita tidak pernah gugur di sini. Dalam pertempuran nyata, yang sekarat masih punya peluang selamat seperti di undian.
func _terapkan_murid(p: Dictionary, out: Dictionary, nyata_: bool) -> void:
	var di := "mempertahankan" if not p.menyerang else "menyerang"
	for no: int in out.gugur.duplicate():
		var m: Dictionary = Sekte.murid.satu(no)
		if m.is_empty() or m.tokoh != "" or nyata_ and Sekte.rng.randf() < Sekte.murid.selamat(m):
			out.gugur.erase(no)
			if not m.is_empty(): out.luka.append(no)
	for no: int in p.kita.murid:
		if no in out.gugur: Sekte.murid.gugur(no, "gugur saat %s %s" % [di, Wil.nama(p.wilayah)])
		else:
			Sekte.murid.tambah_jasa(no, 5 if out.menang else 2)
			if no in out.luka: Sekte.murid.lukai(no, Sekte.rng.randi_range(2, 5), "%s %s" % [di, Wil.nama(p.wilayah)])
	_pulang(p)

func _usai_serang(p: Dictionary, out: Dictionary) -> void:
	var w: String = p.wilayah
	tambah(out.sisa_kita)
	if not out.menang:
		s.kalah += 1
		Sekte.kabar("Serangan kita ke %s gagal. %d prajurit tidak pulang." % [Wil.nama(w), p.kita.prajurit - out.sisa_kita], "buruk", true)
		return
	s.menang += 1
	Sekte.samar.ubah_nama(6, "menang perang")
	var ganti: int = p.bekal / 2      # rampasan selalu di bawah ongkos: untungnya ada di daerahnya
	if p.faksi != "":
		ganti = mini(ganti, Sekte.faksi.s.f[p.faksi].kas)
		Sekte.faksi.s.f[p.faksi].kas -= ganti
		Sekte.faksi.s.f[p.faksi].lelah += 1
	if ganti > 0: Sekte.kas.masuk(ganti, "perang")
	var pusat: bool = p.faksi != "" and Wil.markas(p.faksi) == w
	Sekte.wilayah.ganti_pemilik(w, "kita", "perang")
	if out.sisa_kita > 0: Sekte.wilayah.tempatkan(w, out.sisa_kita, [])
	if pusat: Sekte.faksi.runtuhkan(p.faksi, "kita")

func _usai_bertahan(p: Dictionary, out: Dictionary) -> void:
	var w: String = p.wilayah
	var rugi: int = p.kita.prajurit - out.sisa_kita
	if w == Wil.RUMAH: s.prajurit = maxi(0, s.prajurit - rugi)
	else: Sekte.wilayah.gugurkan(w, rugi)
	for id: String in _penolong(w): Sekte.faksi.rugi(id, Sekte.faksi.s.f[id].prajurit / 50, 0)
	if out.menang:
		s.menang += 1
		s.bertahan += 1
		if p.cerita: _catat_misi()
		s.gagal = 0
		s.tenang = maxi(s.tenang, Sekte.hari + 4)
		Sekte.samar.ubah_nama(10, "menang bertahan")
		if Sekte.faksi.F.has(p.faksi): Sekte.faksi.s.f[p.faksi].lelah += 1
		var rampas := mini(rugi * HARGA, (p.lawan.prajurit - out.sisa_lawan) * 5)
		if rampas > 0: Sekte.kas.masuk(rampas, "perang")
		Sekte.kabar("%s berhasil dipertahankan dari %s." % [Wil.nama(w), nama_faksi(p.faksi)], "perang", true)
		return
	s.kalah += 1
	s.gagal += 1
	s.tenang = maxi(s.tenang, Sekte.hari + (3 if _misi_bertahan() else 10))
	if w == Wil.RUMAH:
		var ditarik: int = Sekte.kas.ditarik(p.berangkat)      # uang yang sempat kamu bawa keluar sejak mereka berangkat ikut diperas
		var bawa := int((Sekte.kas.isi() + ditarik) * (1.0 - minf(0.9, 0.15 * Sekte.bangunan.efek("brankas"))) * 0.25)
		var dari_kas: int = mini(bawa, Sekte.kas.isi())
		var dari_tas: int = mini(mini(bawa - dari_kas, ditarik), GS.stones)
		bawa = dari_kas + dari_tas
		if dari_kas > 0: Sekte.kas.bayar(dari_kas, "curi")
		if dari_tas > 0: GS.take_item("stone", dari_tas)
		if Sekte.faksi._hidup(p.faksi): Sekte.faksi.s.f[p.faksi].kas += bawa
		Sekte.bangunan.rusakkan(0.25)
		Sekte.kabar("Rumah kita dijarah %s. %d spirit stone hilang%s dan beberapa bangunan rusak." % [nama_faksi(p.faksi), bawa, ", %d di antaranya dari kantongmu," % dari_tas if dari_tas > 0 else ""], "buruk", true)
	else: Sekte.wilayah.ganti_pemilik(w, p.faksi if Sekte.faksi._hidup(p.faksi) else "", "perang")      # yang selamat mundur ke rumah
	if p.cerita and _misi_bertahan():      # mereka kembali lagi, tiap kali lebih lemah
		var lagi := _kirim(Wil.RUMAH, p.faksi, daya_pasukan(p.lawan) * 0.75, 5)
		lagi.cerita = true
		lagi.ulang = p.ulang + 1

# ---------- Hari demi hari ----------
func harian(hari: int) -> void:
	if not Sekte.berdiri: return
	if s.mulai == 0: s.mulai = hari
	_upah()
	for p: Dictionary in s.p.duplicate():
		if not s.p.has(p): continue
		if p.tempur > 0:
			if p.tempur < hari:      # pertempuran nyata yang ditinggal pergi: diputuskan undian, dan medannya dibubarkan
				var h := selesaikan(p.no)
				Bus.pertempuran_usai.emit(h.merged({"pemain_ikut": false}))
			continue
		if _batal(p): continue
		if p.tiba > hari:
			if not p.menyerang and p.tiba == hari + 1 and p.berangkat < hari: Sekte.bangunkan("%s tiba di %s besok" % [nama_faksi(p.faksi), Wil.nama(p.wilayah)])
		elif bertempur(): p.tiba = hari + 1
		else: _mulai(p)
	_tagih_misi()
	_perampok(hari)

func upah_harian() -> int: return (s.prajurit + _di_luar()) * UPAH
func _upah() -> void:
	var n: int = s.prajurit + _di_luar()
	if n == 0: return
	var ada: int = Sekte.kas.isi()
	Sekte.kas.bayar(mini(n * UPAH, ada), "gaji")
	if ada >= n * UPAH * 2: return
	# kas yang tidak cukup untuk besok membuat sebagian pergi, juga dari garnisun; kalau tidak, barisan yang kebesaran memakan seluruh pemasukan selamanya
	var pergi := ceili(s.prajurit * 0.1)
	s.prajurit -= pergi
	for w: String in Sekte.wilayah.milik("kita"):
		if w == Wil.RUMAH: continue
		var lepas := ceili(_garnisun(w).get("prajurit", 0) * 0.1)
		Sekte.wilayah.gugurkan(w, lepas)
		pergi += lepas
	if pergi > 0: Sekte.kabar("%d prajurit pergi karena %s." % [pergi, "upahnya tidak dibayar" if ada < n * UPAH else "kas sekte tinggal cukup untuk sehari"], "buruk", true)

## Rombongan yang tidak punya alasan lagi putar balik: perdamaian, faksinya bubar, atau daerahnya sudah berganti tangan.
func _batal(p: Dictionary) -> bool:
	var pemilik: String = Sekte.wilayah.pemilik(p.wilayah)
	if p.menyerang:
		if pemilik == "" or pemilik != "kita" and Sekte.faksi.status(pemilik) == "perang":
			p.faksi = pemilik
			return false
		tambah(p.kita.prajurit)
		if p.panji: Sekte.kas.simpan_barang("panji", 1)      # tidak jadi dikibarkan
		s.p.erase(p)      # dihapus dulu: selama masih tercatat, murid dianggap di medan dan ditolak tugas lamanya
		_pulang(p)
		Sekte.kabar("Pasukan kita pulang dari %s tanpa bertempur." % Wil.nama(p.wilayah), "perang")
	else:
		if p.cerita:
			if pemilik != "kita": p.wilayah = Wil.RUMAH
			return false
		var faksi_ada: bool = Sekte.faksi.F.has(p.faksi)
		if (pemilik == "kita" or p.wilayah == Wil.RUMAH) and (not faksi_ada or Sekte.faksi.status(p.faksi) == "perang"): return false
		if faksi_ada and Sekte.faksi._hidup(p.faksi): Sekte.faksi.rugi(p.faksi, -p.lawan.prajurit, 0)
		Sekte.kabar("%s putar balik sebelum sampai di %s." % [nama_faksi(p.faksi), Wil.nama(p.wilayah)], "perang")
	s.p.erase(p)
	return true

# ---------- Syarat, efek, pemeriksaan ----------
func hitung(apa: String) -> int:
	if apa == "bertahan_misi": return s.bertahan_misi if GS.quest < GS.D.QUESTS.size() and s.misi == GS.D.QUESTS[GS.quest].id else 0
	return s[apa] if apa in ["prajurit", "menang", "bertahan", "kalah"] else -1

func terap(k: String, v: Variant) -> bool:
	if k == "prajurit": tambah(int(v))
	elif k == "ancam":
		for a: Dictionary in v if v is Array else [v]: _ancam(a)
	else: return false
	return true

## daya relatif terhadap daya bertahan kita sekarang ditambah separuh daya ketua; memperkuat diri sesudah peringatan benar-benar membantu.
## Tanpa bagian ketua, serangan cerita bab 17 dan 19 cuma sepersepuluh kekuatannya dan bubar dalam beberapa detik.
func _ancam(a: Dictionary) -> void:
	var w: String = a.get("wilayah", Wil.RUMAH)
	if not Wil.ada(w) or Sekte.wilayah.pemilik(w) != "kita": w = Wil.RUMAH
	_kirim(w, a.get("faksi", ""), (_daya_acuan(w) + 0.5 * PEMAIN * Ranah.daya(GS.stage)) * maxf(0.1, float(a.get("daya", 0.8))), maxi(1, int(a.get("hari", 2)))).cerita = true

func periksa() -> Array[String]:
	var out: Array[String] = []
	for k: String in ["prajurit", "menang", "bertahan", "bertahan_misi", "kalah", "no"]: if not s[k] is int or s[k] < 0: out.append("%s = %s" % [k, s[k]])
	if s.bertahan > s.menang: out.append("menang bertahan lebih banyak dari menang")
	var ada := {}
	for p: Dictionary in s.p:
		if ada.has(p.no): out.append("nomor perang kembar %d" % p.no)
		ada[p.no] = true
		if p.kita.prajurit < 0 or p.lawan.prajurit < 0: out.append("pasukan minus di perang %d" % p.no)
		if p.tiba < Sekte.hari - 2: out.append("perang %d macet" % p.no)
		if not is_finite(daya_pasukan(p.lawan)): out.append("daya perang %d tidak wajar" % p.no)
	return out
