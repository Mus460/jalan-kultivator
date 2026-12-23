extends RefCounted
## Bandar Seribu Lentera. Format: CERITA.md dan KONTRAK.md bagian "Banyak peta".
const INFO := {
	"cahaya": {"b_lentera_rumah": [[-16, -32, 56], [18, -32, 56]], "b_lentera_toko": [[-13, -30, 54], [11, -28, 54], [0, -62, 54]], "b_lentera_panggung": [[-44, -58, 80], [0, -50, 110], [44, -58, 80]],
		"b_lentera_suar": [[0, -111, 130]], "b_lentera_mi": [[0, -24, 80]], "b_lentera_karam": [[-94, -92, 46], [-47, -92, 46]]},      # titik terang per bangunan: dx, dy, radius
	"nama": "Thousand Lantern Harbor", "judul": "Kota yang tidak memadamkan lentera", "buka": "misi:berlayar", "di_peta": Vector2(120, 196), "gen": "res://world/gen_lentera.gd",
	"lv": [["", 6.0, 5.0], ["misi:gurun", 14.0, 5.0], ["misi:naik", 20.0, 4.0]], "musik": "lentera", "bangun": "Kau akan terbangun di dermaga Lantern Harbor",
	"cuaca": {"hujan": "kabut", "badai": "berawan", "salju": "kabut"},      # hujan memadamkan lentera, dan Lentera Liar ikut padam
	"air": [Vector3(0.44, 0.72, 0.70), Vector3(0.24, 0.56, 0.62), Vector3(0.15, 0.42, 0.55), Vector3(0.12, 0.31, 0.49), Vector3(0.11, 0.23, 0.42), Vector3(0.10, 0.16, 0.34)],
	"gambar": {"b_lentera_rumah": Vector2i(80, 76), "b_lentera_toko": Vector2i(72, 100), "b_lentera_panggung": Vector2i(160, 112), "b_lentera_suar": Vector2i(64, 144),
		"b_lentera_mi": Vector2i(72, 64), "b_lentera_karam": Vector2i(208, 144)},
}
const ITEMS := {
	"suluh": {"name": "Torch Oil", "kind": "bahan", "buy": 0, "sell": 6, "desc": "Menyala biru. Berbau laut dan kenangan orang lain."},
}
const NPCS := {
	"laras": {"name": "Hong Ling", "title": "Lantern Dancer", "art": "npc_laras", "role": "cerita", "suka": {"lotus": 1}, "ada": {"lentera": "sebelum:karam | tamat", "pasir": "misi:cacing & sebelum:cacing", "embun": "laras_pulang"}, "obrol": [
		["", ["Kau lagi. Aku mulai curiga kau suka tempat ini.", "Kalau mau pujian, dua keping. Kalau mau jujur, lima. Yang jujur lebih laku, orang penasaran."]],
		["sesudah:penari", ["Lentera itu kertas, bambu, dan orang yang mau repot. Yang ketiga paling susah dicari.", "Aku membetulkan sumbu pakai tusuk konde. Jangan bilang penata rambutku. Penata rambutku aku."]],
		["sesudah:arwah", ["Mereka bukan jahat. Mereka cuma belum diberi tahu bahwa kapalnya sudah sampai.", "Tadi malam kuhitung dari jendela. Seribu dua ratus enam. Sumbunya beres semua, tapi tidurku tetap tidak."]],
		["sesudah:festival", ["Panggungnya sudah disapu. Masih ada bekas sepatumu di papan ketiga. Kubiarkan.", "Kakimu payah, tapi kau menginjak dengan sopan."]],
		["tamat", ["Kota ini masih menyala. Aku memeriksanya satu-satu, dan kali ini hitunganku tidak meleset.", "Duduklah. Tidak ada tiket. Tidak ada tipuan. Aku sendiri masih canggung dengan bagian itu."]]]},
	"sumi": {"name": "Captain Meng", "title": "Harbor Master", "art": "npc_sumi", "role": "cerita", "obrol": [
		["", ["Tambat yang benar, dan jangan menetes di atap orang.", "Pasang naik dua jengkal lagi menjelang subuh. Kaki kayuku yang bilang. Yang asli tidak pernah tahu apa-apa."]],
		["sesudah:penari", ["Hong Ling menipumu berapa keping? Cuma segitu? Dia pasti suka padamu.", "Suar di timur itu dulu dijaga tiga orang. Sekarang dijaga burung. Burungnya lebih rajin."]],
		["sesudah:arwah", ["Mualim bertopi miring itu akhirnya pergi juga. Sebelas tahun terlambat, tetap kucatat hadir."]],
		["misi:karam & sebelum:karam", ["Bangkainya di selatan, ikuti titian sampai papannya habis. Kalau rantainya berbunyi, minggir ke samping. Jangan mundur. Dia selalu melempar lurus."]],
		["sesudah:karam", ["Jendela yang menghadap laut sekarang kupakai menjemur ikan. Anginnya bagus. Selama ini mubazir.", "Tidurku nyenyak. Aku tersinggung sedikit karenanya."]]]},
	"lodra": {"name": "Uncle Lu", "title": "Night Noodle Vendor", "art": "npc_lodra", "role": "toko", "obrol": [
		["", ["Mi kuah. Pedas atau sedih?", "Yang sedih tidak pakai cabai. Tidak pakai apa-apa sebenarnya."]],
		["sesudah:arwah", ["Arwah pelaut pernah duduk di bangku itu. Memesan, menunggu, lalu lupa punya perut. Tetap kusajikan. Mangkuknya kosong waktu kuambil. Jangan tanya."]],
		["sesudah:festival", ["Malam festival aku jual seratus sebelas mangkuk. Yang satu tidak bayar, tapi menangisnya sungguhan. Kuhitung lunas."]],
		["sesudah:karam", ["Di dapur aturannya satu: jangan meninggalkan api. Di pekerjaanku yang lama aturannya banyak, dan tak satu pun soal api."]],
		["tamat", ["Kudengar kau membetulkan langit. Bagus. Atapku masih bocor.", "Duduk. Malam ini mangkuknya kubayar sendiri. Jangan biasakan."]]]},
}
const ENEMIES := {
	"arwah": {"name": "Sailor Wraith", "xp": 1.6}, "kepiting": {"name": "Reef Crab", "xp": 1.6}, "lentera_liar": {"name": "Wild Lantern", "xp": 1.7},
	"karam": {"name": "Drowned Captain", "xp": 16.0, "boss": true, "syarat": "misi:karam", "sekali": true, "lv": 9},
}
const K := {
	"arwah": {"laku": "rogue", "tex": Vector2i(24, 32), "hp": 1.7, "dmg": 1.0, "spd": 70.0, "sight": 165.0, "wade": 1.0, "mass": 0.7, "stones": 7, "core": 0.18,
		"res": {"api": 1.25, "phys": 0.8, "petir": 1.2, "es": 0.7}},
	"kepiting": {"laku": "boar", "tex": Vector2i(32, 24), "hp": 2.2, "dmg": 1.3, "spd": 54.0, "wade": 1.4, "stones": 5, "core": 0.14,
		"res": {"phys": 0.75, "petir": 1.4, "tanah": 0.8, "api": 1.1}},
	"lentera_liar": {"laku": "firespirit", "tex": Vector2i(24, 32), "hp": 1.25, "dmg": 1.0, "spd": 64.0, "stones": 6, "core": 0.2, "jatuh": {"suluh": 0.6}},
	"karam": {"tex": Vector2i(72, 72), "hp": 88.0, "dmg": 2.1, "spd": 66.0, "sight": 190.0, "r": 17.0, "mass": 12.0, "wade": 1.0, "poise": 9.0, "stones": 130, "core": 5.0, "scale": 0.0,
		"res": {"api": 1.15, "es": 0.75, "petir": 1.15, "phys": 0.9}, "skrip": "res://actors/musuh/karam.gd"},
}
## 0 pasir, 1 rumput, 2 bakau, 4 batu, 5 lumpur kuburan kapal, 11 bambu air
const SPAWN := {
	0: {"kepiting": 3.0, "arwah": 0.6}, 1: {"lentera_liar": 1.6, "arwah": 1.0, "kepiting": 0.4}, 2: {"lentera_liar": 1.2, "arwah": 1.0},
	4: {"arwah": 1.4, "kepiting": 1.0}, 5: {"arwah": 3.0, "kepiting": 1.0}, 11: {"lentera_liar": 2.4, "kepiting": 0.8},
	"air": {"kepiting": 1.0, "arwah": 0.5},
}
const SIDE := {
	"hitungan": {"title": "Lentera Nomor Terakhir", "desc": "Hanyutkan sebuah lentera untuk Hong Ling di Lotus Lake, di timur kota.", "type": "tempat", "what": "teratai", "dari": "laras", "buka": "sesudah:penari & sebelum:karam",
		"reward": {"stone": 260, "p_qi": 2, "xp": 700}, "hati": {"laras": 1},
		"tawar": ["Kau pandai berhitung? Jangan jawab. Orang yang pandai berhitung tidak naik perahu melayang.",
			"Tiap malam aku menghitung lentera kota. Seribu dua ratus enam. Pembuat kertasnya bersumpah ia menjual seribu dua ratus tujuh. Selalu kurang satu, dan selalu aku yang disalahkan.",
			{"w": "", "t": "Ia mengeluarkan lentera kecil dari lengan bajunya. Lipatannya rapi sekali. Bambunya sudah kekuningan, seperti barang yang lama disimpan dan sering dibuka."},
			"Hanyutkan ini di Lotus Lake. Ikuti titian ke timur. Supaya jumlahnya pas, itu saja. Aku orangnya rapi.",
			{"w": "kau", "t": "Kenapa bukan kau sendiri?"},
			{"w": "laras", "t": "Aku ada pertunjukan.", "r": "biasa"}],
		"say": ["Telaganya di timur, ujung titian. Taruh pelan-pelan. Dia tidak suka dilempar. Lenteranya, maksudku."],
		"done": [{"w": "", "t": "Kau bercerita: lenteranya sempat berputar dua kali, menabrak daun teratai, lalu menemukan arus dan pergi seperti tahu jalan."},
			{"w": "laras", "t": "Dua kali? Kiri atau kanan?", "r": "kaget"},
			{"w": "kau", "t": "Kanan."},
			{"w": "laras", "t": "Kanan. Ya. Selalu begitu.", "r": "sedih"},
			{"w": "", "t": "Malam ini tidak ada pertunjukan. Kau melihat papan pengumumannya waktu lewat. Kursi-kursinya masih ditumpuk."},
			{"pilih": [
				{"t": "Lentera itu milik siapa?", "set": "lentera_ditanya", "isi": [
					{"w": "laras", "t": "Pembeli. Dia belum datang mengambil.", "r": "senyum"},
					{"w": "laras", "t": "...Sudah lama belum datang.", "r": "sedih"}]},
				{"t": "Katakan bahwa kau menghitung juga, dan jumlahnya pas.", "set": "lentera_pas", "hati": {"laras": 1}, "isi": [
					{"w": "laras", "t": "Kau tidak menghitung. Butuh dua jam untuk menghitung semuanya.", "r": "kaget"},
					{"w": "", "t": "Kau bilang memang butuh dua jam. Kakimu pegal, jadi itu mungkin benar."},
					{"w": "laras", "t": "Kebohonganmu buruk. Simpan yang itu. Yang itu bagus.", "r": "senyum"}]},
				{"t": "Duduk di tumpukan kursi dan tidak bertanya.", "set": "lentera_diam", "hati": {"laras": 1}, "isi": [
					{"w": "", "t": "Ia menurunkan satu kursi lagi dan duduk di sebelahmu. Kalian menonton panggung kosong sampai lilinnya tinggal sejengkal."},
					{"w": "laras", "t": "Pertunjukan terbaik tahun ini. Tidak ada yang salah langkah.", "r": "senyum"}]}]},
			{"w": "laras", "t": "Besok kuhitung lagi. Siapa tahu.", "r": "biasa"}]},
	"kaki": {"title": "Kaki Cadangan", "desc": "Kalahkan 7 Reef Crab sampai kaki kayu cadangan Meng ketemu.", "type": "kill", "what": "kepiting", "goal": 7, "dari": "sumi", "buka": "sesudah:penari",
		"reward": {"stone": 320, "ore": 3, "xp": 800},
		"tawar": ["Kau. Yang kakinya lengkap. Sini.",
			"Kaki cadanganku dicuri. Kayu jati, ukiran ombak, sekrup kuningan. Kujemur di tangga dermaga, kutinggal kencing sebentar, hilang.",
			{"w": "kau", "t": "Siapa yang mencuri kaki?"},
			"Yang kakinya sepuluh dan masih merasa kurang. Kepiting karang. Ada jejaknya, sembilan titik dan satu bulat.",
			"Pukuli sampai ada yang mengaku. Mereka di pantai mana saja, dan di air kalau kau sedang sial."],
		"say": ["Yang jalannya bunyi tok, itu orangnya.", "Yang kupakai sekarang kaki hari kerja. Yang hilang itu kaki hari raya."],
		"done": [{"w": "", "t": "Kepiting ketujuh memakainya. Terikat rapi dengan rumput laut di sisi kiri, tempat kakinya sendiri putus. Ia berjalan lebih tegak daripada kepiting mana pun yang pernah kau lihat."},
			{"w": "sumi", "t": "Jadi begitu. Kakinya memang kurang satu."},
			{"w": "", "t": "Meng memutar kaki kayu itu. Ukiran ombaknya sudah aus di satu tempat, seukuran ibu jari orang yang lain."},
			{"w": "sumi", "t": "Suamiku yang mengukir. Tiga bulan. Hasilnya miring, jadi kalau pakai ini aku jalannya agak ke kiri. Katanya sengaja, supaya aku selalu belok ke arahnya."},
			{"pilih": [
				{"t": "Kembalikan pada Meng.", "set": "kaki_sumi", "isi": [
					{"w": "sumi", "t": "Ya. Berikan. Aku masih punya beberapa tikungan ke kiri."},
					{"w": "", "t": "Ia memasangnya di tempat, tanpa duduk, seperti orang mengganti topi. Langkah pertamanya ke kiri. Ia pura-pura memeriksa tambatan di sana."}]},
				{"t": "Usulkan supaya kepiting itu boleh memakainya.", "set": "kaki_kepiting", "isi": [
					{"w": "sumi", "t": "Kau gila. Itu jati."},
					{"w": "", "t": "Ia diam cukup lama. Lalu ia mencabut sekrup kuningannya, satu saja, dan mengantonginya."},
					{"w": "sumi", "t": "Bawa ke pantai. Bilang padanya, kalau rajin diminyaki awet empat puluh tahun. Suamiku pasti tertawa sampai batuk."}]}]},
			{"w": "sumi", "t": "Ini upahmu. Dan jangan cerita ke Uncle Lu. Dia akan menamai mi dengan kejadian ini."}]},
	"kuah": {"title": "Mangkuk yang Tidak Ditagih", "desc": "Bawakan 6 Spirit Dew Grass pada Uncle Lu untuk kuah malamnya.", "type": "collect", "what": "herb", "goal": 6, "dari": "lodra", "buka": "sesudah:arwah",
		"reward": {"stone": 200, "p_heal": 4, "xp": 900},
		"tawar": ["Kuahku hambar malam ini. Kau tidak akan bilang, tapi sendokmu berhenti di suapan ketiga.",
			"Butuh rumput embun. Enam ikat. Tumbuh di rawa bambu dan di hutan bakau utara, tempat yang tanahnya masih mau.",
			{"w": "", "t": "Di ujung meja ada satu mangkuk yang sudah disiapkan. Sumpitnya sejajar. Tidak ada yang duduk di depannya."},
			"Itu bukan untuk dijual. Cepat, sebelum airnya kering."],
		"say": ["Enam ikat. Yang akarnya masih putih. Yang cokelat untuk orang yang berutang."],
		"done": [{"w": "", "t": "Uncle Lu merajangnya tanpa melihat. Pisaunya cepat, terlalu cepat untuk orang yang mengaku seumur hidup berdagang mi."},
			{"w": "lodra", "t": "Dulu kerjaku lain. Rekanku seorang pemuda, makannya banyak, tidurnya nyenyak. Aku berhenti. Dia tidak sempat."},
			{"w": "lodra", "t": "Jadi tiap malam satu mangkuk. Dua belas tahun. Kalau dihitung harganya, aku sudah punya kedai kedua."},
			{"pilih": [
				{"t": "Duduk di bangku itu dan makan mangkuknya.", "set": "kuah_dimakan", "isi": [
					{"w": "", "t": "Uncle Lu mengangkat sendok sayurnya, seperti hendak melarang. Sendok itu turun lagi. Kuahnya asin di awal, lalu tidak."},
					{"w": "lodra", "t": "Habis? Sampai dasarnya?"},
					{"w": "", "t": "Ia mencuci mangkuk itu sendiri, lama, dan menaruhnya bertumpuk dengan yang lain."}]},
				{"t": "Taruh sumpit kedua di sebelahnya.", "set": "kuah_ditemani", "isi": [
					{"w": "lodra", "t": "Untuk siapa?"},
					{"w": "", "t": "Kau bilang, untuk yang berhenti. Uncle Lu memandangi kedua pasang sumpit itu. Lalu, untuk pertama kali malam itu, ia duduk di sisi meja yang salah dan makan."}]},
				{"t": "Tanya apa pekerjaan lamanya.", "isi": [
					{"w": "lodra", "t": "Mengambil barang orang dan bilang itu demi kebaikan. Bajunya bagus. Hitam semua, tidak gampang kelihatan kotornya."},
					{"w": "lodra", "t": "Sekarang celemekku putih. Repot. Tapi aku tahu kapan harus mencucinya."}]}]},
			{"jika": "misi:festival & sebelum:karam", "isi": [{"w": "lodra", "t": "Penari itu juga sering memesan dua mangkuk. Yang satu tidak pernah disentuh. Aku tidak bertanya. Kau juga sebaiknya jangan dulu."}]},
			{"w": "lodra", "t": "Ini, pilnya. Aku beli dari orang yang tidak kupercaya, tapi khasiatnya jujur."}]},
	"papan_nama": {"title": "Papan di Mast Isle", "desc": "Pasang papan nama untuk Meng di Mast Isle, makam pelaut di barat laut kota.", "type": "tempat", "what": "makam", "dari": "sumi", "buka": "sesudah:karam",
		"reward": {"stone": 500, "ore": 4, "p_qi": 2, "xp": 1600},
		"tawar": ["Kau sudah melihat Mast Isle? Barat laut. Orang laut yang tidak pulang diberi tiang kapal di sana. Tanpa badan, tentu. Badannya sedang sibuk.",
			"Suamiku belum punya. Sebelas tahun orang menawari, sebelas tahun kubilang dia cuma terlambat.",
			{"w": "", "t": "Ia menyerahkan sepotong papan. Bekas ambang jendela; masih ada lingkaran hangus di tengahnya, tempat sebuah lentera duduk terlalu lama."},
			"Tolong pasang. Aku mau pergi sendiri, tapi titiannya panjang dan kaki ini suka belok."],
		"say": ["Barat laut. Lewati kanal, ikuti titian sampai belok. Pilih tempat yang ada anginnya, dia gampang gerah."],
		"done": [{"w": "sumi", "t": "Sudah? Menghadap ke mana?"},
			{"pilih": [
				{"t": "Ke laut.", "set": "papan_laut", "isi": [
					{"w": "sumi", "t": "Hm. Dia pasti senang. Seumur hidup lebih sering melihat itu daripada melihatku."},
					{"w": "sumi", "t": "Tidak apa-apa. Aku menikahi pelaut, bukan pagar."}]},
				{"t": "Ke jendelamu.", "set": "papan_jendela", "isi": [
					{"w": "", "t": "Meng memalingkan muka ke tumpukan tali dan mulai menggulung sesuatu yang sudah tergulung."},
					{"w": "sumi", "t": "Nanti dia lihat aku menjemur ikan. Memalukan. ...Biarkan saja begitu."}]}]},
			{"w": "", "t": "Kau bilang di pulau itu tidak ada nama di tiang mana pun. Hanya ukiran: sepatu, ikan, sebuah teko."},
			{"w": "sumi", "t": "Memang. Nama bisa dipakai orang lain. Kalau teko itu, cuma satu orang yang seberisik itu soal teh."},
			{"w": "kau", "t": "Papannya kosong. Aku tidak tahu harus mengukir apa."},
			{"w": "sumi", "t": "Sudah ada, bodoh. Lingkaran hangus itu."},
			{"jika": "kaki_sumi", "isi": [{"w": "", "t": "Ia berjalan mengantarmu ke ujung dermaga. Sedikit ke kiri, sepanjang jalan."}]},
			{"jika": "genggam_laras", "isi": [{"w": "sumi", "t": "Dan kau. Kalau suatu hari penari itu pergi tanpa pamit, nyalakan satu di jendela. Setahun saja. Jangan sebelas."}]}]},
}
