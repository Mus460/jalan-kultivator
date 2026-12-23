extends RefCounted
## Bab 8: Langit yang Dijahit. Format: CERITA.md.
const JUDUL := "Langit yang Dijahit"
const QUESTS := [
	{"id": "naik", "title": "Lebih Tinggi dari Hujan", "desc": "Berlayar ke Fallen Sky City.", "type": "go", "what": "langit", "npc": "", "peta": "langit",
		"reward": {"stone": 2000, "p_heal": 5, "xp": 24000},
		"say": {"alkemis": ["Kalau kau bertemu adikku... bilang aku masih menghitung."], "pedagang": ["Aku tidak akan melihat ke bawah. Aku tidak akan melihat ke atas. Aku akan melihat paku nomor tiga."], "kitab": ["Halaman kosong terakhir sudah kusiapkan. Aku tidak suka kata 'terakhir'."]},
		"done": [
			{"w": "", "t": "Di atas hujan ternyata ada pagi yang tidak pernah selesai. Pulau-pulau batu mengapung di laut awan, dan di atas semuanya, Heaven's Scar: robekan panjang yang berdenyut pelan seperti napas orang tidur."},
			{"w": "melati", "t": "Hati-hati, anak tangganya longgar satu. Aku selalu lupa memberi tahu tamu."},
			{"w": "", "t": "Tidak ada siapa-siapa. Hanya kelopak putih yang turun, padahal tidak ada pohon."},
			{"w": "melati", "t": "Aku Su Moli. Sebagian. Sebagian besar dari aku ada di atas sana, ditahan dengan sangat hati-hati. Kau ke sini untuk menghentikannya, ya? Syukurlah. Aku sudah minta baik-baik selama dua puluh sembilan tahun."},
			{"w": "melati", "t": "Yang menahan lukaku tetap terbuka adalah Heaven Thread. Void Shade menenunnya dari nadi. Rebut delapan. Taman tempatku dulu suka duduk ada di timur, temui aku di sana."}, {"set": "kenal_melati"}]},
	{"id": "benang", "title": "Benang dari Nadi", "desc": "Rebut 8 Heaven Thread dari Void Shade.", "type": "collect", "what": "benang", "goal": 8, "npc": "melati", "peta": "langit",
		"reward": {"stone": 2500, "p_qi": 6, "xp": 30000},
		"say": {"melati": ["Void Shade itu bekas rindu yang tidak punya alamat. Jangan membenci mereka. Tebas saja."]},
		"done": [
			"Delapan. Setiap helai ini sungai, atau hutan, atau seekor ikan yang gagal naik. Simpanlah. Nanti kita butuh untuk menjahit.",
			"Boleh kutanya kabar kakakku?",
			{"pilih": [
				{"t": "Ia masih menghitung kelopak.", "isi": ["Oh, Jiejie. Bukan kelopaknya. Pilnya sempurna. Aku yang ragu-ragu di petir kesembilan. Aku menoleh ke bawah, ke Mo Chen, dan aku tidak mau pergi. Itu saja. Tolong bilang padanya."]},
				{"t": "Ia menyempurnakan pilmu selama tiga puluh tahun.", "isi": ["Dan memberikannya padamu. Berarti ia akhirnya menyelesaikannya. Tolong bilang, dulu itu bukan salahnya. Aku yang menoleh ke bawah."]}]},
			{"set": "pesan_melati"},
			"Di jembatan patah, mereka menyiapkan sesuatu. Aku mendengar nama seseorang disebut, seseorang yang kausayangi. Cepatlah."]},
	{"id": "jembatan", "title": "Jembatan Patah", "desc": "Kejar Mo Chen ke Jembatan Patah.", "type": "tempat", "what": "jembatan_patah", "npc": "", "peta": "langit",
		"reward": {"stone": 2000, "xp": 30000},
		"say": {"melati": ["Barat laut. Jangan lihat ke bawah. Atau lihatlah, pemandangannya bagus."]},
		"done": [
			{"gambar": "cg_jembatan"}, {"musik": "duka"},
			{"w": "arga", "t": "Kau sampai lebih cepat dari hitunganku. Duduklah. Tehnya masih hangat."},
			{"w": "arga", "t": "Luka itu butuh satu jangkar lagi, dan nadi sudah habis. Jadi harus seseorang. Seseorang yang mau tinggal demi orang lain. Aku tidak memaksanya. Aku hanya bertanya, dan ada yang menjawab."},
			{"jika": "pasangan:laras", "isi": [
				{"w": "laras", "t": "Dia bilang kalau aku yang jadi jangkar, semua nadi kembali. Pulaumu. Laut Old Man Zhong. Lantern Harbor. Tukarannya bagus. Kau tahu aku tidak pernah melewatkan tukaran yang bagus.", "r": "sedih"},
				{"w": "", "t": "Selendang merah itu sudah setengah tembus cahaya."}]},
			{"jika": "pasangan:bayu", "isi": [
				{"w": "bayu", "t": "Tidak ada yang menyuruhku. Aku ingin kau tahu itu lebih dulu. Aku menimbangnya sendiri. Kesimpulannya... aku tidak suka kesimpulannya, tapi hitungannya benar.", "r": "sedih"},
				{"w": "", "t": "Ia sudah melepas sarung tangannya dan melipatnya rapi di atas batu. Kau tahu arti urutan itu."}]},
			{"jika": "pasangan:kirana", "isi": [
				{"w": "kirana", "t": "Umurku memang tinggal sedikit. Kalau sedikit itu bisa dipakai untuk semua orang, itu namanya hemat. Aku menghitungnya berkali-kali. Pakai jari. Jarinya sudah tidak beku.", "r": "sedih"},
				{"w": "", "t": "Pita merahnya melayang lagi, seperti di dalam es."}]},
			{"jika": "!pasangan", "isi": [
				{"w": "kitab", "t": "Aku ketuanya. Kalau harus ada yang tinggal, ya ketuanya. Itu ada di peraturan. Aku yang menulis peraturannya. Tadi. Di perahu."},
				{"w": "", "t": "Wen Yu berdiri di tengah formasi dengan jubah kebesaran, gemetar dari topi sampai sandal, dan tidak lari."}]},
			{"pilih": [
				{"t": "Tidak. Aku tidak menukar siapa pun.", "isi": [{"w": "arga", "t": "Aku juga bilang begitu. Kata demi kata."}]},
				{"t": "Itu bukan mencintai. Itu mengulang kesalahan Mo Chen.", "set": "paham_arga", "isi": [{"w": "", "t": "Untuk pertama kalinya, cangkir di tangan Mo Chen berbunyi menyentuh tatakannya."}]},
				{"t": "Kalau begitu, aku ikut tinggal.", "set": "ikut_tinggal", "isi": [{"w": "arga", "t": "...Berhenti. Jangan katakan itu di depannya. Kau tidak tahu berapa lama kalimat itu terdengar."}]}]},
			{"w": "", "t": "Kau melangkah ke dalam formasi dan menarik tangan itu keluar. Kulitmu terbakar cahaya. Tidak ada yang melepaskan siapa pun."},
			{"efek": "kilat"},
			{"jika": "pasangan:laras", "isi": [{"w": "laras", "t": "Kau merusak satu-satunya perbuatan muliaku. ...Terima kasih. Aku takut sekali.", "r": "sedih"}]},
			{"jika": "pasangan:bayu", "isi": [{"w": "bayu", "t": "Hitunganku keliru. Aku lupa memasukkanmu.", "r": "sedih"}]},
			{"jika": "pasangan:kirana", "isi": [{"w": "kirana", "t": "Sakit? Tanganmu? Kenapa kau tidak melepasnya? ...Oh. Oh, begitu rupanya.", "r": "sedih"}]},
			{"jika": "!pasangan", "isi": [{"w": "kitab", "t": "Aku... akan mengubah peraturannya.", "r": "sedih"}]},
			{"gambar": ""}, {"musik": ""},
			{"w": "arga", "t": "Bagus. Kalau begitu biar aku yang jadi jangkarnya. Seharusnya memang aku sejak dulu. Datanglah ke Heaven's Scar kalau kau ingin mencegahku. Datanglah dengan sungguh-sungguh."},
			{"w": "melati", "t": "Kalau ia jadi jangkar, kami berdua tidak akan pernah selesai. Tolong. Naiklah satu kali lagi, lalu jemput kami."}]},
	{"id": "abadi", "title": "Last Dawn Pill", "desc": "Racik Last Dawn Pill pada Madam Su, lalu terobos ke Earth Immortal. Kembalilah pada Su Moli di Sky City.", "type": "stage", "what": "", "goal": 24, "npc": "melati", "peta": "embun", "lapor": "langit",
		"reward": {"stone": 5000, "p_heal": 8, "p_qi": 8, "xp": 30000},
		"say": {
			"alkemis": [{"jika": "pesan_melati & !sekar_tahu", "isi": [{"w": "kau", "t": "Su Moli menitip pesan. Pilnya sempurna. Dia menoleh ke bawah, karena tidak mau pergi. Itu bukan salahmu."}, "...", {"w": "", "t": "Madam Su meletakkan sendoknya. Ia menghitung kelopak di meja, berhenti di tengah, dan untuk pertama kali tidak mulai lagi dari awal."}, "Anak bodoh. Menoleh ke bawah. Itu persis dia. ...Terima kasih.", {"set": "sekar_tahu"}], "lain": ["Tumpahkan saja bahannya di meja. Tidak perlu dihitung. Aku percaya padamu."]}],
			"pedagang": ["Aku menempa sebuah bangku. Dari besi. Supaya tidak basah. Lalu kutaruh di gudang, karena yang basah itu yang benar."],
			"kitab": ["Sembilan petir lagi? Kami berempat... kami semua akan menonton. Bangkunya sudah kami lap. Percuma, tapi kami lap."],
			"melati": ["Aku menunggu di taman. Tidak apa-apa. Pagi di sini panjang."]},
		"done": [
			"Kau datang tanpa suara petir. Langit mengetukmu, dan kau yang membukakan pintunya.",
			"Aku dulu ingin naik supaya bisa melihat semuanya dari atas. Ternyata yang paling ingin kulihat ada di bawah, sedang menuang teh.",
			"Dia menunggumu di depan Heaven's Scar. Jangan bunuh dia karena marah, ya? Kalau harus, karena sayang."]},
	{"id": "arga", "title": "Teh untuk Dua Orang", "desc": "Hadapi Mo Chen di depan Heaven's Scar.", "type": "kill", "what": "arga", "goal": 1, "npc": "", "peta": "langit",
		"reward": {"stone": 8000, "core": 12, "xp": 40000},
		"say": {"melati": ["Aku ada di setiap kelopak yang jatuh. Kalau kau lelah, lihatlah ke atas."]},
		"done": [
			{"gambar": "cg_luka"}, {"musik": "duka"},
			{"w": "", "t": "Pedangnya jatuh lebih dulu, lalu ia duduk, seperti orang yang baru ingat bahwa ia lelah."},
			{"w": "arga", "t": "Master Ruan membukakan pintu untukku. Kau tahu itu? Hujan, dan ia bilang masuklah. Aku berdiri di sana dan yang kupikirkan hanya: sepatuku kotor."},
			{"w": "arga", "t": "Kalau kulepas tanganku, ia pergi. Kalau tidak, semuanya pergi. Aku sudah tahu jawabannya sejak tahun pertama. Aku hanya tidak mau jadi orang yang melakukannya."},
			{"pilih": [
				{"t": "Lakukanlah bersama. Aku pegang tanganmu.", "set": "akhir_damai", "isi": [
					{"w": "arga", "t": "...Kau menawarkan itu padaku?"},
					{"w": "melati", "t": "Mo Chen. Kau kurus sekali."},
					{"musik": "romansa"},
					{"w": "", "t": "Kelopak-kelopak putih berkumpul menjadi seseorang. Ia berjongkok di depan Mo Chen dan membetulkan kerah jubahnya, seperti sudah sering melakukannya."},
					{"w": "arga", "t": "Aku menyeduhnya setiap pagi. Dua cangkir. Aku belum pernah tahu kau suka yang pahit atau tidak. Kita belum sempat."},
					{"w": "melati", "t": "Yang encer. Seperti buatan Master. Maaf, ya. Teh buatanmu terlalu serius."},
					{"w": "", "t": "Mo Chen tertawa. Suaranya serak, tiga puluh tahun tidak dipakai. Lalu ia membuka tangannya."},
					{"w": "melati", "t": "Nah. Begitu saja. Mudah, kan? ...Pelan-pelan saja pulangnya."}]},
				{"t": "Sudah cukup, Mo Chen. Biarkan aku yang melepasnya.", "set": "akhir_pedang", "isi": [
					{"w": "arga", "t": "Terima kasih. Aku tidak akan sanggup, dan kau tahu itu."},
					{"w": "", "t": "Kau menebas benang terakhir. Cahaya di celah itu menoleh, seperti seseorang yang dipanggil dari jauh, lalu pergi dengan tenang."},
					{"w": "", "t": "Mo Chen memejamkan mata. Ketika angin datang, yang tersisa di tempatnya hanya dua cangkir, dan keduanya kosong."}]}]},
			{"w": "", "t": "Kau mengeluarkan delapan helai Heaven Thread. Menjahit langit ternyata seperti menjahit apa saja: mulai dari ujung, jangan ditarik terlalu keras, dan simpulnya jangan terlihat dari luar."},
			{"gambar": ""}, {"musik": ""}, {"efek": "kilat"},
			{"w": "", "t": "Di bawah sana, sembilan nadi berdenyut bersama. Di gurun, seorang kakek menjerit gembira. Di muara, lampu-lampu dipadamkan satu demi satu, karena semua orang sudah sampai di rumah."},
			{"jika": "pasangan:kirana", "isi": [{"w": "kirana", "t": "Dadaku. Berdetak. Sendiri, tanpa disuruh! Dengar. Dengar! ...Aku punya besok. Banyak sekali besok. Apa yang orang lakukan dengan sebanyak ini?", "r": "senyum"}],
				"lain": [{"w": "", "t": "Cerminmu berembun. Di permukaannya, sebuah telunjuk menulis dari sisi lain, terbalik: 'JANTUNGKU HIDUP SENDIRI. AKU MASAK SUP.'"}]},
			{"w": "", "t": "Langit membuka satu pintu untukmu, kali ini tanpa petir. Di baliknya tempat orang-orang abadi tinggal. Pintu itu menunggu dengan sopan."},
			{"pilih": [
				{"t": "Terima kasih. Aku ditunggu di rumah.", "set": "pilih_pulang", "isi": [{"w": "", "t": "Pintu itu tampak mengangguk. Ia menutup, tetapi tidak menguncinya."}]},
				{"t": "Mengintip sebentar, lalu pulang.", "set": "pilih_intip", "isi": [{"w": "", "t": "Kau menjulurkan kepala. Bersih, luas, dan tidak ada satu pun bangku. Kau pulang."}]}]}]},
	{"id": "pagi_lagi", "title": "Pagi di Morning Dew Sect", "desc": "Pulanglah ke Morning Dew Isle. Seseorang sudah menunggu di pelataran.", "type": "talk", "npc": "kitab", "peta": "embun",
		"reward": {"stone": 10000},
		"say": {
			"alkemis": ["Kau pulang. Kau kurus. Duduk. Bukan di situ. ...Terserah. Di mana saja boleh."],
			"pedagang": ["Papan baru: 'Penempa Heaven-Mending Sword'. Aku tidak menaikkan harga. Aku sedang sakit, mungkin."],
			"melati": ["..."]},
		"done": [
			{"jam": 0.27}, {"gambar": "cg_akhir"},
			"Kau terlambat. Tiga orang murid baru sudah menunggu sejak subuh. Salah satunya menyentuh kuali. Ia masih bersin asap.",
			{"w": "", "t": "Di pelataran, anak-anak duduk bersila dengan kaki kesemutan dan wajah sangat serius. Di kolam, ikan mas berbelang naik ke permukaan, lalu turun lagi."},
			{"jika": "akhir_damai", "isi": [{"w": "", "t": "Di dapur, seorang laki-laki berjubah abu-abu belajar membuat teh yang encer. Ia tidak banyak bicara. Setiap pagi ia menyeduh tiga cangkir: satu untuk bangku basah, satu untuk makam di bukit, dan satu untuk siapa saja yang kebetulan lewat."}],
				"lain": [{"w": "", "t": "Di bukit ada tiga makam sekarang, berjajar. Setiap pagi ada yang menaruh teh di sana. Kau tidak pernah bertanya siapa. Mungkin semuanya."}]},
			{"jika": "pasangan:laras", "isi": [{"w": "laras", "t": "Dua puluh delapan lentera di beranda. Aku sudah menghitungnya. Kau mau menghitung juga?", "r": "senyum"}, {"w": "kau", "t": "Dua puluh sembilan."}, {"w": "laras", "t": "...Ya. Dua puluh sembilan. Tepat sekali.", "r": "senyum"}]},
			{"jika": "pasangan:bayu", "isi": [{"w": "bayu", "t": "Aku punya lelucon baru. Apa bedanya aku dan pedangku? Pedangku akhirnya punya sarung. Aku akhirnya punya rumah.", "r": "senyum"}, {"w": "", "t": "Itu bukan lelucon. Kau tidak memberitahunya."}]},
			{"jika": "pasangan:kirana", "isi": [{"w": "kirana", "t": "Aku menulis daftar baru! Hal-hal yang ingin kulakukan. Baru sampai nomor tiga ratus dua belas. Nomor satu: ini. Bangun, lalu kau ada.", "r": "senyum"}]},
			{"jika": "!pasangan", "isi": [{"w": "", "t": "Seseorang sudah menaruh cangkirmu di beranda. Lalu orang lain menambahkan kue. Lalu orang ketiga duduk di sebelahmu tanpa alasan. Kau tidak pernah sempat merasa sendirian; mereka terlalu berisik."}]},
			{"w": "", "t": "Bangku itu masih basah. Kau duduk juga. Seorang anak mendekat, menatap bangku, lalu menatapmu."},
			{"w": "murid", "t": "Master, kita mulai dari mana?"},
			{"pilih": [
				{"t": "Dari yang paling sulit. Duduk diam.", "isi": [{"w": "murid", "t": "...Itu saja?"}, {"w": "kau", "t": "Itu saja. Sini, duduk. Bangkunya basah, tapi kau akan terbiasa."}]},
				{"t": "Dari teh.", "isi": [{"w": "murid", "t": "Encer atau pahit?"}, {"w": "kau", "t": "Encer. Kalau kau mau tahu sebabnya, ceritanya panjang."}]}]},
			{"w": "", "t": "Hujan mulai turun, minta izin dulu. Kau mengangguk."},
			{"gambar": ""}, {"set": "tamat"}]},
]
