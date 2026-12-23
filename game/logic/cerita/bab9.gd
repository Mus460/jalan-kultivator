extends RefCounted
## Bab 9: Tanah yang Takut Hujan. Format: CERITA.md. Benang merah dan rahasia: RANCANGAN.md bagian 6 dan 7.
const JUDUL := "Tanah yang Takut Hujan"

## Kedatangan He Shi dan Ling Yuze: biasanya lewat obrolan Old Gu, atau di akhir misi "tiga_orang" bila pemain sudah menerima murid lain lebih dulu.
const DATANG_HESHI := [
	{"w": "", "t": "Seorang pemuda berbadan besar menaiki tangga gunung. Di punggungnya ada tiang gerbang batu yang patah, dan di atas tiang itu berdiri seekor ayam jago dengan dada membusung."},
	{"w": "heshi", "t": "Antar."},
	{"w": "gutao", "t": "Kami tidak pesan tiang. ...Sebentar. Ini tiang gerbang kiri kita. Hilang sebelas tahun lalu, sudah kutulis di halaman dua ratus tujuh."},
	{"w": "heshi", "t": "Dari tambang. Bos bilang, pecah saja. Jadi kerikil."},
	{"w": "xiaoman", "t": "Terus kamu gendong sampai sini? Sendirian? Dari tambang? Itu empat hari jalan kaki!", "r": "kaget"},
	{"w": "heshi", "t": "Lima. Jenderal capek."},
	{"w": "", "t": "Dia menurunkan tiang itu tepat di bekas dudukannya. Lalu dia berdiri di sebelahnya. Satu jam. Dua jam. Dia tidak minta upah dan tidak pulang, cuma sesekali melirik asrama, lalu melirik ayamnya."},
	{"w": "gutao", "t": "Dia sudah dipecat. Orang yang membawa pergi batu bosnya tidak bisa balik lagi ke tempat bosnya."},
	{"w": "kau", "t": "Kamu butuh tempat tinggal, ya?"},
	{"w": "heshi", "t": "...Ayam boleh?"},
	{"pilih": [
		{"t": "Boleh. Ayamnya juga boleh masuk.", "isi": [{"w": "", "t": "Bahu He Shi turun, seolah tiang itu baru sekarang benar-benar lepas dari punggungnya."}, {"w": "heshi", "t": "Terima kasih. Master.", "r": "senyum"}, {"w": "gutao", "t": "Kucatat. Penghuni bertambah satu setengah."}]},
		{"t": "Kamu boleh. Soal ayamnya, tanya Old Gu.", "isi": [{"w": "gutao", "t": "Ayam itu makan beras, tapi membangunkan orang tepat waktu. Untung ruginya seri. Boleh."}, {"w": "heshi", "t": "Namanya Jenderal."}, {"w": "", "t": "Jenderal mematuk pena Old Gu, lalu berkokok. He Shi tersenyum sampai telinganya ikut bergerak."}]},
		{"t": "Kenapa tiangnya tidak dipecah saja?", "isi": [{"w": "", "t": "He Shi berpikir lama sekali. Xiaoman sampai sempat duduk, bosan, lalu berdiri lagi."}, {"w": "heshi", "t": "Ada ukirannya. Bunga kecil. Ada yang bikin pelan-pelan. Sayang."}, {"w": "gutao", "t": "...Ambilkan dia selimut yang tebal."}]}]},
	{"sekte": {"murid_tokoh": "heshi"}}, {"set": "ikut_heshi"}]
const DATANG_YUZE := [
	{"w": "", "t": "Menjelang malam, seorang pemuda berjubah sutra bersandar di gerbang. Posenya bagus sekali, seperti sudah dilatih. Sayangnya sepatu kanannya bolong, dan jempolnya kelihatan."},
	{"w": "yuze", "t": "Kalian beruntung. Dua belas sekte berebut ingin mengangkatku jadi murid. Aku kebetulan lewat, kebetulan sedang senggang, dan kebetulan kasihan melihat gerbang kalian."},
	{"w": "xiaoman", "t": "Kebetulan lewat puncak gunung?"},
	{"w": "yuze", "t": "...Aku suka pemandangan. Omong-omong, kamar mana yang lampunya paling banyak? Aku bertanya untuk keperluan membaca."},
	{"w": "heshi", "t": "Bukunya mana?"},
	{"w": "", "t": "Ling Yuze tidak bawa buku. Dia juga tidak bawa tas. Sementara dia mencari jawaban, Xiaoman sudah memegang sebuah lencana emas berbentuk burung gagak. Tidak ada yang melihat kapan dia mengambilnya."},
	{"w": "xiaoman", "t": "Golden Crow Sect. Ini sekte paling kuat di selatan, kan? Orang rela jual sawah biar anaknya masuk sana. Kamu malah keluar?", "r": "kaget"},
	{"w": "yuze", "t": "Kembalikan!", "r": "marah"},
	{"w": "", "t": "Dagunya masih terangkat, tapi tangannya menutup kerah jubah. Di baliknya ada bekas luka bakar yang rapi, berbentuk matahari kecil. Luka serapi itu bukan kecelakaan."},
	{"w": "yuze", "t": "Kalau kalian mau mengembalikanku ke sana, ada hadiahnya. Besar. Aku cuma minta satu hal: bilang dulu ke aku semalam sebelumnya. Jangan mendadak.", "r": "sedih"},
	{"pilih": [
		{"t": "Kamar pojok lampunya tiga. Kutambah satu lagi.", "isi": [{"w": "yuze", "t": "Empat? ...Ya, lumayan. Cukup untuk membaca."}, {"w": "", "t": "Dia berjalan ke asrama dengan langkah seorang juara. Di tikungan yang gelap, langkahnya berubah jadi lari kecil."}]},
		{"t": "Lencananya kusimpan. Yang datang mencarimu berurusan denganku.", "isi": [{"w": "yuze", "t": "Kamu belum tahu siapa mereka. Kalau sudah tahu, kamu pasti menyesal bilang begitu."}, {"w": "kau", "t": "Mungkin. Tapi sekarang makan dulu."}, {"w": "", "t": "Dia mau membalas, tapi perutnya berbunyi lebih dulu, keras sekali. Jenderal sampai menoleh."}]},
		{"t": "Di sini tidak ada jenius. Semua kebagian mengepel.", "isi": [{"w": "yuze", "t": "Mengepel?! Kamu tahu bakatku berapa?", "r": "marah"}, {"w": "gutao", "t": "Kain pelnya di sebelah kiri. Embernya bocor sedikit."}, {"w": "", "t": "Dia mengepel sambil mengomel sampai lantainya mengilap. Sepertinya sudah lama tidak ada yang menyuruhnya melakukan sesuatu yang tidak menyakitkan."}]}]},
	{"sekte": {"murid_tokoh": "yuze"}}, {"set": "ikut_yuze"}]

