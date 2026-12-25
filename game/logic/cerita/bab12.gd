extends RefCounted
## Bab 12: Tetangga yang Menagih. Format: CERITA.md. Benang merah dan rahasia: RANCANGAN.md bagian 6 dan 7.
## Hitungan yang harus tetap cocok: 300 orang Cloudrest = 148 papan nama + 40 naik perahu (bab 9) + 112 lewat Willow Bridge.
## Bendera obor_willow: Willow Bridge sendiri yang menyerang. Tanpa itu penyerangnya orang bayaran, karena pemain sudah berteman, berperang, atau menaklukkan mereka.
const JUDUL := "Tetangga yang Menagih"
const QUESTS := [
	{"id": "tagihan", "title": "Tol Langit", "desc": "Liu Sanqian, ketua Willow Bridge Sect, datang ke Cloudrest Peak membawa gulungan tagihan yang panjangnya sampai ke tangga. Temui dia di pelataran.", "type": "talk", "npc": "liusan",
		"reward": {"stone": 800, "teh": 10, "xp": 32000},
		"say": {
			"gutao": ["Ada tamu, Ketua. Namanya Liu Sanqian, dari Willow Bridge di sebelah barat. Dia menagih kita. Aku sudah menawarinya teh, dan dia menagih ongkos meminumnya."],
			"xiaoman": ["Master, orang yang bawa gulungan panjang itu aneh, deh. Bajunya bagus, tapi ujung lengannya ditambal dari dalam. Biar nggak kelihatan orang. Coba Master ajak ngomong."],
			"heshi": ["Tamu. Gulungannya kena lumpur. Jenderal yang injak. Maaf."],
			"yuze": ["Di sekte lamaku, tamu seperti itu dibiarkan berdiri tiga jam dulu di luar. Jangan ditiru. Temui saja dia."]},
		"done": [
			{"jika": "!sekte:tetangga:willow:1", "isi": ["Aku tahu, aku tahu, urusan sekte kita berdua sedang tidak enak. Tapi tagihan itu tidak kenal perang. Anggap saja aku datang sebagai buku."]},
			"Tetanggaku yang baik! Akhirnya! Selamat atas sektenya yang baru! Aku datang membawa ucapan selamat, dan sedikit tagihan. Yang ucapan selamat gratis.",
			{"w": "", "t": "Dia melepas gulungannya. Kertas itu menggelinding menuruni tangga, melewati He Shi, melewati ayamnya, dan baru berhenti di gerbang."},
			"Pasal satu, tol langit. Setiap pagi ada awan lewat di atas jembatanku, terus mendarat di gunungmu. Lewat ya lewat, dong. Tiga ratus sekian awan setahun.",
			{"w": "kau", "t": "Kamu menagih awan?"},
			"Awannya nggak punya kantong. Jadi kutagih yang menerima. Nah, pasal dua ini yang serius. Utang lama. Aku bawa bukunya, asli, turun-temurun, jangan disentuh.",
			{"w": "", "t": "Bukunya memang tua sekali. Tintanya luntur kena air, banyak hurufnya tinggal separuh. Kamu cuma sempat membaca 'Cloudrest', 'seratus dua belas orang', dan 'belum', sebelum dia menutupnya lagi."},
			"Seratus dua belas orang menyeberang jembatan kami malam-malam, dan BELUM BAYAR. Empat ratus tahun, Tetangga! Dua belas turunan keluarga Liu mewariskan kekesalan ini. Aku sendiri latihan kesal dari umur enam tahun.",
			{"w": "gutao", "t": "Seratus dua belas. Tuan yakin angkanya?", "r": "kaget"},
			"Keluarga Liu tidak pernah salah hitung orang! ...Kenapa kamu melihatku begitu, Kek?",
			{"w": "gutao", "t": "Tidak apa-apa. Aku cuma sedang mengurangi sesuatu di kepala."},
			{"pilih": [
				{"t": "Ini tiga ratus dulu, dari kas. Kita bicarakan sisanya baik-baik.", "jika": "sekte:kas:300", "sekte": {"kas": -300, "hubungan": {"willow": 8}}, "isi": ["Kamu... bayar? Langsung? Dua belas turunan, dan baru kali ini ada yang bayar.", {"w": "", "t": "Dia menghitung uangnya dengan tangan gemetar. Bukan gemetar orang senang. Gemetar orang yang menghitung dan tahu jumlahnya masih kurang."}]},
				{"t": "Awanmu tadi pagi menjatuhkan hujan di jemuran kami. Itu ada dendanya.", "sekte": {"hubungan": {"willow": -3}}, "isi": ["Denda?! Itu... itu bukan awanku! Awan yang basah bukan awanku!", {"w": "xiaoman", "t": "Lho, tadi katanya semua awan lewat jembatan Bapak?", "r": "senyum"}, "...Anak ini siapa yang mengajari?"]},
				{"t": "Kenapa kamu sebenarnya butuh uang secepat ini?", "isi": [{"w": "", "t": "Mulutnya terbuka, dan sebentar saja wajah pedagangnya hilang. Di baliknya ada orang yang sudah lama tidak tidur."}, "Siapa bilang butuh? Aku cuma rajin. Orang rajin memang matanya merah."]}]},
			"Pokoknya kuberi waktu sampai bulan mati. Kalau tidak dibayar, ya, jangan salahkan aku. Aku ini orangnya baik. Yang tidak baik itu tanggalnya.",
			{"w": "", "t": "Dia menggulung tagihannya sambil berjalan mundur, tersandung He Shi, minta maaf pada ayamnya, lalu pergi. Xiaoman menunggu sampai dia hilang di tikungan."},
			{"w": "xiaoman", "t": "Oke, jangan marah dulu. Tanganku tadi jalan sendiri. Ini jatuh dari saku dalamnya. Yang ditambal itu."},
			{"w": "", "t": "Selembar surat. Isinya cuma satu baris: 'Pajak matahari naik dua kali lipat. Bulan mati, atau jembatanmu kami jadikan kayu bakar.' Segelnya lilin merah, dicap gambar matahari kecil."},
			{"jika": "sekte:tokoh:fangyu:1", "isi": [
				{"w": "fangyu", "t": "Matahari itu lagi, Master! Yang ada di panji perompak di pantai kita! Kukira mereka cuma menyasar!", "r": "kaget"},
				{"w": "qiaoqiao", "t": "Aku menyimpan sobekannya, buat baju boneka. Boleh dibandingkan. ...Iya. Sama."}]},
			{"w": "", "t": "Ling Yuze yang tadinya mengintip dari belakang pilar mendadak menutup kerah jubahnya. Dia pergi tanpa berkata apa-apa. Malam itu lampu di kamarnya ada lima."},
			{"w": "gutao", "t": "Golden Crow Sect. Jauh di selatan, tapi tangannya sampai ke sini. Orang yang ditagih akan menagih yang di bawahnya, Ketua. Dan dia mengira yang di bawahnya itu kita."},
			{"w": "gutao", "t": "Dia tidak akan datang sendirian lagi. Kita punya sapu, dua belas. Orang yang bisa jaga malam, nol. Sebaiknya angkanya dibalik."},
			{"jika": "sekte:tokoh:fangyu:1", "isi": [
				{"w": "fangyu", "t": "Aku bisa jaga malam, Kek! Di pulau aku sering ronda."},
				{"w": "gutao", "t": "Semalam kamu ronda di atas gerobak jerami, dan kamu mendengkur. Tetap nol."}]}]},

	{"id": "tangan_kosong", "title": "Dua Belas Sapu", "desc": "Siapkan penjaga sebelum bulan mati. Bangun Guard Barracks di Cloudrest Peak (Main Hall harus tingkat 2), lalu rekrut sampai ada 25 prajurit di rumah lewat bagian perang di panel sekte. Setelah itu temui Old Gu.", "type": "sekte", "what": "prajurit", "goal": 25, "npc": "gutao",
		"reward": {"stone": 1200, "p_luka": 3, "xp": 34000},
		"say": {
			"gutao": ["Satu barak tingkat satu muat dua puluh lima orang, jadi pas. Baraknya sembilan ratus spirit stone dari kas, lima puluh Ironwood, lima puluh Cloud Stone. Habis itu orangnya direkrut lewat panel sekte.", "Kalau Main Hall belum tingkat dua, naikkan dulu. Kalau kas kosong, setor dari dompetmu. Aku tahu dua-duanya menyakitkan."],
			"xiaoman": ["Aku bisa jaga malam, kok! Aku kan biasa kerja malam. Eh, maksudku, dulu. Tapi kalau yang datang seratus orang, aku cuma bisa mengambil dompetnya, bukan mengusirnya."],
			"heshi": ["Barak. Batunya kuangkat. Orangnya, Master yang cari."],
			"yuze": ["Kalau yang datang orang Golden Crow sungguhan, dua puluh lima itu cuma pemanasan buat mereka. Tapi mereka tidak akan datang sendiri. Mereka tidak pernah mengotori tangan untuk uang sekecil ini."]},
		"done": [
			{"w": "", "t": "Dua puluh lima orang berbaris di depan barak. Lebih tepatnya, dua puluh lima orang berdiri di tempat yang berbeda-beda sambil merasa sudah berbaris."},
			"Sudah kudata. Sembilan bekas pengawal kafilah. Lima petani. Sebelas orang bekas penjaga tol Willow Bridge.",
			{"w": "kau", "t": "Sebelas orang dari Willow Bridge? Mereka pindah ke sini?"},
			"Gaji mereka telat empat bulan. Mereka tidak marah pada Liu Sanqian. Katanya orang itu sampai menjual kasurnya sendiri untuk membayar separuhnya. Habis itu tidak ada lagi yang bisa dijual.",
			{"w": "yuze", "t": "Pegang tombaknya jangan seperti pegang jemuran! Kaki dibuka! Bukan selebar itu! Kalian ini mau perang atau mau melahirkan?", "r": "marah"},
			{"w": "yuze", "t": "Spear itu menang dari jauh. Kalau tiga musuh sudah menempel di badanmu, yang kamu pegang tinggal tiang jemuran. Jadi rapatkan barisan, dan jaga yang di sebelahmu!", "r": "marah"},
			{"w": "yuze", "t": "Master juga, jangan cuma menonton. Di cabang Spear ada jurus Forest of Spears. Satu orang menjatuhkan tombak sebaris. Kita ini sedang kekurangan orang, jadi menurutku cocok."},
			{"w": "", "t": "Tidak ada yang menyuruh Yuze melatih mereka. Dia di sana sejak subuh. Kalau ditanya, katanya dia cuma tidak tahan melihat sesuatu dikerjakan dengan jelek."},
			{"jam": 0.86}, {"gambar": "cg_b12_1"},
			{"w": "", "t": "Lalu bulan mati datang. Dari atas gerbang, kamu melihatnya lebih dulu sebagai satu titik kuning di jalan barat. Lalu sepuluh. Lalu ratusan. Barisan obor itu meliuk naik di kaki gunung seperti ular yang tidak ada ekornya."},
			{"w": "xiaoman", "t": "Itu... itu enam ratus, Master. Aku berhenti menghitung di enam ratus. Kita dua puluh lima sama sapu.", "r": "kaget"},
			{"jika": "sekte:tokoh:fangyu:1", "isi": [
				{"w": "qiaoqiao", "t": "Waktu di pulau, yang datang satu perahu."},
				{"w": "fangyu", "t": "Terus kita menang, kan? Bilang kita menang, Qiao Qiao."},
				{"w": "qiaoqiao", "t": "Menang. Tapi ini bukan satu perahu."}]},
			{"w": "gutao", "t": "Dua belas sapu. Satu patah tadi pagi."},
			{"w": "qian7", "t": "Orangnya seratus empat."},
			{"w": "", "t": "Semua terlonjak. Qi An berdiri di antara kalian dengan sepatu penuh lumpur. Tidak ada yang tahu sejak kapan dia di situ. Tidak ada juga yang tadi sadar dia pergi."},
			{"w": "qian7", "t": "Aku tadi berjalan di tengah barisan mereka. Nggak ada yang nanya aku siapa. Satu orang membawa enam obor, dipasang di bambu. Yang di belakang malah kambing. Kambingnya kasihan, kepanasan."},
			{"w": "xiaoman", "t": "KAMBING?! Aku tadi hampir nulis surat wasiat gara-gara kambing?!", "r": "marah"},
			{"jika": "ingat_qian", "isi": [
				{"w": "kau", "t": "Qi An, kamu tidak apa-apa? Itu berbahaya sekali."},
				{"w": "qian7", "t": "...Nggak apa-apa. Makasih sudah nanya. Sebenarnya di pinggir jalan ada orang bertopeng putih, yang dari Fogbell itu. Dia nggak ikut rombongan mereka. Dia cuma berdiri, terus nyapa namaku lagi. Nanti kuceritakan kalau aku sudah mengerti dia maunya apa."}],
			"lain": [
				{"w": "", "t": "Qi An masih mau mengatakan sesuatu. Tapi Xiaoman sudah berteriak, Yuze sudah berlari, dan semua orang membicarakan kambing. Dia menunggu sebentar, lalu menutup mulutnya lagi."}]},
			{"gambar": ""},
			{"jika": "sekte:tetangga:willow:1 & !sekte:hubungan:willow:40", "isi": [
				{"w": "gutao", "t": "Panji hijau, gambar dedalu. Itu Liu Sanqian. Berarti dia memang tidak dapat uangnya."}, {"set": "obor_willow"}],
			"lain": [
				{"w": "gutao", "t": "Tidak ada panji dedalu. Itu bukan orang Willow Bridge. Golden Crow menyewa penagih lain, dan mereka mulai dari rumah yang kelihatannya paling baru."}]},
			{"w": "gutao", "t": "Mereka berkemah di bawah dan naik dua hari lagi. Bawa prajurit dan murid yang kuat pulang ke rumah. Kalau Ketua ada di sini waktu mereka tiba, kita semua lebih tenang. Aku juga, sedikit."},
			{"jika": "obor_willow", "isi": [{"sekte": {"ancam": {"faksi": "willow", "wilayah": "w63", "hari": 2, "daya": 0.65}}}],
				"lain": [{"sekte": {"ancam": {"faksi": "", "wilayah": "w63", "hari": 2, "daya": 0.65}}}]}]},

	{"id": "malam_obor", "title": "Malam Seribu Obor", "desc": "Pertahankan Cloudrest Peak dari rombongan pembawa obor. Mereka tiba dua hari lagi. Tunggu di rumah supaya kamu bisa ikut bertempur, dan panggil pulang murid yang sedang bertugas jauh. Kalau kalah, mereka datang lagi beberapa hari kemudian dengan kekuatan lebih kecil. Setelah menang, temui Old Gu.", "type": "sekte", "what": "bertahan_misi", "goal": 1, "npc": "gutao",
		"reward": {"stone": 1500, "p_heal": 6, "xp": 45000},
		"say": {
			"fangyu": ["Tali di tangga itu aku yang ikat, Master. Simpul nelayan, makin ditarik makin kencang. Waktu di pulau cuma buat satu perahu perompak, sekarang kubikin sebelas. Jangan dicoba, ya. Aku sudah, dan aku baru dilepas tadi pagi."],
			"gutao": ["Hari serangannya ada di panel sekte, di bagian perang. Kalau malas menunggu, bersemedi saja di rumah, nanti kubangunkan. Outer Gate & Wall juga membantu, dan tembok tidak pernah minta gaji.", "Kalau malam pertama kita kalah, ya, kita sapu lagi. Mereka juga capek. Yang kedua biasanya lebih sedikit."],
			"xiaoman": ["Aku udah nyiapin tali di tangga, ember di atas pintu, sama kacang di lantai. Master jangan lewat tangga timur, ya. Sama tangga barat. Sama pintu."],
			"heshi": ["Gerbang, aku yang jaga. Batu itu aku yang bawa. Tidak boleh patah lagi.", "Aku belajar Black Tortoise Shell. Tempurungnya jadi. Jenderal di dalam."],
			"yuze": ["Aku di depan. Bukan karena peduli, ya. Di depan lampunya paling banyak."],
			"qian7": ["Aku menghafal wajah mereka. Yang di kanan membawa lukisan kecil anaknya. Tolong jangan dipukul terlalu keras."]},
		"done": [
			{"w": "", "t": "Pagi sesudahnya, halaman kalian penuh bambu gosong, sandal sebelah, dan sebelas ekor kambing yang memutuskan tidak mau pulang."},
			"Kerugian malam ini. Genteng, dua puluh. Pintu dapur, satu. Penyebabnya bukan musuh. Penyebabnya kacang Xiaoman.",
			{"w": "xiaoman", "t": "Tapi berhasil, kan?! Tiga orang jatuh! Oke, satunya Yuze.", "r": "senyum"},
			{"w": "", "t": "Tujuh orang tertangkap di kebun belakang. Mereka tidak lari karena perut mereka terlalu lapar. Waktu He Shi mendekat, yang paling tua menutup kepala dengan tangan."},
			{"w": "heshi", "t": "...Bubur?"},
			{"w": "", "t": "He Shi menyodorkan panci. Mereka makan tanpa mengangkat muka. Ternyata tidak satu pun dari mereka pendekar. Mereka petani dari pinggir sungai, dibayar semangkuk nasi per orang untuk membawa obor dan kelihatan banyak."},
			{"jika": "obor_willow", "isi": [
				{"w": "", "t": "Yang paling tua akhirnya bicara. Katanya Ketua Liu sendiri ikut jalan di barisan depan, memikul bambu paling berat, dan semalaman bilang maaf ke setiap orang yang tersandung."},
				{"w": "", "t": "Katanya juga, begitu melihat anak-anak Cloudrest di atas tembok, Ketua Liu berhenti lama sekali. 'Kukira isinya orang kaya,' katanya. 'Ternyata isinya sama seperti kita.'"}],
			"lain": [
				{"w": "", "t": "Yang paling tua akhirnya bicara. Yang menyewa mereka orang berjubah merah dengan cap matahari. Willow Bridge juga ditagih orang yang sama, katanya, dan malam itu Liu Sanqian berdiri di jembatannya menahan mereka lewat selama satu jam."},
				{"w": "", "t": "'Dia cuma sendirian, Ketua. Dia teriak-teriak soal tarif. Kami semua disuruh bayar tol satu-satu. Kami jadi telat, dan obornya tinggal separuh waktu sampai di sini.'"}]},
			{"pilih": [
				{"t": "Beri mereka beras, lalu antar pulang.", "sekte": {"gudang": {"beras": -20}, "nama": 6, "setia": 2}, "isi": [{"w": "gutao", "t": "Beras, dua karung, untuk orang yang semalam mau membakar kita. ...Sudah kutulis di kolom perbaikan. Di kolom kerugian rasanya kurang cocok."}]},
				{"t": "Kalian boleh kerja di sini kalau mau. Gajinya tidak telat.", "sekte": {"prajurit": 7, "nama": 3}, "isi": [{"w": "", "t": "Ketujuh orang itu saling pandang. Yang paling tua bertanya pelan apakah makannya memang tiap hari. He Shi mengisi lagi mangkuknya. Itu jawabannya."}]},
				{"t": "Kambingnya kutahan. Orangnya boleh pulang.", "sekte": {"gudang": {"daging": 12}, "setia": 3}, "isi": [{"w": "xiaoman", "t": "Yes! Eh, yang itu jangan disembelih, ya. Yang itu sudah kukasih nama.", "r": "senyum"}, {"w": "gutao", "t": "Semuanya sudah dia kasih nama, Ketua."}]}]},
			"Satu hal lagi. Selama gunung ini berdiri sendirian, siapa pun yang butuh uang akan naik ke sini. Rumah di ujung jalan selalu paling gampang ditagih. Kita perlu punya tetangga yang sepihak."]},

	{"id": "jembatan_willow", "title": "Lebih dari Satu Gunung", "desc": "Kuasai satu daerah di luar Cloudrest Peak, supaya semuanya jadi 2. Buka peta benua, pilih daerah di sebelah rumahmu, lalu kirim prajurit dan murid. Paling gampang yang tak bertuan, seperti Dewmarket City. Kalau milik sekte lain, nyatakan perang dulu. Setelah itu temui Old Gu.", "type": "sekte", "what": "wilayah", "goal": 2, "npc": "gutao",
		"reward": {"stone": 1500, "beras": 40, "xp": 40000},
		"say": {
			"gutao": ["Daerah tak bertuan bukan berarti kosong. Biasanya ada bandit yang sudah betah. Lihat dulu perkiraan menangnya di panel sebelum mengirim orang, dan sisakan penjaga di rumah.", "Kalau peluangnya jelek, tambah prajurit atau ajak murid yang kuat. Kalau bekalnya kurang, itu urusan kas. Semuanya selalu jadi urusan kas."],
			"xiaoman": ["Ambil Dewmarket, Master! Aku kenal semua gangnya. Aku juga kenal semua orang yang nyariin aku di sana. ...Yang lain juga bagus, sih."],
			"yuze": ["Di sekte lamaku, merebut daerah itu dirayakan tiga hari. Yang daerahnya direbut tidak diundang. Dulu kupikir itu lucu."]},
		"done": [
			{"w": "", "t": "Sejak kalian punya daerah di luar gunung, tiap pagi ada antrean di depan aula. Bukan antrean orang mau melawan. Antrean orang yang membawa keluhan."},
			"Sumur kering, satu. Batas sawah, empat. Suami hilang, satu, tapi istrinya minta jangan dicari. Selamat, Ketua. Punya daerah itu ternyata begini.",
			{"w": "", "t": "Yang paling depan seorang nenek membawa kantong kecil. Dia menumpahkan isinya ke mejamu: beberapa keping spirit stone, satu kancing, dan sebutir telur."},
			{"w": "", "t": "'Ini tol untuk lewat depan gerbang, Ketua,' katanya. 'Sisanya bulan depan. Tolong jangan pintunya yang diambil. Kemarin-kemarin yang diambil pintunya.'"},
			{"pilih": [
				{"t": "Tidak ada tol, Nek. Telurnya dibawa pulang.", "sekte": {"resah": -8, "nama": 5}, "isi": [{"w": "", "t": "Nenek itu tidak pergi-pergi. Rupanya dia menunggu jebakannya. Setelah lama tidak ada apa-apa, dia menaruh telur itu di sebelah Jenderal, menepuk kepalanya, dan pulang."}, {"w": "heshi", "t": "Jenderal jantan, Nek."}]},
				{"t": "Pajak tetap ada, tapi sedikit, dan sumurnya kami perbaiki dulu.", "sekte": {"resah": -4, "kas": 200, "nama": 3}, "isi": [{"w": "", "t": "Nenek itu memandangmu curiga. 'Sumurnya dulu, baru bayar?' Kamu mengangguk. Dia berpikir, lalu mengambil lagi uangnya dan meninggalkan kancingnya sebagai jaminan."}, "Kancing, satu. Kucatat sebagai kepercayaan. Belum pernah ada kolomnya, jadi baru saja kubuat."]},
				{"t": "Duduk dulu, Nek. Sudah sarapan?", "sekte": {"resah": -6, "setia": 2}, "isi": [{"w": "", "t": "Tidak ada kursi lain di aula, jadi He Shi mengangkat bangku besi dari luar dan menaruhnya di depan meja. Nenek itu duduk. Di belakangnya, seluruh antrean ikut mencari sesuatu untuk diduduki."}, "Perlu bangku lagi. Banyak. Kenapa aku tidak pernah memikirkan ini selama empat puluh tahun?"]}]},
			{"w": "", "t": "Antreannya baru habis menjelang sore. Old Gu menutup bukunya, lalu membukanya lagi. Dari tadi dia seperti mau bilang sesuatu."},
			"Ketua. Kalau orang lain saja sudah mulai kita beri tempat duduk... ada sekumpulan orang yang sudah lebih lama menunggu. Mereka di kamarku. Maksudku, di bawah kasurku. Lebih gampang kalau Ketua lihat sendiri nanti. Tapi mereka butuh atap dulu."]},

	{"id": "papan_leluhur", "title": "Yang Tidur di Bawah Kasur", "desc": "Old Gu meminta satu atap lagi, bukan untuk murid. Bangun Ancestral Hall di Cloudrest Peak: 500 spirit stone dari kas sekte, 30 Ironwood, dan 30 Cloud Stone. Setelah jadi, temui Old Gu.", "type": "sekte", "what": "bangunan:leluhur", "goal": 1, "npc": "gutao",
		"reward": {"stone": 1200, "embun_awan": 2, "xp": 40000},
		"say": {
			"gutao": ["Ancestral Hall. Lima ratus spirit stone, tiga puluh Ironwood, tiga puluh Cloud Stone. Raknya biar aku yang buat. Ukurannya sudah kuhafal."],
			"xiaoman": ["Master, Old Gu bikin rak dari tadi malam. Diketok, diukur, dibongkar, diketok lagi. Kutanya buat apa, dia bilang buat tamu. Tamu apaan yang ditaruh di rak?"],
			"heshi": ["Tukangnya kurang batu. Kuambilkan. Untuk ini, yang paling halus."]},
		"done": [
			{"musik": "duka"}, {"jam": 0.8},
			{"w": "", "t": "Old Gu keluar dari kamarnya mendorong gerobak. Isinya papan-papan kayu kecil, dibungkus kain satu per satu, diikat dengan tali ijuk. Dia mendorongnya pelan sekali, padahal jalannya rata."},
			"Papan nama orang Cloudrest. Dulu berserakan di bawah reruntuhan. Tiap musim hujan ada yang busuk, jadi kukumpulkan. Yang tulisannya hilang kutulis ulang. Seratus empat puluh delapan.",
			{"w": "kau", "t": "Empat puluh tahun kamu simpan? Kenapa tidak bilang dari awal?"},
			"Waktu Ketua datang belum ada atapnya. Masa tamu disuruh berdiri di hujan.",
			{"w": "", "t": "Satu per satu kalian menaruhnya di rak. Xiaoman yang biasanya cerewet membaca tiap nama keras-keras, dan kalau tulisannya susah, dia mengulanginya sampai benar."},
			{"w": "xiaoman", "t": "Yang ini umurnya sembilan belas. ...Sama kayak aku. Di bawahnya ditulis, 'Suka mencuri kue persembahan.' Ih. Aku suka orang ini.", "r": "sedih"},
			{"jika": "sekte:tokoh:fangyu:1", "isi": [
				{"w": "", "t": "Old Gu membuka daftar mangkuk dari peti yang dulu sampai ke pulau, lalu mencocokkannya dengan papan-papan itu. 'Shan, dua mangkuk.' Papannya ada. 'Luo, satu mangkuk.' Ada juga."},
				{"w": "gutao", "t": "Empat puluh kali kusalin daftar ini, Ketua. Baru sekarang aku tahu si Shan yang makan dua mangkuk itu umurnya enam belas. Pantas. Lagi tumbuh."},
				{"w": "qiaoqiao", "t": "Aku akan mengukir mangkuk kecil di bawah tiap papan. Shan kuberi dua."}]},
			{"w": "", "t": "Di dasar gerobak masih ada satu papan. Namanya sudah tidak ada. Bukan pudar, tapi dikerok orang, dalam sekali, sampai kayunya berlubang. Yang tersisa cuma satu goresan kecil di sudut, mirip awan."},
			"Yang itu tidak kuhitung. Bukan leluhur, bukan juga bukan. Ada yang sangat menyayangi orang ini, lalu sangat marah kepadanya. Aku tidak tahu siapa. Tapi kubuang juga tidak tega.",
			{"pilih": [
				{"t": "Taruh di sudut. Mungkin suatu hari ada yang ingat namanya.", "set": "papan_dikerok", "isi": ["Baik. Di sudut, menghadap jendela. Kalau dia orang jahat, setidaknya dia lihat pemandangan."]},
				{"t": "Balikkan saja papannya, sampai kita tahu ceritanya.", "set": "papan_dikerok", "isi": [{"w": "", "t": "Old Gu membalik papan itu menghadap dinding. Malamnya, entah kenapa, papan itu sudah menghadap ke depan lagi. Tidak ada yang mengaku menyentuhnya."}]}]},
			"Sekarang bagian yang mengganggu tidurku. Orang Cloudrest dulu tiga ratus. Papannya cuma seratus empat puluh delapan. Empat puluh naik perahu Auntie Sun, itu sudah ketemu, berkat Ketua. Sisanya seratus dua belas.",
			"Empat puluh tahun kucari papan mereka. Kukira aku kurang teliti. Itu kerugian paling besar di bukuku, dan aku tidak pernah berani menuliskannya. ...Lalu orang jembatan itu datang dan menyebut angka yang sama persis.",
			{"jika": "sekte:gugur:1", "isi": [{"w": "", "t": "Di rak paling bawah, Old Gu menyisakan tempat. Di situ sudah ada papan yang kayunya masih muda. Murid kalian sendiri. Dia mengelapnya sedikit lebih lama daripada yang lain."}]},
			{"w": "", "t": "Masih ada satu tempat kosong di rak tengah, persis setinggi mata. Old Gu memberimu sebuah papan polos dan kuas. Dia tidak bertanya untuk siapa."},
			{"pilih": [
				{"t": "(Tulis nama Elder Ruan.)", "set": "papan_ranu", "isi": [{"w": "", "t": "Kamu menulis 'Ruan', lalu di bawahnya, 'Penjaga gerbang. Suka hujan, tidak bisa membedakan teh.' Old Gu membacanya, lalu keluar. Dia kembali membawa secangkir teh encer dan menaruhnya di depan papan itu."}, "Sesama penjaga. Aku mengerti orang ini."]},
				{"t": "(Biarkan kosong. Elder Ruan sudah punya bangku di rumah.)", "isi": [{"w": "kau", "t": "Orang yang kupikirkan sudah punya tempat. Bangku basah, di seberang laut."}, "Kalau begitu yang ini untuk nanti. Semoga lama sekali kosongnya."]}]},
			{"musik": ""},
			{"jika": "pasangan", "isi": [{"w": "", "t": "Waktu kamu keluar, orang yang kamu sayangi sudah menunggu di tangga membawa jubah hangat. Kalian duduk sebentar di situ tanpa bicara. Dari dalam masih terdengar Xiaoman membaca nama."}],
				"lain": [{"w": "", "t": "Waktu kamu keluar, He Shi sudah duduk di tangga. Dia menggeser badannya, memberi tempat. Kalian duduk sebentar tanpa bicara. Dari dalam masih terdengar Xiaoman membaca nama."}]},
			"Ketua. Kalau sempat ke Willow Bridge... aku mau lihat buku tua orang itu. Sekali saja. Yang ada tulisan 'belum' itu."]},

	{"id": "tetangga_baru", "title": "Belum", "desc": "Jalan ke Willow Bridge, satu daerah di sebelah barat Cloudrest Peak, lalu temui Liu Sanqian di jembatannya.", "type": "talk", "npc": "liusan", "peta": "w53",
		"reward": {"stone": 2000, "teh": 15, "beras": 40, "tom3": 1, "xp": 55000},
		"say": {
			"gutao": ["Ke barat, Ketua, satu daerah saja. Jalan sampai tepi peta. Aku tidak ikut. Kalau ternyata angkanya cuma kebetulan, aku lebih suka mendengarnya sambil duduk."],
			"xiaoman": ["Mau ke tempat Pak Liu? Bilangin, suratnya masih di aku. Eh, jangan deh. Taruh aja di kantongnya, pelan-pelan. Master udah kuajari, kan?"]},
		"done": [
			{"gambar": "cg_b12_2"},
			{"w": "", "t": "Liu Sanqian berdiri di tengah jembatan dedalu sambil memegang piring. Isinya kue, disusun tinggi sekali. Kelihatannya dia sudah berdiri di situ dari pagi, dan kelihatannya dia hampir pulang tiga kali."},
			{"jika": "obor_willow", "isi": [
				"Ini kue. Buatan sendiri. Bukan sogokan. Ya, sogokan sedikit. Yang malam itu... kambingnya ide pamanku. Obornya ideku. Malunya punyaku semua."],
			"lain": [
				"Ini kue. Buatan sendiri. Malam itu aku sudah coba menahan mereka, sungguh. Kutagih tol satu-satu, sampai suaraku habis. Tapi mereka tetap lewat. Maaf."]},
			{"jika": "!sekte:tetangga:willow:1", "isi": ["Soal sekteku dan sektemu, itu urusan ketua dengan ketua, hari ini jangan dibahas. Hari ini aku datang sebagai orang yang dua belas turunan salah baca buku."]},
			{"w": "", "t": "Kamu menggigit kuenya. Keras seperti genteng, dan asin. Dia salah ambil toples gula. Dia memandangimu dengan penuh harap."},
			{"pilih": [
				{"t": "Enak. Rasanya... teguh pendirian.", "isi": ["Kan! Kata istriku itu cocoknya buat mengganjal pintu! ...Sebentar, itu tadi pujian, kan?"]},
				{"t": "Ini garam, Liu.", "isi": ["Garam? Nggak mungkin. Aku kan... oh. Oh, pantas tadi ikannya manis."]},
				{"t": "(Kunyah terus, sambil mengangguk.)", "isi": [{"w": "", "t": "Butuh waktu lama. Dia menunggu dengan sabar. Gigimu selamat, tapi tidak akan pernah sama lagi."}]}]},
			"Kemarin waktu mengemas barang, bukunya jatuh ke sungai. Kujemur dekat api. Terus tintanya naik lagi, Tetangga. Huruf yang luntur itu kelihatan lagi. Coba baca. Bacakan. Aku sudah baca sendiri sepuluh kali, takutnya aku salah.",
			{"w": "", "t": "Tulisannya kecil dan rapi, tulisan orang yang terburu-buru tapi tidak mau salah: 'Malam keenam. Hujan petir belum berhenti. Menyeberang: seratus dua belas orang Cloudrest. Banyak yang masih anak-anak. Belum...'"},
			{"w": "kau", "t": "'...belum pulang.'"},
			"Belum PULANG. Bukan belum bayar. Leluhurku, Liu Tingfeng, penjaga jembatan. Tiap tahun baru dia buka halaman itu dan menulis lagi di bawahnya. Lihat. Tahun pertama, belum pulang. Tahun kedua, belum pulang. Sampai tulisannya gemetar.",
			{"musik": "duka"},
			"Malam itu ada yang mengejar mereka dari langit. Dia disuruh memotong jembatannya. Dia tidak mau. Dia berdiri di sini, di tempat kamu berdiri sekarang, sampai yang terakhir lewat. Terus dia menghitungnya, biar nanti kalau pulang, ketahuan siapa yang kurang.",
			{"w": "", "t": "Dia mencabut sesuatu dari balik papan jembatan. Sebuah Spear, gagangnya hitam karena tangan orang. Selama ini keluarga Liu memakainya untuk mengganjal pintu loket."},
			"Ini tombaknya. Orang bilang Spear lemah kalau dikepung, dan memang benar. Tapi dia menempuh Dao of the Surrounded General, ujung cabang Spear di Dao Tree. Orang yang di situ malah makin kuat kalau dikerumuni. Padahal kalau lawannya satu, dia payah. Kalah terus sama istrinya.",
			"Empat ratus tahun. Dia menunggu tamu, dan kami yang turunannya mengira dia menagih utang. Aku diajari kesal, Tetangga. Dari umur enam tahun. Padahal seharusnya aku diajari menyiapkan teh.",
			{"w": "", "t": "Dia mengelap mukanya dengan lengan baju yang ditambal dari dalam itu. Lalu dia mengeluarkan kuas dan menyodorkannya kepadamu dengan dua tangan."},
			"Kata Kakek Gu sektemu itu keturunan yang naik perahu. Berarti rombongan yang lain. Tapi buku ini kelamaan sedih. Tolong. Satu baris saja.",
			{"pilih": [
				{"t": "(Tulis: 'Sudah pulang. Rombongan pertama. Maaf lama.')", "set": "buku_pulang", "isi": [{"w": "", "t": "Liu Sanqian membaca baris itu, lalu menangis keras sekali, sampai bebek-bebek di bawah jembatan bubar."}]},
				{"t": "(Tulis: 'Belum semua. Tolong tunggu lagi, ya.')", "set": "buku_menunggu", "isi": [{"w": "", "t": "Liu Sanqian mengangguk berkali-kali. 'Boleh,' katanya serak. 'Menunggu itu keahlian keluarga kami. Cuma kemarin-kemarin salah cara.'"}]}]},
			{"musik": ""},
			"Turunan yang seratus dua belas itu pasti masih ada, di mana-mana, tersebar. Mungkin mereka sendiri tidak tahu. Kalau kamu ketemu orang yang takut hujan tanpa tahu sebabnya, ya, mungkin itu mereka.",
			{"gambar": ""},
			{"jika": "sekte:tetangga:willow:1", "isi": [{"sekte": {"hubungan": {"willow": 35, "redkite": 8}, "kabar": "Willow Bridge menghapus utang empat ratus tahun Cloudrest. Yang tersisa cuma tarif jembatannya."}}],
				"lain": [{"sekte": {"nama": 8, "kabar": "Sebuah buku tua di Willow Bridge akhirnya dibaca dengan benar."}}]},
			"Oh ya. Soal tol langit, itu tetap berlaku, lho. Tapi buat kamu, awan yang kecil-kecil kugratiskan.",
			"Tombaknya bawa sekalian. Keluargaku cuma kuat memikul sempoa. Pakai dari Tas, senjata lamamu jadi cadangan, terus tinggal tekan [ganti] buat menukarnya. Gratis. Tolong catat harinya, soalnya aku tidak akan bilang begitu lagi.",
			{"w": "", "t": "Malamnya, Old Gu mendengarkan ceritamu sambil berdiri. Dia tidak mencatat apa pun. Dia pergi ke Ancestral Hall, menggeser papan-papan di rak, dan mengosongkan satu sisi penuh."},
			{"w": "gutao", "t": "Mereka tidak hilang. Aku tidak kurang teliti. Mereka cuma pergi lewat jembatan. ...Seratus dua belas orang, Ketua. Hidup. Ini pertama kalinya aku senang bukuku salah.", "r": "senyum"}]},
]
