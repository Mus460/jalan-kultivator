extends RefCounted
## Bab 11: Murid Nomor Tujuh. Format: CERITA.md. Benang merah dan rahasia: RANCANGAN.md bagian 6 dan 7.
## "ingat_qian" menentukan bab 16; bab ini tidak pernah memberi tahu siapa pria bertopeng putih itu.
const JUDUL := "Murid Nomor Tujuh"
const QUESTS := [
	{"id": "tujuh", "title": "Sandal yang Lebih Sepasang", "desc": "Kumpulkan 7 murid. Terima calon murid yang menunggu di gerbang lewat panel sekte. Satu Disciple Dormitory hanya muat 6 orang per tingkat, jadi naikkan tingkatnya atau bangun satu lagi. Setelah itu temui Old Gu.", "type": "sekte", "what": "murid", "goal": 7, "npc": "gutao",
		"reward": {"stone": 1000, "beras": 50, "teh": 5, "xp": 13000},
		"say": {
			"fangyu": ["Bukan sandalku, Kek! Sandalku dari tali jaring, dan yang kiri sudah hanyut sejak Lantern Harbor. Aku ke mana-mana pakai satu."],
			"qiaoqiao": ["Aku mengukir boneka tiap orang yang makan di meja ini. Jumlahnya selalu lebih satu dari yang duduk. Yang terakhir mukanya tenang. Aku tidak ingat itu siapa."],
			"gutao": ["Kita perlu tujuh murid, Ketua. Periksa gerbang tiap hari, selalu ada yang datang. Kalau ranjangnya penuh, tambah asrama dulu.", "Soal sandal itu, sudah kuhitung empat kali. Tetap lebih sepasang. Aku mulai tidak suka sandal."],
			"xiaoman": ["Ada yang tiap malam mengisi minyak lampu di lorong. Kukira Yuze. Kata Yuze bukan. Kukira He Shi. Kata He Shi, 'Bukan.' Jangan-jangan hantu, Master? Hantu kok rajin?"],
			"yuze": ["Bukan aku yang mengisi lampu itu. Tapi siapa pun orangnya, dia yang terbaik di antara kalian semua."],
			"heshi": ["Ada yang kasih makan Jenderal. Bukan aku."]},
		"done": [
			{"gambar": "cg_b11_1"},
			{"w": "", "t": "Makan malam bersama. Meja sudah sambung dua, orang bicara bersamaan, dan sup diperebutkan. Old Gu berdiri di ujung ruangan membacakan absen. Nama demi nama menjawab, ada yang dengan mulut penuh."},
			"Sudah semua. Cocok dengan buku. Berarti sandalnya yang salah.",
			{"w": "qian7", "t": "Maaf... aku belum."},
			{"w": "", "t": "Seisi meja menoleh ke kiri. Lalu ke kanan. Lalu ke ujung meja, ke kursi yang dari tadi dikira semua orang kosong. Di situ duduk seorang gadis berwajah tenang, mangkuknya sudah separuh habis."},
			{"efek": "guncang"},
			{"w": "yuze", "t": "HANTU!", "r": "kaget"},
			{"w": "xiaoman", "t": "HANTU RAJIN!", "r": "kaget"},
			{"w": "qian7", "t": "Bukan, kok. Aku Qi An. Aku sudah tiga hari di sini. Ranjangku yang di sebelah Xiaoman."},
			{"w": "xiaoman", "t": "Sebelahku? Tapi tiap malam aku ngobrol sama... ya ampun. Itu kamu? Kukira aku ngobrol sama tembok yang ramah!", "r": "kaget"},
			{"jika": "sekte:tokoh:fangyu:1", "isi": [
				{"w": "qiaoqiao", "t": "Oh. Berarti ini kamu."},
				{"w": "", "t": "Qiao Qiao mengeluarkan sebuah boneka bambu dari sakunya: seorang gadis berwajah tenang, memegang teko. Qi An menerimanya dengan dua tangan, dan sejak itu boneka itu tidak pernah ada di tempat yang bisa hilang."}]},
			{"w": "qian7", "t": "Nggak apa-apa. Ceritanya seru. Aku senang diajak ngobrol."},
			{"w": "", "t": "Old Gu membalik bukunya dari depan ke belakang. Wajahnya memucat. Empat puluh tahun dia mencatat setiap daun yang jatuh, dan dia melewatkan satu orang utuh."},
			"Kamu datang hari apa? Lewat gerbang? Siapa yang menerima?",
			{"w": "qian7", "t": "Lewat gerbang, pagi-pagi, tepat sesudah murid keenam. Kakek bilang, 'Masuk, jangan injak yang baru disapu.' Terus Kakek menulis tentang daunnya."},
			{"w": "", "t": "Memang ada. 'Daun, tiga. Diinjak, tidak.' Tidak ada namanya. Kalau dihitung dengan benar, dia murid nomor tujuh, dan semua yang masuk sesudahnya harus digeser satu."},
			{"pilih": [
				{"t": "Jadi kamu yang mengisi lampu lorong dan memberi makan Jenderal?", "isi": [{"w": "qian7", "t": "Iya. Yuze jalannya cepat sekali kalau lorongnya gelap, takutnya jatuh."}, {"w": "yuze", "t": "Itu latihan lari. ...Tapi terima kasih. Minyaknya jangan kurang."}]},
				{"t": "Kenapa tidak bilang dari hari pertama?", "isi": [{"w": "qian7", "t": "Sudah. Tadi pagi juga sudah. Suaraku memang nggak pernah sampai. Dari dulu begitu, bukan salah siapa-siapa."}]},
				{"t": "Selamat datang, Qi An. Maaf telat tiga hari.", "isi": [{"w": "", "t": "Dia membuka mulut, lalu menunduk ke mangkuknya. Supnya mendadak perlu diperhatikan sekali."}, {"w": "qian7", "t": "...Nggak telat, kok. Biasanya lebih lama.", "r": "senyum"}]}]},
			{"sekte": {"murid_tokoh": "qian7"}}, {"gambar": ""},
			"Kucatat sekarang. Nomor tujuh, Qi An. Kerugian: kehormatanku sebagai tukang catat.",
			{"w": "", "t": "Semua tertawa, lalu ribut lagi soal sup. Tidak sampai sepuluh hitungan kemudian, seseorang mengulurkan tangan ke kursi di ujung meja itu untuk menaruh mantelnya. Qi An memeganginya tanpa mengeluh."}]},

	{"id": "nama_yang_lupa", "title": "Nama yang Selalu Terlewat", "desc": "Bicaralah dengan Qi An di Cloudrest Peak.", "type": "talk", "npc": "qian7",
		"reward": {"stone": 600, "p_latih": 1, "xp": 14000},
		"say": {
			"gutao": ["Tadi pagi kupanggil absen lagi, dan aku melewatkannya lagi. Padahal namanya sudah kugarisbawahi. Bicaralah dengannya, Ketua. Aku malu."],
			"xiaoman": ["Qi An di mana? Lho, tadi dia ada di sebelahku. Mungkin sampai sekarang masih, sih. Qi An?"],
			"yuze": ["Aku sudah menghafal namanya. Qi... Qi sesuatu. Jangan tertawa. Ini aneh. Ingatanku sempurna."],
			"heshi": ["Dia baik. Yang itu. Siapa, ya."]},
		"done": [
			{"jam": 0.88},
			{"w": "", "t": "Kamu menemukannya di lorong asrama, menuang minyak ke lampu satu per satu. Sebenarnya kamu sudah dua kali melewati lorong itu. Baru yang ketiga kali kamu sadar ada orangnya."},
			"Eh, Master bisa lihat aku? Maaf. Maksudku, selamat malam.",
			{"w": "kau", "t": "Kenapa orang selalu lupa padamu?"},
			"Aku juga nggak tahu. Dari kecil begitu. Ibuku pernah mengunci rumah waktu aku masih di dalam. Bukan jahat. Beliau betul-betul kaget waktu pulang.",
			"Ini sekte kelimaku, Master. Di yang keempat, mereka pindah gunung. Semua orang, semua barang, sampai kucingnya. Paginya aku bangun, dan rumahnya sudah kosong.",
			{"w": "qian7", "t": "Aku tunggu sebelas hari. Bukan apa-apa, cuma takut mereka ingat di tengah jalan, terus balik, terus aku malah nggak ada. Kan kasihan mereka.", "r": "sedih"},
			{"w": "", "t": "Dia mengatakannya seperti menceritakan cuaca. Lampu yang terakhir menyala. Baru sekarang kamu perhatikan, minyak di teko itu dibelinya sendiri. Harganya ditulis kecil-kecil di telapak tangannya."},
			"Aku nggak minta banyak, kok. Aku cuma punya satu permainan. Kalau ada yang menyebut namaku tanpa kuberi tahu dulu, hari itu kuberi bintang. Bulan ini baru dua bintang. Dua-duanya dari ayam. Mungkin itu cuma kokok.",
			{"w": "qian7", "t": "Master boleh main juga. Nggak usah sekarang. Besok pagi, di pelataran. Kalau Master lupa, nggak apa-apa, sungguh."},
			{"jam": 0.27},
			{"w": "", "t": "Pagi harinya pelataran ramai. Surat menumpuk, atap bocor, dua murid bertengkar soal selimut. Di tengah itu semua, seorang gadis berdiri dengan sapu di tangan dan memandangmu. Kamu yakin kalian ada janji. Kamu yakin kamu tahu namanya."},
			{"pilih": [
				{"t": "Qi An. An, yang artinya tenang. Ikut aku sebentar.", "set": "ingat_qian", "isi": [
					{"w": "", "t": "Sapunya jatuh. Kamu menggandeng lengannya ke pintu asrama, mengambil pisau kecil, dan mengukir di tiangnya, di tempat yang pasti dilewati semua orang: 'Qi An. Nomor tujuh. Tinggal di sini.'"},
					{"w": "kau", "t": "Kalau aku lupa lagi, tiang ini yang mengingatkan. Kalau tiangnya roboh, kuukir di tiang yang baru."},
					{"w": "", "t": "Dia meraba ukiran itu satu huruf demi satu huruf, seperti memastikan tidak akan luntur."},
					{"w": "qian7", "t": "Master, bintangnya boleh kuberi lebih dari satu, nggak? Kayaknya hari ini satu nggak cukup.", "r": "senyum"}]},
				{"t": "Qi... Lan? Maaf, banyak sekali orang baru belakangan ini.", "isi": [
					{"w": "qian7", "t": "Hampir! Depannya sudah benar. Itu sudah bagus sekali, Master. Biasanya orang bilang 'eh, kamu'.", "r": "senyum"},
					{"w": "", "t": "Dia tersenyum lebar, membungkuk, dan melanjutkan menyapu. Waktu kamu ingat nama yang benar, hari sudah sore, dan dia sudah tidak di situ."}]},
				{"t": "Nanti dulu, ya. Kalau ada perlu, bilang ke Old Gu.", "isi": [
					{"w": "qian7", "t": "Oh. Iya, Master. Nggak ada apa-apa, kok."},
					{"w": "", "t": "Kamu berjalan lagi. Baru tujuh langkah kemudian kamu merasa ada yang tertinggal. Kamu memeriksa saku, memeriksa surat-surat. Lengkap semua. Perasaan itu tidak hilang sampai malam."}]}]},
			{"w": "", "t": "Malamnya, lampu di lorong asrama tetap menyala semua, seperti biasa. Yuze tidur nyenyak. Tidak ada yang bertanya siapa yang mengisinya."}]},

	{"id": "misi_pertama", "title": "Yang Berangkat dan yang Pulang", "desc": "Kirim murid menyelesaikan 3 misi luar. Buka papan misi di panel sekte, pilih misi yang peluangnya bagus, dan tunggu regunya pulang. Mission Hall menambah jumlah regu. Setelah itu temui Old Gu.", "type": "sekte", "what": "misi_selesai", "goal": 3, "npc": "gutao",
		"reward": {"stone": 1200, "p_luka": 3, "ped1": 2, "xp": 15000},
		"say": {
			"fangyu": ["Kirim aku, Master! Aku sudah sering mengantar titipan di pulau. Paling jauh setengah hari, sih. Kalau jalannya lewat laut dalam, nah, itu, anu, Qiao Qiao saja."],
			"gutao": [{"jika": "sekte:tokoh:fangyu:1", "isi": ["Ini bukan ronda kebun seperti di pulau, Ketua. Perginya berhari-hari, dan yang pulang bisa saja luka. Jadi pilih orangnya pelan-pelan."]}, "Permintaan tolong dari desa-desa sudah menumpuk. Pilih yang ringan dulu, Ketua. Peluangnya tertulis di papan misi. Kalau di bawah separuh, jangan.", "Murid yang pergi butuh beberapa hari. Kalau tidak mau menunggu, bersemedilah.", {"jika": "!stage:30", "isi": ["Sambil menunggu regu, Ketua juga jangan diam di tempat. Naik ke Mystic Immortal butuh Mystic Dew Pill. Teh dan bunga teratai kita punya, Jade Root-nya dari Jade River."]}],
			"xiaoman": ["Kirim aku, kirim aku! Aku janji pulang bawa oleh-oleh. Yang dibeli!"],
			"yuze": ["Aku siap berangkat. Asalkan siang. Bukan karena apa-apa. Pencahayaannya lebih bagus untuk gerakanku.", "Sebelum berangkat, tiap orang kusuruh menunjukkan satu cabang di Dao Tree-nya. He Shi War Hammer. Xiaoman Moonless Fangs. Qi... yang satu lagi bilang Threads of Kinship. Siapa, ya, tadi?"],
			"heshi": ["Bekal sudah. Jenderal ikut?"],
			"qian7": [{"jika": "ingat_qian", "isi": ["Master lewat tiang itu tiap pagi, ya? Aku lihat Master menyentuh ukirannya. Aku nggak ngintip. Cuma kebetulan berdiri di depannya."], "lain": ["Aku boleh ikut misi juga, nggak? Namaku sudah kutulis di papan. Di bawah, agak kecil. Nggak kelihatan, ya?"]}]},
		"done": [
			{"w": "", "t": "Misi ketiga selesai. Regu dari Fogbell Coast baru pulang, basah, bau ikan, dan bangga setengah mati. Penduduk desa memberi mereka sekarung kerang dan satu lagu yang tidak bisa berhenti mereka nyanyikan."},
			{"w": "xiaoman", "t": "Sukses! Aku ikut menyusul ke sana, Master, bantu-bantu. Kabutnya tebal banget, tapi kemahnya enak. Tiap malam ada api, ada sup, kaus kaki dikeringkan. Siapa sih yang masak? Enak, lho.", "r": "senyum"},
			{"w": "heshi", "t": "Bukan aku."},
			{"w": "yuze", "t": "Bukan aku juga. Kukira kamu."},
			{"w": "xiaoman", "t": "Aku? Aku kan nggak bisa masak. Terus yang bangun paling pagi menyalakan api itu..."},
			{"w": "", "t": "Nyanyian berhenti. Xiaoman menghitung jarinya sekali. Lalu sekali lagi, lebih pelan."},
			{"jika": "ingat_qian", "isi": [
				{"w": "", "t": "Kamu sudah berdiri sebelum dia selesai. Tadi pagi, waktu kamu menyentuh ukiran di tiang asrama, minyak lampu lorong kosong. Sudah dua hari kosong. Kamu mengira dia sakit."},
				{"w": "kau", "t": "Qi An. Mana Qi An?"},
				{"w": "xiaoman", "t": "Dia ikut sama kami, Master. Dia ikut dari awal. Aku baru ingat sekarang. Kenapa aku baru ingat sekarang?!", "r": "kaget"}],
			"lain": [
				"Minyak lampu lorong sudah dua hari kosong. Kemarin kutulis: 'Minyak, habis. Penyebab, tidak jelas.' Tadi aku membaca nomor tujuh di buku, dan aku harus membacanya tiga kali.",
				{"w": "gutao", "t": "Qi An, Ketua. Dia tidak pulang. Dia sudah dua hari tidak pulang, dan tidak ada satu orang pun di gunung ini yang sadar. Termasuk aku.", "r": "sedih"},
				{"w": "xiaoman", "t": "Dia yang masak supnya... Dia yang mengeringkan kaus kaki kita. Terus kita pulang sambil nyanyi.", "r": "sedih"}]},
			{"pilih": [
				{"t": "Aku berangkat sekarang. Kalian jaga rumah.", "isi": [{"w": "heshi", "t": "Ikut."}, {"w": "kau", "t": "Kalau semua pergi, lampu lorongnya gelap waktu dia pulang."}, {"w": "", "t": "He Shi mengangguk, lalu pergi mengambil minyak. Dia menuangnya sampai luber."}]},
				{"t": "Di mana kalian terakhir melihatnya?", "isi": [{"w": "yuze", "t": "Di mulut gua, dekat pantai. Dia bilang... dia bilang ada suara orang minta tolong, dan menyuruh kami duluan. Aku menjawab, 'Ya.' Aku bahkan tidak menoleh.", "r": "sedih"}]}]},
			"Fogbell Coast ada di timur laut, Ketua. Gua Kabut letaknya dekat pantai. Bawa ini, jubah kering. Ukurannya kukira-kira saja. Aku tidak ingat dia setinggi apa."]},

	{"id": "hilang_di_kabut", "title": "Hilang di Kabut", "desc": "Cari Qi An di Gua Kabut, Fogbell Coast. Letaknya di utara Nine Veins Port, dan bisa juga dicapai dari Dewmarket City lewat Red Kite Hills.", "type": "tempat", "what": "gua_kabut", "npc": "", "peta": "w82",
		"reward": {"stone": 800, "p_heal2": 2, "xp": 16000},
		"say": {
			"wei": ["Fogbell? Aku lahir di sebelah pantai itu, Nak. Loncengnya tidak pernah diam seumur hidupku. Kalau sekarang diam, berarti ada yang sengaja. Cepat ke sana. Kalau ketemu anakmu itu, bilang supnya sudah kupanaskan."],
			"gutao": ["Fogbell Coast itu di utara Nine Veins Port. Dengarkan loncengnya, biasanya bunyi terus di situ. Kalau tidak bunyi... itu juga perlu dicatat."],
			"xiaoman": ["Cepat, Master! Aku jaga lampunya. Aku sudah tulis namanya di tangan, di kaki, sama di jidat Yuze."],
			"yuze": ["Ada tulisan di dahiku. Biarkan. Aku yang minta.", {"w": "", "t": "Tulisannya: 'QI AN'. Hurufnya miring, tapi besar sekali."}],
			"heshi": ["Lampu terang. Sampai dia pulang."],
			"bibisun": ["Fogbell? Loncengnya sudah berhari-hari diam, Nak. Tiga kapal nyasar minggu ini. Anehnya tidak ada yang pecah. Kata mereka ada lampu kecil di pantai, bergerak-gerak menunjukkan jalan."]},
		"done": [
			{"gambar": "cg_b11_2"},
			{"w": "", "t": "Kabutnya setebal kapas basah. Di depan gua berdiri lonceng besar Fogbell, tapi pemukulnya hilang. Di bawahnya ada satu titik cahaya, bergerak ke kiri, ke kanan, ke kiri, dengan irama orang yang sudah lama sekali tidak tidur."},
			{"w": "qian7", "t": "Jangan ke sini, di sini karang! Belok kiri! Kiri! ...Lho. Master? Master kok bukan kapal?", "r": "kaget"},
			{"w": "", "t": "Bajunya kaku oleh garam. Tangannya melepuh memegang lentera. Di belakangnya, di dalam gua, tiga nelayan tua dan seorang bocah tidur berselimutkan jubah muridnya."},
			{"w": "qian7", "t": "Ada bajak laut mencuri pemukul loncengnya. Kapal jadi nggak tahu mana karang. Terus bapak-bapak ini diikat di gua karena melawan. Aku nggak bisa ninggalin mereka. Tapi nggak ada yang bisa kusuruh pulang memanggil bantuan."},
			{"w": "kau", "t": "Kamu berdiri di sini dua hari dua malam?"},
			{"w": "qian7", "t": "Tiga, kayaknya. Bajaknya sering lewat, kok. Mereka nggak lihat aku. Sekali-sekali enak juga, ya, jadi aku."},
			{"w": "", "t": "Dia tertawa kecil. Lalu lututnya menyerah, dan kamu menangkapnya sebelum dia jatuh. Lenteranya tidak dia lepaskan."},
			{"jika": "ingat_qian", "isi": [
				{"w": "qian7", "t": "Master datang cepat. Aku hitung, kira-kira empat hari baru ada yang ingat. Ternyata tiga. Itu rekor. Itu jauh banget rekornya.", "r": "senyum"}],
			"lain": [
				{"w": "qian7", "t": "Kukira nggak ada yang datang. Bukan menyalahkan, lho. Aku sudah siap-siap, jadi nggak kaget. Malah sekarang ini yang bikin kaget.", "r": "sedih"}]},
			{"w": "qian7", "t": "Sebenarnya... semalam ada yang datang duluan. Orangnya pakai topeng putih, polos, nggak ada mulutnya. Dia jalan di atas air. Aku nggak bersuara, tapi dia langsung menoleh ke aku. Terus dia bilang, 'Selamat malam, Qi An.'"},
			{"w": "", "t": "Angin laut berhenti. Di sekte kalian sendiri, orang butuh tiga hari untuk tahu nama itu."},
			{"w": "qian7", "t": "Dia nggak jahat. Dia bawakan aku teh. Katanya ada tempat yang isinya orang-orang seperti aku semua, dan di sana nggak pernah ada yang lupa. Aku boleh datang kapan saja."},
			{"jika": "ingat_qian", "isi": [
				{"w": "qian7", "t": "Kubilang terima kasih, tapi nggak usah. Soalnya di rumahku ada tiang, dan di tiangnya ada namaku. Dia diam lama. Terus dia bilang, 'Ketuamu orang yang berbahaya.' Kok berbahaya, ya?"}],
			"lain": [
				{"w": "qian7", "t": "Kubilang mau kupikir dulu. ...Bercanda, Master. Jangan tegang begitu mukanya.", "r": "senyum"},
				{"w": "", "t": "Dia tersenyum seperti biasa. Kamu menunggu dia bilang bahwa dia menolak. Dia tidak mengatakannya, dan entah kenapa, kamu tidak bertanya."}]},
			{"pilih": [
				{"t": "Pakai jubah kering ini. Pemukul loncengnya biar aku yang ambil.", "isi": [{"w": "qian7", "t": "Jubahnya kepanjangan. ...Ini dari Old Gu? Dia sampai mengira-ngira ukuranku? Hangat."}]},
				{"t": "Mulai sekarang jangan pernah bilang 'nggak apa-apa' kalau ada apa-apa.", "isi": [{"w": "qian7", "t": "Kalau begitu... kakiku sakit, tanganku sakit, dan aku lapar banget. Boleh?"}, {"w": "kau", "t": "Boleh. Teruskan."}, {"w": "qian7", "t": "Aku juga kesal. Sedikit. Sama lagunya.", "r": "marah"}]}]},
			{"gambar": ""},
			{"w": "", "t": "Dari arah pantai terdengar tawa kasar dan bunyi logam dipukul-pukul untuk main-main. Rupanya para bajak sedang memakai pemukul lonceng itu untuk memecahkan kerang."}]},

	{"id": "bajak_lonceng", "title": "Bajak Lonceng", "desc": "Kalahkan 8 Fogbell Pirate di Fogbell Coast untuk merebut kembali pemukul lonceng. Mereka paling banyak berkeliaran di pasir pantai.", "type": "kill", "what": "bajak", "goal": 8, "npc": "", "peta": "w82",
		"reward": {"stone": 1500, "mutiara": 2, "garam": 20, "xp": 18000},
		"say": {
			"qian7": ["Bajaknya di pasir pantai, Master. Delapan orang yang pegang bagian pemukulnya. Yang topinya paling besar itu bukan ketuanya, dia cuma suka topi."],
			"xiaoman": ["Qi An ketemu?! Beneran?! Oke, aku nggak nangis. Hajar bajaknya, Master! Yang keras!"],
			"gutao": ["Ketemu? ...Baik. Baik. Aku mau duduk sebentar."]},
		"done": [
			{"w": "", "t": "Bajak yang terakhir menjatuhkan pemukul lonceng itu ke kakinya sendiri, lalu menyerah karena sakitnya. Pemimpin mereka, yang topinya biasa saja, mengangkat tangan."},
			{"w": "", "t": "\"Kami nggak menenggelamkan siapa-siapa! Kami cuma disuruh bikin loncengnya diam! Biar kapal takut lewat laut, terus barangnya dibawa lewat darat! Dibayar mahal! Yang mengikat nelayan itu ide Si Topi!\""},
			{"w": "", "t": "Dia mengeluarkan bayarannya: segenggam koin tol berlubang bergambar daun dedalu. Koin seperti ini dipakai semua orang yang lewat Willow Bridge di sebelah barat Cloudrest, jadi tidak membuktikan apa-apa. Tapi segenggam itu banyak sekali untuk orang yang tidak pernah menyeberang."},
			{"w": "", "t": "Para nelayan memasang kembali pemukulnya. Penduduk pantai berkumpul, dan mereka memintamu membunyikan lonceng itu, sebagai kehormatan untuk seorang ketua sekte."},
			{"pilih": [
				{"t": "Bukan aku yang menjaga pantai ini. Dia. Namanya Qi An.", "isi": [{"w": "", "t": "Semua orang menoleh ke arah yang kamu tunjuk. Perlu beberapa saat, seperti mata yang menyesuaikan diri dengan gelap. Lalu satu per satu mereka melihatnya."}, {"w": "qian7", "t": "Hah? Aku? Nggak usah, aku kan cuma... Master, tolong jangan dorong-dorong.", "r": "kaget"}]},
				{"t": "Bunyikan berdua. Pegang sebelah sini, Qi An.", "isi": [{"w": "qian7", "t": "Kalau aku salah pukul bagaimana?"}, {"w": "kau", "t": "Lonceng tidak bisa dipukul salah. Paling-paling terlalu pelan."}, {"w": "qian7", "t": "...Yang itu aku ahlinya."}]}]},
			{"efek": "guncang"},
			{"w": "", "t": "Bunyinya melintasi pantai, laut, dan kabut, sampai burung-burung di Red Kite Hills beterbangan. Itu bunyi paling keras yang pernah dibuat Qi An seumur hidupnya. Dia kaget sendiri. Lalu dia memukulnya lagi, lebih keras."},
			{"w": "", "t": "Di laut, tiga kapal membalas dengan terompet. Bocah nelayan itu menarik lengan bajunya dan bertanya, 'Kak, namanya siapa tadi?' Dia menjawab. Anak itu mengulanginya sampai hafal, lalu berlari pulang sambil meneriakkannya."},
			{"w": "", "t": "Nelayan yang paling tua menyusul ke lonceng. Dari balik bajunya dia mengeluarkan buah sebesar kepalan, kulitnya seperti kabut yang dipadatkan. Dao Fruit. 'Tersangkut di jalaku waktu cucuku lahir,' katanya. 'Ini untuk Kak Qi An yang menjaga dia tiga malam.'"},
			{"w": "qian7", "t": "Buat aku? Kakek kan baru kenal aku tadi pagi. Kok... namaku sudah benar?", "r": "kaget"},
			{"w": "", "t": "Dia mencium baunya lama sekali. Lalu dia menyodorkan buah itu kepadamu dengan dua tangan."},
			{"w": "qian7", "t": "Master aja yang makan. Aku sudah dapat loncengnya. Nanti kalau Dao Tree Master tumbuh satu cabang, cabang itu dari aku, ya. Jadi ada satu tempat yang nggak bisa lupa.", "r": "senyum"},
			{"set": "buah_dao_7"}, {"w": "", "t": "Kamu memakannya di depan dia, sampai habis. Rasanya seperti udara laut sesudah kabut pergi. Dao Point-mu bertambah satu, dan bisa kamu pakai di Dao Tree (tekan [pohon])."},
			{"w": "qian7", "t": "Kalau bingung mau dipakai apa, di Threads of Kinship ada Hundred Lantern Call. Lenteranya naik, terus teman yang jauh datang membantu. Tiga malam kemarin aku mikirin jurus itu terus."},
			{"w": "qian7", "t": "Master, hari ini bintangnya nggak kuhitung. Kebanyakan.", "r": "senyum"},
			{"w": "", "t": "Waktu kalian pulang, seluruh asrama menunggu di tangga gunung dengan lentera. Di dahi Yuze masih ada tulisan namanya. Xiaoman memeluknya sampai dua-duanya jatuh, dan He Shi menyodorkan sup buatannya sendiri. Rasanya mengerikan. Qi An menambah dua kali."}]},

	{"id": "papan_absen", "title": "Papan Absen", "desc": "Naikkan Main Hall ke tingkat 3 lewat panel sekte, supaya ada dinding yang cukup lebar untuk papan nama semua murid. Siapkan spirit stone di kas, Ironwood, dan Cloud Stone. Setelah itu temui Old Gu.", "type": "sekte", "what": "bangunan:aula", "goal": 3, "npc": "gutao",
		"reward": {"stone": 2000, "kayu": 40, "batu": 40, "kertas": 20, "xp": 20000},
		"say": {
			"gutao": ["Bukuku tidak cukup, Ketua. Buku bisa ditutup. Aku mau papan, di dinding, sebesar pintu, supaya semua orang melihat semua nama. Tapi dindingnya harus ada dulu. Main Hall tingkat tiga."],
			"heshi": ["Papan namanya kuukir. Satu-satu. Pelan."],
			"xiaoman": ["Punyaku di paling atas, kan? Nomor satu, kan? Kalau He Shi lupa, bilang ya, Master."],
			"yuze": ["Tulisanku paling bagus di sekte ini, jadi aku yang memeriksa ejaannya. Terutama nomor tujuh. Aku tidak mau ada yang salah."],
			"qian7": ["Aku nggak apa-apa kok kalau nggak ada di papan. Eh, salah. Master bilang jangan begitu. Aku ulang. Aku mau ada di papan."]},
		"done": [
			{"w": "", "t": "Papan absen dipasang di dinding aula yang baru: deretan lembar kayu kecil bertulisan nama, tergantung di paku. Yang ada di rumah menghadap depan. Yang pergi, dibalik. Jadi siapa pun yang lewat tahu siapa yang sedang ditunggu."},
			{"jika": "sekte:tokoh:fangyu:1", "isi": [
				{"w": "", "t": "Lembar Fang Yu digantung dengan simpul kapal, jadi tidak ada yang bisa membaliknya selain dia sendiri. Old Gu menyuruhnya mengikat ulang. Lalu Fang Yu menambahkan satu lembar panjang di baris paling bawah: 'Morning Dew Isle. Ada di rumah.'"},
				{"w": "fangyu", "t": "Yang itu jangan pernah dibalik ya, Kek. Mereka nggak ke mana-mana. Yang pergi kan kita.", "r": "senyum"},
				{"w": "", "t": "Di bawah papan itu Qiao Qiao menaruh pot kecilnya. Bibit dari peti sekarang punya lima helai daun, dan semuanya menghadap ke pintu."}]},
			"Aturannya satu. Sebelum pintu dikunci malam hari, semua yang terbalik harus dibaca keras-keras. Tidak boleh ada yang tidur sebelum itu.",
			{"jika": "ingat_qian", "isi": [
				{"w": "", "t": "Lembar nomor tujuh lain sendiri. Kayunya dari tiang asrama lama, yang ikut diganti waktu aula dibesarkan. Ukirannya tulisan tanganmu, agak miring. He Shi memotongnya dengan hati-hati supaya tidak ada huruf yang hilang."},
				{"w": "heshi", "t": "Yang ini jangan dibikin baru. Sayang."},
				{"w": "", "t": "Qi An menyentuhnya sebentar setiap kali lewat. Dia pikir tidak ada yang melihat. Sekarang semua orang melihat, dan semua orang pura-pura tidak."}],
			"lain": [
				{"w": "", "t": "Xiaoman membaca keras-keras dari atas. Satu, dua, tiga, empat, lima, enam, delapan. Dia berhenti. Seluruh aula berhenti."},
				{"w": "heshi", "t": "...Aku sudah ukir. Sumpah. Kupisahkan, supaya tidak lupa.", "r": "sedih"},
				{"w": "", "t": "Lembar itu ada di sakunya sejak kemarin. He Shi berlari memasangnya, dan palunya mengenai jempolnya sendiri dua kali. Qi An tertawa, bilang tidak apa-apa, lalu ikut memegangi pakunya."}]},
			{"w": "qian7", "t": "Master, Old Gu, masih kurang satu.", "r": "senyum"},
			{"w": "", "t": "Dia mengeluarkan selembar kayu kecil dari lengan bajunya dan menggantungnya di paku yang paling dekat pintu. 'Gu Tao. Penyapu. Tinggal di sini.'"},
			"Aku bukan murid. Aku... itu tidak perlu. Aku masuk bagian perlengkapan.",
			{"w": "qian7", "t": "Kakek mencatat semua orang, sampai daun juga dicatat. Tapi nama Kakek nggak ada di halaman mana pun. Aku sudah baca semuanya. Aku ahlinya soal begitu."},
			{"w": "", "t": "Old Gu membuka bukunya, mencari sesuatu di sana, dan tidak menemukannya. Lama sekali dia berdiri di depan papan itu dengan sapu di tangan."},
			{"w": "gutao", "t": "Pakunya miring. ...Jangan ada yang membetulkannya.", "r": "senyum"},
			{"jika": "pasangan:laras", "isi": [{"w": "laras", "t": "Punyaku mana? Oh, di sebelah punyamu. Kok digambari lentera? Siapa yang bikin? ...Kamu? Jelek banget gambarnya. Jangan diganti, ya.", "r": "senyum"}]},
			{"jika": "pasangan:bayu", "isi": [{"w": "bayu", "t": "Namaku digantung di sebelah namamu, jaraknya tepat dua jari. Sudah kuukur. Kalau kamu pergi dan namamu dibalik, punyaku juga akan kubalik. Karena biasanya aku ikut.", "r": "senyum"}]},
			{"jika": "pasangan:kirana", "isi": [{"w": "kirana", "t": "Di istanaku dulu ada buku tamu, isinya nama orang yang pernah datang. Yang ini isinya nama orang yang akan pulang. Aku lebih suka yang ini.", "r": "senyum"}]},
			{"jika": "pasangan:lian", "isi": [{"w": "lian", "t": "Namaku di istana ditulis dengan emas, dan tidak ada yang berani membacanya. Di sini ditulis di kayu, dan tadi ada ayam yang mematuknya. Aku tidak mau menukarnya.", "r": "senyum"}]},
			{"jika": "pasangan:shuo", "isi": [{"w": "shuo", "t": "Hahaha! Namaku digantung persis di atas dapur! Itu petunjuk, ya? Baik, malam ini aku yang masak. Kasihan perut orang-orang kalau He Shi terus yang memegang sendok.", "r": "senyum"}]},
			{"jika": "!pasangan", "isi": [{"w": "", "t": "Lembar namamu sendiri digantung paling bawah. Kata Xiaoman, supaya mudah dibalik oleh yang paling pendek. Setiap kali kamu pulang, selalu ada yang berlari dan berebut membaliknya."}]},
			{"jam": 0.9},
			{"w": "", "t": "Malamnya, semua nama menghadap depan. Pintu dikunci. Di bangku besi, Qi An duduk sendirian memandangi bulan. Di pangkuannya ada selembar kertas putih yang dilipat berbentuk bulan sabit."},
			{"jika": "ingat_qian", "isi": [
				{"w": "qian7", "t": "Master belum tidur? Aku mau tanya sesuatu yang aneh. Kalau suatu hari nanti aku kelihatan seperti pergi, Master bakal percaya aku pulang, nggak?"},
				{"pilih": [
					{"t": "Percaya. Namamu cuma dibalik, bukan dicopot.", "isi": [{"w": "", "t": "Dia mengangguk beberapa kali, seperti orang yang sudah selesai menimbang sesuatu. Lipatan kertas itu masuk ke lengan bajunya."}, {"w": "qian7", "t": "Oke. Itu saja, kok. Selamat malam, Master.", "r": "senyum"}]},
					{"t": "Kamu mau pergi ke mana?", "isi": [{"w": "qian7", "t": "Nggak ke mana-mana. Cuma nanya. Orang yang punya rumah boleh, kan, sekali-sekali nanya begitu?", "r": "senyum"}, {"w": "", "t": "Lipatan kertas itu masuk ke lengan bajunya sebelum kamu sempat melihat tulisannya."}]}]}],
			"lain": [
				{"w": "kau", "t": "Itu apa?"},
				{"w": "qian7", "t": "Oh, ini? Bukan apa-apa. Cuma ada yang kirim salam. Baik banget ya, ada yang ingat.", "r": "senyum"},
				{"w": "", "t": "Dia melipatnya sekali lagi, kecil sekali, dan menyimpannya di lengan baju. Baru setelah berbaring kamu sadar, dia bilang 'bukan apa-apa' lagi."}]},
			{"w": "", "t": "Jauh di kaki gunung, di jalan dari arah Willow Bridge, seseorang berdiri memegang lentera dan sempoa. Dia menghitung jendela sektemu yang menyala, satu per satu, sambil menulis angka."}]},
]
