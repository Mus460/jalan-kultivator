extends Node2D
## Orang yang sedang ikut berjalan (GS.teman): mengikuti pemain, membantu bertarung, sesekali nyeletuk. Tidak bisa mati.
## Celetukan (`ucap`) digambar ui/hud.gd supaya hurufnya tajam.
const Gerak := preload("res://actors/gerak.gd")
const Aura := preload("res://render/aura.gd")
const WARNA := {"laras": Color("ff9a5a"), "bayu": Color("b8ffd2"), "kirana": Color("9be8ff"), "lian": Color("e8b46c"), "shuo": Color("ff7a45")}      # aura
const DEKAT := 34.0              # jarak santai; di luar jangkauan sapaan 20 px, supaya E tetap untuk memetik
const JAUH := 250.0              # tertinggal sejauh ini: muncul di dekat pemain
const LAWAN := 130.0             # musuh dibantu bila sedekat ini dari pemain
const KUAT := 0.25               # bagian dari GS.atk() per pukulan
const HAMPA := Vector2.INF
## jarak = jangkauan serang, jeda = detik antar serangan
const GAYA := {"laras": {"jarak": 62.0, "jeda": 1.5}, "bayu": {"jarak": 24.0, "jeda": 0.62}, "kirana": {"jarak": 135.0, "jeda": 1.8},
	"lian": {"jarak": 110.0, "jeda": 1.9}, "shuo": {"jarak": 26.0, "jeda": 0.8}}
