extends RefCounted
## Bab 16: Bulan di Bawah Tanah. Format: CERITA.md. Benang merah dan rahasia: RANCANGAN.md bagian 6 dan 7.
## Bercabang dari ingat_qian (bab 11). Qi An selalu pulang di "bangku_ketujuh"; qian_khianat hanya di cabang yang lupa namanya. Ye Wuming hidup di semua cabang.
const JUDUL := "Bulan di Bawah Tanah"
const QUESTS := [
	{"id": "absen_kurang", "title": "Absen yang Kurang", "desc": "Old Gu sudah dua malam tidak tidur. Dia menghitung ranjang asrama berulang-ulang dan hasilnya selalu kurang. Temui dia di Cloudrest Peak.", "type": "talk", "npc": "gutao",
		"reward": {"stone": 8000, "kertas": 30, "xp": 1200000},
		"say": {
			"fangyu": ["Lampu lorong mati, Master, jadi tadi malam aku ikat tali dari kamar ke dapur biar nggak nyasar. Pagi tadi talinya sudah digulung rapi. Yang gulung siapa, ya? Rasanya aku pernah tahu."],
			"qiaoqiao": ["Di buku pesananku tertulis: 'Boneka memegang teko, sudah diberikan.' Tulisanku sendiri. Aku tidak ingat kuberikan ke siapa. Aku tidak pernah lupa soal boneka."],
			"xiaoman": ["Master, kemarin sepatuku di asrama dirapikan orang. Rapi banget, dijejer. Terus tadi pagi berantakan lagi. Aku mikir, siapa sih yang biasanya ngerapiin? Nggak ingat. Aneh, kan?"],
			"yuze": ["Lampu lorong mati semua. Bukan masalah. Aku cuma berdiri di sini karena kebetulan di sini ada jendela."],
			"heshi": ["Mangkuk lebih satu. Tiap malam. Aku cuci. Besoknya lebih lagi."]},
		"done": [
			{"jam": 0.93},
			"Duduk, Ketua. Aku mau melaporkan sesuatu yang tidak masuk akal, dan aku tidak suka melaporkan hal yang tidak masuk akal.",
			"Empat ranjang di asrama kosong. Selimutnya dilipat. Di buku ada empat nama yang tintanya luntur, padahal bukunya tidak kena air. Tulisanku sendiri, dan aku tidak bisa membacanya.",
			{"w": "", "t": "Dia memutar bukunya ke arahmu. Tiga nama memang sudah seperti bekas tetesan hujan. Yang keempat masih tersisa separuh. Di sebelahnya, dengan tulisan Old Gu, ada catatan: 'Yang ini jangan sampai lupa. JANGAN.'"},
			{"w": "gutao", "t": "Aku menulis itu, Ketua. Itu tulisanku. Dan aku tidak ingat untuk siapa.", "r": "sedih"},
			{"w": "", "t": "Kamu berdiri dan pergi ke papan absen. Semua orang menyusulmu. Di paku nomor tujuh, lembar kayunya terbalik. Sudah berapa lama? Tidak ada yang tahu. Yuze mengulurkan tangan untuk membaliknya, lalu berhenti."},
			{"jika": "ingat_qian", "isi": [
				{"w": "", "t": "Kamu tidak perlu membaliknya. Ukiran itu buatanmu. Jarimu yang ingat duluan, huruf demi huruf, sebelum kepalamu menyusul."},
				{"w": "kau", "t": "Qi An."},
				{"w": "", "t": "Rasanya seperti ada yang membuka jendela. Semua orang menarik napas bersamaan. Mangkuk yang lebih satu. Sepatu yang rapi. Lampu lorong. Teh yang selalu hangat."},
				{"w": "xiaoman", "t": "Qi An! Itu mangkuknya Qi An! Aku tanya itu punya siapa, dan dia nggak ada di situ buat ngejawab!", "r": "kaget"},
				{"w": "kau", "t": "Dia pernah bertanya, kalau dia kelihatan seperti pergi, apa aku percaya dia pulang."},
				"Lalu Ketua menjawab apa?",
				{"w": "kau", "t": "Namanya cuma dibalik. Bukan dicopot."}],
			"lain": [
				{"w": "", "t": "He Shi yang akhirnya membaliknya. Dia membacanya dengan suara keras, mengeja satu-satu, seperti di sekolah. 'Q. I. A. N.'"},
				{"w": "", "t": "Tidak ada yang bicara. Lalu Xiaoman menutup mulutnya dengan dua tangan. Mangkuk yang lebih satu. Sepatu yang rapi. Lampu lorong. Teh yang selalu hangat."},
				{"w": "xiaoman", "t": "Kita pernah begini. Kita PERNAH begini, Master! Di Fogbell! Kita sudah janji nggak bakal lagi!", "r": "marah"},
				{"w": "heshi", "t": "...Aku mengukir namanya. Aku yang mengukir. Aku lupa juga.", "r": "sedih"},
				{"w": "", "t": "Kamu teringat kertas putih berbentuk bulan sabit, dan seorang gadis yang bilang 'bukan apa-apa'. Kamu tahu waktu itu bahwa itu apa-apa. Kamu cuma tidak bertanya."}]},
			"Tiga yang lain itu calon murid. Baru seminggu di sini, belum sempat dapat lembar nama. Mereka pergi pada malam yang sama. Tidak ada yang dipaksa. Pintunya dibuka dari dalam, lalu ditutup lagi pelan-pelan. Ada yang mengganjalnya dengan kain supaya tidak berisik.",
			{"w": "yuze", "t": "Aku tahu jejaknya. Bukan karena mencari. Semalam aku keluar karena lorongnya gelap, dan... di tangga belakang ada kelopak teratai. Hitam. Berbaris ke bawah. Kukira aku bermimpi, jadi aku kembali tidur.", "r": "sedih"},
			{"w": "yuze", "t": "Itu tanda Nether Moon Sect. Di Golden Crow mereka jadi cerita untuk menakuti anak kecil. Katanya mereka tidak menculik siapa pun. Mereka cuma menunggu sampai tidak ada yang menoleh.", "r": "sedih"},
			{"pilih": [
				{"t": "Tulis semua nama di tangan kalian. Malam ini juga. Semua orang.", "sekte": {"setia": 3}, "isi": [{"w": "", "t": "Sampai tengah malam asrama ramai. Orang menulis nama orang lain di lengan, di telapak kaki, di dahi. He Shi punya empat puluh nama di punggungnya. Tidak ada yang tertawa."}]},
				{"t": "Isi lampu lorongnya. Biar kelihatan dari jauh kalau rumah ini menunggu.", "sekte": {"setia": 3}, "isi": [{"w": "heshi", "t": "Aku. Tiap malam. Sampai penuh."}, {"w": "", "t": "Untuk pertama kalinya kalian tahu berapa banyak minyak yang dibutuhkan lorong itu. Banyak sekali. Dia membelinya dengan uang sakunya sendiri selama berbulan-bulan."}]}]},
			"Kelopak itu mengarah ke barat daya, Ketua. Ke Thousand Beast Wilds. Di Bone Orchard ada sumur yang katanya menyimpan bulan. Kalau mau mencari orang yang sengaja tidak meninggalkan jejak, mulailah dari yang sengaja meninggalkannya."]},

	{"id": "jejak_teratai", "title": "Sumur yang Menyimpan Bulan", "desc": "Ikuti jejak teratai hitam ke Bone Orchard, daerah Nether Moon di ujung barat daya. Cari Moon Well di kebun itu. Penandanya kelihatan begitu kamu sampai di sana.", "type": "tempat", "what": "sumur_bulan", "npc": "", "peta": "w16",
		"reward": {"stone": 9000, "p_luka": 5, "herb": 30, "xp": 1400000},
		"say": {
			"gutao": ["Bone Orchard ada di barat daya, Ketua, jauh. Naik Cloud Boat lebih cepat. Buah di sana jangan dimakan. Bukan karena beracun. Katanya rasanya seperti rumah, dan orang jadi malas pulang."],
			"xiaoman": ["Aku ikut jaga rumah, Master. Tapi kalau ketemu Qi An, bilang sepatuku berantakan. Bilang aku nggak bisa jejerin sendiri. Bilang begitu aja."],
			"yuze": ["Aku mau ikut. Tempatnya gelap, ya? ...Tetap mau ikut. Kalau tidak boleh, bawa lampuku. Yang ini. Minyaknya dia yang isi."],
			"heshi": ["Pintu tidak kukunci malam ini."]},
		"done": [
			{"jam": 0.0},
			{"w": "", "t": "Pohon-pohon di sini tidak berdaun. Buahnya putih, menggantung diam, dan tiap kamu lewat, kamu mencium bau dapur yang kamu kenal waktu kecil. Kamu berjalan lebih cepat."},
			{"w": "", "t": "Sumur itu ada di tengah kebun. Di langit tidak ada bulan malam ini. Di dalam sumur ada. Bulat, putih, dan terang, jauh di bawah, seperti ada orang yang menjatuhkannya dan malu mengambilnya."},
			{"w": "", "t": "Di bibir sumur berjejer topeng-topeng putih tanpa mulut, menunggu pemakainya. Di balik tiap topeng ada sebuah nama, ditulis dengan tinta yang tidak luntur. Kamu membalik satu demi satu."},
			{"w": "", "t": "'Lu Fan. Ditinggal di pasar umur enam.' 'Nenek Sang. Anaknya lima, tidak ada yang menulis surat.' 'Ying. Tujuh tahun jadi murid luar. Gurunya memanggilnya Ping.'"},
			{"w": "", "t": "Lalu tiga topeng yang tintanya masih baru. 'Mu Heng. Seminggu di Cloudrest. Duduk di ujung meja.' 'Dai Rou. Seminggu di Cloudrest. Tidak ada yang bertanya kenapa dia menangis.' 'Chu Yan. Seminggu di Cloudrest. Bertanya jalan ke kamar kecil tiga kali kepada orang yang sama.'"},
			{"pilih": [
				{"t": "(Hafalkan ketiga nama itu. Ucapkan keras-keras.)", "isi": [{"w": "", "t": "Mu Heng. Dai Rou. Chu Yan. Suaramu jatuh ke dalam sumur dan lama sekali baru terdengar gemanya. Waktu kembali, gemanya terdengar seperti tiga orang yang menoleh."}]},
				{"t": "Mereka menulis ini dari dalam rumahku. Setiap malam. Dan aku tidak lihat.", "isi": [{"w": "", "t": "Tidak ada yang menjawab. Tapi kamu sadar, topeng-topeng itu tidak menuduh. Mereka cuma mencatat. Itu yang membuatnya lebih susah didengar."}]}]},
			{"jika": "sekte:menyamar:1", "isi": [{"w": "", "t": "Kamu pernah memakai topeng di pasar supaya tidak ada yang mengenalimu. Yang di sini kebalikannya. Orang memakainya supaya akhirnya ada yang mengenali mereka."}]},
			{"w": "", "t": "Topeng keempat kosong. Di baliknya belum ada tulisan. Di bawah topeng itu ada sebuah mangkuk Cloudrest, dicuci bersih, ditelungkupkan supaya tidak kemasukan debu."},
			{"jika": "ingat_qian", "isi": [
				{"w": "", "t": "Kamu mengangkatnya. Ada secarik kertas, dilipat kecil sekali, bentuknya bulan sabit. Tulisannya kecil dan rapi, seperti orang yang takut memakai tempat."},
				{"w": "", "t": "'Master, mangkuknya kubawa supaya hitungan di dapur nggak bingung. Aku nggak apa-apa. Eh, salah. Aku takut. Tapi aku punya rencana. Drowned Temple, ke timur, dua daerah. Jangan bawa orang banyak. Jangan percaya mukaku.'"},
				{"w": "", "t": "Di baliknya ada tambahan. 'PS. Sepatu Xiaoman tolong dijejerkan. Dia nggak bisa.' Kamu membaca kalimat itu tiga kali, dan baru yang ketiga kali kamu ingat untuk bernapas."}],
			"lain": [
				{"w": "", "t": "Kamu mengangkatnya. Di bawahnya tidak ada surat. Cuma satu bakpao kering, dibungkus kain, dan uang tiga keping. Harga minyak lampu untuk satu malam, ditinggalkan untuk siapa pun yang menggantikannya."},
				{"w": "", "t": "Di dasar mangkuk itu, digores dengan kuku, ada bintang-bintang kecil. Satu untuk tiap kali ada yang menyebut namanya tanpa diberi tahu. Kamu menghitungnya. Lalu kamu berhenti menghitung, karena sudah habis terlalu cepat."}]},
			{"w": "", "t": "Air di dalam sumur beriak. Bulan itu bergeser. Kelopak-kelopak hitam muncul dari bawah, satu demi satu, dan hanyut di selokan batu ke arah timur. Ke bau garam, ke bunyi doa yang samar."},
			{"w": "", "t": "Kamu memasukkan mangkuk itu ke dalam jubah. Mangkuk itu milik dapur. Orang yang membawanya pergi berniat mengembalikannya, atau ingin seseorang datang mengambilnya. Dua-duanya boleh."}]},

	{"id": "kuil_tenggelam", "title": "Kuil yang Menghitung Napas", "desc": "Pergi ke Drowned Temple, dua daerah di sebelah timur Bone Orchard, lalu cari altar airnya. Ikuti penanda di antara tiang-tiang yang terendam.", "type": "tempat", "what": "altar_air", "npc": "", "peta": "w36",
		"reward": {"stone": 10000, "giok": 8, "p_heal2": 6, "xp": 1600000},
		"say": {
			"gutao": ["Drowned Temple, Ketua? Di buku tua ditulis, di sana dulu orang berdoa supaya diingat. Lalu airnya naik. Doanya tidak berhenti, cuma orangnya yang basah."],
			"xiaoman": [{"jika": "ingat_qian", "isi": ["Dia nulis soal sepatuku?! Di surat rahasia?! ...Ya ampun, Qi An. Aku jejerin sekarang. Lihat, nih. Miring, sih."], "lain": ["Bintang-bintang di mangkuk itu... yang dari aku ada berapa, Master? ...Nggak usah dijawab. Aku tahu dari muka Master."]}],
			"yuze": ["Kalau dia pakai topeng, jangan lihat mukanya. Lihat tangannya. Di jempol kirinya ada bekas minyak. Tidak bisa hilang. Aku pernah menawarinya sabun."],
			"heshi": ["Bilang padanya, mangkuknya ditunggu."]},
		"done": [
			{"w": "", "t": "Airnya setinggi mata kaki, jernih, dan dingin. Dari bawah lantai terdengar gumaman ratusan suara. Kamu berlutut mendengarkan. Kamu kira mereka berdoa. Ternyata mereka membaca nama, bergantian, tanpa pernah berhenti."},
			{"w": "", "t": "Kamu bersembunyi di balik tiang. Puluhan orang bertopeng putih berdiri melingkar. Di tengah mereka ada altar batu, dan di bawah altar itu bulan bersinar dari dalam air."},
			{"gambar": "cg_b16_1"},
			{"w": "", "t": "Seseorang berlutut di atas altar, membelakangimu. Di sebelah kirinya sebilah papan nama kecil dari kayu. Di sebelah kanannya sebuah topeng putih. Rambutnya basah. Jempol kirinya hitam oleh minyak lampu."},
			{"w": "", "t": "'Tinggalkan nama yang mereka lupakan,' kata lingkaran itu bersama-sama, lembut sekali, seperti orang tua membujuk anak makan. 'Ambil tempat yang tidak akan melupakanmu. Tidak usah buru-buru. Kami menunggu. Kami selalu menunggu.'"},
			{"w": "", "t": "Lalu seorang bertopeng maju dan menyampirkan selimut kering ke bahunya. Yang lain menaruh semangkuk sup hangat di dekat lututnya. Kamu datang siap menarik senjata. Tidak ada satu pun yang bisa kamu lawan di sini."},
			{"jika": "ingat_qian", "isi": [
				{"w": "", "t": "Qi An mengangkat papan nama itu. Kamu mengenali ukirannya. Dia mengulurkannya ke arah air, dan seluruh lingkaran menahan napas. Lalu dia bersin."},
				{"w": "qian7", "t": "Maaf. Maaf, boleh diulang dari 'tinggalkan nama'? Aku tadi kurang khusyuk."},
				{"w": "", "t": "Sementara mereka mengatur barisan lagi, dia menoleh sedikit. Matanya menemukanmu di balik tiang, langsung, seolah dia sudah lama tahu kamu berdiri di situ. Dengan jari di belakang punggung dia menunjuk pintu samping. Lalu menunjukkan angka lima."},
				{"w": "", "t": "Papan itu masuk ke air dengan bunyi plung yang sangat meyakinkan. Kamu pernah mengajari semua muridmu mengukir nama sendiri untuk latihan pisau. Punya Qi An sedikit lebih kecil dari yang di rumah. Itu bukan papan yang asli."}],
			"lain": [
				{"w": "", "t": "Qi An memegang papan nama itu di pangkuannya. He Shi yang mengukirnya, kamu mengenali hurufnya yang miring. Dia mengusapnya dengan lengan baju sampai kering, seperti membersihkan barang yang akan dikembalikan ke pemiliknya."},
				{"w": "qian7", "t": "Boleh kusimpan saja? Kayunya sayang. Ada yang susah payah membuatnya, terus dia lupa memasangnya. Tapi dia buat."},
				{"w": "", "t": "'Boleh,' kata lingkaran itu. 'Asal kamu tidak menunggu lagi.' Dia diam lama sekali. Bahunya naik, lalu turun."},
				{"w": "qian7", "t": "Aku nggak menunggu, kok. Aku cuma... biasa duduk dekat pintu.", "r": "sedih"},
				{"w": "", "t": "Dia mengambil topeng itu dan memakainya. Ukurannya pas sekali. Seluruh lingkaran membungkuk kepadanya, dalam-dalam, dan menyebut namanya bersama-sama. Belum pernah ada yang menyebutnya sebanyak itu sekaligus. Kamu melihat tangannya gemetar."}]},
			{"gambar": ""},
			{"w": "", "t": "Lingkaran itu bubar, melangkah pergi di atas air tanpa bunyi. Tinggal satu orang yang berdiri di dekat altar, memandangi pantulannya sendiri. Di kuil ini gumaman nama-nama masih terus terdengar, dan di antara semuanya, kamu mendengar satu yang kamu kenal."}]},

	{"id": "pengkhianat", "title": "Yang Duduk Dekat Pintu", "desc": "Qi An masih ada di Drowned Temple. Temui dia sebelum yang lain kembali.", "type": "talk", "npc": "qian7", "peta": "w36",
		"reward": {"stone": 11000, "p_latih": 5, "xp": 1800000},
		"say": {
			"gutao": ["Sudah ketemu? Kalau begitu jangan pulang ke sini dulu, Ketua. Aku tidak perlu laporan. Aku perlu orangnya."]},
		"done": [
			{"musik": "duka"},
			{"jika": "ingat_qian", "isi": [
				{"w": "qian7", "t": "Master datang! Aku tahu Master datang. Maksudku, aku nggak tahu. Tapi tiap pagi aku bilang ke diriku sendiri 'Master datang', dan hari ini kebetulan benar.", "r": "senyum"},
				{"w": "kau", "t": "Kamu kurusan."},
				{"w": "qian7", "t": "Supnya enak, tapi aku nggak bisa makan banyak kalau lagi bohong. Ternyata aku nggak berbakat. Untung nggak ada yang memperhatikan. Itu bakatku yang satu lagi."},
				{"w": "", "t": "Dia mengeluarkan gulungan kertas dari dalam sepatu, dari dalam sabuk, dan dari dalam topeng. Semuanya penuh tulisan kecil. Dia menyusunnya di altar seperti orang menata meja makan."},
				{"w": "qian7", "t": "Ini nama semua orang yang mereka ajak. Seribu empat ratus dua belas. Ini tempat mereka tidur. Ini jalan masuk ke Nether Moon Abyss. Tiga anak dari rumah kita ada di ruang ketiga, mereka sehat, cuma kangen. Dai Rou masih menangis, tapi sekarang ada yang nanya."},
				{"w": "qian7", "t": "Ketuanya minta denah gerbang kita. Jadi kugambarkan. Bagus, lho. Pakai penggaris. Semua jalan rahasianya berakhir di kandang ayam.", "r": "senyum"},
				{"w": "kau", "t": "Kenapa tidak bilang sebelum pergi? Kami bisa mencarimu berhari-hari dan tidak ingat apa yang kami cari."},
				{"w": "qian7", "t": "Aku bilang, kok! Aku menulis surat izin. Tiga rangkap. Kutaruh di meja Old Gu, di bawah cangkir tehnya, supaya nggak terbang."},
				{"w": "", "t": "Kamu teringat meja Old Gu. Cangkir teh itu tidak dipindahkan sejak hari Qi An pergi. Yang biasanya mencuci dan memindahkannya cuma satu orang."},
				{"w": "qian7", "t": "...Oh. Yang mencuci cangkirnya kan aku. Aduh. Rencanaku ada bolongnya, ya?", "r": "kaget"},
				{"w": "", "t": "Kalian berdua berpandangan. Lalu kalian tertawa, sambil menutup mulut masing-masing, di tengah kuil musuh, sampai air matanya keluar. Entah kapan tepatnya air mata itu berganti jenis."},
				{"w": "qian7", "t": "Master, ada yang susah kubilang. Mereka nggak jahat. Mereka hafal ulang tahunku. Kalau dulu Master nggak ingat namaku pagi itu, aku nggak akan jadi mata-mata. Aku akan jadi orang sini.", "r": "sedih"},
				{"pilih": [
					{"t": "Pulanglah. Aku tidak mau peta. Aku mau orang yang menggambarnya.", "set": "qian_pulang", "isi": [
						{"w": "qian7", "t": "Boleh kudengar sekali lagi? Yang bagian belakangnya."},
						{"w": "kau", "t": "Aku mau orang yang menggambarnya."},
						{"w": "qian7", "t": "...Sudah. Kusimpan. Sepuluh bintang.", "r": "senyum"}]},
					{"t": "Kamu mengurus ini sendirian dan kamu takut. Lain kali kita takutnya bareng.", "set": "qian_pulang", "isi": [
						{"w": "qian7", "t": "Takut bareng. Itu ada, ya? Kukira orang giliran."},
						{"w": "", "t": "Dia mengangguk, menghapus hidung dengan lengan baju, dan kelihatan semuda umurnya: capek, kedinginan, dan lega."}]}]},
				{"w": "qian7", "t": "Tapi aku belum bisa ikut sekarang. Kalau aku hilang malam ini, tiga anak itu dipindahkan. Biar aku balik dulu, menjaga mereka. Master lewat depan, ya. Yang berisik. Aku lewat belakang. Yang biasa."}],
			"lain": [
				{"w": "", "t": "Dia tidak terkejut waktu melihatmu. Dia melepas topengnya, mengelapnya, dan menaruhnya di altar dengan rapi. Di baliknya sudah ada tulisan: 'Qi An. Duduk dekat pintu.'"},
				{"w": "qian7", "t": "Master tersesat? Kalau mau ke pelabuhan, belok kiri di tiang yang patah."},
				{"w": "kau", "t": "Aku datang mencarimu."},
				{"w": "qian7", "t": "Oh.", "r": "kaget"},
				{"w": "qian7", "t": "Itu... aduh. Itu harusnya bulan lalu, Master. Atau di Fogbell. Aku sudah telanjur berhenti berharap. Berhentinya susah, lho. Aku latihan."},
				{"w": "", "t": "Kamu mengeluarkan mangkuk itu dari jubahmu dan menaruhnya di altar. Dia melihat mangkuk itu lama. Lalu dia menarik napas, dan untuk pertama kalinya suaranya tidak pelan."},
				{"w": "qian7", "t": "Aku kasih mereka denah gerbang kita! Yang asli! Semua jalan rahasianya, jam jaganya, pintu yang engselnya bunyi! Aku yang kasih! Jadi Master boleh marah! Tolong marah! Orang nggak marah sama yang nggak mereka ingat!", "r": "marah"},
				{"w": "", "t": "Gemanya berputar di antara tiang-tiang. Nama-nama di bawah lantai berhenti dibaca. Sesaat, seluruh kuil mendengarkan dia."},
				{"set": "qian_khianat"},
				{"w": "qian7", "t": "Mereka mengirimiku kue di hari ulang tahunku. Aku sendiri lupa hari ulang tahunku. Aku duduk di kamar memandangi kue itu, dan di luar kalian sedang ramai sekali, dan aku senang kalian ramai. Sungguh. Cuma aku ada di sisi pintu yang salah.", "r": "sedih"},
				{"w": "qian7", "t": "Terus aku mikir, kalau aku pergi, paling lama berapa hari? Jawabannya sebelas. Selalu sebelas. Master datang di hari ke berapa?"},
				{"pilih": [
					{"t": "Terlambat. Aku tidak punya alasan. Tapi rumahmu masih rumahmu. Pulanglah.", "set": "qian_pulang", "isi": [
						{"w": "qian7", "t": "Biarpun aku kasih denahnya?"},
						{"w": "kau", "t": "Gembok bisa diganti. Itu urusan He Shi. Orang yang duduk dekat pintu tidak bisa diganti."},
						{"w": "", "t": "Wajahnya mengerut, lalu dia menunduk dalam-dalam. Air menetes ke altar. Bukan dari langit-langit."},
						{"w": "qian7", "t": "Curang. Harusnya Master marah dulu.", "r": "sedih"}]},
					{"t": "Aku marah. Kamu bisa membuat orang celaka. Dan aku tetap mau kamu pulang.", "set": "qian_pulang", "isi": [
						{"w": "", "t": "Dia memejamkan mata, seperti orang yang akhirnya kena hujan sesudah lama menunggu di bawah atap."},
						{"w": "qian7", "t": "Terima kasih. Marahnya. Aku serius. Itu pertama kali.", "r": "sedih"}]},
					{"t": "Aku tidak akan memaksa. Mangkukmu kutinggal di sini. Tempatnya di dapur tetap kosong.", "isi": [
						{"w": "qian7", "t": "Master nggak akan nyuruh aku pulang?"},
						{"w": "kau", "t": "Kamu sudah terlalu sering menuruti orang."},
						{"w": "", "t": "Dia memegang mangkuk itu dengan dua tangan. Dia tidak menjawab. Tapi dia juga tidak menaruhnya lagi."}]}]},
				{"w": "qian7", "t": "Pergilah, Master. Sebentar lagi mereka kembali. Tiga anak dari Cloudrest ada di ruang ketiga di Nether Moon Abyss. Mereka bukan sepertiku. Mereka cuma baru seminggu, dan kangen. ...Aku nggak pernah bilang ini. Kebetulan saja aku ngomong sendiri."}]},
			{"musik": ""},
			{"w": "", "t": "Waktu kamu sampai di mulut kuil, dari dalam terdengar satu langkah kecil menyusul, berhenti, lalu berjalan ke arah lain. Dia masih duduk di dekat pintu. Kali ini di dekat pintu mereka."},
			{"w": "", "t": "Nether Moon Abyss ada di ujung barat daya, satu daerah lagi sesudah Bone Orchard. Di sana bulan terbit dari bawah, dan ketuanya hafal seribu empat ratus dua belas nama."}]},

	{"id": "wuming", "title": "Orang Tanpa Nama", "desc": "Hadapi Ye Wuming, ketua Nether Moon Sect, di Nether Moon Abyss, sebelah barat Bone Orchard. Siapkan pil penyembuh. Ikuti penanda ke jurang tempat bulan terbit dari bawah.", "type": "kill", "what": "wuming", "goal": 1, "npc": "", "peta": "w06",
		"reward": {"stone": 13000, "core3": 4, "tinta": 30, "xp": 2200000},
		"say": {
			"gutao": ["Kalau Ketua menang, tanyakan sesuatu untukku. Seribu empat ratus dua belas nama itu, dia menghafalnya pakai cara apa. Aku harus menulis semuanya, dan tetap saja luntur.", "Bawa dua senjata, Ketua. Satu untuk yang jauh, satu untuk yang menempel, dan tukar dengan [ganti]. Kalau masih ada Dao Point yang menganggur, habiskan dulu di [pohon]. Yang menganggur tidak pernah menolong siapa pun."],
			"xiaoman": ["Hajar orangnya, Master! Terus bilangin makasih, soalnya dia ngasih Qi An kue. Terus hajar lagi! Aku bingung, sumpah."],
			"yuze": ["Kudengar dia tidak bersuara waktu bertarung. Kalau lampu di sekitarmu mati, jangan panik. Itu nasihat dari ahlinya panik."],
			"heshi": ["Empat orang pulang. Aku masak empat."]},
		"done": [
			{"gambar": "cg_b16_2"},
			{"w": "", "t": "Ye Wuming jatuh berlutut di tepi jurang. Bulan ungu itu menggantung di bawah kakinya. Di kiri dan kanan, ratusan orang bertopeng putih berdiri diam. Mereka tidak menyerang. Mereka cuma melangkah maju, semuanya, berdiri di antara kamu dan ketua mereka."},
			{"w": "wuming", "t": "Mundur, semua. Lu Fan, kakimu belum sembuh. Nenek Sang, di sini licin. Aku tidak apa-apa."},
			{"w": "", "t": "Mereka tidak mundur. Seorang nenek melepas topengnya, menyampirkannya di sabuk, dan mengangkat tongkat ke arahmu dengan tangan gemetar. Kamu menurunkan senjatamu."},
			{"w": "kau", "t": "Namamu sendiri siapa? Wuming artinya tanpa nama."},
			{"w": "wuming", "t": "Seorang juru sensus menulisnya. Umurku lima tahun, berdiri di samping mayat ibuku. Dia bertanya, aku tidak bisa menjawab. Dia menulis 'tanpa nama', lalu menguap. Itu catatan pertama tentang aku di dunia ini."},
			{"w": "wuming", "t": "Jadi aku menghafal. Semua yang ditinggal, semua yang salah dipanggil. Sekte besar membuang murid luar mereka ke parit sesudah perang. Aku menguburkannya. Aku tanya dulu siapa namanya, ke temannya, ke sepatunya, ke apa saja."},
			{"w": "wuming", "t": "Yang bangkit di sebelahku waktu kita bertarung tadi, itu Yellow Springs Requiem. Ujung paling luar dari Quiet Souls di Dao Tree. Orang mengira itu jurus memanggil arwah. Bukan. Kamu cuma menyebut namanya, dan mereka datang sendiri."},
			{"jika": "dao:sukma", "isi": [{"w": "wuming", "t": "Kamu juga lewat Quiet Souls. Aku mendengarnya dari caramu melangkah, seperti orang yang takut membangunkan. Kalau suatu hari kamu sampai ke ujungnya, tanyakan dulu siapa namanya. Baru minta tolong."}]},
			{"w": "", "t": "Ada langkah kaki kecil dari arah lorong. Empat orang keluar dari ruang ketiga. Tiga anak muda bergandengan, matanya bengkak, dan di belakang mereka seseorang yang memegang lentera."},
			{"jika": "ingat_qian", "isi": [
				{"w": "qian7", "t": "Pintu belakangnya beres, Master! Penjaganya kusapa, dia menyapa balik, terus dia lupa kenapa dia berdiri di situ. Eh. Halo, Ketua Ye. Maaf, ya. Aku yang bohong."},
				{"w": "wuming", "t": "...Aku tahu. Denahmu bagus sekali, tapi tidak ada sekte yang punya sebelas kandang ayam. Kubiarkan. Baru kali ini ada yang mencuri dari kami dengan cara mencuci piring dulu."}],
			"lain": [
				{"w": "qian7", "t": "Tiga anak ini mau pulang, Ketua Ye. Jadi kuantar. Aku sendiri... belum tahu. Aku cuma mengantar."},
				{"w": "", "t": "Lentera yang dia pegang lentera dari lorong Cloudrest. Dia membawanya sejak malam dia pergi. Minyaknya masih penuh."},
				{"w": "wuming", "t": "Kamu masih mengisinya tiap malam. Aku melihatnya. Orang yang sudah selesai menunggu tidak mengisi minyak, Qi An."}]},
			{"w": "wuming", "t": "Kuberi tahu apa yang kutakuti, Ketua Cloudrest. Di dinding sana ada satu baris yang tidak pernah bisa kuisi. Orang-orang yang naik ke langit. Dua puluh tiga orang dalam delapan ratus tahun. Orang paling hebat, paling dikenal, semuanya berpesan 'nanti kukabari'."},
			{"w": "wuming", "t": "Tidak ada satu pun yang pernah berkabar. Tidak satu surat, tidak satu mimpi. Aku bertanya kepada orang mati, dan mereka tidak ada di antara orang mati. Pikirkan itu, karena menurutku tidak lama lagi kamu juga dipanggil.", "r": "sedih"},
			{"w": "", "t": "Bulan di bawah jurang itu bergerak pelan. Semua topeng menghadap ke arahmu. Mereka tidak takut kehilangan ketuanya. Mereka takut tidak ada lagi yang menyebut mereka besok pagi."},
			{"pilih": [
				{"t": "Tetaplah di sini. Jangan ambil orang diam-diam lagi. Yang mau pulang, biarkan pulang.", "set": "bulan_damai", "sekte": {"hubungan": {"nether": 45}, "nama": 10, "kabar": "Nether Moon Sect membuka pintunya. Yang mau pulang boleh pulang, yang mau tinggal boleh tinggal."}, "isi": [
					{"w": "wuming", "t": "Kamu menang, dan syaratmu cuma pintu."},
					{"w": "kau", "t": "Pintu yang ada dua arahnya."},
					{"w": "", "t": "Malam itu, seratus dua puluh orang menaruh topengnya di bibir sumur dan berjalan pulang dengan surat pengantar yang ditulis tangan. Sisanya tinggal. Tidak ada yang ditanya kenapa."}]},
				{"t": "Bacakan semua nama itu. Kami tulis, dan kami antar pulang satu-satu. Malam ini juga.", "set": "bulan_bubar", "sekte": {"hubungan": {"nether": 20}, "nama": 25, "kabar": "Seribu empat ratus dua belas nama dibacakan di Nether Moon Abyss. Topeng mereka dilepas malam itu juga."}, "isi": [
					{"w": "wuming", "t": "Semuanya? Itu sampai pagi."},
					{"w": "kau", "t": "Ada yang menunggumu di tempat lain?"},
					{"w": "", "t": "Dia membacakannya sampai matahari terbit. Qi An menulis dengan tangan kiri waktu tangan kanannya kram. Yang tidak punya rumah lagi memilih tinggal di jurang itu, sebagai tamu. Tanpa topeng, dan dengan lobak."}]}]},
			{"jika": "bulan_damai", "isi": [{"w": "wuming", "t": "Kapan pun kamu lupa satu orang, dia akan datang ke sini, dan aku akan mencatatnya. Anggap itu ancaman. Atau anggap itu bantuan. Tergantung kamu."}],
				"lain": [{"w": "wuming", "t": "Seumur hidup aku yang menghafal. Baru sekarang ada yang memintaku membacakannya. ...Ada satu nama yang belum kubaca. Punyaku. Aku tidak punya."}, {"w": "qian7", "t": "Ye Wuming. Bagus, kok. Kalau dipanggil pelan-pelan, itu sudah nama."}]},
			{"gambar": ""},
			{"w": "", "t": "Kalian berjalan pulang. Tiga anak di depan, kamu di tengah. Di belakang, agak jauh, ada cahaya lentera kecil yang mengikuti. Kalau kamu berhenti, cahaya itu berhenti. Kamu tidak menoleh. Kamu cuma berjalan lebih pelan."}]},

	{"id": "bangku_ketujuh", "title": "Bangku Ketujuh", "desc": "Qi An mengikutimu sampai ke Cloudrest Peak, lalu berhenti di pelataran dan tidak tahu harus berdiri di mana. Temui dia.", "type": "talk", "npc": "qian7",
		"reward": {"stone": 12000, "p_luka": 5, "sutra": 20, "xp": 2200000},
		"say": {
			"gutao": ["Dia di pelataran, Ketua. Aku melihatnya. Aku melihatnya dari tadi, dan tidak kulepaskan. Sana, gantian. Mataku perih."],
			"xiaoman": ["Sst, Master! Dia sudah di situ setengah jam! Kita semua pura-pura sibuk supaya dia nggak kabur! Aku sudah menyapu tiang yang sama sembilan kali!"],
			"heshi": ["Nasinya masih hangat. Kupegangi."],
			"yuze": ["Aku tidak menangis. Ada minyak lampu masuk ke mata. Dua-duanya."]},
		"done": [
			{"jam": 0.8},
			{"jika": "qian_khianat", "isi": [
				{"w": "qian7", "t": "Aku nggak masuk, kok. Aku cuma mengantar mangkuk. Ini. Sudah kucuci. Sama... denahnya. Yang asli. Ketua Ye mengembalikannya. Katanya, 'Bukan punyaku.'", "r": "sedih"},
				{"w": "qian7", "t": "Kuncinya semua harus diganti, Master. Aku sudah bikin daftarnya, engsel yang bunyi juga. Habis itu aku pergi. Aku tahu jalannya."},
				{"w": "", "t": "Tidak ada yang bergerak. Seluruh sekte berdiri di pelataran, dan tidak ada yang tahu harus bilang apa kepada orang yang membocorkan rumah mereka, dan yang rumahnya mereka lupakan duluan."},
				{"w": "", "t": "Yang pertama bergerak Jenderal. Ayam itu turun dari bahu He Shi, berjalan melintasi pelataran, dan duduk di atas kaki Qi An. Lalu dia memejamkan mata, seolah urusannya sudah selesai."},
				{"w": "heshi", "t": "Jenderal kenal kamu. Dari dulu. Kami yang lambat.", "r": "sedih"}],
			"lain": [
				{"w": "qian7", "t": "Aku pulang. Eh, maksudku, permisi. Eh, maksudku, aku pulang. Yang mana yang benar?", "r": "senyum"},
				{"w": "", "t": "Belum sempat ada yang menjawab, Old Gu keluar dari aula membawa cangkir teh di tangan kiri dan selembar kertas basah di tangan kanan. Kertas itu ada bekas lingkaran cangkir di tengahnya."},
				{"w": "gutao", "t": "Surat izin. Tiga rangkap. Di bawah cangkirku. Aku menyeruput teh di atas surat ini selama sembilan hari, sambil bertanya-tanya ke mana kamu pergi.", "r": "marah"},
				{"w": "gutao", "t": "Izinnya kukabulkan. Terlambat sembilan hari. Denda keterlambatan ditanggung bagian tata usaha. Bagian tata usaha itu aku.", "r": "sedih"}]},
			{"w": "xiaoman", "t": "Sudah, SUDAH! Aku nggak kuat! Qi An! Ikut! Ada yang mau ditunjukin! Jangan nginjak yang di situ, catnya masih basah!"},
			{"w": "", "t": "Dia ditarik ke gerbang. Di sepanjang dinding dalam sekarang ada tujuh bangku. Enam yang pertama polos. Yang ketujuh, yang paling dekat pintu, ada tulisannya. Diukir dalam sekali, supaya hujan apa pun tidak sanggup menghapusnya."},
			{"w": "", "t": "'QI AN. Kalau kosong, cari.'"},
			{"w": "yuze", "t": "Kata-katanya dariku. Tadinya lebih panjang dan lebih indah, ada perumpamaan burung bangaunya. Mereka memotongnya. Aku memaafkan mereka."},
			{"w": "heshi", "t": "Kamu suka duduk dekat pintu. Jadi bangkunya yang ke pintu."},
			{"w": "", "t": "Qi An membaca tulisan itu. Dia mengulurkan tangan, tidak jadi menyentuhnya, dan memandang kalian satu per satu, seperti orang yang memeriksa apakah ini lelucon dan sudah siap ikut tertawa."},
			{"w": "xiaoman", "t": "Qi An."},
			{"w": "yuze", "t": "Qi An."},
			{"w": "heshi", "t": "Qi An."},
			{"w": "gutao", "t": "Qi An. Nomor tujuh. Berangkat, tercatat. Pulang, tercatat."},
			{"w": "", "t": "Jenderal berkokok sekali, singkat. Kali ini tidak ada yang bilang itu cuma kokok."},
			{"pilih": [
				{"t": "Qi An. Duduklah. Itu tempatmu.", "sekte": {"setia": 4}, "isi": [
					{"w": "", "t": "Dia duduk. Di pinggir dulu, seperti orang di ruang tunggu. Lalu pelan-pelan bergeser ke tengah. Lalu dia menangis, keras, berantakan, tanpa minta maaf satu kali pun."},
					{"w": "", "t": "Itu suara paling berisik yang pernah keluar darinya sesudah lonceng Fogbell. Semua orang mendengarnya sampai dapur."}]},
				{"t": "(Duduk duluan di bangku itu. Sisakan tempat di sebelahnya.)", "sekte": {"setia": 4}, "isi": [
					{"w": "qian7", "t": "Permisi, itu... itu ada namanya, Master."},
					{"w": "kau", "t": "Oh. Punya siapa?"},
					{"w": "", "t": "Mulutnya bergetar. 'Punyaku,' katanya. Lalu lebih keras, 'Itu punyaku!' Lalu dia duduk, menyenggolmu minggir dengan bahu, dan menangis di lengan bajumu sampai basah kuyup."}]}]},
			{"w": "", "t": "Tiga anak itu berdiri di gerbang, belum berani masuk. Xiaoman menghampiri mereka dengan tiga lembar kayu kosong dan sebuah pisau ukir. 'Nama?' katanya. 'Yang jelas. Aku mau tulis yang benar. Kalian suka makan apa?'"},
			{"w": "qian7", "t": "Mu Heng, Dai Rou, Chu Yan. Mu Heng suka tahu. Dai Rou nggak bisa tidur kalau gelap. Chu Yan malu tanya jalan, jadi antar saja. ...Master, mereka mau coba lagi dari awal. Boleh?"},
			{"w": "qian7", "t": "Terus ini, Master. Dari pohon paling ujung di Bone Orchard. Buah di sana semuanya bau rumah, padahal bohong. Yang satu ini nggak bau apa-apa, jadi nggak ada yang pernah melirik. Aku kenal rasanya. Makanya kupetik."},
			{"w": "", "t": "Dia membuka lipatan kain. Buahnya kecil dan kusam, tapi hangat, seperti baru dilepas dari genggaman orang. Old Gu berhenti menulis. 'Itu Dao Fruit,' katanya. 'Seribu orang lebih lewat di bawahnya tiap hari, dan tidak ada yang melihat.'"},
			{"set": "buah_dao_10"}, {"w": "", "t": "Kamu memakannya sambil berdiri di antara mereka. Rasanya biasa saja di gigitan pertama. Di gigitan terakhir, kamu tidak mau buah itu habis. Dao Point-mu bertambah satu (tekan [pohon] untuk memakainya)."},
			{"jika": "pasangan", "isi": [{"w": "", "t": "Pasanganmu datang membawa selimut dan menyampirkannya di bahu Qi An tanpa bertanya apa-apa. Lalu selimut kedua untukmu. 'Kalian sama saja,' katanya. 'Pergi semua, pulangnya kedinginan.'"}]},
			{"w": "", "t": "Malam itu Old Gu berdiri di depan papan absen untuk membaca nama yang terbalik. Dia menunggu. Semua orang menunggu. Tidak ada yang terbalik. Dia berdeham, dan tetap membacanya, semuanya, satu per satu, karena sayang kalau tidak."},
			{"sekte": {"calon": {"nama": "Mu Heng", "jk": "l", "bakat": 58, "asal": "cerita", "riwayat": ["Pernah pergi dari Cloudrest pada malam hari. Pulang sebelum pagi, dan disisakan tahu."]}}},
			{"sekte": {"calon": {"nama": "Dai Rou", "jk": "p", "bakat": 66, "asal": "cerita", "riwayat": ["Menangis seminggu sebelum ada yang bertanya kenapa. Sekarang ditanya tiap pagi, sampai dia bosan."]}}},
			{"sekte": {"calon": {"nama": "Chu Yan", "jk": "p", "bakat": 72, "asal": "cerita", "riwayat": ["Tidak berani menanyakan jalan. Sekarang dialah yang mengantar semua orang baru."]}}}]},

	{"id": "gelap_terang", "title": "Lampu yang Tidak Dinyalakan", "desc": "Capai ranah Saint Emperor (tahap 57). Racik Nine Thrones Pill lalu Rising Sun Pill di Alchemy Pavilion saat harus menerobos ranah besar. Dune Bone untuk pil itu berasal dari Drifting Sands di barat. Setelah itu temui Old Gu.", "type": "stage", "goal": 57, "npc": "gutao",
		"reward": {"stone": 15000, "p_latih2": 4, "p_heal2": 8, "xp": 2600000},
		"say": {
			"gutao": ["Untuk Nine Thrones Pill perlu Sun Ember dari Crimson Basin, Iron Heart, dan Cloud Dew. Untuk Rising Sun Pill perlu Dune Bone. Beli selagi bisa, Ketua. Jalan ke selatan mulai banyak ditutup."],
			"xiaoman": ["Mu Heng ternyata jago banget nangkap ayam. Jenderal tersinggung. Sekarang mereka saingan, dan itu tontonan paling seru tiap sore."],
			"qian7": ["Tadi ada orang baru duduk di bangkuku. Terus dia lihat tulisannya, loncat, bilang permisi. Aku bilang nggak apa-apa, dan kali ini beneran nggak apa-apa!"],
			"yuze": ["Langit di selatan makin merah tiap malam. Kata orang indah. Aku pernah tinggal di bawahnya. Kalau merahnya begitu, artinya tungku mereka menyala semua."],
			"heshi": ["Gembok baru. Semua. Engsel yang bunyi kubiarkan. Biar tahu kalau ada yang pulang."]},
		"done": [
			{"jam": 0.95},
			{"w": "", "t": "Petir ranah barumu memadamkan semua lampu di gunung sekaligus. Lorong asrama gelap gulita. Kamu turun tergesa-gesa, karena kamu tahu siapa yang tidak bisa tidur dalam gelap."},
			{"w": "", "t": "Kamu menemukannya di tangga asrama. Ling Yuze duduk memeluk lutut, dahinya berkeringat, matanya terpejam rapat. Di sebelahnya duduk Qi An. Di antara mereka ada lampu minyak. Lampu itu tidak dinyalakan."},
			{"w": "qian7", "t": "Sst, Master. Dia lagi latihan. Aku tawari korek, dia nggak mau. Katanya, 'Duduk saja di situ. Napas yang keras.' Jadi aku napas."},
			{"w": "yuze", "t": "Kamu berjalan ke kuil musuh sendirian selama sembilan hari. Aku tidak sanggup berjalan ke kamar kecil. Aku merasa perlu menyamakan kedudukan.", "r": "sedih"},
			{"w": "qian7", "t": "Sudah berapa lama, ya? Dua ratus tarikan napas. Kemarin lima puluh."},
			{"pilih": [
				{"t": "(Duduk di sebelah yang satunya. Ikut bernapas.)", "isi": [{"w": "", "t": "Kalian bertiga duduk di dalam gelap. Lama-lama mata terbiasa, dan ternyata gelap itu ada isinya: tangga, pohon, dua orang. Yuze membuka sebelah matanya. 'Oh,' katanya. 'Cuma ini?'"}]},
				{"t": "Yuze, di tempatmu dulu, siapa yang memadamkan lampunya?", "isi": [{"w": "yuze", "t": "Namanya Ruang Gerhana. Aslinya gudang, tanpa jendela. Kata Yan Zhuo, api yang takut padam akan menyala lebih besar. Aku sebelas tahun. Dia benar soal apinya. Dia cuma tidak pernah bertanya soal yang di dalam apinya.", "r": "sedih"}]}]},
			{"w": "", "t": "Lalu gelap itu hilang. Bukan karena lampu. Seluruh langit selatan menyala merah, dari ujung ke ujung, seperti matahari terbit di tengah malam dari arah yang salah."},
			{"w": "", "t": "Old Gu datang dari gerbang. Dia tidak membawa sapu, dan dia tidak berjalan di atas batu seperti biasa. Dia menginjak daun."},
			{"w": "gutao", "t": "Selamat atas ranah barunya, Ketua. Maaf, kabarnya jelek, dan aku tidak bisa membuatnya lucu. Ini menancap di tiang gerbang."},
			{"w": "", "t": "Sebatang anak panah emas, masih panas. Suratnya pendek: 'Kembalikan Ling Yuze sebelum matahari terbit. Dia milik Golden Crow. Atau kami terbitkan matahari di atas gunungmu.'"},
			{"w": "", "t": "Yuze membacanya dua kali. Dia melipatnya rapi-rapi, seperti orang yang sudah lama tahu suratnya akan datang. Lalu dia merapikan kerah bajunya sampai menutup leher."},
			{"w": "yuze", "t": "Master pernah kuminta satu hal. Kalau aku harus dikembalikan, beri tahu aku semalam sebelumnya. Ini... sudah malam.", "r": "sedih"},
			{"pilih": [
				{"t": "Ini malam sebelum apa-apa. Kamu tidak ke mana-mana. Sudah malam, tidur sana.", "sekte": {"setia": 3}, "isi": [{"w": "yuze", "t": "...Aku benci tempat ini. Tidak ada yang pernah membiarkanku jadi pahlawan yang tragis.", "r": "sedih"}, {"w": "", "t": "Dia mengatakannya sambil tersenyum lebar, dan suaranya pecah di tengah."}]},
				{"t": "(Bakar surat itu dengan apinya sendiri. Pakai untuk menyalakan lampu Qi An.)", "sekte": {"setia": 3}, "isi": [{"w": "", "t": "Kertas emas ternyata terbakar terang sekali. Lampu itu menyala, kecil dan kuning, di bawah langit yang merah."}, {"w": "qian7", "t": "Nah. Yang ini lebih enak dilihat."}]}]},
			{"w": "heshi", "t": "Aku jaga gerbang."},
			{"w": "", "t": "Tidak ada yang mendengar He Shi datang. Dia berdiri di sana dengan Jenderal di bahu, menepuk tiang kiri yang dulu dipikulnya sendiri dari kaki gunung. Lalu dia duduk di depannya, menghadap ke selatan. Dia kelihatan betah."}]},
]
