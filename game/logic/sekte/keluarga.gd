extends "res://logic/sekte/modul.gd"
## Keluarga: satu pasangan, kencan, Soul Lotus, anak yang tumbuh (1 tahun = 24 hari). Tidak ada undian yang bisa melukai anak.
## s: nikah id | sejak hari | mesra 0..100 | jalan {id: jumlah kencan} | kencan hari terakhir | no nomor anak berikutnya | anak [..] | angkat hari boleh mengangkat lagi
const Murid := preload("res://logic/sekte/data/nama_murid.gd")
const TAHUN := 24
const UMUR := {"bayi": 0, "kecil": 3, "remaja": 11, "dewasa": 18}
const HATI_LAMAR := 8
const HATI_DEKAT := 6
const MESRA_BENIH := 50
const BENIH_HARI := 6
const ASAH_MAKS := 20.0
const LAMA := ["laras", "bayu", "kirana"]
## Tiga teman babak satu boleh didekati bila sudah jadi pasangan, atau selama belum ada pasangan dan hatinya setinggi syarat malam aurora (bab 6).
## kenal = misi babak dua yang membuat kalian saling mengenal; kencan 0 dan 1 masih berteman, sisanya sudah mesra.
const ORANG := {
	"laras": {"nama": "Hong Ling", "elemen": "api", "kencan": [
		"Hong Ling mengajakmu menghitung lentera di beranda. Dia sengaja salah hitung supaya kalian harus mulai lagi dari awal.",
		"Kalian makan mi di pinggir jalan. Hong Ling diam-diam memindahkan semua dagingnya ke mangkukmu, terus pura-pura heran mangkuknya kosong.",
		"Hong Ling mengajarimu menari. Kakinya terinjak tiga kali. \"Nggak apa-apa, aku punya dua,\" katanya.",
		"Kalian menghanyutkan satu lentera untuk Ah Deng. Hong Ling bersandar di bahumu sampai cahayanya hilang di belokan sungai.",
		"Hong Ling bercerita jujur satu jam penuh, tanpa satu pun bohong. Habis itu dia mengaku capek sekali dan minta digendong pulang."],
		"lamaran": [
			{"w": "", "t": "Kamu mengeluarkan dua cincin giok. Hong Ling membuka mulut, siap bercanda, tapi tidak ada satu kata pun yang keluar."},
			{"w": "laras", "t": "Curang. Aku udah nyiapin tiga lelucon buat kalau-kalau hari ini datang. Sekarang lupa semua.", "r": "kaget"},
			{"w": "kau", "t": "Jadi jawabannya apa?"},
			{"w": "laras", "t": "Kamu harus tanya aku dua kali, ingat? Jawaban pertamaku: mau. Jawaban keduaku juga mau. Baru kali ini dua-duanya sama.", "r": "senyum"},
			{"w": "", "t": "Malam itu di Cloudrest digantung seribu dua ratus tujuh lentera. Hong Ling menghitungnya sendiri, dan tidak ada yang berani membetulkan."}]},
	"bayu": {"nama": "Lin Feng", "elemen": "angin", "kencan": [
		"Lin Feng mengajakmu berlatih pedang. Setelah selesai, dia baru mengaku bahwa sebenarnya dia ingin mengajakmu jalan-jalan.",
		"Kalian mengasah pedang bersama di bawah pohon. Selama dua jam tidak ada yang bicara, dan kalian berdua merasa itu percakapan yang bagus.",
		"Lin Feng membacakan lelucon dari buku catatannya. Kamu tertawa di bagian yang salah. Dia mencatat itu dengan rapi.",
		"Hujan turun di tengah jalan. Lin Feng memayungimu dengan jubahnya, lalu ikut kehujanan dengan wajah sangat puas.",
		"Lin Feng menyeduh teh pahit untuk kalian berdua. Cangkirmu diam-diam dia beri madu."],
		"lamaran": [
			{"w": "", "t": "Kamu mengeluarkan dua cincin giok. Lin Feng langsung berdiri tegak, seperti sedang menerima perintah."},
			{"w": "bayu", "t": "Tunggu sebentar. Aku juga membawa sesuatu.", "r": "kaget"},
			{"w": "", "t": "Dari balik jubahnya dia mengeluarkan sepasang cincin kayu. Ukirannya agak miring, dan jelas sudah lama dia simpan."},
			{"w": "bayu", "t": "Aku berniat melamarmu setelah leluconku cukup bagus. Ternyata aku kalah cepat. Jawabanku iya, tanpa syarat.", "r": "senyum"},
			{"w": "", "t": "Kalian memakai dua pasang cincin sekaligus. Di pesta malam itu Lin Feng menceritakan satu lelucon, dan seluruh sekte tertawa. Dia sampai harus duduk."}]},
	"kirana": {"nama": "Bai Xue", "elemen": "es", "kencan": [
		"Bai Xue ingin tahu kenapa orang suka pasar. Kalian berkeliling sampai sore, dan dia pulang membawa empat belas kancing.",
		"Kalian memasak sup. Bai Xue mencicipinya tiap sepuluh hitungan, dan waktu matang supnya tinggal setengah.",
		"Bai Xue menghitung detak jantungnya. Katanya, kalau kamu dekat selalu jadi cepat. Dia mengangguk serius, lalu minta kamu lebih dekat lagi supaya bisa dihitung ulang.",
		"Kalian berbaring melihat bintang. Bai Xue menunjuk satu yang paling terang. \"Itu sudah ada waktu aku tidur dulu. Sekarang aku melihatnya sama kamu.\"",
		"Bai Xue merajut sarung tangan untukmu. Jarinya ada enam. Katanya untuk jaga-jaga."],
		"lamaran": [
			{"w": "", "t": "Kamu mengeluarkan dua cincin giok. Bai Xue memperhatikannya dari dekat sekali."},
			{"w": "kirana", "t": "Bagus. Ini kancing jenis apa? Kok bolongnya besar?"},
			{"w": "kau", "t": "Ini cincin. Aku mau kita menikah."},
			{"w": "kirana", "t": "Oh. ...Oh! Berarti besok, besoknya lagi, dan semua besok sesudah itu sama kamu? Aku mau! Boleh dimulai sekarang?", "r": "senyum"},
			{"w": "", "t": "Malam itu turun salju di Cloudrest, padahal bukan musimnya. Bai Xue minta maaf ke semua tamu. Katanya, dia terlalu senang."}]},
	"lian": {"nama": "Zhao Lian", "elemen": "tanah", "kenal": "putri_gandum", "kencan": [
		"Zhao Lian mengajakmu memeriksa harga beras di tiga pasar. Dia menyebutnya jalan-jalan, dan kelihatannya dia sungguh menikmatinya.",
		"Kalian minum teh di kedai kecil. Zhao Lian lega sekali karena tidak ada yang membungkuk sebelum dia boleh duduk.",
		"Zhao Lian ikut turun ke sawah menanam padi. Lumpurnya sampai ke pipi, dan dia melarangmu mengelapnya. \"Biar saja. Ini gelar yang kudapat sendiri.\"",
		"Kalian kabur dari sebuah upacara lewat jendela dapur. Zhao Lian tertawa pelan sepanjang jalan sambil memegang tanganmu.",
		"Zhao Lian menaruh catatan gandumnya, lalu duduk di sampingmu tanpa membawa pekerjaan apa pun. Kamu tahu itu jarang sekali."],
		"lamaran": [
			{"w": "", "t": "Kamu mengeluarkan dua cincin giok. Zhao Lian melihatnya lama, lalu melirik ke pintu, memastikan tidak ada juru upacara."},
			{"w": "lian", "t": "Kalau aku menerima ini lewat istana, upacaranya sebelas hari dan aku harus ganti baju tiga puluh kali. Kamu sanggup?"},
			{"w": "kau", "t": "Kalau di sini, cukup satu meja dan nasi hangat."},
			{"w": "lian", "t": "Kalau begitu, di sini saja. Aku mau. Seumur hidup orang melamar takhtaku, baru kamu yang melamar aku.", "r": "senyum"},
			{"w": "", "t": "Pestanya selesai dalam satu malam. Zhao Lian menghabiskan dua mangkuk beras baru, dan tidak ada satu pun pidato."}]},
	"shuo": {"nama": "Yan Shuo", "elemen": "api", "kenal": "final", "kencan": [
		"Yan Shuo mengajakmu tanding ulang. Kalian berhenti di tengah jalan karena dia ingat supnya masih di atas api.",
		"Yan Shuo memasak untuk seluruh asrama. Kamu kebagian mengupas bawang, dan dia tertawa keras melihatmu menangis.",
		"Kalian minum arak di atap. Yan Shuo bilang, di rumah ayahnya tidak ada yang pernah duduk santai begini. Dia menggeser duduknya lebih dekat.",
		"Yan Shuo mengajarimu membumbui ikan. Tangannya hangat memegang tanganmu, dan garamnya jadi kebanyakan. Tidak ada yang mengeluh.",
		"Yan Shuo ketiduran di bahumu. Pedangnya ketinggalan di dapur, padahal dulu dia tidak pernah bisa tidur tanpa pedang di dekat tangannya."],
		"lamaran": [
			{"w": "", "t": "Kamu mengeluarkan dua cincin giok tepat waktu Yan Shuo mengangkat tutup panci. Tutup itu jatuh dan menggelinding sampai ke halaman."},
			{"w": "shuo", "t": "Kamu melamarku waktu aku bau bawang begini? Serius?", "r": "kaget"},
			{"w": "kau", "t": "Serius. Bau bawangnya juga aku suka."},
			{"w": "shuo", "t": "Ha! Ya sudah, aku mau! Ayahku selalu bilang aku harus menaklukkan sebuah rumah. Padahal yang kucari dari dulu cuma rumah yang mau menungguku makan malam.", "r": "senyum"},
			{"w": "", "t": "Yan Shuo memasak sendiri untuk pestanya dan melarang siapa pun membantu. Tamu terakhir baru pulang menjelang pagi, itu pun sambil membawa bungkusan."}]},
}
const NAMA := {
	"l": ["An Ping", "Zhi Yuan", "Hao Ran", "Ming Ze", "Shu Bai", "Jing Chen", "Yi Han", "Le Tian", "Zi Mo", "Wen Bo"],
	"p": ["Yu Tong", "Qing He", "Ruo Xi", "An Ning", "Shu Yao", "Ling Er", "Zi Lan", "Mei Lan", "Xiao Yue", "Jia Yi"]}