## [syarat GS, suasana, ucapan]. Suasana: "" kapan saja, jenis cuaca, "malam", atau kejadian: temu, bos, petir, luka.
const KATA := {
	"laras": [
		["", "temu", "Jangan jalan di depanku, di belakang juga jangan. Nah, di sebelahku aja."],
		["", "temu", "Aku ikut ya. Kalau ada yang nanya, bilang aja aku nyasar."],
		["", "bos", "Yang besar itu bagianmu. Aku urus sisanya, kalau masih ada."],
		["", "petir", "Kesengsaraan itu urusanmu sama langit, ya. Aku nonton dari sini aja."],
		["", "luka", "Heh, kamu berdarah! Minum pil dulu, baru lanjut gaya-gayaan."],
		["", "hujan", "Dandan rambut satu jam, kena hujan semenit langsung bubar."],
		["", "hujan", "Sepatuku basah semua. Untung mulutku masih bisa ngomel."],
		["", "badai", "Kalau nanti kesambar, jangan kena mukaku, ya. Mukaku lagi bagus."],
		["", "kabut", "Kabut setebal ini enak buat nyopet. Cuma bilang lho, aku nggak ngapa-ngapain."],
		["", "salju", "Dingin banget. Jari kakiku udah nggak kerasa, masih sepuluh nggak ya?"],
		["", "debu", "Aduh, pasirnya masuk mulut semua."],
		["", "malam", "Dua belas bintang, tiga belas... eh, yang itu kunang-kunang."],
		["", "malam", "Malam di luar Lantern Harbor gelap banget, ya. Nggak ada yang mau nyalain lampu?"],
		["peta:embun & !ranu_gugur", "", "Elder salah panggil namaku lagi. Kali ini jadi 'Mei Lan'. Ya udah, kubiarin aja."],
		["peta:embun", "", "Pulau sekecil ini dan kamu masih bisa nyasar? Hebat juga."],
		["peta:embun & ranu_gugur", "", "Aku udah taruh gula di dapur, di tempat yang dulu ditunjukin Elder Ruan."],
		["peta:lentera", "", "Jangan nengok. Aku masih punya utang sama tukang bakpao itu."],
		["peta:lentera", "", "Lentera ketiga dari kiri itu miring. Udah sebelas tahun. Biarin aja, aku suka."],
		["peta:kabut", "", "Tangga lagi, tangga lagi. Orang sini nggak kasihan sama lutut, apa?"],
		["peta:pasir", "", "Aku nggak suka tempat ini. Jalan terus aja, sambil ajak aku ngobrol, ya."],
		["peta:puncak", "", "Lord Snow membungkuk ke aku sampai topinya jatuh. Kami pura-pura nggak lihat."],
		["peta:langit", "", "Jangan lihat ke bawah. Aku barusan lihat, dan aku nyesel."],
		["pasangan:laras", "", "Tanganmu nganggur, tanganku juga. Sayang banget, kan?"],
		["pasangan:laras", "malam", "Kalau kamu tidur duluan, biar aku yang ngitung lenteranya malam ini."],
	],
	"bayu": [
		["", "temu", "Aku jalan di kirimu, setengah langkah di belakang. Maaf, sudah kebiasaan."],
		["", "temu", "Aku siap. Silakan jalan duluan. Aku janji tidak mengomentari caramu melangkah."],
		["", "bos", "Perhatikan bahunya, jangan cakarnya. Bahunya selalu bergerak lebih dulu."],
		["", "petir", "Petir tidak bisa ditebas. Aku pernah coba. Cepat berdiri di tanah kering."],
		["", "luka", "Kamu berdarah. Mundur dulu sebentar, itu tidak berarti kalah."],
		["", "hujan", "Pedang harus dilap tiap habis hujan. Di pulaumu, berarti tiap hari."],
		["", "badai", "Pedangku besi, pedangmu juga, dan ini badai petir. Kita kurang pikir panjang."],
		["", "kabut", "Aku suka kabut. Semua orang jadi sama-sama tersesat, bukan aku saja."],
		["", "salju", "Kenapa salju turunnya pelan? Karena tidak ada yang menunggu. Eh, kok jadi sedih."],
		["", "debu", "Sarung pedangku kemasukan pasir. Nanti harus kubersihkan tiga kali."],
		["", "malam", "Nanti kamu tidur saja, biar aku yang jaga. Aku memang susah tidur."],
		["", "malam", "Bulan sabit itu lambang sekteku. Tapi dilihat dari sini lebih enak, tidak ada tugasnya."],
		["peta:embun & !ranu_gugur", "", "Elder Ruan tanya tidurku nyenyak atau tidak. Aku gugup, sampai menjawab sambil berdiri tegap."],
		["peta:embun", "", "Boss Qian menawar pedangku, lalu sepatuku. Terakhir, dia tanya harga diriku berapa."],
		["peta:embun & ranu_gugur", "", "Tadi pagi bangku Elder Ruan kulap, lalu hujan turun lagi. Mungkin beliau memang suka begitu."],
		["peta:lentera", "", "Kata penjual itu, harganya khusus untukku. Sepertinya aku dimahalkan."],
		["peta:kabut", "", "Anak tangganya dua ratus tiga. Aku hafal karena dulu dihukum menyapunya, gara-gara tertawa."],
		["peta:kabut", "", "Ah Qing melihat kita. Sebelum makan siang, seisi lembah pasti sudah tahu."],
		["peta:pasir", "", "Tidak ada pohon untuk berteduh. Cocok untuk latihan, tapi aku tidak menyarankannya."],
		["peta:puncak", "", "Bai Xue bertanya apakah leluconku sedang sakit. Aku tidak tahu harus jawab apa."],
		["peta:langit", "", "Pilarnya patah semua. Yang membangun pasti terus menambah dan tidak tahu kapan berhenti."],
		["pasangan:bayu", "", "Tadi jarak kita setengah langkah, sekarang tinggal seperempat. Aku cuma melapor."],
		["pasangan:bayu", "", "Aku sudah menyiapkan lelucon untukmu hari ini. Tapi nanti saja, aku gugup."],
	],
	"kirana": [
		["", "temu", "Aku ikut! Aku sudah pakai dua kaus kaki, tapi di kaki yang sama. Salah, ya?"],
		["", "temu", "Ternyata jalan kaki itu gampang. Hampir jatuh terus, tapi tidak pernah jadi."],
		["", "bos", "Wah, dia besar sekali! Kita sudah coba menyapanya belum?"],
		["", "petir", "Dulu waktu langit begini, aku selalu tidur. Sekarang aku bisa menonton. Semangat!"],
		["", "luka", "Darahmu keluar! Itu harusnya di dalam, kan? Cepat minum pil!"],
		["", "hujan", "Hujan itu sebenarnya salju, cuma dia tidak sabar mau cepat sampai."],
		["", "badai", "Berisik sekali! Tiga ratus tahun lalu petirnya juga sekeras ini."],
		["", "kabut", "Kabut itu awan yang kecapekan, ya? Kita jalannya pelan-pelan saja, kasihan."],
		["", "salju", "Salju! Rasanya seperti ketemu teman lama. Halo!"],
		["", "debu", "Pasirnya terbang semua! Memang boleh begitu?"],
		["", "malam", "Dulu bintang itu ada di sebelah sana. Ternyata dia pindah juga, seperti aku."],
		["", "malam", "Aku belum mengantuk. Aku kan sudah tidur tiga ratus tahun."],
		["peta:embun & !ranu_gugur", "", "Elder Ruan memberiku bangku yang basah. Aku suka, dinginnya seperti di rumah."],
		["peta:embun", "", "Kata Madam Su, kualinya jangan disentuh. Jadi aku sentuh sendoknya saja."],
		["peta:embun & ranu_gugur", "", "Elder Ruan pernah bilang senang ada yang lebih tua darinya. Aku kangen beliau."],
		["peta:lentera", "", "Siang-siang lampunya dinyalakan semua! Aku mengerti, mereka takut kemalaman."],
		["peta:lentera", "", "Mi! Ini tali, tapi bisa dimakan! Siapa yang pertama kali punya ide begini?"],
		["peta:kabut", "", "Bambu tumbuh sejengkal sehari. Aku tiga ratus tahun tidak tumbuh sama sekali."],
		["peta:pasir", "", "Jadi begini rasanya panas. Aku mau lagi! ...Eh, tidak jadi, sudah cukup."],
		["peta:puncak", "", "Lord Snow menyimpan sepatu kecilku tiga ratus tahun, dan disemir tiap pagi."],
		["peta:langit", "", "Tinggi sekali! Kalau jatuh dari sini, kita sempat mengobrol dulu."],
		["pasangan:kirana", "", "Daftar kesukaanku hari ini: nomor satu kamu, nomor dua sup. Bedanya tipis."],
		["pasangan:kirana", "salju", "Tanganku dingin. Aku tidak mengeluh, aku minta digandeng."],
	],
	"lian": [
		["", "temu", "Ayo berangkat, sebelum ada yang sempat menyusun upacara pelepasan."],
		["", "temu", "Aku ikut. Buku catatanku kubawa, jadi kalau boros di jalan, kucatat."],
		["", "bos", "Badannya besar, makannya pasti banyak. Pantas lumbung daerah ini kosong."],
		["", "petir", "Aku mundur dulu. Langit tidak bisa diajak berunding, dan aku sudah pernah coba."],
		["", "luka", "Kamu berdarah. Minum pilnya sekarang, tolong. Itu bukan saran."],
		["", "hujan", "Hujan bagus buat padi. Buat sepatuku tidak, tapi padi lebih penting."],
		["", "badai", "Kalau di istana, badai begini rapatnya tetap jalan. Sekarang aku malah bisa menonton."],
		["", "kabut", "Jarak pandangnya sepuluh langkah. Mirip laporan pajak daerah."],
		["", "salju", "Salju setebal ini berarti panen gandumnya bagus. Kamu boleh ikut senang."],
		["", "debu", "Pasir masuk ke bukuku. Halaman pengeluaran sekarang bunyinya kresek-kresek."],
		["", "malam", "Jam segini biasanya aku memanjat keluar lewat jendela dapur. Lewat pintu ternyata lebih enak."],
		["", "malam", "Tehnya masih ada setengah kantong. Kalau kamu mau berhenti sebentar, aku tidak keberatan."],
		["peta:embun", "", "Pulau ini tidak punya juru upacara satu pun. Aku mulai mengerti kenapa kamu betah."],
		["peta:w33", "", "Pelan sedikit jalannya. Kalau penjaga itu mengenaliku, kita harus berhenti untuk dihormati."],
		["peta:w63", "", "Old Gu menghitung daun yang jatuh. Aku menghitung ulang. Hasilnya sama. Kami berdua puas."],
		["peta:w73", "", "Harga beras di papan itu naik dua keping dari kemarin. Siapa yang sedang menimbun, ya?"],
		["pasangan:lian", "", "Tidak ada yang mengumumkan namaku, tidak ada yang berlutut. Cuma jalan berdua. Aku suka sekali."],
		["pasangan:lian", "malam", "Jangan cepat-cepat sampai. Aku belum selesai menikmati tidak punya jadwal."],
	],
	"shuo": [
		["", "temu", "Ha! Akhirnya diajak juga! Wajan kecilnya sudah kubawa dari tadi."],
		["", "temu", "Jalan kaki bikin lapar. Bagus! Berarti makan malamnya makin enak."],
		["", "bos", "Wah, besar sekali! Kamu kiri, aku kanan! Yang kalah cepat cuci piring!"],
		["", "petir", "Itu pertarunganmu! Aku di sini saja, siap-siap masak yang banyak!"],
		["", "luka", "Hei, hei, darahmu itu! Minum pil dulu! Mati sebelum makan itu rugi besar!"],
		["", "hujan", "Hujan begini enaknya sup jahe. Atau sup apa saja, asal panas."],
		["", "badai", "Ha! Petirnya lebih berisik dari aku! Akhirnya ada lawan!"],
		["", "kabut", "Aku tidak lihat apa-apa, tapi aku mencium bawang goreng. Berarti ada desa di sebelah sana."],
		["", "salju", "Kalau dingin, dekat-dekat sini saja. Apiku gratis!"],
		["", "debu", "Puh! Pasirnya asin! Kalau dijemur, bisa buat masak tidak, ya?"],
		["", "malam", "Kalau dengar bunyi gemuruh, itu bukan harimau. Itu perutku."],
		["", "malam", "Waktu kecil aku latihan pedang sampai jam segini. Sekarang aku jalan-jalan. Jauh lebih enak!"],
		["peta:embun", "", "Madam Su menyuruhku mencicipi supnya. Kubilang kurang garam. Aku dipukul pakai sendok, ha!"],
		["peta:w33", "", "Di arena itu kamu bikin rusukku retak dua! Kalau lewat sini aku selalu kangen."],
		["peta:w63", "", "Dapur sekte ini besar, dan isinya orang lapar semua. Buatku ini surga."],
		["peta:w73", "", "Cium itu! Bakpao, sate, ikan bakar! Sebentar saja, ya? Sebentar!"],
		["pasangan:shuo", "", "Hari ini aku mau masak kesukaanmu. Jadi kasih tahu dulu, jangan bilang terserah!"],
		["pasangan:shuo", "malam", "Kalau capek bilang, ya. Aku kuat gendong kamu. Wajannya kamu yang pegang."],
	],
}
static var _sudah := {}          # ucapan yang sudah terdengar, supaya habis dulu sebelum berulang

