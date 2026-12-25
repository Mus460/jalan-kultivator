extends RefCounted
## Ringkasan tiap bab untuk layar "Sejauh ini" dan Jurnal. [misi, syarat, kalimat]: kalimat baru muncul sesudah misinya selesai, jadi tidak pernah mendahului cerita.
## Bab yang tamat harus menyisakan 2 sampai 4 kalimat untuk setiap pilihan pemain; dijaga tests/uji_cerita_ringkas.gd.
const D := preload("res://logic/data.gd")
const AWAL := ["Laut terus naik, dan Morning Dew Sect tinggal berlima.", "Kamu murid barunya, dan bangku di beranda selalu basah."]
# shortcut: bab 6 dan 8 membaca pasangan yang sekarang; kalau pemain bisa berganti pasangan di babak satu, simpan pilihannya sebagai bendera.
const R := [
	[["pagi", "", "Kamu jadi murid kelima Morning Dew Sect dan belajar bernapas dari Elder Ruan."],
		["peti_timur", "", "Laut naik karena naga Ancient Tide. Dari balik Storm Wall, badai yang menutup jalan ke Nine Provinces, terdampar peti bercap gerbang asing."],
		["raja", "", "Di Moon Hill kamu mengalahkan Wolf King, menemukan liontin Master Shen, dan tahu bahwa naga itu dulu ikan mas peliharaannya."],
		["teratai", "", "Void Robes mencuri resep Golden Core Pill dari kaleng teh Madam Su, jadi kamu mengejarnya naik Cloud Boat buatan Boss Qian."]],
	[["penari", "", "Di Thousand Lantern Harbor kamu berkenalan dengan Hong Ling, penari yang jarang menjawab lurus."],
		["juru_hitung", "", "Bao Shan, juru hitung di pasar, mengajarimu berjualan supaya orang dermaga mau bercerita."],
		["festival", "", "Malam festival, dari dalam Dew Mirror ada suara yang memanggilmu \"Dagu\"."],
		["inti", "", "Kamu merebut lagi resepnya dari Drowned Captain, yang dulu tenggelam karena menolong kapal Bao Shan dari Nine Provinces. Golden Core-mu terbentuk, dan buku harian Master Shen menyuruhmu mencari orang bernama Yun."]],
	[["dua_pelamar", "", "Di Misty Valley kamu menang duel dari Lin Feng, murid Moon Sword Sect. Fang Yu dan Qiao Qiao minta jadi muridmu."],
		["wulung", "wulung_mengaku", "Master Yun ternyata memotong jangkar nadi demi anaknya, dan adik Lin Feng tewas karenanya. Kamu menyuruhnya mengaku di depan semua orang."],
		["wulung", "wulung_bayu", "Master Yun ternyata memotong jangkar nadi demi anaknya, dan adik Lin Feng tewas karenanya. Kamu membiarkan Lin Feng yang memutuskan hukumannya."],
		["wulung", "!wulung_mengaku & !wulung_bayu", "Master Yun ternyata memotong jangkar nadi demi anaknya, dan adik Lin Feng tewas karenanya. Kamu kasihan padanya, karena dulu tidak ada yang menemaninya."],
		["ambar", "", "Lady Hu bercerita bahwa Mo Chen merobek langit supaya jiwa Su Moli tidak pergi."],
		["ambar", "", "Jangkar nadinya tersambung lagi, Storm Wall menipis, dan Lin Feng ikut denganmu."]],
	[["liontin", "", "Hong Ling mencuri liontinmu demi adiknya, Ah Deng, dan cuma meninggalkan selendang merah."],
		["obor_di_pantai", "", "Perompak yang membawa sobekan panji matahari menyerbu pantai Morning Dew, dan kalian mengusirnya."],
		["naga", "", "Ancient Tide jadi ikan mas lagi. Jiwa Master Shen, yang selama ini menahannya dari dalam, sempat pamit sebelum Mo Chen mengambil golden core-nya."],
		["surat", "", "Halaman terakhir buku Master Shen menunjuk ke Dragonbone Desert, tempat yang dulunya laut."]],
	[["topeng_pasir", "", "Di Dragonbone Desert kamu menyamar dan menyusup ke perkemahan Void Robes."],
		["terkubur", "maaf_laras", "Di Buried City kamu menemukan Hong Ling terikat. Ah Deng yang dijanjikan Mo Chen ternyata palsu, dan kamu memaafkannya."],
		["terkubur", "!maaf_laras", "Di Buried City kamu menemukan Hong Ling terikat. Ah Deng yang dijanjikan Mo Chen ternyata palsu, dan kamu belum bisa memaafkannya."],
		["cacing", "", "Kamu mengalahkan Primordial Worm, lalu air laut mulai merembes kembali ke pasir."],
		["dewa", "", "Kamu naik ke Spirit Severing dan ingat pesan Elder Ruan: bukakan pintu untuk orang yang berduka."]],
	[["peti", "", "Di Nine Snows Peak, Bai Xue keluar dari es yang mengurungnya tiga ratus tahun."],
		["permaisuri", "", "Frozen Empress akhirnya bisa tidur, tapi Mo Chen mengambil inti nadinya dan umur Bai Xue tinggal beberapa bulan."],
		["janji", "pasangan:laras", "Di bawah aurora, kamu dan Hong Ling akhirnya jujur soal perasaan kalian."],
		["janji", "pasangan:bayu", "Di bawah aurora, kamu dan Lin Feng akhirnya jujur soal perasaan kalian."],
		["janji", "pasangan:kirana", "Di bawah aurora, kamu dan Bai Xue akhirnya jujur soal perasaan kalian."],
		["janji", "!pasangan:laras & !pasangan:bayu & !pasangan:kirana", "Kalian semua makan sup dan duduk bersama di bawah aurora."],
		["janji", "", "Menjelang subuh, pasukan Void Robes terbang ke selatan, ke arah Morning Dew Sect."]],
	[["kapal_dari_timur", "", "Kapal pertama lolos dari Storm Wall. Isinya tiga puluh pengungsi Nine Provinces yang dipimpin Granny Wei, pembuat garam."],
		["serbuan", "", "Kalian bersama-sama mengusir Void Robes dari Morning Dew Sect."],
		["serbuan", "", "Elder Ruan wafat di bangku basahnya, sesudah sempat membukakan gerbang untuk Mo Chen."],
		["ketua", "", "Wen Yu jadi ketua sekte. Madam Su memberimu resep Last Dawn Pill, dan dari langit yang robek terlihat Fallen Sky City."]],
	[["titik_api", "", "Dari tepi Fallen Sky City kamu melihat Nine Provinces: gelap semua, kecuali satu titik api di sebuah puncak."],
		["jembatan", "pasangan:laras", "Hong Ling hampir jadi jangkar Heaven's Scar. Kamu menariknya keluar."],
		["jembatan", "pasangan:bayu", "Lin Feng hampir jadi jangkar Heaven's Scar. Kamu menariknya keluar."],
		["jembatan", "pasangan:kirana", "Bai Xue hampir jadi jangkar Heaven's Scar. Kamu menariknya keluar."],
		["jembatan", "!pasangan:laras & !pasangan:bayu & !pasangan:kirana", "Wen Yu hampir jadi jangkar Heaven's Scar. Kamu menariknya keluar."],
		["arga", "akhir_damai", "Mo Chen kalah, lalu melepas jiwa Su Moli bersamamu. Sekarang dia tinggal di sekte dan belajar menyeduh teh."],
		["arga", "!akhir_damai", "Mo Chen kalah. Kamu yang melepas jiwa Su Moli, dan Mo Chen ikut pergi bersamanya."],
		["pagi_lagi", "", "Langit sudah dijahit dan semua nadi berdenyut lagi. Pintu langit terbuka untukmu, tapi kamu memilih pulang dan mengajar murid baru."]],
	[["papan_nama", "", "Cap gerbang di peti itu ternyata milik Cloudrest, rumah lama leluhur sekte di Nine Provinces."],
		["penyapu", "", "Orang pulau ikut menyeberang bersamamu. Titik api itu lentera Old Gu, yang empat puluh tahun menyapu reruntuhan Cloudrest sendirian. Dia menjadikanmu ketua."],
		["ranjang", "", "Tang Xiaoman, pencuri bakpao, jadi murid pertama yang mendaftar di Cloudrest."],
		["tiga_orang", "", "Lalu datang He Shi dengan ayamnya, dan Ling Yuze yang kabur dari Golden Crow. Malam itu semuanya duduk di bangku besi, kehujanan."]],
	[["dewmarket", "", "Kamu mulai berdagang di Dewmarket City supaya dapur sekte tidak kosong."],
		["lapak", "", "Dari laba pertama lapakmu, Xiaoman membayar semua orang yang pernah dia copet."],
		["lelang", "", "Papan nama lama Cloudrest berhasil kamu beli kembali dari Jin Fugui. Di baliknya ada catatan aneh soal setoran ke atas."],
		["kios_sendiri", "", "Yang dulu menjual papan itu ternyata Xiaoman, demi dua bakpao. Old Gu sudah lama tahu dan memaafkannya."]],
	[["nama_yang_lupa", "ingat_qian", "Qi An, murid ketujuhmu, selalu dilupakan orang. Kamu ingat namanya dan mengukirnya di tiang."],
		["nama_yang_lupa", "!ingat_qian", "Qi An, murid ketujuhmu, selalu dilupakan orang. Kamu sendiri sempat lupa namanya."],
		["hilang_di_kabut", "", "Regunya pernah pulang tanpa dia. Kamu menemukannya di Fogbell Coast, menjaga lentera untuk kapal yang lewat."],
		["bajak_lonceng", "", "Bajak laut di Fogbell Coast sudah kalah dan loncengnya berbunyi lagi."],
		["papan_absen", "", "Sejak itu ada papan absen di sekte, supaya tidak ada yang tertinggal."]],
	[["tagihan", "", "Liu Sanqian dari Willow Bridge datang menagih utang lama, padahal dia sendiri diperas Golden Crow."],
		["malam_obor", "obor_willow", "Suatu malam pasukan Liu Sanqian datang membawa obor, dan kalian menahannya di gerbang."],
		["malam_obor", "!obor_willow", "Suatu malam penagih sewaan Golden Crow datang membawa obor, dan kalian menahannya di gerbang."],
		["tetangga_baru", "", "Dari buku tua ketahuan bahwa leluhur Liu dulu menolong seratus dua belas orang Cloudrest menyeberang. Sekarang kalian bertetangga."]],
	[["babak_awal", "", "Kamu ikut turnamen di Zhaojing dan menolak suap Prince Zhao Kun."],
		["final", "", "Di final kamu mengalahkan Yan Shuo dari Golden Crow."],
		["putri_gandum", "", "Princess Zhao Lian menunjukkan padamu bahwa karung beras istana diisi pasir di bawahnya."],
		["naik_kelas", "", "Sektemu dapat sekutu pertama, dan Yan Shuo mulai sering menumpang masak."]],
	[["bertanya_pada_hati", "niat_nikah", "Old Gu memberimu sepasang cincin giok, dan kamu sudah tahu untuk siapa."],
		["bertanya_pada_hati", "!niat_nikah", "Old Gu memberimu sepasang cincin giok untuk disimpan sampai kamu butuh."],
		["rumah_tangga", "", "Xiao Dou, anak pengungsi, ditemukan sedang bersembunyi di dapurmu."],
		["benih", "angkat_dou", "Dia sekarang anakmu."],
		["malam_demam", "", "Waktu Xiao Dou demam, seutas cahaya naik dari dahinya ke langit. Belum ada yang tahu kenapa."],
		["lebih_kuat", "!angkat_dou", "Harga beras di benua mendadak naik empat kali lipat."]],
	[["rapat_tidur", "", "Emperor Zhao Heng cuma pura-pura tidur, dan Prince Kun diam-diam mengirim beras ke Golden Crow."],
		["perang_harga", "", "Kamu menang perang harga dari Jin Fugui, lalu membuka lumbung untuk siapa saja yang lapar."],
		["wasiat", "takhta_lian", "Kaisar wafat, dan Zhao Lian naik takhta dengan bantuanmu."],
		["wasiat", "takhta_kun", "Kaisar wafat, dan Zhao Kun yang naik takhta."],
		["wasiat", "!takhta_lian & !takhta_kun", "Kaisar wafat, dan takhtanya dibiarkan kosong."],
		["wasiat", "", "Halaman yang dia sobek menjelaskan tagihan dari Heavenly Court."]],
	[["absen_kurang", "", "Qi An hilang bersama tiga calon murid, dan hampir semua orang lupa mereka pernah ada."],
		["pengkhianat", "!qian_khianat", "Kamu menemukannya di Drowned Temple. Dia menyusup ke Nether Moon sebagai mata-mata untukmu."],
		["pengkhianat", "qian_khianat", "Kamu menemukannya di Drowned Temple. Dia sudah memberi Nether Moon denah gerbangmu."],
		["wuming", "bulan_damai", "Ye Wuming kalah, dan pintu Nether Moon sekarang terbuka dua arah."],
		["wuming", "!bulan_damai", "Ye Wuming kalah, lalu semua orang yang dia sembunyikan diantar pulang."],
		["bangku_ketujuh", "", "Bangku ketujuh di sekte sekarang milik Qi An."]],
	[["tiga_panji", "", "Golden Crow, pasukan Zhao Kun, dan bandit gurun menyerang bersamaan. Dewmarket sempat jatuh, dan Paman Geng gugur."],
		["heshi_di_gerbang", "heshi_gugur", "He Shi menahan gerbang selama satu jam, dan gugur di sana."],
		["heshi_di_gerbang", "!heshi_gugur", "He Shi menahan gerbang selama satu jam, dan selamat."],
		["matahari_terbenam", "yanzhuo_turun", "Yan Zhuo kalah dan memilih hidup sebagai orang tua biasa. Yan Shuo sekarang memimpin Golden Crow."],
		["matahari_terbenam", "!yanzhuo_turun", "Yan Zhuo gugur bersama mataharinya. Yan Shuo sekarang memimpin Golden Crow."],
		["sesudah_perang", "", "Bapak Xiao Dou akhirnya pulang, lalu terdengar tiga ketukan dari langit."]],
	[["sidang", "satu_panji", "Delapan sekte sepakat berdiri di bawah satu panji, dan kamu yang menanggungnya."],
		["sidang", "!satu_panji", "Delapan sekte sepakat bersekutu dan saling menolong, dengan nama masing-masing."],
		["kursi_kosong", "", "Ada 209 orang yang pernah naik ke langit, dan tidak satu pun pernah berkabar."],
		["sembilan_nadi", "", "Sembilan nadi menyala semua, tapi Qi-nya terus mengalir ke atas."],
		["satu_atap", "", "Seribu orang makan di bawah satu atap, dan ketukan dari langit terdengar lagi."]],
	[["doa_pertama", "", "Kamu mencapai Demigod dan orang mulai berdoa kepadamu. Doa pertama cuma minta hujan."],
		["utusan_bersih", "", "Ling Xiao turun menagih Qi untuk Heavenly Court, dan kamu menolak membayar."],
		["hujan_hukuman", "", "Hujan petir dari Heavenly Court kalian tahan bersama-sama sampai reda."],
		["mengetuk", "", "Lalu kamu mengetuk pintu langit. Yang menjawab Yun Cang, pendiri Cloudrest."]],
	[["pilar_pilar", "", "Orang-orang yang naik ke langit ternyata jadi pilar yang menahannya, termasuk Elder Ruan dan Master Shen."],
		["lingxiao", "", "Sesudah Ling Xiao kalah, kamu tahu Yun Cang dulu memberi Cloudrest tujuh hari untuk lari."],
		["yuncang", "akhir_takhta", "Yun Cang kalah, dan kamu menggantikannya jadi langit yang adil. Tiap siang kamu tetap pulang."],
		["yuncang", "akhir_pilar", "Yun Cang kalah, dan sekarang semua sekte bergiliran menahan langit."],
		["yuncang", "!akhir_takhta & !akhir_pilar", "Yun Cang kalah, dan pintu langit sekarang terbuka dua arah. Di atas sana sudah ada bangku."],
		["pulang_lagi", "", "Kamu pulang ke Cloudrest, dan selalu ada yang mau bergeser di bangku panjang itu."]],
]

