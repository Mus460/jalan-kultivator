extends "res://logic/sekte/modul.gd"
## Morning Dew sebelum benua terbuka: empat bangunan, dua murid, karavan pulau, sahabat pulau, dan bertahan. Kontrak: REMAKE.md bagian 5.
## Hubungan dan pintu fitur dihitung dari kemajuan cerita, jadi simpanan lama langsung wajar; yang disimpan hanya tambahan dari pemain.
## s: lv {bangunan: tingkat} | murid {id: {tugas, sampai (menit dunia), jadi, akrab, tahap, xp, menang}} | bos {id: menit ia muncul lagi} | karavan [{rute, barang, n, sampai}] | hub {pulau: tambahan} | hadiah {pulau: hari} | samar, masuk | injak (hari kebun terinjak) | warisan | jumlah {hitungan}
const D := preload("res://logic/data.gd")
const Wil := D.Wil
const BUKA := {"bangun": "atap_bocor", "dagang": "juru_hitung", "murid": "dua_pelamar", "buru": "makam", "menyamar": "topeng_pasir", "karavan": "jalur_garam", "sekutu": "surat_tiga_ketua"}
const NADI := ["karam", "ambar", "naga", "cacing", "permaisuri", "arga"]
const LV_MAKS := 3
## nama, ongkos tingkat 1..3, manfaat tingkat 0..3
const BANGUNAN := {
	"dapur": ["Rain Kitchen", [{"herb": 4, "stone": 20}, {"ore": 8, "flame": 4, "stone": 250}, {"ore": 15, "core": 6, "stone": 900}],
		["Atapnya bocor. Sup di kuali makin lama makin banyak, tapi makin tawar.", "Meditasi di Morning Dew 25% lebih cepat memulihkan darah dan Qi.", "Pulih 50% lebih cepat, dan Cultivation ikut naik.", "Pulih 75% lebih cepat. Madam Su tidak punya bahan omelan lagi."]],
	"kebun": ["Dew Garden", [{"herb": 10, "stone": 60}, {"lotus": 10, "stone": 300}, {"lotus": 20, "flame": 12, "stone": 1000}],
		["Isinya baru lumpur dan satu sandal.", "Tiap hari memberi 3 Spirit Dew Grass.", "Tiap hari memberi 4 Spirit Dew Grass dan 2 Clear Jade Lotus.", "Tiap hari memberi 6 Spirit Dew Grass, 3 Clear Jade Lotus, dan 1 Ember Flower."]],
	"bale": ["Disciple Hall", [{"ore": 8, "stone": 120}, {"ore": 14, "core": 4, "stone": 500}, {"ore": 24, "core": 10, "stone": 1500}],
		["Lantainya miring. Yang tidur di ujung sini bangunnya di ujung sana.", "Hasil tugas murid naik 50%.", "Hasil tugas murid jadi dua kali lipat.", "Hasil tugas murid jadi dua setengah kali lipat."]],
	"gerbang": ["Dew Gate", [{"ore": 6, "stone": 100}, {"ore": 14, "scale": 3, "stone": 500}, {"ore": 24, "scale": 8, "core": 8, "stone": 1500}],
		["Tinggal dua tiang. Kambing pun lewat tanpa permisi.", "Pertahanan Morning Dew naik 15.", "Pertahanan Morning Dew naik 30.", "Pertahanan Morning Dew naik 45."]],
}
const PANEN := [{}, {"herb": 3}, {"herb": 4, "lotus": 2}, {"herb": 6, "lotus": 3, "flame": 1}]
const MURID := {
	"fangyu": {"nama": "Fang Yu", "jk": "l", "umur": 21, "akar": "angin", "bakat": 52, "watak": ["periang", "gigih"], "tahap": 4, "setia": 75, "riwayat": "Anak nelayan Lantern Harbor. Murid Morning Dew yang ikut menyeberang badai, dengan mata terpejam."},
	"qiaoqiao": {"nama": "Qiao Qiao", "jk": "p", "umur": 20, "akar": "tanah", "bakat": 56, "watak": ["pendiam", "jujur"], "tahap": 4, "setia": 75, "riwayat": "Pemahat bambu dari Misty Valley. Bonekanya ikut menyeberang, dan katanya boneka itu mabuk laut."},
}
## nama, lama (hari), hasil sebelum mutu bale
const TUGAS := {"kebun": ["Merawat kebun", 1, {"herb": 6, "lotus": 2}], "ronda": ["Ronda pulau", 1, {"ore": 4, "core": 1}], "antar": ["Mengantar titipan", 2, {"stone": 50}],
	"jaga": ["Menjaga pinggiran", 1, {"core": 1, "herb": 3, "stone": 12}],
	"latih": ["Berlatih", 1, {}]}