## Kolom: nama tombol, tahap umur, kasih, asah (bakat), kalimat.
const CARA := {
	"siram": ["Siram dengan embun", ["benih"], 2, 0.0, "Kamu menyiram Soul Lotus dengan embun pagi. Kuncupnya bergerak sedikit, seperti orang yang belum mau bangun."],
	"nyanyi": ["Nyanyikan lagu", ["benih", "bayi"], 5, 0.0, "Kamu bernyanyi pelan. Nadanya meleset, tapi {nama} tidak protes."],
	"gendong": ["Gendong keliling", ["bayi"], 6, 0.0, "Kamu menggendong {nama} keliling halaman. Baru sepuluh langkah, dia sudah tidur dan ngiler di bahumu."],
	"dongeng": ["Bacakan dongeng", ["bayi", "kecil"], 4, 0.5, "Kamu bercerita tentang bebek yang mendirikan sekte. {nama} minta diulang empat kali."],
	"main": ["Main bersama", ["kecil"], 6, 0.0, "Kalian main petak umpet. {nama} sembunyi di tempat yang sama tiga kali, dan kamu pura-pura tidak tahu."],
	"baca": ["Ajari membaca", ["kecil"], 3, 1.0, "{nama} sudah bisa menulis namanya sendiri. Dia menulisnya di dinding, di meja, dan di jubahmu."],
	"dengar": ["Dengarkan ceritanya", ["remaja"], 6, 0.0, "{nama} bercerita panjang sekali soal temannya. Kamu mendengarkan sampai teh di cangkirmu dingin."],
	"ajar": ["Ajari mengatur Qi", ["remaja"], 3, 1.0, "Kalian duduk bersila berdampingan. Qi {nama} berputar pelan, lalu dia membuka satu mata untuk mengecek apakah kamu melihat."],
	"jalan": ["Jalan ke bukit", ["kecil", "remaja"], 5, 0.4, "Kalian naik ke bukit melihat awan. {nama} bertanya kenapa awan tidak jatuh. Kamu juga jadi ikut memikirkannya."],
	"teh": ["Minum teh berdua", ["dewasa"], 4, 0.0, "{nama} yang menyeduh tehnya sekarang. Rasanya mirip buatanmu, jadi agak terlalu pahit."],
}
const TUMBUH := {
	"bayi": "Soul Lotus mekar! Di tengah kelopaknya ada seorang bayi yang sedang menguap. Namanya %s.",
	"kecil": "%s sudah bisa berlari, dan sekarang semua barang di rumah harus dinaikkan ke rak atas.",
	"remaja": "%s mulai bilang \"aku bisa sendiri\". Kadang memang bisa.",
	"dewasa": "%s genap delapan belas tahun. Kalau dia mau, sekarang dia boleh jadi murid sekte.",
}

