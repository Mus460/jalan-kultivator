extends RefCounted
## Bab 7: Bangku yang Masih Basah. Format: CERITA.md.
const JUDUL := "Bangku yang Masih Basah"
const QUESTS := [
	{"id": "asap", "title": "Asap di Atas Rumah", "desc": "Pulang ke Morning Dew Isle secepatnya.", "type": "go", "what": "embun", "npc": "", "peta": "embun",
		"reward": {"xp": 15000},
		"say": {"kirana": ["Pergi. Aku menyusul dengan perahu Boss Qian. Pergi!"]},
		"done": [
			{"efek": "guncang"},
			{"w": "", "t": "Lentera gerbang padam. Hujan turun miring, dan di sela hujan itu bergerak jubah-jubah hitam."},
			{"w": "", "t": "Di tengah gerbang, di atas bangku yang diseretnya dari beranda, duduk Elder Ruan. Pedangnya melintang di pangkuan. Di belakangnya, dua anak bersembunyi di bawah kuali."},
			{"w": "tetua", "t": "Ah, kau. Maaf berantakan. Aku kedatangan tamu, dan tehnya belum matang."},
			{"w": "tetua", "t": "Aku pegang gerbang. Kau urus yang di luar. Jangan membantah, Nak. Aku sudah tiga puluh tahun menunggu kesempatan membuka pintu ini."}]},
	{"id": "serbuan", "title": "Hujan Jubah Hitam", "desc": "Kalahkan 14 Void Robes yang mengepung sekte. Mereka ada di sekitar gerbang dan hutan.", "type": "kill", "what": "jubah", "goal": 14, "npc": "tetua", "peta": "embun", "serbu": true,
		"reward": {"stone": 3000, "p_heal": 6, "xp": 26000},
		"say": {
			"tetua": ["Masih kuat. Lututku tidak, tapi dia tidak ikut memilih."],
			"alkemis": ["Anak-anak di bawah kualiku. Siapa pun yang menyentuh kualiku akan bersin asap sampai mati."],
			"pedagang": ["Palu! Akhirnya palu ini dipakai untuk yang bukan besi!"],
			"kitab": ["Aku memukul seseorang dengan jilid ketiga. Jilid ketiga! Yang paling tebal!"],
			"laras": ["Yang di kiri itu dulu tukang roti. Aku kenal semuanya. Aku bilang pada mereka tentang Ah Deng. Tiga orang sudah melepas jubahnya."],
			"bayu": ["Tidak ada yang lewat sisi timur. Tidak ada yang disuruh. Aku sendiri yang mau."]},
		"done": [
			{"musik": "duka"}, {"gambar": "cg_ranu"},
			{"w": "", "t": "Jubah terakhir berbalik dan lari. Hujan mengecil. Di gerbang, Elder Ruan masih duduk di bangkunya, dan pedangnya bersih. Ia tidak pernah menghunusnya. Ia menahan formasi itu dengan sisa umurnya."},
			"Mereka anak-anak orang juga. Aku tidak tega. ...Sudah pergi semua?",
			"Kau tahu yang lucu? Mo Chen datang sendiri tadi. Berdiri di situ. Aku membukakan pintu. Tiga puluh tahun terlambat, tapi kubuka.",
			"Kubilang padanya, 'Masuklah, di luar hujan.' Dan dia... wajahnya seperti waktu umurnya dua belas. Lalu dia pergi. Dia tidak masuk. Tapi dia berdiri lama sekali.",
			{"pilih": [
				{"t": "Jangan banyak bicara. Madam Su sedang ke sini.", "isi": ["Su Hua akan bilang aku berutang teh. Dua ratus empat belas cangkir. Kuhitung juga, sebenarnya. Aku hanya suka mendengarnya marah."]},
				{"t": "Kau sudah membuka pintunya, Master.", "set": "panggil_guru", "isi": ["Master. ...Kau belum pernah memanggilku begitu. Bagus juga bunyinya."]},
				{"t": "Genggam tangannya.", "isi": ["Hangat. Kau memang selalu lebih hangat dari kelihatannya."]}]},
			"Bangku ini jangan diganti, ya. Aku tahu dia basah. Semua yang duduk di sini jadi basah, lalu mengeluh bersama. Itu gunanya.",
			"Aku mau duduk sebentar. Kau temani, atau tidak juga tidak apa-apa. Hujannya bagus.",
			{"w": "", "t": "Kau menemaninya. Hujan turun, lalu gerimis, lalu tinggal tetes dari atap. Pada suatu saat di antara dua tetes itu, Elder Ruan tidak lagi menghitungnya."},
			{"gambar": ""}, {"set": "ranu_gugur"}, {"musik": ""}]},
	{"id": "teh", "title": "Dua Ratus Empat Belas Cangkir", "desc": "Bawakan 12 Spirit Dew Grass pada Madam Su untuk upacara teh terakhir.", "type": "collect", "what": "herb", "goal": 12, "npc": "alkemis", "peta": "embun",
		"reward": {"stone": 1000, "xp": 16000},
		"say": {
			"alkemis": ["Dua belas. Yang ujungnya berkilau. Dia pemilih kalau soal teh, padahal lidahnya seperti kayu."],
			"pedagang": ["Aku membuat papan namanya. Kutempa, bukan kuukir. Supaya berdenging kalau kena hujan."],
			"kitab": ["Aku tidak bisa menulisnya. Aku sudah menulis semuanya sejak kecil, dan yang ini tidak mau keluar."],
			"laras": ["Dia memberiku kunci dapur, minggu lalu. Katanya pencuri yang baik harus tahu letak gulanya."],
			"bayu": ["Beliau bertanya padaku setiap pagi, 'tidurmu nyenyak?' Aku selalu menjawab ya. Sekali waktu itu benar, dan beliau tahu."],
			"kirana": ["Kami baru sekali minum teh. Beliau bertanya umurku. Kujawab tiga ratus dua puluh empat. Beliau bilang, 'Oh, bagus, akhirnya ada yang lebih tua.'"]},
		"done": [
			"Taruh di situ. ...Di mana saja.",
			{"w": "", "t": "Madam Su menyeduh satu cangkir, membawanya ke bangku basah itu, dan meletakkannya di tempat kosong."},
			"Lunas, orang tua bodoh. Semuanya. Kau dengar? Lunas.",
			{"w": "", "t": "Bahunya bergerak. Kau berdiri di sebelahnya dan memandang ke arah lain, supaya ia bisa bilang itu asap."},
			"Aku punya satu resep yang belum pernah kutulis. Untuk Su Moli. Yang benar, dengan semua kelopaknya. Tiga puluh tahun aku menyempurnakan obat untuk orang yang sudah tidak bisa meminumnya.",
			"Ambillah. Namanya Last Dawn Pill. Kalau kau akan ke sana menemui mereka berdua, pergilah sebagai orang yang tidak bisa dijatuhkan petir. Tapi pertama, Wen Yu memanggilmu. Dia berdiri di gerbang sejak pagi, memakai jubah Ruan. Kebesaran."]},
	{"id": "ketua", "title": "Jubah yang Kebesaran", "desc": "Temui Wen Yu di dekat perpustakaan.", "type": "talk", "npc": "kitab", "peta": "embun",
		"reward": {"stone": 1500, "p_qi": 6, "xp": 12000},
		"say": {"alkemis": ["Sana. Sebelum dia pingsan karena menahan napas supaya terlihat berwibawa."], "pedagang": ["Ketua baru! Diskon keluarga sudah kucabut, jangan ditanya."]},
		"done": [
			"Aku menemukan suratnya. Di bawah bangku. Isinya satu baris. 'Wen Yu. Kau takut semuanya, dan kau tidak pernah lari. Itu saja syaratnya.'",
			"Jadi aku ketua sekte. Aku. Aku takut pada bebek.",
			{"pilih": [
				{"t": "Sect Master Wen.", "isi": ["Ulangi. Tidak, jangan. Ulangi."]},
				{"t": "Bebek memang menakutkan.", "isi": ["Terima kasih! Akhirnya ada yang mengerti! Matanya di samping!"]}]},
			"Perintah pertamaku: pulanglah hidup-hidup. Perintah kedua: tolong ajari aku cara memerintah.",
			{"w": "", "t": "Di atas kalian langit sudah robek selebar telapak tangan. Dari celahnya terlihat pilar-pilar, dan sebuah kota."},
			"Fallen Sky City. Semua nadi berujung di sana. Boss Qian bilang perahunya mau. Perahunya, bukan dia. Dia bilang dia akan muntah, tetapi mengantarmu."]},
]
