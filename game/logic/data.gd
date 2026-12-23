extends RefCounted
## Data tetap: preload("res://logic/data.gd").ITEMS dst. Urutan kunci = urutan tampil.

## buy/sell = harga di pedagang (0 = tidak dijual / tidak diterima). kind: bahan | pil | terobosan | uang
const ITEMS := {
	"herb": {"name": "Rumput Embun", "kind": "bahan", "buy": 6, "sell": 2, "desc": "Tumbuh di padang dan hutan. Pahit, tetapi jujur."},
	"lotus": {"name": "Teratai Bening", "kind": "bahan", "buy": 16, "sell": 5, "desc": "Mekar di air tenang. Kelopaknya menyimpan Qi semalam."},
	"flame": {"name": "Bunga Bara", "kind": "bahan", "buy": 20, "sell": 7, "desc": "Hanya mau tumbuh di abu selatan. Jangan digenggam lama-lama."},
	"ore": {"name": "Bijih Besi Roh", "kind": "bahan", "buy": 16, "sell": 5, "desc": "Batu yang berdenging bila diketuk. Bahan tempa pedang."},
	"core": {"name": "Inti Siluman", "kind": "bahan", "buy": 60, "sell": 18, "desc": "Qi yang mengeras di dada siluman. Masih hangat."},
	"scale": {"name": "Sisik Naga", "kind": "bahan", "buy": 110, "sell": 32, "desc": "Rontok dari naga atau keturunannya, para ular air. Selalu basah."},
	"p_heal": {"name": "Pil Pemulih", "kind": "pil", "buy": 20, "sell": 4, "desc": "Memulihkan 50% darah."},
	"p_qi": {"name": "Pil Qi", "kind": "pil", "buy": 34, "sell": 7, "desc": "Memulihkan 60% Qi."},
	"p_fondasi": {"name": "Pil Fondasi", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Syarat menerobos ke Pembangunan Fondasi. Habis saat petir kesengsaraan datang."},
	"p_inti": {"name": "Pil Inti Emas", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Syarat menerobos ke Inti Emas."},
	"p_jiwa": {"name": "Pil Jiwa Baru", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Syarat menerobos ke Jiwa Baru Lahir."},
	"p_dewa": {"name": "Pil Pelepas Raga", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Resep terakhir Guru Tirta. Syarat Transformasi Dewa."},
	"stone": {"name": "Batu Roh", "kind": "uang", "buy": 0, "sell": 0, "desc": "Mata uang para kultivator."},
}

## kunci = id hasil. need = bahan; quest = nomor quest minimal supaya resepnya terbuka.
const RECIPES := {
	"p_heal": {"need": {"herb": 2}, "quest": 0},
	"p_qi": {"need": {"herb": 1, "lotus": 1}, "quest": 0},
	"p_fondasi": {"need": {"herb": 15, "lotus": 6, "core": 5}, "quest": 7},
	"p_inti": {"need": {"lotus": 12, "flame": 12, "core": 12}, "quest": 11},
	"p_jiwa": {"need": {"lotus": 16, "flame": 18, "core": 18, "scale": 8}, "quest": 14},
	"p_dewa": {"need": {"herb": 30, "lotus": 20, "flame": 24, "core": 28, "scale": 20}, "quest": 18},
}

## power = pengali atk() pada tingkat 1 (sudah termasuk di GS.skill_mult), qi = biaya, cd = detik, cost = batu roh tingkat 1.
const SKILLS := {
	"api": {"name": "Bola Api", "element": "api", "qi": 10, "cd": 0.8, "power": 1.6, "cost": 60, "stage": 1, "desc": "Meledak dan menyulut rumput serta pohon. Hati-hati arah angin."},
	"es": {"name": "Tapak Es", "element": "es", "qi": 14, "cd": 2.5, "power": 1.8, "cost": 90, "stage": 2, "desc": "Membekukan musuh, juga air di bawahnya jadi jalan licin."},
	"petir": {"name": "Petir Langit", "element": "petir", "qi": 22, "cd": 4.0, "power": 3.2, "cost": 180, "stage": 4, "desc": "Merambat lewat air ke siapa pun di dalamnya. Termasuk kamu."},
	"angin": {"name": "Tebasan Angin", "element": "angin", "qi": 12, "cd": 1.4, "power": 1.5, "cost": 90, "stage": 2, "desc": "Menembus barisan, mendorong musuh, dan membesarkan api."},
	"tanah": {"name": "Dinding Bumi", "element": "tanah", "qi": 16, "cd": 6.0, "power": 1.4, "cost": 120, "stage": 3, "desc": "Dinding batu yang menahan musuh dan membelokkan banjir."},
}
const SKILL_MAX := 8
const SWORD_MAX := 10

## Angka tempur & jatuhan ada di actors/enemy_base.gd (K). xp = pengali GS.kill_xp.
const ENEMIES := {
	"wolf": {"name": "Serigala Abu", "xp": 1.0},
	"boar": {"name": "Babi Hutan Taring Besi", "xp": 1.4},
	"fox": {"name": "Rubah Angin", "xp": 1.2},
	"snake": {"name": "Ular Air Pasang", "xp": 1.3},
	"golem": {"name": "Golem Penjaga", "xp": 2.8},
	"icewolf": {"name": "Serigala Salju", "xp": 1.6},
	"firespirit": {"name": "Roh Bara", "xp": 1.7},
	"rogue": {"name": "Kultivator Sesat", "xp": 2.0},
	"wolfking": {"name": "Raja Serigala Bulan Pucat", "xp": 14.0, "boss": true},
	"naga": {"name": "Naga Banjir Arus Purba", "xp": 26.0, "boss": true},
}

## Tempat buruan muncul: jenis tanah (World.G) dan jarak minimum dari sekte dalam petak. Cocokkan dengan enemies.gd pick_kind().
const HABITAT := {
	"wolf": {"ground": [1, 2], "far": 20.0}, "snake": {"ground": [], "far": 20.0}, "rogue": {"ground": [2, 11, 4, 5], "far": 44.0},
	"firespirit": {"ground": [5], "far": 20.0}, "icewolf": {"ground": [3], "far": 20.0}, "golem": {"ground": [4], "far": 20.0},
}

const NPCS := {
	"tetua": {"name": "Tetua Ranu", "title": "Penjaga Sekte Embun Pagi", "art": "npc_tetua", "role": "cerita"},
	"alkemis": {"name": "Nyai Sekar", "title": "Alkemis", "art": "npc_alkemis", "role": "racik"},
	"pedagang": {"name": "Bang Jala", "title": "Pedagang & Pandai Besi", "art": "npc_pedagang", "role": "toko"},
	"kitab": {"name": "Wira", "title": "Juru Kitab", "art": "npc_kitab", "role": "jurus"},
}

## Quest berantai. type: talk | stage | collect (bahan diserahkan) | kill (dihitung sejak quest mulai; bos: sejak awal) | sword | learn (jumlah jurus) | craft
## npc = tempat melapor. say = ucapan tiap NPC selama quest berjalan. done = ucapan npc saat selesai, sekaligus pengantar quest berikutnya.
const QUESTS := [
	{"id": "pagi", "title": "Pagi di Sekte Embun", "desc": "Temui Tetua Ranu di pelataran sekte.", "type": "talk", "what": "", "goal": 1, "npc": "tetua",
		"reward": {"stone": 10},
		"say": {
			"alkemis": ["Murid baru? Jangan sentuh kuali itu. Yang terakhir menyentuhnya masih bersin asap.", "Tetua Ranu mencarimu. Beliau di pelataran, pura-pura menikmati teh."],
			"pedagang": ["Pelanggan! ...Oh, murid baru. Kantongmu masih lebih ringan dari janjiku.", "Temui Tetua dulu. Kembali kalau sudah punya batu roh."],
			"kitab": ["Ssst. Aku sedang menghitung kitab yang belum kena air. Sejauh ini: sembilan."]},
		"done": ["Kau datang juga. Duduklah... ah, bangkunya basah. Semuanya basah sejak laut mulai naik.",
			"Dulu Sekte Embun Pagi punya empat puluh murid. Lalu Guru Tirta pergi tujuh bulan lalu, banjir datang, dan murid-murid pulang ke ibunya masing-masing.",
			"Tinggal kami berempat. Denganmu, lima. Itu kenaikan yang lumayan.",
			"Kita mulai dari yang paling sulit: duduk diam. Tahan Q untuk bermeditasi, lalu tekan B saat Qi-mu penuh. Dekat urat roh, napasmu akan lebih cepat terisi."]},
	{"id": "napas", "title": "Duduk, Diam, Bernapas", "desc": "Bermeditasi (Q) lalu terobos (B) sampai Pemurnian Qi Lapis 2.", "type": "stage", "what": "", "goal": 1, "npc": "tetua",
		"reward": {"stone": 20, "p_heal": 1},
		"say": {
			"tetua": ["Jangan mengejar Qi. Duduk saja, nanti dia yang penasaran padamu.", "Kristal biru di luar sana adalah urat roh. Bermeditasi di dekatnya jauh lebih cepat."],
			"alkemis": ["Kalau kakimu kesemutan, itu bukan pencerahan. Itu kesemutan."],
			"pedagang": ["Kursi meditasi? Ada. Dua ratus batu roh. Lantai? Gratis."],
			"kitab": ["Guru Tirta bisa duduk tiga hari tanpa bergerak. Burung bersarang di sandalnya."]},
		"done": ["Nah. Terasa? Seperti seteguk air dingin yang turun ke perut. Itu Qi pertamamu.",
			"Sekarang urusan yang lebih membumi. Air sumur kita keruh sejak semalam dan Nyai Sekar kehabisan bahan.",
			"Petiklah lima Rumput Embun dan antarkan padanya. Jangan bilang aku yang menyuruh; dia akan menagih utang tehku."]},
	{"id": "sumur", "title": "Sumur yang Keruh", "desc": "Petik 5 Rumput Embun (E) dan antarkan pada Nyai Sekar.", "type": "collect", "what": "herb", "goal": 5, "npc": "alkemis",
		"reward": {"stone": 40, "p_heal": 3, "xp": 40},
		"say": {
			"tetua": ["Rumput Embun tumbuh di padang sekitar sekte. Cari yang ujungnya berkilau."],
			"alkemis": ["Lima batang Rumput Embun. Bukan empat. Bukan empat setengah."],
			"pedagang": ["Rumput Embun? Aku jual juga. Tapi memungutnya di luar gratis, dan aku pedagang jujur... hari ini."],
			"kitab": ["Air sumurnya asin. Sumur kita jauh dari laut. Aneh, bukan?"]},
		"done": ["Segar. Bagus. Taruh di situ. Bukan di situ. Di situ.",
			"Kucicipi airnya tadi. Asin, dan ada rasa logam. Air laut merambat dari bawah tanah, seperti ada yang mengisapnya ke sini.",
			"Ini pil pemulih, tekan H bila terluka. Kau akan perlu: serigala turun dari hutan karena sarangnya kebanjiran.",
			"Singkirkan lima ekor, lalu lapor ke Ranu. Dan bilang padanya, utang tehnya sudah jadi delapan."]},
	{"id": "serigala", "title": "Serigala Kurus", "desc": "Kalahkan 5 Serigala Abu di padang dan hutan.", "type": "kill", "what": "wolf", "goal": 5, "npc": "tetua",
		"reward": {"stone": 60, "ore": 2, "xp": 60},
		"say": {
			"tetua": ["Mereka bukan jahat, hanya lapar dan basah. Tapi gigi yang lapar tetap gigi.", "Tebas dengan J atau klik kiri, menghindar dengan Spasi."],
			"alkemis": ["Kalau digigit, minum pil. Kalau pilnya habis, jangan digigit."],
			"pedagang": ["Kulit serigala basah tidak laku. Inti silumannya, nah, itu lain cerita."],
			"kitab": ["Serigala Abu tidak pernah turun sejauh ini. Tercatat dalam sejarah sekte: tidak pernah."]},
		"done": ["Delapan utang teh? Perempuan itu menghitung uapnya juga.",
			"Kau bertarung cukup baik dengan pedang yang lebih cocok jadi pengaduk sup.",
			"Bang Jala bisa menempanya. Bawa Bijih Besi Roh dari batu-batu di lereng. Jangan percaya harga pertamanya. Harga keduanya juga."]},
	{"id": "tempa", "title": "Besi yang Berdenging", "desc": "Tempa pedangmu sekali pada Bang Jala.", "type": "sword", "what": "", "goal": 1, "npc": "pedagang",
		"reward": {"stone": 90, "p_qi": 2, "xp": 80},
		"say": {
			"tetua": ["Pedang yang baik tidak membuatmu menang. Pedang yang buruk cukup untuk membuatmu kalah."],
			"alkemis": ["Suruh Jala menempa di sisi sana. Palunya membuat kualiku cegukan."],
			"pedagang": ["Bijih Besi Roh dan sedikit batu roh, itu saja. Aku menempa sambil bernyanyi. Nyanyiannya tidak bisa ditolak."],
			"kitab": ["Bijih ada di lereng berbatu. Yang asli berdenging bila diketuk. Yang palsu cuma mengaduh, eh, itu kakiku."]},
		"done": ["Dengar dengingnya! Do, re... ya, dua nada itu saja. Tapi dua nada yang tajam!",
			"Kau tahu, pedang terakhir yang kutempa untuk sekte ini milik Guru Tirta. Dia minta mata pedangnya ditumpulkan. Siapa yang pergi melawan naga dengan pedang tumpul?",
			"...Aku bilang naga? Aku bilang 'warga'. Melawan warga. Sudah, sana temui Wira, belajar jurus."]},
	{"id": "jurus", "title": "Jurus Kedua", "desc": "Pelajari satu jurus lagi pada Wira si Juru Kitab.", "type": "learn", "what": "", "goal": 2, "npc": "kitab",
		"reward": {"stone": 80, "p_qi": 2, "xp": 120},
		"say": {
			"tetua": ["Naga? Jala salah bicara. Dia sering salah bicara. Belajarlah pada Wira."],
			"alkemis": ["Satu jurus itu kebiasaan. Dua jurus baru namanya pilihan."],
			"pedagang": ["Aku tidak bilang apa-apa soal naga. Mau beli pil?"],
			"kitab": ["Pilih jurus mana saja. Yang searah akar rohmu lebih tajam, tapi yang berlawanan sering menyelamatkan nyawa.", "Ingat: api padam oleh hujan, petir merambat di air. Lihat dulu kakimu berdiri di mana."]},
		"done": ["Cepat sekali kau menyerapnya! Aku butuh setahun, dan alisku tidak pernah tumbuh lagi.",
			"Begini... saat mengambil kitabmu, kutemukan buku harian Guru Tirta. Satu halaman disobek. Tulisan di baliknya tembus: 'ia menangis setiap air pasang'.",
			"Aku tidak tahu siapa 'ia'. Tapi ular air mulai naik ke pesisir setiap pasang. Usir empat ekor, lalu tanyakan pada Tetua. Aku tidak berani."]},
	{"id": "pasang", "title": "Yang Datang Bersama Pasang", "desc": "Kalahkan 4 Ular Air Pasang di tepi air, lalu tanyai Tetua Ranu.", "type": "kill", "what": "snake", "goal": 4, "npc": "tetua",
		"reward": {"stone": 120, "scale": 1, "lotus": 2, "xp": 140},
		"say": {
			"tetua": ["Ular dari laut? Hm. Hati-hati di air dalam, arusnya menarik."],
			"alkemis": ["Sisik ular air itu selalu basah, bahkan di atas kuali. Aku tidak suka barang yang menolak kering."],
			"pedagang": ["Perahuku ditemukan di atas pohon pagi ini. Di atas pohon! Siapa yang harus kutagih?"],
			"kitab": ["Mereka datang tepat saat pasang, berbaris. Seperti pengawal mendahului rajanya."]},
		"done": ["Sisik ini... letakkan. Jauh dari kolam, tolong.",
			"Baiklah. Kau berhak tahu. Bukan badai yang mengirim laut ke sini. Ada naga banjir di lepas pantai, Arus Purba namanya. Guru Tirta pergi untuk menghadapinya, dan tidak kembali.",
			"Kau ingin mencarinya. Terlihat dari caramu berdiri. Tapi dengan Qi setipis itu, ombaknya saja cukup.",
			"Bangun fondasimu dulu. Nyai Sekar tahu resep Pil Fondasi. Saat kau menerobos, langit akan mengujimu dengan petir. Jangan berdiri di air."]},
	{"id": "fondasi", "title": "Fondasi di Atas Lumpur", "desc": "Racik Pil Fondasi pada Nyai Sekar, lalu selamat dari petir kesengsaraan (Pembangunan Fondasi).", "type": "stage", "what": "", "goal": 9, "npc": "tetua",
		"reward": {"stone": 250, "p_heal": 3, "p_qi": 3, "xp": 250},
		"say": {
			"tetua": ["Petir kesengsaraan bukan hukuman. Langit hanya mengetuk, memastikan ada orang di rumah.", "Terus bergerak saat lingkaran cahaya muncul di tanah. Dan jauhi air."],
			"alkemis": ["Pil Fondasi: Rumput Embun, Teratai Bening, Inti Siluman. Bahannya rakus, hasilnya sebutir.", "Kalau gagal, racik lagi. Aku sendiri gagal empat kali. Kuali yang ketiga sekarang jadi pot bunga."],
			"pedagang": ["Kurang bahan? Aku menjual semuanya. Mahal, tapi lebih murah daripada pemakaman."],
			"kitab": ["Aku mencatat: 'Murid kelima, tersambar tiga kali, masih bisa mengeluh.' Semoga itu yang kutulis nanti."]},
		"done": ["Kau berasap sedikit. Itu wajar.",
			"Tiga puluh tahun aku menjaga sekte ini, dan baru dua kali kulihat orang tersenyum sesudah disambar. Yang pertama Tirta.",
			"Ada kabar buruk. Kultivator sesat berjubah hitam berkeliaran di jalan dan hutan jauh, menanyakan 'segel di dada naga'. Cari tahu apa yang mereka bawa."]},
	{"id": "jubah", "title": "Jubah Hitam di Jalan", "desc": "Kalahkan 8 Kultivator Sesat dan cari petunjuk mereka.", "type": "kill", "what": "rogue", "goal": 8, "npc": "kitab",
		"reward": {"stone": 300, "core": 2, "xp": 450},
		"say": {
			"tetua": ["Segel? Mereka salah dengar. ...Bawa apa pun yang kau temukan pada Wira."],
			"alkemis": ["Orang yang mencuri kultivasi orang lain itu seperti minum sup dari mangkuk bekas. Bisa kenyang. Tetap menjijikkan."],
			"pedagang": ["Salah satu dari mereka menawar pedang guru kalian. Bukan membeli, menjual! Jadi mereka pernah bertemu dia."],
			"kitab": ["Mereka menyerang dari jauh. Dekati dengan menyilang, jangan lurus. Aku membaca itu di... novel."]},
		"done": ["Peta! Dan ini tulisan tangan Guru Tirta, aku kenal cara beliau lupa memberi titik.",
			"Katanya beliau menitipkan liontin kepada 'sahabat berbulu di bukit bulan'. Itu... ya ampun. Raja Serigala.",
			"Liontin itu separuh kunci segel. Para sesat sudah mencoba merebutnya, dan sekarang Raja Serigala menganggap semua manusia pencuri. Kau harus melewatinya."]},
	{"id": "raja", "title": "Sahabat Berbulu di Bukit Bulan", "desc": "Hadapi Raja Serigala Bulan Pucat di sarangnya.", "type": "kill", "what": "wolfking", "goal": 1, "npc": "tetua",
		"reward": {"stone": 600, "core": 3, "xp": 700},
		"say": {
			"tetua": ["Dia pernah tidur di beranda ini, waktu masih sebesar kucing. Jangan membencinya."],
			"alkemis": ["Bawa pil pemulih. Bawa lebih banyak dari yang kau kira. Lalu tambah dua."],
			"pedagang": ["Kalau kau tidak kembali, boleh pedangnya buatku? Aku bertanya sebagai teman."],
			"kitab": ["Perhatikan ancang-ancangnya. Sebelum menerkam, dia selalu menunduk. Menghindarlah ke samping, bukan ke belakang."]},
		"done": ["Liontin ini. Dia menjaganya sampai akhir... anjing tua yang setia.",
			"Aku sudah berbohong padamu, Nak. Aku tahu soal segel itu. Tirta tidak hilang. Aku yang mengantarnya ke pantai.",
			"Arus Purba bukan naga dari laut. Dia ikan mas dari kolam di belakangmu. Tirta memeliharanya, mengajarinya bernapas, seperti aku mengajarimu. Lalu ikan itu mencoba naik menjadi naga, dan petir mematahkannya di tengah jalan.",
			"Sejak itu dia kesakitan, dan laut ikut menggeliat. Temui Sekar. Dia tahu cara meredam sakitnya. Bawakan delapan Teratai Bening."]},
	{"id": "teratai", "title": "Obat untuk Seekor Naga", "desc": "Bawakan 8 Teratai Bening pada Nyai Sekar.", "type": "collect", "what": "lotus", "goal": 8, "npc": "alkemis",
		"reward": {"stone": 400, "flame": 3, "p_qi": 3, "xp": 700},
		"say": {
			"tetua": ["Marahlah kalau perlu. Aku pantas menerimanya. Tapi teratainya tetap harus dipetik."],
			"alkemis": ["Delapan Teratai Bening. Danau dan kolam yang airnya tenang. Dan ya, aku tahu soal ikan itu. Aku yang memberinya makan."],
			"pedagang": ["Ikan mas? Yang belang di sirip kiri? Aku pernah menjual cacing untuknya! Pelanggan yang sopan."],
			"kitab": ["Jadi 'ia' yang menangis setiap pasang itu... naganya. Aku harus mengulang semua catatan kakiku."]},
		"done": ["Akan kurebus sampai jadi salep. Untuk naga sebesar itu, aku butuh kuali sebesar rumah. Atau kau yang mengoleskannya sangat cepat.",
			"Dengar. Tirta menahan naga itu dengan inti emasnya sendiri, ditanam di dada si ikan. Itulah segelnya.",
			"Untuk mendekatinya, kau butuh inti emas juga. Ini resepnya. Bunga Bara tumbuh di tanah abu selatan. Pergilah saat hujan, apinya lebih jinak."]},
	{"id": "inti", "title": "Matahari Kecil di Perut", "desc": "Racik Pil Inti Emas lalu terobos ke Inti Emas.", "type": "stage", "what": "", "goal": 12, "npc": "kitab",
		"reward": {"stone": 700, "p_heal": 4, "p_qi": 4, "xp": 1200},
		"say": {
			"tetua": ["Lima sambaran kali ini. Setelah yang ketiga, langit biasanya mulai sungguh-sungguh."],
			"alkemis": ["Teratai Bening, Bunga Bara, Inti Siluman. Dingin, panas, dan nyawa. Aduk searah jarum jam."],
			"pedagang": ["Bunga Bara segar! Jangan tanya kenapa gerobaknya gosong."],
			"kitab": ["Kutemukan sobekan halaman harian itu. Kau tidak akan suka isinya. Selesaikan dulu inti emasmu, kau akan butuh perut yang kuat."]},
		"done": ["Perutmu bersinar. Itu... boleh kucatat? Terima kasih.",
			"Ini halaman yang disobek itu: 'Bila aku mati, segel lepas perlahan. Naga akan tenggelam dalam sakitnya, dan pulau ini bersamanya. Liontin membukanya, tetapi butuh api yang tak padam dan es yang tak cair.'",
			"Api yang tak padam ada pada Roh Bara di selatan. Kumpulkan dari delapan roh. Aku menyiapkan wadahnya. Semoga tidak meleleh. Wadahnya, maksudku. Dan kau."]},
	{"id": "bara", "title": "Api yang Tak Padam", "desc": "Kalahkan 8 Roh Bara di tanah vulkanik selatan.", "type": "kill", "what": "firespirit", "goal": 8, "npc": "kitab",
		"reward": {"stone": 700, "flame": 5, "xp": 1600},
		"say": {
			"tetua": ["Lava tidak peduli seberapa tinggi ranahmu. Lihat langkahmu."],
			"alkemis": ["Es paling ampuh terhadap mereka. Kalau tak punya, pancing mereka ke hujan."],
			"pedagang": ["Kalau sempat, titip Bunga Bara. Musim ini harganya sedang panas. ...Panas. Bunga Bara. Ya sudah."],
			"kitab": ["Wadahnya siap. Aku mengujinya dengan sup pedas."]},
		"done": ["Sudah masuk semua? Bagus, wadahnya hangat dan... bersenandung. Jangan ditanya.",
			"Sekarang es yang tak cair. Serigala Salju di gunung utara menyimpannya di napas mereka.",
			"Di atas sana juga ada pondok tapa Guru Tirta. Kalau kau menemukan sesuatu... bawalah pada Nyai Sekar, bukan Tetua. Beliau yang paling lama menunggu surat."]},
	{"id": "salju", "title": "Surat dari Pondok Salju", "desc": "Kalahkan 10 Serigala Salju di pegunungan utara.", "type": "kill", "what": "icewolf", "goal": 10, "npc": "alkemis",
		"reward": {"stone": 800, "lotus": 5, "scale": 1, "xp": 2200},
		"say": {
			"tetua": ["Di utara, sungai kita lahir. Kalau pikiranmu keruh, minumlah dari hulunya."],
			"alkemis": ["Pakai baju hangat. Ini bukan nasihat kultivasi, ini nasihat orang tua."],
			"pedagang": ["Serigala Salju takut api. Aku juga, sebenarnya, tapi aku tidak mengaum."],
			"kitab": ["Es di danau utara cukup tebal untuk dipijak. Cukup tebal. Biasanya."]},
		"done": ["Surat? Untukku? ...Dia masih menulis 'Sekar' dengan huruf terbalik.",
			"'Kalau muridku yang membawa ini, berarti Ranu akhirnya jujur. Jangan bunuh ikanku. Patahkan saja marahnya, lalu buka segelnya. Aku ada di dalam.'",
			"Di dalam! Tujuh bulan aku membakar dupa untuk orang yang duduk di perut ikan!",
			"Tubuhnya sudah tiada, tapi jiwanya masih menahan segel. Untuk menyentuh jiwa, jiwamu sendiri harus lahir dulu. Ini resep Pil Jiwa Baru. Tujuh petir. Makanlah yang banyak."]},
	{"id": "jiwa", "title": "Bayi di Balik Kelopak Mata", "desc": "Racik Pil Jiwa Baru lalu terobos ke Jiwa Baru Lahir.", "type": "stage", "what": "", "goal": 15, "npc": "tetua",
		"reward": {"stone": 1200, "p_heal": 5, "p_qi": 5, "xp": 3000},
		"say": {
			"tetua": ["Saat jiwamu lahir, ia akan menangis. Jangan malu. Punyaku menangis dua hari."],
			"alkemis": ["Pil Jiwa Baru butuh Sisik Naga. Ular Air Pasang menjatuhkannya kadang-kadang. Jala juga menjual, si perampok itu."],
			"pedagang": ["Sisik Naga asli, bersertifikat! Sertifikatnya kutulis sendiri."],
			"kitab": ["Dari catatan sekte: hanya Guru Tirta yang pernah sampai ke sini. Kau akan jadi baris kedua di halaman yang sangat kosong."]},
		"done": ["Dua pasang mata menatapku dari satu wajah. Selamat, Nak. Kau sudah melampauiku.",
			"Pasang purnama tiba sebentar lagi. Kalau Arus Purba mengamuk malam itu, tak ada lagi yang bisa diselamatkan.",
			"Jala punya rencana untuk pedangmu. Dia bilang butuh hati batu dari Golem Penjaga di lereng tinggi. Dan untuk sekali ini, dia tidak menyebut harga. Aku jadi khawatir."]},
	{"id": "golem", "title": "Hati Batu", "desc": "Kalahkan 6 Golem Penjaga di lereng berbatu.", "type": "kill", "what": "golem", "goal": 6, "npc": "pedagang",
		"reward": {"stone": 1200, "ore": 12, "core": 4, "xp": 3800},
		"say": {
			"tetua": ["Golem itu dibuat pendiri sekte untuk menjaga gunung. Mereka lupa cara berhenti. Bantu mereka beristirahat."],
			"alkemis": ["Mereka lambat. Kau tidak. Itu saja strateginya."],
			"pedagang": ["Enam hati batu. Gratis, sungguh! Anggap saja ongkos cacing yang dulu kujual kemahalan pada gurumu."],
			"kitab": ["Pukulan golem mengguncang tanah. Kalau tanah bergetar, kau sudah terlambat satu langkah."]},
		"done": ["Sini, biar kutempelkan di gagangnya. Nah! Pedang ini sekarang bisa memotong ombak, bukan cuma ikan.",
			"Ingat pedang tumpul Guru Tirta? Sekarang aku paham. Dia memang tidak pernah berniat melukai.",
			"Naga itu menunggu di teluknya. Petir merambat di air, jadi bertarunglah dari darat, dari es, atau dari udara. Dan... pulanglah. Aku benci kehilangan pelanggan."]},
	{"id": "naga", "title": "Arus Purba", "desc": "Patahkan amarah Naga Banjir di sarangnya dan buka segel Guru Tirta.", "type": "kill", "what": "naga", "goal": 1, "npc": "tetua",
		"reward": {"stone": 3000, "scale": 6, "core": 6, "xp": 6000},
		"say": {
			"tetua": ["Namanya dulu Belang. Kalau ada kesempatan, panggil dia begitu."],
			"alkemis": ["Salepnya ada di gagang pedangmu. Setiap tebasanmu juga obat. Itu ideku. Aku memang hebat."],
			"pedagang": ["Kalau airnya naik, aku di atas pohon bersama perahuku."],
			"kitab": ["Dinding Bumi menahan ombaknya. Es membuatkanmu pijakan. Petirmu melukainya, dan petirnya melukaimu. Semua yang kuajarkan, untuk malam ini."]},
		"done": ["Lautnya... diam. Aku sudah lupa seperti apa bunyinya laut yang diam.",
			"Kau membukanya, bukan? Aku melihat cahaya kecil terbang melewati atap. Dia mampir sebentar di bangku ini. Bangkunya masih basah, dasar tidak sopan.",
			"Dan lihat kolamnya. Ada ikan mas baru. Belang di sirip kiri.",
			"Tirta meninggalkan sesuatu di perpustakaan. Wira menangis sejak tadi dan tidak mau bilang kenapa."]},
	{"id": "surat", "title": "Halaman Terakhir", "desc": "Temui Wira di dekat perpustakaan.", "type": "talk", "what": "", "goal": 1, "npc": "kitab",
		"reward": {"stone": 500, "herb": 10, "p_qi": 5, "xp": 5000},
		"say": {
			"tetua": ["Pergilah ke Wira. Biar aku duduk di sini sebentar. Berdua."],
			"alkemis": ["Dia mampir juga ke kualiku. Mencicipi sup, lalu bilang kurang garam. Tujuh bulan, dan itu kalimat pertamanya."],
			"pedagang": ["Ikan itu melihatku dan langsung minta cacing. Beberapa hal tidak berubah."]},
		"done": ["Aku tidak menangis. Ini... kelembapan perpustakaan.",
			"Buku hariannya menulis sendiri. Satu halaman, tadi pagi, tintanya masih basah: 'Murid yang belum pernah kutemui, terima kasih sudah menjemputku.'",
			"'Belang gagal naik karena aku membiarkannya mendaki sendirian. Kau jangan. Di bawah ini resep terakhirku, Pil Pelepas Raga. Naiklah, lalu tengoklah ke bawah sesekali.'",
			"Sembilan petir. Kami berempat akan menonton dari beranda. Nyai Sekar sudah menyiapkan camilan."]},
	{"id": "dewa", "title": "Sembilan Ketukan Langit", "desc": "Racik Pil Pelepas Raga lalu terobos ke Transformasi Dewa.", "type": "stage", "what": "", "goal": 18, "npc": "tetua",
		"reward": {"stone": 5000},
		"say": {
			"tetua": ["Tidak perlu tergesa. Langit sudah di sana sejak lama."],
			"alkemis": ["Resep Tirta. Rakus bahan, seperti orangnya. Kalau Sisik Naga kurang, cari di Ular Air Pasang."],
			"pedagang": ["Diskon khusus calon dewa: nol persen. Tapi kuberikan dengan hormat."],
			"kitab": ["Sudah kusiapkan halaman kosong untukmu. Seluruhnya."]},
		"done": ["Jadi begini rupanya. Kukira akan lebih menyilaukan. Kau tetap kau, hanya hujan sekarang minta izin dulu sebelum turun di bahumu.",
			"Kemarin dua anak mengetuk gerbang. Mereka dengar ada sekte yang lautnya tenang. Tujuh murid sekarang. Aku harus membeli bangku.",
			"Kau boleh pergi ke mana saja. Tapi besok pagi, kalau sempat... seseorang harus mengajari mereka duduk diam."]},
]

## Ucapan setelah cerita tamat.
const EPILOGUE := {
	"tetua": ["Anak-anak itu bertanya apakah kau sungguh menunggangi petir. Kujawab: hanya sembilan kali."],
	"alkemis": ["Dewa pun butuh pil. Taruh bahannya di situ. Bukan di situ."],
	"pedagang": ["Papan baru: 'Penempa Pedang Dewa'. Harganya ikut naik, tentu saja."],
	"kitab": ["Bab terakhir selesai. Lalu kutambah satu halaman kosong. Siapa tahu."],
}