func baru() -> void:
	s = {"nikah": "", "sejak": 0, "mesra": 0, "jalan": {}, "kencan": 0, "no": 1, "anak": [], "angkat": 0}

func siap() -> void:
	for id: String in ["lian", "shuo"]:
		if GS.D.NPCS.has(id) and not GS.hati.has(id): GS.hati[id] = 0
	if s.nikah != "": GS.pasangan = s.nikah

# ---------- Pasangan ----------
func pasangan() -> String: return s.nikah
func menikah() -> bool: return s.nikah != ""
func mesra() -> int: return s.mesra
func nama_orang(id: String) -> String: return ORANG[id].nama if ORANG.has(id) else ""

func _kenal(id: String) -> bool:
	if id in LAMA: return GS.pasangan == id or GS.bendera.has("malam_aurora") and int(GS.hati.get(id, 0)) >= HATI_DEKAT and (id != "laras" or GS.bendera.has("laras_pulang"))
	var q: int = GS.D.misi(ORANG[id].kenal)
	return GS.bendera.has("kenal_" + id) or q >= 0 and GS.quest > q

## Yang masih mungkin: sesudah menikah atau punya pasangan, hanya orang itu.
func calon() -> Array:
	if s.nikah != "": return []
	return ORANG.keys().filter(func(id: String) -> bool: return _kenal(id) and GS.pasangan in ["", id])

