extends RefCounted
## Bab 13: Turnamen Sembilan Provinsi. Format: CERITA.md. Benang merah dan rahasia: RANCANGAN.md bagian 6 dan 7.
## Sesudah "final" Yan Shuo bisa dinikahi, sesudah "putri_gandum" Zhao Lian juga; jadi adegan akhir bab ini harus benar bila salah satunya sudah jadi pasangan.
const JUDUL := "Turnamen Sembilan Provinsi"
const QUESTS := [
	{"id": "undangan", "title": "Undangan Emas", "desc": "Sebuah undangan berlapis emas datang dari ibu kota. Old Gu memegangnya dengan dua sapu tangan. Temui dia di Cloudrest Peak.", "type": "talk", "npc": "gutao",
		"reward": {"stone": 2000, "xp": 60000},
		"say": {
			"xiaoman": ["Itu emas beneran, Master. Sudah kugigit. Pojoknya. Makanya Old Gu sekarang nggak mau melepasnya."],
			"yuze": ["Turnamen Sembilan Provinsi? Bukan apa-apa. Aku sudah sering lihat. Golden Crow selalu duduk di tribun selatan. ...Mereka selalu datang."],
			"heshi": ["Suratnya berkilau. Jenderal mau makan."]},
		"done": [
			"Undangan dari Zhaojing. Turnamen Sembilan Provinsi, sepuluh tahun sekali. Semua sekte mengirim satu orang terkuatnya. Kertasnya emas. Aku tidak berani menaruhnya, aku juga tidak berani memegangnya.",
			{"w": "", "t": "Lalu dia mengeluarkan surat kedua dari bukunya. Yang ini sudah cokelat, rapuh, dan tulisannya hampir hilang. Bentuknya sama persis."},
			"Yang ini kutemukan di bawah tiang, tahun ketiga aku menyapu. Undangan turnamen yang sama. Empat ratus tahun lalu. Belum pernah dibalas.",
			"Di aturannya, sekte yang tidak datang dan tidak memberi kabar dianggap kalah dari semua peserta. Jadi menurut catatan resmi, Ketua, sekte kita sudah kalah kira-kira empat ribu kali. Berturut-turut.",
			{"w": "xiaoman", "t": "EMPAT RIBU?! Master, kita harus datang! Sekali aja menang, biar angkanya berubah!", "r": "marah"},
			{"w": "kau", "t": "Hadiahnya apa?"},
			"Uang. Nama. Dan juaranya boleh duduk satu kali di depan takhta kaisar. Orang-orang saling membunuh demi kursi itu. Kudengar bantalnya tipis.",
			{"w": "", "t": "Semua orang ribut soal siapa yang ikut mengantar. Cuma Ling Yuze yang diam. Dia menumpuk piring, membongkarnya, lalu menumpuknya lagi."},
			{"w": "yuze", "t": "Aku jaga rumah saja. Harus ada orang berbakat yang jaga rumah. Bukan karena apa-apa. ...Golden Crow akan ada di sana, Master. Ketuanya, Yan Zhuo, tidak pernah lupa wajah orang yang keluar dari sektenya.", "r": "sedih"},
			{"pilih": [
				{"t": "Ikutlah. Kamu berdiri di belakangku, dan aku yang berdiri di depan mereka.", "set": "yuze_ikut", "isi": [{"w": "yuze", "t": "Kamu tidak bisa menjanjikan itu."}, {"w": "kau", "t": "Bisa. Barusan sudah."}, {"w": "yuze", "t": "...Kalau begitu aku bawa lentera sendiri. Dua. Penginapan ibu kota terkenal hemat minyak."}]},
				{"t": "Jaga rumah. Nanti kuceritakan semuanya, termasuk bagian yang memalukan.", "isi": [{"w": "yuze", "t": "Terutama bagian yang memalukan. Tulis yang lengkap."}, {"w": "", "t": "Dia kelihatan lega, dan kelihatan marah pada dirinya sendiri karena lega. Dia berjalan ke tempat latihan, dan bunyi pedangnya terdengar sampai larut."}]}]},
			"Zhaojing ada di barat. Tiga daerah ke arah matahari terbenam. Bekalnya sudah kubungkus. Undangan yang lama juga kubawakan. Siapa tahu masih berlaku."]},

	{"id": "ke_zhaojing", "title": "Kota yang Tidak Pernah Gelap", "desc": "Pergi ke Zhaojing, ibu kota Great Zhao, tiga daerah di sebelah barat Cloudrest Peak.", "type": "go", "what": "w33", "npc": "", "peta": "w33",
		"reward": {"stone": 2000, "p_heal2": 3, "xp": 70000},
		"say": {
			"baoshan": ["Ke Zhaojing? Dari sini sebelas ribu empat ratus langkah ke gerbang baratnya, dan antreannya kira-kira dua jam. Bawa bekal. Aku pernah tidak bawa, dan aku membayar bakpao empat kali harga. Aku masih kesal."],
			"gutao": ["Ke barat terus, Ketua, tiga daerah. Kalau ada yang bertanya kita sekte dari mana, jawab saja yang benar. Kalau mereka tertawa, catat namanya. Aku mau tahu berapa orang.", "Pertama kali memang harus jalan kaki. Tapi kalau Cloud Dock sudah berdiri, kota yang pernah Ketua datangi bisa didatangi lagi naik Cloud Boat, dari mana saja, lewat peta."],
			"liusan": ["Lewat jembatanku saja, Tetangga! Buat peserta turnamen ada potongan. Yang menang kugratiskan. Yang kalah kuberi kue."],
			"yuze": ["Hati-hati dengan yang duduk di tribun selatan. Kalau mereka tersenyum, lebih hati-hati lagi.", "Satu lagi. Tiap peserta membawa Dao Tree yang berbeda, jadi cara yang menang tadi pagi bisa kalah sorenya. Kalau satu senjata mentok, tekan [ganti] dan pakai yang lain. Dulu aku gengsi mengganti. Bekasnya masih ada di punggungku."]},
		"done": [
			{"w": "", "t": "Zhaojing. Lampionnya menyala padahal hari masih siang. Jalannya selebar sungai, dan setiap orang di jalan itu kelihatan sedang terlambat menuju sesuatu yang penting."},
			{"w": "", "t": "Di meja pendaftaran, seorang juru tulis mencari nama kalian di buku setebal bantal. Dia mencari lama sekali, sampai harus meniup debu dari halaman paling belakang."},
			{"w": "", "t": "'Cloudrest... Cloudrest. Oh. Sudah dicoret. Tiga ratus sembilan puluh tahun lalu. Alasannya, hm, punah.' Dia mengangkat muka. 'Ketua yakin tidak punah?'"},
			{"pilih": [
				{"t": "Lumayan yakin. Tadi pagi kami masih sarapan.", "isi": [{"w": "", "t": "Juru tulis itu mempertimbangkannya dengan serius, lalu menulis: 'Hidup, menurut pengakuan sendiri.' Kalian didaftarkan di bagian Lain-lain, di antara penjual sate dan paduan suara."}]},
				{"t": "(Sodorkan undangan yang umurnya empat ratus tahun.)", "isi": [{"w": "", "t": "Juru tulis itu memegangnya dengan ujung jari. 'Ini... balasannya terlambat sedikit,' katanya pelan. Lalu dia berdiri, membungkuk, dan mencap kedua undangan itu sekaligus."}]}]},
			{"w": "fengbaobao", "t": "CLOUDREST?! Kalian yang dari gunung bocor itu?! Baobao Nomor Empat, lihat! Mereka beneran datang! Jalan kaki!", "r": "kaget"},
			{"w": "", "t": "Ketua Red Kite Sect berdiri di atas atap kedai sambil memegang tali layang-layang. Benangnya melilit tiga tiang, satu kereta, dan seorang menteri. Dia tidak kelihatan terganggu."},
			{"w": "", "t": "Kalian menyingkir ke belakang arena, dan di sana ada dapur umum untuk peserta. Seorang pemuda berbahu lebar mengaduk panci sebesar gentong dengan sesuatu yang jelas-jelas gagang golok. Dia tertawa sendiri mencicipi supnya."},
			{"w": "", "t": "'Eh, kamu! Mulutmu lagi kosong, kan? Cicip ini! Jujur, ya! Di sini semua orang bilang enak terus karena takut sama aku. Kurang apa?'"},
			{"pilih": [
				{"t": "Kurang garam.", "set": "sup_jujur", "isi": [{"w": "", "t": "Dapur itu mendadak sunyi. Dua juru masak pelan-pelan jongkok di bawah meja. Pemuda itu menatapmu. Lalu dia tertawa sampai pancinya ikut bergetar."}, {"w": "", "t": "'KURANG GARAM! Akhirnya! Sebelas hari aku masak di sini, sebelas hari!' Dia menepuk bahumu. Kalau kamu bukan kultivator, bahumu sekarang sudah pindah."}]},
				{"t": "Sudah pas. Aku mau semangkuk lagi.", "isi": [{"w": "", "t": "Dia memicingkan mata, mencari bohongnya. Tidak ketemu. 'Kamu minta tambah,' katanya heran. 'Orang sopan tidak pernah minta tambah. Berarti beneran enak!'"}]}]},
			{"w": "", "t": "Dia mengisi mangkukmu sampai tumpah dan pergi sebelum kamu sempat menanyakan namanya. Dua juru masak keluar dari bawah meja dan memandangmu seperti memandang orang yang baru saja selamat dari kecelakaan."}]},

	{"id": "babak_awal", "title": "Babak Lain-lain", "desc": "Kalahkan 5 Tournament Fighter di Zhaojing. Mereka menunggu lawan di pelataran batu dan jalan-jalan di sekitar kota. Mereka jarang menjaga punggung, jadi Twin Daggers dari belakang paling sakit. Tekan [ganti] untuk menukar senjata.", "type": "kill", "what": "jagoan", "goal": 5, "npc": "", "peta": "w33", "serbu": true,
		"reward": {"stone": 3000, "p_qi2": 3, "tinta_naga": 2, "xp": 100000},
		"say": {
			"gutao": ["Kekalahan kita empat ribu kali. Kalau Ketua menang lima kali hari ini, tinggal tiga ribu sembilan ratus sembilan puluh lima. Ada kemajuan."],
			"lian": ["Peserta dari Cloudrest? Pelataran batunya di sebelah sana. Maaf, aku sedang menghitung karung. Kalau sudah selesai bertanding, tolong jangan bersandar di gudang."]},
		"done": [
			{"w": "", "t": "Lima lawan, lima kali menang. Lawan yang terakhir malah minta dituliskan namamu di lengan bajunya. Papan peserta harus ditambah satu baris dengan tangan, karena tidak ada yang menyiapkan tempat untuk orang dari Lain-lain."},
			{"w": "", "t": "Tidak ada dua yang sama. Yang satu membekukan lantai, lalu terpeleset sendiri. Yang satu melempar goloknya, lalu permisi mau mengambilnya. Yang satu menempuh Taiji Furnace, api di tangan kiri dan es di tangan kanan. Dia kalah karena masuk angin."},
			{"w": "", "t": "Di lorong menuju ruang istirahat, seseorang sudah menunggu. Jubahnya jubah kaisar, hanya kurang satu naga. Dua puluh pengawal berdiri di belakangnya tanpa bernapas keras."},
			{"w": "kun", "t": "Zhao Kun, putra kaisar. Aku menonton kelima pertandinganmu. Kamu selalu menahan pukulan terakhir. Itu kebiasaan yang bagus untuk guru, dan buruk untuk penguasa."},
			{"w": "kun", "t": "Lihat Dao Tree para juara. Semuanya membuang tujuh belas cabang supaya satu cabang sampai ke langit. Kerajaan juga begitu. Harus ada yang berani memangkas."},
			{"w": "kun", "t": "Aku langsung saja. Lawanmu di final putra Yan Zhuo. Ayahnya punya pasukan terbesar di selatan, dan aku ingin ayahnya senang hari ini. Kalah saja dengan indah. Kuberi sepuluh ribu spirit stone, dan pajak daerahmu kuhapus sepuluh tahun."},
			{"w": "", "t": "Uangnya bahkan sudah dibawa. Peti itu dibuka di depanmu. Isinya cukup untuk memberi makan seluruh sekte sampai dua kali musim dingin."},
			{"pilih": [
				{"t": "Terima kasih. Tapi aku sudah kalah empat ribu kali tanpa dibayar.", "set": "tolak_kun", "isi": [{"w": "kun", "t": "...Lucu. Adik perempuanku juga suka orang yang lucu. Itu sebabnya dia tidak akan pernah duduk di takhta."}]},
				{"t": "Kenapa kamu butuh pedang ayahnya? Kamu kan sudah punya kerajaan.", "set": "tolak_kun", "isi": [{"w": "kun", "t": "Kamu lihat tribun itu? Sembilan belas sekte, sembilan belas panji. Tiap sepuluh tahun kita bersorak, sesudahnya saling bakar. Dunia ini butuh satu tangan. Tangan siapa yang membantu, itu soal nanti."}, {"w": "kau", "t": "Berarti jawabanku tidak."}]}]},
			{"w": "kun", "t": "Sayang. Aku tidak marah, supaya kamu tahu. Aku hanya akan mengingatnya."},
			{"w": "", "t": "Peti itu ditutup lagi. Di ujung lorong, seorang perempuan berbaju abu-abu yang dari tadi menghitung karung ternyata sudah berhenti menghitung. Dia menulis sesuatu di bukunya, lalu menghilang ke balik gudang."},
			{"w": "", "t": "Dari arah arena terdengar gong. Lalu terdengar tawa yang keras sekali, dan kamu merasa pernah mendengarnya. Di dekat panci sup."}]},

	{"id": "final", "title": "Tawa di Arena", "desc": "Hadapi Yan Shuo dari Golden Crow Sect di arena Zhaojing. Dia juara bertahan, dan goloknya sebesar pintu. Saber-nya keras tapi pendek, jadi Spear lebih unggul: pakai dari Tas, lalu tekan [ganti] untuk menukar senjata. Siapkan pil penyembuh, lalu ikuti penanda ke arena di tengah kota.", "type": "kill", "what": "shuo_duel", "goal": 1, "npc": "", "peta": "w33",
		"reward": {"stone": 5000, "core3": 2, "xp": 200000},
		"say": {
			"gutao": ["Ketua mau ke final? Tunggu. ...Tidak, tidak ada apa-apa. Aku cuma belum pernah mengucapkan kalimat itu. Hati-hati."],
			"lian": ["Semua orang bertaruh untuk Yan Shuo. Aku juga, tadinya. Lalu kudengar kamu menolak satu peti penuh di lorong. Orang seperti itu merepotkan untuk dilawan."]},
		"done": [
			{"gambar": "cg_b13_1"},
			{"w": "shuo", "t": "HAHAHA! Aku kalah! Aku kalah, kalian lihat itu?! Aduh, jangan bikin aku ketawa, rusukku sakit!", "r": "senyum"},
			{"w": "", "t": "Yan Shuo telentang di tengah arena. Dua puluh ribu orang diam karena tidak tahu harus bagaimana. Juara bertahan baru saja jatuh, dan dia satu-satunya orang di sana yang gembira."},
			{"jika": "sup_jujur", "isi": [{"w": "shuo", "t": "Tahu begini tadi kutambah garamnya! Si Kurang Garam! Aku dikalahkan si Kurang Garam!"}],
				"lain": [{"w": "shuo", "t": "Kamu yang minta tambah sup! Pantas tenagamu nggak habis-habis! Itu supku! Aku dikalahkan supku sendiri!"}]},
			{"w": "", "t": "Kamu mengulurkan tangan. Waktu menariknya berdiri, matamu menangkap mata goloknya. Tumpul. Bukan aus. Ada yang sengaja menumpulkannya, dan bekas goresannya masih baru."},
			{"w": "kau", "t": "Golokmu kamu apakan?"},
			{"w": "shuo", "t": "Ssst. Semalam kupakai motong tulang buat kaldu. Empat puluh kilo. Ayahku menyuruhku jangan menyisakan lawan di final. Katanya, biar semua orang ingat. Jadi ya, aku masak saja yang banyak."},
			{"gambar": ""},
			{"w": "", "t": "Di tribun selatan, seorang laki-laki tua berjubah emas berdiri. Dia tidak bertepuk tangan. Dia tidak berteriak. Tapi udara di arena mendadak panas, seperti siang yang terlalu dekat."},
			{"w": "yanzhuo", "t": "Shuo. Kamu tertawa waktu kalah.", "r": "marah"},
			{"w": "shuo", "t": "Iya, Yah. Rasanya enak. Coba deh kapan-kapan."},
			{"w": "", "t": "Yan Zhuo memandang anaknya lama. Lalu dia memandangmu, lebih sebentar, seperti orang menandai tempat di peta. Seluruh tribun selatan berdiri dan pergi mengikutinya. Kursi-kursi mereka hangus di bagian sandarannya."},
			{"jika": "yuze_ikut", "isi": [
				{"w": "", "t": "Ling Yuze berdiri di belakangmu dengan dua lentera menyala di siang bolong. Tangannya gemetar, tapi dia tidak mundur selangkah pun. Yan Shuo melihatnya, dan tawanya berhenti."},
				{"w": "shuo", "t": "...Kamu. Kamu yang di gudang itu. Yang kecil, yang nggak pernah nangis.", "r": "kaget"},
				{"w": "yuze", "t": "Kamu salah orang.", "r": "marah"},
				{"w": "shuo", "t": "Aku nggak tahu namamu. Kami nggak boleh tanya. Tiap kamu dikunci di gudang, aku selipkan kue lewat bawah pintu. Kue wijen. Yang bentuknya jelek, soalnya belajar bikinnya juga baru."},
				{"w": "", "t": "Yuze membuka mulut, menutupnya, lalu menurunkan kedua lenteranya. Lama sekali dia tidak bisa bicara."},
				{"w": "yuze", "t": "Itu kamu? ...Kukira tikus. Tiga tahun aku berterima kasih sama tikus.", "r": "sedih"},
				{"w": "shuo", "t": "HA! Ya sudah, sekarang berterima kasih sama aku! Eh, jangan nangis, nanti aku ikut!", "r": "senyum"}],
			"lain": [
				{"w": "shuo", "t": "Eh, tunggu. Katanya sektemu menampung anak yang kabur dari tempat kami. Kecil, sombong, nggak suka gelap. Dia sehat?", "r": "sedih"},
				{"w": "kau", "t": "Ling Yuze. Sehat. Sekarang dia sudah tinggi, dan masih sombong."},
				{"w": "shuo", "t": "Yuze. Oh, namanya Yuze. Dulu kami nggak boleh tanya. Tiap dia dikunci di gudang, aku selipkan kue wijen lewat bawah pintu. Titip ini, ya. Bentuknya masih jelek, tapi bilang saja dari tikus. Dia pasti paham."},
				{"w": "", "t": "Beberapa hari kemudian, waktu kue itu sampai ke tangannya, Yuze duduk di tangga asrama sampai malam. Lampu kamarnya tidak dinyalakan. Dia lupa."}]},
			{"w": "", "t": "Gong dipukul lagi. Pengawal istana menggelar karpet, lalu sebuah kursi emas diletakkan di depan takhta. Hadiah untuk juara. Satu kursi. Di atas takhta, Emperor Zhao Heng tertidur dengan dagu di dada."},
			{"w": "", "t": "Rombonganmu berdiri di belakangmu: berdebu, capek, dan tidak ada yang berani menginjak karpet. Seluruh istana menunggu kamu duduk."},
			{"pilih": [
				{"t": "Maaf, ada bangku panjang? Kami datangnya ramai-ramai.", "set": "minta_bangku", "isi": [{"w": "", "t": "Para menteri tersedak bergantian. Juru upacara membolak-balik kitab aturan, mencari bab tentang bangku. Tidak ada bab tentang bangku. Akhirnya dua pengawal datang membawa bangku dapur."}, {"w": "", "t": "Kalian duduk berimpitan di depan takhta. Kursi emasnya dipakai untuk menaruh tas."}]},
				{"t": "Kursinya buat Yan Shuo saja. Rusuknya sakit.", "set": "minta_bangku", "isi": [{"w": "shuo", "t": "Hah? Beneran? Boleh? ...Wah. Bantalnya memang tipis."}, {"w": "", "t": "Yang kalah duduk di kursi juara, dan juaranya duduk di lantai di sebelahnya. Juru upacara menulis kejadian itu, mencoretnya, lalu menulisnya lagi."}]},
				{"t": "(Duduk. Sebentar saja, supaya angkanya berubah.)", "isi": [{"w": "", "t": "Kamu duduk. Kursinya dingin, keras, dan dari situ kamu tidak bisa melihat wajah teman-temanmu, karena mereka semua di belakang. Kamu berdiri lagi sebelum hitungan kesepuluh."}]}]},
			{"w": "", "t": "Tepat waktu semua orang sibuk berbisik, kaisar yang tertidur itu membuka sebelah matanya. Dia melihatmu. Dia mengedip. Lalu dia tidur lagi, mendengkur sedikit terlalu rapi."},
			{"w": "", "t": "Hadiah kedua lewat hampir tanpa upacara: sebutir Dao Fruit di atas nampan perak. Pohon istana cuma berbuah sekali dalam sepuluh tahun, dan buahnya selalu untuk juara."},
			{"w": "shuo", "t": "Makan sekarang! Di sini! Sepuluh tahun lalu punyaku diambil Ayah sebelum sempat kugigit. Katanya aku harus ikut Dao of the Last Sun dulu, seperti dia. Kubilang apinya kebesaran buat kaldu. Ayo, rasanya apa?"},
			{"set": "buah_dao_8"}, {"w": "", "t": "Kamu menggigitnya di depan dua puluh ribu orang yang lupa menutup mulut. Dao Point-mu bertambah satu."},
			{"pilih": [
				{"t": "Asam dulu. Manisnya baru datang belakangan.", "isi": [{"w": "shuo", "t": "Asam! Sepuluh tahun aku menebak manis! Pantas Ayah cemberut terus sejak makan punyaku!", "r": "senyum"}]},
				{"t": "(Belah dua, lalu sodorkan separuhnya ke Yan Shuo.)", "isi": [{"w": "", "t": "Kata tabib istana, khasiatnya tidak bisa dibagi. Ternyata rasanya bisa. Yan Shuo mengunyah pelan sekali, dan sekali ini dia lupa tertawa."}, {"w": "shuo", "t": "...Kurang garam.", "r": "senyum"}]}]},
			{"jika": "pasangan:laras", "isi": [{"w": "laras", "t": "Kamu tahu nggak aku teriak sampai suaraku hilang? Aku juga taruhan buat kamu, seluruh isi dompet. Dompetmu, maksudnya. Kita kaya, lho.", "r": "senyum"}]},
			{"jika": "pasangan:bayu", "isi": [{"w": "bayu", "t": "Selama pertandingan aku menahan napas. Menurut hitunganku itu terlalu lama. Lain kali tolong menang lebih cepat, atau aku yang pingsan duluan.", "r": "senyum"}]},
			{"jika": "pasangan:kirana", "isi": [{"w": "kirana", "t": "Kamu menang! Orang di sebelahku bilang, kalau menang harus dipeluk. Aku tidak kenal dia, tapi menurutku dia benar.", "r": "senyum"}]},
			{"jika": "!pasangan", "isi": [{"w": "shuo", "t": "Kamu lapar, kan? Orang habis menang biasanya lapar tapi malu bilang. Dapurku masih buka. Kali ini kamu yang pegang garamnya.", "r": "senyum"},
				{"pilih": [
					{"t": "Boleh. Asal kamu yang mengupas bawang.", "hati": {"shuo": 2}, "isi": [{"w": "shuo", "t": "Ha! Sepakat! Awas, kalau aku nangis, itu bawang, bukan karena kalah!", "r": "senyum"}]},
					{"t": "Lain kali. Rusukmu diobati dulu.", "hati": {"shuo": 1}, "isi": [{"w": "shuo", "t": "Diobati? Nggak pernah ada yang nyuruh begitu habis tanding. Biasanya disuruh mengulang. ...Oke. Oke, kuobati.", "r": "kaget"}]}]}]},
			{"w": "", "t": "Malam itu juru tulis pendaftaran datang sendiri membawa buku besarnya. Di halaman belakang, kata 'punah' sudah dicoret. Di sebelahnya dia menulis ulang dengan tinta merah: 'Ternyata belum.'"},
			{"sekte": {"hubungan": {"ninecrane": 18, "mudlotus": 18, "willow": 18}}},
			{"w": "", "t": "Sebelum kalian pulang, tiga ketua sekte kecil mampir ke penginapan: Nine Crane, Mud Lotus, dan Willow Bridge. Mereka cuma mau berjabat tangan. Yang dari Willow Bridge sekalian menagih ongkos jabat tangannya."}]},

	{"id": "putri_gandum", "title": "Pasir di Bawah Beras", "desc": "Perempuan berbaju abu-abu yang selalu menghitung karung itu menyelipkan catatan di tasmu: 'Lumbung istana. Bawa mata yang jujur.' Temui Zhao Lian di Zhaojing.", "type": "talk", "npc": "lian", "peta": "w33",
		"reward": {"stone": 3500, "beras": 120, "teh": 10, "xp": 120000},
		"say": {
			"gutao": ["Dari cerita Ketua, perempuan di gudang itu menghitung karung dua kali, dari kiri, lalu dari kanan. Orang yang begitu biasanya jujur, atau sedang ketakutan. Temui dia, Ketua."],
			"shuo": ["Yang baju abu-abu di lumbung? Dia tiap hari ambil sup, dua mangkuk, tapi yang satu selalu dikasih ke tukang karung. Kalau dia mengajakmu bicara, dengarkan."]},
		"done": [
			{"gambar": "cg_b13_2"},
			"Tutup pintunya. Terima kasih sudah datang. Namaku Zhao Lian, aku mengurus gudang. Tolong masukkan tanganmu ke karung itu. Yang dalam.",
			{"w": "", "t": "Butir-butir beras mengalir di sela jarimu. Sejengkal, dua jengkal. Lalu tanganmu menyentuh sesuatu yang kasar dan dingin. Pasir."},
			"Tiga lumbung. Di atas kertas isinya cukup untuk setahun. Kenyataannya cukup untuk empat puluh hari. Sisanya pasir, dilapis beras setebal satu jengkal supaya kelihatan penuh.",
			{"w": "kau", "t": "Siapa yang mengambil berasnya?"},
			"Aku belum tahu, dan aku tidak suka menebak. Yang aku tahu, ada yang membeli beras di sembilan provinsi sedikit demi sedikit, selalu lewat nama orang yang sudah meninggal. Dan seseorang di istana menandatangani laporannya.",
			"Aku butuh orang luar yang mau membawa salinan catatanku. Orang istana bisa dibeli. Di lorong itu aku melihatmu tidak bisa dibeli, padahal petinya sudah dibuka. Jadi aku memilihmu. Jangan senang dulu, ini cuma hasil hitungan.",
			{"efek": "guncang"},
			{"w": "", "t": "Pintu digedor. 'TUAN PUTRI! Tuan Putri Lian! Upacara minum tehnya sudah mulai! Tinggal sembilan jam lagi!'"},
			{"w": "lian", "t": "Aduh.", "r": "kaget"},
			{"w": "", "t": "Zhao Lian, putri Kaisar Great Zhao, melompat masuk ke karung kosong dan menarik talinya dari dalam. Gerakannya cepat sekali. Jelas ini bukan pertama kali."},
			{"pilih": [
				{"t": "(Buka pintu.) Tidak ada putri di sini. Cuma beras.", "isi": [{"w": "", "t": "Juru upacara melihatmu, melihat dua puluh karung, dan melihat satu karung yang bersin. Dia sudah tua dan lelah. 'Kalau Ketua bertemu beliau,' katanya, 'tehnya sudah kuganti yang enak.' Lalu dia pergi."}]},
				{"t": "(Angkat karungnya di bahu, lalu keluar lewat pintu belakang.)", "isi": [{"w": "", "t": "Kamu berjalan melewati empat pengawal dan seorang menteri. Tidak ada yang memperhatikan orang yang memanggul karung. Dari dalam karung terdengar bisikan: 'Belok kiri. Kiri yang satunya.'"}]}]},
			{"w": "lian", "t": "Terima kasih. Maaf soal tadi. Kalau kubilang dari awal bahwa aku putri kaisar, kamu akan membungkuk, dan orang yang membungkuk tidak bisa melihat isi karung."},
			{"jika": "sekte:bertopeng:1", "isi": [{"w": "lian", "t": "Lagi pula kamu sendiri datang pakai topeng. Jadi kita seri. Topengmu bagus, omong-omong. Yang membuatku curiga cuma sepatumu."}],
				"lain": [{"jika": "sekte:menyamar:1", "isi": [{"w": "lian", "t": "Kudengar kamu juga pernah jalan-jalan pakai topeng di pasar. Berarti kamu tahu rasanya. Orang baru jujur soal harga kalau mengira kita bukan siapa-siapa."}]}]},
			{"w": "lian", "t": "Ayahku pura-pura tidur di setiap rapat. Kakakku yakin semua akan beres kalau semua orang menurut padanya. Dan di luar tembok, ada petani yang mencampur buburnya dengan kulit kayu. Aku yang menghitung, jadi aku yang tidak bisa tidur."},
			{"jika": "minta_bangku", "isi": [{"w": "lian", "t": "Di depan takhta itu kamu tidak mau duduk sendirian. Selama dua puluh enam tahun, aku tidak pernah melihat orang menolak kursi itu. Aku sampai lupa menulisnya di buku."}],
				"lain": [{"w": "lian", "t": "Waktu itu kamu duduk di kursinya, lalu berdiri lagi sebelum hitungan kesepuluh. Aku menghitungnya. Kebanyakan orang harus ditarik turun."}]},
			{"jika": "!pasangan", "isi": [
				{"pilih": [
					{"t": "Kamu sendiri sudah makan hari ini?", "hati": {"lian": 2}, "isi": [{"w": "lian", "t": "Aku... tidak ada di catatanku.", "r": "kaget"}, {"w": "", "t": "Kalian memasak segenggam beras yang di atas pasir itu di panci kecil milik penjaga gudang. Zhao Lian makan sambil berdiri, lalu sambil duduk, lalu dia lupa membuka bukunya sampai nasinya habis."}, {"w": "lian", "t": "Beras baru. Rasanya enak sekali kalau tidak ada yang berpidato dulu.", "r": "senyum"}]},
					{"t": "Catatanmu kubawa. Akan kujaga seperti nyawa.", "hati": {"lian": 1}, "isi": [{"w": "lian", "t": "Jangan seperti nyawa. Nyawamu saja belum tentu kamu jaga. Jaga seperti beras terakhir."}, {"w": "", "t": "Dia mengatakannya dengan datar. Baru sesudah kamu tersenyum, dia ikut tersenyum sedikit, seperti orang yang mencoba baju baru."}]}]}],
			"lain": [
				{"pilih": [
					{"t": "Catatanmu kubawa. Di rumah kami ada orang yang suka sekali membaca angka.", "isi": [{"w": "lian", "t": "Yang mencatat jumlah suapan itu? Aku sudah mendengar tentangnya. Kurasa kami akan cocok, dan kurasa itu mengkhawatirkan.", "r": "senyum"}]},
					{"t": "Kalau suatu hari kamu butuh tempat bersembunyi yang bukan karung, datanglah.", "isi": [{"w": "lian", "t": "Apakah di sana ada upacara?"}, {"w": "kau", "t": "Ada. Namanya sarapan. Lamanya sepuluh menit."}, {"w": "lian", "t": "...Aku akan mengingatnya.", "r": "senyum"}]}]}]},
			{"set": "catatan_lian"}, {"set": "teman_lian"}, {"gambar": ""},
			{"w": "", "t": "Kamu pulang dengan buku kecil terselip di balik jubah. Di halaman terakhirnya ada satu baris yang ditulis lebih pelan dari yang lain: 'Lumbung bisa kosong. Yang berbahaya, kalau semua orang bilang penuh.'"}]},

	{"id": "sekutu_pertama", "title": "Bangku Kedua", "desc": "Dapatkan 1 sekutu. Di panel sekte, bagian faksi, pilih yang hubungannya paling tinggi, misalnya Willow Bridge, Nine Crane, atau Mud Lotus. Kirim hadiah tiap empat hari sampai hubungannya paling sedikit 50, lalu ajak bersekutu. Biayanya dari kas sekte. Setelah berhasil, temui Old Gu.", "type": "sekte", "what": "sekutu", "goal": 1, "npc": "gutao",
		"reward": {"stone": 4000, "sutra": 10, "xp": 130000},
		"say": {
			"gutao": ["Bersekutu itu seperti meminjamkan sapu, Ketua. Mulai dari hadiah kecil. Tiap sekte cuma mau menerima utusan beberapa hari sekali, jadi jangan buru-buru. Yang dekat dan ramah dulu: Nine Crane, Mud Lotus, atau Willow Bridge.", "Kalau hubungannya sudah lima puluh, ajak bersekutu. Kalau ditolak, biayanya tidak jadi keluar. Coba lagi dua hari kemudian. Envoy Pavilion juga membantu."],
			"liusan": ["Bersekutu? Denganku? Aku sih mau, tapi pura-pura jual mahal dulu, ya. Kata leluhurku, itu sopan santun."],
			"xiaoman": ["Master, kalau mau ngasih hadiah ke sekte lain, jangan titip lewat aku. Bukan apa-apa. Aku cuma lagi berusaha berubah, dan itu susah kalau hadiahnya bagus."]},
		"done": [
			{"w": "", "t": "Piagam persekutuan pertama kalian digantung di aula, agak miring, sejajar dengan pintunya. Sekutumu mengirim tiga orang utusan. Bangku di depan aula cuma muat tiga orang, dan bangku itu sudah berisi Xiaoman, He Shi, dan ayamnya."},
			{"w": "heshi", "t": "Geser, Jenderal."},
			"Kurang tempat duduk. Kemarin nenek-nenek yang mengeluh soal sumur, sekarang utusan. Sudah kubuatkan satu lagi. Dari daun pintu gerbang yang lama. Kakinya beda panjang, jadi yang duduk harus kompak.",
			{"w": "", "t": "Bangku kedua itu ditaruh menghadap yang pertama. Para utusan duduk di sana. Setiap kali satu orang condong ke kiri, dua yang lain ikut condong. Lima menit kemudian semua orang sudah tertawa dan lupa siapa tamunya."},
			{"w": "", "t": "Sore harinya datang surat setebal batu bata dari seberang laut. Tulisannya kecil-kecil, banyak coretannya, dan ada jejak kaki bebek di halaman enam."},
			{"w": "kitab", "t": "'Eh, anu, kudengar kamu sekarang punya sekutu. Kami juga mau! Ini rancangan perjanjiannya, sembilan belas halaman. Kalau kepanjangan, baca halaman terakhir saja.'"},
			{"w": "", "t": "Halaman terakhir isinya cuma satu kalimat: 'Kalau ada apa-apa, kami pasti takut, tapi kami pasti datang.' Di bawahnya ada cap sekte Morning Dew, terbalik."},
			{"jika": "sekte:tokoh:fangyu:1", "isi": [
				{"w": "", "t": "Di sebelah cap itu ada cap-cap lain yang berebut tempat: lentera dari Lantern Harbor, bulan sabit dari Moon Hall, cap jempol berpasir dari gurun, dan satu noda basah. Di bawah noda itu Wen Yu menulis, 'Ini tanda tangan Lord Snow. Tadinya bagus.'"}]},
			{"pilih": [
				{"t": "Gantung surat Wen Yu di sebelah piagam. Setinggi piagamnya.", "sekte": {"setia": 2}, "isi": ["Yang satu ditulis di atas sutra, yang satu ada bekas bebeknya. ...Ya. Setinggi piagamnya."]},
				{"t": "Balas: 'Sudah kubaca semuanya.' (Kamu baru membaca halaman terakhir.)", "isi": ["Kalau dia bertanya soal halaman sebelas?", {"w": "kau", "t": "Ada apa di halaman sebelas?"}, "Aku juga cuma baca yang terakhir, Ketua."]}]},
			{"sekte": {"nama": 10}},
			"Omong-omong, Ketua, catatan putri itu sudah kubaca. Tiga kali. Angkanya rapi, dan setiap angka yang rapi itu mengerikan. Nanti, kalau beras mulai mahal, kita akan tahu dia benar."]},

	{"id": "naik_kelas", "title": "Lebih Tinggi dari Kursi", "desc": "Capai ranah Immortal King. Tiap ranah butuh pilnya sendiri, berurutan: Mystic Dew Pill, Golden Body Pill, Lord's Breath Pill, lalu King's Blood Pill. Racik di Alchemy Pavilion. Bahan khasnya dari provinsi lain: jelajahi, beli di kotanya, atau kirim murid. Setelah itu temui Old Gu.", "type": "stage", "goal": 39, "npc": "gutao",
		"reward": {"stone": 5000, "p_latih": 2, "p_heal2": 4, "xp": 150000},
		"say": {
			"gutao": ["Dragon Vein Ink ada di Zhaojing dan sekitarnya. Jade Root di Jade River, sebelah selatan. Star Dust di Stargaze, sebelah utara. Cloud Dew di gunung kita sendiri. Kalau malas berjalan, pasar kota provinsinya biasanya punya, dan mereka tahu Ketua butuh.", "Ada surat dari Golden Crow. Isinya kosong. Cuma kertas, agak hangus di pinggirnya. Kurasa itu isinya."],
			"yuze": ["Kalau mau naik ranah, jangan memaksa waktu lelah. Aku dulu dipaksa. Sampai sekarang tangan kiriku masih suka kesemutan kalau hujan. ...Itu informasi, bukan curhat."],
			"xiaoman": ["Master sekarang kalau jalan, daunnya minggir duluan. Keren sih. Tapi tolong jangan lewat jemuran."]},
		"done": [
			{"w": "", "t": "Waktu petir terakhir reda, seluruh sekte berdiri di pelataran menengadah melihatmu. Tidak ada yang bersorak. Lalu Jenderal berkokok, dan barulah semua orang ingat cara bernapas."},
			"Selamat, Ketua. Sekarang orang akan berlutut sebelum tahu kenapa. Kabar baiknya, Ketua sudah boleh memakai mahkota. Kabar buruknya, mahkota itu ada bea masuknya.",
			{"jika": "pasangan:shuo", "isi": [
				{"w": "shuo", "t": "Kamu turun juga! Supnya sudah kupanaskan empat kali! Jangan senyum begitu, aku tadi nggak khawatir. Aku cuma... mengaduk. Sangat cepat.", "r": "senyum"},
				{"w": "shuo", "t": "Tapi ada yang harus kubilang. Pamanku kirim kabar diam-diam. Ayah mulai menghitung prajurit. Dan yang mengirimi dia beras untuk mereka, capnya cap istana.", "r": "sedih"}],
			"lain": [
				{"w": "", "t": "Dari gerbang terdengar bunyi berkelontang. Yan Shuo berdiri di sana memikul panci sebesar gentong, dengan golok tumpulnya sebagai pikulan. Senyumnya lebar seperti biasa, tapi alisnya hangus sebelah."},
				{"w": "shuo", "t": "Halo! Katanya di sini kurang bangku. Aku bawa panci. Boleh numpang masak? Beberapa hari saja. Di rumah, dapurnya... sudah nggak ada. Ayahku agak kecewa soal final itu."},
				{"w": "gutao", "t": "Sewa dapur, dua keping sehari. Kalau supnya enak, gratis."},
				{"w": "shuo", "t": "Kalau begitu gratis! ...Aku juga bawa kabar. Ayah mulai menghitung prajurit. Dan beras untuk memberi makan mereka datang tiap malam, di karung yang ada cap istananya.", "r": "sedih"},
				{"jika": "yuze_ikut", "isi": [{"w": "yuze", "t": "Kamar sebelahku kosong. Lampunya cukup. Itu saja yang mau kubilang.", "r": "senyum"}],
					"lain": [{"w": "yuze", "t": "...Kamu tikusnya, kan? Kamar sebelahku kosong. Lampunya cukup. Itu saja yang mau kubilang.", "r": "senyum"}]}]},
			{"jika": "pasangan:lian", "isi": [{"w": "lian", "t": "Cap istana. Berarti yang menandatangani laporanku memang orang rumahku sendiri. Aku sudah menduganya, tapi aku masih berharap salah hitung.", "r": "sedih"}]},
			{"w": "", "t": "Kamu teringat pasir di bawah beras, dan peti yang dibuka di lorong. Pangeran yang mau satu tangan, dan matahari yang takut terbenam. Rupanya mereka sudah lama makan di meja yang sama."},
			"Beritanya buruk semua. Tapi karena musuh belum bergerak malam ini, dan karena supnya memang enak, sebaiknya kita makan dulu. Khawatir sambil lapar itu dobel ruginya.",
			{"w": "", "t": "Malam itu dua bangku penuh, dan yang tidak kebagian duduk di tangga. Kamu makan sambil memandangi mereka semua. Lalu terpikir olehmu bahwa selama ini kamu tidur di ruang kerja, di atas tumpukan laporan. Kamu punya sekte, tapi belum punya rumah."},
			{"set": "teman_shuo"}]},
]
