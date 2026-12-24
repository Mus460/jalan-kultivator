extends RefCounted
## Bab 8: Langit yang Dijahit. Format: CERITA.md.
const JUDUL := "Langit yang Dijahit"
## Titipan Su Moli untuk kakaknya. Bisa disampaikan waktu meracik, atau sesudah pulang bila pilnya diracik tanpa mengobrol.
const PESAN_SEKAR := [{"w": "kau", "t": "Su Moli titip pesan. Pil buatanmu dulu tidak salah. Dia gagal karena menoleh ke Mo Chen dan tidak mau pergi. Jadi itu bukan salahmu."}, "...", {"w": "", "t": "Madam Su meletakkan sendoknya. Tangannya mulai menghitung kelopak di meja, lalu berhenti di tengah. Biasanya dia mengulang dari awal. Kali ini tidak."}, "Dasar anak bodoh. Lagi disambar petir malah menoleh ke pacarnya. Memang begitu anaknya. ...Terima kasih ya, sudah menyampaikan.", {"set": "sekar_tahu"}]
## Pamitan Mo Chen dan Su Moli, sama untuk kedua jalan damai.
const PAMIT := [
	{"w": "melati", "t": "Mo Chen, kamu kurus sekali. Kamu lupa makan, ya?"},
	{"musik": "romansa"},
	{"w": "", "t": "Kelopak-kelopak putih berkumpul membentuk sosok Su Moli. Dia berjongkok di depan Mo Chen dan merapikan kerah jubahnya, seperti yang dulu sering dia lakukan."},
	{"w": "arga", "t": "Setiap pagi aku menyeduh dua cangkir teh, satu untukmu. Tapi aku tidak pernah tahu kamu suka yang encer atau yang pahit. Dulu aku belum sempat bertanya."},
	{"w": "melati", "t": "Aku suka yang encer, seperti buatan Master Ruan. Maaf ya, teh buatanmu terlalu pahit."},
	{"w": "", "t": "Mo Chen tertawa. Suaranya serak, karena sudah tiga puluh tahun dia tidak tertawa. Lalu pelan-pelan dia membuka genggamannya."},
	{"w": "melati", "t": "Nah, bisa, kan? Terima kasih, ya. ...Kamu pulangnya pelan-pelan saja. Tidak usah buru-buru menyusulku."}]
