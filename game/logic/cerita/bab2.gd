extends RefCounted
## Bab 2: Kota yang Tidak Memadamkan Lentera. Format: CERITA.md.
const JUDUL := "Kota yang Tidak Memadamkan Lentera"
const QUESTS := [
	{"id": "berlayar", "title": "Dua Hari ke Barat Daya", "desc": "Naik Cloud Boat di dekat gerbang sekte (E), lalu pergi ke Thousand Lantern Harbor.", "type": "go", "what": "lentera", "npc": "", "peta": "lentera",
		"reward": {"stone": 100, "xp": 300},
		"say": {
			"tetua": ["Pergilah sebelum aku berubah pikiran dan ikut. Lututku sudah berkemas."],
			"alkemis": ["Pil pemulih, pil Qi, kaus kaki kering. Urut dari yang paling penting: kaus kaki."],
			"pedagang": ["Kemudinya di belakang. Remnya... kita sebut saja 'mendarat'."],
			"kitab": ["Bawakan aku cerita. Dan kalau ada, buku yang belum pernah basah."]},
		"done": [
			{"w": "", "t": "Kota itu muncul sebelum daratannya. Ribuan titik kuning, di jendela, di tiang perahu, di air. Siang bolong, dan tak satu pun dipadamkan."},
			{"w": "sumi", "t": "Hei! Kau yang di perahu melayang! Tambat yang benar, jangan menetes di atap orang!"},
			{"w": "sumi", "t": "Morning Dew Isle? Sekte Ruan masih berdiri? Dia berutang padaku empat puluh keping dari permainan dadu. Tahun berapa sekarang? Berarti seratus dua puluh."},
			{"w": "kau", "t": "Aku mencari orang berjubah hitam. Mereka membawa resep milik kami."},
			{"w": "sumi", "t": "Void Robes. Semua orang di sini pernah melihat mereka. Semua orang di sini akan bilang tidak. Kalau mau jawaban, tanya Hong Ling, penari di panggung lentera. Kalau mau jawaban yang benar, tanya dua kali."}]},
	{"id": "penari", "title": "Tanya Dua Kali", "desc": "Temui Hong Ling, penari lentera, di dekat panggung.", "type": "talk", "npc": "laras", "peta": "lentera",
		"reward": {"stone": 150, "xp": 350},
		"done": [
			{"w": "", "t": "Ia sedang membetulkan sumbu lentera dengan tusuk konde, tanpa menoleh."},
			{"w": "laras", "t": "Kau berdiri seperti orang yang mau bertanya, dan berpakaian seperti orang yang tidak punya uang untuk jawabannya.", "r": "senyum"},
			{"pilih": [
				{"t": "Kudengar kau harus ditanya dua kali.", "hati": {"laras": 1}, "isi": [{"w": "laras", "t": "Meng! Perempuan itu merusak daganganku. Baik, kau dapat satu jawaban gratis: tidak.", "r": "kaget"}, {"w": "laras", "t": "Sekarang tanya yang kedua."}]},
				{"t": "Lenteranya miring.", "hati": {"laras": 1}, "isi": [{"w": "laras", "t": "Yang miring kotanya. Lenteranya satu-satunya yang lurus.", "r": "senyum"}]},
				{"t": "Di mana Void Robes?", "isi": [{"w": "laras", "t": "Tidak basa-basi. Kau pasti anak pulau. Di pulau orang terlalu sedikit untuk dibohongi."}]}]},
			{"w": "laras", "t": "Mereka lewat tiga malam lalu. Kapalnya kapal Drowned Captain. Yang aneh: kapal itu sudah tenggelam sebelas tahun."},
			{"w": "laras", "t": "Sejak nadi di bawah muara tercemar, arwah pelaut tidak bisa pulang. Mereka melihat cahaya kota, berjalan ke sini, lalu lupa untuk apa. Itu sebabnya lentera tidak pernah dipadamkan. Kalau gelap, mereka panik."},
			{"w": "laras", "t": "Antar dulu yang di tepi kanal, delapan arwah saja. Setelah itu orang kota akan mulai ingat apa saja yang tadi mereka bilang tidak ingat.", "r": "biasa"},
			{"set": "kenal_laras"}]},
	{"id": "arwah", "title": "Yang Lupa Jalan Pulang", "desc": "Bebaskan 8 Sailor Wraith di tepi kanal dan rawa.", "type": "kill", "what": "arwah", "goal": 8, "npc": "laras", "peta": "lentera",
		"reward": {"stone": 350, "p_heal": 2, "xp": 700},
		"say": {"laras": ["Jangan kasihan. Atau kasihanlah, tetapi sambil bergerak."], "sumi": ["Yang bertopi miring itu dulu mualimku. Kalau ketemu, bilang gajinya sudah kubayarkan ke istrinya."]},
		"done": [
			{"w": "laras", "t": "Lampu di dermaga timur berhenti berkedip. Kau tahu artinya? Seseorang akhirnya sampai di rumah.", "r": "senyum"},
			{"w": "", "t": "Ia menghitung lentera di seberang kanal dengan telunjuk. Bibirnya berhenti di satu angka, lalu mulai lagi dari awal."},
			{"w": "laras", "t": "Kebiasaan. Adikku yang mengajari. Dia selalu salah satu."},
			{"pilih": [
				{"t": "Di mana adikmu?", "isi": [{"w": "laras", "t": "Di luar kota.", "r": "sedih"}, {"w": "", "t": "Kau ingat nasihat Meng. Kau tidak bertanya dua kali. Ia tampak berterima kasih untuk itu."}]},
				{"t": "Berapa jumlahnya malam ini?", "hati": {"laras": 1}, "isi": [{"w": "laras", "t": "Seribu dua ratus enam. Atau tujuh. Dia pasti bilang tujuh.", "r": "senyum"}]}]},
			{"w": "laras", "t": "Malam ini Festival Hanyut. Kita melepas lentera untuk yang belum pulang. Lentera panggung kehabisan minyak suluh, dan minyaknya dimakan Wild Lantern di rawa bambu air. Ambilkan enam botol, dan aku akan bertanya pada orang yang tidak mau ditanya."}]},
	{"id": "suluh", "title": "Minyak untuk Seribu Lampu", "desc": "Rebut 6 Torch Oil dari Wild Lantern, lalu antarkan pada Hong Ling.", "type": "collect", "what": "suluh", "goal": 6, "npc": "laras", "peta": "lentera",
		"reward": {"stone": 400, "p_qi": 3, "xp": 900},
		"say": {"laras": ["Wild Lantern itu lampu yang terlalu lama ditinggal menyala. Kesepian membuat apa saja bisa menggigit."], "sumi": ["Minyak suluh? Dulu harganya seketip. Sekarang harganya jarimu."]},
		"done": [
			{"w": "laras", "t": "Enam. Dan jarimu masih sepuluh. Aku kalah taruhan dengan Meng.", "r": "kaget"},
			{"w": "laras", "t": "Nanti malam, di ujung panggung. Pakai baju yang tidak bau rawa. Ini bukan undangan. Ini... informasi yang disampaikan dengan ramah.", "r": "senyum"}]},
	{"id": "festival", "title": "Festival Hanyut", "desc": "Datangi ujung panggung lentera.", "type": "tempat", "what": "panggung", "npc": "", "peta": "lentera",
		"reward": {"stone": 200, "xp": 900},
		"say": {"laras": ["Ujung panggung. Yang di atas air. Aku menyusul, aku harus kelihatan sibuk dulu."], "sumi": ["Festival! Satu malam dalam setahun orang kota ini menangis bersama-sama dan menyebutnya pesta."]},
		"done": [
			{"jam": 0.86}, {"gambar": "cg_festival"}, {"musik": "romansa"},
			{"w": "", "t": "Kota memadamkan suaranya, bukan lampunya. Lentera kertas turun ke air satu per satu, dan kanal berubah jadi langit yang mengalir."},
			{"w": "laras", "t": "Tulis nama di kertasnya. Orang yang kau tunggu, atau yang kau lepas. Orang sering keliru mana yang mana."},
			{"pilih": [
				{"t": "Tulis: Master Shen.", "set": "lentera_tirta", "isi": [{"w": "laras", "t": "Kau menunggu orang yang belum pernah kautemui. Itu manis, dan agak gila.", "r": "senyum"}]},
				{"t": "Tulis namanya sendiri: Hong Ling.", "hati": {"laras": 2}, "set": "lentera_laras", "isi": [{"w": "laras", "t": "Itu... aku berdiri di sini. Kau tidak perlu...", "r": "kaget"}, {"w": "", "t": "Untuk pertama kalinya hari itu, ia tidak punya kalimat berikutnya."}]},
				{"t": "Biarkan kosong.", "hati": {"laras": 1}, "isi": [{"w": "laras", "t": "Lentera kosong hanyut paling jauh. Kata adikku.", "r": "biasa"}]}]},
			{"w": "", "t": "Hong Ling melepas lenteranya paling akhir. Kau sempat membaca satu kata di kertasnya sebelum air membawanya: 'sebentar'."},
			{"w": "laras", "t": "Kau tahu yang tidak kusukai dari malam ini? Lenteranya selalu lebih indah kalau sudah jauh."},
			{"pilih": [
				{"t": "Genggam tangannya.", "hati": {"laras": 2}, "set": "genggam_laras", "isi": [{"w": "", "t": "Tangannya dingin dan berbau minyak suluh. Ia tidak menariknya. Ia juga tidak menoleh, tetapi telinganya merah."}]},
				{"t": "Diam bersamanya.", "hati": {"laras": 1}, "isi": [{"w": "", "t": "Kalian diam sampai lentera terakhir lewat di bawah jembatan. Diam yang bagus. Tidak ada yang perlu dibetulkan."}]}]},
			{"gambar": ""}, {"musik": ""},
			{"w": "", "t": "Satu lentera kembali melawan arus dan menabrak kakimu. Di dalamnya bukan lilin, melainkan cermin tembaga sebesar telapak tangan. Permukaannya berembun dari dalam."},
			{"gambar": "cg_cermin"},
			{"w": "kirana", "t": "Halo? Apakah ini berfungsi? Aku melihat... dagu. Apakah kau dagu?"},
			{"pilih": [
				{"t": "Aku orang. Kau siapa?", "hati": {"kirana": 1}, "isi": [{"w": "kirana", "t": "Aku juga orang, kurasa. Sudah lama aku tidak memeriksanya. Namaku Bai Xue. Di sini putih semua."}]},
				{"t": "Ya. Aku dagu.", "hati": {"kirana": 2}, "isi": [{"w": "kirana", "t": "Senang berkenalan, Dagu. Kau dagu pertama yang ramah padaku.", "r": "senyum"}]}]},
			{"w": "kirana", "t": "Aku tidak bisa lama, embunnya menutup. Tolong jangan buang cerminnya. Kau orang pertama yang menjawab dalam... aku tidak bisa menghitungnya. Jarinya membeku."},
			{"gambar": ""}, {"set": "punya_cermin"},
			{"w": "laras", "t": "Kau bicara dengan cermin?"},
			{"w": "laras", "t": "...Tidak usah dijelaskan. Dengar, aku dapat jawabannya. Kapal Karam merapat di bangkai kapal selatan muara, malam-malam begini. Orang yang memimpinnya masih mengira ia hidup. Resepmu ada di peti di geladaknya."}]},
	{"id": "karam", "title": "Nakhoda yang Tidak Tahu Ia Tenggelam", "desc": "Hadapi Drowned Captain di bangkai kapalnya.", "type": "kill", "what": "karam", "goal": 1, "npc": "laras", "peta": "lentera",
		"reward": {"stone": 900, "core": 3, "xp": 1500},
		"say": {"laras": ["Jangan bilang padanya kalau dia sudah mati. Orang tidak suka diberi tahu.", "Kalau dia memutar jangkarnya, jangan di dekatnya. Itu nasihat umum, sebenarnya."],
			"sumi": ["Karam itu suamiku. Kenapa kaget? Sebelas tahun aku menyalakan lentera di jendela yang menghadap laut. Sudah waktunya dia berhenti berlayar. Tolong."]},
		"done": [
			{"w": "", "t": "Di dalam peti: resep Golden Core Pill, tulisan tangan yang bulat dan sabar. Di bawahnya, buku muatan kapal. Setiap baris berbunyi sama: 'satu nadi, dikirim ke atas'."},
			{"w": "sumi", "t": "Dia menoleh ke jendelaku sebelum hilang. Aku melihatnya. Dasar tua bangka, sebelas tahun cuma untuk menoleh."},
			{"w": "sumi", "t": "Malam ini jendela itu kupadamkan. Tidurku pasti nyenyak. Atau tidak. Sudahlah."},
			{"w": "laras", "t": "Cap di buku muatan ini. Bulan sabit dan pedang. Aku kenal, itu cap Moon Sword Sect di Misty Valley. Orang-orang paling jujur di sembilan nadi, dan itu yang membuatku khawatir."},
			{"pilih": [
				{"t": "Ikutlah denganku.", "hati": {"laras": 1}, "isi": [{"w": "laras", "t": "Sebentar lagi. Ada yang harus kuselesaikan. Aku selalu bilang begitu, dan kadang-kadang itu benar.", "r": "sedih"}]},
				{"t": "Terima kasih, Hong Ling.", "isi": [{"w": "laras", "t": "Jangan. Terima kasih itu berat dibawa pulang.", "r": "sedih"}]}]},
			{"w": "laras", "t": "Pulanglah dulu, racik pilmu. Misty Valley tidak menerima orang yang perutnya tidak bersinar.", "r": "senyum"}, {"set": "teman_laras"}]},
	{"id": "inti", "title": "Matahari Kecil di Perut", "desc": "Racik Golden Core Pill lalu terobos ke Golden Core.", "type": "stage", "what": "", "goal": 12, "npc": "kitab",
		"reward": {"stone": 700, "p_heal": 4, "p_qi": 4, "xp": 1200},
		"say": {
			"tetua": ["Lima sambaran kali ini. Setelah yang ketiga, langit biasanya mulai sungguh-sungguh."],
			"alkemis": ["Clear Jade Lotus, Ember Flower, Beast Core. Dingin, panas, dan nyawa. Aduk searah jarum jam."],
			"pedagang": ["Ember Flower segar! Jangan tanya kenapa gerobaknya gosong."],
			"kitab": ["Kutemukan sobekan halaman harian itu. Kau tidak akan suka isinya. Selesaikan dulu inti emasmu, kau akan butuh perut yang kuat."]},
		"done": ["Perutmu bersinar. Itu... boleh kucatat? Terima kasih.",
			"Ini halaman harian yang disobek itu: 'Bila aku mati, segel lepas perlahan. Naga akan tenggelam dalam sakitnya, dan pulau ini bersamanya. Liontin membukanya, tetapi butuh api yang tak padam dan es yang tak cair.'",
			"Di pinggirnya, tulisan kecil: 'Tanyakan pada Yun kenapa nadinya berhenti berdenyut.' Yun itu ketua Moon Sword Sect. Cap di buku muatanmu.",
			{"w": "tetua", "t": "Yun orang lurus. Terlalu lurus. Pohon yang tidak bisa bengkok biasanya patah. Pergilah ke Misty Valley, dan ketuk pintunya dengan sopan. Mereka punya banyak pedang."}]},
]