const TAHAP_AWAL := 2             # Layer 3: baru diterima
const LATIH_SAMBIL := 0.4         # tugas lain juga melatih, tapi pelan
## nama, peta, syarat, tahap yang seimbang, hasil, keterangan. Hanya Wolf King yang juga berdiri di dunia; bos cerita tidak bisa diserahkan ke murid.
const BOS := {
	"wolfking": ["Pale Moon Wolf King", "embun", "sesudah:raja", 8, {"core": 4, "scale": 1, "stone": 30}, "Kamu pernah mengalahkannya, dan sekarang ia berani turun dari Moon Hill lagi."],
	"kepiting": ["Reef Crab King", "lentera", "misi:makam", 12, {"core": 6, "ore": 10, "stone": 60}, "Cangkangnya selebar perahu. Nelayan Lantern Harbor sudah kehilangan tiga jaring gara-gara dia."],
	"laba": ["Bamboo Spider Queen", "kabut", "sesudah:ambar", 16, {"core": 8, "lotus": 10, "stone": 100}, "Sarangnya menutup satu jalan setapak penuh di Misty Valley. Warga terpaksa memutar."],
	"kalajengking": ["Glass Scorpion King", "pasir", "sesudah:cacing", 20, {"core": 10, "scale": 4, "stone": 160}, "Badannya tembus pandang. Yang terlihat cuma bayangannya di pasir, dan biasanya sudah terlambat."],
}
const LAMA_BOS := 2               # hari
const PULIH_BOS := 2              # hari terbaring kalau kalah
const JEDA_BOS := 3               # hari sampai bos yang sama bisa diburu lagi
const RUTE := {"lentera": 1, "kabut": 1, "pasir": 2}      # kota tujuan: hari di jalan
const MUATAN := 30
const PERAHU := 2                # karavan sekaligus
const ONGKOS := 5                # per hari jalan
const PERTAMA := 360             # menit dunia; dua tugas dan dua karavan pertama pendek, supaya misinya belajar dan bukan menunggu
const SUKA := {"lentera": "lotus", "kabut": "herb", "pasir": "p_heal", "puncak": "flame"}      # hadiah kesukaan
const SAHABAT := 50

func baru() -> void:
	s = {"lv": {}, "murid": {}, "bos": {}, "karavan": [], "hub": {}, "hadiah": {}, "samar": false, "masuk": false, "injak": 0, "warisan": false, "jumlah": {}}

## Misi yang sudah lewat berarti sasarannya pernah tercapai, juga di simpanan yang dibuat sebelum misi itu ada.
func siap() -> void:
	if GS.quest == 0: return
	for q: Dictionary in D.QUESTS.slice(0, GS.quest):
		if q.type != "sekte" or not q.what.begins_with("rintis:"): continue
		var apa: String = q.what.trim_prefix("rintis:")
		var isi: Dictionary = s.lv if BANGUNAN.has(apa) else s.jumlah
		isi[apa] = maxi(isi.get(apa, 0), q.goal)
	# simpanan sebelum 4.0 sudah lewat adegannya: murid pulau tetap ikut, supaya naskah benua tentang mereka nyambung. Adegan yang belum habis dibaca memberikannya sendiri
	if GS.syarat("sesudah:penyapu") and GS.tunda != "penyapu": terap("warisan", true)