func boleh_kencan(id: String) -> Dictionary:
	if not ORANG.has(id): return _tidak("Tidak ada orang itu")
	if s.nikah != "" and id != s.nikah: return _tidak("Kamu sudah menikah dengan %s" % nama_orang(s.nikah))
	if s.nikah == "" and not id in calon():
		return _tidak("Kamu sudah bersama %s" % nama_orang(GS.pasangan) if GS.pasangan != "" else "Kalian belum saling kenal")
	if s.kencan >= maxi(1, Sekte.hari): return _tidak("Hari ini sudah jalan-jalan. Besok lagi")
	return {"ok": true, "why": ""}

## Sekali sehari untuk siapa pun. -> {ok, why, teks}
func kencan(id: String) -> Dictionary:
	var c := boleh_kencan(id)
	if not c.ok: return c
	var n: int = s.jalan.get(id, 0)
	s.jalan[id] = n + 1
	s.kencan = maxi(1, Sekte.hari)
	GS.hati[id] = mini(GS.HATI_MAX, int(GS.hati.get(id, 0)) + 1)
	if s.nikah == id: s.mesra = mini(100, s.mesra + 10)
	Bus.sekte_berubah.emit()
	return {"ok": true, "why": "", "teks": ORANG[id].kencan[n if n < 5 else 2 + n % 3]}