var id := ""
var vel := Vector2.ZERO
var z := 0.0
var bayang := []       # lihat player.gd
var facing := Vector2.DOWN
var ucap := ""
var kain := Color.WHITE          # warna seragam, dipakai murid_ikut.gd
var _ucap_t := 0.0
var _kata_t := 25.0
var _kejadian_t := 0.0
var _n := {}                     # butir di World.npcs, posisinya diperbarui di sini
var _pl: Node2D
var _tex: Texture2D
var _jejak: Array[Vector2] = []
var _tuju := HAMPA
var _pikir := 0.0
var _macet := 0.0
var _jeda := 0.0
var _atk_t := 0.0
var _musuh: Node2D
var _walk := 0.0
var _duduk := false
var _asap := 1.0                 # umur kepulan saat muncul

func _ready() -> void:
	add_to_group("pendamping")
	Bus.warga_berubah.connect(_sinkron)
	Bus.quest_changed.connect(_sinkron)
	Bus.topeng_berubah.connect(_sinkron)
	Bus.stage_up.connect(func(_s: int, _m: bool) -> void: _sinkron())
	Bus.player_respawned.connect(func() -> void: if id != "": _muncul())
	Bus.tribulation_started.connect(func(_x: int) -> void: _celetuk("petir"))
	_sinkron()