static func _tidak(why: String) -> Dictionary: return {"ok": false, "why": why}
static func _ya() -> Dictionary: return {"ok": true, "why": ""}
static func _menit() -> int: return roundi((World.day + World.tod) * 1440.0)
func _tambah(apa: String, n := 1) -> void: s.jumlah[apa] = s.jumlah.get(apa, 0) + n

func terbuka(f: String) -> bool: return BUKA.has(f) and GS.syarat("misi:" + BUKA[f]) and not (f in ["murid", "buru"] and s.warisan)
func nadi() -> int: return NADI.filter(func(m: String) -> bool: return GS.syarat("sesudah:" + m)).size()
## Tebal Storm Wall, 1 sampai 0.
func badai() -> float: return 1.0 - nadi() / 6.0

# ---------- Bangunan ----------
func lv(id: String) -> int: return s.lv.get(id, 0)
func nama(id: String) -> String: return BANGUNAN[id][0]
func ongkos(id: String) -> Dictionary: return BANGUNAN[id][1][lv(id)] if lv(id) < LV_MAKS else {}
func manfaat(id: String, tingkat: int) -> String: return BANGUNAN[id][2][clampi(tingkat, 0, LV_MAKS)]
func boleh_bangun(id: String) -> Dictionary:
	if not BANGUNAN.has(id): return _tidak("Bangunan itu tidak ada")
	if not terbuka("bangun"): return _tidak("Belum ada yang perlu dibangun")
	if lv(id) >= LV_MAKS: return _tidak("Sudah sebagus-bagusnya")
	if GS.peta != "embun": return _tidak("Bangunannya ada di Morning Dew Isle")
	var c := ongkos(id)
	for b: String in c: if GS.item_count(b) < c[b]: return _tidak("Kurang %d %s" % [c[b] - GS.item_count(b), D.ITEMS[b].name])
	return _ya()
func bangun(id: String) -> Dictionary:
	var c := boleh_bangun(id)
	if not c.ok: return c
	var biaya := ongkos(id)
	for b: String in biaya:
		GS.take_item(b, biaya[b])
		Sekte.pasar.lepas_modal(b, biaya[b])
	s.lv[id] = lv(id) + 1
	Sekte.kabar("%s sekarang tingkat %d. %s" % [nama(id), lv(id), manfaat(id, lv(id))], "baik", true)
	Bus.bangunan_berubah.emit()
	Bus.sekte_berubah.emit()
	return c
## Pengali pulihnya darah dan Qi saat bermeditasi di Morning Dew.
func pulih() -> float: return 1.0 + 0.25 * lv("dapur") if GS.peta == "embun" else 1.0
## Tambahan kepadatan Qi meditasi di Morning Dew.
func qi() -> float: return 0.2 * maxi(0, lv("dapur") - 1) if GS.peta == "embun" else 0.0

# ---------- Murid ----------
func _murid(id: String) -> Dictionary:
	if not s.murid.has(id): s.murid[id] = {"tugas": "", "sampai": 0, "jadi": false, "akrab": 20}
	s.murid[id].merge({"tahap": TAHAP_AWAL, "xp": 0.0, "menang": true})      # simpanan sebelum 4.2 belum punya
	return s.murid[id]
## sisa = hari sampai pulang, 0 bila hasilnya bisa diambil atau sedang bebas.
func murid() -> Array:
	return MURID.keys().map(func(id: String) -> Dictionary:
		var m := _murid(id)
		return {"id": id, "nama": MURID[id].nama, "tugas": m.tugas, "sisa": 0 if m.jadi or m.tugas == "" else maxi(1, ceili((m.sampai - _menit()) / 1440.0)), "akrab": m.akrab, "tahap": m.tahap, "maju": clampf(m.xp / Sekte.murid.butuh_xp(m.tahap), 0.0, 1.0)}) if terbuka("murid") else []