func boleh_lamar(id: String) -> Dictionary:
	if not ORANG.has(id): return _tidak("Tidak ada orang itu")
	if s.nikah != "": return _tidak("Kamu sudah menikah dengan %s" % nama_orang(s.nikah))
	if not id in calon():
		return _tidak("Kamu sudah bersama %s" % nama_orang(GS.pasangan) if GS.pasangan != "" else "Kalian belum saling kenal")
	if int(GS.hati.get(id, 0)) < HATI_LAMAR: return _tidak("Kalian belum cukup dekat. Butuh %d hati, sekarang %d" % [HATI_LAMAR, int(GS.hati.get(id, 0))])
	if Sekte.bangunan.lv("rumah_ketua") < 1: return _tidak("Bangun Sect Master's House dulu supaya kalian punya rumah")
	if not Sekte.kas.cukup({"cincin": 1}).ok: return _tidak("Butuh Paired Jade Rings. Dijual juga di pasar kota")
	return {"ok": true, "why": ""}

func lamar(id: String) -> Dictionary:
	var c := boleh_lamar(id)
	if not c.ok: return c
	if not Sekte.kas.bayar_bahan({"cincin": 1}, "hadiah"): return _tidak("Butuh Paired Jade Rings")
	_nikahkan(id)
	Bus.adegan.emit("", [{"gambar": "cg_p_lamaran"}] + ORANG[id].lamaran)
	return {"ok": true, "why": "", "teks": "Kamu dan %s resmi menikah" % nama_orang(id)}

func _nikahkan(id: String) -> void:
	s.nikah = id
	s.sejak = Sekte.hari
	s.mesra = 60
	GS.pasangan = id
	GS.hati[id] = maxi(HATI_LAMAR, int(GS.hati.get(id, 0)))
	Sekte.samar.ubah_nama(20, "pernikahan")
	Sekte.kabar("Kamu dan %s menikah. Pestanya dibicarakan sampai ke kota sebelah." % nama_orang(id), "keluarga", true)
	Bus.quest_changed.emit()
	Bus.sekte_berubah.emit()

# ---------- Anak ----------
## Termasuk benih yang belum mekar, dan yang sudah jadi murid (`murid` = nomor muridnya, 0 = di rumah).
func anak() -> Array: return s.anak.filter(func(a: Dictionary) -> bool: return not a.gugur)
func satu(no: int) -> Dictionary:
	for a: Dictionary in s.anak: if a.no == no: return a
	return {}
func umur(no: int) -> int:
	var a := satu(no)
	return 0 if a.is_empty() else maxi(0, (Sekte.hari - int(a.lahir)) / TAHUN)
func _tahap(a: Dictionary) -> String:
	if Sekte.hari < a.lahir: return "benih"
	var out := "bayi"
	for t: String in UMUR: if (Sekte.hari - int(a.lahir)) / TAHUN >= UMUR[t]: out = t
	return out

## Kamar anak: yang sudah jadi murid pindah ke asrama.
func kamar() -> int: return Sekte.bangunan.lv("rumah_ketua")
func _di_rumah() -> int: return anak().filter(func(a: Dictionary) -> bool: return a.murid == 0).size()

func boleh_tanam() -> Dictionary:
	if s.nikah == "": return _tidak("Soul Lotus harus dirawat berdua. Kamu belum menikah")
	if kamar() < 1: return _tidak("Belum ada Sect Master's House")
	if anak().any(func(a: Dictionary) -> bool: return a.tahap_umur == "benih"): return _tidak("Masih ada Soul Lotus yang belum mekar")
	if _di_rumah() >= kamar(): return _tidak("Kamar anak penuh. Naikkan Sect Master's House")
	if s.mesra < MESRA_BENIH: return _tidak("Kalian jarang berdua akhir-akhir ini. Ajak %s jalan-jalan dulu" % nama_orang(s.nikah))
	if not Sekte.kas.cukup({"benih_jiwa": 1}).ok: return _tidak("Butuh Soul Lotus Seed. Dijual di pasar kota besar")
	return {"ok": true, "why": ""}