func _pemain() -> Node2D:
	if not is_instance_valid(_pl): _pl = get_tree().get_first_node_in_group("player") as Node2D
	return _pl

## Samakan dengan GS.teman dan pastikan tercatat di World.npcs.
func _sinkron() -> void:
	if GS.teman != id:
		id = GS.teman
		ucap = ""
		_musuh = null
		_n = {}
		visible = id != ""
		if id != "":
			_tex = Art.tex("laku_" + id if Art.has("laku_" + id) else "npc_" + id if Art.has("npc_" + id) else "player")      # npc_: hanya dua bingkai diam
			var asal: Variant = null
			for w in World.warga: if w.id == id: asal = w.pos
			_muncul()
			if asal is Vector2 and _pemain() and _pl.position.distance_to(asal) < 90.0: position = asal      # diajak di tempat: berangkat dari tempatnya berdiri
			_n = {"id": id, "pos": position, "ikut": true}
			_kata_t = randf_range(25.0, 50.0)
			if not World.sambung: _celetuk("temu")      # menyeberang batas bukan bertemu lagi
	# selangkah di belakang pemain, dan ikut padam waktu pemain menyamar
	Aura.pasang(self, maxi(0, GS.Ranah.undak_aura(Sekte.samar.tahap_tampak()) - 1) if id != "" else 0, WARNA.get(id, Color.WHITE))
	if id != "" and not World.npcs.any(func(x: Dictionary) -> bool: return x.id == id):
		World.npcs.append(_n)

