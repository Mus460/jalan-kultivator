extends RefCounted
## Bab 7: Bangku yang Masih Basah. Format: CERITA.md.
const JUDUL := "Bangku yang Masih Basah"
const QUESTS := [
	{"id": "asap", "title": "Asap di Atas Rumah", "desc": "Sekte diserang. Pulanglah ke Morning Dew Isle secepatnya.", "type": "go", "what": "embun", "npc": "", "peta": "embun",
		"reward": {"xp": 15000},
		"say": {"kirana": ["Kamu berangkat duluan saja, cepat! Nanti aku menyusul naik perahu Boss Qian."]},
		"done": [
			{"efek": "guncang"},
			{"w": "", "t": "Lentera di gerbang sekte padam. Hujan turun miring kena angin, dan di baliknya terlihat banyak orang berjubah hitam bergerak mendekat."},
			{"w": "", "t": "Elder Ruan duduk di tengah gerbang, di bangku yang dia seret sendiri dari beranda. Pedangnya ditaruh di pangkuan. Di belakangnya, dua anak bersembunyi di bawah kuali."},
			{"w": "tetua", "t": "Ah, kamu sudah pulang, Nak. Maaf ya, berantakan begini. Tamunya datang duluan, padahal tehnya belum matang."},
			{"w": "tetua", "t": "Biar aku yang jaga gerbang, kamu urus yang di luar. Jangan membantah, Nak. Dulu Mo Chen mengetuk pintuku tiga malam dan aku malah sembunyi. Sekarang aku tidak mau sembunyi lagi."}]},
	{"id": "serbuan", "title": "Hujan Jubah Hitam", "desc": "Kalahkan 14 Void Robes yang mengepung sekte. Mereka ada di sekitar gerbang dan hutan. Setelah itu, kembali ke Elder Ruan.", "type": "kill", "what": "jubah", "goal": 14, "npc": "tetua", "peta": "embun", "serbu": true,
		"reward": {"stone": 3000, "p_heal": 6, "xp": 26000},
		"say": {
			"tetua": ["Aku masih kuat, Nak. Lututku sih sudah minta pulang, tapi tidak kudengarkan."],
			"alkemis": ["Anak-anak kusembunyikan di bawah kuali. Coba saja ada yang berani sentuh kualiku, biar dia bersin asap seumur hidup!"],
			"pedagang": ["Bertahun-tahun palu ini cuma buat menempa besi, Bos. Hari ini akhirnya dipakai buat mengusir orang!"],
			"kitab": ["Eh, anu, aku barusan memukul orang pakai kitab! Jilid ketiga, yang paling tebal! Dia sampai jatuh! Aku harus minta maaf nggak, ya?"],
			"laras": ["Yang di kiri itu dulu tukang roti. Aku kenal mereka semua. Tadi kuceritakan kalau Ah Deng yang dikembalikan Mo Chen ternyata palsu, dan tiga orang langsung melepas jubahnya."],
			"bayu": ["Sisi timur aman, tidak ada musuh yang lolos. Oh ya, tidak ada yang menyuruhku berjaga di sini. Aku sendiri yang mau."]},
		"done": [
			{"musik": "duka"}, {"gambar": "cg_ranu"},
			{"w": "", "t": "Orang berjubah hitam yang terakhir lari, dan hujan mengecil. Elder Ruan masih duduk di gerbang. Pedangnya bersih, tidak pernah dicabut. Selama ini dia menahan formasi pelindung sekte dengan sisa umurnya."},
			"Mereka itu anak orang juga, Nak. Aku tidak tega melukai mereka. ...Sudah pergi semua, ya?",
			"Tahu tidak, tadi Mo Chen datang sendiri. Dia berdiri di situ, di depan gerbang. Kali ini kubukakan pintunya. Terlambat tiga puluh tahun, tapi akhirnya kubuka juga.",
			"Kubilang, 'Masuklah, di luar hujan.' Wajahnya langsung seperti waktu dia masih dua belas tahun. Dia tidak jadi masuk, Nak. Tapi dia berdiri lama sekali di situ sebelum pergi.",
			{"pilih": [
				{"t": "Jangan banyak bicara dulu. Madam Su sedang ke sini.", "isi": ["Pasti dia mau menagih utang tehku. Dua ratus empat belas cangkir. Sebenarnya aku ikut menghitung, Nak. Aku pura-pura lupa karena suka mendengar dia mengomel."]},
				{"t": "Kali ini Master sudah membukakan pintunya.", "set": "panggil_guru", "isi": ["Master? ...Baru kali ini kamu memanggilku begitu. Enak juga didengarnya, ya."]},
				{"t": "(Genggam tangannya.)", "isi": ["Tanganmu hangat, Nak. Terima kasih, ya. Tanganku sudah dingin dari tadi."]}]},
			"Bangku ini jangan diganti, ya. Aku tahu kok bangkunya selalu basah. Tapi justru karena itu, siapa pun yang duduk di sini jadi mengeluh bareng, lalu mengobrol. Aku suka itu.",
			"Aku mau duduk sebentar lagi, Nak. Kalau kamu mau menemani, aku senang. Kalau tidak, juga tidak apa-apa. Hujannya sedang bagus.",
			{"w": "", "t": "Kamu duduk menemaninya. Hujan berubah jadi gerimis, lalu tinggal tetes air dari atap. Waktu kamu menoleh, mata Elder Ruan sudah terpejam. Dia pergi dengan tenang, di bangku kesukaannya."},
			{"gambar": ""}, {"set": "ranu_gugur"}, {"musik": ""}]},
	{"id": "teh", "title": "Dua Ratus Empat Belas Cangkir", "desc": "Kumpulkan 12 Spirit Dew Grass, lalu bawa ke Madam Su untuk upacara teh terakhir Elder Ruan.", "type": "collect", "what": "herb", "goal": 12, "npc": "alkemis", "peta": "embun",
		"reward": {"stone": 1000, "xp": 16000},
		"say": {
			"alkemis": ["Dua belas batang ya, pilih yang ujungnya berkilau. Ruan itu cerewet soal teh, padahal lidahnya nggak bisa membedakan teh sama air cucian."],
			"pedagang": ["Aku bikin papan nama buat makamnya, Bos. Dari besi tempa, jadi kalau kena hujan bunyinya berdenging. Dia kan suka hujan. Yang ini nggak ada harganya."],
			"kitab": ["Aku mau menulis tentang Elder Ruan, tapi nggak bisa. Dari kecil aku menulis apa saja, dan baru kali ini tanganku nggak mau jalan."],
			"laras": ["Minggu lalu dia kasih aku kunci dapur. Padahal dia tahu aku pernah mencuri dari kalian. Katanya, 'Biar kamu tahu letak gulanya.'"],
			"bayu": ["Setiap pagi beliau bertanya apakah tidurku nyenyak, dan aku selalu menjawab ya, padahal tidak. Suatu pagi aku benar-benar tidur nyenyak. Beliau tersenyum. Rupanya selama ini beliau tahu."],
			"kirana": ["Aku cuma pernah mengobrol dengan beliau lewat cermin, waktu aku masih di dalam es. Beliau bertanya umurku, kujawab tiga ratus dua puluh empat. Katanya, 'Wah, akhirnya ada yang lebih tua dariku. Nanti minum teh di sini, ya.' Aku sudah sampai di sini."]},
		"done": [
			"Taruh saja rumputnya di situ. ...Di mana saja boleh, hari ini aku nggak akan mengomel.",
			{"w": "", "t": "Madam Su menyeduh secangkir teh, membawanya ke bangku basah, lalu menaruhnya di tempat Elder Ruan biasa duduk."},
			"Utang tehmu lunas, orang tua bodoh. Dua ratus empat belas cangkir, lunas semua. Kamu dengar, kan? Sudah lunas.",
			{"w": "", "t": "Bahunya gemetar. Kamu berdiri di sebelahnya dan pura-pura melihat ke arah lain, supaya nanti dia bisa bilang matanya cuma kena asap."},
			"Aku punya satu resep yang belum pernah kuceritakan. Dulu pil buatanku gagal menyelamatkan adikku, Su Moli. Sejak itu resepnya kuperbaiki terus, tiga puluh tahun, padahal orangnya sudah nggak ada.",
			"Namanya Last Dawn Pill. Sekarang resepnya buat kamu, supaya kamu kuat menahan petir waktu menemui adikku dan Mo Chen. Tapi temui Wen Yu dulu, sana. Dari pagi dia berdiri di luar pakai jubah Ruan yang kebesaran."]},
	{"id": "ketua", "title": "Jubah yang Kebesaran", "desc": "Temui Wen Yu di dekat perpustakaan.", "type": "talk", "npc": "kitab", "peta": "embun",
		"reward": {"stone": 1500, "p_qi": 6, "xp": 12000},
		"say": {"alkemis": ["Sana, temui Wen Yu. Dari tadi dia menahan napas supaya kelihatan berwibawa. Lama-lama pingsan itu anak."], "pedagang": ["Kita punya ketua baru, Bos! Tapi jangan minta diskon keluarga ya, sudah kuhapus barusan."]},
		"done": [
			"Eh, anu, aku menemukan surat Elder Ruan di bawah bangkunya. Isinya cuma sebaris. 'Wen Yu, kamu takut pada semua hal, tapi kamu tidak pernah lari. Makanya kamu yang kupilih jadi ketua.'",
			"Jadi sekarang aku ketua sekte. Aku! Padahal sama bebek saja aku takut!",
			{"pilih": [
				{"t": "Selamat, Sect Master Wen.", "isi": ["Coba bilang sekali lagi? Eh, jangan, aku malu. ...Tapi sekali lagi boleh, deh."]},
				{"t": "Bebek memang menakutkan, kok.", "isi": ["Nah, kan! Akhirnya ada yang mengerti! Matanya itu lho, di samping, jadi kita nggak tahu dia lagi melihat ke mana!"]}]},
			"Oke, ini perintah pertamaku sebagai ketua: kamu harus pulang hidup-hidup. Perintah kedua... anu, tolong ajari aku caranya memberi perintah.",
			{"w": "", "t": "Di atas kalian, robekan di langit sudah selebar telapak tangan. Dari celahnya terlihat pilar-pilar batu dan sebuah kota."},
			"Itu Fallen Sky City. Semua nadi bumi berujung di sana, jadi Mo Chen pasti di sana juga. Boss Qian mau mengantarmu naik perahunya. Dia bilang pasti bakal muntah di jalan, tapi tetap mau."]},
]