func tanam_benih() -> Dictionary:
	var c := boleh_tanam()
	if not c.ok: return c
	if not Sekte.kas.bayar_bahan({"benih_jiwa": 1}, "hadiah"): return _tidak("Butuh Soul Lotus Seed")
	_tambah({"lahir": Sekte.hari + BENIH_HARI, "asal": "lotus"})
	Sekte.kabar("Kamu dan %s menanam Soul Lotus di kolam depan beranda." % nama_orang(s.nikah), "keluarga", true)
	Bus.sekte_berubah.emit()
	return {"ok": true, "why": "", "teks": "Kuncupnya kecil sekali. Kalau disiram tiap hari, mekarnya lebih cepat."}

func boleh_angkat() -> Dictionary:
	if Sekte.bangunan.lv("sekolah") < 1: return _tidak("Belum ada Little School")
	if kamar() < 1: return _tidak("Belum ada Sect Master's House")
	if _di_rumah() >= kamar(): return _tidak("Kamar anak penuh. Naikkan Sect Master's House")
	if Sekte.hari < s.angkat: return _tidak("Belum ada anak lain yang mencari rumah. Tanyakan lagi %d hari lagi" % (s.angkat - Sekte.hari))
	return {"ok": true, "why": ""}

## Mengangkat anak yatim dari Little School; boleh juga tanpa pasangan. Paling cepat sekali setahun.
func angkat_anak() -> Dictionary:
	var c := boleh_angkat()
	if not c.ok: return c
	s.angkat = Sekte.hari + TAHUN
	Sekte.kocok("angkat")
	var a := _angkat({})
	return {"ok": true, "why": "", "teks": "%s datang membawa satu buntalan kecil, lalu bertanya apakah bangku di beranda boleh diduduki." % a.nama}

func _angkat(o: Dictionary) -> Dictionary:
	var a := _tambah({"lahir": Sekte.hari - TAHUN * Sekte.rng.randi_range(4, 9), "asal": "angkat"}.merged(o, true))
	Sekte.kabar("%s sekarang jadi anakmu." % a.nama, "keluarga", true)
	Bus.sekte_berubah.emit()
	return a

func _tambah(o: Dictionary) -> Dictionary:
	var rng: RandomNumberGenerator = Sekte.rng
	var jk: String = "p" if rng.randf() < 0.5 else "l"
	if o.get("jk", "") in ["l", "p"]: jk = o.jk
	var pakai: Array = s.anak.map(func(x: Dictionary) -> String: return x.nama)
	var bebas: Array = NAMA[jk].filter(func(n: String) -> bool: return not n in pakai)
	if bebas.is_empty(): bebas = NAMA[jk]
	var akar: String = GS.D.SKILLS.keys()[rng.randi() % GS.D.SKILLS.size()]
	var lotus: bool = o.asal == "lotus"
	if lotus: akar = GS.root_element if rng.randf() < 0.5 else str(ORANG[s.nikah].elemen)
	var a := {"no": s.no, "nama": bebas[rng.randi() % bebas.size()], "jk": jk, "lahir": Sekte.hari, "akar": akar,
		"kasih": 50, "asah": 0.0, "asuh": 0, "murid": 0, "gugur": false}
	a.dasar = mini(85, rng.randi_range(35, 70) + (GS.realm() if lotus else 5))
	a.merge(o, true)
	a.bakat = a.dasar
	var satu_w: String = Murid.WATAK.keys()[rng.randi() % Murid.WATAK.size()]
	var dua: Array = Murid.WATAK.keys().filter(func(w: String) -> bool: return w != satu_w and not satu_w in Murid.WATAK[w].get("lawan", []) and not w in Murid.WATAK[satu_w].get("lawan", []))
	a.watak = [satu_w, dua[rng.randi() % dua.size()]]
	a.tahap_umur = _tahap(a)
	s.no += 1
	s.anak.append(a)
	return a

## Cara mengasuh yang cocok untuk umurnya: [{id, nama}]
func cara_asuh(no: int) -> Array:
	var a := satu(no)
	return [] if a.is_empty() else CARA.keys().filter(func(c: String) -> bool: return a.tahap_umur in CARA[c][1]).map(func(c: String) -> Dictionary: return {"id": c, "nama": CARA[c][0]})