## Melompat ke pijakan kosong di serong belakang pemain.
func _muncul() -> void:
	if _pemain() == null: return
	var f: Vector2 = _pl.facing
	transform = World.tegak(_pl.position)
	for r: float in [30.0, 22.0, 44.0, 14.0]:
		var ketemu := false
		for k in 8:
			var p := _pl.position + (-f).rotated(0.9 + ceilf(k / 2.0) * (PI / 4.0) * (1 if k % 2 else -1)) * r
			if World._box(p, 4.0, false) or World.depth_at(p) > World.DEEP or not _lurus(p, _pl.position): continue
			position = p
			ketemu = true
			break
		if ketemu: break
	vel = Vector2.ZERO
	_jejak.clear()
	_tuju = HAMPA
	_macet = 0.0
	_asap = 0.0

func _lurus(a: Vector2, b: Vector2) -> bool:
	var n := ceili(a.distance_to(b) / 6.0)
	for i in range(1, n + 1): if World._box(a.lerp(b, float(i) / n), 4.0, false): return false
	return true

func _physics_process(dt: float) -> void:
	if id == "" or not World.ready_data() or _pemain() == null: return
	_ucap_t -= dt
	if _ucap_t <= 0.0: ucap = ""
	_jeda -= dt
	_atk_t -= dt
	_asap += dt * 2.5
	_kejadian_t -= dt
	var terbang: bool = _pl.flying
	z = move_toward(z, 14.0 if terbang else 0.0, dt * 50.0)
	if _jejak.is_empty() or _jejak[-1].distance_to(_pl.position) > 12.0:
		_jejak.append(_pl.position)
		if _jejak.size() > 40: _jejak.pop_front()
	var jarak := position.distance_to(_pl.position)
	if jarak > JAUH or _macet > 1.4 or (not terbang and z < 1.0 and World.blocked(position)):
		_muncul()
		jarak = position.distance_to(_pl.position)
	_pikir -= dt
	if _pikir <= 0.0:
		_pikir = 0.15
		_musuh = _cari_musuh()
		_tuju = _arah(jarak, terbang)
	_duduk = _pl.meditating and _tuju == HAMPA and jarak < 80.0
	_gerak(dt, jarak, terbang)
	if _musuh and is_instance_valid(_musuh) and _jeda <= 0.0 and _musuh.hit_dist(position) <= GAYA[id].jarak: _serang()
	_bicara(dt)
	_n.pos = position
	queue_redraw()

