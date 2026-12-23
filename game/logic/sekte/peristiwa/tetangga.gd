extends RefCounted
## Kejadian dengan sekte tetangga. Format: logic/sekte/peristiwa.gd.
const P := {
	"tol_jembatan": {"judul": "Tarif Baru Liu Sanqian", "jika": "sesudah:tetangga_baru & sekte:tetangga:willow:1", "di": "rumah", "siapa": "liusan", "sekali": true, "isi": [
		"Tetanggaku yang baik! Aku datang bawa kue dan daftar tarif baru jembatan. Kuenya gratis. Daftarnya, ya, dibaca dulu saja.",
		{"w": "", "t": "Di daftar itu ada tarif untuk pejalan kaki, gerobak, bebek, dan 'orang yang melamun di tengah jembatan'."},
		{"pilih": [
			{"t": "Bayar langganan setahun, biar tidak repot.", "uang": -100, "hubungan": {"willow": 10}, "isi": ["Langganan! Belum pernah ada yang mau langganan! Sebentar, aku harus duduk."]},
			{"t": "Aku cuma mau melamun gratis di jembatanmu.", "nama": 2, "hubungan": {"willow": 3}, "isi": ["Melamun gratis?! ...Sepuluh menit. Lewat dari itu dihitung merenung, dan merenung itu mahal."]},
			{"t": "Kalau begitu gerbangku juga pasang tarif.", "uang": 70, "hubungan": {"willow": -6}, "isi": ["Curang! Itu ideku! ...Berapa tarifnya? Eh, murah. Aku harus menurunkan punyaku.", {"w": "", "t": "Dia membayar untuk keluar dari gerbangmu, lalu membayar lagi karena kuenya ketinggalan."}]}]}]},

	"layangan_nyangkut": {"judul": "Layang-layang di Atap Aula", "jika": "sesudah:tetangga_baru & sekte:tetangga:redkite:1", "di": "rumah", "siapa": "fengbaobao", "jeda": 80, "isi": [
		{"w": "", "t": "Layang-layang merah sebesar gerobak tersangkut di atap aulamu. Lima belas menit kemudian pemiliknya muncul sambil berteriak, bahkan sebelum terlihat orangnya."},
		"JANGAN DISENTUH! Itu Baobao Nomor Sembilan! Dia sensitif!",
		{"pilih": [
			{"t": "Turunkan dengan hati-hati, kembalikan utuh.", "hubungan": {"redkite": 7}, "setia": -1, "isi": ["Tidak robek! Tidak robek sedikit pun! Kamu tetangga terbaik! Muridmu yang jatuh dari atap itu tidak apa-apa, kan?"]},
			{"t": "Kuterbangkan dulu sebentar, baru kukembalikan.", "setia": 5, "hubungan": {"redkite": -3}, "isi": [{"w": "", "t": "Sebentar itu jadi sore. Separuh sekte bergantian menarik talinya."}, "Itu giliranku! Ketua macam apa kamu ini?! ...Tarik ke kiri. Ke KIRI!"]},
			{"t": "Atapku rusak. Ganti dulu gentingnya.", "uang": 90, "hubungan": {"redkite": -5}, "isi": ["Genting?! Kamu tahu harga ekornya berapa?! ...Baik. BAIK. Ini uangnya. Bilang ke gentingmu dia kurang sopan."]}]}]},

	"bangau_menginap": {"judul": "Sembilan Bangau Minta Menginap", "jika": "sesudah:tiga_orang & sekte:tetangga:ninecrane:1", "di": "rumah", "siapa": "hebairong", "sekali": true, "isi": [
		{"w": "", "t": "Sembilan bangau mendarat di pelataranmu, disusul seorang kakek berjubah putih yang kehabisan napas."},
		"Maaf, maaf sekali, aduh, maaf. Rawa kami sedang dibersihkan. Boleh tidak mereka numpang tiga malam? Mereka sopan. Yang nomor empat kurang sopan.",
		{"pilih": [
			{"t": "Silakan. Kolam kami terbuka.", "barang": {"ikan": -20}, "hubungan": {"ninecrane": 12}, "isi": [{"w": "", "t": "Dalam tiga malam, ikanmu habis dan nomor empat mencuri topi Old Gu. He Bairong mengirim surat terima kasih setiap hari selama dua minggu."}]},
			{"t": "Boleh, tapi muridku ingin belajar terbang dari mereka.", "setia": 4, "hubungan": {"ninecrane": 4}, "resah": 1, "isi": ["Oh, tentu, tentu! Mereka guru yang baik! Nomor empat suka mematuk murid yang malas.", {"w": "", "t": "Tiga malam penuh jeritan. Warga desa di bawah mengira ada serangan."}]},
			{"t": "Maaf, Senior. Kami sendiri masih sempit.", "nama": 1, "setia": 1, "hubungan": {"ninecrane": -5}, "isi": ["Oh. Iya. Tentu. Maaf sudah merepotkan. Maaf.", {"w": "", "t": "Dia minta maaf sampai ke gerbang. Lalu minta maaf ke gerbangnya."}]}]}]},

	"lumpur_ou": {"judul": "Lumpur Granny Ou", "jika": "sesudah:tiga_orang & sekte:tetangga:mudlotus:1", "di": "rumah", "siapa": "ou", "sekali": true, "isi": [
		{"w": "", "t": "Seorang nenek berkaki telanjang masuk ke aula. Jejak lumpurnya memanjang dari gerbang sampai ke depan kursimu. Old Gu memejamkan mata."},
		"Ini, Cu, kubawakan lumpur. Dua gentong. Jangan lihat baunya. Ditaruh di sawah, padinya nanti gemuk-gemuk kayak cucuku.",
		{"pilih": [
			{"t": "Terima kasih, Nek. Langsung kami pakai.", "barang": {"beras": 35}, "setia": -3, "hubungan": {"mudlotus": 4}, "isi": ["Nah, pintar. Yang jijik biasanya kelaparan.", {"w": "", "t": "Panennya memang meledak. Baunya juga. Asrama yang dekat sawah kosong seminggu."}]},
			{"t": "Duduk dulu, Nek. Kubantu cuci kakinya.", "hubungan": {"mudlotus": 12}, "nama": -1, "isi": ["Lho, lho. Sudah lama tidak ada yang begini. Anakku saja menyuruhku lewat pintu belakang.", {"w": "", "t": "Dia bercerita sambil kakinya direndam air hangat. Seorang utusan yang kebetulan melihat pulang dan bercerita ketua Cloudrest jadi tukang cuci kaki."}]},
			{"t": "Tolong lain kali lewat pintu samping, Nek.", "nama": 2, "hubungan": {"mudlotus": -8}, "isi": ["Oh. Lantaimu bagus, ya. Iya, iya. Nenek paham.", {"w": "", "t": "Lantainya kinclong lagi dalam setengah jam. Gentong lumpurnya dia bawa pulang sendiri."}]}]}]},

	"peti_alang_alang": {"judul": "Peti Tanpa Nama", "jika": "sesudah:jual_pil & sekte:tetangga:blackreed:1", "di": "rumah", "siapa": "luheizi", "sekali": true, "isi": [
		{"w": "", "t": "Tengah malam, Lu Heizi dari Black Reed Sect sudah duduk di ruang kerjamu. Pintunya masih terkunci."},
		"Jangan kaget. Aku cuma perlu gudangmu semalam. Tiga peti, tidak ada yang tanya, kamu dapat bagian. Gampang, kan?",
		{"pilih": [
			{"t": "Semalam saja, dan aku tidak lihat apa-apa.", "uang": 220, "nanti": {"petugas_datang": 5}, "hubungan": {"blackreed": 5}, "isi": ["Aku suka orang yang rabun di waktu yang tepat."]},
			{"t": "Buka dulu petinya.", "hubungan": {"blackreed": -3}, "nama": 3, "beri": {"p_heal": 5}, "isi": [{"w": "", "t": "Isinya obat-obatan. Banyak. Untuk desa di rawa yang pajak obatnya dinaikkan tiga kali."}, "Puas? Sekarang aku kelihatan seperti orang baik. Reputasiku hancur. Nih, ambil beberapa, tutup mulutmu."]},
			{"t": "Keluar. Lewat pintu, kali ini.", "setia": 2, "hubungan": {"blackreed": -7}, "isi": ["Pintunya terkunci. ...Oh, iya. Aku yang mengunci."]}]}]},
	"petugas_datang": {"judul": "Petugas Bea Naik Gunung", "bobot": 0, "di": "rumah", "sekali": true, "genting": true, "isi": [
		"Dua belas petugas bea berdiri di gerbang. Pemimpinnya membawa surat perintah dan hidung yang berair karena udara gunung. Ada laporan soal tiga peti.",
		{"w": "gutao", "t": "Petinya sudah tidak ada. Tapi di lantai gudang ada bekas tiga kotak bersih di tengah debu. Aku belum sempat menyapunya."},
		{"pilih": [
			{"t": "Suguhi teh, lalu selipkan amplop.", "uang": -170, "isi": ["Pemimpinnya menghitung sebentar di balik lengan baju. \"Debunya merata,\" katanya. \"Sangat merata.\""]},
			{"t": "Akui saja, lalu bayar dendanya di depan umum.", "uang": -90, "nama": -4, "resah": -2, "isi": ["Kabarnya menyebar, tapi orang juga bilang: setidaknya dia mengaku. Petugas itu pulang bingung karena belum pernah ada yang mengaku."]},
			{"t": "Black Reed yang punya. Ini nama orangnya.", "nama": 1, "hubungan": {"blackreed": -25, "zhao": 5}, "isi": ["Lu Heizi lolos, tentu saja. Besok paginya, di atas mejamu ada satu batang alang-alang hitam. Pintunya masih terkunci."]}]}]},

	"kodok_diam": {"judul": "Utusan yang Tidak Bicara", "jika": "sesudah:tetangga_baru & sekte:tetangga:stonefrog:1", "di": "rumah", "sekali": true, "isi": [
		"Utusan Stone Frog Sect datang, duduk di aula, dan tidak bicara. Satu jam. Tiga jam. Di pangkuannya ada kodok batu. Kodoknya juga tidak bicara.",
		{"w": "xiaoman", "t": "Master, aku sudah nggak kuat. Itu orang masih hidup, kan? Boleh kutowel?"},
		{"pilih": [
			{"t": "Duduk di depannya, ikut diam.", "hubungan": {"stonefrog": 12}, "setia": -1, "isi": ["Sampai malam kalian saling diam. Menjelang subuh dia mengangguk sekali, menaruh sebuah batu di meja, lalu pulang. Old Gu bilang itu tadi negosiasi paling lancar yang pernah dia lihat. Pekerjaanmu hari itu menumpuk."]},
			{"t": "Maaf, ada yang bisa kami bantu?", "barang": {"batu": 30}, "hubungan": {"stonefrog": -2}, "isi": ["Dia menghela napas panjang, seperti orang yang kalah taruhan. \"Kami mau memberi batu,\" katanya. Batunya memang bagus. Tapi wajahnya kecewa."]},
			{"t": "Xiaoman, towel dia.", "setia": 4, "hubungan": {"stonefrog": -6}, "isi": [{"w": "xiaoman", "t": "Dingin! Master, dia dingin! ...Eh, dia senyum. Sedikit.", "r": "kaget"}, "Utusan itu berdiri, membungkuk kepada Xiaoman, dan pulang. Kodoknya sempat berkedip."]}]}]},

	"murid_azure": {"judul": "Tamu dari Azure Sword Palace", "jika": "sesudah:naik_kelas & sekte:tetangga:azure:1 & sekte:murid:10", "di": "rumah", "orang": true, "siapa": "jianwuchen", "sekali": true, "genting": true, "isi": [
		{"w": "", "t": "Jian Wuchen, ketua Azure Sword Palace, datang tanpa rombongan. Dia berdiri menonton muridmu berlatih selama sebatang dupa penuh."},
		"Pegangan pedangnya salah semua. Tapi mereka tertawa waktu jatuh. Di tempatku tidak ada yang tertawa. Aku ingin tahu mana yang lebih kuat.",
		{"pilih": [
			{"t": "{murid}, maju. Tunjukkan yang kamu bisa.", "orang": {"luka": 3, "setia": 8, "jasa": 12, "riwayat": "Bertahan sepuluh jurus melawan murid Jian Wuchen."}, "hubungan": {"azure": 6}, "isi": [{"w": "", "t": "{murid} kalah di jurus kesebelas, bangun, dan membungkuk sambil nyengir dengan bibir pecah."}, "Sepuluh jurus. Muridku yang menang tadi tidak tersenyum. Aku akan memikirkan itu di jalan pulang."]},
			{"t": "Tukar murid sebulan, bagaimana?", "setia": -2, "nama": 3, "hubungan": {"azure": 9}, "isi": ["Boleh. Muridku akan belajar tertawa. Aku belum tahu cara menilainya."]},
			{"t": "Di sini latihan bukan tontonan, Ketua Jian.", "setia": 5, "hubungan": {"azure": -5}, "isi": ["Benar. Aku yang tidak sopan.", {"w": "", "t": "Dia membungkuk dan pergi. Sejak hari itu murid-muridmu memegang pedang dengan benar, entah kenapa."}]}]}]},

	"biara_teratai": {"judul": "Permintaan Abbess Miaoyin", "jika": "sesudah:naik_kelas & sekte:tetangga:lotus:1", "di": "rumah", "siapa": "miaoyin", "jeda": 90, "isi": [
		"Ada demam di hilir Jade River. Biara kami merawat semua yang datang, dan yang datang sudah tiga kali lipat jumlah ranjang. Aku tidak pandai meminta. Jadi aku hanya memberitahu.",
		{"pilih": [
			{"t": "Bawa obat dari gudang kami.", "barang": {"herb": -30}, "hubungan": {"lotus": 9}, "nama": 2, "isi": ["Terima kasih. Kami menolak bayaran, jadi kami juga tidak tahu cara membayar. Namamu kami sebut waktu pagi. Itu saja yang kami punya."]},
			{"t": "Murid-muridku ikut merawat.", "setia": -2, "hubungan": {"lotus": 6}, "nama": 5, "isi": [{"w": "", "t": "Mereka pulang dua minggu kemudian, kurus, dan lebih pendiam. Yang biasanya mengeluh soal bubur tidak mengeluh lagi."}]},
			{"t": "Kalau demamnya sampai ke sini bagaimana? Tutup gerbang.", "setia": 2, "resah": 3, "hubungan": {"lotus": -6}, "isi": ["Kamu takut untuk orang-orangmu. Itu juga merawat, kurasa. Permisi."]}]}]},

	"tungku_huomei": {"judul": "Resep yang Meledak", "jika": "sesudah:naik_kelas & sekte:bangunan:alkimia:1 & sekte:tetangga:crimson:1", "di": "rumah", "siapa": "huomei", "sekali": true, "isi": [
		{"w": "", "t": "Alis Huo Mei tinggal satu. Dia berdiri di depan Alchemy Pavilion-mu dengan mata berbinar."},
		"Pinjam tungkumu sehari! Tungkuku yang bagus sedang, em, tersebar. Kalau berhasil, resepnya kita bagi. Kalau gagal, atapmu kuganti. Mungkin.",
		{"pilih": [
			{"t": "Silakan, tapi aku ikut di dalam.", "hubungan": {"crimson": 8}, "isi": [{"acak": [
				[3, [{"w": "", "t": "Asapnya merah, lalu emas, lalu wangi sekali. Huo Mei memelukmu, tungkunya, dan seorang murid yang kebetulan lewat.", "barang": {"p_latih": 1, "p_heal2": 1}}]],
				[2, [{"w": "", "t": "DUAR. Waktu asapnya hilang, kalian berdua hitam legam dan atapnya ada di kebun. \"Hampir!\" kata Huo Mei. \"Kamu lihat tadi? Hampir!\"", "uang": -140, "setia": 2}]]]}]},
			{"t": "Sewa tungku dibayar di muka.", "uang": 120, "hubungan": {"crimson": 2}, "setia": -3, "isi": ["Pintar! Orang yang percaya padaku biasanya tidak punya atap.", {"w": "", "t": "Ledakannya terjadi tengah malam. Tidak ada yang rusak selain tidur semua orang."}]},
			{"t": "Demi keselamatan kita semua, jangan.", "setia": 3, "hubungan": {"crimson": -5}, "isi": ["Huh. Semua yang aman itu membosankan. Alisku yang ini pun sudah bosan."]}]}]},

	"palu_tieshan": {"judul": "Pedang yang Dibuang", "jika": "sesudah:naik_kelas & sekte:bangunan:tempa:1 & sekte:tetangga:iron:1", "di": "rumah", "siapa": "tieshan", "sekali": true, "isi": [
		{"w": "", "t": "Tie Shan mengangkat satu pedang buatan bengkelmu, menekuknya dengan dua tangan, dan menaruhnya kembali. Sekarang bentuknya seperti gagang ember."},
		"Jelek. Panasnya terburu-buru. Yang membuat ini sedang memikirkan hal lain.",
		{"pilih": [
			{"t": "Ajari kami yang benar.", "barang": {"ore": -25}, "hubungan": {"iron": 8}, "setia": 1, "isi": ["Hm. Tiga hari. Yang menangis pulang.", {"w": "", "t": "Tidak ada yang pulang. Ada yang menangis, tapi sambil terus memalu, jadi Tie Shan pura-pura tidak lihat."}]},
			{"t": "Yang kamu tekuk itu harus kamu bayar.", "uang": 80, "hubungan": {"iron": 1}, "setia": -1, "isi": ["...Ya sudah. Kubayar.", {"w": "", "t": "Dia membayar penuh untuk pedang yang dia hina, lalu membawanya pulang sebagai gagang ember. Tukang tempamu mogok bicara dua hari."}]},
			{"t": "Yang membuatnya masih belajar. Jangan dihina.", "setia": 5, "hubungan": {"iron": -4}, "isi": ["Besi tidak peduli siapa yang masih belajar. ...Tapi bilang padanya, gagangnya bagus."]}]}]},

	"bulu_es": {"judul": "Surat yang Harus Dibaca Pelan", "jika": "sesudah:rumah_tangga & sekte:tetangga:frost:1 & sekte:tetangga:crimson:1", "di": "rumah", "sekali": true, "isi": [
		"Seekor burung putih menjatuhkan surat dari Frost Feather Palace. Tulisannya kecil sekali dan sangat sopan. Han Yuxi ingin tahu, dengan segala hormat, kenapa sektemu berteman dengan orang-orang Crimson Furnace yang berisik itu.",
		"Terlampir satu kristal es yang tidak mencair, dan satu lembar kertas kosong untuk jawaban. Pendek, mohon.",
		{"pilih": [
			{"t": "Tulis: 'Karena mereka hangat.'", "hubungan": {"crimson": 8, "frost": -5}, "nama": 1, "isi": ["Balasannya datang seminggu kemudian. Kertas kosong. Old Gu bilang, untuk ukuran Frost Feather, itu membanting pintu."]},
			{"t": "Tulis: 'Kami tidak memihak siapa pun.'", "hubungan": {"frost": 3, "crimson": -2}, "isi": ["Dua-duanya membaca surat itu. Dua-duanya merasa kamu lebih condong ke pihak lain sedikit."]},
			{"t": "Tulis: 'Berteman denganmu juga aku mau.'", "hubungan": {"frost": 8, "crimson": -4}, "nama": -1, "isi": ["Burung putih itu kembali membawa sehelai bulu. Menurut Constellation City, terakhir kali Han Yuxi mengirim bulu adalah sebelas tahun lalu. Menurut Huo Mei, kamu pengkhianat."]}]}]},

	"genderang_leiyin": {"judul": "Biara yang Terlalu Pagi", "jika": "sesudah:ke_zhaojing & sekte:tetangga:thunder:1", "di": "rumah", "siapa": "leiyin", "jeda": 100, "isi": [
		{"w": "", "t": "DUNG. Jam tiga pagi. Abbot Lei Yin berdiri di pelataranmu dengan genderang sebesar gerobak dan senyum sebesar genderangnya."},
		"SELAMAT PAGI! Kami keliling benua membagi semangat! Gratis! Boleh sampai matahari terbit?",
		{"pilih": [
			{"t": "Boleh. Sekalian latihan pagi!", "nama": 2, "setia": -4, "hubungan": {"thunder": 9}, "isi": ["BAGUS! LUTUT DITEKUK! ITU YANG TIDUR SAMBIL BERDIRI, AKU LIHAT!"]},
			{"t": "Boleh ikut memukul?", "setia": 3, "hubungan": {"thunder": 4}, "resah": 2, "isi": ["TENTU! Pukul seolah-olah kamu marah pada kasurmu!", {"w": "", "t": "Murid-muridmu ternyata punya banyak sekali yang ingin dipukul. Desa di kaki gunung ikut bangun, dan tidak ikut senang."}]},
			{"t": "Yang Mulia. Jam. Tiga. Pagi.", "setia": 4, "hubungan": {"thunder": -5}, "isi": ["Oh. Oh! Di sini orang tidur, ya? Kami... kami selalu lupa. Maaf.", {"w": "", "t": "Rombongan itu turun gunung sambil berjinjit. Genderangnya tersandung sekali."}]}]}]},
}