func nama_tugas(t: String) -> String: return "Memulihkan diri" if t == "pulih" else "Melawan " + BOS[t.trim_prefix("bos:")][0] if t.begins_with("bos:") else TUGAS[t][0]
## Kemajuan sehari penuh berlatih.
func _laju(id: String) -> float: return (0.5 + 0.015 * MURID[id].bakat) * (1.0 + 0.25 * lv("bale"))
## -> true bila naik tahap. Murid tidak bisa melampaui gurunya.
func _latih(id: String, hari: float) -> bool:
	var m := _murid(id)
	var dulu: int = m.tahap
	var batas: int = Sekte.murid.batas_tahap()
	m.xp += hari * _laju(id)
	while m.tahap < batas and m.xp >= Sekte.murid.butuh_xp(m.tahap):
		m.xp -= Sekte.murid.butuh_xp(m.tahap)
		m.tahap += 1
	m.xp = minf(m.xp, Sekte.murid.butuh_xp(m.tahap))
	return m.tahap > dulu
func hasil(tugas: String) -> Dictionary:
	if tugas.begins_with("bos:"): return BOS[tugas.trim_prefix("bos:")][4].duplicate()
	var out := {}
	for b: String in TUGAS[tugas][2]: out[b] = int(TUGAS[tugas][2][b] * (1.0 + 0.5 * lv("bale")))
	return out
func boleh_suruh(id: String, tugas: String) -> Dictionary:
	if not MURID.has(id) or not terbuka("murid"): return _tidak("Muridnya belum ada")
	if tugas.begins_with("bos:"):
		var b := boleh_buru(tugas.trim_prefix("bos:"))
		if not b.ok: return b
	elif not TUGAS.has(tugas): return _tidak("Tugas itu tidak ada")
	if _murid(id).jadi: return _tidak("%s sudah pulang. Terima dulu hasilnya" % MURID[id].nama)
	return _tidak("%s masih mengerjakan tugasnya" % MURID[id].nama) if _murid(id).tugas != "" else _ya()
func suruh(id: String, tugas: String) -> Dictionary:
	var c := boleh_suruh(id, tugas)
	if not c.ok: return c
	var berangkat: int = s.jumlah.get("tugas", 0) + s.murid.values().filter(func(m: Dictionary) -> bool: return m.tugas != "" and not m.jadi).size()
	var bos := tugas.begins_with("bos:")
	var lama: int = LAMA_BOS * 1440 if bos else PERTAMA if berangkat < 2 else TUGAS[tugas][1] * 1440
	var menang: bool = not bos or Sekte.rng.randf() < peluang(id, tugas.trim_prefix("bos:"))
	_murid(id).merge({"tugas": tugas, "sampai": _menit() + lama, "jadi": false, "menang": menang}, true)
	GS.segarkan_warga()
	Bus.sekte_berubah.emit()
	return c
## -> [{id, nama, peta, tahap, hasil, ket, sisa (hari sampai muncul lagi), oleh (id murid yang sedang ke sana)}]
func buruan() -> Array:
	return BOS.keys().filter(func(b: String) -> bool: return terbuka("buru") and GS.syarat(BOS[b][2])).map(func(b: String) -> Dictionary:
		var oleh: Array = s.murid.keys().filter(func(id: String) -> bool: return s.murid[id].tugas == "bos:" + b)
		return {"id": b, "nama": BOS[b][0], "peta": BOS[b][1], "tahap": BOS[b][3], "hasil": BOS[b][4], "ket": BOS[b][5], "sisa": maxi(0, ceili((s.bos.get(b, 0) - _menit()) / 1440.0)), "oleh": oleh[0] if oleh else ""})
func boleh_buru(bos: String) -> Dictionary:
	var ada := buruan().filter(func(b: Dictionary) -> bool: return b.id == bos)
	if ada.is_empty(): return _tidak("Belum ada kabar tentang bos itu")
	if ada[0].oleh != "": return _tidak("%s sedang di sana" % MURID[ada[0].oleh].nama)
	return _tidak("Baru muncul lagi %d hari lagi" % ada[0].sisa) if ada[0].sisa > 0 else _ya()