const QUESTS := [
	{"id": "naik", "title": "Lebih Tinggi dari Hujan", "desc": "Cari Mo Chen di Fallen Sky City. Hampiri Cloud Boat di Morning Dew Isle, tekan [interact], lalu pilih Fallen Sky City.", "type": "go", "what": "langit", "npc": "", "peta": "langit",
		"reward": {"stone": 2000, "p_heal": 5, "xp": 24000},
		"say": {
			"alkemis": ["Kalau kamu ketemu adikku di sana... bilang kakaknya masih menghitung kelopak setiap hari. Masih mencari di mana salahnya pil itu."],
			"pedagang": ["Aku ini takut ketinggian, Bos. Jadi nanti aku nggak mau lihat ke bawah, nggak mau lihat ke atas. Aku mau lihat paku di lantai perahu saja."],
			"kitab": ["Aku sudah menyiapkan halaman buat menulis perjalananmu ini. Halaman terakhir di bukuku. Eh, aku nggak suka kata 'terakhir'. Pokoknya kamu harus pulang, ya!"],
			"wei": ["Dari atas nanti, coba kamu lihat ke timur. Rumahku di sana, dekat pantai. Barangkali kelihatan. Barangkali masih ada."]},
		"done": [
			{"w": "", "t": "Di atas awan hujan ternyata selalu pagi. Pulau-pulau batu mengapung di laut awan. Di langit paling atas ada Heaven's Scar, robekan panjang yang berdenyut pelan seperti napas orang tidur."},
			{"w": "melati", "t": "Hati-hati, ada satu anak tangga yang longgar. Aku selalu lupa memberi tahu tamu."},
			{"w": "", "t": "Kamu mencari asal suara itu, tapi tidak ada siapa-siapa. Hanya ada kelopak bunga putih yang berjatuhan, padahal di sini tidak ada pohon."},
			{"w": "melati", "t": "Aku Su Moli, atau lebih tepatnya gema dari dia. Jiwaku masih ditahan Mo Chen di robekan itu. Kamu datang untuk menghentikannya, ya? Syukurlah. Sudah dua puluh sembilan tahun aku minta dilepaskan, tapi dia tidak mau."},
			{"w": "melati", "t": "Robekan itu tetap terbuka karena ditahan Heaven Thread, benang yang dipintal Void Shade dari nadi bumi. Tolong rebut enam helai, lalu temui aku di taman sebelah timur. Dulu aku suka duduk di sana."}, {"set": "kenal_melati"}]},
	{"id": "benang", "title": "Benang dari Nadi", "desc": "Kalahkan Void Shade, bayangan rapuh yang melempar cahaya di padang dan taman Fallen Sky City, sampai dapat 6 Heaven Thread. Lalu bawa ke Su Moli di taman timur.", "type": "collect", "what": "benang", "goal": 6, "npc": "melati", "peta": "langit",
		"reward": {"stone": 2500, "p_qi": 6, "xp": 34000},
		"say": {"melati": ["Void Shade itu terbentuk dari rasa rindu orang-orang yang ditinggal mati. Kasihan, sebenarnya. Tapi mereka tetap akan menyerangmu, jadi jangan ragu menebasnya."]},
		"done": [
			"Pas enam. Yang lima ini dari pulau-pulau di bawah. Yang bau garam dari Lantern Harbor, yang masih dingin ini dari Nine Snows Peak. Simpan dulu, ya. Nanti kita pakai untuk menjahit langit.",
			"Oh ya, boleh aku tanya kabar kakakku?",
			{"pilih": [
				{"t": "Dia masih menghitung kelopak. Dia merasa pilnya yang salah.", "isi": ["Ya ampun, Kak... Pilnya tidak salah, kok. Aku yang ragu waktu petir kesembilan. Aku menoleh ke bawah, melihat Mo Chen, lalu tidak jadi ingin pergi. Itu sebabnya aku gagal. Tolong sampaikan padanya, ya."]},
				{"t": "Tiga puluh tahun dia memperbaiki resep pilmu. Sekarang resepnya diberikan padaku.", "isi": ["Berarti akhirnya dia berhasil, ya. Tolong bilang padanya, dulu itu bukan salah pilnya. Waktu petir kesembilan aku menoleh ke bawah, melihat Mo Chen, lalu tidak jadi ingin pergi. Itu sebabnya aku gagal."]}]},
			{"set": "pesan_melati"},
			{"w": "", "t": "Helai keenam bergerak di telapak tanganmu. Ujungnya terangkat sendiri dan menunjuk ke timur, seperti ada yang menarik dari jauh sekali."},
			"Yang satu ini lain. Aku belum pernah melihat benang yang arahnya ke sana. Coba kamu bawa ke tepi timur kota, terus lihat ujungnya sampai di mana."]},
	{"id": "titik_api", "title": "Satu Titik Api", "desc": "Ikuti arah benang keenam ke tepi timur Fallen Sky City, tempat batu kota berakhir dan Storm Wall terlihat dari atas. Lihat tandanya di peta ([map]) atau tekan [jalan].", "type": "tempat", "what": "tepi_timur", "npc": "", "peta": "langit",
		"reward": {"stone": 1500, "p_qi": 4, "xp": 14000},
		"say": {"melati": ["Tepi timurnya ada di ujung sana, lewat jembatan batu. Berdirinya jangan terlalu pinggir, ya. Di sini anginnya suka mendorong orang."]},
		"done": [
			{"gambar": "cg_titik_api"},
			{"w": "", "t": "Dari bawah, Storm Wall selalu terlihat setinggi langit. Dari sini kamu bisa melihat ke baliknya. Ada daratan di sana, luas sekali, sampai ujungnya tidak kelihatan."},
			{"w": "", "t": "Di bawah sana masih malam, dan daratan itu gelap. Tidak ada lampu kota yang kamu kenal, tidak ada mercusuar. Hanya ada satu titik api, kecil sekali, di puncak sebuah gunung."},
			{"w": "melati", "t": "Api itu sudah ada sejak aku di sini. Tiap malam menyala, tidak pernah absen. Kalau hujan badai pun dia cuma mengecil sebentar, lalu besar lagi. Pasti ada orang yang menjaganya."},
			{"pilih": [
				{"t": "Dia menunggu siapa, ya?", "isi": [{"w": "melati", "t": "Aku juga sering bertanya begitu. Orang tidak menyalakan api setiap malam kalau tidak berharap ada yang datang."}]},
				{"t": "Granny Wei harus tahu, daratannya masih ada.", "isi": [{"w": "melati", "t": "Ceritakan padanya, ya. Bilang masih ada yang menyala. Kadang satu lampu saja sudah cukup buat orang yang ingin pulang."}]}]},
			{"w": "", "t": "Benang keenam menegang ke arah daratan itu, lalu putus di tengah badai. Ujung satunya tidak pernah sampai ke tangan siapa pun."},
			{"w": "melati", "t": "Aku mengerti sekarang. Nadi di pulau kalian sudah pulih, jadi Mo Chen mencoba menarik nadi dari seberang. Terlalu jauh, dan benangnya kamu rebut. Berarti dia sudah tidak punya nadi lagi untuk menahan robekan itu."},
			{"gambar": ""}, {"efek": "kilat"},
			{"w": "", "t": "Cahaya putih menyala di sisi lain kota. Kelopak di sekitarmu mendadak berhenti jatuh."},
			{"w": "melati", "t": "Itu dari Jembatan Patah. Dia bicara dengan seseorang, dan aku kenal nadanya. Mo Chen menemukan pengganti nadi. Bukan benda... orang. Orang yang kamu sayangi. Cepat ke sana!", "r": "kaget"}]},
	{"id": "jembatan", "title": "Jembatan Patah", "desc": "Mo Chen akan menjadikan orang yang kamu sayangi sebagai jangkar robekan langit. Kejar dia ke Jembatan Patah di barat laut kota. Tekan [jalan] untuk diantar otomatis.", "type": "tempat", "what": "jembatan_patah", "npc": "", "peta": "langit",
		"reward": {"stone": 2000, "xp": 30000},
		"say": {"melati": ["Jembatannya di barat laut. Kalau takut ketinggian, jangan lihat ke bawah. Lari saja terus, nanti aku yang lihatkan jalannya."]},
		"done": [
			{"gambar": "cg_jembatan"}, {"musik": "duka"},
			{"w": "arga", "t": "Kamu datang lebih cepat dari perkiraanku. Duduklah dulu, tehnya masih hangat."},
			{"w": "arga", "t": "Supaya robekan itu tetap terbuka, aku butuh satu jangkar lagi. Nadinya sudah habis, jadi harus orang yang rela tinggal di sini selamanya. Aku tidak memaksa siapa-siapa. Aku hanya bertanya, dan ada yang bersedia."},
			{"jika": "pasangan:laras", "isi": [
				{"w": "laras", "t": "Dia bilang, kalau aku jadi jangkar, dia nggak akan sentuh nadi mana pun lagi. Pulaumu selamat, laut Old Man Zhong balik, Lantern Harbor juga. Satu orang ditukar semua itu, kan untung banget. Masa kutolak?", "r": "sedih"},
				{"w": "", "t": "Selendang merahnya sudah setengah tembus pandang. Tubuh Hong Ling mulai menghilang."}]},
			{"jika": "pasangan:bayu", "isi": [
				{"w": "bayu", "t": "Tidak ada yang menyuruhku, aku ingin kamu tahu itu. Ini keputusanku sendiri. Kalau aku tinggal di sini, semua orang selamat. Aku juga tidak suka kesimpulannya, tapi sudah kuhitung berkali-kali dan hasilnya tetap sama.", "r": "sedih"},
				{"w": "", "t": "Sarung tangannya sudah dilepas dan dilipat rapi di atas batu. Dulu dia melakukan itu sebelum menggenggam tanganmu. Kali ini dia melakukannya untuk berpamitan."}]},
			{"jika": "pasangan:kirana", "isi": [
				{"w": "kirana", "t": "Umurku kan memang tinggal beberapa bulan. Kalau yang sedikit itu bisa menyelamatkan semua orang, bukankah lebih berguna? Aku sudah menghitungnya berkali-kali pakai jari. Sekarang jariku sudah tidak beku.", "r": "sedih"},
				{"w": "", "t": "Pita merah di rambutnya mulai melayang, persis seperti waktu pertama kali kamu melihatnya di dalam es."}]},
			{"jika": "!pasangan", "isi": [
				{"w": "kitab", "t": "Aku kan ketuanya. Kalau harus ada yang tinggal, ya ketuanya, dong. Itu ada di peraturan sekte. Anu... peraturannya memang baru kutulis tadi, di perahu."},
				{"w": "", "t": "Wen Yu berdiri di tengah formasi dengan jubah kebesaran. Badannya gemetar dari kepala sampai kaki, tapi dia tidak lari."}]},
			{"pilih": [
				{"t": "Tidak! Aku tidak mau menukar siapa pun.", "isi": [{"w": "arga", "t": "Dulu, waktu kehilangan Su Moli, aku juga bilang begitu. Sama persis."}]},
				{"t": "Mengorbankan orang begini bukan cinta. Kamu cuma mengulang kesalahanmu.", "set": "paham_arga", "isi": [{"w": "", "t": "Mo Chen tidak menjawab. Cangkir di tangannya berdenting kena tatakan. Untuk pertama kalinya, tangannya gemetar."}]},
				{"t": "Kalau begitu, aku ikut tinggal di sini.", "set": "ikut_tinggal", "isi": [{"w": "arga", "t": "...Jangan. Jangan bilang begitu di depan orang yang menyayangimu. Dia akan mengingat kalimat itu seumur hidupnya. Aku tahu rasanya."}]}]},
			{"w": "", "t": "Kamu masuk ke formasi dan menarik tangannya keluar. Cahaya formasi membakar kulitmu, tapi kamu tidak mau melepaskannya. Tangan itu balas menggenggammu erat-erat."},
			{"efek": "kilat"},
			{"jika": "pasangan:laras", "isi": [{"w": "laras", "t": "Padahal baru kali ini aku mau berbuat baik, malah kamu gagalkan. ...Makasih, ya. Sebenarnya aku takut banget.", "r": "sedih"}]},
			{"jika": "pasangan:bayu", "isi": [{"w": "bayu", "t": "Hitunganku ternyata salah. Aku lupa menghitung bagaimana perasaanmu kalau aku pergi. Maafkan aku.", "r": "sedih"}]},
			{"jika": "pasangan:kirana", "isi": [{"w": "kirana", "t": "Tanganmu terbakar! Pasti sakit, kan? Kenapa tidak kamu lepas saja? ...Oh. Karena kamu tidak mau kehilangan aku, ya?", "r": "sedih"}]},
			{"jika": "!pasangan", "isi": [{"w": "kitab", "t": "Anu... peraturannya nanti kuubah, deh. Terima kasih sudah menarikku. Aku takut sekali tadi.", "r": "sedih"}]},
			{"gambar": ""}, {"musik": ""},
			{"w": "arga", "t": "Baiklah. Kalau begitu, aku saja yang jadi jangkarnya. Seharusnya memang aku, sejak dulu. Kalau mau mencegahku, datanglah ke Heaven's Scar, dan jangan setengah-setengah."},
			{"w": "melati", "t": "Jangan sampai dia jadi jangkar! Nanti aku dan dia terjebak di sana selamanya. Dengan kekuatanmu sekarang, kamu belum bisa mengalahkannya. Pulanglah ke kakakku, minum pilnya, naikkan ranahmu sekali lagi, lalu jemput kami."}]},
	{"id": "abadi", "title": "Last Dawn Pill", "desc": "Pulang naik Cloud Boat, lalu racik Last Dawn Pill di Madam Su ([interact]). Isi Cultivation sampai penuh dengan bermeditasi ([meditate]), terobos ke Earth Immortal ([breakthrough]), dan kembali ke Su Moli di Fallen Sky City.", "type": "stage", "what": "", "goal": 24, "npc": "melati", "peta": "embun", "lapor": "langit",
		"reward": {"stone": 5000, "p_heal": 8, "p_qi": 8, "xp": 30000},
		"say": {
			"alkemis": [{"jika": "pesan_melati & !sekar_tahu", "isi": PESAN_SEKAR, "lain": ["Bahannya taruh saja di meja, nggak usah dihitung lagi. Aku percaya sama kamu."]}],
			"pedagang": ["Aku sempat bikin bangku besi buat beranda, Bos, biar nggak gampang basah. Tapi akhirnya kusimpan di gudang. Rasanya lebih benar kalau yang di situ tetap bangku basahnya Ruan."],
			"kitab": ["Kamu mau disambar sembilan petir lagi? Kami semua bakal menonton dan mendoakan. Bangkunya sudah kami lap, lho. Percuma sih, sebentar juga basah lagi."],
			"wei": ["Ada api di puncak gunung? Tiap malam? ...Berarti di sana masih ada orang yang keras kepala. Bagus. Kukira tinggal aku."],
			"fangyu": ["Kak, kalau petirnya turun, aku boleh pegang tali? Nggak tahu buat apa. Kalau pegang tali aku lebih tenang."],
			"qiaoqiao": ["Kalau kamu gagal, aku sedih. Kalau kamu berhasil, aku lega. Aku tidak tahu kenapa harus kubilang, tapi kata Fang Yu harus."],
			"melati": ["Aku tunggu di taman, tidak usah buru-buru. Di sini kan selalu pagi."]},
		"done": [
			"Kamu berhasil! Selamat, ya. Dulu aku gagal di petir kesembilan, jadi aku tahu betul seberat apa rasanya.",
			{"jika": "sekar_tahu", "isi": [{"w": "kau", "t": "Pesanmu sudah kusampaikan. Kakakmu bilang kamu anak bodoh. Habis itu dia bilang terima kasih."}, "...Itu memang kakakku. Berarti dia sudah tidak menghitung kelopak lagi, ya."]},
			"Dulu aku ingin naik ke langit supaya bisa melihat semuanya dari atas. Ternyata yang paling ingin kulihat malah ada di bawah. Mo Chen, sedang menuang teh.",
			"Sekarang dia menunggumu di depan Heaven's Scar. Tolong jangan melawannya karena benci, ya. Hentikan dia karena kamu kasihan padanya.",
			"Oh ya, kalau masih ada titipanku yang belum sempat kamu kerjakan, selesaikan dulu sebelum ke sana. Begitu Mo Chen melepasku, aku sudah tidak ada di taman ini lagi."]},
	{"id": "arga", "title": "Teh untuk Dua Orang", "desc": "Hadapi Mo Chen di depan Heaven's Scar, robekan langit di Fallen Sky City. Tekan [jalan] untuk ke sana. Hindari serangannya dengan [dash], dan minum pil dengan [heal].", "type": "kill", "what": "arga", "goal": 1, "npc": "", "peta": "langit",
		"reward": {"stone": 8000, "core": 12, "xp": 40000},
		"say": {"melati": ["Aku ada di setiap kelopak yang jatuh. Kalau kamu lelah waktu melawannya, lihat ke atas. Aku menemanimu."]},
		"done": [
			{"gambar": "cg_luka"}, {"musik": "duka"},
			{"w": "", "t": "Pedang Mo Chen jatuh. Dia ikut terduduk, seperti orang yang baru sadar betapa lelahnya dia selama ini."},
			{"w": "arga", "t": "Waktu itu Master Ruan membukakan gerbang untukku. Di luar hujan, dan dia menyuruhku masuk. Aku ingin sekali masuk, tapi yang terpikir olehku cuma sepatuku kotor. Jadi aku pergi."},
			{"w": "kau", "t": "Dia titip pesan. Katanya pintunya masih terbuka, dan kamu mungkin harus disuruh dua kali."},
			{"w": "", "t": "Mo Chen menunduk. Lama sekali tidak ada yang bicara."},
			{"jika": "paham_arga", "isi": [{"w": "arga", "t": "Di jembatan kamu bilang aku cuma mengulang kesalahanku. Aku marah waktu itu. Sekarang aku tahu kenapa aku marah."}]},
			{"jika": "ikut_tinggal", "isi": [{"w": "arga", "t": "Di jembatan kamu bilang mau ikut tinggal. Dulu aku juga berpikir begitu, dan tidak ada yang menarikku pulang. Jangan pernah ulangi kalimat itu."}]},
			{"w": "arga", "t": "Kalau Su Moli kulepas, aku kehilangan dia. Kalau tidak, semua orang kehilangan segalanya. Dari tahun pertama aku sudah tahu harus bagaimana. Aku hanya tidak sanggup melakukannya."},
			{"pilih": [
				{"t": "Kita lepaskan dia bersama-sama. Aku pegang tanganmu.", "set": "akhir_damai", "isi": [
					{"w": "arga", "t": "...Setelah semua yang kulakukan, kamu masih mau menolongku?"},
					{"w": "", "t": "Kamu tidak menjawab. Kamu cuma mengulurkan tangan yang masih merah bekas formasi di jembatan. Mo Chen melihat luka itu, lalu menggenggamnya hati-hati."},
					{"jika": "akhir_damai", "isi": PAMIT}]},
				{"t": "(Duduk di sebelahnya.) Aku temani. Lepaskan kalau kamu sudah siap.", "set": "akhir_damai", "isi": [
					{"w": "", "t": "Kamu duduk di sebelahnya, seperti dulu kamu duduk di sebelah Elder Ruan. Tidak ada yang kamu lakukan selain itu. Teh di antara kalian pelan-pelan jadi dingin."},
					{"w": "arga", "t": "Tiga puluh tahun semua orang menyuruhku berhenti. Baru kamu yang mau menunggu."},
					{"w": "arga", "t": "Su Moli. Kemarilah sebentar. Aku mau pamit dengan benar."},
					{"jika": "akhir_damai", "isi": PAMIT}]},
				{"t": "Sudah cukup, Mo Chen. Biar aku yang melepaskannya.", "set": "akhir_pedang", "isi": [
					{"w": "arga", "t": "Terima kasih. Kalau harus dengan tanganku sendiri, aku tidak akan pernah sanggup."},
					{"w": "", "t": "Kamu menebas benang yang terakhir. Cahaya jiwa Su Moli berhenti sebentar di dekat Mo Chen, lalu terbang pergi dengan tenang."},
					{"w": "arga", "t": "Aku tidak sempat bertanya dia suka teh yang encer atau yang pahit. ...Sudahlah. Kutanyakan nanti saja, kalau bertemu."},
					{"w": "", "t": "Mo Chen memejamkan mata. Angin berembus, dan tubuhnya ikut hilang bersama angin itu. Yang tertinggal hanya dua cangkir teh, dan keduanya sudah kosong."}]}]},
			{"w": "", "t": "Kamu mengeluarkan enam helai Heaven Thread dan mulai menjahit langit. Ternyata caranya sama seperti menjahit baju: mulai dari ujung, jangan ditarik terlalu kencang, dan sembunyikan simpulnya."},
			{"gambar": ""}, {"musik": ""}, {"efek": "kilat"},
			{"w": "", "t": "Di bawah sana, nadi-nadi berdenyut lagi. Di gurun, Old Man Zhong berteriak kegirangan karena lautnya kembali. Di Lantern Harbor, lentera dipadamkan satu per satu, karena semua arwah pelaut sudah bisa pulang."},
			{"w": "", "t": "Di timur, kilat Storm Wall padam untuk pertama kalinya dalam empat ratus tahun. Badainya belum hilang, tapi sudah setipis tirai."},
			{"jika": "pasangan:kirana", "isi": [{"w": "kirana", "t": "Jantungku! Jantungku berdetak sendiri! Coba dengar! ...Berarti aku tidak akan mati beberapa bulan lagi? Aku masih punya besok, dan besoknya lagi? Banyak sekali! Biasanya orang pakai untuk apa?", "r": "senyum"}],
				"lain": [{"w": "", "t": "Dew Mirror di sakumu berembun. Di permukaannya muncul tulisan jari Bai Xue, terbalik karena ditulis dari sisi lain: 'JANTUNGKU SUDAH BERDETAK SENDIRI! AKU LAGI MASAK SUP!'"}]},
			{"w": "", "t": "Lalu sebuah pintu terbuka di langit, kali ini tanpa petir. Di baliknya ada tempat tinggal para abadi. Kalau mau, kamu boleh masuk dan tinggal di sana."},
			{"pilih": [
				{"t": "Terima kasih, tapi aku ditunggu di rumah.", "set": "pilih_pulang", "isi": [{"w": "", "t": "Pintu itu menutup pelan, tapi tidak dikunci. Kapan-kapan kamu masih boleh datang."}]},
				{"t": "Aku mengintip sebentar, habis itu pulang.", "set": "pilih_intip", "isi": [{"w": "", "t": "Kamu melongok ke dalam. Tempatnya bersih dan luas, tapi tidak ada satu pun bangku untuk duduk mengobrol. Kamu memilih pulang."}]}]}]},
	{"id": "pagi_lagi", "title": "Pagi di Morning Dew Sect", "desc": "Langit sudah dijahit. Pulanglah naik Cloud Boat ke Morning Dew Isle, lalu temui Wen Yu di dekat perpustakaan ([interact]).", "type": "talk", "npc": "kitab", "peta": "embun",
		"reward": {"stone": 10000},
		"say": {
			"alkemis": ["Akhirnya pulang juga! Kurus begitu, kamu nggak makan, ya? Sini, duduk. Jangan di situ. ...Ah, sudahlah, duduk di mana saja boleh. Yang penting kamu pulang.", {"jika": "pesan_melati & !sekar_tahu", "isi": PESAN_SEKAR}],
			"pedagang": ["Aku pasang papan baru, Bos: 'Penempa Heaven-Mending Sword'. Harganya nggak kunaikkan, lho. Aneh, ya? Jangan-jangan aku lagi sakit."],
			"wei": ["Kilat di timur sudah padam. Dari pagi aku duduk di dermaga cuma buat melihat itu. Celanaku basah, tapi biar saja."],
			"fangyu": ["Kakak pulang! Kapalnya Granny Wei sudah kutambal semua! Kalau badainya habis, aku mau ikut berlayar. Tapi... pinggir-pinggir saja, ya."],
			"qiaoqiao": ["Kamu masih utuh. Bagus. Aku sudah telanjur membuat boneka untuk berjaga-jaga. Sekarang jadi mainan anak-anak."],
			"melati": ["..."]},
		"done": [
			{"jam": 0.27}, {"gambar": "cg_akhir"},
			"Kamu terlambat! Eh, maksudku, selamat datang! Ada tiga murid baru, anak-anak dari kapal Granny Wei. Dari subuh sudah menunggumu. Yang satu telanjur menyentuh kuali Madam Su, jadi sekarang dia bersin asap terus.",
			{"w": "", "t": "Di pelataran, mereka duduk bersila dengan wajah serius, menahan kaki yang kesemutan. Fang Yu mencontohkan, lalu ikut kesemutan. Di kolam, seekor ikan mas belang muncul ke permukaan sebentar, lalu menyelam lagi."},
			{"jika": "akhir_damai", "isi": [{"w": "", "t": "Di depan pintu dapur ada sepasang sepatu yang dilepas rapi. Mo Chen, sekarang berjubah abu-abu, sedang belajar membuat teh encer. Tiap pagi dia menyeduh tiga cangkir: satu untuk bangku basah Elder Ruan, satu untuk makam Su Moli di bukit, satu lagi untuk siapa saja yang lewat."}],
				"lain": [{"w": "", "t": "Di bukit sekarang ada tiga makam berjajar: Elder Ruan, Su Moli, dan Mo Chen. Setiap pagi selalu ada teh hangat di sana. Kamu tidak pernah tahu siapa yang menaruhnya. Mungkin semua orang bergantian."}]},
			{"jika": "pasangan:laras", "isi": [{"w": "laras", "t": "Lentera di beranda ada dua puluh delapan. Udah kuhitung, lho. Kamu mau coba hitung juga?", "r": "senyum"}, {"w": "kau", "t": "Dua puluh sembilan."}, {"w": "laras", "t": "...Selisih satu, persis kayak hitungannya Ah Deng. Ya udah, dua puluh sembilan. Makasih, ya.", "r": "senyum"}]},
			{"jika": "pasangan:bayu", "isi": [{"w": "bayu", "t": "Aku punya lelucon baru. Apa persamaan aku dan pedangku? Pedangku pulang ke sarungnya, dan aku pulang ke rumah ini. Ke kamu.", "r": "senyum"}, {"w": "", "t": "Sebenarnya itu sama sekali tidak lucu, malah manis. Kamu tidak memberitahunya."}]},
			{"jika": "pasangan:kirana", "isi": [{"w": "kirana", "t": "Aku bikin daftar baru! Isinya hal-hal yang ingin kulakukan, sudah sampai nomor tiga ratus dua belas. Nomor satunya: bangun pagi dan ada kamu di sini. Berarti hari ini sudah tercapai, kan?", "r": "senyum"}]},
			{"jika": "!pasangan", "isi": [{"w": "", "t": "Seseorang sudah menyiapkan cangkirmu di beranda. Lalu ada yang menaruh kue, dan ada lagi yang duduk di sebelahmu cuma untuk mengobrol. Di rumah seramai ini, kamu tidak sempat merasa kesepian."}]},
			{"w": "", "t": "Bangku Elder Ruan masih basah, tapi kamu tetap duduk di situ. Seorang murid kecil mendekat, melihat bangkunya, lalu melihatmu dengan heran."},
			{"w": "murid", "t": "Master, kita mulai belajar dari mana?"},
			{"pilih": [
				{"t": "Dari yang paling susah: duduk diam.", "isi": [{"w": "murid", "t": "...Hah? Cuma duduk?"}, {"w": "kau", "t": "Iya, cuma duduk. Sini, di sebelahku. Bangkunya memang basah, tapi lama-lama kamu terbiasa, kok."}]},
				{"t": "Dari cara menyeduh teh.", "isi": [{"w": "murid", "t": "Tehnya yang encer atau yang pahit, Master?"}, {"w": "kau", "t": "Yang encer. Ada alasannya, tapi ceritanya panjang. Sini duduk, kuceritakan."}]}]},
			{"w": "", "t": "Hujan mulai turun, tapi berhenti dulu di atas kepalamu, seolah minta izin. Kamu mengangguk, dan hujan pun turun."},
			{"w": "", "t": "Malamnya, sebelum tidur, kamu memandang ke timur. Di balik badai yang tinggal setipis tirai, titik api itu masih menyala. Kecil, tapi sekarang bisa kamu lihat dari rumah."},
			{"gambar": ""}, {"set": "tamat"}]},
]