## Bab yang sedang dijalani, 1..20; sesudah tamat tetap bab terakhir.
static func kini() -> int: return D.QUESTS[mini(GS.quest, D.QUESTS.size() - 1)].bab

## Kalimat bab n yang sudah terjadi.
static func bab(n: int) -> Array: return R[n - 1].filter(func(x: Array) -> bool: return GS.syarat("sesudah:" + x[0]) and GS.syarat(x[1])).map(func(x: Array) -> String: return x[2])

## 2 sampai 4 kalimat untuk pemain yang baru kembali. Bab yang baru mulai disambung dari akhir bab sebelumnya.
static func sejauh_ini() -> Array:
	var n := kini()
	var out := bab(n)
	if out.size() < 2: out = (bab(n - 1) if n > 1 else AWAL).slice(-2) + out
	return out

## Siapa yang bersama pemain sekarang; "" bila sendirian.
static func bersama() -> String:
	if GS.teman != "" and GS.teman == GS.pasangan: return "%s, pasanganmu, sedang ikut denganmu." % D.NPCS[GS.teman].name
	var out := []
	if GS.pasangan != "": out.append("Pasanganmu %s." % D.NPCS[GS.pasangan].name)
	if GS.teman != "" and D.NPCS.has(GS.teman): out.append("%s sedang ikut denganmu." % D.NPCS[GS.teman].name)
	return " ".join(out)
