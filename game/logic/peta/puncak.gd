extends RefCounted
## Puncak Sembilan Salju. Format: CERITA.md dan KONTRAK.md bagian "Banyak peta".
const INFO := {
	"nama": "Nine Snows Peak", "judul": "Tiga ratus tahun terlambat bangun", "buka": "misi:puncak", "di_peta": Vector2(226, 40), "gen": "res://world/gen_puncak.gd",
	"lv": [["", 18.0, 3.0], ["misi:naik", 21.0, 3.0]], "musik": "puncak", "bangun": "Lord Snow menyeretmu ke teras istana sambil terus minta maaf. Nanti kamu terbangun di sana",
	"cuaca": {"berawan": "salju", "hujan": "salju", "badai": "salju", "kabut": "cerah", "debu": "salju"},
	"air": [Vector3(0.62, 0.86, 0.92), Vector3(0.38, 0.68, 0.82), Vector3(0.22, 0.48, 0.70), Vector3(0.13, 0.32, 0.55), Vector3(0.09, 0.21, 0.42), Vector3(0.06, 0.13, 0.30)],
	"gambar": {"b_istana": Vector2i(192, 160), "b_pilar_es": Vector2i(28, 64), "b_peti_es": Vector2i(56, 72), "b_takhta": Vector2i(112, 104), "b_tenda_kulit": Vector2i(72, 56), "b_unggun": Vector2i(32, 36), "b_patung_es": Vector2i(32, 48), "b_kapal_beku": Vector2i(144, 104)},
}
const ITEMS := {
	"lembar_tamu": {"name": "Guestbook Page", "kind": "bahan", "buy": 0, "sell": 12, "desc": "Lembar buku tamu istana yang dicuri peri salju. Kertasnya tipis dan beku, tulisannya rapi. Di pojoknya ada cap tanda alas kaki tamu sudah bersih."},
}
const NPCS := {
	"kirana": {"name": "Bai Xue", "title": "Snow Vein Guardian", "art": "npc_kirana", "role": "cerita", "suka": {"flame": 1}, "ada": {"puncak": "kenal_kirana & sebelum:asap", "embun": "sesudah:asap"}, "obrol": [
		["", ["Halo! Sapaanku sudah lebih bagus, kan? Aku latihan terus, lho.", "Kata Lord Snow, nilainya sekarang enam dari sepuluh. Dulu cuma tiga."]],
		["sesudah:prajurit", ["Semalam aku coba tidur biasa, yang cuma satu malam. Ternyata pas bangun perutku lapar. Kenapa tidak ada yang bilang kalau habis tidur bisa lapar?", {"w": "", "t": "Dia menulis sesuatu di telapak tangannya dengan jari. Kelihatannya kata 'lapar'."}]],
		["sesudah:hampa", ["Dulu setiap pagi Bai Shuang mengikatkan pita ini di rambutku. Selalu kekencangan, dan aku selalu mengomel.", "Sekarang aku ikat sendiri, malah kendor terus. Ternyata Kakak mengikatnya kencang supaya pitaku tidak hilang, ya."]],
		["sesudah:permaisuri", ["Kamu dengar suara air itu? Esnya mulai mencair dan airnya mengalir lagi. Sudah tiga ratus tahun gunung ini sepi.", "Sekarang aku menghitung hari yang kupunya. Bukan karena takut, kok. Dulu semua hari sama saja, jadi tidak ada gunanya dihitung."]],
		["sesudah:janji", ["Daftar hal yang kulupakan sudah selesai, semuanya sudah kuingat lagi. Sekarang aku bikin daftar baru, isinya hal yang belum pernah kucoba.", "Nomor satu, kehujanan. Nomor dua, datang terlambat. Nomor tiga masih rahasia."]],
		["peta:embun & sesudah:asap", ["Di pulau ini semuanya hangat, ya. Dapurnya hangat, orangnya hangat, bangku yang baru diduduki orang juga hangat.", "Wen Yu memberiku payung. Kupakai di dalam rumah, dan kata Wen Yu tidak apa-apa."]],
		["peta:embun & tamat", ["Pagi ini hujan. Aku berdiri di luar sampai basah kuyup, terus masuk, terus keluar lagi. Habisnya seru.", {"w": "", "t": "Kancing di bajunya berbeda semua, tidak ada yang sama. Dia memilihnya sendiri satu per satu."}]]],
		"balas_suka": ["Wah, hangat! Bunganya seperti berdenyut! Boleh kusimpan di saku? Di saku yang ada kancingnya, biar tidak jatuh."]},
	"tuan_salju": {"name": "Lord Snow", "title": "Palace Head Steward", "art": "npc_tuan_salju", "role": "toko", "obrol": [
		["", ["Mohon bersihkan alas kaki Anda sebelum masuk.", "Terima kasih. Anda tamu pertama yang saya ingatkan soal alas kaki dalam tiga ratus tahun. Saya sempat khawatir sudah lupa caranya."]],
		["sesudah:peti", ["Tuan Putri Bai Xue tadi berjalan sendiri sampai pintu. Beliau jatuh tiga kali, dan tiga-tiganya beliau malah tertawa. Saya catat semuanya.", "Saya ini buatan Tuan Putri waktu beliau berumur enam tahun, makanya lengan saya panjang sebelah. Saya tidak pernah minta dibetulkan. Saya suka begini."]],
		["sesudah:prajurit", ["Halaman jadi sepi. Biasanya jam segini para prajurit berbaris masuk. Saya masih membukakan pintu untuk mereka, soalnya sudah kebiasaan.", {"w": "", "t": "Dia menutup pintu pelan-pelan, seolah-olah para prajurit itu baru saja lewat."}]],
		["beruang_tinggal", ["Anak beruang yang jadi asisten saya sudah bisa membuka pintu. Hanya saja, pintunya sekalian beliau copot dari engselnya. Kami masih latihan.", {"w": "", "t": "Terdengar suara piring pecah dari sayap barat. Lord Snow memejamkan mata, menghitung sampai tiga, lalu tersenyum."}]],
		["beruang_pulang", ["Tadi pagi ada jejak anak beruang sampai di depan pintu, lalu berbalik ke hutan. Sepertinya beliau mampir. Kakinya bersih, lho.", "Jejaknya saya biarkan saja. Khusus hari ini, lantai depan tidak saya sapu."]],
		["sesudah:permaisuri", ["Dulu Yang Mulia selalu memarahi saya kalau saya menetes di karpet. Hari ini karpetnya basah semua, tapi sudah tidak ada yang memarahi saya.", "Karpetnya saya pel dua kali. Sebenarnya sekali juga sudah cukup. Saya hanya butuh kesibukan."]],
		["sesudah:janji", ["Setiap pagi udaranya makin hangat, dan hidung saya mulai melorot. Tolong jangan bilang ke Tuan Putri, nanti beliau khawatir.", "Kepala pelayan boleh saja mencair, asalkan jangan di jam kerja."]],
		["tamat", ["Tuan Putri mengirimi saya surat. Isinya gambar kancing, satu halaman penuh. Sudah saya bingkai.", "Beliau juga mengirim es serut. Saya bingung, ini untuk dimakan atau diajak kenalan? Kami kan sama-sama dari es."]]]},
}
const ENEMIES := {
	"prajurit_es": {"name": "Ice Soldier", "xp": 2.1}, "beruang": {"name": "Glacier Bear", "xp": 2.2}, "peri_salju": {"name": "Snow Fairy", "xp": 1.8},
	"permaisuri": {"name": "Frozen Empress", "xp": 24.0, "boss": true, "syarat": "misi:permaisuri", "sekali": true, "lv": 21},
	"tiruan_es": {"name": "Ice Clone", "xp": 0.2},
}
const K := {
	"prajurit_es": {"laku": "rogue", "skrip": "res://actors/musuh/prajurit_es.gd", "tex": Vector2i(24, 32), "hp": 2.5, "dmg": 1.15, "spd": 74.0, "elemen": "es", "res": {"es": 0.2, "api": 1.5, "tanah": 1.15}, "stones": 13, "core": 0.3},
	"beruang": {"laku": "boar", "tex": Vector2i(48, 36), "hp": 3.6, "dmg": 1.6, "spd": 62.0, "sight": 145.0, "r": 13.0, "mass": 3.2, "poise": 0.5, "res": {"es": 0.4, "api": 1.3, "angin": 0.8}, "stones": 10, "core": 0.3},
	"peri_salju": {"laku": "firespirit", "skrip": "res://actors/musuh/peri_salju.gd", "tex": Vector2i(24, 32), "hp": 1.4, "dmg": 1.05, "spd": 70.0, "elemen": "es", "res": {"es": 0.0, "api": 2.0, "phys": 0.8, "tanah": 1.1}, "stones": 8, "core": 0.25, "jatuh": {"lembar_tamu": 0.45}},
	"permaisuri": {"laku": "rogue", "skrip": "res://actors/musuh/permaisuri.gd", "tex": Vector2i(56, 64), "hp": 115.0, "dmg": 2.2, "spd": 72.0, "sight": 200.0, "r": 13.0, "mass": 12.0, "poise": 9.0, "elemen": "es", "res": {"es": 0.15, "api": 1.3, "petir": 0.9, "angin": 0.8}, "stones": 260, "core": 7.0},
	"tiruan_es": {"laku": "rogue", "skrip": "res://actors/musuh/permaisuri.gd", "gambar": "permaisuri", "tex": Vector2i(56, 64), "hp": 2.6, "dmg": 1.5, "spd": 66.0, "sight": 300.0, "r": 11.0, "mass": 2.0, "poise": 0.3, "elemen": "es", "res": {"es": 0.15, "api": 1.6}, "stones": 0, "core": 0.0},
}
const SPAWN := {
	World.G.SNOW: {"beruang": 3, "icewolf": 4, "peri_salju": 2}, World.G.FOREST: {"beruang": 5, "icewolf": 4}, World.G.SAND: {"peri_salju": 5, "golem": 1, "beruang": 1},
	World.G.SEABED: {"peri_salju": 4}, World.G.BAMBOO: {"prajurit_es": 6, "peri_salju": 1}, World.G.STONE: {"golem": 3, "icewolf": 1}, World.G.GRASS: {"icewolf": 2, "beruang": 2},
}
const SIDE := {
	"sup_pertama": {"title": "Sup Pertama", "desc": "Petik 5 Ember Flower untuk menyalakan tungku istana, lalu bawa ke Bai Xue. Bunganya tumbuh di sekitar mata air panas di sebelah tenggara.", "type": "collect", "what": "flame", "goal": 5, "dari": "kirana", "peta": "puncak", "buka": "sesudah:prajurit",
		"reward": {"stone": 1500, "p_heal": 3, "xp": 9000}, "hati": {"kirana": 1},
		"tawar": ["Aku mau belajar masak. Bukunya sudah kubaca, katanya 'didihkan air'. Aku tunggu dua jam tapi airnya diam saja. Ternyata tungkunya harus dinyalakan dulu.",
			"Masalahnya, di istana ini tidak pernah ada api. Kakak melarangnya. Kata 'hangat' di kamus saja ditempeli kertas supaya tidak terbaca.",
			{"w": "kau", "t": "Memangnya kamu mau masak apa?"},
			"Sup! Waktu kita mengobrol lewat cermin, kamu pernah bilang kalau habis makan sup, masalah apa pun jadi terasa ringan. Aku mau coba. Tolong carikan lima Ember Flower, ya. Tumbuhnya di dekat kolam air panas, di tenggara."],
		"say": ["Ember Flower-nya lima, ya, di dekat kolam air panas di tenggara. Sayurnya sudah kupotong, tapi sepertinya kekecilan. Sekarang aku tidak tahu lagi mana yang wortel."],
		"done": [{"w": "", "t": "Kamu memasukkan bunga kelima ke tungku, dan api kecil langsung menyala. Bai Xue kaget dan mundur tiga langkah, lalu maju empat langkah karena penasaran."},
			"Apinya kok bergerak terus? Dia gugup, ya?",
			{"w": "", "t": "Lama sekali baru supnya matang, dan warnanya agak keruh. Bai Xue menyodorkan mangkuknya dengan dua tangan, lalu menatapmu tanpa berkedip."},
			"Jawab yang jujur, ya, enak atau tidak? Tapi bilangnya pelan-pelan.",
			{"pilih": [
				{"t": "Kayaknya belum dikasih garam, deh.", "set": "sup_jujur", "hati": {"kirana": 2}, "isi": ["Garam! Pasti ada di halaman dua belas! Halamannya lengket, jadi kulewati.", {"w": "", "t": "Dia menambahkan sejumput garam, mencicipi supnya, lalu berdiri diam sambil memegang sendok."}, {"w": "kirana", "t": "Oh. Ditambah garam sedikit saja, rasanya langsung enak begini. Kok aku malah jadi ingin menangis, ya?", "r": "kaget"}]},
				{"t": "Habiskan supnya tanpa komentar.", "set": "sup_habis", "hati": {"kirana": 1}, "isi": [{"w": "", "t": "Kamu minum supnya sampai habis. Di dasar mangkuk ada kancing. Itu kancing bajumu yang copot."}, {"w": "kirana", "t": "Kata bukunya, beri kejutan di akhir hidangan. Tapi sepertinya maksudnya bukan kancing, ya? Sini, kusimpan lagi. Nanti kujahitkan ke bajumu.", "r": "senyum"}]}]},
			"Waktu kecil aku pernah demam tinggi dan minta sup. Kakak bilang dapurnya sedang diperbaiki, terus dia menemaniku semalaman. Padahal dapurnya tidak rusak. Dia cuma malu mengaku tidak bisa masak sup.",
			{"w": "kirana", "t": "Sisa supnya kusimpan untuk Kakak. Dia pasti lupa makan.", "r": "sedih"}]},
	"buku_tamu": {"title": "Buku Tamu", "desc": "Kalahkan Snow Fairy untuk merebut kembali 6 Guestbook Page yang mereka curi, lalu serahkan ke Lord Snow.", "type": "collect", "what": "lembar_tamu", "goal": 6, "dari": "tuan_salju", "peta": "puncak", "buka": "sesudah:peti",
		"reward": {"stone": 1800, "p_qi": 4, "xp": 8500},
		"tawar": ["Anda belum mengisi buku tamu. Maaf, itu salah saya. Bukunya tinggal sampul.",
			"Halamannya dicabuti peri salju untuk dijadikan sayap. Saya sudah mengirim surat keberatan, tapi suratnya ikut dijadikan sayap.",
			{"w": "kau", "t": "Memangnya buku tamu itu penting banget?"},
			"Bagi saya penting. Di situ tertulis nama semua orang yang pernah datang ke istana ini. Kalau halamannya hilang, tidak ada lagi bukti bahwa tempat ini pernah ramai. Kalau Anda berkenan, tolong carikan enam lembar."],
		"say": ["Peri salju sering berputar-putar di gletser barat dan danau timur. Tolong ambilkan enam lembar, ya, dan mohon halamannya jangan sampai terlipat."],
		"done": [{"w": "", "t": "Lord Snow menyusun enam lembar itu di meja dan merapikan ujungnya. Lalu dia mengelap matanya yang basah. Matanya dari arang, jadi lapnya langsung hitam."},
			"Lihat, ini penyanyi keliling dari selatan. Yang ini pedagang garam. Ini Nyonya Yu, beliau datang dua kali karena payungnya ketinggalan.",
			{"w": "", "t": "Lembar terakhir hampir kosong. Cuma ada satu baris tulisan anak kecil: 'Bai Xue. Datang dari kamar sebelah. Keperluan: main.'"},
			"Waktu itu Tuan Putri berumur tujuh tahun dan ngotot bahwa beliau juga tamu. Yang Mulia menurutinya. Tuan Putri disuguhi teh dan diperlakukan seperti tamu resmi sepanjang sore.",
			"Di lembar ini masih ada satu baris kosong. Anda mau mengisinya?",
			{"pilih": [
				{"t": "Tulis: 'Murid Morning Dew Isle. Keperluan: pulang bersama teman.'", "set": "tamu_teman", "hati": {"kirana": 1}, "isi": ["Keperluannya 'pulang'? Selama ini belum pernah ada tamu yang menulis begitu. Tuan Putri pasti senang membacanya."]},
				{"t": "Tulis nama para prajurit yang mencair di halaman.", "set": "tamu_prajurit", "isi": [{"w": "", "t": "Kamu tidak tahu nama mereka, jadi Lord Snow menyebutkannya satu per satu. Dia hafal semuanya. Barisnya tidak cukup, akhirnya kalian menulis sampai ke pinggir halaman."}, "Sebenarnya mereka penghuni istana, bukan tamu. Tapi sekarang mereka sudah pergi, jadi saya rasa boleh ditulis di sini. Terima kasih sudah pernah tinggal bersama kami."]}]},
			"Bukunya saya taruh di dekat pintu dan tidak saya kunci. Siapa tahu nanti banyak tamu lagi."]},
	"kapal_terlambat": {"title": "Kapal yang Datang Terlambat", "desc": "Periksa kapal berlayar merah yang membeku di gletser barat, lalu ceritakan isinya ke Bai Xue di perkemahan.", "type": "tempat", "what": "kapal_beku", "dari": "tuan_salju", "npc": "kirana", "peta": "puncak", "buka": "sesudah:hampa",
		"reward": {"stone": 2200, "ore": 6, "xp": 12000},
		"tawar": ["Ada satu hal yang belum saya ceritakan ke Tuan Putri. Sudah tiga ratus tahun saya menunggu waktu yang pas, tapi rasanya tidak pernah pas.",
			"Di gletser barat ada kapal berlayar merah. Kapal itu tiba dua hari setelah istana dibekukan. Penumpangnya mengetuk pintu istana selama seminggu, lalu menyerah dan pulang berjalan kaki lewat laut es.",
			{"w": "kau", "t": "Mereka itu siapa?"},
			"Saya tidak tahu, karena pintunya tidak saya buka. Yang Mulia memerintahkan tidak boleh ada yang masuk. Jadi saya hanya berdiri di balik pintu, mendengarkan mereka mengetuk. Sampai sekarang saya menyesal.",
			"Tolong periksa apa yang mereka tinggalkan di kapal itu, lalu ceritakan ke Tuan Putri. Saya sendiri tidak berani. Kalau Anda yang bicara, mungkin beliau tidak akan marah."],
		"say": ["Kapalnya berlayar merah, di gletser barat setelah jembatan. Kalau sudah diperiksa, tolong temui Tuan Putri di perkemahan."],
		"done": [{"w": "", "t": "Kamu menaruh kotak kayu dari kapal itu di pangkuan Bai Xue. Isinya sepasang sepatu tari kecil dan selembar surat. Tulisannya masih jelas terbaca."},
			{"w": "", "t": "'Untuk Bai Xue, dari rombongan tari Lantern Harbor. Kakakmu menulis surat kepada kami. Katanya adiknya kesepian dan suka menari, jadi kami datang untuk menemanimu selama musim dingin. Maaf terlambat, anginnya sedang jelek.'"},
			{"w": "kirana", "t": "Kakak menulis surat ke mereka? Dia... mengundang mereka ke sini? Buat aku?", "r": "kaget"},
			{"w": "kirana", "t": "Berarti Kakak tahu aku kesepian, dan dia sudah berusaha mencarikan teman. Tapi mereka terlambat dua hari. Cuma dua hari...", "r": "sedih"},
			{"pilih": [
				{"t": "Ceritakan bahwa Lord Snow dulu mendengar mereka mengetuk.", "set": "pintu_jujur", "hati": {"kirana": 1}, "isi": [{"w": "", "t": "Bai Xue diam lama. Lalu dia berdiri, menghampiri Lord Snow, dan memeluknya erat-erat sampai topi pelayannya miring."}, {"w": "tuan_salju", "t": "Tuan Putri, nanti saya meleleh. ...Tidak apa-apa. Sebentar lagi saja, ya."}]},
				{"t": "Bilang mereka pulang dengan selamat. Soal Lord Snow dan pintu itu, jangan diceritakan.", "set": "pintu_rahasia", "isi": [{"w": "kirana", "t": "Syukurlah. Aku senang mereka bisa pulang."}, {"w": "", "t": "Di belakang Bai Xue, Lord Snow membungkuk dalam-dalam kepadamu. Tapi wajahnya tidak lega. Sepertinya suatu hari nanti dia akan mengaku sendiri."}]},
				{"t": "Ajak dia menari, walaupun sepatunya sudah kekecilan.", "jika": "hati:kirana:4", "set": "tari_kirana", "hati": {"kirana": 2}, "isi": [{"w": "", "t": "Kalian menari tanpa musik di atas batu yang sudah disapu. Kamu menginjak kakinya dua kali. Dia menginjak kakimu enam kali, dan menghitungnya keras-keras."}, {"w": "kirana", "t": "Langkah ini dulu diajarkan seorang prajurit istana. Ternyata harusnya ditarikan berdua, ya. Dia tidak pernah bilang.", "r": "senyum"}]}]},
			{"w": "kirana", "t": "Sepatunya mau kutaruh di jendela. Jadi kalau rombongan itu lewat sini lagi, mereka tahu hadiahnya sudah kuterima."}]},
	"tamu_beruang": {"title": "Tamu yang Tidak Diundang", "desc": "Kalahkan 8 Glacier Bear yang masuk ke wilayah istana, lalu lapor ke Lord Snow.", "type": "kill", "what": "beruang", "goal": 8, "dari": "tuan_salju", "peta": "puncak", "buka": "sesudah:prajurit",
		"reward": {"stone": 2400, "p_heal": 3, "xp": 11000},
		"tawar": ["Sejak para prajurit tidak ada, istana jadi tidak terjaga. Tadi pagi ada beruang masuk dapur. Saya sapa baik-baik, eh, sapu saya malah dimakan.",
			"Itu beruang gletser dari hutan, jumlahnya delapan ekor. Mereka masuk tanpa membersihkan alas kaki. Memang mereka tidak punya alas kaki, tapi tetap saja lantainya kotor.",
			{"w": "kau", "t": "Kamu takut sama beruang?"},
			"Terus terang, iya. Badan saya dari salju dan ranting, sedangkan beruang suka menggaruk punggung di ranting. Mohon dimaklumi."],
		"say": ["Beruangnya ada di hutan cemara di sekitar lereng, delapan ekor. Kalau ada yang membawa sapu, tolong diambil, ya. Itu sapu istana."],
		"done": ["Terima kasih, sekarang hutannya sudah aman. Tapi ada satu masalah lagi. Mari ikut saya, dan mohon jangan berisik.",
			{"w": "", "t": "Di belakang tendanya, seekor anak beruang tidur di atas tumpukan taplak meja sambil memeluk gagang sapu."},
			"Semalam beliau datang sendiri. Sepertinya beliau mencari induknya. Saya tidak tahu bagaimana cara memberi tahu bahwa induknya sudah tidak ada.",
			{"w": "", "t": "Kamu teringat delapan beruang tadi. Ada satu yang tidak menyerang duluan dan cuma berdiri menghalangi jalan. Ternyata dia sedang melindungi anaknya."},
			{"pilih": [
				{"t": "Biarkan anak beruang itu tinggal di sayap barat istana.", "set": "beruang_tinggal", "isi": ["Kalau begitu, beliau harus punya jabatan. Mulai hari ini beliau asisten kepala pelayan, bagian karpet.", {"w": "", "t": "Anak beruang itu bersin sampai topi Lord Snow terbang. Lord Snow memungut topinya, berpikir sebentar, lalu memasangkannya di kepala si anak beruang."}]},
				{"t": "Antar dia ke hutan, mumpung masih ingat jalan pulang.", "set": "beruang_pulang", "isi": [{"w": "", "t": "Kalian mengantarnya sampai pinggir hutan cemara. Dia menoleh tiga kali, lalu menghilang di balik pohon. Sapu Lord Snow ikut dibawanya."}, "Tidak apa-apa, saya masih punya sapu lain. ...Sebenarnya tidak punya. Saya hanya tidak tega memintanya kembali."]}]},
			"Dulu Yang Mulia melarang semua yang hangat ada di istana ini, dan saya menurut saja. Baru sekarang saya sadar, sebenarnya saya suka kalau ada yang hangat di sini."]},
}