## Sekali sehari per anak. -> {ok, why, teks}
func boleh_asuh(no: int) -> Dictionary:
	var a := satu(no)
	if a.is_empty() or a.gugur: return _tidak("Anak itu tidak ada")
	if a.asuh >= maxi(1, Sekte.hari): return _tidak("Hari ini kalian sudah berdua. Besok lagi")
	return {"ok": true, "why": ""}

func asuh(no: int, cara: String) -> Dictionary:
	var b := boleh_asuh(no)
	if not b.ok: return b
	var a := satu(no)
	if not CARA.has(cara) or not a.tahap_umur in CARA[cara][1]: return _tidak("Belum cocok untuk umurnya")
	var c: Array = CARA[cara]
	a.asuh = maxi(1, Sekte.hari)
	a.kasih = mini(100, a.kasih + c[2])
	a.asah = minf(ASAH_MAKS, a.asah + c[3] * (1.0 + Sekte.bangunan.efek("didik")))
	a.bakat = mini(100, a.dasar + int(a.asah))
	if cara == "siram": a.lahir = maxi(Sekte.hari + 1, a.lahir - 1)
	Bus.sekte_berubah.emit()
	return {"ok": true, "why": "", "teks": (c[4] as String).format({"nama": "kuncup itu" if a.tahap_umur == "benih" else a.nama})}

func namai(no: int, nama: String) -> bool:
	var a := satu(no)
	nama = nama.strip_edges().left(20)
	if a.is_empty() or nama == "": return false
	a.nama = nama
	if a.murid > 0:
		var m: Dictionary = Sekte.murid.satu(a.murid)
		if not m.is_empty(): m.nama = nama
	Bus.sekte_berubah.emit()
	return true

func boleh_jadi_murid(no: int) -> Dictionary:
	var a := satu(no)
	if a.is_empty() or a.gugur: return _tidak("Anak itu tidak ada")
	if a.murid > 0: return _tidak("%s sudah jadi murid" % a.nama)
	if a.tahap_umur != "dewasa": return _tidak("Tunggu sampai umurnya delapan belas tahun")
	if Sekte.murid.jumlah() >= Sekte.murid.tempat(): return _tidak("Asrama penuh")
	return {"ok": true, "why": "", "teks": "Sebagai murid, %s bisa kamu kirim bertugas dan berperang. Artinya dia juga bisa terluka, bahkan gugur. Kalau kamu belum rela, biarkan dia di rumah." % a.nama}

## Atas pilihan pemain saja. Sesudah ini ia orang dewasa dan mengikuti aturan murid biasa.
func jadi_murid(no: int) -> Dictionary:
	var c := boleh_jadi_murid(no)
	if not c.ok: return c
	var a := satu(no)
	var m: Dictionary = Sekte.murid.buat({"nama": a.nama, "jk": a.jk, "lahir": a.lahir, "akar": a.akar, "bakat": a.bakat, "watak": a.watak, "asal": "anak"})
	m.setia = maxi(60, a.kasih)
	var n: int = Sekte.murid.masukkan(m)
	if n <= 0: return _tidak("Asrama penuh")
	a.murid = n
	Sekte.kabar("%s sekarang murid sekte. Dia minta dipanggil \"murid\" saja di depan orang, jangan \"nak\"." % a.nama, "keluarga", true)
	Bus.sekte_berubah.emit()
	return {"ok": true, "why": "", "no": n}

# ---------- Hari berganti ----------
func harian(hari: int) -> void:
	if s.mesra > 40: s.mesra -= 1
	for a: Dictionary in s.anak:
		if a.gugur: continue
		if a.get("sambut", false): _sambut(a)
		if a.murid > 0: _periksa_murid(a)
		# Pasangan ikut menjaga; hanya orang tua tunggal yang lama tidak menengok membuat anak menjauh, itu pun sedikit.
		elif s.nikah == "" and hari - a.asuh > 3 and a.kasih > 30 and a.tahap_umur in ["bayi", "kecil", "remaja"]: a.kasih -= 1
		var t := _tahap(a)
		if t != a.tahap_umur:
			var lahir: bool = a.tahap_umur == "benih"
			a.tahap_umur = t
			if a.murid == 0: Sekte.kabar(TUMBUH[t] % a.nama, "keluarga", true)
			if lahir: _lahir(a)