const QUESTS := [
	{"id": "papan_nama", "title": "Halaman yang Kosong", "desc": "Wen Yu mencarimu. Temui dia di dekat perpustakaan Morning Dew Isle.", "type": "talk", "npc": "kitab", "peta": "embun",
		"reward": {"stone": 500, "p_heal": 4, "xp": 6000},
		"say": {
			"alkemis": ["Dicari Wen Yu, tuh. Tiga hari ini dia mondar-mandir bawa buku yang sama, terus kalau kulihat, bukunya disembunyikan di balik bebek."],
			"pedagang": ["Ketua kita lagi aneh, Bos. Kemarin dia tanya, 'Kalau perahu dipakai jauh sekali, bisa balik lagi nggak?' Kujawab bisa. Eh, dia malah kelihatan kecewa."]},
		"done": [
			"Eh, kamu! Anu, duduk dulu. Jangan. Berdiri saja. Duduk saja, deh. Aku mau tunjukkan sesuatu, tapi janji dulu jangan marah.",
			{"w": "", "t": "Dia mengeluarkan catatan sejarah sekte jilid pertama, yang dulu dierami bebek itu. Halaman belakangnya kosong. Dia meneteskan air hujan ke atasnya, dan garis-garis biru pelan-pelan muncul di kertas."},
			"Lihat! Ini peta! Tintanya cuma kelihatan kalau basah! Pendiri kita kan takut hujan, jadi mereka menyembunyikannya di air. Tempat yang tidak akan pernah berani mereka periksa sendiri!",
			{"w": "", "t": "Petanya menggambarkan daratan besar di seberang laut timur, dibagi sembilan. Di salah satu puncaknya ada gambar gerbang, dan di bawahnya tertulis: 'Cloudrest. Rumah. Jangan pulang selama masih hujan.'"},
			"Nah, itu yang membuatku merinding. Sekte kita bukan didirikan di sini. Mereka lari dari sana, menyeberangi laut, terus badai menutup jalannya empat ratus tahun. Karena hujan! Siapa yang lari sejauh itu cuma karena hujan?",
			{"w": "kitab", "t": "Captain Meng sudah kirim kabar. Sejak kamu menjahit langit, badai di timur itu mereda. Jalannya terbuka lagi. Dan... ini bagian yang jangan marah. Sebenarnya halaman ini sudah basah sejak tiga hari lalu.", "r": "sedih"},
			"Terus kukeringkan lagi. Kukipasi. Soalnya kalau kamu lihat, kamu pasti berangkat. Aku kan ketua, harusnya aku nggak begitu. Tapi kamu baru sebentar di rumah.",
			{"pilih": [
				{"t": "Tiga hari itu enak, kok. Terima kasih sudah menahannya.", "isi": ["Kamu nggak marah? ...Tahu begitu kukipasi seminggu."]},
				{"t": "Aku pergi untuk melihat rumah lama kita, bukan pindah.", "isi": ["Janji, ya. Kutulis, nih. Kalau sudah kutulis, nggak bisa ditarik lagi. Hukumnya begitu. Baru saja kubuat."]},
				{"t": "Ikut saja denganku.", "isi": ["Aku mau! Tapi kalau aku pergi, siapa yang di bangku itu waktu murid-murid pulang? Elder Ruan dulu nggak pernah pergi. Sekarang aku paham kenapa."]}]},
			{"jika": "akhir_damai", "isi": [
				{"w": "arga", "t": "Boleh aku menambahkan sedikit? Waktu tinggal di celah langit, aku bisa melihat daratan itu dari atas. Gelap semua, kecuali satu titik api kecil di sebuah puncak. Tiga puluh tahun aku melihatnya, dan tidak pernah padam."},
				{"w": "arga", "t": "Aku sering bertanya-tanya siapa yang menyalakannya. Kalau kamu bertemu orangnya, sampaikan terima kasihku. Api itu menemaniku."}],
			"lain": [
				{"w": "", "t": "Kamu menyentuh gambar puncak itu. Kertasnya basah dan dingin, tapi satu titik kecil di depan gerbangnya terasa hangat, seperti ada yang sedang menyalakan lampu di sana, sekarang juga."}]},
			{"jika": "pasangan:laras", "isi": [{"w": "laras", "t": "Aku udah beres-beres dari kemarin. Kenapa kaget? Wen Yu itu kalau menyimpan rahasia, telinganya merah. Aku ikut, ya. Rumah sekte ini kan rumahku juga, masa aku nggak boleh lihat yang lamanya.", "r": "senyum"}]},
			{"jika": "pasangan:bayu", "isi": [{"w": "bayu", "t": "Aku sudah menyusun daftar bekal, urut menurut berat. Nomor satu: kamu. Itu bukan lelucon soal berat badan. Maksudku, yang paling penting kubawa adalah... sudahlah. Aku ikut.", "r": "senyum"}]},
			{"jika": "pasangan:kirana", "isi": [{"w": "kirana", "t": "Benua! Itu tanah yang tidak habis kalau dijalani, ya? Aku mau lihat ujungnya. Kalau tidak ada ujungnya, aku mau lihat tengahnya saja. Kita berangkat sekarang, atau aku sempat menghabiskan sup dulu?", "r": "senyum"}]},
			{"jika": "!pasangan", "isi": [{"w": "alkemis", "t": "Ini bekal untuk seminggu. Jangan bilang kebanyakan. Kamu berangkat sendirian, jadi tidak ada yang mengingatkanmu makan. Makanya kutulis di tutupnya: MAKAN."}]},
			{"w": "pedagang", "t": "Bos, ingat bangku besi yang kubuat dulu, yang akhirnya kusimpan di gudang? Sudah kuikat di perahu. Di sini tempatnya sudah diisi bangku basah Elder Ruan. Siapa tahu di sana masih ada tempat kosong."},
			{"set": "benua"}]},

	{"id": "seberang", "title": "Badai yang Minggir", "desc": "Naik Cloud Boat menyeberangi laut timur ke Nine Veins Port, pelabuhan pertama di benua Nine Provinces.", "type": "go", "what": "w83", "npc": "", "peta": "w83",
		"reward": {"stone": 400, "p_qi": 4, "xp": 6000},
		"say": {
			"kitab": ["Halaman petanya sudah kusalin. Yang asli kamu bawa, yang salinan kupegang. Jadi kalau kamu tersesat, aku tahu kamu tersesat di mana. Eh, itu nggak membantu, ya?"],
			"pedagang": ["Perahunya siap, Bos! Tinggal naik Cloud Boat, pilih Nine Veins Port. Aku yang mengemudi. Kalau aku teriak, itu biasa. Kalau aku diam, baru kamu takut."],
			"alkemis": ["Di benua itu katanya ada bahan yang belum pernah kulihat. Bawakan sedikit, ya. Sama dirimu, utuh."]},
		"done": [
			{"gambar": "cg_b9_1"},
			{"w": "", "t": "Badai timur ternyata masih ada: dinding awan hitam setinggi langit. Tapi waktu haluan Cloud Boat mendekat, awan itu berhenti berputar. Lalu pelan-pelan minggir, seperti orang di lorong sempit yang memberi jalan."},
			{"w": "pedagang", "t": "Bos. Badainya barusan mengangguk ke kamu. Aku lihat sendiri. Aku mau muntah dulu, ya, habis itu kita bahas."},
			{"w": "", "t": "Di baliknya terbentang daratan yang tidak ada ujungnya. Gunung bersalju, padang emas, hutan yang lebih luas dari laut. Nine Provinces. Selama ini kalian tinggal di seberangnya, dan tidak ada yang tahu."},
			{"gambar": ""},
			{"w": "", "t": "Nine Veins Port ramai sekali waktu kalian merapat. Lalu sisa awan yang menempel di perahumu menjatuhkan gerimis. Tipis saja. Kira-kira dua puluh tetes."},
			{"efek": "guncang"},
			{"w": "", "t": "Semua orang menjerit. Pedagang meninggalkan dagangannya, ibu-ibu menyambar anaknya, dan seorang prajurit bertombak masuk ke dalam gentong. Dalam sepuluh hitungan, pelabuhan itu kosong."},
			{"w": "pedagang", "t": "Bos... itu cuma gerimis, kan? Aku balik dulu, deh, sebelum mereka menagih payung. Bangku besinya nanti kutitipkan ke gerobak. Ongkosnya kutanggung. Jangan dilihat begitu, aku juga kaget."},
			{"w": "", "t": "Hanya satu orang yang tidak lari: seorang bibi di depan penginapan. Dia berkacak pinggang di bawah atap, memandang langit, memandangmu, lalu menggeleng seperti orang melihat tamu lupa melepas sandal."}]},

	{"id": "bibi_sun", "title": "Utang Empat Ratus Tahun", "desc": "Temui Auntie Sun, pemilik penginapan di Nine Veins Port, dan tanyakan jalan ke Cloudrest.", "type": "talk", "npc": "bibisun", "peta": "w83",
		"reward": {"stone": 300, "beras": 20, "ikan": 6, "xp": 6000},
		"done": [
			"Jadi kamu yang bawa hujan. Masuk, cepat, lap kakimu. Di sini kalau ada setetes saja jatuh dari langit, orang bisa tiga hari tidak keluar rumah. Daganganku hari ini habis sudah.",
			{"w": "kau", "t": "Kenapa semua orang takut hujan?"},
			"Kata nenekku, hujan itu tagihan. Dulu langit mengirim hujan ke orang yang tidak mau bayar. Bayar apa, nenekku tidak tahu. Neneknya nenekku juga tidak tahu. Tapi takutnya tetap diwariskan, soalnya itu gratis.",
			{"w": "", "t": "Dia melihat peta basah di tanganmu, dan sapunya berhenti."},
			{"w": "bibisun", "t": "Tunggu. Kamu orang Morning Dew? Yang dari Cloudrest dulu?", "r": "kaget"},
			{"w": "", "t": "Auntie Sun menarik buku utang yang paling tua dari kolong meja, meniup debunya, dan membacakan baris pertama keras-keras: 'Satu perahu. Dipinjam empat puluh orang Cloudrest, malam hari, hujan. Katanya besok dikembalikan.'"},
			"Besok! Empat ratus tahun yang lalu! Keluargaku tujuh belas turunan menunggu di pelabuhan ini gara-gara perahu itu, tahu! Makanya penginapan ini ada. Awalnya cuma bangku buat menunggu.",
			{"pilih": [
				{"t": "Perahu yang di luar itu boleh jadi gantinya.", "isi": [{"w": "", "t": "Di luar terdengar Boss Qian tersedak."}, "Hah! Perahu terbang yang makan kerupuk? Tidak, terima kasih. Memeliharanya lebih mahal dari menunggu. Tapi baru kamu yang menawarkan ganti. Kucoret setengah."]},
				{"t": "Kalau dihitung sama bunganya, jadi berapa?", "isi": ["Kira-kira seluruh laut. Tenang, aku cuma mau lihat mukamu waktu kubilang begitu. Lumayan, pucatnya. Lunas seperempat."]},
				{"t": "Maaf kami terlambat.", "isi": [{"w": "", "t": "Auntie Sun membuka mulut mau mengomel, tapi tidak ada yang keluar. Dia menutup bukunya pelan-pelan."}, "...Tujuh belas turunan aku latihan memarahi orang yang datang. Malah minta maaf duluan. Curang kamu."]}]},
			"Cloudrest Peak ada di barat. Lewat Dewmarket City, terus sampai jalannya menanjak. Tidak ada siapa-siapa lagi di sana, tinggal batu. Sama satu orang gila yang menyapu batunya.",
			"Tiap bulan dia turun ke sini beli ijuk. Empat puluh tahun. Kalau kutanya buat apa, jawabannya, 'Nanti ada yang pulang.' Kusuruh istirahat, dia bilang istirahat itu tidak ada di anggaran.",
			{"w": "", "t": "Dia menyodorkan bungkusan nasi kepal yang masih panas, terlalu banyak untuk satu orang, lalu buru-buru mengelap meja yang sudah bersih."},
			"Titip buat dia. Bilang saja ini sisa. Dan... kalau dia tanya kamu siapa, jawabnya pelan-pelan, ya. Orang yang menunggu selama itu bisa jatuh kalau pintunya dibuka mendadak."]},

	{"id": "puncak_awan", "title": "Satu Titik Api", "desc": "Berjalan ke barat dari Nine Veins Port, lewat Dewmarket City, sampai Cloudrest Peak. Berjalan ke tepi peta akan membawamu ke daerah berikutnya.", "type": "go", "what": "w63", "npc": "",
		"reward": {"stone": 300, "kayu": 10, "batu": 10, "xp": 7000},
		"say": {
			"bibisun": ["Barat, Nak, barat. Lewati Dewmarket City, terus jalan lagi sampai awannya ada di bawah kakimu. Nasinya jangan kamu makan sendiri!"]},
		"done": [
			{"gambar": "cg_b9_2"},
			{"w": "", "t": "Cloudrest. Di peta gambarnya gerbang megah dengan sembilan atap. Yang ada di depanmu gerbang patah, tiang-tiang rebah, dan rumput setinggi lutut. Awan lewat pelan di sela reruntuhannya."},
			{"w": "", "t": "Tapi pelatarannya bersih. Tidak ada selembar daun pun. Seorang kakek sedang menyapu di tengahnya, dengan irama orang yang sudah mengerjakan hal yang sama ribuan kali. Di sebelahnya, sebuah lentera tetap menyala meski hari sudah siang."},
			{"w": "", "t": "Dia melihatmu. Dia melihat jejak sepatumu yang berlumpur di pelataran bersih itu. Lalu dia mengeluarkan buku dan menulis sesuatu, panjang sekali."},
			{"gambar": ""}]},

	{"id": "penyapu", "title": "Penyapu Reruntuhan", "desc": "Bicaralah dengan kakek yang menyapu di Cloudrest Peak.", "type": "talk", "npc": "gutao",
		"reward": {"stone": 800, "kayu": 25, "batu": 25, "xp": 8000},
		"done": [
			"Jejak lumpur, sebelas. Tamu tidak diundang, satu. Kalau mau lihat pemandangan, dari sebelah sana. Kalau mau mencuri batu, sudah telat. Yang bagus habis dua puluh tahun lalu.",
			{"w": "kau", "t": "Kakek menyapu di sini tiap hari? Kenapa?"},
			"Supaya kalau ada yang pulang, tidak malu.",
			{"w": "", "t": "Dia memperlihatkan bukunya. Empat puluh tahun kerugian, ditulis rapi. 'Genteng, tiga. Tiang gerbang kiri, dicuri. Papan nama, hilang. Sapu, patah. Musim semi, tidak ada yang datang. Musim gugur, tidak ada yang datang.'"},
			"Aku dulu bukan murid di sini. Aku cuma lewat, umur dua puluh delapan, lapar. Penjaga terakhirnya sudah tua sekali. Dia bilang, 'Tolong sapukan tiga hari saja, nanti kubayar.' Hari ketiga dia meninggal.",
			"Jadi upahku belum dibayar. Aku orangnya tidak suka pergi sebelum urusan uang selesai. Terus, ya, begini. Tiga hari itu agak molor.",
			{"w": "", "t": "Kamu membuka halaman basah dari Wen Yu. Garis birunya sudah hampir kering, tapi gambar gerbang itu masih jelas. Old Gu melihat gambarnya, lalu melihat gerbang sungguhan di belakangmu, lalu gambarnya lagi."},
			{"w": "gutao", "t": "Ini... tulisan orang Cloudrest. Dari mana kamu dapat ini?", "r": "kaget"},
			{"w": "kau", "t": "Dari rumah kami di seberang laut. Mereka selamat, Kek. Mereka mendirikan sekte baru. Kecil, dan selalu kehujanan."},
			{"w": "", "t": "Old Gu tidak menjawab. Dia menyapu lagi. Satu kali, dua kali, di tempat yang sudah bersih. Tangannya gemetar, jadi garis sapuannya tidak lurus."},
			{"w": "gutao", "t": "Berarti ada yang pulang. ...Kenapa lama sekali?", "r": "sedih"},
			{"pilih": [
				{"t": "Jalannya baru terbuka. Maaf membuatmu menunggu.", "isi": ["Tidak usah minta maaf. Aku tidak menunggu. Aku menyapu. Kebetulan saja menghadap ke jalan."]},
				{"t": "Aku yang akan membayar upahmu. Berapa semuanya?", "isi": ["Empat puluh tahun, dikurangi nasi, dikurangi sapu yang kupatahkan sendiri...", {"w": "", "t": "Pena Old Gu berhenti di udara."}, "Sebentar. Aku tidak pernah sampai ke bagian ini. Aku tidak pernah betul-betul mengira akan ada yang bertanya."]},
				{"t": "(Beri dia nasi kepal dari Auntie Sun.)", "isi": ["Dari Sun? Katanya sisa, ya? Sisa kok masih panas.", {"w": "", "t": "Dia memakannya berdiri, membelakangimu, dan lama sekali baru berbalik."}, "Kurang garam. ...Jangan bilang dia aku bilang begitu."]}]},
			{"jika": "akhir_damai", "isi": [
				{"w": "kau", "t": "Ada orang yang titip terima kasih. Tiga puluh tahun dia melihat lenteramu dari langit."},
				"Orang di langit? ...Pantas. Kadang aku memang merasa ada yang memperhatikan. Kukira burung."]},
			"Menurut catatan lama, sebelum hujan itu turun ada sembilan atap di sini, tiga ratus orang. Lalu datang yang menagih. Ketuanya bilang, 'Tahun ini kami tidak mau bayar.' Tujuh hari kemudian tinggal dinding. Siapa yang menagih, halamannya sobek.",
			"Sekarang soal kamu. Tempat ini tidak punya ketua sejak empat ratus tahun lalu. Tidak ada ketua berarti tidak ada yang bisa kutagih. Itu merepotkan.",
			{"pilih": [
				{"t": "Kalau begitu aku ketuanya. Tagih aku.", "isi": ["Baik. Tagihan pertama: satu atap. Tidak perlu besar. Aku tidak ingat lagi rasanya tidur tanpa melihat bintang."]},
				{"t": "Aku belum tahu cara jadi ketua.", "isi": ["Tidak ada yang tahu. Yang bilang tahu biasanya yang paling cepat bangkrut. Mulai dari atap. Setelah itu orang. Setelah itu masalah."]},
				{"t": "Tempat ini untuk siapa saja yang mau pulang.", "isi": ["Itu bukan rencana, itu pengeluaran. ...Tapi bagus. Aku suka pengeluaran yang jelas tujuannya."]}]},
			{"w": "", "t": "Old Gu membalik bukunya ke halaman baru. Halaman paling bersih di seluruh buku itu. Di kolom kerugian dia tidak menulis apa-apa. Di atasnya dia menulis: 'Hari pertama.'"},
			{"musik": ""}, {"sekte": {"berdiri": true, "kabar": "Setelah empat ratus tahun, sebuah sekte berdiri lagi di Cloudrest Peak."}}]},

	{"id": "atap_pertama", "title": "Atap Pertama", "desc": "Bangun Main Hall di Cloudrest Peak. Butuh 500 spirit stone, 20 Ironwood, dan 20 Cloud Stone. Setor spirit stone ke kas sekte dulu lewat panel sekte, lalu pilih Main Hall di daftar bangunan. Tukang butuh sehari, setelah itu temui Old Gu.", "type": "sekte", "what": "bangunan:aula", "goal": 1, "npc": "gutao",
		"reward": {"stone": 500, "kayu": 35, "batu": 15, "beras": 20, "xp": 8000},
		"say": {
			"gutao": ["Uang pribadimu dan uang sekte itu dua dompet yang berbeda, Ketua. Setor dulu ke kas sekte, baru bisa dipakai membangun. Kayu dan batu boleh langsung dari tasmu.", "Kalau bahannya kurang, tiap hari gunung ini memberi sedikit kayu dan batu. Tukangnya butuh sehari. Kamu boleh keliling dulu, atau bersemedi sampai besok."]},
		"done": [
			{"w": "", "t": "Main Hall berdiri. Kecil, kayunya masih berbau getah, dan pintunya agak miring ke kiri. Old Gu keluar masuk tujuh kali cuma untuk merasakan ada di dalam dan di luar."},
			"Pintu miring, satu. Kita biarkan. Rumah yang terlalu lurus bikin orang takut menyenderkan payung.",
			{"w": "", "t": "Gerobak dari Boss Qian juga sudah sampai. Kamu menurunkan bangku besinya dan mencari tempat yang cocok. Old Gu tiba-tiba menahan lenganmu."},
			"Di situ saja. Yang ada bekas empat kakinya itu.",
			{"w": "", "t": "Di lantai batu depan aula ada empat lubang kecil yang halus, bekas sesuatu yang lama sekali berdiri di sana. Selama ini Old Gu selalu menyapu memutarinya, tidak pernah melewatinya."},
			"Kata catatan lama, dulu di situ ada bangku. Dibuat sendiri oleh pendirinya, bahkan sebelum ada aula, sebelum ada atap. Kenapa bangku dulu, tidak ditulis.",
			{"w": "", "t": "Kamu menaruh bangku besi itu. Keempat kakinya masuk pas ke empat lubang itu. Kalian berdua memandanginya tanpa bicara."},
			{"pilih": [
				{"t": "Boss Qian pasti minta bayaran kalau tahu ini.", "isi": ["Jangan diberi tahu. Kebetulan yang diberi tahu ke pedagang jadi mahal."]},
				{"t": "Duduk dulu, Kek. Kamu yang pertama.", "isi": [{"w": "", "t": "Old Gu duduk di ujungnya, hanya separuh, seperti orang menumpang. Sapunya ditaruh di pangkuan. Lama-lama punggungnya menyentuh sandaran."}, "Dingin. Keras. ...Nyaman."]}]},
			"Oh ya, satu lagi. Bakpao di dapur hilang dua. Tadi malam juga dua. Pencurinya rapi, remahnya disapu. Kucatat sebagai kerugian, tapi aku agak kagum.",
			"Besok kita bangun asrama. Sekte tanpa murid itu namanya cuma rumah yang terlalu besar."]},

	{"id": "ranjang", "title": "Pencuri Bakpao", "desc": "Bangun Disciple Dormitory di Cloudrest Peak: 300 spirit stone dari kas sekte, 30 Ironwood, dan 10 Cloud Stone. Setelah asramanya jadi, temui Old Gu.", "type": "sekte", "what": "bangunan:asrama", "goal": 1, "npc": "gutao",
		"reward": {"stone": 500, "beras": 30, "herb": 10, "xp": 9000},
		"say": {"gutao": ["Asramanya butuh tiga ratus spirit stone dari kas sekte, tiga puluh Ironwood, sepuluh Cloud Stone. Kalau kurang kayu, tunggu hasil gunung besok, atau beli di Dewmarket City.", "Bakpao hilang dua lagi. Aku sudah menaikkan jumlahnya jadi empat supaya pencurinya tidak mencuri setengah lapar. Itu namanya mengendalikan kerugian."]},
		"done": [
			"Asramanya jadi. Enam ranjang. Lima kosong.",
			{"w": "kau", "t": "Lima?"},
			{"w": "", "t": "Old Gu membuka pintu. Di ranjang paling ujung, seorang gadis kurus tidur melintang dengan mulut terbuka, memeluk bakpao. Di lehernya ada tiga dompet, dan satu di antaranya dompetmu."},
			{"w": "xiaoman", "t": "...Empuk... jangan ditutup dulu tokonya... EH! Aku bukan pencuri! Aku, aku pengawas ranjang! Ini ranjangnya lagi diawasi!", "r": "kaget"},
			{"w": "gutao", "t": "Tang Xiaoman, sembilan belas tahun, pencopet dari Dewmarket. Sudah tiga musim hujan tidur di reruntuhan sebelah timur. Dia kira aku tidak tahu."},
			{"w": "xiaoman", "t": "Kamu TAHU?! Terus kenapa bakpaonya nggak pernah dikunci? Kukira kamu pikun!", "r": "kaget"},
			{"w": "gutao", "t": "Gembok lebih mahal dari bakpao."},
			{"w": "xiaoman", "t": "Ya udah, ya udah, aku pergi. Nih dompetnya. Isinya masih lengkap, cuma kuhitung doang. Aku juga nggak betah di sini. Terlalu... ada atapnya."},
			{"w": "", "t": "Dia sudah di ambang pintu, tapi kakinya tidak bergerak. Matanya melirik ranjang itu sekali lagi, cepat sekali, seperti melirik dagangan yang tidak sanggup dia beli."},
			{"pilih": [
				{"t": "Ranjang itu untuk murid. Kamu mau jadi murid?", "isi": [{"w": "xiaoman", "t": "Murid? Aku? Master sadar nggak sih, barusan Master menawari kerjaan ke orang yang nyopet Master?"}, {"w": "kau", "t": "Sadar. Tanganmu cepat. Sayang kalau cuma dipakai untuk dompet."}]},
				{"t": "Kamu ambil dompetku kapan? Aku tidak merasa sama sekali.", "isi": [{"w": "xiaoman", "t": "Waktu Master berdiri mengagumi asrama sendiri. Tiga hitungan. Gampang banget.", "r": "senyum"}, {"w": "kau", "t": "Ajari aku caranya. Gantinya, kuajari kamu terbang."}, {"w": "xiaoman", "t": "...Terbang yang beneran terbang?", "r": "kaget"}]},
				{"t": "Boleh pergi. Tapi bakpaonya habiskan dulu di sini.", "isi": [{"w": "", "t": "Dia duduk lagi dan makan. Pelan, padahal biasanya cepat. Bakpaonya habis, dan dia pura-pura masih mengunyah."}, {"w": "xiaoman", "t": "Kalau... misalnya, ya, ini misalnya doang. Kalau ada orang mau tinggal, syaratnya apa?"}]}]},
			{"w": "xiaoman", "t": "Oke. Tapi aku murid PERTAMA, ya. Tulis yang gede. Nanti kalau sekte ini terkenal, aku mau bisa bilang ke semua orang: aku duluan!", "r": "senyum"},
			{"w": "gutao", "t": "Murid pertama, satu. Dompet kembali, dua. ...Yang satu lagi bukan punya kami."},
			{"w": "xiaoman", "t": "Itu punyaku! Isinya kerikil. Biar kelihatan orang kaya."},
			{"sekte": {"murid_tokoh": "xiaoman"}}, {"set": "ikut_xiaoman"}]},

	{"id": "tiga_orang", "title": "Tiga Orang dan Seekor Ayam", "desc": "Kumpulkan 3 murid di sektemu. Tanyakan ke Old Gu di Cloudrest Peak siapa yang datang ke gerbang. Calon murid lain yang menunggu di gerbang juga boleh kamu terima.", "type": "sekte", "what": "murid", "goal": 3, "npc": "",
		"reward": {"stone": 800, "beras": 40, "p_heal": 5, "xp": 10000},
		"say": {
			"gutao": [{"jika": "!ikut_heshi", "isi": [{"w": "gutao", "t": "Ada yang naik tangga, Ketua. Langkahnya berat sekali. Kalau itu pencuri batu, dia pencuri pertama yang jalannya ke arah sini."}] + DATANG_HESHI,
				"lain": [{"jika": "!ikut_yuze", "isi": [{"w": "gutao", "t": "Ada satu lagi di gerbang. Dari tadi dia bersandar dan ganti gaya tiga kali. Kurasa dia menunggu ada yang melihat."}] + DATANG_YUZE,
					"lain": ["Murid kita belum tiga, Ketua. Periksa gerbang. Kalau ada yang menunggu di sana, terima lewat panel sekte sebelum dia masuk angin."]}]}],
			"xiaoman": [{"jika": "!ikut_heshi", "isi": ["Murid kedua belum datang juga, ya? Tanya si Tua Gu, deh, dia yang jaga gerbang. Ingat, siapa pun yang datang, aku tetap yang pertama."],
				"lain": ["He Shi itu ngomongnya irit banget, Master. Kemarin kuajak ngobrol sejam, dia jawab 'ya' satu kali. Itu pun ternyata ke ayamnya. Eh, Old Gu kayaknya nyariin Master, tuh."]}],
			"heshi": ["Ada orang. Di gerbang. Tanya Old Gu."]},
		"done": [
			{"jika": "!ikut_heshi", "isi": DATANG_HESHI}, {"jika": "!ikut_yuze", "isi": DATANG_YUZE},
			{"jam": 0.86},
			{"w": "", "t": "Makan malam pertama. Nasi agak gosong, ikan asin, dan satu acar yang diperebutkan. Xiaoman bercerita sambil berdiri, Yuze mengoreksi cara orang memegang sumpit, He Shi menyuapi ayamnya. Old Gu mencatat jumlah suapan."},
			{"w": "", "t": "Lalu terdengar bunyi di atap. Tik. Tik, tik."},
			{"efek": "gelap"},
			{"w": "gutao", "t": "Hujan. HUJAN! Padamkan lampu! Semuanya ke bawah meja!", "r": "kaget"},
			{"w": "yuze", "t": "Jangan padamkan lampunya!", "r": "kaget"},
			{"w": "", "t": "Dalam sekejap semua orang sudah di kolong meja: seorang kakek, tiga orang calon pendekar, dan seekor jenderal. He Shi mengangkat meja itu sedikit supaya semuanya muat. Air mulai menetes dari sela genteng."},
			{"w": "xiaoman", "t": "Tiga musim aku tidur di sini, tiap hujan aku komat-kamit minta maaf ke langit. Padahal aku nggak tahu salahku apa. Yang kucopet kan bukan langit.", "r": "sedih"},
			{"w": "", "t": "Di Morning Dew Isle, hujan turun hampir setiap hari. Tidak ada satu pun orang di sana yang pernah bersembunyi darinya."},
			{"pilih": [
				{"t": "(Keluar, lalu duduk di bangku besi.)", "isi": [{"w": "", "t": "Kamu berjalan ke luar dan duduk. Air dingin mengalir di tengkukmu. Bangku buatan Boss Qian, yang katanya antibasah, dalam sekejap basah kuyup."}, {"w": "gutao", "t": "Ketua! Masuk! Nanti kamu ditagih!", "r": "kaget"}, {"w": "kau", "t": "Ini cuma hujan, Kek. Yang ini turunnya gratis."}]},
				{"t": "Di rumahku, kalau hujan begini, kami menyeduh teh.", "isi": [{"w": "yuze", "t": "Teh? Di tengah bencana?"}, {"w": "", "t": "Kamu membawa teko dan lima cangkir ke bangku depan aula, dan mulai menuang. Hujan ikut masuk ke cangkir. Kamu meminumnya. Tidak terjadi apa-apa."}, {"w": "kau", "t": "Sedikit encer. Guru lamaku pasti suka."}]}]},
			{"musik": "romansa"},
			{"w": "", "t": "Yang pertama menyusul Xiaoman, karena dia tidak tahan melihat orang berani sendirian. Lalu He Shi dengan ayam di balik bajunya. Yuze keluar membawa dua lentera, katanya supaya kalian tidak tersandung."},
			{"w": "", "t": "Old Gu berdiri paling lama di ambang pintu. Dia mengulurkan satu tangan ke luar. Setetes hujan jatuh di telapaknya. Dia menunggu. Tidak ada petir, tidak ada yang menagih. Lalu dia melangkah keluar tanpa membawa sapu."},
			{"w": "gutao", "t": "Oh. Dingin. ...Empat puluh tahun aku lari dari ini?", "r": "senyum"},
			{"jika": "pasangan:laras", "isi": [{"w": "laras", "t": "Geser dikit, dong. Lihat deh, mereka kayak anak kucing baru pertama kali lihat kolam. ...Kamu sadar nggak, kamu barusan jadi kayak Elder Ruan?", "r": "senyum"}]},
			{"jika": "pasangan:bayu", "isi": [{"w": "bayu", "t": "Aku membawa payung, tetapi rasanya tidak sopan kalau dibuka sekarang. Bahumu basah. Bahuku juga. Kalau begitu, impas.", "r": "senyum"}]},
			{"jika": "pasangan:kirana", "isi": [{"w": "kirana", "t": "Hujan di sini rasanya beda! Yang di pulau rasanya asin sedikit, yang ini seperti batu. Old Gu, coba buka mulut! Begini! Nah, betul, seperti itu!", "r": "senyum"}]},
			{"jika": "pasangan:lian | pasangan:shuo", "isi": [{"w": "", "t": "Orang yang kamu sayangi duduk di sebelahmu, ikut basah, dan tidak bertanya apa-apa. Kadang itu yang paling kamu butuhkan."}]},
			{"jika": "!pasangan", "isi": [{"w": "xiaoman", "t": "Master, geser. Bangkunya muat, kok. Eh, He Shi, kamu jangan duduk di ujung, nanti kami semua terbang ke seberang!"}]},
			{"w": "", "t": "Bangku itu dibuat untuk tiga orang. Malam itu ada lima yang duduk, berimpitan, dan seekor ayam di sandarannya. Tidak ada yang mau masuk duluan."},
			{"musik": ""}, {"efek": "kilat"},
			{"w": "", "t": "Tepat sebelum hujannya reda, jauh di atas awan, terdengar satu ketukan. Hanya sekali. Bukan petir, karena langit di sebelah sana cerah. Rasanya seperti ada orang yang memeriksa apakah sebuah rumah kosong sudah berpenghuni lagi."},
			{"w": "gutao", "t": "Genteng bocor, sembilan. Teh hujan, lima cangkir. Kerugian malam ini..."},
			{"w": "", "t": "Dia berpikir lama, lalu mencoret kata 'kerugian' itu dan menutup bukunya."}]},
]