## Titik yang dituju sekarang, atau HAMPA bila sudah nyaman di tempat.
func _arah(jarak: float, terbang: bool) -> Vector2:
	if GS.tribulation:      # petir memburu pemain: beri ruang, jangan menghalangi
		return position + _pl.position.direction_to(position) * 40.0 if jarak < 105.0 else HAMPA
	if _musuh and _musuh.hit_dist(position) > GAYA[id].jarak * 0.8 and (terbang or _lurus(position, _musuh.position + _musuh.position.direction_to(position) * 14.0)): return _musuh.position
	if _musuh and GAYA[id].jarak > 40.0 and _musuh.hit_dist(position) < 26.0: return position + _musuh.position.direction_to(position) * 30.0
	if jarak < (DEKAT if _musuh == null else 90.0):
		_jejak.clear()
		return position + _pl.position.direction_to(position) * 16.0 if jarak < 28.0 and _musuh == null and _pl.vel.length() < 5.0 else HAMPA      # beri jarak supaya E tetap bebas
	if terbang or _lurus(position, _pl.position):
		_jejak.clear()
		return _pl.position
	for i in range(_jejak.size() - 1, -1, -1):      # jejak pemain pasti bisa dilalui: ambil yang terjauh yang terlihat
		if position.distance_to(_jejak[i]) < 120.0 and _lurus(position, _jejak[i]):
			for k in i: _jejak.pop_front()
			return _jejak[0] if _jejak.size() < 2 or position.distance_to(_jejak[0]) > 4.0 else _jejak[1]      # sudah di titik itu tetapi titik berikutnya terhalang sudut: tetap ke sana, jangan diam
	return _pl.position

func _gerak(dt: float, jarak: float, terbang: bool) -> void:
	var mau := Vector2.ZERO
	if _tuju != HAMPA and position.distance_to(_tuju) > 4.0 and _atk_t <= 0.0:
		mau = position.direction_to(_tuju) * (clampf(jarak * 2.4, 70.0, 215.0) if _musuh == null else 125.0)
	vel = vel.lerp(mau, 1.0 - exp(-(5.0 if terbang else 11.0) * dt))
	var langkah := vel * dt
	var ke := World.move(position, langkah, 4.0, terbang or z > 4.0)
	if mau != Vector2.ZERO and not terbang and (ke - position).length() < langkah.length() * 0.35:
		var geser := Gerak.slip(position, langkah, 4.0)
		if geser != Vector2.ZERO: ke = World.move(position, geser, 4.0)
	_macet = _macet + dt if mau != Vector2.ZERO and (ke - position).length() < 0.15 and jarak > DEKAT * 1.5 else 0.0
	_walk += (ke - position).length() * 0.11
	position = ke
	if _atk_t > 0.0: return
	if mau != Vector2.ZERO: facing = mau.normalized()
	elif jarak < 90.0 and _musuh == null: facing = position.direction_to(_pl.position)

# ---------------------------------------------------------------- bertarung
## Hanya yang sudah memusuhi pemain; yang masih tidur tidak dibangunkan.
func _cari_musuh() -> Node2D:
	if GS.tribulation or _pl.dead or _pl.meditating: return null
	var best := LAWAN
	var out: Node2D
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.get("dead") == true or float(e.get("hp")) <= 0.0 or e.get("state") in [null, 0, 1, 6]: continue      # WANDER, SUSPECT, RETURN
		var d: float = e.hit_dist(_pl.position)
		if e == _musuh: d -= 30.0      # tidak bimbang di antara dua sasaran
		if d < best:
			best = d
			out = e
	return out

