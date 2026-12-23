extends RefCounted
## Lembah Kabut. Format: CERITA.md dan KONTRAK.md bagian "Banyak peta".
const INFO := {
	"nama": "Misty Valley", "judul": "Pedang tidak bertanya", "buka": "misi:kabut", "di_peta": Vector2(330, 84), "gen": "res://world/gen_kabut.gd",
	"lv": [["", 10.0, 4.0], ["misi:gurun", 15.0, 4.0], ["misi:naik", 20.0, 4.0]], "musik": "kabut", "bangun": "Kamu akan terbangun di anak tangga kuil",
	"cuaca": {"berawan": "kabut", "badai": "hujan", "salju": "kabut", "debu": "kabut"},
	"air": [Vector3(0.66, 0.84, 0.76), Vector3(0.46, 0.70, 0.66), Vector3(0.31, 0.56, 0.58), Vector3(0.22, 0.43, 0.50), Vector3(0.16, 0.32, 0.42), Vector3(0.12, 0.23, 0.34)],
	"gambar": {"b_aula_bulan": Vector2i(176, 124), "b_gerbang_bulan": Vector2i(96, 76), "b_paviliun": Vector2i(72, 72), "b_bengkel": Vector2i(104, 80), "b_air_terjun": Vector2i(80, 96),
		"b_karst": Vector2i(56, 104), "b_karst_kecil": Vector2i(36, 60), "b_bambu": Vector2i(56, 116), "b_jangkar": Vector2i(56, 64), "b_boneka": Vector2i(26, 34), "b_rak_pedang": Vector2i(36, 32),
		"b_pedang_0": Vector2i(18, 32), "b_pedang_1": Vector2i(18, 32), "b_pedang_2": Vector2i(18, 32), "b_pedang_3": Vector2i(18, 32), "b_pedang_tara": Vector2i(24, 26)},
}
const ITEMS := {
	"benang_kabut": {"name": "Mist Silk", "kind": "bahan", "buy": 0, "sell": 16, "desc": "Benang sutra dari Bamboo Spider. Tidak gampang lapuk dan kuat sekali, cocok untuk tali gagang pedang."},
}
const NPCS := {
	"bayu": {"name": "Lin Feng", "title": "First Sword of Moon Sword Sect", "art": "npc_bayu", "role": "cerita", "suka": {"ore": 1}, "ada": {"kabut": "sebelum:ambar", "embun": "sesudah:ambar"}, "obrol": [
		["", ["Punggungnya tegak, napasnya pelan-pelan. ...Maaf, kebiasaan. Aku sering melatih murid baru.", "Anak tangga di sini ada seratus delapan. Tadi kamu melompati satu, yang ketiga puluh. Tidak apa-apa, semua orang juga begitu."]],
		["sesudah:duel", ["Aku memperhatikan caramu memegang pedang. Sebenarnya salah, tapi kok bisa menang, ya? Aku masih memikirkannya.", "Aku punya lelucon baru, tapi belum siap diceritakan. Datang lagi lusa, ya. Kulatih dulu."]],
		["sesudah:makam", ["Semalam aku mimpi bertanya pada Master soal Ah Yue. Tapi aku keburu bangun sebelum beliau menjawab.", "Aku baik-baik saja. ...Orang yang sedang tidak baik-baik saja biasanya juga bilang begitu, ya?"]],
		["sesudah:ambar", ["Pulau ini ramai sekali. Ada suara katak, hujan, orang tertawa di dapur. Anehnya, tidurku malah nyenyak.", "Hari ini aku sudah bertanya tiga kali. Yang ketiga cuma tanya sendok disimpan di mana, tapi tetap kuhitung."]],
		["tamat", ["Aku menulis surat untuk Ah Yue, lalu kubacakan di beranda. Memang tidak ada yang menjawab, tapi aku lega. Semua yang ingin kutanyakan sudah kutanyakan.", "Kenapa pedang tidak pernah diajak rapat? ...Karena suka memotong pembicaraan. Jangan tertawa dulu, belum selesai. Oh, ternyata sudah."]]]},
	"wulung": {"name": "Master Yun", "title": "Sect Master of Moon Sword Sect", "art": "npc_wulung", "role": "cerita", "obrol": [
		["", ["Silakan duduk kalau mau. Tehnya pahit, jadi jangan kaget.", "Dulu aula ini penuh murid. Sekarang sepi, sampai suara langkahku sendiri menggema."]],
		["sesudah:boneka", ["Kudengar delapan boneka penjaga sudah berhenti. Kamu yang mengalahkannya, ya? Hm. Kemampuanmu boleh juga.", "Lin Feng belum menemuiku pagi ini. Biasanya dia sudah datang sebelum air tehnya mendidih. Ada apa, ya?"]],
		["sesudah:wulung", ["Di Sword Tomb ada tiga ratus empat belas pedang. Kulap satu per satu setiap hari. Pedang Ah Yue kulap dua kali.", "Tehku sekarang pakai gula. Dulu Xiao Bao selalu minta gula, tapi kularang terus, kubilang nanti rasa tehnya rusak. Harusnya kuberi saja."]],
		["sesudah:ambar", ["Aku bukan ketua lagi. Sekarang Ah Qing yang menyuruhku menyapu halaman. Katanya sapuanku tidak bersih. Memang benar, sih.", "Kemarin Lady Hu datang. Dia belum memaafkanku. Tapi dia duduk minum teh sampai cangkirnya habis, baru pulang."]],
		["tamat", ["Aku mengajar anak-anak lagi, dua kali seminggu. Pelajaran pertamanya angkat tangan, lalu bertanya. Dulu itu yang tidak pernah kuajarkan.", "Kemarin ada murid yang bertanya kenapa langit biru. Kujawab aku tidak tahu. Ternyata enak juga, ya, boleh bilang tidak tahu."]]]},
	"suri": {"name": "Ah Qing", "title": "Loudmouth Disciple", "art": "npc_suri", "role": "toko", "obrol": [
		["", ["Kakak tahu nggak? Pasti nggak tahu. Aku kan belum cerita!", "Ini toko sekte, buka tiap hari, tapi tutup kalau Master lewat. Jadi jangan bilang-bilang kalau ini toko, ya, Kak."]],
		["sesudah:duel", ["Tiket tandingnya habis, Kak! Laku tiga lembar. Dua di antaranya sih kubeli sendiri, biar kelihatan ramai.", "Sekarang Kak Lin suka senyum-senyum sendiri kalau dia kira nggak ada orang. Aku lihat, lho. Aku mah selalu lihat."]],
		["sesudah:makam", ["Semua orang sekarang ngomongnya pelan-pelan, jadi aku ikutan. Nih. Suara. Pelanku. ...Aduh, tenggorokanku malah sakit.", "Dulu tempat tidur Ah Yue di sebelah tempat tidurku. Dia ngorok, lho. Baru ke Kakak ini aku cerita."]],
		["sesudah:ambar", ["Aku jadi wakil ketua, Kak! Sementara, sih. Aku sudah bikin dua puluh peraturan. Yang sembilan belas soal makan siang.", "Kak Lin kirim surat. Isinya satu lelucon sama satu pertanyaan, 'kamu sudah makan belum?'. Leluconnya jelek banget, tapi pertanyaannya bikin aku senang."]],
		["tamat", ["Murid barunya ada empat belas, Kak! Tangganya sampai penuh! Apa aku jual tiket naik tangga saja, ya?", "Kalau Kakak capek menyelamatkan dunia, mampir sini saja. Ada bakpao. Sudah dingin, sih, tapi banyak."]]]},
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
	"jemuran": {"title": "Jemuran Sekte", "desc": "Kalahkan 6 Bamboo Spider yang mencuri jemuran sekte, lalu kembali ke Ah Qing.", "type": "kill", "what": "laba", "goal": 6, "dari": "suri", "buka": "sesudah:kabut",
		"reward": {"stone": 500, "p_heal": 2, "xp": 1500},
		"tawar": ["Kak! Kakak yang baru datang itu! Tolongin aku, dong. Kakak nggak takut laba-laba, kan? Sama nggak geli pegang celana orang?",
			"Hari ini giliranku nyuci baju sekte. Kujemur di antara dua bambu, terus kutinggal makan sebentar. Eh, pas balik, jemurannya lagi jalan sendiri ke hutan!",
			{"w": "kau", "t": "Hah? Jemurannya jalan sendiri?"},
			"Digotong laba-laba, Kak! Ada enam, besarnya semeja! Sekarang satu sekte terpaksa pakai baju tidur, terus pura-pura bilang itu seragam musim gugur."],
		"say": ["Laba-labanya enam, Kak, larinya ke hutan. Kalau ada kain putih gerak-gerak di sana, jangan takut. Itu bukan hantu, itu jemuranku."],
		"done": [{"w": "", "t": "Kamu menurunkan segulung cucian yang penuh benang laba-laba. Ah Qing menghitungnya satu per satu di lantai, lalu tangannya berhenti di sebuah baju kecil."},
			"Jubah tujuh, kaus kaki sebelas, sabuk Master satu... Eh, ini kok kecil banget? Siapa yang masih nyimpan baju sekecil ini?",
			{"w": "", "t": "Sebuah rompi anak-anak warna biru, dengan bekas jahitan di kedua sikunya. Ah Qing yang biasanya tidak bisa diam mendadak tidak bersuara."},
			"Ini punya Ah Yue, adiknya Kak Lin. Ternyata tiap tahun masih dicuci sama Kak Lin. Dia taruh di tumpukan paling bawah, biar aku nggak lihat.",
			{"pilih": [
				{"t": "Lipat lagi, taruh di paling bawah. Kita pura-pura tidak tahu.", "isi": ["Iya. Aku nggak lihat apa-apa. Aku juga nggak bakal cerita ke siapa-siapa. Kakak tahu kan, buat aku itu susahnya kayak apa?"]},
				{"t": "Jemur di depan kamar Lin Feng saja, biar benar-benar kering.", "hati": {"bayu": 1}, "isi": [{"w": "", "t": "Sore itu rompi Ah Yue dijemur sendirian di depan kamar Lin Feng, kena sinar matahari. Tidak ada yang bertanya siapa yang menjemurnya. Tapi entah siapa, ada yang menyelipkan sebutir permen di sakunya."}]}]},
			"Nih, bayaran Kakak. Sekalian kukasih diskon di tokoku. Bohong, sih, nggak ada diskonnya, tapi niatku baik, lho."]},
	"hitung_bambu": {"title": "Cara Menghitung Bambu", "desc": "Cari bambu bergores tanda tinggi badan Ah Yue di Giant Bamboo Grove, barat laut lembah, lalu kembali ke Lin Feng.", "type": "tempat", "what": "rumpun", "dari": "bayu", "buka": "sesudah:duel",
		"reward": {"stone": 450, "p_qi": 3, "xp": 1800}, "hati": {"bayu": 1},
		"tawar": ["Kamu tahu rumpun bambu raksasa di barat laut lembah? Aku... butuh orang untuk menghitung bambunya.",
			{"w": "kau", "t": "Hah? Menghitung bambu?"},
			"Kalau ada yang tanya, bilang saja begitu. Sebenarnya bukan itu.",
			{"w": "", "t": "Lin Feng menengok ke kiri dan ke kanan, memastikan tidak ada yang mendengar, lalu menunduk memandangi sarung pedangnya."},
			"Dulu Ah Yue, adikku, menggores tanda tinggi badannya di salah satu batang. Sudah tujuh tahun aku tidak berani ke sana. Bambunya pasti sudah tumbuh, jadi goresannya sekarang jauh di atas kepala. Aku tidak sanggup melihatnya. Tolong lihatkan untukku."],
		"say": ["Batangnya yang paling tua, agak miring ke timur. Ah Yue memilih yang itu karena katanya bambunya kelihatan malas."],
		"done": [{"w": "kau", "t": "Goresannya masih ada. Tingginya cuma segini."},
			{"w": "", "t": "Kamu menunjuk dadamu. Lama sekali Lin Feng memandangi tanganmu."},
			{"r": "kaget", "w": "bayu", "t": "Cuma setinggi itu? Tidak naik?"},
			{"w": "kau", "t": "Nggak. Bambu yang sudah tua nggak tambah tinggi lagi. Yang tumbuh cuma tunas barunya."},
			"Jadi tujuh tahun ini aku takut untuk hal yang tidak pernah terjadi. Padahal goresan Ah Yue masih di tempat yang sama.",
			{"pilih": [
				{"t": "Di atasnya ada goresan lain. Ada namamu.", "hati": {"bayu": 1}, "isi": [{"r": "senyum", "w": "bayu", "t": "Itu waktu kami adu tinggi. Ah Yue menuduhku curang karena berjinjit. Aku memang berjinjit. Baru sekarang aku mengaku."}]},
				{"t": "Lain kali kita ke sana berdua, ya.", "hati": {"bayu": 1}, "set": "bambu_berdua", "isi": [{"r": "senyum", "w": "bayu", "t": "Baik. Kamu bawa bekal, aku bawa pisau kecil. Tinggi badanmu harus digores di sana juga. Itu peraturan. Baru saja kubuat."}]},
				{"t": "Oh ya, bambunya ada dua ratus tiga belas batang.", "isi": [{"r": "kaget", "w": "bayu", "t": "Kamu benar-benar menghitungnya? ...Tapi yang benar dua ratus empat belas. Pasti bambu yang malas itu lupa kamu hitung."}]}]},
			"Terima kasih, ya. Kalau ada yang tanya, laporan resminya: bambunya lengkap."]},
	"pipit": {"title": "Boneka Nomor Tujuh", "desc": "Cari Xiao Que di bengkel boneka lama, di timur lembah, lalu kembali ke Ah Qing.", "type": "tempat", "what": "bengkel", "dari": "suri", "buka": "sesudah:boneka",
		"reward": {"ore": 6, "stone": 600, "xp": 2400},
		"tawar": ["Kak, delapan boneka yang Kakak kalahkan itu sudah kuperiksa nomornya satu-satu. Nomor tujuh nggak ada. Berarti Xiao Que masih di luar sana!",
			"Dulu Xiao Que yang ngajarin aku kuda-kuda. Kalau aku jatuh, dia berhenti. Kalau aku bangun, dia mulai lagi. Dia sabar banget, padahal aku ngeluh terus.",
			{"w": "", "t": "Ah Qing mengecilkan suaranya. Baru kali ini kamu mendengarnya bicara sepelan itu."},
			"Di timur lembah ada bengkel lama, tempat boneka-boneka itu dibuat. Kalau Xiao Que pulang, pasti ke situ. Aku nggak berani lihat sendiri. Kakak saja, ya? Kakak kan sudah biasa lihat yang seram-seram."],
		"say": ["Bengkelnya di timur lembah, Kak, yang atapnya bolong. Kalau Xiao Que menyerang, Kakak pura-pura jatuh saja. Dia pasti berhenti."],
		"done": [{"w": "kau", "t": "Xiao Que ada di bengkel, lagi duduk di bangku kerja. Pedangnya sudah dia lepas sendiri."},
			"Dilepas sendiri? Boneka kan nggak bisa... Perintahnya kan 'jangan biarkan siapa pun mendekati jangkar'. Harusnya dia nyerang terus!",
			{"w": "", "t": "Kamu memberikan papan perintah milik Xiao Que kepada Ah Qing. Perintah dari Master Yun sudah dicoret dengan ujung pedang. Di bawahnya ada tulisan anak-anak yang dibiarkan utuh: KALAU AH QING JATUH, BERHENTI."},
			{"r": "sedih", "w": "suri", "t": "Itu aku yang nulis, waktu umurku delapan. Aku sampai naik ember biar tanganku sampai. Jadi... dia mencoret perintah Master, terus milih nurut sama tulisanku?"},
			{"pilih": [
				{"t": "Bawa pulang saja. Dia bisa bantu jaga tangga.", "set": "pipit_pulang", "isi": ["Jadi penjaga tangga! Nanti kupakaikan syal! Kalau ada tamu jatuh di anak tangga ketiga puluh, dia bakal berhenti dan nungguin. Lebih ramah daripada Kak Lin, tuh."]},
				{"t": "Biarkan dia istirahat di sana.", "set": "pipit_istirahat", "isi": [{"w": "", "t": "Ah Qing cepat-cepat mengangguk, menahan tangis."}, "Iya. Dia pasti capek, sudah bertahun-tahun jaga. Nanti tiap minggu aku ke sana. Aku yang cerita, dia yang dengar. Dari dulu juga begitu, kok."]}]},
			"Nih, buat Kakak. Bijih besi dari laci guru zaman dulu. Jangan bilang siapa-siapa kalau aku nangis, ya. Kalau Kakak bilang, aku bakal bantah, dan suaraku lebih kencang."]},
	"tali_gagang": {"title": "Tali di Gagang", "desc": "Kumpulkan 5 Mist Silk dari Bamboo Spider, lalu serahkan ke Master Yun.", "type": "collect", "what": "benang_kabut", "goal": 5, "dari": "wulung", "buka": "sesudah:wulung",
		"reward": {"stone": 900, "p_qi": 3, "p_heal": 3, "xp": 3000},
		"tawar": ["Duduklah. Tehnya tidak usah diminum kalau tidak suka, aku tahu rasanya pahit.",
			"Tali gagang pedang di Sword Tomb sudah pada lapuk. Kalau angin kencang, gagangnya goyang dan bunyinya seperti orang menggigil. Aku tidak tega mendengarnya. Aku mau mengganti semua talinya.",
			{"w": "", "t": "Jari-jari Master Yun penuh luka kecil. Rupanya dia sudah mencoba memakai tali rami, tapi talinya putus terus."},
			"Benang Bamboo Spider tidak gampang lapuk. Tolong carikan lima gulung Mist Silk. Maunya aku ambil sendiri, tapi lututku sudah tidak kuat."],
		"say": ["Aku butuh lima gulung Mist Silk. Bamboo Spider biasanya ada di hutan bambu. Tidak usah buru-buru, makamnya toh tidak ke mana-mana."],
		"done": [{"w": "", "t": "Kalian bekerja di Sword Tomb sampai malam. Kamu memegangi pedangnya, Master Yun mengikatkan talinya. Tidak ada satu pun yang terlewat, dan dia hafal nama semua pemiliknya."},
			"Sudah, semuanya kebagian. Masih ada sisa benang untuk satu pedang lagi.",
			{"w": "", "t": "Dari balik jubahnya, Master Yun mengeluarkan pedang kayu sepanjang lengan. Gagangnya penuh bekas gigitan anak kecil. Itu mainan Xiao Bao."},
			{"jika": "wulung_mengaku", "isi": ["Sejak aku mengaku di depan semua murid, tidak ada yang mau melihat mukaku. Tapi kemarin ada yang menyalakan lilin untuk Xiao Bao. Aku tidak tahu siapa."],
				"lain": ["Pedang ini belum pernah kubawa keluar kamar. Aku takut ada yang melihat, lalu bertanya soal Xiao Bao."]},
			"Makam ini untuk murid yang gugur, padahal Xiao Bao bukan murid. Pakai sepatu saja dia masih suka terbalik. Menurutmu, boleh tidak pedangnya kutaruh di sini?",
			{"pilih": [
				{"t": "Boleh, dong. Taruh di sebelah pedang Ah Yue.", "set": "galuh_makam", "hati": {"bayu": 1}, "isi": [{"w": "", "t": "Master Yun menancapkannya di sebelah pedang Ah Yue. Sekarang ada dua pedang kecil di antara ratusan pedang besar. Waktu angin lewat, pedang kayu itu ikut bergoyang."}, "Ah Yue suka mengatur anak yang lebih kecil, dan Xiao Bao senang kalau ada yang mengajaknya main. Kurasa mereka bakal cocok."]},
				{"t": "Simpan di aula saja, di dekat teh Master.", "set": "galuh_aula", "isi": ["Di dekat toples gula, ya. Xiao Bao pasti maunya di situ.", {"w": "", "t": "Sejak hari itu selalu ada dua cangkir teh di meja Moon Hall. Yang satu selalu diberi gula."}]},
				{"t": "Maaf, aku nggak berhak memutuskan itu.", "isi": ["Tidak apa-apa, terima kasih sudah jujur. Nanti kutanyakan pada Lin Feng. Adiknya ada di sini, jadi dia yang lebih berhak menjawab."]}]},
			"Pulanglah duluan, sudah malam. Aku masih mau duduk di sini sebentar, menemani mereka."]},
}