## Setingkat dengan bosnya kira-kira 3 dari 4; empat tahap di bawahnya sudah di bawah separuh.
func peluang(id: String, bos: String) -> float:
	var r := pow(Sekte.murid.Ranah.daya(_murid(id).tahap) / Sekte.murid.Ranah.daya(BOS[bos][3]), 3.0)
	return clampf(r / (r + 0.35), 0.03, 0.95)
## Sedang berdiri di pinggiran Morning Dew. Yang dicari misi tetap di tempatnya supaya mudah ditemui.
func berjaga(id: String) -> bool:
	return World.peta == "embun" and s.murid.has(id) and s.murid[id].tugas == "jaga" and not s.murid[id].jadi and terbuka("murid") and GS._q().get("npc", "") != id
func boleh_ambil(id: String) -> Dictionary: return _ya() if terbuka("murid") and MURID.has(id) and _murid(id).jadi else _tidak("Belum ada hasil yang bisa diambil")
func ambil(id: String) -> Dictionary:
	var c := boleh_ambil(id)
	if not c.ok: return c
	var m := _murid(id)
	c.hasil = hasil(m.tugas)
	for b: String in c.hasil: GS.add_item(b, c.hasil[b])
	m.tugas = ""
	m.jadi = false
	Bus.sekte_berubah.emit()
	return c

# ---------- Karavan pulau ----------
## -> [{id, nama, hari, ongkos, barang (yang dibeli di sana)}]
func rute() -> Array:
	return RUTE.keys().map(func(k: String) -> Dictionary: return {"id": k, "nama": Wil.nama(k), "hari": RUTE[k], "ongkos": ONGKOS * RUTE[k], "barang": Sekte.pasar.barang(k)})
## Yang sedang di jalan. -> [{rute, barang, n, sisa (hari)}]
func karavan() -> Array: return s.karavan.map(func(k: Dictionary) -> Dictionary: return {"rute": k.rute, "barang": k.barang, "n": k.n, "sisa": maxi(1, ceili((k.sampai - _menit()) / 1440.0))})
## Untung bersih kira-kira; pasarnya sama dengan pasar yang kamu datangi sendiri, jadi selalu di bawah lapak.
func taksir(tujuan: String, barang: String, n: int) -> int: return Sekte.pasar.serap(tujuan, barang, n, Sekte.pasar.kas_penuh(tujuan)).y - ONGKOS * RUTE[tujuan]
func boleh_kirim(tujuan: String, barang: String, n := 1) -> Dictionary:
	if not terbuka("karavan"): return _tidak("Belum ada jalur dagangnya")
	if not RUTE.has(tujuan): return _tidak("Tidak ada jalur ke sana")
	if s.karavan.size() >= PERAHU: return _tidak("Kedua karavan masih di jalan")
	if n < 1 or n > MUATAN: return _tidak("Satu karavan membawa 1 sampai %d barang" % MUATAN)
	if not barang in Sekte.pasar.barang(tujuan): return _tidak("Di %s tidak ada yang membeli barang ini" % Wil.nama(tujuan))
	if GS.kunci.has(barang): return _tidak(GS.tolak_jual(barang))
	if GS.item_count(barang) < n: return _tidak("Barangnya tidak cukup")
	if GS.stones < ONGKOS * RUTE[tujuan]: return _tidak("Ongkos jalannya %d spirit stone" % (ONGKOS * RUTE[tujuan]))
	return _tidak("Muatannya terlalu sedikit, ongkosnya tidak kembali") if taksir(tujuan, barang, n) < 1 else _ya()
func kirim(tujuan: String, barang: String, n: int) -> Dictionary:
	var c := boleh_kirim(tujuan, barang, n)
	if not c.ok: return c
	GS.take_item("stone", ONGKOS * RUTE[tujuan])
	GS.take_item(barang, n)
	s.karavan.append({"rute": tujuan, "barang": barang, "n": n, "sampai": _menit() + (PERTAMA if s.jumlah.get("karavan", 0) + s.karavan.size() < 2 else RUTE[tujuan] * 1440)})
	Bus.sekte_berubah.emit()
	return c