func _lahir(a: Dictionary) -> void:
	Sekte.bangunkan("Soul Lotus mekar. Anakmu lahir")
	a.sambut = true
	Bus.sekte_berubah.emit()
	_sambut(a)

## Adegan kelahiran menunggu hari berikutnya bila pemain sedang disambar petir, bertempur, atau tumbang.
func _sambut(a: Dictionary) -> void:
	if GS.tribulation or not GS.playing or GS.hp <= 0.0 or Sekte.perang.bertempur(): return
	a.erase("sambut")
	Bus.adegan.emit.call_deferred("", [{"gambar": "cg_p_anak"},
		{"w": "", "t": "Kelopak Soul Lotus terbuka satu per satu. Di tengahnya, seorang bayi menguap lebar, lalu menggenggam jarimu erat sekali."},
		{"w": s.nikah, "t": {"laras": "Kecil banget... Eh, jangan ketawa. Aku nggak nangis, ini kena asap lentera.", "bayu": "Aku sudah menyiapkan sambutan resmi. Sekarang aku tidak ingat satu kata pun.",
			"kirana": "Jarinya sepuluh. Sudah kuhitung tiga kali. Semuanya bergerak sendiri!", "lian": "Tidak perlu gelar. Tidak perlu upacara. Kamu cukup jadi anak yang kenyang dan senang, ya.",
			"shuo": "Ha! Suaranya kencang! Pasti nanti nafsu makannya juga besar. Aku masak apa, ya?"}.get(s.nikah, ""), "r": "senyum"},
		{"w": "", "t": "Bayi itu kalian beri nama %s." % a.nama}])

func _periksa_murid(a: Dictionary) -> void:
	if not Sekte.murid.satu(a.murid).is_empty(): return
	if Sekte.murid.almarhum().any(func(m: Dictionary) -> bool: return m.no == a.murid):
		a.gugur = true
		Sekte.kabar("Tempat duduk %s di meja makan dibiarkan kosong. Tidak ada yang tega memindahkan mangkuknya." % a.nama, "keluarga", true)
	else:
		a.murid = 0
		Sekte.kabar("%s pulang ke rumah dan langsung mencari makanan di dapur." % a.nama, "keluarga")

func terap(kunci: String, nilai: Variant) -> bool:
	match kunci:
		"menikah":
			if s.nikah == "" and ORANG.has(nilai) and GS.pasangan in ["", nilai]: _nikahkan(nilai)
			elif s.nikah != nilai: push_warning("menikah ditolak: " + str(nilai))
			return true
		"anak_angkat":      # true, atau {nama, jk}
			_angkat(nilai if nilai is Dictionary else {})
			return true
	return false

func hitung(apa: String) -> int:
	match apa:
		"menikah": return int(s.nikah != "")
		"rumah_tangga": return int(s.nikah != "" or GS.bendera.has("sendiri"))
		"anak": return maxi(anak().size(), int(GS.bendera.has("tanpa_anak")))
		"anak_dewasa": return anak().filter(func(a: Dictionary) -> bool: return a.tahap_umur == "dewasa").size()
	return -1

func periksa() -> Array[String]:
	var out: Array[String] = []
	if s.nikah != "" and (not ORANG.has(s.nikah) or GS.pasangan != s.nikah): out.append("pasangan tidak cocok: %s / %s" % [s.nikah, GS.pasangan])
	if s.mesra < 0 or s.mesra > 100: out.append("mesra di luar batas")
	var nomor := {}
	for a: Dictionary in s.anak:
		if nomor.has(a.no) or a.no >= s.no: out.append("nomor anak ganda: %d" % a.no)
		nomor[a.no] = true
		if a.kasih < 0 or a.kasih > 100 or a.bakat < 1 or a.bakat > 100 or a.asah > ASAH_MAKS: out.append("angka anak di luar batas: %s" % a.nama)
		if a.murid > 0 and a.tahap_umur != "dewasa": out.append("anak di bawah umur jadi murid: %s" % a.nama)
	return out

func _tidak(why: String) -> Dictionary: return {"ok": false, "why": why}
