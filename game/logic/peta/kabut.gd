extends RefCounted
## Lembah Kabut. Format: CERITA.md dan KONTRAK.md bagian "Banyak peta".
const INFO := {
	"nama": "Misty Valley", "judul": "Pedang tidak bertanya", "buka": "misi:kabut", "di_peta": Vector2(330, 84), "gen": "res://world/gen_kabut.gd",
	"lv": [["", 10.0, 4.0], ["misi:gurun", 15.0, 4.0], ["misi:naik", 20.0, 4.0]], "musik": "kabut", "bangun": "Kau akan terbangun di anak tangga kuil",
	"cuaca": {"berawan": "kabut", "badai": "hujan", "salju": "kabut", "debu": "kabut"},
	"air": [Vector3(0.66, 0.84, 0.76), Vector3(0.46, 0.70, 0.66), Vector3(0.31, 0.56, 0.58), Vector3(0.22, 0.43, 0.50), Vector3(0.16, 0.32, 0.42), Vector3(0.12, 0.23, 0.34)],
	"gambar": {"b_aula_bulan": Vector2i(176, 124), "b_gerbang_bulan": Vector2i(96, 76), "b_paviliun": Vector2i(72, 72), "b_bengkel": Vector2i(104, 80), "b_air_terjun": Vector2i(80, 96),
		"b_karst": Vector2i(56, 104), "b_karst_kecil": Vector2i(36, 60), "b_bambu": Vector2i(56, 116), "b_jangkar": Vector2i(56, 64), "b_boneka": Vector2i(26, 34), "b_rak_pedang": Vector2i(36, 32),
		"b_pedang_0": Vector2i(18, 32), "b_pedang_1": Vector2i(18, 32), "b_pedang_2": Vector2i(18, 32), "b_pedang_3": Vector2i(18, 32), "b_pedang_tara": Vector2i(24, 26)},
}
const ITEMS := {
	"benang_kabut": {"name": "Mist Silk", "kind": "bahan", "buy": 0, "sell": 16, "desc": "Sutra laba-laba bambu. Kuat menahan pedang, putus bila dipakai mengikat janji."},
}
const NPCS := {
	"bayu": {"name": "Lin Feng", "title": "First Sword of Moon Sword Sect", "art": "npc_bayu", "role": "cerita", "suka": {"ore": 1}, "ada": {"kabut": "sebelum:ambar", "embun": "sesudah:ambar"}, "obrol": [
		["", ["Punggung lurus. Napas pelan. ...Maaf, kebiasaan.", "Tangga ini seratus delapan anak. Kau melewatkan satu. Semua orang melewatkan yang ketiga puluh."]],
		["sesudah:duel", ["Aku memeriksa caramu menggenggam pedang. Salah. Berhasil, tetapi salah.", "Ada lelucon baru. Belum matang. Datanglah lusa."]],
		["sesudah:makam", ["Semalam aku bermimpi bertanya. Aku terbangun sebelum ada yang menjawab.", "Aku baik-baik saja. Itu kalimat yang biasa dipakai orang, bukan?"]],
		["sesudah:ambar", ["Pulau ini berisik. Katak, hujan, orang tertawa di dapur. Aku tidur nyenyak sekali. Aneh.", "Aku bertanya tiga kali hari ini. Yang ketiga cuma soal letak sendok. Tetap kuhitung."]],
		["tamat", ["Aku menulis surat untuk Ah Yue. Kubaca keras-keras di beranda. Tidak ada jawaban, tetapi tidak apa-apa. Yang penting sudah ditanyakan.", "Kenapa pedang suka pagi hari? ...Karena embun. Jangan tertawa dulu, itu belum selesai. Oh. Sudah selesai."]]]},
	"wulung": {"name": "Master Yun", "title": "Sect Master of Moon Sword Sect", "art": "npc_wulung", "role": "cerita", "obrol": [
		["", ["Tehnya pahit. Duduklah kalau tidak keberatan.", "Dulu aula ini penuh. Sekarang gemanya lebih rajin dari muridnya."]],
		["sesudah:boneka", ["Kudengar delapan boneka sudah berhenti. Kau yang menghentikannya? Hm. Tangan yang rapi.", "Lin Feng belum menemuiku pagi ini. Biasanya ia datang sebelum tehnya mendidih."]],
		["sesudah:wulung", ["Tiga ratus empat belas pedang. Kulap satu per satu. Yang pendek kulap dua kali.", "Tehnya sekarang kuberi gula. Xiao Bao dulu selalu minta gula. Aku selalu bilang itu merusak rasa."]],
		["sesudah:ambar", ["Aku bukan ketua lagi. Ah Qing menyuruhku menyapu halaman. Ia benar, sapuanku buruk.", "Lady Hu datang kemarin. Ia tidak memaafkanku. Ia minum tehnya sampai habis, lalu pulang."]],
		["tamat", ["Aku mengajar anak-anak lagi, dua kali sepekan. Pelajaran pertama: mengacungkan tangan dan bertanya.", "Kemarin ada yang bertanya kenapa langit biru. Aku tidak tahu. Menyenangkan sekali, tidak tahu."]]]},
	"suri": {"name": "Ah Qing", "title": "Loudmouth Disciple", "art": "npc_suri", "role": "toko", "obrol": [
		["", ["Tahu tidak? Tentu tidak. Makanya kutanya!", "Toko sekte, buka setiap hari, tutup kalau Master lewat. Jangan bilang ini toko."]],
		["sesudah:duel", ["Tiketnya habis terjual! Tiga lembar. Dua di antaranya kubeli sendiri supaya kelihatan ramai.", "Senior Lin sekarang tersenyum kalau dia kira tidak ada yang melihat. Aku melihat. Aku selalu melihat."]],
		["sesudah:makam", ["Semua orang bicara pelan sekarang. Aku mencoba juga. Ini. Suara. Pelanku. ...Tenggorokanku sakit.", "Ah Yue dulu tidur di ranjang sebelahku. Dia mendengkur. Aku tidak pernah bilang siapa-siapa sampai sekarang."]],
		["sesudah:ambar", ["Aku wakil ketua! Sementara! Aku sudah membuat dua puluh peraturan, dan sembilan belas di antaranya tentang makan siang.", "Senior Lin mengirim surat. Isinya satu lelucon dan satu pertanyaan. Leluconnya jelek. Pertanyaannya bagus."]],
		["tamat", ["Murid barunya empat belas! Tangganya penuh! Aku harus menjual tiket untuk menaiki tangga!", "Kalau kau capek menyelamatkan dunia, di sini ada bakpao. Dingin, tetapi banyak."]]]},
}
const ENEMIES := {
	"boneka": {"name": "Sword Puppet", "xp": 1.9}, "laba": {"name": "Bamboo Spider", "xp": 1.5}, "rubah_kabut": {"name": "Mist Fox", "xp": 1.6},
	"bayu_duel": {"name": "Lin Feng, First Sword", "xp": 8.0, "boss": true, "syarat": "misi:duel & sebelum:duel", "sekali": true, "lv": 12},
	"ambar": {"name": "Lady Hu, Nine-Tailed Fox", "xp": 18.0, "boss": true, "syarat": "misi:ambar", "sekali": true, "lv": 13},
}
const K := {
	"boneka": {"laku": "rogue", "skrip": "res://actors/musuh/boneka.gd", "hp": 2.2, "dmg": 1.1, "spd": 62.0, "sight": 150.0, "mass": 1.6, "poise": 0.3,
		"res": {"api": 1.4, "phys": 0.9, "petir": 0.8, "es": 0.9}, "stones": 6, "core": 0.12},
	"laba": {"laku": "snake", "skrip": "res://actors/musuh/laba.gd", "hp": 1.3, "dmg": 0.95, "spd": 78.0, "sight": 160.0, "r": 9.0, "wade": 0.6, "poise": 0.15,
		"res": {"api": 1.4, "es": 1.1}, "scale": 0.0, "core": 0.14, "jatuh": {"benang_kabut": 0.6}},
	"rubah_kabut": {"laku": "fox", "hp": 1.35, "dmg": 0.9, "spd": 98.0, "res": {"petir": 1.2, "es": 0.7, "angin": 1.2}},
	"bayu_duel": {"laku": "rogue", "skrip": "res://actors/musuh/bayu_duel.gd", "hp": 70.0, "dmg": 1.7, "spd": 92.0, "sight": 200.0, "r": 9.0, "mass": 4.0, "poise": 9.0, "stones": 60, "core": 3.0},
	"ambar": {"laku": "fox", "skrip": "res://actors/musuh/ambar.gd", "tex": Vector2i(96, 64), "hp": 66.0, "dmg": 1.55, "spd": 96.0, "sight": 210.0, "r": 16.0, "mass": 8.0, "wade": 1.2, "poise": 9.0,
		"res": {"api": 0.6, "es": 1.15, "petir": 0.9}, "stones": 120, "core": 5.0},
}
## Kunci = World.G: 0 pasir, 1 rumput, 2 hutan, 4 batu, 8 hangus, 11 hamparan bambu.
const SPAWN := {
	0: {"laba": 1, "rubah_kabut": 1}, 1: {"rubah_kabut": 4, "boneka": 2, "laba": 1}, 2: {"laba": 4, "rubah_kabut": 3, "boneka": 1},
	4: {"boneka": 3, "rubah_kabut": 1}, 8: {"laba": 1}, 11: {"boneka": 4, "laba": 4, "rubah_kabut": 2},
}
const SIDE := {
	"jemuran": {"title": "Jemuran Sekte", "desc": "Kalahkan 6 Bamboo Spider yang mencuri jemuran sekte.", "type": "kill", "what": "laba", "goal": 6, "dari": "suri", "buka": "sesudah:kabut",
		"reward": {"stone": 500, "p_heal": 2, "xp": 1500},
		"tawar": ["Kau! Penyok! Aku butuh orang yang tidak takut laba-laba dan tidak takut celana.",
			"Hari ini giliranku mencuci. Kujemur di antara dua bambu. Waktu kutinggal makan, jemurannya jalan sendiri ke hutan.",
			{"w": "kau", "t": "Jalan sendiri?"},
			"Digotong laba-laba! Enam ekor, sebesar meja! Sekarang satu sekte memakai baju tidur dan pura-pura itu seragam musim gugur."],
		"say": ["Enam ekor. Kalau ada kain yang bergerak di hutan, itu bukan hantu. Itu kaus kaki."],
		"done": [{"w": "", "t": "Kau menurunkan segulung kain bersarang benang. Ah Qing menghitungnya di lantai, lalu berhenti pada satu helai."},
			"Tujuh jubah, sebelas kaus kaki, satu sabuk Master... Hei. Ini kecil sekali. Siapa yang masih menyimpan baju sekecil ini?",
			{"w": "", "t": "Rompi anak-anak, biru, bekas jahitan di dua siku. Ah Qing berhenti bicara selama tiga tarikan napas. Itu rekor."},
			"Punya Ah Yue. Senior Lin mencucinya setiap tahun. Dia selipkan di tumpukan paling bawah supaya aku tidak melihat.",
			{"pilih": [
				{"t": "Lipat, taruh lagi paling bawah.", "isi": ["Iya. Dan aku tidak melihat apa-apa. Aku, Ah Qing, tidak melihat apa-apa. Kau tahu betapa beratnya kalimat itu?"]},
				{"t": "Jemur di depan kamarnya, supaya kering benar.", "hati": {"bayu": 1}, "isi": [{"w": "", "t": "Sorenya rompi itu berayun di depan kamar Lin Feng, sendirian, kena matahari. Tidak ada yang bertanya siapa yang menjemurnya. Ada yang meninggalkan sebutir permen di sakunya."}]}]},
			"Bayaranmu. Dan ini diskon. Diskonnya bohong, tapi niatku baik."]},
	"hitung_bambu": {"title": "Cara Menghitung Bambu", "desc": "Cari bambu bertanda milik Ah Yue di Giant Bamboo Grove, barat laut lembah.", "type": "tempat", "what": "rumpun", "dari": "bayu", "buka": "sesudah:duel",
		"reward": {"stone": 450, "p_qi": 3, "xp": 1800}, "hati": {"bayu": 1},
		"tawar": ["Kau mengenal rumpun bambu raksasa di barat laut lembah? Aku... perlu seseorang menghitungnya.",
			{"w": "kau", "t": "Menghitung bambu?"},
			"Itu alasan resminya.",
			{"w": "", "t": "Ia melihat ke kiri, ke kanan, lalu ke sarung pedangnya, seolah jawabannya tertulis di sana."},
			"Adikku pernah menggores tinggi badannya di salah satu batang. Tujuh tahun aku tidak ke sana. Bambu tumbuh cepat. Goresannya pasti sudah jauh di atas kepala, dan aku tidak ingin melihatnya setinggi itu. Tolong lihatkan untukku."],
		"say": ["Batangnya paling tua, miring sedikit ke timur. Ia memilihnya karena, katanya, bambu itu kelihatan malas."],
		"done": [{"w": "kau", "t": "Goresannya masih ada. Setinggi ini."},
			{"w": "", "t": "Kau menunjuk dadamu. Lin Feng menatap tanganmu lama sekali."},
			{"r": "kaget", "w": "bayu", "t": "Setinggi itu? Tidak lebih?"},
			{"w": "kau", "t": "Bambu tua tidak bertambah tinggi. Yang tumbuh cuma tunas barunya."},
			"Tujuh tahun aku takut pada tinggi sebatang bambu. Dan ia menunggu di tempat yang sama.",
			{"pilih": [
				{"t": "Ada goresan kedua, lebih tinggi. Namamu.", "hati": {"bayu": 1}, "isi": [{"r": "senyum", "w": "bayu", "t": "Ia bilang aku curang karena berjinjit. Aku memang berjinjit. Aku belum pernah mengakuinya pada siapa pun."}]},
				{"t": "Lain kali kita ke sana berdua.", "hati": {"bayu": 1}, "set": "bambu_berdua", "isi": [{"r": "senyum", "w": "bayu", "t": "Baik. Kau bawa bekal, aku bawa pisau kecil. Tinggimu juga harus dicatat. Itu peraturan. Baru kubuat."}]},
				{"t": "Dua ratus tiga belas batang, kalau ada yang tanya.", "isi": [{"r": "kaget", "w": "bayu", "t": "Kau benar-benar menghitungnya? ...Dua ratus empat belas. Kau melewatkan yang malas."}]}]},
			"Terima kasih. Laporan resmiku: bambunya lengkap."]},
	"pipit": {"title": "Boneka Nomor Tujuh", "desc": "Cari Xiao Que di bengkel boneka lama, di timur lembah.", "type": "tempat", "what": "bengkel", "dari": "suri", "buka": "sesudah:boneka",
		"reward": {"ore": 6, "stone": 600, "xp": 2400},
		"tawar": ["Delapan boneka. Kau menghentikan delapan. Aku memeriksa dadanya satu-satu. Tidak ada nomor tujuh.",
			"Xiao Que itu yang dulu mengajariku kuda-kuda. Aku jatuh, dia berhenti. Aku bangun, dia mulai lagi. Tidak pernah mengeluh. Aku mengeluh untuk kami berdua.",
			{"w": "", "t": "Untuk pertama kalinya, Ah Qing mengecilkan suaranya."},
			"Di timur ada bengkel tempat mereka dibuat. Kalau dia pulang, dia pulang ke sana. Aku tidak berani lihat sendiri. Kau saja. Kau sudah sering lihat hal seram."],
		"say": ["Bengkel lama, di timur, atapnya bolong. Kalau Xiao Que menyerang, jatuh saja. Dia pasti berhenti."],
		"done": [{"w": "kau", "t": "Ia di sana. Duduk di bangku kerja. Pedangnya sudah ia lepas sendiri."},
			"Sendiri? Boneka tidak bisa melepas... Perintahnya kan 'jangan biarkan siapa pun mendekat'.",
			{"w": "", "t": "Kau meletakkan secarik kayu di tangan Ah Qing: pelat perintah nomor tujuh. Perintah Yun dicoret goresan bilah. Di bawahnya, dengan tulisan anak-anak: KALAU AH QING JATUH, BERHENTI."},
			{"r": "sedih", "w": "suri", "t": "Aku menulis itu waktu umur delapan. Aku berdiri di atas ember supaya sampai. Dia... dia memilih yang itu?"},
			{"pilih": [
				{"t": "Bawa ia pulang. Tangga butuh penjaga.", "set": "pipit_pulang", "isi": ["Penjaga tangga! Dengan syal! Dan kalau ada tamu jatuh di anak tangga ketiga puluh, dia berhenti dan menunggu. Itu lebih sopan dari Senior Lin."]},
				{"t": "Biarkan ia beristirahat di sana.", "set": "pipit_istirahat", "isi": [{"w": "", "t": "Ah Qing mengangguk, terlalu cepat."}, "Iya. Dia sudah lama berdiri. Aku akan ke sana tiap pekan. Aku yang bicara, dia yang mendengar. Dari dulu juga begitu."]}]},
			"Ini, bijih dari laci gurunya guruku. Jangan bilang aku menangis. Kalau kau bilang, aku menyangkal, dan suaraku lebih keras."]},
	"tali_gagang": {"title": "Tali di Gagang", "desc": "Kumpulkan 5 Mist Silk dari Bamboo Spider untuk Master Yun.", "type": "collect", "what": "benang_kabut", "goal": 5, "dari": "wulung", "buka": "sesudah:wulung",
		"reward": {"stone": 900, "p_qi": 3, "p_heal": 3, "xp": 3000},
		"tawar": ["Duduk. Tidak usah minum tehnya, aku tahu rasanya.",
			"Tali gagang di Sword Tomb sudah lapuk. Kalau angin besar, pelindung tangannya bergoyang, dan bunyinya seperti gigi gemeletuk. Mereka sudah cukup kedinginan.",
			{"w": "", "t": "Jari-jarinya penuh luka kecil. Ia sudah mencoba dengan rami, dan rami tidak mau menurut."},
			"Benang laba-laba bambu tidak lapuk. Lima gulung cukup. Aku bisa mengambilnya sendiri, tetapi lututku punya pendapat lain."],
		"say": ["Lima gulung. Laba-labanya senang di hutan bambu. Jangan terburu-buru, yang di sana tidak ke mana-mana."],
		"done": [{"w": "", "t": "Kalian bekerja sampai lampu dinyalakan. Ia mengikat, kau memegangi. Tidak ada pedang yang ia lewati, dan ia tahu semua namanya."},
			"Cukup untuk semuanya. Sisa satu ikatan.",
			{"w": "", "t": "Ia mengeluarkan pedang kayu sepanjang lengan. Gagangnya digigiti. Mainan anak umur enam tahun."},
			{"jika": "wulung_mengaku", "isi": ["Sejak aku mengaku di halaman, tidak ada yang mau memandangku. Lalu kemarin seorang murid menaruh lilin di dekat Xiao Bao. Aku tidak tahu siapa."],
				"lain": ["Aku belum pernah membawanya ke luar kamar. Kupikir kalau tidak ada yang melihat, tidak ada yang bertanya."]},
			"Makam ini untuk murid yang gugur. Xiao Bao bukan murid. Ia bahkan belum bisa memakai sepatu dengan benar. Menurutmu ia boleh berdiri di sana?",
			{"pilih": [
				{"t": "Boleh. Di sebelah Ah Yue.", "set": "galuh_makam", "hati": {"bayu": 1}, "isi": [{"w": "", "t": "Ia menancapkannya di sebelah pedang yang pendek. Dua pedang kecil di antara ratusan pedang besar. Angin lewat, dan yang kayu tidak berbunyi, cuma ikut bergoyang."}, "Ah Yue suka mengatur anak kecil. Xiao Bao suka diatur. Kurasa mereka akan cocok."]},
				{"t": "Simpan di aula, dekat tehmu.", "set": "galuh_aula", "isi": ["Di dekat gula. Ya. Ia pasti memilih dekat gula.", {"w": "", "t": "Sejak hari itu ada dua cangkir di meja Moon Hall. Yang satu selalu manis."}]},
				{"t": "Itu bukan hakku untuk menjawab.", "isi": ["Jawaban yang jujur. Akan kutanyakan pada Lin Feng. Aku sedang belajar bertanya pada orang yang tepat."]}]},
			"Pergilah. Lututku dan aku akan duduk di sini sebentar lagi."]},
}
