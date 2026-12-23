extends RefCounted
## Puncak Sembilan Salju. Format: CERITA.md dan KONTRAK.md bagian "Banyak peta".
const INFO := {
	"nama": "Nine Snows Peak", "judul": "Tiga ratus tahun terlambat bangun", "buka": "misi:puncak", "di_peta": Vector2(226, 40), "gen": "res://world/gen_puncak.gd",
	"lv": [["", 18.0, 3.0], ["misi:naik", 21.0, 3.0]], "musik": "puncak", "bangun": "Lord Snow menyeretmu ke teras istana, sambil minta maaf. Kau akan terbangun di sana",
	"cuaca": {"berawan": "salju", "hujan": "salju", "badai": "salju", "kabut": "cerah", "debu": "salju"},
	"air": [Vector3(0.62, 0.86, 0.92), Vector3(0.38, 0.68, 0.82), Vector3(0.22, 0.48, 0.70), Vector3(0.13, 0.32, 0.55), Vector3(0.09, 0.21, 0.42), Vector3(0.06, 0.13, 0.30)],
	"gambar": {"b_istana": Vector2i(192, 160), "b_pilar_es": Vector2i(28, 64), "b_peti_es": Vector2i(56, 72), "b_takhta": Vector2i(112, 104), "b_tenda_kulit": Vector2i(72, 56), "b_unggun": Vector2i(32, 36), "b_patung_es": Vector2i(32, 48), "b_kapal_beku": Vector2i(144, 104)},
}
const ITEMS := {
	"lembar_tamu": {"name": "Guestbook Page", "kind": "bahan", "buy": 0, "sell": 12, "desc": "Beku, tipis, bertulisan rapi. Di pojoknya ada cap alas kaki yang sudah dibersihkan."},
}
const NPCS := {
	"kirana": {"name": "Bai Xue", "title": "Snow Vein Guardian", "art": "npc_kirana", "role": "cerita", "suka": {"flame": 1}, "ada": {"puncak": "kenal_kirana & sebelum:asap", "embun": "sesudah:asap"}, "obrol": [
		["", ["Halo. Aku sudah lebih baik dalam menyapa. Kau perhatikan?", "Lord Snow menilai sapaanku enam dari sepuluh. Dulu tiga."]],
		["sesudah:prajurit", ["Aku mencoba tidur biasa. Yang satu malam. Ternyata orang bangun dalam keadaan lapar. Tidak ada yang memberitahuku.", {"w": "", "t": "Ia menulis sesuatu di telapak tangannya dengan jari. 'Lapar', barangkali."}]],
		["sesudah:hampa", ["Bai Shuang dulu mengikat pita ini setiap pagi. Terlalu kencang. Aku mengeluh setiap pagi juga.", "Sekarang aku mengikatnya sendiri dan selalu longgar. Aku baru sadar kencang itu maksudnya apa."]],
		["sesudah:permaisuri", ["Kau dengar? Air. Gunung ini punya suara lagi.", "Aku menghitung hari. Bukan karena takut. Aku cuma belum pernah punya sesuatu yang bisa dihitung."]],
		["sesudah:janji", ["Daftarku penuh. Hal yang kulupakan sudah habis. Sekarang kutulis hal yang belum pernah kucoba.", "Nomor satu, kehujanan. Nomor dua, terlambat. Nomor tiga masih kurahasiakan."]],
		["peta:embun & sesudah:asap", ["Di sini hangatnya datang dari mana-mana. Dari dapur, dari orang, dari bangku yang baru diduduki.", "Wen Yu memberiku payung. Kupakai di dalam rumah. Kata Wen Yu tidak apa-apa."]],
		["peta:embun & tamat", ["Pagi ini hujan. Aku berdiri di luar sampai basah semua, lalu masuk, lalu keluar lagi.", {"w": "", "t": "Kancing bajunya berbeda-beda. Tidak ada yang sama. Ia memilihnya satu demi satu."}]]],
		"balas_suka": ["Hangat! Ini berdenyut! Boleh kusimpan di saku? Yang ada kancingnya."]},
	"tuan_salju": {"name": "Lord Snow", "title": "Palace Head Steward", "art": "npc_tuan_salju", "role": "toko", "obrol": [
		["", ["Mohon bersihkan alas kaki.", "Terima kasih. Alas kaki Tamu yang pertama dalam tiga ratus tahun. Saya sempat khawatir lupa caranya."]],
		["sesudah:peti", ["Young Miss Bai Xue sudah berjalan sendiri sampai pintu. Tiga kali jatuh, tiga kali tertawa. Saya mencatat keduanya.", "Saya dibuat Young Miss waktu beliau berumur enam tahun. Karena itu lengan saya tidak sama panjang. Saya tidak pernah meminta dibetulkan."]],
		["sesudah:prajurit", ["Halaman sepi. Biasanya jam segini mereka berbaris. Saya tetap membuka pintu untuk mereka, kebiasaan.", {"w": "", "t": "Ia menutup pintu pelan-pelan, seolah ada yang baru saja lewat."}]],
		["beruang_tinggal", ["Asisten saya sudah bisa membuka pintu. Beliau membukanya dengan cara melepasnya dari engsel. Kami sedang berlatih.", {"w": "", "t": "Dari sayap barat terdengar bunyi piring. Lord Snow memejamkan mata, menghitung sampai tiga, lalu tersenyum."}]],
		["beruang_pulang", ["Tadi pagi ada jejak kecil sampai ke ambang pintu, lalu berbalik. Alas kakinya bersih.", "Saya biarkan jejaknya. Untuk hari ini lantainya tidak saya sapu."]],
		["sesudah:permaisuri", ["Yang Mulia dulu memarahi saya karena menetes di karpet. Hari ini karpetnya basah semua, dan tidak ada yang marah.", "Saya mengepelnya dua kali. Yang kedua tidak perlu."]],
		["sesudah:janji", ["Udara sedikit lebih hangat setiap pagi. Hidung saya mulai turun. Mohon jangan beri tahu Young Miss.", "Seorang kepala pelayan boleh mencair. Yang tidak boleh adalah mencair di jam kerja."]],
		["tamat", ["Young Miss mengirimi saya surat. Isinya gambar kancing. Saya membingkainya.", "Beliau juga mengirim es serut. Saya tidak tahu harus memakannya atau memperkenalkan diri."]]]},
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
	"sup_pertama": {"title": "Sup Pertama", "desc": "Bawakan 5 Ember Flower pada Bai Xue untuk menyalakan tungku istana. Bunganya tumbuh di sekitar mata air panas, di tenggara.", "type": "collect", "what": "flame", "goal": 5, "dari": "kirana", "peta": "puncak", "buka": "sesudah:prajurit",
		"reward": {"stone": 1500, "p_heal": 3, "xp": 9000}, "hati": {"kirana": 1},
		"tawar": ["Aku mau memasak. Aku sudah membaca caranya. Bukunya bilang 'didihkan air', dan aku menunggu dua jam sebelum sadar tungkunya harus menyala.",
			"Di istana ini tidak pernah ada api. Kakakku melarangnya. Bahkan kata 'hangat' dihapus dari kamus. Aku menemukannya di bawah tempelan kertas.",
			{"w": "kau", "t": "Kau mau memasak apa?"},
			"Sup. Kau pernah menyebutnya lewat cermin. Kau bilang 'habis sup, semuanya tidak seberapa'. Aku menulisnya. Lima Ember Flower, tolong. Di tenggara ada kolam yang tidak pernah beku."],
		"say": ["Lima Ember Flower. Aku sudah memotong sayurnya. Mungkin terlalu kecil. Sekarang bentuknya seperti pendapat."],
		"done": [{"w": "", "t": "Bunga kelima masuk ke tungku. Apinya kecil, jingga, dan sangat tidak sopan. Bai Xue mundur tiga langkah, lalu maju empat."},
			"Dia bergerak terus. Apa dia gugup?",
			{"w": "", "t": "Sup itu matang sesudah lama sekali. Warnanya seperti jendela di musim hujan. Ia menyodorkannya dengan dua tangan dan tidak berkedip."},
			"Jujur, tolong. Tapi pelan-pelan.",
			{"pilih": [
				{"t": "Tidak ada garamnya.", "set": "sup_jujur", "hati": {"kirana": 2}, "isi": ["Garam! Halaman dua belas! Halamannya lengket jadi kulewati.", {"w": "", "t": "Ia menambahkan sejumput, mencicipi, lalu berdiri diam memegang sendok."}, {"w": "kirana", "t": "Oh. Jadi satu jumput bisa mengubah semuanya. Kenapa itu membuatku ingin menangis?", "r": "kaget"}]},
				{"t": "Habiskan tanpa bicara.", "set": "sup_habis", "hati": {"kirana": 1}, "isi": [{"w": "", "t": "Kau minum sampai dasar mangkuk. Di dasarnya ada kancing. Punyamu."}, {"w": "kirana", "t": "Buku bilang beri kejutan di akhir hidangan. Kurasa maksudnya bukan itu.", "r": "senyum"}]}]},
			"Waktu kecil aku demam sekali. Bai Shuang duduk di sampingku semalaman sambil bilang dapur sedang diperbaiki. Dapurnya tidak pernah ada. Dia cuma tidak tahu cara membuat sup.",
			{"w": "kirana", "t": "Sisanya kusimpan untuk Kakak. Dia pasti lupa makan.", "r": "sedih"}]},
	"buku_tamu": {"title": "Buku Tamu", "desc": "Kumpulkan 6 Guestbook Page yang dicuri peri salju.", "type": "collect", "what": "lembar_tamu", "goal": 6, "dari": "tuan_salju", "peta": "puncak", "buka": "sesudah:peti",
		"reward": {"stone": 1800, "p_qi": 4, "xp": 8500},
		"tawar": ["Tamu belum mengisi buku tamu. Ini murni kelalaian saya. Bukunya tidak ada.",
			"Peri salju mencabuti halamannya untuk dijadikan sayap. Saya sudah menulis surat keberatan. Suratnya juga dijadikan sayap.",
			{"w": "kau", "t": "Sepenting itukah?"},
			"Semua orang yang pernah membersihkan alas kaki di istana ini ada di sana. Kalau halamannya hilang, tidak ada bukti bahwa kami pernah menerima siapa pun. Enam lembar, bila berkenan."],
		"say": ["Peri salju gemar berputar di gletser barat dan danau timur. Mohon ambil halamannya tanpa melipat."],
		"done": [{"w": "", "t": "Lord Snow menyusun enam lembar itu di meja, meluruskan sudutnya, lalu mengeringkan matanya dengan lap. Matanya dari arang. Lapnya jadi hitam."},
			"Penyanyi keliling dari selatan. Pedagang garam. Nyonya Yu, datang dua kali karena payungnya tertinggal.",
			{"w": "", "t": "Lembar terakhir hampir kosong. Hanya satu baris dengan huruf anak-anak: 'Bai Xue. Datang dari kamar sebelah. Keperluan: main.'"},
			"Beliau berumur tujuh. Beliau berkeras bahwa beliau tamu. Yang Mulia menyuguhkan teh kepadanya dengan sikap resmi selama satu sore penuh.",
			"Masih ada satu baris. Tamu berkenan mengisinya?",
			{"pilih": [
				{"t": "Tulis: 'Murid Morning Dew Isle. Keperluan: pulang bersama teman.'", "set": "tamu_teman", "hati": {"kirana": 1}, "isi": ["'Pulang.' Kata itu belum pernah ada di kolom keperluan. Akan saya buatkan kolomnya."]},
				{"t": "Tulis nama prajurit yang mencair di halaman.", "set": "tamu_prajurit", "isi": [{"w": "", "t": "Kau tidak tahu nama mereka. Lord Snow menyebutkannya satu demi satu, pelan, tanpa melihat catatan. Barisnya tidak cukup. Kalian memakai pinggir halaman."}, "Mereka penghuni, bukan tamu. Tetapi mereka memang sudah pergi. Jadi saya kira... ya. Terima kasih sudah berkunjung."]}]},
			"Bukunya saya taruh di dekat pintu. Tidak dikunci. Siapa tahu ramai."]},
	"kapal_terlambat": {"title": "Kapal yang Datang Terlambat", "desc": "Periksa kapal merah yang membeku di gletser barat, lalu ceritakan pada Bai Xue.", "type": "tempat", "what": "kapal_beku", "dari": "tuan_salju", "npc": "kirana", "peta": "puncak", "buka": "sesudah:hampa",
		"reward": {"stone": 2200, "ore": 6, "xp": 12000},
		"tawar": ["Ada hal yang belum saya laporkan pada Young Miss. Tiga ratus tahun saya menunggu waktu yang tepat. Rupanya waktu yang tepat tidak punya jadwal.",
			"Di gletser barat ada kapal berlayar merah. Ia tiba dua hari sesudah istana dibekukan. Orang-orangnya mengetuk selama seminggu, lalu berjalan pulang lewat laut es.",
			{"w": "kau", "t": "Siapa mereka?"},
			"Saya tidak membukakan pintu. Perintah Yang Mulia: tidak ada yang masuk. Saya kepala pelayan. Saya berdiri di balik pintu itu dan mendengar mereka mengetuk.",
			"Tolong lihat apa yang mereka tinggalkan. Lalu bicaralah pada Young Miss. Beliau tidak akan marah kalau Tamu yang bilang."],
		"say": ["Layarnya merah. Letaknya di barat, melewati jembatan. Young Miss ada di perkemahan."],
		"done": [{"w": "", "t": "Kau menaruhnya di pangkuan Bai Xue: kotak kayu dari palka kapal. Di dalamnya sepasang sepatu tari kecil, dan surat yang tintanya masih hitam."},
			{"w": "", "t": "'Untuk Bai Xue, dari rombongan tari Lantern Harbor. Kakakmu menulis bahwa adiknya kesepian dan suka menari. Kami datang untuk musim dingin ini. Maaf terlambat, anginnya jelek.'"},
			{"w": "kirana", "t": "Kakak menulis surat? Dia... mengundang mereka? Untukku?", "r": "kaget"},
			{"w": "kirana", "t": "Berarti dia tahu aku kesepian. Berarti dia sudah berusaha. Dua hari. Cuma selisih dua hari.", "r": "sedih"},
			{"pilih": [
				{"t": "Ceritakan bahwa Lord Snow mendengar mereka mengetuk.", "set": "pintu_jujur", "hati": {"kirana": 1}, "isi": [{"w": "", "t": "Bai Xue diam lama. Lalu ia berdiri, berjalan ke arah Lord Snow, dan memeluknya sampai topinya miring."}, {"w": "tuan_salju", "t": "Young Miss, saya akan meleleh. ...Tidak apa-apa. Sebentar lagi saja."}]},
				{"t": "Katakan mereka pulang dengan selamat, dan simpan soal pintu itu.", "set": "pintu_rahasia", "isi": [{"w": "kirana", "t": "Bagus. Aku senang mereka pulang."}, {"w": "", "t": "Di belakangnya, Lord Snow membungkuk padamu dalam-dalam. Ia tidak tampak lega. Ia tampak seperti orang yang akan mengatakannya sendiri, suatu hari."}]},
				{"t": "Ajak ia menari. Sepatunya kekecilan, tidak apa-apa.", "jika": "hati:kirana:4", "set": "tari_kirana", "hati": {"kirana": 2}, "isi": [{"w": "", "t": "Kalian menari di atas batu yang disapu bersih, tanpa musik. Kau menginjak kakinya dua kali. Ia menginjak kakimu enam kali, dan menghitungnya keras-keras."}, {"w": "kirana", "t": "Prajurit itu mengajariku langkah ini. Ternyata untuk dua orang. Dia tidak pernah bilang.", "r": "senyum"}]}]},
			{"w": "kirana", "t": "Sepatunya akan kutaruh di jendela. Supaya kalau mereka lewat, mereka tahu kirimannya sampai."}]},
	"tamu_beruang": {"title": "Tamu yang Tidak Diundang", "desc": "Halau 8 Glacier Bear yang masuk ke wilayah istana.", "type": "kill", "what": "beruang", "goal": 8, "dari": "tuan_salju", "peta": "puncak", "buka": "sesudah:prajurit",
		"reward": {"stone": 2400, "p_heal": 3, "xp": 11000},
		"tawar": ["Sejak para prajurit tiada, penjagaan agak longgar. Tadi pagi ada yang masuk dapur. Saya menyapanya. Ia memakan sapu saya.",
			"Beruang gletser. Delapan ekor, turun dari hutan. Mereka tidak membersihkan alas kaki. Mereka bahkan tidak punya alas kaki.",
			{"w": "kau", "t": "Kau takut?"},
			"Saya terbuat dari salju dan ranting, dan mereka suka menggaruk punggung pada ranting. Mohon dipahami."],
		"say": ["Hutan cemara di sekeliling lereng. Bila bertemu yang membawa sapu, sapunya milik istana."],
		"done": ["Terima kasih. Hutan kembali tenang. Ada satu urusan lanjutan. Mohon jangan bersuara keras.",
			{"w": "", "t": "Di belakang tendanya, di atas tumpukan taplak, tidur seekor anak beruang. Ia memeluk gagang sapu."},
			"Beliau datang sendiri semalam. Saya kira beliau mencari induknya. Saya tidak menemukan kalimat yang sopan untuk menjelaskannya.",
			{"w": "", "t": "Kau ingat delapan ekor itu. Salah satunya memang tidak menyerang lebih dulu. Ia hanya berdiri di depan sesuatu."},
			{"pilih": [
				{"t": "Biarkan ia tinggal di sayap barat.", "set": "beruang_tinggal", "isi": ["Kalau begitu beliau memerlukan jabatan. Asisten kepala pelayan, bagian karpet.", {"w": "", "t": "Anak beruang itu bersin. Topi Lord Snow terbang. Ia memungutnya, dan sesudah berpikir sebentar, memasangkannya di kepala yang kecil itu."}]},
				{"t": "Bawa ia kembali ke hutan sebelum lupa jalannya.", "set": "beruang_pulang", "isi": [{"w": "", "t": "Kalian mengantarnya sampai batas cemara. Ia menoleh tiga kali. Pada yang keempat ia sudah tidak kelihatan, dan sapunya ikut hilang."}, "Tidak apa-apa. Saya punya sapu lain. Saya tidak punya, sebenarnya. Tetapi itu yang harus dikatakan."]}]},
			"Yang Mulia dulu mengusir semua yang hangat dari rumah ini. Saya setuju saja. Baru sekarang saya pikir, saya tidak pernah ditanya."]},
}
