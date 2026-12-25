extends RefCounted
## Bab 10: Pasar Tidak Pernah Tidur. Format: CERITA.md. Benang merah dan rahasia: RANCANGAN.md bagian 6 dan 7.
const JUDUL := "Pasar Tidak Pernah Tidur"
const QUESTS := [
	{"id": "dapur_kosong", "title": "Dapur Kosong", "desc": "Bangun Spirit Rice Field di Cloudrest Peak (150 spirit stone dari kas sekte dan 10 Ironwood), lalu tugaskan murid di sana lewat panel sekte supaya ada yang menanam. Setelah sawahnya jadi, temui Old Gu.", "type": "sekte", "what": "bangunan:sawah", "goal": 1, "npc": "gutao",
		"reward": {"stone": 500, "beras": 30, "garam": 5, "xp": 9000},
		"say": {
			"fangyu": ["Seumur hidup aku makan nasi, Master, tapi baru tahu nasi itu asalnya dari lumpur. Di pulau kan semuanya dari laut. Kutanya He Shi kapan padinya menggigit umpan. Dia nggak jawab."],
			"qiaoqiao": ["Orang-orangan sawahnya sudah jadi. Mukanya kubuat mirip Master. Burungnya tidak takut. Mereka malah mendekat, kayaknya mau curhat."],
			"gutao": ["Persediaan beras cukup untuk tujuh hari, Ketua. Kalau He Shi ikut makan, tiga hari. Kita harus punya sawah sendiri.", "Sawahnya butuh seratus lima puluh spirit stone dari kas dan sepuluh Ironwood. Jangan lupa beri petugas. Padi tidak menanam dirinya sendiri, sudah pernah kutunggu."],
			"heshi": ["Lapar. Tapi bisa tahan."],
			"yuze": ["Di tempat lamaku, nasi datang sendiri ke meja. Aku tidak pernah tahu ada orang yang menanamnya. Jangan bilang siapa-siapa aku baru tahu."],
			"xiaoman": ["Tadi pagi He Shi makan empat mangkuk, terus lihat dasar kuali, terus lihat aku. Aku takut, Master."]},
		"done": [
			{"w": "", "t": "Sawah pertama Cloudrest selesai. He Shi mencangkul lurus tanpa bicara. Di sebelahnya, Ling Yuze berdiri di lumpur dengan jubah sutra digulung sampai lutut, memegang sebatang bibit padi seperti memegang ular."},
			{"w": "yuze", "t": "Aku menguasai tujuh jurus api. Tujuh! Dan sekarang ada kodok di dalam sepatuku.", "r": "marah"},
			{"w": "heshi", "t": "Kodoknya bagus. Tanda airnya bersih."},
			{"w": "yuze", "t": "...Oh. Benarkah? Kalau begitu biar di situ dulu."},
			{"jika": "sekte:tokoh:fangyu:1", "isi": [
				{"w": "", "t": "Di sudut sawah, Qiao Qiao menurunkan pot kecil yang dia bawa dari pulau. Isinya bibit dari peti yang dulu terdampar bersama badai, yang tutupnya bercap gerbang Cloudrest."},
				{"w": "qiaoqiao", "t": "Di pulau dia hidup, tapi kelihatan terpaksa. Baru tiga hari kena tanah sini, sudah keluar tunas baru. Aku tidak mau menyimpulkan apa-apa. Tapi dia kelihatan pulang."},
				{"w": "gutao", "t": "Tunas, satu. ...Belum kucatat dulu. Nanti dia grogi."}]},
			{"w": "gutao", "t": "Jadi beras aman. Tapi garam habis, kertas habis, dan teh tinggal cukup untuk satu orang yang tidak terlalu haus. Itu semua tidak tumbuh di sawah. Kita harus ke Dewmarket City."},
			{"w": "", "t": "Bunyi mengunyah di dekat pintu berhenti. Xiaoman menaruh bakpaonya. Bakpao yang masih utuh."},
			{"w": "xiaoman", "t": "Dewmarket? Aduh, kayaknya aku nggak enak badan. Uhuk. Master saja yang pergi sama Yuze. Dia kan belum pernah lihat pasar.", "r": "kaget"},
			{"w": "gutao", "t": "Di antara kita, cuma kamu yang tahu harga semua barang di sana."},
			{"w": "xiaoman", "t": "Aku tahu harganya soalnya aku nggak pernah bayar!"},
			{"pilih": [
				{"t": "Ada yang kamu takuti di sana?", "isi": [{"w": "xiaoman", "t": "Takut? Nggak. Cuma ada, ya, beberapa orang yang kangen aku. Kira-kira empat puluh orang. Sebagian bawa pentungan."}]},
				{"t": "Kalau ada yang menagih, tagihnya ke aku.", "isi": [{"w": "", "t": "Xiaoman menatapmu seolah kamu baru saja bicara bahasa lain."}, {"w": "xiaoman", "t": "Master jangan ngomong gitu ke orang Dewmarket. Mereka itu mencatat, lho."}]}]},
			{"jika": "sekte:tokoh:fangyu:1 & sekte:rintis:bertahan:2", "w": "fangyu", "t": "Pentungan doang? Kami pernah menahan sebarisan orang berjubah hitam di gerbang Morning Dew, lho. Nanti yang bawa pentungan kuikat saja di tiang jemuran."},
			{"w": "xiaoman", "t": "Ya udah, aku ikut! Tapi aku jalan di belakang Master. Kalau Master tiba-tiba nggak lihat aku, berarti aku lagi baik-baik saja."}]},

	{"id": "dewmarket", "title": "Kota yang Tidak Tidur", "desc": "Pergi ke Dewmarket City, satu daerah di sebelah timur Cloudrest Peak.", "type": "go", "what": "w73", "npc": "", "peta": "w73",
		"reward": {"stone": 400, "teh": 5, "xp": 9000},
		"say": {
			"gutao": ["Dewmarket City ada di timur, satu daerah dari sini. Jalan terus ke tepi peta. Jangan beli apa pun yang penjualnya bilang 'khusus untuk Ketua'."],
			"xiaoman": ["Ke timur, Master. Aku ikut dari belakang. Atau dari atap. Lihat nanti."]},
		"done": [
			{"w": "", "t": "Dewmarket City. Lentera di mana-mana, padahal belum gelap. Tukang bakpao berteriak, tukang obat berteriak lebih keras, dan seekor kambing berteriak paling keras. Kota kecil ini belajar jadi kota besar dengan cara tidak pernah tidur."},
			{"w": "", "t": "Di papan pengumuman ada selebaran: 'DICARI, PENCOPET. HADIAH 12 SPIRIT STONE.' Gambarnya anak perempuan dengan mata juling dan hidung sebesar terong."},
			{"w": "xiaoman", "t": "Dua belas?! Cuma DUA BELAS? Kambing itu saja harganya dua puluh! Terus hidungku nggak kayak gitu! Siapa yang gambar ini? Aku mau komplain!", "r": "marah"},
			{"w": "", "t": "Semua orang menoleh. Xiaoman langsung bersembunyi di belakang jubahmu."},
			{"w": "xiaoman", "t": "...Sudah pada nggak lihat? Oke. Dasarnya sama kayak pasar mana pun, Master: beli di tempat yang bikin, jual di tempat yang nggak punya. Garam di sini murah, di Bamboo Rain City mahal. Yang beda cuma ukurannya."},
			{"jika": "sekte:tokoh:fangyu:1", "isi": [
				{"w": "xiaoman", "t": "Kata Fang Yu, di pulau Master jualan ke nelayan yang bawa receh. Di sini ada juragan yang beli segudang sebelum sarapan. Uangnya jauh lebih banyak, tapi satu kota pun bisa kehabisan uang kalau Master jual semua sekaligus."},
				{"w": "xiaoman", "t": "Jadi bagi ke beberapa kota. Pasar sebesar ini kayak kambing tadi, Master. Bisa ditarik, asal jangan disentak."}],
			"lain": [
				{"w": "xiaoman", "t": "Tapi jangan borongan. Makin banyak Master beli, harganya makin naik, dan makin banyak Master jual, makin jatuh. Pasar itu kayak kambing tadi. Jangan ditarik sekaligus."}]},
			{"w": "", "t": "Kamu mencoba membeli sekeranjang garam. Penjualnya melihat jubahmu, melihat auramu, lalu tersenyum lebar. Harga yang dia sebut cukup untuk membeli pantainya sekalian."},
			{"w": "xiaoman", "t": "Tuh, kan. Jubah Master kelihatan mahal, jadi garamnya ikut mahal. Kalau mau tahu harga yang benar, Master harus berhenti kelihatan kayak Master.", "r": "senyum"}]},

	{"id": "topeng", "title": "Pelajaran Jadi Bukan Siapa-siapa", "desc": "Menyamarlah satu kali di benua. Buka panel sekte, pilih penyamaran, lalu pakai salah satu topeng. Tiap topeng mengubah harga dan sambutan orang.", "type": "sekte", "what": "menyamar", "goal": 1, "npc": "",
		"reward": {"stone": 400, "xp": 9000},
		"say": {
			"fangyu": ["Aku mau ikut nyamar juga, Master! Kata Xiaoman aku cocoknya nyamar jadi nelayan. Aku kan memang nelayan. ...Oh. Dia ngejek, ya?"],
			"xiaoman": ["Buka panel sekte, Master, cari bagian penyamaran, terus pilih mau jadi siapa. Buat pemula, jadi pengemis atau kuli panggul saja. Bangsawan itu susah, harus bisa jalan sambil kecewa."],
			"gutao": ["Ketua mau berdandan jadi pengemis? Silakan. Dengan keadaan kas kita sekarang, itu bukan penyamaran."]},
		"done": [
			{"jam": 0.86}, {"gambar": "cg_b10_1"},
			{"jika": "sekte:tokoh:fangyu:1", "isi": [
				{"w": "xiaoman", "t": "Kata Fang Yu, Master pernah menyusup ke kemah Void Robes? Itu sih gampang, mukanya ketutup kerudung. Di sini mukanya kelihatan semua, Master. Jadi yang harus nyamar itu mukanya sekalian."}]},
			{"w": "", "t": "Malam itu Xiaoman mengitarimu tiga kali, seperti pembeli memeriksa kuda. Dia menarik kerahmu, mengusap abu ke pipimu, lalu mengerutkan kening."},
			{"w": "xiaoman", "t": "Bajunya sudah cocok. Berdirinya belum. Master berdiri kayak orang yang yakin bakal diberi jalan. Coba berdiri kayak orang yang biasa minta maaf."},
			{"w": "", "t": "Kamu membungkukkan bahu sedikit. Seketika itu juga seorang pelayan menabrakmu, tidak minta maaf, dan terus berjalan. Dia bahkan tidak menoleh."},
			{"w": "xiaoman", "t": "Nah! Sempurna! Sekarang Master nggak kelihatan!", "r": "senyum"},
			{"w": "", "t": "Harga garam turun separuh. Tukang bakpao berhenti memanggilmu juragan. Orang-orang membicarakan rahasia mereka tepat di depanmu, karena mereka kira tidak ada siapa-siapa di situ."},
			{"w": "xiaoman", "t": "Seru, kan? Orang itu nggak lihat muka, Master. Mereka lihat sepatu. Kalau sepatunya jelek, mukanya nggak usah ada juga nggak apa-apa."},
			{"w": "", "t": "Dia mengatakannya sambil tertawa. Lalu dia melihat seorang anak kecil bersepatu robek tidur di samping tong, dan tawanya berhenti sebentar."},
			{"w": "xiaoman", "t": "Dulu aku nggak butuh topeng. Musim dingin, umur sembilan, aku tidur persis di situ. Tiga hari demam. Orang melangkahi aku. Mereka nggak jahat, kok. Cuma nggak lihat.", "r": "sedih"},
			{"pilih": [
				{"t": "(Beli dua bakpao, taruh di dekat anak itu.)", "isi": [{"w": "xiaoman", "t": "Jangan ditaruh di dekat tangannya. Nanti dia bangun, kaget, terus lari. Taruh agak jauh, seolah ada yang lupa."}, {"w": "", "t": "Dia memindahkan bakpao itu sejengkal, dengan sangat hati-hati. Lalu dia diam agak lama, seperti baru teringat pada sesuatu yang lain."}, {"w": "xiaoman", "t": "...Tua bangka itu. Selama ini bakpaonya juga selalu ditaruh agak jauh."}]},
				{"t": "Sekarang aku melihatmu.", "isi": [{"w": "xiaoman", "t": "Ih. Apaan sih, Master. Geli."}, {"w": "", "t": "Dia membetulkan topengnya sampai menutupi seluruh muka, dan baru melepasnya lagi dua jalan kemudian."}]},
				{"t": "Kalau begitu tugas kita jelas: melihat yang tidak dilihat orang.", "isi": [{"w": "xiaoman", "t": "Wah, bagus tuh kalimatnya. Tulis di gerbang. Biar yang baca pada mikir, terus dompetnya... bercanda! Bercanda, Master!", "r": "senyum"}]}]},
			{"gambar": ""},
			{"w": "xiaoman", "t": "Oke, pelajaran selesai. Sekarang kita cari duit yang halal. Aku belum pernah coba. Katanya lebih capek."}]},

	{"id": "lapak", "title": "Uang yang Halal", "desc": "Kumpulkan laba dagang 1.500 spirit stone. Bawa hasil ladang sekte ke Dewmarket City atau Nine Veins Port, buka lapak dari layar pasar, dan jual sisanya ke pedagang. Mau antar kota? Beli di provinsi penghasilnya, jual di provinsi lain. Contohnya garam dari Nine Veins Port ke Bamboo Rain City.", "type": "sekte", "what": "untung", "goal": 1500, "npc": "",
		"reward": {"stone": 700, "kertas": 20, "xp": 10000},
		"say": {
			"wei": ["Garam itu dagangan paling jujur, Nak. Dijilat sekali langsung ketahuan. Ambil dari sini, bawa ke kota yang jauh dari laut. Kalau ada yang bilang kemahalan, suruh dia makan sup tanpa garam tiga hari."],
			"baoshan": ["Laba seribu lima ratus. Kalau untungmu dua per barang, itu tujuh ratus lima puluh barang, atau satu barang yang benar di kota yang benar. Aku menyarankan yang kedua. Yang pertama pegal."],
			"xiaoman": ["Jangan jual di kota yang sama dengan tempat belinya, Master, pasti rugi. Kota tetangga yang masih satu provinsi juga sama saja harganya. Bawa ke provinsi lain. Kalau harganya sudah turun, ganti barang, atau tunggu besok.", "Barang kecil yang mahal enak dibawa. Beras murah, tapi semua orang butuh. Pelan-pelan saja."],
			"gutao": ["Beras, teh, dan herba dari ladang kita juga boleh dijual, Ketua. Yang penting jangan sampai kuali kita ikut terjual."],
			"bibisun": ["Mau cari untung? Beli garam di sini, bawa ke Bamboo Rain City atau Ledger City. Orang sana kalau lihat garam matanya sampai basah. Ya, habis itu asinnya jadi gratis."],
			"heshi": ["Bisa angkut. Banyak."]},
		"done": [
			{"w": "", "t": "Laba dagang pertama sektemu lewat dari seribu lima ratus. Old Gu menghitungnya tiga kali, lalu keluar sebentar untuk menghirup udara."},
			{"w": "gutao", "t": "Kolom ini belum pernah kupakai. 'Keuntungan'. Aku sampai lupa cara menulisnya."},
			{"w": "", "t": "Xiaoman menerima upah pertamanya, setumpuk kecil spirit stone. Dia memegangnya lama sekali dan tidak bercanda. Paginya ranjangnya kosong. Jendelanya terbuka, dan upahnya ikut hilang."},
			{"w": "yuze", "t": "Sudah kuduga. Pencopet ya tetap pencopet. ...Dia tidak meninggalkan pesan? Coba dicari di bawah bantalnya. Sudah kucari, sih."},
			{"w": "heshi", "t": "Pulang."},
			{"w": "yuze", "t": "Dari mana kamu tahu?"},
			{"w": "heshi", "t": "Bakpaonya belum habis."},
			{"w": "", "t": "Lewat tengah malam Xiaoman muncul di tangga gunung. Kakinya lecet, sakunya kosong, dan di tangannya ada kertas berisi empat puluh tiga nama. Empat puluh dua sudah dicoret."},
			{"w": "xiaoman", "t": "Aku bayar semua orang yang pernah kucopet. Tukang ikan yang paling parah, dia malah nangis, terus aku dikasih ikan. Kan jadinya aku utang lagi.", "r": "senyum"},
			{"w": "kau", "t": "Yang satu belum dicoret itu siapa?"},
			{"w": "", "t": "Senyumnya hilang. Dia melipat kertas itu kecil-kecil, lalu menyodorkan selebaran lelang dari Heavenly Ledger Pavilion. Barang ketujuh dilingkari: 'Papan kayu tua, asal Cloudrest. Bertulisan.'"},
			{"w": "xiaoman", "t": "Itu papan nama sekte kita yang lama, Master. Yang hilang dari gerbang. Kita harus ambil sebelum dibeli orang. Soal kenapa bisa ada di sana... nanti aku cerita. Habis lelang. Aku janji.", "r": "sedih"}]},

	{"id": "lelang", "title": "Barang Ketujuh", "desc": "Datang ke balai lelang di Dewmarket City dan temui Jin Fugui, ketua Heavenly Ledger Pavilion.", "type": "talk", "npc": "fugui", "peta": "w73",
		"reward": {"stone": 800, "tinta": 6, "embun_awan": 1, "xp": 12000},
		"say": {
			"xiaoman": ["Balai lelangnya di Dewmarket City, Master. Yang jaga mimbar itu Jin Fugui sendiri. Orangnya nggak pernah bohong, makanya semua orang takut."],
			"gutao": ["Papan nama lama? Ada yang menjualnya? ...Tidak. Aku tidak ikut. Ada sapu yang harus kuperbaiki. Pergilah."]},
		"done": [
			{"gambar": "cg_b10_2"},
			{"w": "", "t": "Balai lelang penuh. Dengan atau tanpa topeng, tidak ada satu pun yang mengenalmu, jadi penjaga pintu memberimu bangku di belakang tiang. Barang ketujuh naik ke mimbar: papan kayu retak, tulisannya hampir habis."},
			"Barang ketujuh. Aku jujur saja: kayunya lapuk, bekas dipakai alas tidur, dan tidak ada gunanya. Harga pembuka sama dengan modal kami: dua bakpao. Jangan tertawa. Aku selalu jujur soal modal.",
			{"w": "", "t": "Semua orang tertawa. Cuma Xiaoman yang tidak."},
			{"w": "", "t": "Kamu mengangkat tangan. Di barisan depan, seorang pemuda berjubah merah menoleh, melihat bangkumu di belakang tiang, dan tertawa. Feng Shao, tuan muda Red Kite Sect. Kipasnya bergambar dirinya sendiri."},
			{"w": "", "t": "\"Cloudrest? Yang isinya copet, kuli, sama tukang sapu itu? Dua ratus spirit stone! Mau kujadikan papan pijakan jamban. Biar akhirnya ada tamu yang menginjak Cloudrest!\" Seisi balai tertawa lagi, lebih keras."},
			{"w": "xiaoman", "t": "Master... pinjam sepatu Master sebentar. Mau kulempar.", "r": "marah"},
			{"pilih": [
				{"t": "Lima ribu.", "isi": [
					{"w": "", "t": "Balai itu senyap. Feng Shao berteriak enam ribu. Kamu bilang tujuh. Dia berteriak sepuluh ribu, sampai berdiri di kursinya. Lalu kamu menurunkan tangan dan menyeruput teh."},
					{"w": "kau", "t": "Silakan. Jamban semahal itu memang pantas untuk Tuan Muda."},
					{"w": "", "t": "Jin Fugui menggeser satu biji sempoa. Tuan Muda, katanya, silakan bayar di muka. Feng Shao membuka kantongnya, menghitung, lalu menghitung lagi. Isinya empat ratus dua belas. Kipasnya jatuh."}]},
				{"t": "(Lepaskan auramu. Sedikit saja.)", "isi": [
					{"w": "", "t": "Kamu tidak bicara. Kamu hanya berhenti menahannya. Semua cangkir di balai itu berdenting bersamaan, api lilin merunduk ke arahmu, dan burung di luar berhenti berkicau."},
					{"efek": "guncang"},
					{"w": "", "t": "Feng Shao masih mau tertawa, tapi lututnya sudah duduk lebih dulu. Para pengawalnya baru sadar, orang di belakang tiang itu sebenarnya bisa membuat balai ini tidak punya tiang."},
					{"w": "kau", "t": "Aku mau papannya. Dan aku mau kamu minta maaf ke tukang sapu kami. Dia menjaga tempat itu lebih lama dari umurmu."}]},
				{"t": "Xiaoman, menurutmu isi kantong uangnya berapa?", "isi": [
					{"w": "xiaoman", "t": "Yang di pinggang? Dari bunyinya sih kerikil semua. Aku hafal bunyi itu, Master, dulu aku juga begitu.", "r": "senyum"},
					{"w": "", "t": "Semua orang menatap kantong Feng Shao. Jin Fugui memintanya, dengan sangat sopan, untuk membuktikan. Dia memerah, memucat, lalu mendadak ingat ada layangan yang harus diterbangkan."},
					{"w": "xiaoman", "t": "Kerikil bukan dosa, kok, Tuan Muda! Asal jangan dipakai buat beli jamban!"}]}]},
			{"gambar": ""},
			{"w": "", "t": "Tidak ada yang tertawa lagi. Jin Fugui turun dari mimbar dan duduk di depanmu, di bangku belakang tiang itu. Dia menatapmu seperti menatap angka yang jawabannya tidak cocok."},
			"Enam belas tahun aku menilai orang, dan aku mendudukkanmu di belakang tiang. Itu salah hitung. Aku tidak suka salah hitung. Jadi mari kubetulkan harganya.",
			{"jika": "sekte:tokoh:fangyu:1", "isi": [
				{"w": "fugui", "t": "Padahal aku sudah diperingatkan. Juru hitungku, Bao Shan, pulang sesudah sebelas tahun hilang. Dia membawa buku dagang dari sebuah pulau, dan namamu ada di hampir tiap halaman. Di pinggirnya dia menulis, 'Yang ini timbangannya jujur.'"},
				{"w": "fugui", "t": "Kukira dia masih mabuk laut. Jadi nama dagangmu sebenarnya sampai di sini lebih dulu daripada kamu. Aku saja yang salah menaruhnya di rak dongeng."}]},
			"Aturan rumah lelangku: kalau penawar tertinggi gugur, barang dilepas sepuluh kali modal. Papan ini kami beli tiga tahun lalu, dari seorang anak perempuan yang kehujanan. Dia minta dua bakpao.",
			{"w": "", "t": "Di sebelahmu, Xiaoman berhenti bernapas."},
			"Berarti harganya dua puluh bakpao. Bayar di gerobak depan, yang isi kacang. Oh ya, anak itu sempat bertanya apakah papannya boleh ditebus nanti. Kucatat juga. Aku mencatat semuanya.",
			{"w": "xiaoman", "t": "Itu aku, Master. Waktu itu papannya sudah jatuh di rumput. Aku belum bisa baca. Kukira cuma kayu. Aku lapar sekali... Baru sesudah jadi murid aku tahu itu tulisannya apa.", "r": "sedih"},
			{"pilih": [
				{"t": "Kamu sendiri yang membawanya pulang. Ayo, bantu angkat.", "isi": [{"w": "", "t": "Dia memeluk papan yang lebih tinggi dari badannya itu dan tidak membiarkan siapa pun membantunya. Dari belakang, papan itu seperti berjalan sendiri sambil tersedu."}]},
				{"t": "Dua bakpao? Kamu ditipu. Minimal tiga.", "isi": [{"w": "", "t": "Dia tertawa, lalu tawanya berubah jadi tangis di tengah jalan, dan dia marah-marah karenanya."}, {"w": "xiaoman", "t": "Jangan ngelucu waktu orang lagi mengaku dosa, dong, Master!", "r": "sedih"}]},
				{"t": "Old Gu harus tahu. Dari mulutmu sendiri.", "isi": [{"w": "xiaoman", "t": "Aku tahu. Dia nulis papan itu di bukunya, Master. Hurufnya paling besar. Aku pernah ngintip, kueja pelan-pelan. Habis itu aku nggak bisa tidur.", "r": "sedih"}]}]},
			{"w": "", "t": "Waktu papan itu diangkat, kamu melihat bagian belakangnya. Ada goresan pisau, berbaris seperti daftar: 'Setoran ke atas, tahun pertama, lunas. Tahun kedua, lunas.' Terus begitu sampai baris terakhir."},
			{"w": "", "t": "'Tahun ini kami tidak mau bayar lagi.' Dan di pojok paling bawah, dengan tulisan yang berbeda dan jauh lebih tua: 'Bangku, satu. Buatan sendiri. Agak miring. Y.C.'"},
			"Setoran ke atas. Aku sudah membaca semua buku besar di benua ini, tapi belum pernah melihat akun itu. Siapa pun penagihnya, dia tidak pernah memberi kwitansi. Itu membuatku tidak nyaman.",
			"Satu nasihat, gratis, jadi pakailah baik-baik. Jangan jualan sambil berlari. Punya kios sendiri, biar uang yang datang kepadamu. Lagi pula aku ingin tahu, sampai berapa angkamu bisa naik."]},

	{"id": "kios_sendiri", "title": "Harga Dua Bakpao", "desc": "Bangun Market Street di Cloudrest Peak. Naikkan dulu Main Hall ke tingkat 2, lalu siapkan 1.200 spirit stone di kas sekte, 60 Ironwood, dan 40 Cloud Stone. Setelah jadi, temui Old Gu.", "type": "sekte", "what": "bangunan:pasar", "goal": 1, "npc": "gutao",
		"reward": {"stone": 1000, "core2": 1, "embun_awan": 2, "xp": 12000},
		"say": {
			"gutao": ["Main Hall harus tingkat dua dulu, Ketua. Setelah itu Market Street: seribu dua ratus dari kas, enam puluh Ironwood, empat puluh Cloud Stone.", "Papan yang kemarin dibawa pulang itu? Sudah kulihat. Sementara kusandarkan di gudang. Aku sedang sibuk."],
			"xiaoman": ["Aku belum bilang ke Old Gu, Master. Tiap mau ngomong, dia lagi nyapu. Tiap dia berhenti nyapu, aku yang kabur."],
			"yuze": ["Kios itu harus punya penjaga yang tampan. Aku tidak menawarkan diri. Aku cuma menyebutkan fakta."],
			"heshi": ["Pondasi beres. Jangan lompat-lompat."]},
		"done": [
			{"w": "", "t": "Market Street dibuka pagi-pagi. Tukang bakpao Dewmarket pindah duluan, disusul penjual ijuk, lalu kambing yang harganya dua puluh itu, entah milik siapa. Untuk pertama kalinya sejak empat ratus tahun, Cloudrest berisik."},
			{"w": "pedagang", "t": "Selamat, Bos! Aku jauh-jauh menyeberang cuma buat ini. Ingat, hari pertama jangan kasih diskon. Hari kedua juga. Kalau ada yang menawar, pura-pura sakit perut. Eh, itu siapa yang kasih bonus?! Berhenti!", "r": "senyum"},
			{"jika": "sekte:tokoh:fangyu:1", "isi": [
				{"w": "", "t": "Di kios paling pojok, Qiao Qiao menjual boneka bambu. Yang paling laku boneka seorang ketua sekte dengan kepala agak kebesaran."},
				{"w": "qiaoqiao", "t": "Itu Master. Kepalanya besar supaya pikirannya muat. Harganya dua keping. Kalau pembelinya kenal Master, tiga."}]},
			{"w": "", "t": "Di tengah keramaian itu, Xiaoman berdiri di depan Old Gu sambil memeluk papan nama tua. Dia sudah berlatih kalimatnya semalaman. Yang keluar cuma separuh."},
			{"w": "xiaoman", "t": "Papannya... yang jual dulu... aku. Ditukar bakpao. Dua. Aku nggak tahu itu apa. Kamu nyariin ini tiga tahun, terus tiap hari aku makan bakpaomu dan aku nggak bilang...", "r": "sedih"},
			{"w": "", "t": "Old Gu membuka bukunya. Dia membalik ke halaman tiga tahun lalu dan memutarnya supaya bisa dibaca. Yuze membacakannya dari balik bahu, pelan."},
			{"w": "yuze", "t": "'Papan nama. Diambil anak kecil yang tidur di reruntuhan timur. Ditukar dua bakpao. Malam itu dia makan. Tidak rugi.'"},
			{"w": "xiaoman", "t": "Kamu... dari dulu sudah tahu?", "r": "kaget"},
			"Aku mengikutimu sampai Dewmarket. Kukira kamu mau menjualnya ke tukang kayu bakar. Waktu kulihat kamu makan sambil gemetar, aku pulang. Besoknya aku mulai membuat bakpao.",
			"Papan bisa dibuat lagi. Yang mau pulang ke sini tidak bisa dibuat. Aku cuma tukang sapu, tapi hitungan semudah itu aku bisa.",
			{"w": "", "t": "Xiaoman menangis dengan suara yang jelek sekali, persis di depan pembeli pertama. He Shi memayunginya dengan talam. Jenderal berkokok ke siapa saja yang berani menonton."},
			{"jika": "pasangan:laras", "isi": [{"w": "laras", "t": "Aku pernah ada di posisi dia, lho. Berdiri di depan orang yang udah aku curi, terus nggak dimarahin. Rasanya malah lebih sakit. Tapi sakitnya yang bikin sembuh. Makasih, ya, buat yang dulu itu.", "r": "senyum"}]},
			{"jika": "pasangan:bayu", "isi": [{"w": "bayu", "t": "Mataku kemasukan debu. Di puncak gunung memang banyak debu. ...Kamu tidak perlu membenarkannya. Tetapi kalau kamu punya sapu tangan, aku mau pinjam.", "r": "sedih"}]},
			{"jika": "pasangan:kirana", "isi": [{"w": "kirana", "t": "Jadi bakpao bisa dipakai untuk bilang sayang? Di istanaku tidak ada yang memberi tahu. Tunggu di sini, ya. Aku mau beli delapan. Semuanya untukmu.", "r": "senyum"}]},
			{"jika": "pasangan:lian", "isi": [{"w": "lian", "t": "Di istana, kehilangan satu papan nama bisa membuat orang dihukum sekampung. Di sini ditulis 'tidak rugi'. Aku mau menyalin halaman itu. Ada beberapa menteri yang perlu membacanya.", "r": "senyum"}]},
			{"jika": "pasangan:shuo", "isi": [{"w": "shuo", "t": "Bakpaonya kurang garam, tapi aku tidak akan bilang ke orang tua itu hari ini. Besok kuajari dia bikin yang isi daging. Hari ini, biar aku yang jaga kios. Kamu temani mereka.", "r": "senyum"}]},
			{"jika": "!pasangan", "isi": [{"w": "", "t": "Kamu berdiri agak jauh, menjaga kios sendirian supaya mereka tidak terganggu. Tidak lama kemudian He Shi datang membawakanmu bakpao, menaruhnya agak jauh di meja, lalu pergi tanpa berkata apa-apa."}]},
			"Sudah. Menangisnya dilanjutkan nanti malam, kucatat jamnya. Papan lamanya kupasang di dalam aula, menghadap ke belakang, supaya daftar setoran itu tidak hilang lagi. Aku ingin tahu siapa yang dulu menagih kita.",
			"Sekarang urusan kios. Pembeli bertanya, pil buatan kita manjur atau tidak. Kubilang manjur. Mereka tanya buktinya. Mereka melihat ke Ketua."]},

	{"id": "jual_pil", "title": "Bukti yang Bisa Dilihat", "desc": "Racik True Marrow Pill (3 Cloud Dew, 1 Earth Beast Core, 30 Spirit Dew Grass, 15 Clear Jade Lotus) di Alchemy Pavilion atau di Madam Su, lalu terobos ke True Immortal. Setelah itu temui Old Gu.", "type": "stage", "goal": 27, "npc": "gutao",
		"reward": {"stone": 1500, "p_latih": 1, "p_heal2": 2, "xp": 14000},
		"say": {
			"gutao": ["Cloud Dew jatuhnya di provinsi Cloudrest, jadi carilah di sekitar sini. Earth Beast Core dari siluman benua, kadang juga dijual di kota. Kalau meraciknya bukan di Madam Su, kita perlu Alchemy Pavilion.", "Kalau mau menerobos, tolong agak jauh dari genteng."],
			"xiaoman": ["Aku sudah pasang taruhan Master berhasil. Taruhannya bakpao. Banyak. Jadi tolong, ya."],
			"yuze": ["True Immortal itu tubuhnya berhenti menua. Aku mau juga, tapi nanti, sesudah aku mencapai umur yang paling tampan. Kira-kira besok.", "Omong-omong, Falling Sun Seal itu jurus kebanggaan Golden Crow. Murid di sana baru boleh menyentuhnya sesudah sepuluh tahun. Di Dao Tree-mu ([pohon]) letaknya di cabang Vermilion Flame, tinggal dibuka. Aku tidak iri. Aku cuma menyebutkannya dua kali sehari."],
			"heshi": ["Semangat. Master.", "Bawa dua senjata. Satu siaga. Kalau yang satu tidak mempan, [ganti]. Jangan dipaksa. Aku pernah memaksa. Batunya menang."],
			"alkemis": ["Pil dari benua? Coba sini resepnya. Hm. Tulang jadi abadi, darah jadi baru. Bahannya taruh di situ, dan jangan menerobos dalam keadaan lapar. Dengar, ya?"]},
		"done": [
			{"w": "", "t": "Sembilan petir turun di depan mata seluruh pasar. Kamu masih berdiri di tengah asapnya. Rambutmu berdiri, bajumu berlubang, dan tubuhmu tidak akan pernah lebih tua daripada hari ini."},
			"Genteng, enam puluh satu. Jendela, empat. Kios bakpao selamat, tapi bakpaonya matang semua. Itu kucatat sebagai jasa.",
			{"jika": "sekte:tokoh:fangyu:1", "isi": [
				{"w": "", "t": "Petir kesembilan sempat meleset ke sudut sawah, tepat ke tunas dari peti yang ditanam Qiao Qiao. Waktu asapnya menipis, yang berdiri di situ sudah pohon setinggi pinggang. Di dahannya tergantung satu buah yang bersinar."},
				{"w": "qiaoqiao", "t": "Bibit itu menyeberangi badai dua kali, terus disambar petir. Sekarang dia berbuah. Aku tidak menangis. Ini asap."}],
			"lain": [
				{"w": "", "t": "Petir kesembilan sempat meleset ke belakang aula, tepat ke tunggul pohon tua yang puluhan tahun lalu tumbang. Waktu asapnya menipis, dari tunggul itu tumbuh satu dahan baru, dan di dahannya tergantung satu buah yang bersinar."}]},
			{"w": "gutao", "t": "Dao Fruit. Aku menyapu di bawah pohon itu dari muda, Ketua, dan mengira sudah melihat buahnya yang terakhir. Makanlah, itu punyamu. ...Halaman ini tidak kuberi judul kerugian."},
			{"w": "", "t": "Kali ini rasanya segar, seperti air hujan yang pertama. Kamu mendapat satu Dao Point. Bijinya kamu serahkan ke He Shi, dan dia langsung menggali lubang tanpa disuruh."},
			{"set": "buah_dao_6"},
			{"w": "", "t": "Sebelum asapnya hilang, antrean pembeli pil sudah sampai ke gerbang. Xiaoman berteriak menyebut harga. Yuze berdiri di depan kios dengan pose terbaiknya, dan ternyata memang manjur."},
			{"w": "xiaoman", "t": "Habis! Semuanya habis, Master! Ada nenek-nenek yang beli pil Qi buat sapinya! Kubilang itu bukan buat sapi, dia bilang, 'Kamu belum kenal sapiku.'", "r": "senyum"},
			{"w": "", "t": "Malamnya kalian makan nasi putih. Cuma nasi, sedikit garam, dan ikan dari tukang ikan yang dulu dicopet. Entah kenapa, sejak jadi True Immortal, rasanya enak sekali."},
			{"pilih": [
				{"t": "Dulu aku ingin naik setinggi-tingginya. Sekarang aku ingin nambah nasi.", "isi": ["Boleh. He Shi, geser sedikit dari kualinya."]},
				{"t": "Kalau tubuhku berhenti menua, bagaimana dengan kalian?", "isi": [{"w": "", "t": "Meja itu hening sebentar. Old Gu mengambilkanmu sepotong ikan, bagian yang tidak ada durinya."}, "Kami menua. Kamu mencatat. Atau kalian ikut naik, dan aku yang menua sendirian. Umurku memang sudah lewat separuh jalan waktu kamu datang. Makan dulu. Nanti dingin."]}]},
			"Satu masalah lagi, Ketua. Pesanan naik, ladang bertambah, dan yang bekerja cuma segini. Orang sudah mulai antre di gerbang. Kita butuh lebih banyak ranjang.",
			"Anehnya, menurut sandal di depan asrama, orang kita sudah lebih banyak dari yang ada di buku. Mungkin aku salah hitung. Aku tidak pernah salah hitung."]},
]
