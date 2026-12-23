extends RefCounted
## Kota Langit Runtuh. Format: CERITA.md dan KONTRAK.md bagian "Banyak peta".
const INFO := {
	"nama": "Fallen Sky City", "judul": "Pagi yang tidak pernah selesai", "buka": "misi:naik", "di_peta": Vector2(420, 34), "gen": "res://world/gen_langit.gd",
	"lv": [["", 21.0, 3.0]], "musik": "langit", "bangun": "Kelopak-kelopak putih menahan jatuhmu. Kau akan terbangun di tangga kota",
	"cuaca": {"hujan": "berawan", "badai": "kabut", "salju": "cerah", "debu": "cerah"},
	# laut awan: puncaknya putih gading, lembahnya lembayung
	"air": [Vector3(1.0, 1.0, 0.97), Vector3(1.0, 0.98, 0.93), Vector3(1.0, 0.94, 0.85), Vector3(0.96, 0.86, 0.84), Vector3(0.84, 0.76, 0.87), Vector3(0.68, 0.63, 0.83)],
	"gambar": {"b_langit_gerbang": Vector2i(144, 120), "b_langit_pilar": Vector2i(24, 72), "b_langit_pilar2": Vector2i(24, 48), "b_langit_pilar3": Vector2i(64, 32), "b_langit_pagoda": Vector2i(112, 144),
		"b_langit_luka": Vector2i(192, 176), "b_langit_teh": Vector2i(48, 32), "b_langit_lonceng": Vector2i(64, 80), "b_langit_bola": Vector2i(96, 104)},
}
const ITEMS := {
	"benang": {"name": "Heaven Thread", "kind": "bahan", "buy": 0, "sell": 40, "desc": "Sehelai nadi yang dipintal. Berdenyut seperti pergelangan tangan."},
}
const NPCS := {
	"melati": {"name": "Su Moli", "title": "Echo of Sky City", "art": "npc_melati", "role": "cerita", "ada": {"langit": "sebelum:arga"}, "suka": {"lotus": 1, "herb": 1}, "obrol": [
		["", ["Pagi. Selalu pagi di sini. Aku sudah bosan sopan pada matahari."]],
		["sesudah:benang", ["Tadi aku mencoba duduk. Bangkunya tembus. Atau aku yang tembus. Kami belum sepakat.", {"w": "", "t": "Selembar kelopak jatuh ke telapak tanganmu, tinggal sebentar, lalu tidak ada."}]],
		["sesudah:jembatan", ["Tanganmu terbakar cahaya. Perih, ya? Tiup saja. Jiejie selalu bilang itu tidak ada gunanya, tapi ia tetap meniup."]],
		["sesudah:jembatan & pasangan", ["Orang yang kautarik keluar kemarin mengomel sepanjang jalan pulang. Aku mendengarnya sampai di sini. Itu suara yang bagus. Jaga supaya tetap ribut."]],
		["sesudah:abadi", ["Kalau nanti sudah selesai, aku ingin turun sebagai hujan. Yang kecil saja. Yang minta izin dulu.", "Tolong jangan angkat jemurannya. Aku mau lihat jemuran."]],
	]},
	"arga": {"name": "Mo Chen", "title": "First Disciple", "art": "npc_arga", "role": "cerita", "ada": {"embun": "tamat & akhir_damai"}, "suka": {"herb": 1}, "obrol": [
		["", ["Encer. Aku sudah hampir bisa."]],
		["paham_arga", ["Kau pernah bilang aku mengulang kesalahan yang sama. Aku memikirkannya sambil mencuci cangkir. Kau benar. Cangkirnya juga belum bersih."]],
		["sampingan:layangan", ["Anak itu menerbangkan layang-layang di atas dapurku. Benangnya kusut di cerobong. Aku yang diminta naik, karena katanya aku berpengalaman dengan benang.", {"w": "", "t": "Sudut bibirnya bergerak. Ia sendiri tampak terkejut."}]],
		["sampingan:layangan & sekar_tahu", ["Madam Su menyuruhku mengupas bawang. Tiga jam. Ia tidak bicara. Lalu ia menaruh semangkuk sup di depanku dan pergi.", "Kurasa itu sebuah kalimat. Aku sedang belajar membacanya."]],
	]},
	"murid": {"name": "New Disciple", "title": "Kaki kesemutan", "art": "npc_murid", "role": "cerita", "ada": {"embun": "tamat"}, "suka": {"p_qi": 1}, "obrol": [
		["", ["Master, kakiku kesemutan. Apa ini pencerahan?"]],
		["sampingan:kuali", ["Master, sup Madam Su rasanya seperti hujan yang jujur. Aku bilang begitu ke orangnya. Sekarang aku orang dapur."]],
		["sampingan:layangan", ["Master, layang-layangku sudah bisa terbang di hujan! Turunnya saja yang belum bisa. Itu pelajaran besok, ya?"]],
	]},
}
const ENEMIES := {
	"jubah": {"name": "Void Robes", "xp": 2.2}, "hampa": {"name": "Void Shade", "xp": 1.9}, "patung": {"name": "Star Statue", "xp": 2.8},
	"arga": {"name": "Mo Chen, Heaven Binder", "xp": 30.0, "boss": true, "syarat": "misi:arga", "sekali": true, "lv": 24},
}
## Jubah Hampa: manusia, jadi masih bisa meminum pil dan melarikan diri. Bayang Hampa: rapuh, menjaga jarak, melempar cahaya. Patung Bintang: lambat, keras, takut petir.
const K := {
	"jubah": {"laku": "rogue", "hp": 2.3, "dmg": 1.05, "spd": 84.0, "res": {"angin": 0.8}, "stones": 15, "core": 0.35},
	"hampa": {"laku": "fox", "tex": Vector2i(32, 32), "hp": 1.25, "dmg": 0.85, "spd": 86.0, "mass": 0.6, "res": {"phys": 0.85, "petir": 1.3, "tanah": 0.8}, "stones": 6, "core": 0.18, "jatuh": {"benang": 0.6}},
	"patung": {"laku": "golem", "tex": Vector2i(40, 48), "hp": 3.0, "dmg": 1.7, "spd": 30.0, "res": {"phys": 0.5, "tanah": 0.5, "petir": 1.3, "api": 0.7, "es": 0.9}, "stones": 11, "core": 0.4},
	"arga": {"laku": "rogue", "tex": Vector2i(40, 48), "hp": 135.0, "dmg": 2.1, "spd": 92.0, "sight": 230.0, "r": 10.0, "mass": 9.0, "poise": 9.0, "res": {"angin": 0.8, "petir": 0.8, "es": 0.9}, "stones": 220, "core": 6.0,
		"skrip": "res://actors/musuh/arga.gd"},
}
## Kunci = World.G (autoload belum ada saat berkas ini dibaca): 0 kerikil, 1 rumput, 2 taman, 4 marmer, 5 tanah koyak, 6 jalan, 11 padang perak. Awan dan jembatan kosong.
const SPAWN := {
	0: {"hampa": 2}, 1: {"hampa": 5, "jubah": 2}, 2: {"hampa": 5, "jubah": 1}, 4: {"patung": 4, "jubah": 3, "hampa": 2}, 5: {"jubah": 4, "hampa": 4}, 6: {"jubah": 1, "hampa": 1}, 11: {"hampa": 5, "patung": 2},
}
const SIDE := {
	"anak_tangga": {"title": "Satu yang Longgar", "desc": "Periksa anak tangga longgar di Stair Isle, barat daya kota, lalu kembali pada Su Moli.", "type": "tempat", "what": "anak_tangga", "dari": "melati", "peta": "langit", "buka": "misi:benang",
		"reward": {"stone": 2200, "p_heal": 3, "xp": 14000},
		"tawar": ["Aku mau minta tolong hal kecil. Memalukan, sebenarnya.",
			"Di barat daya ada tangga. Dulu semua tamu naik lewat situ. Satu anaknya longgar, dan setiap kali ada yang datang aku lupa bilang.",
			{"w": "kau", "t": "Sudah berapa lama?"},
			"Dua puluh sembilan tahun. Tamunya memang tidak banyak. Tolong lihat, ya? Aku tidak bisa menginjaknya. Aku tidak punya berat."],
		"say": ["Barat daya, menyusuri jembatan dari kota. Yang longgar itu yang bunyinya 'tok', bukan 'tak'."],
		"done": [{"w": "", "t": "Tok. Lempeng itu terungkit begitu kauinjak. Di bawahnya bukan tanah, melainkan sebuah kotak teh, dan di dalamnya setumpuk kertas kecil."},
			{"w": "kau", "t": "Ada kotak di bawahnya. Isinya catatan. 'Hari ke-12. Ia tertawa di anak tangga ini.' 'Hari ke-4.015. Jangan diperbaiki.'"},
			{"w": "", "t": "Untuk pertama kalinya sejak kau datang, tidak ada kelopak yang jatuh."},
			"Aku tersandung di situ, waktu pertama kali kami naik. Aku tertawa sampai cegukan. Kukira ia lupa.",
			"Jadi bukan aku yang pelupa. Setiap kali ada yang mau membetulkan, ia longgarkan lagi.",
			{"pilih": [
				{"t": "Lempengnya kubiarkan longgar.", "set": "tangga_longgar", "isi": ["Terima kasih. Nanti kalau ada yang tersandung, bilang padanya itu bukan kerusakan. Itu kenang-kenangan."]},
				{"t": "Sudah kupasang rapat. Catatannya kubawa ke sini.", "set": "tangga_rapat", "isi": [{"w": "", "t": "Kau membacakannya satu demi satu. Matahari tidak bergerak, jadi kau tidak tahu itu makan waktu berapa lama."}, "Yang hari ke-900 tulisannya jelek sekali. Pasti ia mengantuk. Bacakan sekali lagi yang itu."]}]},
			"Sekarang tamu berikutnya aman. Hati-hati, anak tangganya... ah. Tidak jadi."]},
	"cangkir": {"title": "Cangkir Kedua", "desc": "Datangi meja teh Mo Chen di pulau tenggara, lalu ceritakan pada Su Moli apa yang kaulihat.", "type": "tempat", "what": "meja_teh", "dari": "melati", "peta": "langit", "buka": "sesudah:benang",
		"reward": {"stone": 2600, "p_qi": 4, "xp": 18000},
		"tawar": ["Di pulau tenggara ada meja. Rendah, kayu, dua bantal. Aku hanya bisa melihatnya dari atas, dan dari atas semuanya kecil.",
			"Setiap pagi, berarti setiap saat, ada asap tipis di sana. Lalu asapnya hilang. Lalu ada lagi.",
			"Tolong lihat dari dekat. Aku ingin tahu apa yang ia lakukan dengan cangkir yang satunya."],
		"say": ["Tenggara, dua bantal. Kalau ia ada di sana, jangan bertarung di dekat mejanya. Kakinya goyah."],
		"done": [{"w": "", "t": "Kau bercerita. Teko perak. Dua cangkir. Yang satu tepinya aus karena sering dipakai. Yang satu masih mulus, isinya penuh, dan sudah dingin."},
			"Penuh?",
			{"w": "kau", "t": "Di sebelah meja ada sepetak rumput yang jauh lebih hijau daripada yang lain."},
			{"w": "", "t": "Su Moli menghitung dengan bibirnya. Dua puluh sembilan tahun, satu cangkir setiap pagi, selalu ke petak rumput yang sama."},
			"Ia tidak pernah meminumnya. Ia juga tidak pernah berhenti menuangnya. Itu persis dia. Orang lain akan memilih salah satu.",
			{"jika": "paham_arga", "isi": [{"w": "kau", "t": "Waktu di jembatan, cangkirnya berbunyi. Tangannya gemetar."}, "...Bagus. Berarti masih ada orangnya di dalam sana."]},
			{"pilih": [
				{"t": "Aku meminumnya. Sayang kalau dingin.", "set": "minum_teh", "isi": ["Kau MEMINUMNYA?", {"w": "", "t": "Ia tertawa. Kelopak beterbangan ke segala arah, seperti ayam dikejar anjing."}, "Bagaimana rasanya? Pahit, kan? Ia selalu menyeduh seperti sedang menghukum daun."]},
				{"t": "Aku menuangnya ke rumput, seperti dia.", "set": "tuang_teh", "isi": ["Kalau begitu hari ini ada dua orang yang mengingatku. Rumput itu akan sombong sekali."]},
				{"t": "Tidak kusentuh. Itu milik kalian.", "set": "biar_teh", "isi": [{"w": "", "t": "Su Moli menunduk lama. Sehelai rambutnya memudar, lalu kembali."}, "Sopan sekali. Master Ruan yang mengajarimu? Tentu saja. Siapa lagi."]}]},
			"Lain kali kalau kau menyeduh untuk orang yang kausayangi, tanyakan dulu: encer atau pahit. Jangan ditunda. Sepele sekali, dan kami tidak sempat."]},
	"nama_jubah": {"title": "Nama di Balik Tudung", "desc": "Kalahkan 7 Void Robes dan ambil pita kabung mereka untuk Su Moli.", "type": "kill", "what": "jubah", "goal": 7, "dari": "melati", "peta": "langit", "buka": "sesudah:jembatan",
		"reward": {"stone": 3500, "core": 2, "xp": 22000},
		"tawar": ["Kau lihat pita putih di pinggang mereka? Itu pita kabung. Setiap orang berjubah hitam di sini pernah mengubur seseorang.",
			"Mo Chen berjanji pada mereka: kalau langit terbuka cukup lama, yang mati boleh pulang. Itu tidak benar. Aku tahu. Aku yang mati.",
			"Mereka tidak mau mendengarkan bunga. Hentikan mereka, dan bawakan pitanya. Ada nama yang ditulis di bagian dalam."],
		"say": ["Tujuh pita. Yang lari jangan dikejar terlalu jauh. Mungkin ia memang sedang pulang."],
		"done": [{"w": "", "t": "Kau menjajarkan tujuh pita di rumput. Tintanya sudah luntur, tetapi masih terbaca."},
			"'Ibu.' 'Rui, 6 tahun.' 'Sersan Du, yang meminjamiku payung.' 'Ibu.' 'Kucing kami.' ...Jangan tertawa. Yang itu tulisannya paling rapi.",
			"'Ibu' lagi. Dan yang ini kosong.",
			{"w": "", "t": "Su Moli menyentuh pita-pita itu. Satu demi satu tulisannya terangkat dari kain, melayang sebentar, lalu turun ke bawah awan, ke arah rumah masing-masing."},
			"Yang kosong ini tolong kausimpan. Ada orang yang berduka sampai lupa untuk siapa.",
			{"jika": "pasangan:laras", "isi": [{"w": "", "t": "Malam itu kau menunjukkan pita kosong itu pada Hong Ling. Ia melipatnya jadi perahu kecil dan menaruhnya di sebelah lentera ke dua puluh delapan."}, {"w": "laras", "t": "Buat yang tidak ada yang cari. Di Lantern Harbor selalu ada satu lentera begitu. Aku yang bayar minyaknya. Jangan bilang siapa-siapa.", "r": "senyum"}, {"hati": {"laras": 1}}]},
			{"jika": "pasangan:bayu", "isi": [{"w": "", "t": "Malam itu kau menunjukkan pita kosong itu pada Lin Feng. Ia menatapnya lama, lalu mengikatkannya di gagang pedangnya, dengan simpul yang tidak mudah lepas."}, {"w": "bayu", "t": "Dulu aku juga begini. Tidak tahu sedang kehilangan apa. ...Sekarang tahu. Terima kasih sudah tidak membiarkannya kosong.", "r": "senyum"}, {"hati": {"bayu": 1}}]},
			{"jika": "pasangan:kirana", "isi": [{"w": "", "t": "Malam itu kau menunjukkan pita kosong itu pada Bai Xue. Ia meminta kuas, lalu menulis satu kata dengan huruf dari tiga ratus tahun yang lalu."}, {"w": "kirana", "t": "Artinya 'kau juga dihitung'. Dulu kakakku menulisnya di telapak tanganku setiap kali aku demam. Sekarang pitanya tidak kosong!", "r": "senyum"}, {"hati": {"kirana": 1}}]},
			{"jika": "!pasangan", "isi": [{"w": "", "t": "Kau mengikatkan pita kosong itu di pergelangan tanganmu. Rasanya tidak berat. Rasanya seperti janji pada orang yang belum kaukenal."}]},
			{"set": "pita_kosong"}]},
	"layangan": {"title": "Layang-layang yang Naik Terlalu Tinggi", "desc": "Cari layang-layang si murid baru di Ruined Pagoda, Sky City, lalu kembalikan di Morning Dew Isle.", "type": "tempat", "what": "pagoda", "dari": "murid", "peta": "langit", "lapor": "embun", "buka": "tamat",
		"reward": {"stone": 3000, "p_heal": 3, "p_qi": 3, "xp": 20000},
		"tawar": ["Master! Layang-layangku putus. Aku mengulur benangnya terus, terus, lalu benangnya habis, lalu ditarik dari atas.",
			{"w": "kau", "t": "Ditarik?"},
			"Pelan. Dua kali. Seperti orang mengetuk pintu. Lalu kulepas, karena kata Master kita harus sopan.",
			"Gambarnya bebek. Kata Senior Wen itu mirip sekali dan ia minta aku menyimpannya jauh-jauh.",
			"Kalau Master lewat langit, tolong ambilkan, ya? Pasti tersangkut di atap yang paling tinggi."],
		"say": ["Bebeknya kuning. Ekornya dari sobekan kaus kaki Senior Wen. Ia belum tahu."],
		"done": [{"w": "", "t": "Layang-layang itu tersangkut di puncak pagoda, di atap yang mengapung. Seseorang sudah menggulung benangnya dengan rapi, dan menyelipkan sekuntum melati di simpulnya."},
			"Bebekku! Eh. Ini bukan simpulku. Simpulku jelek.",
			{"jika": "akhir_damai", "isi": [{"w": "arga", "t": "Boleh kulihat? ...Ini simpul yang ia pakai untuk mengikat bungkusan teh. Selalu dua kali putar. Aku tidak pernah bisa menirunya."}, {"w": "", "t": "Mo Chen mengembalikan benang itu dengan dua tangan. Lalu ia pergi ke dapur, dan menyeduh sesuatu yang benar-benar encer."}],
				"lain": [{"w": "", "t": "Kau mengenali bunga itu. Kau memandang ke atas agak lama. Awannya biasa saja. Hanya saja ada satu yang bentuknya seperti orang sedang jongkok dan menahan tawa."}]},
			"Master, orang yang tinggal di atas sana baik, ya?",
			{"pilih": [
				{"t": "Baik sekali. Dan pelupa soal anak tangga.", "isi": ["Kalau begitu besok kuterbangkan lagi. Kutulisi surat di sayapnya. Orang di atas pasti bosan, tidak ada bebeknya."]},
				{"t": "Terbangkan lagi besok. Biar ia bisa main juga.", "set": "main_layangan", "isi": [{"w": "", "t": "Keesokan harinya benang itu ditarik dua kali, pelan. Si murid menarik balik dua kali. Mereka bermain sampai tehnya dingin."}]}]},
			"Master, kakiku sudah tidak kesemutan. Apa itu berarti aku sudah tercerahkan, atau aku lupa duduk?"]},
}
