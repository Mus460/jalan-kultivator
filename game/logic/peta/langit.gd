extends RefCounted
## Kota Langit Runtuh. Format: CERITA.md dan KONTRAK.md bagian "Banyak peta".
const INFO := {
	"nama": "Fallen Sky City", "judul": "Pagi yang tidak pernah selesai", "buka": "misi:naik", "di_peta": Vector2(420, 34), "gen": "res://world/gen_langit.gd",
	"lv": [["", 21.0, 3.0]], "musik": "langit", "bangun": "Kelopak-kelopak putih menahan tubuhmu waktu jatuh. Kamu akan terbangun di tangga kota",
	"cuaca": {"hujan": "berawan", "badai": "kabut", "salju": "cerah", "debu": "cerah"},
	# laut awan: puncaknya putih gading, lembahnya lembayung
	"air": [Vector3(1.0, 1.0, 0.97), Vector3(1.0, 0.98, 0.93), Vector3(1.0, 0.94, 0.85), Vector3(0.96, 0.86, 0.84), Vector3(0.84, 0.76, 0.87), Vector3(0.68, 0.63, 0.83)],
	"gambar": {"b_langit_gerbang": Vector2i(144, 120), "b_langit_pilar": Vector2i(24, 72), "b_langit_pilar2": Vector2i(24, 48), "b_langit_pilar3": Vector2i(64, 32), "b_langit_pagoda": Vector2i(112, 144),
		"b_langit_luka": Vector2i(192, 176), "b_langit_teh": Vector2i(48, 32), "b_langit_lonceng": Vector2i(64, 80), "b_langit_bola": Vector2i(96, 104)},
}
const ITEMS := {
	"benang": {"name": "Heaven Thread", "kind": "bahan", "buy": 0, "sell": 40, "desc": "Benang yang dipintal dari nadi bumi. Kalau dipegang, terasa berdenyut seperti nadi di pergelangan tangan."},
}
const NPCS := {
	"melati": {"name": "Su Moli", "title": "Echo of Sky City", "art": "npc_melati", "role": "cerita", "ada": {"langit": "sebelum:arga"}, "suka": {"lotus": 1, "herb": 1}, "obrol": [
		["", ["Selamat pagi. Di sini memang selalu pagi, tidak pernah siang. Lama-lama aku bosan juga melihat matahari yang itu-itu saja."]],
		["sesudah:benang", ["Tadi aku mencoba duduk di bangku, tapi badanku malah tembus. Sudah dua puluh sembilan tahun jadi gema, aku masih suka lupa.", {"w": "", "t": "Selembar kelopak jatuh ke telapak tanganmu, lalu pelan-pelan menghilang."}]],
		["sesudah:jembatan", ["Tanganmu kena cahaya formasi waktu di jembatan, ya? Pasti perih. Coba ditiup. Dulu kakakku selalu bilang meniup luka itu tidak ada gunanya, tapi lukaku tetap dia tiup."]],
		["sesudah:jembatan & pasangan", ["Orang yang kamu selamatkan di jembatan itu mengomel terus sepanjang jalan pulang, sampai kedengaran dari sini. Aku senang mendengarnya. Dijaga baik-baik, ya."]],
		["sesudah:abadi", ["Kalau nanti aku sudah bebas, aku ingin turun ke bumi jadi hujan. Gerimis saja, yang sopan, yang minta izin dulu sebelum turun.", "Kalau gerimis itu datang, jemurannya jangan buru-buru diangkat, ya. Aku kangen melihat jemuran."]],
	]},
	"arga": {"name": "Mo Chen", "title": "First Disciple", "art": "npc_arga", "role": "cerita", "ada": {"embun": "tamat & akhir_damai"}, "suka": {"herb": 1}, "obrol": [
		["", ["Aku sedang belajar membuat teh encer, seperti yang disukai Su Moli. Hari ini sudah hampir berhasil. Mau mencoba?"]],
		["paham_arga", ["Waktu di jembatan, kamu bilang aku cuma mengulang kesalahanku. Kata-katamu itu masih sering kupikirkan sambil mencuci cangkir. Kamu benar. Terima kasih sudah berani mengatakannya."]],
		["catur_arga", ["Wen Yu menunjukkan papan catur Master Ruan. Tiga puluh tahun giliranku ditunggu. Kumajukan kudaku, dan ternyata seri. Beliau sengaja mengaturnya begitu, supaya aku tidak malu waktu pulang."]],
		["sampingan:layangan", ["Layang-layang murid kecil itu tersangkut di cerobong dapur. Aku yang disuruh naik mengambilnya. Katanya aku kan sudah berpengalaman mengurus benang.", {"w": "", "t": "Mo Chen tersenyum sedikit, lalu tampak kaget sendiri karena ternyata dia masih bisa tersenyum."}]],
		["sampingan:layangan & sekar_tahu", ["Madam Su menyuruhku mengupas bawang tiga jam, dan selama itu dia tidak bicara sama sekali. Setelah selesai, dia menaruh semangkuk sup di depanku, lalu pergi.", "Kurasa itu caranya bilang aku boleh tinggal di sini. Supnya kuhabiskan."]],
	]},
	"murid": {"name": "New Disciple", "title": "Kaki kesemutan", "art": "npc_murid", "role": "cerita", "ada": {"embun": "tamat"}, "suka": {"p_qi": 1}, "obrol": [
		["", ["Master, kakiku kesemutan habis duduk bersila. Ini tandanya aku sudah tercerahkan, ya?"]],
		["sampingan:kuali", ["Master, aku bilang ke Madam Su kalau supnya rasanya kayak air hujan. Eh, dia malah senang, katanya aku jujur. Sekarang aku disuruh bantu di dapur tiap hari."]],
		["sampingan:layangan", ["Master, layang-layangku sudah bisa terbang waktu hujan! Tapi aku belum bisa menurunkannya. Besok ajari, ya?"]],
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
	"anak_tangga": {"title": "Satu yang Longgar", "desc": "Periksa anak tangga longgar di Stair Isle, barat daya kota, lalu kembali ke Su Moli.", "type": "tempat", "what": "anak_tangga", "dari": "melati", "peta": "langit", "buka": "misi:benang",
		"reward": {"stone": 2200, "p_heal": 3, "xp": 14000},
		"tawar": ["Aku mau minta tolong, tapi agak malu. Soalnya ini hal kecil sekali.",
			"Di barat daya ada tangga yang dulu dilewati semua tamu. Satu anak tangganya longgar, dan setiap ada tamu aku selalu lupa memberi tahu.",
			{"w": "kau", "t": "Sudah berapa lama longgarnya?"},
			"Dua puluh sembilan tahun. Untung tamunya tidak banyak. Tolong diperiksa, ya? Aku tidak bisa memeriksanya sendiri. Badanku tidak punya berat, jadi diinjak pun tidak goyang."],
		"say": ["Tangganya di barat daya. Ikuti saja jembatan dari kota. Coba injak satu-satu, yang longgar bunyinya 'tok'."],
		"done": [{"w": "", "t": "Tok. Anak tangga itu goyang waktu kamu injak. Di bawahnya ternyata ada kotak teh, dan kotak itu penuh kertas kecil bertulisan tangan Mo Chen. Kamu membawanya ke Su Moli."},
			{"w": "kau", "t": "Di bawah anak tangganya ada kotak berisi catatan Mo Chen. 'Hari ke-12. Dia pernah tertawa di anak tangga ini.' Terus ini, 'Hari ke-4.015. Jangan diperbaiki.'"},
			{"w": "", "t": "Su Moli terdiam. Untuk pertama kalinya sejak kamu datang, tidak ada kelopak yang jatuh."},
			"Waktu kami pertama kali naik ke sini, aku tersandung di anak tangga itu. Aku tertawa sampai cegukan. Kukira Mo Chen sudah lupa.",
			"Jadi selama ini dia yang sengaja membiarkannya longgar, supaya tetap sama seperti hari itu. Pantas tidak pernah ada yang memperbaiki.",
			{"pilih": [
				{"t": "Anak tangganya kubiarkan longgar, kok.", "set": "tangga_longgar", "isi": ["Terima kasih. Nanti kalau ada yang tersandung di situ, tolong ceritakan kenapa tangganya tidak diperbaiki, ya."]},
				{"t": "Anak tangganya sudah kupasang rapat, tapi semua catatannya kubawa.", "set": "tangga_rapat", "isi": [{"w": "", "t": "Kamu membacakan catatan itu satu per satu. Karena di sini selalu pagi, kamu tidak tahu sudah berapa lama kalian duduk."}, "Yang hari ke-900 tulisannya jelek sekali, pasti dia menulisnya sambil mengantuk. Tolong bacakan yang itu sekali lagi."]}]},
			"Hati-hati waktu pulang ya, anak tangganya... Ah, kamu kan sudah tahu. Sekarang aku malah senang setiap mengingat tangga itu."]},
	"cangkir": {"title": "Cangkir Kedua", "desc": "Datangi meja teh Mo Chen di pulau tenggara, lalu ceritakan pada Su Moli apa yang kamu lihat di sana.", "type": "tempat", "what": "meja_teh", "dari": "melati", "peta": "langit", "buka": "sesudah:benang",
		"reward": {"stone": 2600, "p_qi": 4, "xp": 18000},
		"tawar": ["Di pulau tenggara ada meja teh Mo Chen. Mejanya rendah, dari kayu, ada dua bantal duduk. Aku cuma bisa melihatnya dari jauh, jadi tidak jelas.",
			"Setiap hari kulihat ada uap teh dari sana. Dia selalu menyiapkan dua cangkir, padahal dia cuma sendirian.",
			"Tolong lihat dari dekat, ya? Aku ingin tahu, cangkir yang satunya lagi dia apakan."],
		"say": ["Mejanya di pulau tenggara, yang ada dua bantalnya. Kalau ada musuh, jangan bertarung dekat meja itu, ya. Kaki mejanya sudah goyah."],
		"done": [{"w": "", "t": "Kamu menceritakan yang kamu lihat: satu teko perak dan dua cangkir. Cangkir pertama tepinya sudah aus karena sering dipakai. Cangkir kedua masih mulus, dan isinya penuh teh yang sudah dingin."},
			"Masih penuh? Jadi tehnya tidak dia minum?",
			{"w": "kau", "t": "Sepertinya selalu dia buang ke rumput. Di sebelah meja ada sepetak rumput yang jauh lebih hijau dari yang lain."},
			{"w": "", "t": "Su Moli menghitung pelan. Dua puluh sembilan tahun, setiap pagi secangkir teh untuknya, dan setiap kali dingin dituang ke petak rumput yang sama."},
			"Dia tahu aku tidak bisa datang meminumnya, tapi tetap dia buatkan setiap hari. Dasar keras kepala. Dari dulu memang begitu orangnya.",
			{"jika": "paham_arga", "isi": [{"w": "kau", "t": "Waktu di jembatan, aku bilang dia cuma mengulang kesalahannya. Tangannya langsung gemetar sampai cangkirnya berbunyi."}, "...Syukurlah. Berarti dia masih bisa mendengarkan orang. Dia masih Mo Chen yang kukenal."]},
			{"pilih": [
				{"t": "Tehnya kuminum. Sayang kalau dibuang.", "set": "minum_teh", "isi": ["Hah, kamu MINUM?", {"w": "", "t": "Su Moli tertawa keras sekali sampai kelopak-kelopaknya beterbangan ke mana-mana."}, "Terus rasanya bagaimana? Pahit, kan? Dari dulu dia kalau menyeduh teh memang kelamaan."]},
				{"t": "Tehnya kutuang ke rumput, seperti yang biasa dia lakukan.", "set": "tuang_teh", "isi": ["Terima kasih, ya. Berarti hari ini ada dua orang yang menuangkan teh untukku. Rumputnya pasti makin subur."]},
				{"t": "Tidak kusentuh. Itu kan milik kalian berdua.", "set": "biar_teh", "isi": [{"w": "", "t": "Su Moli menunduk lama. Ujung rambutnya sempat memudar, lalu terlihat lagi."}, "Kamu sopan sekali. Pasti Master Ruan yang mengajarimu, ya? Aku jadi kangen beliau."]}]},
			"Kalau nanti kamu membuatkan teh untuk orang yang kamu sayangi, tanyakan dulu dia suka yang encer atau pahit. Jangan ditunda, ya. Mo Chen tidak pernah sempat menanyakannya padaku."]},
	"nama_jubah": {"title": "Nama di Balik Tudung", "desc": "Kalahkan 7 Void Robes dan ambil pita kabung mereka, lalu bawa ke Su Moli.", "type": "kill", "what": "jubah", "goal": 7, "dari": "melati", "peta": "langit", "buka": "sesudah:jembatan",
		"reward": {"stone": 3500, "core": 2, "xp": 22000},
		"tawar": ["Kamu lihat pita putih di pinggang para Void Robes? Itu pita kabung. Mereka semua pernah kehilangan orang yang disayangi.",
			"Mo Chen menjanjikan kalau langit terbuka cukup lama, orang yang sudah mati bisa pulang. Padahal tidak bisa. Aku sendiri sudah mati, jadi aku tahu.",
			"Aku sudah mencoba memberi tahu, tapi mereka tidak mau mendengar suaraku. Tolong hentikan mereka dan bawakan pitanya padaku. Di bagian dalamnya tertulis nama orang yang mereka rindukan."],
		"say": ["Aku butuh tujuh pita. Kalau ada yang lari, tidak usah dikejar jauh-jauh. Siapa tahu dia memang mau pulang ke rumahnya."],
		"done": [{"w": "", "t": "Kamu menjajarkan tujuh pita di atas rumput. Tintanya sudah luntur, tapi masih bisa dibaca."},
			"'Ibu.' 'Rui, 6 tahun.' 'Sersan Du, yang meminjamiku payung.' 'Ibu.' 'Kucing kami.' ...Jangan ditertawakan, ya. Tulisan yang soal kucing ini malah paling rapi.",
			"Yang ini 'Ibu' lagi. Terus yang terakhir... kosong. Tidak ada namanya.",
			{"w": "", "t": "Su Moli menyentuh pita-pita itu. Satu per satu tulisannya terlepas dari kain, melayang, lalu turun menembus awan, pulang ke rumah masing-masing."},
			"Pita yang kosong ini tolong kamu simpan, ya. Mungkin pemiliknya sudah terlalu lama bersedih, sampai lupa siapa yang dia tangisi.",
			{"jika": "pasangan:laras", "isi": [{"w": "", "t": "Malam itu kamu menunjukkan pita kosong itu pada Hong Ling. Dia melipatnya jadi perahu kecil dan menaruhnya di sebelah lentera ke dua puluh delapan."}, {"w": "laras", "t": "Di Lantern Harbor selalu ada satu lentera buat orang yang nggak dicari siapa-siapa. Minyaknya aku yang bayar. Sekarang pita ini juga punya tempat. Jangan bilang siapa-siapa, ya.", "r": "senyum"}, {"hati": {"laras": 1}}]},
			{"jika": "pasangan:bayu", "isi": [{"w": "", "t": "Malam itu kamu menunjukkan pita kosong itu pada Lin Feng. Dia memandanginya lama, lalu mengikatnya kuat-kuat di gagang pedangnya."}, {"w": "bayu", "t": "Dulu aku juga seperti pemilik pita ini. Aku merasa ada yang kurang, tapi tidak tahu apa. Setelah bertemu kamu, baru aku tahu. Terima kasih.", "r": "senyum"}, {"hati": {"bayu": 1}}]},
			{"jika": "pasangan:kirana", "isi": [{"w": "", "t": "Malam itu kamu menunjukkan pita kosong itu pada Bai Xue. Dia meminta kuas, lalu menulis sesuatu di sana dengan huruf kuno dari tiga ratus tahun lalu."}, {"w": "kirana", "t": "Artinya 'kamu juga diingat'. Dulu kakakku menulis ini di telapak tanganku setiap aku demam. Sekarang pitanya sudah tidak kosong, kan?", "r": "senyum"}, {"hati": {"kirana": 1}}]},
			{"jika": "!pasangan", "isi": [{"w": "", "t": "Kamu mengikat pita kosong itu di pergelangan tanganmu. Kamu tidak tahu milik siapa, tapi setidaknya sekarang ada yang mengingatnya."}]},
			{"set": "pita_kosong"}]},
	"layangan": {"title": "Layang-layang yang Naik Terlalu Tinggi", "desc": "Cari layang-layang milik New Disciple di Ruined Pagoda, Sky City, lalu kembalikan padanya di Morning Dew Isle.", "type": "tempat", "what": "pagoda", "dari": "murid", "peta": "langit", "lapor": "embun", "buka": "tamat",
		"reward": {"stone": 3000, "p_heal": 3, "p_qi": 3, "xp": 20000},
		"tawar": ["Master! Layang-layangku lepas! Benangnya kuulur terus sampai habis, eh, tahu-tahu ada yang menarik dari atas!",
			{"w": "kau", "t": "Ditarik dari atas? Ditarik siapa?"},
			"Nggak tahu, Master. Nariknya pelan, dua kali, kayak orang mengetuk pintu. Kata Master kita harus sopan, jadi benangnya kulepas saja.",
			"Gambarnya bebek, aku yang bikin. Kata Senior Wen mirip banget, makanya dia minta layang-layangnya jangan dekat-dekat dia.",
			"Kalau Master ke Sky City, tolong ambilkan, ya? Kayaknya tersangkut di atap yang paling tinggi."],
		"say": ["Layang-layangnya gambar bebek kuning. Ekornya kubuat dari kaus kaki Senior Wen. Orangnya belum tahu, jadi jangan bilang-bilang ya, Master."],
		"done": [{"w": "", "t": "Layang-layang itu kamu temukan di atap pagoda. Anehnya, benangnya sudah digulung rapi, dan di simpulnya terselip sekuntum melati. Kamu membawanya pulang ke si murid."},
			"Bebekku! Eh, tapi ini bukan simpul buatanku, Master. Simpulku jelek, yang ini rapi banget.",
			{"jika": "akhir_damai", "isi": [{"w": "arga", "t": "Boleh kulihat? ...Ini simpul Su Moli. Dulu dia mengikat bungkusan teh seperti ini, selalu diputar dua kali. Aku sudah sering mencoba menirunya, tapi tidak pernah bisa."}, {"w": "", "t": "Mo Chen mengembalikan benang itu dengan hati-hati. Lalu dia pergi ke dapur dan menyeduh teh. Kali ini encernya pas."}],
				"lain": [{"w": "", "t": "Kamu kenal bunga melati itu. Itu bunga Su Moli. Kamu memandang ke langit agak lama. Ada satu awan yang bentuknya mirip orang jongkok sambil menahan tawa."}]},
			"Master, orang yang tinggal di atas sana baik, ya?",
			{"pilih": [
				{"t": "Baik sekali. Cuma dia suka lupa bilang kalau ada anak tangga yang longgar.", "isi": ["Kalau begitu besok kuterbangkan lagi, ah! Mau kutulisi surat di sayapnya. Kasihan, dia pasti bosan. Di atas kan nggak ada bebek."]},
				{"t": "Baik. Besok terbangkan lagi, biar dia bisa ikut main.", "set": "main_layangan", "isi": [{"w": "", "t": "Besoknya, benang itu ditarik lagi dari atas, dua kali, pelan. Si murid membalas dengan dua tarikan. Mereka main tarik-tarikan sampai teh di beranda dingin."}]}]},
			"Master, kakiku sudah nggak kesemutan, lho! Aku sudah tercerahkan, ya? Atau karena dari tadi aku lupa duduk bersila?"]},
}