func _tenaga() -> float: return KUAT * (1.0 + GS.dao.n("pendamping_daya"))

func _serang() -> void:
	var cb := get_tree().get_first_node_in_group("combat")
	if cb == null: return
	var arah := position.direction_to(_musuh.position + Vector2(0, -4))
	var dmg: float = GS.atk() * _tenaga() * (1.0 + cb.senjata.semangat())
	facing = arah
	_jeda = float(GAYA[id].jeda) * randf_range(0.9, 1.15)
	_atk_t = 0.3
	cb.sumber = {"kawan": true}      # ikut ke peluru dan pewaktunya
	match id:
		"bayu":
			Sfx.play("swing_1", position, -7.0)
			cb.melee(position + World.naik(Vector2(0, -z)), arah, dmg, 34.0, false, randf() < 0.5)
		"kirana":
			cb.shoot("ice", position + arah * 8.0, arah, dmg, "player")
			_lepaskan(cb, arah)
		"shuo":
			Sfx.play("swing_2", position, -6.0)
			cb.melee(position + World.naik(Vector2(0, -z)), arah, dmg * 0.8, 36.0, false, randf() < 0.5)
			Bus.explosion.emit(position + arah * 22.0, 10.0, "api")
			for e in get_tree().get_nodes_in_group("enemies"):
				if e.hp > 0.0 and e.hit_dist(position + arah * 22.0) <= 16.0: e.hurt(dmg * 0.4, "api", arah * 40.0)
		"lian":      # tiga pasak batu merambat di tanah
			Sfx.play("quake", position, -9.0)
			var kena := {}
			for k in 3:
				cb.later(k * 0.09, func() -> void:
					var p := position + arah * (34.0 + k * 34.0)
					if World.blocked(p): return
					Bus.jurus.emit("tombak", p, arah)
					for e in get_tree().get_nodes_in_group("enemies"):
						if kena.has(e) or e.hp <= 0.0 or e.hit_dist(p) > 18.0: continue
						kena[e] = true
						e.hurt(dmg * 1.3, "tanah", arah * 70.0))
		"laras":      # kipas api tidak lewat peluru: bola api membakar hutan di sekitar pemain
			Sfx.play("fire", position, -5.0)
			var kena := {}
			for k in 3:
				cb.later(k * 0.07, func() -> void:
					for s in [-1, 0, 1]:
						if k == 0 and s != 0: continue
						var p := position + arah.rotated(s * 0.42) * (24.0 + k * 20.0)
						Bus.explosion.emit(p, 11.0 + k * 2.0, "api")
						for e in get_tree().get_nodes_in_group("enemies"):
							if kena.has(e) or e.hp <= 0.0 or e.hit_dist(p) > 16.0: continue
							kena[e] = true
							e.hurt(dmg, "api", arah * 60.0)
							if e.hp > 0.0 and not e.is_boss: e.apply_status("burn", 0.5))      # satu denyut; pada bos persen darahnya melebihi tenaga teman jalan lain

	cb.sumber = {}

## combat.shoot mewariskan tinggi dan laju pemain; ini tembakan orang lain.
func _lepaskan(cb: Node, arah: Vector2) -> void:
	var s: RefCounted = cb.shots[-1]
	s.z = 10.0 + z
	s.fly = z > 4.0
	s.v = arah * float(s.d.speed)

# ---------------------------------------------------------------- celetukan
func _bicara(dt: float) -> void:
	if _musuh:
		if _kejadian_t <= 0.0 and GS.hp < GS.max_hp() * 0.3: _celetuk("luka")
		elif _kejadian_t <= 0.0 and _musuh.get("is_boss") == true: _celetuk("bos")
		return
	if GS.tribulation or _pl.dead: return
	_kata_t -= dt
	if _kata_t > 0.0: return
	_kata_t = randf_range(80.0, 150.0)
	var w := get_tree().get_first_node_in_group("weather")
	var suasana: Array = ["", str(w.get("kind")) if w else ""]
	if World.is_night(): suasana.append("malam")
	_ucapkan(suasana)