func _sampai(k: Dictionary) -> void:
	var laku: Vector2i = Sekte.pasar.serap(k.rute, k.barang, k.n, Sekte.pasar.kas_kota(k.rute))
	if laku.y > 0:
		GS.add_item("stone", laku.y)
		Sekte.pasar._terjual(k.rute, k.barang, laku.x, laku.y, "karavan")
	else: laku.x = 0
	GS.add_item(k.barang, k.n - laku.x)
	_tambah("karavan")
	Sekte.kabar("Karavan dari %s pulang: %d %s laku, dapat %d spirit stone%s." % [Wil.nama(k.rute), laku.x, D.ITEMS[k.barang].name, laku.y, ", sisanya dibawa pulang" if laku.x < k.n else ""], "dagang", true)

# ---------- Sahabat pulau ----------
## 0..100: cerita yang selesai di sana, kisah sampingan, nama dagang, lalu hadiah.
func hubungan(id: String) -> int:
	if not SUKA.has(id): return 0
	var misi: int = D.QUESTS.slice(0, GS.quest).filter(func(q: Dictionary) -> bool: return q.peta == id or q.lapor == id).size()
	var kisah: int = GS.sampingan.keys().filter(func(k: String) -> bool: return GS.sampingan[k] < 0 and D.SIDE[k].peta == id).size()
	return mini(100, mini(42, 6 * misi) + mini(25, 5 * kisah) + mini(15, Sekte.lapak.nama_dagang(id) / 4) + s.hub.get(id, 0))
func sekutu(id: String) -> bool: return hubungan(id) >= SAHABAT
func _sekutu_n() -> int: return SUKA.keys().filter(sekutu).size()
func boleh_hadiah(id: String, barang: String) -> Dictionary:
	if not SUKA.has(id) or not terbuka("sekutu"): return _tidak("Belum waktunya berkirim hadiah")
	if hubungan(id) >= 100: return _tidak("Kalian sudah seperti keluarga")
	if s.hadiah.get(id, 0) == World.day: return _tidak("Hari ini sudah kirim. Besok lagi")
	if not barang in Sekte.pasar.barang("lentera"): return _tidak("Barang ini kurang cocok jadi hadiah")
	if GS.kunci.has(barang): return _tidak("%s terkunci. Buka kuncinya di Tas dulu" % D.ITEMS[barang].name)
	return _ya() if GS.item_count(barang) > 0 else _tidak("%s tidak ada di tas" % D.ITEMS[barang].name)
func hadiah(id: String, barang: String) -> Dictionary:
	var c := boleh_hadiah(id, barang)
	if not c.ok: return c
	GS.take_item(barang, 1)
	Sekte.pasar.lepas_modal(barang, 1)
	s.hadiah[id] = World.day
	c.naik = 12 if SUKA[id] == barang else 8
	s.hub[id] = s.hub.get(id, 0) + c.naik
	Bus.sekte_berubah.emit()
	return c

# ---------- Bertahan ----------
func kekuatan() -> int: return 10 + 15 * lv("gerbang") + 12 * _sekutu_n() + murid().reduce(func(n: int, m: Dictionary) -> int: return n + 8 + m.akrab / 10 + m.tahap / 2, 0)
## Kalah hanya menginjak kebun: panen besok hilang, dan serbuannya boleh diulang.
func catat_bertahan(menang: bool) -> void:
	if menang:
		_tambah("bertahan")
		for m: Dictionary in murid(): _akrabkan(m.id)
	else:
		s.injak = World.day
		if lv("kebun") > 0: Sekte.kabar("Dew Garden terinjak-injak. Besok tidak ada panen.", "buruk", true)
	Bus.sekte_berubah.emit()
func _akrabkan(id: String) -> void: _murid(id).akrab = mini(100, _murid(id).akrab + 5)

