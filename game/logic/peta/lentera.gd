extends RefCounted
## Bandar Seribu Lentera. Format: CERITA.md dan KONTRAK.md bagian "Banyak peta".
const INFO := {
	"cahaya": {"b_lentera_rumah": [[-16, -32, 56], [18, -32, 56]], "b_lentera_toko": [[-13, -30, 54], [11, -28, 54], [0, -62, 54]], "b_lentera_panggung": [[-44, -58, 80], [0, -50, 110], [44, -58, 80]],
		"b_lentera_suar": [[0, -111, 130]], "b_lentera_mi": [[0, -24, 80]], "b_lentera_karam": [[-94, -92, 46], [-47, -92, 46]]},      # titik terang per bangunan: dx, dy, radius
	"nama": "Thousand Lantern Harbor", "judul": "Kota yang tidak memadamkan lentera", "buka": "misi:berlayar", "di_peta": Vector2(120, 196), "gen": "res://world/gen_lentera.gd",
	"lv": [["", 6.0, 5.0], ["misi:gurun", 14.0, 5.0], ["misi:naik", 20.0, 4.0]], "musik": "lentera", "bangun": "Kamu akan terbangun di dermaga Lantern Harbor",
	"cuaca": {"hujan": "kabut", "badai": "berawan", "salju": "kabut"},      # hujan memadamkan lentera, dan Lentera Liar ikut padam
	"air": [Vector3(0.44, 0.72, 0.70), Vector3(0.24, 0.56, 0.62), Vector3(0.15, 0.42, 0.55), Vector3(0.12, 0.31, 0.49), Vector3(0.11, 0.23, 0.42), Vector3(0.10, 0.16, 0.34)],
	"gambar": {"b_lentera_rumah": Vector2i(80, 76), "b_lentera_toko": Vector2i(72, 100), "b_lentera_panggung": Vector2i(160, 112), "b_lentera_suar": Vector2i(64, 144),
		"b_lentera_mi": Vector2i(72, 64), "b_lentera_karam": Vector2i(208, 144)},
}
const ITEMS := {
	"suluh": {"name": "Torch Oil", "kind": "bahan", "buy": 0, "sell": 6, "desc": "Minyak suluh yang apinya biru. Baunya seperti laut. Dipakai untuk menyalakan lentera."},
}
const NPCS := {
	"laras": {"name": "Hong Ling", "title": "Lantern Dancer", "art": "npc_laras", "role": "cerita", "suka": {"lotus": 1}, "ada": {"lentera": "sebelum:karam | tamat", "pasir": "misi:cacing & sebelum:cacing", "embun": "laras_pulang"}, "obrol": [
		["", ["Eh, kamu lagi. Betah ya di sini? Atau betah sama penarinya?", "Mau dengar pujian dariku? Dua keping. Kalau mau pendapat jujur, lima keping. Yang jujur lebih laku, lho, soalnya orang penasaran."]],
		["sesudah:penari", ["Bikin lentera itu gampang, cuma butuh kertas sama bambu. Yang susah itu cari orang yang mau repot merawatnya tiap malam.", "Iya, aku membetulkan sumbu pakai tusuk konde. Jangan bilang-bilang penata rambutku, ya. Eh, penata rambutku kan aku sendiri."]],
		["sesudah:arwah", ["Arwah pelaut itu sebenarnya nggak jahat. Mereka cuma nggak tahu kalau perjalanannya udah selesai.", "Semalam aku hitung lagi lenteranya dari jendela. Ada seribu dua ratus enam, semuanya menyala. Harusnya aku tenang, tapi tetap aja nggak bisa tidur."]],
		["sesudah:festival", ["Panggungnya udah kusapu habis festival. Tapi bekas sepatumu di papan ketiga nggak kubersihkan. Biar aja di situ.", "Kamu nggak bakat jadi penari, tapi seenggaknya kamu nggak pernah menginjak kakiku."]],
		["laras_pulang", ["Di sini lenteranya sedikit banget. Baru mulai ngitung, eh, udah habis. Makanya kuhitung dua kali.", "Madam Su menyuruh aku cuci piring tiap habis makan. Katanya biar aku nggak sempat mikir yang sedih-sedih. Lumayan manjur, sih."]],
		["dingin_laras & laras_pulang & sebelum:janji", ["Eh, kamu. Aku cuma mau ambil sapu kok, habis ini langsung pergi. ...Aku tahu kamu masih kesal. Nggak apa-apa, wajar."]],
		["ranu_gugur", ["Kunci dapur dari Elder Ruan selalu kubawa. Padahal dapurnya nggak pernah dikunci. Beliau cuma mau aku punya kunci, kayaknya."]],
		["pasangan:laras", ["Semalam aku kebangun, terus ngecek kamu masih ada apa nggak. Ternyata masih. Ya udah, aku tidur lagi. Jangan diketawain.", {"jika": "lentera_laras", "t": "Waktu festival kamu menulis namaku di lentera, kan? Malam itu juga kukejar sampai ujung kanal, terus kuambil. Masih kusimpan, lho.", "r": "senyum"}]],
		["tamat", [{"jika": "peta:lentera", "isi": ["Lentera buat para arwah udah dipadamkan semua. Yang masih menyala ini buat orang hidup, biar nggak ada yang kecebur kanal. Barusan kuhitung, dan kali ini jumlahnya pas."], "lain": ["Lentera di beranda barusan kuhitung satu-satu, dan kali ini jumlahnya pas."]}, "Sini, duduk. Nggak usah bayar, dan aku nggak lagi menipumu. Aku juga belum terbiasa jadi orang jujur begini."]]]},
	"sumi": {"name": "Captain Meng", "title": "Harbor Master", "art": "npc_sumi", "role": "cerita", "obrol": [
		["", ["Ikat perahumu yang benar, jangan sampai airnya menetes ke atap rumah orang!", "Menjelang subuh nanti air pasang naik dua jengkal lagi. Aku tahu dari kaki kayuku, kalau mau pasang suka ngilu. Kaki yang asli malah tidak terasa apa-apa."]],
		["sesudah:penari", ["Hong Ling minta berapa keping darimu? Cuma segitu? Wah, berarti dia suka sama kamu! Orang lain biasanya diperas habis.", "Mercusuar di timur itu dulu dijaga tiga orang. Sekarang penunggunya tinggal burung, tapi burungnya lebih rajin daripada mereka bertiga."]],
		["sesudah:arwah", ["Mualimku yang topinya miring itu akhirnya bisa pulang juga. Terlambat sebelas tahun, tapi di buku absen tetap kutulis hadir."]],
		["misi:karam & sebelum:karam", ["Bangkai kapalnya di selatan. Ikuti jembatan kayu sampai habis. Kalau rantainya mulai berbunyi, lari ke samping, jangan mundur! Suamiku itu kalau melempar jangkar selalu lurus."]],
		["sesudah:karam", ["Jendela yang menghadap laut itu sekarang kupakai buat jemur ikan. Anginnya bagus. Tahu begitu dari dulu!", "Sekarang tidurku nyenyak sekali. Aku malah agak kesal, kok bisa senyenyak ini padahal suamiku sudah tidak ada.",
			{"jika": "kaki_kepiting", "t": "Kemarin ada kepiting lewat di dermaga pakai kaki kayu jati. Jalannya tegak sekali. Kusapa, dia tidak menoleh. Sombong, mentang-mentang kakinya bagus!"},
			{"jika": "daftar_sumi", "t": "Daftar empat puluh satu nama dari gurun itu sudah sampai. Lenteranya kunyalakan semua. Ternyata tiga nama masih dikenal orang sini, cucunya jualan ikan di pasar!"}]],
		["tamat", ["Malam langit dijahit itu, semua lentera arwah kami padamkan bareng-bareng. Sekota hening. Terus ada yang kecebur kanal, jadi besoknya sebagian kami nyalakan lagi.",
			"Utang dadu si Ruan sudah kucoret. Bunganya juga. Dasar, mau menang saja harus menunggu dia pergi dulu."]]]},
	"lodra": {"name": "Uncle Lu", "title": "Night Noodle Vendor", "art": "npc_lodra", "role": "toko", "obrol": [
		["", ["Mau mi kuah? Ada yang pedas, ada yang sedih.", "Yang sedih itu mi tanpa cabai. Tanpa telur dan daging juga, sih. Biasanya dipesan orang yang uangnya tinggal sedikit."]],
		["sesudah:arwah", ["Kemarin ada arwah pelaut duduk di bangku itu. Dia pesan mi, tapi lupa kalau dia sudah tidak bisa makan. Tetap kubuatkan. Anehnya, waktu kuambil lagi, mangkuknya kosong. Jangan tanya aku kenapa."]],
		["sesudah:festival", ["Waktu malam festival aku jual seratus sebelas mangkuk. Ada satu orang yang tidak sanggup bayar, dia makan sambil menangis. Ya sudah, kuanggap lunas."]],
		["sesudah:karam", ["Di dapur, aturanku cuma satu: api jangan pernah ditinggal. Di pekerjaanku yang dulu aturannya banyak sekali, tapi soal orang yang ditinggalkan tidak pernah dibahas.",
			{"jika": "kuah_dimakan", "t": "Mangkuk di ujung meja itu masih kubuat tiap malam. Bedanya, sekarang siapa saja yang lapar boleh duduk di situ."},
			{"jika": "kuah_ditemani", "t": "Sekarang tiap malam aku makan dulu di sebelah mangkuk itu, baru buka kedai. Kata pembeli kuahku jadi lebih enak. Mungkin karena yang masak tidak lapar."}]],
		["tamat", ["Katanya kamu yang membetulkan langit, ya? Hebat. Kalau sempat, sekalian atapku dong, masih bocor.", "Ayo duduk, malam ini makan mi gratis buat kamu. Tapi cuma malam ini, ya. Aku juga harus belanja."]]]},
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
	"hitungan": {"title": "Lentera Nomor Terakhir", "desc": "Hanyutkan lentera titipan Hong Ling di Lotus Lake, di timur kota, lalu kembali ke Hong Ling.", "type": "tempat", "what": "teratai", "dari": "laras", "buka": "sesudah:penari & sebelum:karam",
		"reward": {"stone": 260, "p_qi": 2, "xp": 700}, "hati": {"laras": 1},
		"tawar": ["Kamu pintar berhitung nggak? Eh, nggak usah dijawab. Orang pintar nggak mungkin mau naik perahu terbang.",
			"Tiap malam aku menghitung lentera di kota ini, hasilnya selalu seribu dua ratus enam. Padahal pembuatnya sumpah-sumpah udah menjual seribu dua ratus tujuh. Kurang satu terus, dan aku yang disalahkan.",
			{"w": "", "t": "Dia mengeluarkan lentera kecil dari lengan bajunya. Lipatannya rapi, tapi bambunya sudah menguning. Sepertinya lentera ini sudah lama disimpan dan sering dibuka."},
			"Tolong hanyutkan lentera ini di Lotus Lake. Ikuti aja jembatan kayu ke arah timur. Biar jumlahnya pas, itu aja kok. Aku kan orangnya rapi.",
			{"w": "kau", "t": "Kenapa nggak kamu hanyutkan sendiri?"},
			{"w": "laras", "t": "Aku ada pertunjukan malam ini.", "r": "biasa"}],
		"say": ["Danaunya di timur, di ujung jembatan kayu. Taruh di airnya pelan-pelan, ya. Dia nggak suka dilempar. Maksudku... lenteranya."],
		"done": [{"w": "", "t": "Kamu bercerita bahwa lenteranya sempat berputar dua kali dan menabrak daun teratai, tapi akhirnya terbawa arus dengan tenang."},
			{"w": "laras", "t": "Berputar dua kali? Ke kiri atau ke kanan?", "r": "kaget"},
			{"w": "kau", "t": "Ke kanan."},
			{"w": "laras", "t": "Ke kanan... Iya. Lentera buatannya memang selalu berputar ke kanan.", "r": "sedih"},
			{"jika": "sesudah:karam", "isi": [{"w": "laras", "t": "Sekarang kamu pasti udah tahu itu lentera siapa. Ah Deng membuatnya sebelum banjir. Dia mau menghanyutkannya sendiri, tapi nggak sempat. Makasih ya, udah mengantarnya sampai ke danau.", "r": "sedih"}],
			"lain": [{"w": "", "t": "Tadi kamu melewati papan pengumuman. Ternyata malam ini tidak ada pertunjukan, kursi penonton saja masih ditumpuk. Hong Ling berbohong."},
			{"pilih": [
				{"t": "Lentera itu sebenarnya punya siapa?", "set": "lentera_ditanya", "isi": [
					{"w": "laras", "t": "Punya pembeli. Orangnya belum datang mengambil.", "r": "senyum"},
					{"w": "laras", "t": "...Udah lama banget dia nggak datang.", "r": "sedih"}]},
				{"t": "Bilang kamu ikut menghitung, dan jumlahnya pas.", "set": "lentera_pas", "hati": {"laras": 1}, "isi": [
					{"w": "laras", "t": "Bohong. Menghitung semuanya itu butuh dua jam, tahu.", "r": "kaget"},
					{"w": "", "t": "Kamu menjawab bahwa memang butuh dua jam, sampai kakimu pegal. Kakimu memang pegal, tapi karena berjalan ke danau."},
					{"w": "laras", "t": "Kamu payah kalau bohong. Tapi bohong yang ini bikin aku senang. Makasih, ya.", "r": "senyum"}]},
				{"t": "Duduk di dekat tumpukan kursi dan temani dia.", "set": "lentera_diam", "hati": {"laras": 1}, "isi": [
					{"w": "", "t": "Hong Ling menurunkan satu kursi, lalu duduk di sebelahmu. Kalian berdua memandangi panggung kosong sampai lilinnya hampir habis."},
					{"w": "laras", "t": "Ini pertunjukan terbaik tahun ini. Nggak ada yang menari, jadi nggak ada yang salah langkah.", "r": "senyum"}]}]}]},
			{"w": "laras", "t": "Besok aku hitung lagi, deh. Siapa tahu jumlahnya udah pas.", "r": "biasa"}]},
	"kaki": {"title": "Kaki Cadangan", "desc": "Kalahkan 7 Reef Crab di pantai sampai kaki kayu cadangan Captain Meng ketemu, lalu kembali kepadanya.", "type": "kill", "what": "kepiting", "goal": 7, "dari": "sumi", "buka": "sesudah:penari",
		"reward": {"stone": 320, "ore": 3, "xp": 800},
		"tawar": ["Hei, kamu yang kakinya masih lengkap! Sini sebentar!",
			"Kaki kayu cadanganku dicuri! Kayu jati, ada ukiran ombaknya, sekrupnya kuningan. Tadi kujemur di tangga dermaga, kutinggal kencing sebentar, eh, hilang.",
			{"w": "kau", "t": "Siapa yang mau mencuri kaki kayu?"},
			"Kepiting! Kakinya sudah sepuluh, masih juga mengambil punyaku. Ada jejaknya di pasir, sembilan titik kecil sama satu bulatan besar.",
			"Pukuli saja kepiting karang satu-satu sampai kakiku ketemu. Mereka ada di semua pantai, kadang di dalam air juga."],
		"say": ["Dengarkan jalannya. Kalau ada kepiting yang bunyinya tok, tok, tok, nah, itu malingnya!", "Yang kupakai sekarang ini kaki buat kerja. Yang dicuri itu kaki bagus, biasanya kupakai kalau hari raya."],
		"done": [{"w": "", "t": "Kepiting ketujuh ternyata memakai kaki kayu itu. Kaki kirinya putus satu, dan kaki kayu itu diikat rapi dengan rumput laut sebagai gantinya. Jalannya jadi lebih tegak daripada kepiting lain."},
			{"w": "sumi", "t": "Oh... jadi begitu. Kakinya memang kurang satu, sama seperti aku."},
			{"w": "", "t": "Meng memutar-mutar kaki kayu itu. Ada bagian ukiran ombak yang sudah halus, bekas sering digosok ibu jari. Ukurannya lebih besar daripada ibu jari Meng."},
			{"w": "sumi", "t": "Ini suamiku yang mengukir, tiga bulan baru jadi. Hasilnya miring, jadi jalanku agak belok ke kiri. Katanya sengaja, soalnya dia selalu jalan di sebelah kiriku."},
			{"pilih": [
				{"t": "Kembalikan kaki kayunya ke Meng.", "set": "kaki_sumi", "isi": [
					{"w": "sumi", "t": "Iya, sini. Biar saja jalanku belok ke kiri lagi. Aku sudah kangen."},
					{"w": "", "t": "Meng langsung memasangnya sambil berdiri, seperti orang mengganti topi. Langkah pertamanya belok ke kiri. Dia pura-pura memeriksa tali perahu di sana supaya kamu tidak melihat wajahnya."}]},
				{"t": "Gimana kalau kaki ini buat kepiting itu saja?", "set": "kaki_kepiting", "isi": [
					{"w": "sumi", "t": "Kamu sudah gila, ya? Ini kayu jati, mahal!"},
					{"w": "", "t": "Meng terdiam cukup lama. Akhirnya dia mencopot satu sekrup kuningan dari kaki kayu itu dan menyimpannya di saku."},
					{"w": "sumi", "t": "Ya sudah, bawa ke pantai, kasihkan ke dia. Kalau rajin diminyaki bisa awet empat puluh tahun. Suamiku kalau tahu pasti tertawa sampai batuk-batuk."}]}]},
			{"w": "sumi", "t": "Nih, upahmu. Awas, jangan cerita ke Uncle Lu! Nanti dia bikin menu baru, namanya Mi Kaki Kepiting."}]},
	"kuah": {"title": "Mangkuk yang Tidak Ditagih", "desc": "Kumpulkan 6 Spirit Dew Grass untuk kuah mi, lalu antarkan ke Uncle Lu.", "type": "collect", "what": "herb", "goal": 6, "dari": "lodra", "buka": "sesudah:arwah",
		"reward": {"stone": 200, "p_heal": 4, "xp": 900},
		"tawar": ["Kuahku malam ini hambar, ya? Kamu tidak bilang apa-apa, tapi kulihat kamu berhenti makan di suapan ketiga.",
			"Aku butuh Spirit Dew Grass, enam ikat. Carinya di rawa bambu atau di hutan bakau utara, tanah di sana masih cukup subur.",
			{"w": "", "t": "Di ujung meja ada satu mangkuk yang sudah disiapkan lengkap dengan sumpitnya. Tidak ada yang duduk di sana."},
			"Mangkuk yang itu tidak dijual. Tolong agak cepat ya, sebelum kuahnya habis menguap."],
		"say": ["Enam ikat ya, pilih yang akarnya masih putih. Kalau akarnya sudah cokelat, kuahnya jadi pahit."],
		"done": [{"w": "", "t": "Uncle Lu merajang rumput itu tanpa melihat. Gerakan pisaunya cepat sekali, terlalu cepat untuk orang yang katanya seumur hidup cuma berjualan mi."},
			{"w": "lodra", "t": "Dulu kerjaku lain. Aku punya rekan, masih muda, makannya banyak sekali. Aku sempat berhenti dari pekerjaan itu. Dia tidak. Dia keburu meninggal."},
			{"w": "lodra", "t": "Makanya tiap malam kubuatkan dia satu mangkuk. Sudah dua belas tahun. Kalau semua mangkuk itu kujual, mungkin aku sudah bisa buka kedai kedua."},
			{"pilih": [
				{"t": "Duduk di bangku kosong itu dan makan mi itu.", "set": "kuah_dimakan", "isi": [
					{"w": "", "t": "Uncle Lu mengangkat sendok sayurnya seperti mau melarang, tapi tidak jadi. Suapan pertama terasa asin. Lama-lama enak juga, dan kamu menghabiskannya."},
					{"w": "lodra", "t": "Habis? Sampai kuah-kuahnya?"},
					{"w": "", "t": "Dia mencuci mangkuk itu lama sekali. Setelah itu, untuk pertama kalinya, mangkuk itu dia tumpuk bersama mangkuk lain."}]},
				{"t": "Taruh sepasang sumpit lagi di sebelah mangkuk itu.", "set": "kuah_ditemani", "isi": [
					{"w": "lodra", "t": "Lho, sumpit itu buat siapa?"},
					{"w": "", "t": "Kamu bilang sumpit itu untuk Uncle Lu sendiri, supaya temannya tidak makan sendirian. Dia memandangi kedua pasang sumpit itu lama sekali. Lalu dia duduk di bangku pembeli dan ikut makan."}]},
				{"t": "Tanya apa pekerjaannya dulu.", "isi": [
					{"w": "lodra", "t": "Mengambil barang milik orang, lalu bilang itu demi kebaikan mereka. Seragamnya bagus, hitam semua. Kalau kotor tidak kelihatan."},
					{"w": "lodra", "t": "Sekarang celemekku putih. Repot sih, sedikit-sedikit harus dicuci. Tapi setidaknya kalau kotor, aku langsung tahu."}]}]},
			{"jika": "misi:festival & sebelum:karam", "isi": [{"w": "lodra", "t": "Hong Ling juga sering pesan dua mangkuk di sini. Yang satu tidak pernah dia sentuh. Aku tidak pernah tanya buat siapa. Kamu juga jangan tanya dulu, ya."}]},
			{"w": "lodra", "t": "Ini, ambil pilnya. Penjualnya mencurigakan, tapi pilnya sudah kucoba sendiri dan memang manjur."}]},
	"papan_nama": {"title": "Papan di Mast Isle", "desc": "Pasang papan nama untuk suami Captain Meng di Mast Isle, makam pelaut di barat laut kota, lalu kembali ke Meng.", "type": "tempat", "what": "makam", "dari": "sumi", "buka": "sesudah:karam",
		"reward": {"stone": 500, "ore": 4, "p_qi": 2, "xp": 1600},
		"tawar": ["Sudah pernah ke Mast Isle, di barat laut? Itu makam pelaut yang tidak pulang. Tiap orang dibuatkan tiang kapal sebagai nisan. Jenazahnya tidak ada, namanya juga hilang di laut.",
			"Suamiku belum punya tiang di sana. Sebelas tahun orang-orang menawari, dan sebelas tahun kujawab dia cuma pulang terlambat.",
			{"w": "", "t": "Meng menyerahkan sepotong papan bekas ambang jendela. Di tengahnya ada bekas hangus berbentuk lingkaran, tempat dia menaruh lentera selama sebelas tahun."},
			"Tolong pasangkan di sana, ya. Aku maunya pergi sendiri, tapi jembatannya panjang, dan kaki kayuku ini suka belok sendiri."],
		"say": ["Mast Isle itu di barat laut. Lewati kanal, terus ikuti jembatan kayu sampai belok. Pasang di tempat yang banyak anginnya, ya. Suamiku gampang gerah."],
		"done": [{"w": "sumi", "t": "Sudah dipasang? Papannya kamu hadapkan ke mana?"},
			{"pilih": [
				{"t": "Ke laut.", "set": "papan_laut", "isi": [
					{"w": "sumi", "t": "Hm. Dia pasti senang. Seumur hidup dia memang lebih sering melihat laut daripada melihat aku."},
					{"w": "sumi", "t": "Tidak apa-apa. Dari awal aku juga sudah tahu, yang kunikahi itu pelaut."}]},
				{"t": "Ke jendela rumahmu.", "set": "papan_jendela", "isi": [
					{"w": "", "t": "Meng membuang muka, lalu sibuk menggulung tali. Padahal tali itu sudah tergulung rapi."},
					{"w": "sumi", "t": "Aduh, nanti dia lihat aku jemur ikan tiap hari. Malu, ah. ...Tapi biarkan saja, jangan diubah."}]}]},
			{"w": "", "t": "Kamu bercerita bahwa tiang-tiang di pulau itu tidak ada namanya. Yang ada cuma ukiran gambar, seperti sepatu, ikan, dan teko."},
			{"w": "sumi", "t": "Memang begitu. Nama kan bisa sama dengan orang lain. Tapi kalau lihat gambar teko, semua orang langsung tahu itu makam pelaut yang cerewetnya minta ampun soal teh."},
			{"w": "kau", "t": "Tapi papan suamimu masih kosong. Aku tidak tahu harus mengukir gambar apa."},
			{"w": "sumi", "t": "Kan sudah ada gambarnya, bodoh. Bekas hangus lentera itu."},
			{"jika": "kaki_sumi", "isi": [{"w": "", "t": "Meng mengantarmu sampai ujung dermaga. Sepanjang jalan langkahnya agak belok ke kiri."}]},
			{"jika": "genggam_laras & !laras_khianat", "isi": [{"w": "sumi", "t": "Oh ya, satu lagi. Kalau suatu hari Hong Ling pergi tanpa pamit, nyalakan satu lentera di jendela buat dia. Tapi setahun saja. Jangan sampai sebelas tahun seperti aku."}]}]},
}