func _celetuk(kejadian: String) -> void:
	if id == "" or _kejadian_t > 0.0: return
	_kejadian_t = 90.0 if kejadian != "temu" else 0.0
	_ucapkan([kejadian])

func _ucapkan(suasana: Array) -> void:
	var cocok: Array = KATA[id].filter(func(k: Array) -> bool: return k[1] in suasana and GS.syarat(k[0]))
	var baru := cocok.filter(func(k: Array) -> bool: return not _sudah.has(k[2]))
	if baru.is_empty():
		for k in cocok: _sudah.erase(k[2])
		baru = cocok
	if baru.is_empty(): return
	ucap = baru.pick_random()[2]
	_sudah[ucap] = true
	_ucap_t = 2.6 + ucap.length() * 0.05

# ---------------------------------------------------------------- gambar
func _draw() -> void:
	if _tex == null: return
	var m := World.layar(facing)
	var now := Time.get_ticks_msec() * 0.001
	var dalam := 0.0 if z > 4.0 else World.depth_at(position)
	var sink := roundf(minf(dalam * 17.0, 14.0)) if dalam > World.SHALLOW else 0.0
	bayang = [_tex, Rect2(0, 0, 24, 32), m.x < 0.0, z] if sink == 0.0 else []
	if sink == 0.0 and not World.miring:
		var w := 22.0 - z * 0.5
		draw_texture_rect(Art.tex("shadow", Vector2i(24, 10)), Rect2(roundf(-w * 0.5), roundf(-w * 0.2), w, roundf(w * 0.4)), false, Color(1, 1, 1, 0.85 - z * 0.025))
	if z > 0.5:
		draw_set_transform(Vector2(0, roundf(1.0 - z + sin(now * 3.0))), World.layar(facing).angle(), Vector2(1.15, -1.0 if World.layar(facing).x < 0.0 else 1.0))
		draw_texture_rect(Art.tex("sword_fly", Vector2i(32, 12)), Rect2(-16, -6, 32, 12), false, Color(1.15, 1.2, 1.3))
	var row := 2 if absf(m.x) >= absf(m.y) * 0.9 else 0 if m.y > 0.0 else 1
	var col := int(_walk) % 4 if vel.length() > 12.0 else 0
	if _duduk: row = 0; col = 6
	elif _atk_t > 0.0: col = 5 if _atk_t < 0.2 else 4
	elif z > 4.0: col = 7
	var flip := m.x < 0.0
	if _tex.get_height() < 96:
		row = 0
		col = 1 if fposmod(now, 1.8) > 0.9 else 0
	elif row != 2: flip = false
	draw_set_transform(Vector2(0, roundf(-z + (sin(now * 3.0) if z > 4.0 else 0.0))), 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
	draw_texture_rect_region(_tex, Rect2(-12, -32 + sink, 24, 32 - sink), Rect2(col * 24, row * 32, 24, 32 - sink), kain)
	draw_set_transform(Vector2.ZERO)
	if sink > 0.0: draw_line(Vector2(-9.0 + sin(now * 4.0), 0), Vector2(9.0 + sin(now * 4.0), 0), Color(0.88, 0.97, 1.0, 0.75), 1.0)
	if _asap < 1.0:
		for k in 3:
			draw_texture_rect_region(Art.tex("smoke", Vector2i(64, 16)), Rect2(Vector2(-16 + k * 8, -14 - k % 2 * 7 - _asap * 6.0).round(), Vector2(16, 16)), Rect2(clampi(int(_asap * 4.0), 0, 3) * 16, 0, 16, 16), Color(0.92, 0.97, 1.0, 0.8))