# ---------- Menyamar ----------
func menyamar() -> bool: return s.samar and not Wil.ada(GS.peta)
func boleh_samar() -> Dictionary: return _tidak("Topengnya belum ada") if not terbuka("menyamar") else _tidak("Di benua, topengnya lain lagi") if Wil.ada(GS.peta) else _ya()
## Yang dihitung adalah masuk ke perkemahan sambil bertopeng, lihat tiba().
func samar_pulau(on: bool) -> Dictionary:
	var c := boleh_samar() if on else _ya()
	if not c.ok or s.samar == on: return c
	s.samar = on
	s.masuk = false
	Bus.topeng_berubah.emit()
	Bus.sekte_berubah.emit()
	return c

# ---------- Waktu ----------
## Dipanggil Sekte tiap bingkai: yang waktunya sudah sampai pulang saat itu juga, tidak menunggu ganti hari.
func tiba() -> void:
	var kini := _menit()
	var ada := false
	for id: String in s.murid:
		var m: Dictionary = s.murid[id]
		if m.tugas == "" or m.jadi or kini < m.sampai: continue
		ada = true
		if m.tugas == "pulih":
			m.tugas = ""
			Sekte.kabar("%s sudah sembuh dan menunggu tugas." % MURID[id].nama, "baik", true)
			continue
		_tambah("tugas")
		_akrabkan(id)
		var bos: String = m.tugas.trim_prefix("bos:") if m.tugas.begins_with("bos:") else ""
		var naik := _latih(id, LAMA_BOS if bos != "" else 1.0 if m.tugas == "latih" else LATIH_SAMBIL * TUGAS[m.tugas][1])
		var kini_tahap: String = Sekte.murid.Ranah.nama_tahap(m.tahap)
		if m.tugas == "latih":
			m.tugas = ""
			Sekte.kabar("%s selesai berlatih%s." % [MURID[id].nama, " dan naik ke " + kini_tahap if naik else ", tapi belum naik tahap"], "baik", true)
			continue
		if naik: Sekte.kabar("%s naik ke %s." % [MURID[id].nama, kini_tahap], "baik")
		if bos != "":
			s.bos[bos] = kini + JEDA_BOS * 1440
			if not m.menang:
				m.tugas = "pulih"
				m.sampai = kini + PULIH_BOS * 1440
				Sekte.kabar("%s kalah melawan %s dan pulang terluka. Butuh %d hari untuk sembuh." % [MURID[id].nama, BOS[bos][0], PULIH_BOS], "buruk", true)
				continue
			Bus.bos_diburu.emit(bos)
			Sekte.kabar("%s mengalahkan %s!" % [MURID[id].nama, BOS[bos][0]], "baik", true)
		m.jadi = true
		if m.tugas == "antar":
			var jauh: Array = SUKA.keys()
			jauh.sort_custom(func(a: String, b: String) -> bool: return hubungan(a) < hubungan(b))
			s.hub[jauh[0]] = s.hub.get(jauh[0], 0) + 2
		Sekte.kabar("%s sudah pulang. Terima hasilnya di halaman Morning Dew." % MURID[id].nama, "baik", true)
	for k: Dictionary in s.karavan.filter(func(x: Dictionary) -> bool: return kini >= x.sampai):
		s.karavan.erase(k)
		_sampai(k)
		ada = true
	if s.samar and not s.masuk and World.peta == "pasir" and World.tempat.has("kemah_void"):
		var p := Sekte.get_tree().get_first_node_in_group("player") as Node2D
		if p and p.position.distance_to(World.tempat.kemah_void) < 60.0:
			s.masuk = true
			_tambah("menyamar")
			ada = true
	if ada:
		GS.segarkan_warga()
		Bus.sekte_berubah.emit()

func harian(hari: int) -> void:
	tiba()
	if s.injak == hari - 1 and s.injak > 0: return
	for b: String in PANEN[lv("kebun")]: GS.add_item(b, PANEN[lv("kebun")][b])

## [peta, kunci World.tempat] untuk penanda misi "rintis:<apa>"; ["", ""] bila diurus dari halaman Morning Dew di mana saja.
func tujuan(apa: String, peta: String) -> Array:
	if BANGUNAN.has(apa): return ["embun", "rintis_" + apa]
	match apa:
		"tugas": return ["embun", "rintis_bale"]
		"bertahan": return ["embun", "rintis_gerbang"]
		"menyamar": return ["pasir", "kemah_void"]
		"laku", "pesanan":
			if apa == "pesanan": for p: Dictionary in Sekte.lapak.sanggupan(): if Wil.PULAU.has(p.kota): return [p.kota, "papan"]
			return [GS.peta if Wil.PULAU.has(GS.peta) else peta if Wil.PULAU.has(peta) else "lentera", "pasar" if apa == "laku" else "papan"]
	return ["", ""]

# ---------- Modul ----------
func hitung(apa: String) -> int:
	if not apa.begins_with("rintis:"): return -1
	apa = apa.trim_prefix("rintis:")
	if BANGUNAN.has(apa): return lv(apa)
	match apa:
		"nadi": return nadi()
		"laku", "pesanan": return maxi(s.jumlah.get(apa, 0), Sekte.lapak.s.jumlah.get(apa, 0))
		"sekutu":      # nama dagang bisa turun, hitungannya tidak
			s.jumlah.sekutu = maxi(s.jumlah.get("sekutu", 0), _sekutu_n())
			return s.jumlah.sekutu
		"tugas", "bertahan", "menyamar", "karavan": return s.jumlah.get(apa, 0)
	return -1

## Sekali saja: yang dibangun di pulau jadi modal awal sekte di benua. Nama dagang pulau terbawa sendiri, lihat lapak.nama_dagang().
func terap(kunci: String, nilai: Variant) -> bool:
	if kunci == "serbuan_pulau":
		Bus.serbuan_pulau.emit(int(nilai))
		return true
	if kunci != "warisan": return false
	if s.warisan: return true
	Sekte.kocok("warisan")
	for id: String in MURID if terbuka("murid") else []:
		_murid(id).jadi = _murid(id).tugas != "" and _murid(id).menang      # tugas yang belum selesai ikut dibayar, sesudah ini halamannya tertutup
		if _murid(id).jadi: ambil(id)
		var t: Dictionary = MURID[id].duplicate(true)
		t.merge({"tokoh": id, "asal": "cerita", "lahir": Sekte.hari - int(t.umur * Sekte.murid.HARI_TAHUN), "riwayat": [t.riwayat], "pendam": 0, "setia": 71 + _murid(id).akrab / 5, "tahap": maxi(t.tahap, _murid(id).tahap)}, true)      # yang sering disuruh di pulau lebih setia
		Sekte.murid.masukkan(t)
	s.warisan = true
	s.murid = {}
	for x: Array in [["dapur", "beras"], ["kebun", "herb"], ["bale", "kayu"], ["gerbang", "batu"]]: if lv(x[0]) > 0: Sekte.kas.simpan_barang(x[1], 10 * lv(x[0]))
	var n := _sekutu_n()
	if n > 0:
		Sekte.kas.masuk(100 * n, "cerita")
		Sekte.samar.ubah_nama(3 * n, "sahabat dari pulau")
	return true

func periksa() -> Array[String]:
	var out: Array[String] = []
	for id: String in s.lv: if not BANGUNAN.has(id) or not s.lv[id] is int or s.lv[id] < 0 or s.lv[id] > LV_MAKS: out.append("bangunan %s tingkat %s" % [id, s.lv[id]])
	for id: String in s.murid: if not MURID.has(id) or not (s.murid[id].tugas in ["", "pulih"] or TUGAS.has(s.murid[id].tugas) or BOS.has(s.murid[id].tugas.trim_prefix("bos:"))) or s.murid[id].akrab < 0 or s.murid[id].akrab > 100: out.append("murid %s: %s" % [id, s.murid[id]])
	for k: Dictionary in s.karavan: if not RUTE.has(k.rute) or k.n < 1 or k.n > MUATAN: out.append("karavan %s" % k)
	if s.karavan.size() > PERAHU: out.append("%d karavan sekaligus" % s.karavan.size())
	for d: Dictionary in [s.jumlah, s.hub]: for k: String in d: if not d[k] is int or d[k] < 0: out.append("hitungan %s: %s" % [k, d[k]])
	return out
