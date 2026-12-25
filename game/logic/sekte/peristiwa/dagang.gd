extends RefCounted
## Kejadian dagang. Format: logic/sekte/peristiwa.gd.
const P := {
	"pil_ajaib": {"judul": "Pil Satu Malam Jadi Dewa", "jika": "sesudah:dewmarket", "di": "kota", "jeda": 70, "isi": [
		"Seorang pria berkumis palsu menarik lenganmu ke gang. Kumisnya miring.",
		"\"Bos, Bos, pil rahasia. Telan malam ini, besok pagi sudah abadi. Aslinya seribu, buat Bos aku kasih {u:40}. Istriku melarang aku menjual semurah ini.\"",
		{"pilih": [
			{"t": "Beli satu. Penasaran.", "uang": -40, "isi": [{"acak": [
				[5, [{"w": "", "t": "Rasanya persis kacang hijau. Kamu tidak jadi abadi, tapi perutmu jadi abadi berbunyi selama tiga hari.", "nama": -1}]],
				[2, [{"w": "", "t": "Pilnya ternyata asli, cuma labelnya salah. Penjualnya sendiri tidak tahu. Kamu menyimpannya sebelum dia sadar.", "barang": {"p_latih": 1}}]]]}]},
			{"t": "Kumismu miring, Paman.", "nama": 1, "isi": ["Dia memegang kumisnya, panik, lalu lari. Pilnya tumpah di jalan dan dimakan ayam. Ayamnya baik-baik saja, bahkan kelihatan percaya diri."]},
			{"t": "Bongkar tipuannya di depan orang banyak.", "nama": 3, "resah": 2, "isi": ["Orang-orang yang pernah tertipu menyerbu dari segala arah. Kios-kios di gang itu terbalik. Kamu dipuji, tapi yang punya kios menatapmu dengan sapu di tangan."]}]}]},

	"saham_tambang": {"judul": "Tambang yang Belum Digali", "jika": "sesudah:kios_sendiri", "di": "rumah", "sekali": true, "isi": [
		"Tiga bersaudara penambang datang membawa peta, sebongkah batu mengilap, dan rencana yang meluap-luap. Mereka butuh modal untuk menggali di Rustwater Gorge.",
		"\"Kami tidak punya apa-apa selain cangkul,\" kata yang sulung. \"Dan satu adik yang bisa mencium bau besi. Sungguhan. Coba, Dik.\" Si bungsu mengendus lengan bajumu dan bersin.",
		{"pilih": [
			{"t": "Kubiayai. Untungnya bagi dua.", "uang": -250, "nanti": {"tambang_kabar": 18}, "isi": ["Mereka berpelukan bertiga, lalu berempat, karena kamu ikut ditarik."]},
			{"t": "Kupinjami cangkul dan makanan saja.", "barang": {"beras": -25}, "nama": 2, "isi": ["Mereka berterima kasih dan berangkat berjalan kaki. Setahun lagi mungkin kamu akan mendengar kabarnya, mungkin juga tidak."]},
			{"t": "Petanya kubeli. Kalian pulang saja, itu berbahaya.", "uang": -60, "barang": {"ore": 12}, "isi": ["Di belakang petanya ada titik tempat bijih menyembul ke permukaan. Muridmu tinggal memungut. Tiga bersaudara itu pulang membuka toko cangkul."]},
			{"t": "Terlalu berisiko. Makan dulu di sini, baru pulang.", "nama": 1, "isi": ["Mereka makan seperti orang yang belum makan dua hari, lalu mengucapkan terima kasih kepada juru masak, kepadamu, dan kepada meja."]}]}]},
	"tambang_kabar": {"judul": "Kabar dari Rustwater", "bobot": 0, "di": "rumah", "sekali": true, "isi": [
		"Si bungsu datang sendirian. Hidungnya merah, entah karena dingin atau karena menangis. Dia menaruh karung di lantai.",
		{"acak": [
			[3, [{"t": "\"Ketemu, Ketua! Uratnya besar! Kakak-kakakku tidak mau pulang, takut uratnya pindah.\" Isi karung itu bagianmu yang pertama."}, {"pilih": [
				{"t": "Ambil uangnya, sesuai perjanjian.", "uang": 420, "isi": ["Kalian bersalaman. Dia mengendus uangnya sebelum menyerahkan, kebiasaan."]},
				{"t": "Ambil bijihnya saja. Uangnya pakai untuk penyangga.", "barang": {"ore": 30}, "nama": 3, "isi": ["Dia menatapmu lama. \"Kata Kakak, orang kaya tidak pernah bertanya soal penyangga,\" katanya."]}]}]],
			[2, [{"t": "\"Lubangnya runtuh. Tidak ada yang mati, cuma kaki Kakak. Uangnya habis.\" Di dalam karung ada cangkul-cangkul mereka. \"Ini jaminannya. Kami tidak punya yang lain.\""}, {"pilih": [
				{"t": "Bawa pulang cangkulnya. Obati kaki kakakmu.", "uang": -50, "nama": 6, "isi": ["Dia menunduk terus sampai menghilang di tikungan. Di Rustwater, namamu sekarang jadi nama lubang tambang yang baru."]},
				{"t": "Cangkulnya kuambil. Itu perjanjiannya.", "barang": {"ore": 8}, "nama": -3, "isi": ["Dia mengangguk, wajar kok, katanya. Besi cangkul itu bagus. Tidak ada satu pun muridmu yang mau memakainya."]}]}]]]}]},

	"bibisun_titip": {"judul": "Peti Titipan Auntie Sun", "jika": "sesudah:tiga_orang", "di": "kota", "siapa": "bibisun", "sekali": true, "isi": [
		{"w": "", "t": "Auntie Sun mencegatmu di pasar sambil menyeret peti yang digembok dua kali. Entah bagaimana dia selalu tahu kamu sedang di mana."},
		"Ini, tolong simpan di gudangmu sebentar. Punya tamu yang belum balik. Jangan dibuka, jangan dikocok, dan kalau malam dia bunyi, jangan dijawab.",
		{"pilih": [
			{"t": "Baik, kusimpan. Tidak akan kubuka.", "nanti": {"peti_diambil": 12}, "isi": ["Nah, ini baru anak baik. Kapan-kapan makan di tempatku, gratis. Minumnya bayar."]},
			{"t": "Aku mau tahu isinya dulu.", "nama": -1, "barang": {"teh": 3}, "isi": ["Curigaan amat sih! Ya sudah, sini.", {"w": "", "t": "Isinya teh kualitas bagus dan jangkrik peliharaan. Auntie Sun membagimu tehnya supaya kamu tutup mulut soal jangkriknya."}]},
			{"t": "Gudangku bukan tempat penitipan.", "uang": 70, "nama": -2, "isi": ["Oh, begitu? Ya sudah. Nih, utang makanmu kemarin kulunasi, biar kita nggak saling berutang.", {"w": "", "t": "Itu cara Auntie Sun bilang dia tersinggung."}]}]}]},
	"peti_diambil": {"judul": "Pemilik Peti", "bobot": 0, "di": "rumah", "sekali": true, "isi": [
		"Seorang pelaut kurus datang mengambil peti titipan Auntie Sun. Sudah dua belas malam peti itu berbunyi pelan, dan murid-murid sudah menganggapnya teman sekamar.",
		"Dia membukanya di depanmu: jangkrik peliharaan, masih sehat, dan sebungkus surat. \"Dari anakku,\" katanya. \"Kapalku karam. Kalau peti ini hilang, habis aku. Ini, ambil, aku tidak mau berutang.\"",
		{"pilih": [
			{"t": "Terima bayarannya.", "uang": 90, "isi": ["Dia lega bisa membayar. Ada orang yang tidurnya baru nyenyak kalau utangnya lunas."]},
			{"t": "Tidak usah. Ceritakan saja karamnya bagaimana.", "nama": 3, "setia": 2, "isi": ["Ceritanya empat jam, penuh ombak dan sumpah serapah. Murid-murid mendengarkan sampai lupa makan. Jangkriknya ikut menyahut di bagian yang tegang."]}]}]},

	"harga_beras": {"judul": "Desa yang Kehabisan Beras", "jika": "sesudah:jual_pil & sekte:punya:beras:60", "di": "rumah", "jeda": 80, "genting": true, "isi": [
		"Kepala desa dari bawah gunung naik sambil terengah. Panen mereka dimakan belalang, dan pedagang di kota menaikkan harga tiga kali lipat.",
		"\"Kami mau beli, Ketua. Bukan minta. Uangnya cuma belum genap.\" Dia membuka kantong berisi uang receh dan satu anting perak.",
		{"pilih": [
			{"t": "Ambil berasnya. Bayar kalau sudah panen lagi.", "barang": {"beras": -50}, "nama": 3, "nanti": {"desa_membayar": 20}, "isi": ["Dia menuliskan utangnya di kertas dengan huruf besar-besar, lalu membacakannya tiga kali supaya kamu yakin."]},
			{"t": "Jual dengan harga biasa, bukan harga kota.", "barang": {"beras": -50}, "uang": 200, "nama": 1, "isi": ["Mereka membayar pas, sampai keping terakhir. Antingnya kamu kembalikan."]},
			{"t": "Harga kota ya harga kota.", "barang": {"beras": -50}, "uang": 380, "nama": -5, "resah": 4, "isi": ["Mereka membelinya setengah dari yang dibutuhkan. Malamnya kaki gunung gelap sekali. Rupanya mereka juga menghemat minyak."]},
			{"t": "Maaf, muridku juga harus makan.", "nama": -2, "resah": 3, "setia": 1, "isi": ["Kepala desa itu bilang dia mengerti. Orang yang bilang begitu biasanya memang mengerti, dan itu yang bikin berat."]}]}]},
	"desa_membayar": {"judul": "Utang yang Dibayar Lunas", "bobot": 0, "di": "rumah", "isi": [
		"Kepala desa datang lagi, kali ini dengan gerobak. Berasnya pas, sekarung demi sekarung, ditambah seekor kambing yang jelas-jelas tidak mau ikut.",
		"\"Belalangnya sudah pergi. Ini utang kami. Kambingnya bunga.\"",
		{"pilih": [
			{"t": "Terima berasnya, kambingnya bawa pulang.", "barang": {"beras": 50}, "nama": 1, "isi": ["Kambing itu kelihatan paling bersyukur di antara semua orang."]},
			{"t": "Simpan untuk lumbung desa. Buat musim buruk berikutnya.", "resah": -6, "nama": 4, "isi": ["Mereka membangun lumbung kecil dan memasang papan namamu di pintunya. Ejaannya salah. Kamu tidak memberitahu."]},
			{"t": "Terima semuanya, termasuk kambingnya.", "barang": {"beras": 50, "daging": 6}, "resah": 1, "isi": ["Kambing itu menatapmu sepanjang jalan ke dapur. Utang memang lunas, tapi pesta desa tahun itu tanpa kambing."]}]}]},

	"utang_qian": {"judul": "Boss Qian Mengaku Miskin", "jika": "sesudah:kios_sendiri", "di": "rumah", "siapa": "pedagang", "sekali": true, "isi": [
		{"w": "", "t": "Boss Qian datang dengan baju tambalan, muka memelas, dan tiga cincin emas yang lupa dilepas."},
		"Bos, tolong, Bos. Aku bangkrut. Aku beli dua ratus payung, kukira di benua sering hujan. Ternyata di sini langitnya sopan.",
		{"pilih": [
			{"t": "Kubeli semua payungmu.", "uang": -100, "setia": 4, "isi": ["Bos memang yang terbaik! Garansi seumur hidup, Bos! Seumur hidup payungnya.", {"w": "", "t": "Sekarang murid Cloudrest latihan pedang memakai payung. Aneh, tapi anginnya jadi belajar minggir."}]},
			{"t": "Cincinmu jual dulu satu, baru kita bicara.", "uang": 80, "nama": -1, "isi": ["Lho, ini... ini palsu, Bos! Palsu semua! ...Iya, iya. Yang kecil saja ya. Nih, sekalian bayar utang lama.", {"w": "", "t": "Dia pulang sambil memegang jarinya seperti orang berduka."}]},
			{"t": "Buka kios di pasarku. Jual sebagai barang antik.", "nama": 2, "setia": -1, "isi": ["Payung antik dari Pulau Hujan! Kenapa aku nggak kepikiran, Bos?!", {"w": "", "t": "Laku semua dalam tiga hari. Murid-murid yang disuruh jadi pembeli bohongan mengeluh kakinya pegal."}]}]}]},

	"kafilah_tersesat": {"judul": "Kafilah di Tengah Kabut", "jika": "sesudah:kios_sendiri", "di": "jalan", "jeda": 50, "isi": [
		"Di pinggir jalan ada tiga gerobak yang roda depannya patah. Pemiliknya, sepasang suami istri tua, sudah dua malam bertengkar soal siapa yang memegang peta.",
		"\"Dia terbalik memegangnya!\" kata sang istri. \"Petanya yang terbalik!\" kata sang suami.",
		{"pilih": [
			{"t": "Bantu perbaiki rodanya, antar sampai jalan besar.", "barang": {"kayu": -4}, "nama": 3, "beri": {"herb": 6}, "isi": ["Setengah hari habis. Mereka memberimu seikat tanaman obat dan, sepanjang jalan, tiga puluh tahun cerita rumah tangga."]},
			{"t": "Beli muatannya, murah, sebelum rusak kena embun.", "uang": -130, "barang": {"keramik": 5}, "isi": ["Kamu menang banyak, mereka kalah sedikit. \"Setidaknya ringan,\" kata si suami. Istrinya masih memegang peta itu. Terbalik."]},
			{"t": "Tunjukkan arah yang benar, lalu jalan terus.", "nama": 1, "isi": ["Kamu menunjuk ke timur. Lima belas menit kemudian mereka lewat lagi dari barat, melambai."]}]}]},

	"audit_fugui": {"judul": "Jin Fugui Memeriksa Pembukuan", "jika": "sesudah:jual_pil & !misi:perang_harga & sekte:tetangga:ledger:1", "di": "rumah", "siapa": "fugui", "sekali": true, "genting": true, "isi": [
		"Ketua. Aku kebetulan lewat, dan kebetulan membawa empat juru hitung. Boleh lihat pembukuanmu? Aku akan jujur: aku mencari kelemahan.",
		{"w": "gutao", "t": "Bukunya rapi. Silakan. Tapi tehnya bayar."},
		{"w": "fugui", "t": "Oh. Aku suka orang ini.", "r": "senyum"},
		{"pilih": [
			{"t": "Buka saja semuanya. Tidak ada yang kusembunyikan.", "hubungan": {"ledger": 10}, "uang": -60, "isi": [{"w": "", "t": "Tiga jam kemudian Jin Fugui menutup buku terakhir."}, "Kamu rugi di tempat yang seharusnya, dan untung di tempat yang tidak kamu sadari. Menarik. Ini tagihan jasa pemeriksaannya. Kan sudah kubilang aku jujur."]},
			{"t": "Boleh, tapi aku juga lihat bukumu.", "nama": 3, "hubungan": {"ledger": -2}, "isi": [{"w": "", "t": "Jin Fugui tertawa sampai cincinnya bergemerincing."}, "Tidak ada yang pernah meminta itu. Jawabannya tidak. Tapi pertanyaannya kutaruh di daftar hal yang berharga."]},
			{"t": "Old Gu, antar tamu kita ke gerbang.", "setia": 3, "hubungan": {"ledger": -8}, "isi": [{"w": "gutao", "t": "Dengan senang hati. Tehnya tetap bayar."}]}]}]},

	"ahli_waris": {"judul": "Pewaris Sah Cloudrest", "jika": "sesudah:papan_absen", "di": "rumah", "sekali": true, "genting": true, "isi": [
		"Seorang pemuda gagah berdiri di gerbang membawa gulungan bercap. Menurut gulungan itu, kakek buyutnya pemilik sah gunung ini, dan kamu menunggak sewa empat ratus tahun.",
		{"w": "gutao", "t": "Capnya bagus. Tintanya masih menempel di jarinya."},
		{"pilih": [
			{"t": "Baik. Tapi pemilik juga menanggung utang perbaikan.", "nama": 3, "isi": [{"w": "", "t": "Old Gu membuka buku catatan empat puluh tahun kerugian dan mulai membacakannya dari halaman satu. Pemuda itu kabur di halaman tujuh, bagian sapu."}]},
			{"t": "Kamu pintar menulis. Mau bekerja di sini?", "barang": {"kertas": 15, "tinta": 5}, "nama": -2, "setia": -1, "isi": ["Dia menangis, lalu mengaku sudah empat hari tidak makan. Persediaan alat tulisnya kamu beli dengan nasi. Dia menyalin kitab untukmu sebulan, lalu pergi, meninggalkan tiga cap palsu sebagai kenang-kenangan."]},
			{"t": "Serahkan ke petugas kota.", "uang": 90, "resah": -2, "nama": -1, "isi": ["Ternyata ada hadiah untuk kepalanya. Kecil. Waktu dibawa pergi dia masih sempat memuji pemandangan gunungmu."]}]}]},

	"guci_pecah": {"judul": "Guci Seharga Rumah", "jika": "sesudah:lelang", "di": "kota", "jeda": 90, "isi": [
		"Prang! Sebuah guci pecah persis di belakangmu. Penjualnya langsung menangis dengan sangat lancar, seperti orang yang sudah latihan.",
		"\"Guci dinasti lama! Warisan nenek! {u:90} spirit stone!\" Di bawah kiosnya terlihat lima guci yang persis sama.",
		{"pilih": [
			{"t": "Bayar saja, malas ribut.", "uang": -90, "barang": {"keramik": 1}, "isi": ["Kamu meminta satu guci dari bawah kios sebagai kembalian. Dia berhenti menangis di tengah sedu."]},
			{"t": "Rekatkan gucinya dengan Qi, di tempat.", "nama": 4, "resah": 1, "isi": ["Pecahannya melayang, berputar, dan merapat tanpa bekas. Jalan jadi macet oleh penonton. Si penjual memandangi guci itu, lalu memandangmu, lalu menutup kiosnya untuk hari itu."]},
			{"t": "Pecahkan yang kelima, biar lengkap.", "nama": -3, "uang": 30, "isi": ["Di dalam guci kelima ternyata disimpan uang hasil tipuannya. Orang-orang bersorak dan mengambil uang mereka. Kamu ikut dapat bagian, dan ikut dapat julukan 'Si Pemecah Guci'."]}]}]},

	"timbangan_miring": {"judul": "Timbangan yang Condong ke Kiri", "jika": "sesudah:dewmarket", "di": "kota", "jeda": 70, "isi": [
		"Seorang ibu bertengkar dengan tukang garam. Garam yang di sini sekati, di rumahnya cuma tiga perempat. Tukang garam bersumpah timbangannya sehat.",
		"\"Nah, itu ada orang yang mukanya netral!\" Dua-duanya menunjuk kamu. Kamu melihat sebutir kerikil menempel di bawah piringan kiri.",
		{"pilih": [
			{"t": "Cabut kerikilnya, tunjukkan ke semua orang.", "nama": 3, "resah": 1, "isi": ["Pembeli lama tukang garam itu mulai menghitung mundur belanjaan mereka bertahun-tahun. Dia menutup kiosnya lebih cepat dari hujan."]},
			{"t": "Bisikkan ke tukang garam: 'Kerikilmu jatuh, Paman.'", "nama": 1, "resah": -2, "isi": ["Dia pucat, membersihkan piringannya, lalu menimbang ulang dengan tangan gemetar. Ibu itu pulang membawa garam lebih. Besoknya ada papan baru: 'Timbangan sudah insaf'."]},
			{"t": "Diam saja, asal garamku ditambah.", "barang": {"garam": 12}, "nama": -2, "isi": ["Tukang garam itu mengisi kantongmu sampai penuh tanpa menimbang. Si ibu memandangi kantongmu, lalu memandangi kamu. Dia tidak bodoh."]}]}]},

	"sakit_gigi_ma": {"judul": "Honest Ma Sakit Gigi", "jika": "sesudah:kios_sendiri & !sekte:bertopeng:1", "di": "kota", "jeda": 80, "isi": [
		"Honest Ma, penjaja yang paling rajin menyindirmu, duduk di lapaknya dengan pipi sebesar mangga. Hari ini dia tidak menyindir siapa-siapa.",
		"\"Tolohhng,\" katanya. \"Jahha lapakku. Hebentar. Mau ke tabib gigi. Aku tahu kita muhuh.\"",
		{"pilih": [
			{"t": "Pergilah. Lapakmu kujaga sampai kamu pulang.", "nama": 4, "isi": ["Kamu berteriak menjual barang orang sampai sore. Laku semua. Ma pulang tanpa gigi, menghitung uangnya, lalu menghitung lagi. \"Tidak ada yang kurang,\" katanya, bingung. Besoknya dia tetap menyindirmu, cuma lebih pelan."]},
			{"t": "Kujaga, tapi upahnya sepersepuluh.", "uang": 60, "nama": 1, "isi": ["\"Hepuluh perhen?!\" Dia mau menawar, tapi giginya menang. Kalian berdua untung, dan dia kehilangan satu gigi beserta satu bahan sindiran."]},
			{"t": "Hari ini aku yang pasang papan 'Honest' di lapakku.", "uang": 90, "nama": -3, "isi": ["Pembelinya pindah ke tempatmu semua. Dari kejauhan Ma melihatnya sambil memegang pipi. Orang-orang pasar melihat Ma, lalu melihatmu. Kamu untung, tapi tidak ada yang mengajakmu makan siang."]}]}]},

	"arisan_pasar": {"judul": "Arisan Pedagang Pasar", "jika": "sesudah:kios_sendiri", "di": "rumah", "jeda": 90, "isi": [
		"Enam pedagang dari Market Street naik ke aula sambil membawa kocokan bambu dan kue kukus. Mereka mengaku mau membicarakan hal yang sangat serius.",
		"\"Arisan, Ketua. Semua setor, namanya dikocok, yang keluar bawa pulang semuanya. Bulan ini tukang ijuk mau menikahkan anak, jadi kami semua sudah berdoa supaya namanya yang keluar. Tapi tetap dikocok, biar sah.\"",
		{"pilih": [
			{"t": "Aku ikut. Setoranku samakan dengan yang lain.", "uang": -80, "nama": 1, "nanti": {"arisan_keluar": 10}, "isi": ["Namamu ditulis di bilah bambu. Hurufnya salah satu, tapi mereka bilang yang penting niatnya."]},
			{"t": "Aku tidak ikut, tapi kuenya kubeli semua.", "uang": -25, "setia": 1, "isi": ["Kuenya dibagikan ke asrama. Ada murid yang makan delapan, lalu bertanya kapan arisan berikutnya."]},
			{"t": "Silakan pakai aula. Aku jadi saksi kocokannya.", "nama": 1, "isi": ["Yang keluar nama tukang ijuk. Semua orang pura-pura kaget dengan sangat buruk. Kamu melihat semua bilah di dalam kocokan itu bertuliskan nama yang sama, dan memutuskan tidak melihatnya."]}]}]},
	"arisan_keluar": {"judul": "Nama di Dalam Kocokan", "bobot": 0, "di": "rumah", "isi": [
		"Para pedagang kembali, kali ini kocokannya jatuh di depanmu sebelum sempat dikocok. Bilahnya berhamburan. Semuanya bertuliskan namamu.",
		"\"Wah,\" kata penjual mi tanpa berkedip. \"Kebetulan sekali. Rupanya Ketua yang beruntung.\"",
		{"pilih": [
			{"t": "Terima dengan muka kaget yang meyakinkan.", "uang": 200, "isi": ["Mereka bertepuk tangan. \"Bulan lalu Ketua yang memperbaiki atap pasar,\" bisik tukang ijuk. \"Kami tidak tahu cara bilang terima kasih yang tidak ditolak.\""]},
			{"t": "Aku tahu siapa yang lebih butuh bulan ini.", "nama": 4, "isi": ["Kamu mengambil satu bilah dan membacakan nama yang tidak tertulis di situ: si penjual mi, yang istrinya baru melahirkan. Dia berkedip banyak sekali kali ini."]},
			{"t": "Pakai untuk memasang atap di seluruh pasar.", "resah": -4, "setia": 2, "isi": ["Seminggu kemudian tidak ada lagi ember di Market Street. Pedagang mengeluh pembeli jadi terlalu betah berteduh, lalu mengeluh lagi waktu mereka pulang."]}]}]},

	"batu_dijual_anak": {"judul": "Saingan Berumur Tujuh Tahun", "jika": "sesudah:kios_sendiri", "di": "rumah", "jeda": 80, "isi": [
		"Tepat di depan kiosmu, seorang anak menggelar saputangan berisi kerikil. Papannya bertulisan arang: 'BATU. BAGUS. MURAH.' Antreannya lebih panjang dari antreanmu.",
		"\"Yang ini batu biasa,\" jelasnya ke pembeli dengan serius. \"Yang ini juga batu biasa, tapi lebih baik hati.\"",
		{"pilih": [
			{"t": "Beli satu. Yang baik hati.", "uang": -5, "nama": 2, "isi": ["Dia membungkusnya dengan daun dan berpesan supaya tidak ditinggal sendirian kalau malam. Batu itu sekarang di mejamu. Entah kenapa, memang rasanya baik hati."]},
			{"t": "Ajak kerja sama: batunya jadi bonus di kiosku.", "uang": 40, "isi": ["Dia menawar bagiannya sampai kamu berkeringat. Orang membeli barangmu demi batunya. Sorenya dia menghitung uang, lalu memberimu nasihat soal senyum."]},
			{"t": "Tanya dia, kenapa berjualan?", "nama": 1, "setia": 1, "isi": ["Ternyata dia mau membeli kaus kaki untuk ibunya yang bekerja di sawah sekte. Malamnya ada tiga pasang kaus kaki di depan pintu rumah mereka. Tidak ada satu murid pun yang mengaku."]}]}]},

	"kucing_kios": {"judul": "Pegawai Baru Berkumis", "jika": "sesudah:kios_sendiri", "di": "rumah", "sekali": true, "isi": [
		"Seekor kucing belang tidur di atas dagangan di kios, dan tidak mau pindah. Sejak pagi penjualan naik dua kali lipat. Orang datang untuk mengelus, lalu sungkan pulang tanpa membeli.",
		{"w": "gutao", "t": "Dia belum mengisi formulir pegawai. Tapi dia juga belum pernah terlambat. Aku bingung mencatatnya di kolom mana."},
		{"pilih": [
			{"t": "Angkat jadi pegawai. Gajinya ikan.", "barang": {"ikan": -10}, "uang": 110, "isi": ["Old Gu menulis: 'Kucing, satu. Jabatan: Kepala Bagian Penjualan.' Kucing itu menginjak tintanya, dan bekas kakinya dianggap tanda tangan."]},
			{"t": "Biarkan dia di asrama, biar murid senang.", "setia": 3, "isi": ["Dia menolak semua kasur dan memilih tidur di muka seorang murid yang mendengkur. Dengkurannya berhenti. Seisi asrama menganggapnya penyelamat."]},
			{"t": "Cari pemiliknya dulu. Pasti ada yang mencarinya.", "nama": 3, "isi": ["Pemiliknya seorang kakek di kaki gunung. \"Oh, dia,\" kata kakek itu. \"Dia yang memelihara aku.\" Besoknya kucing itu datang lagi sendiri, tepat waktu, membawa si kakek."]}]}]},

	"batu_palsu": {"judul": "Spirit Stone yang Terapung", "jika": "sesudah:kios_sendiri", "di": "rumah", "jeda": 80, "orang": true, "isi": [
		"{murid} datang dari kios dengan muka putih. Di tangannya ada segenggam spirit stone. Dia menjatuhkannya ke ember, dan semuanya mengapung.",
		"\"Kayu dicat,\" katanya pelan. \"Hampir seharian aku menerimanya, Master. Orangnya ramah sekali. Dia memuji sepatuku.\"",
		{"pilih": [
			{"t": "Tidak apa-apa. Besok semua uang kita uji di ember.", "uang": -40, "orang": {"setia": 8}, "isi": ["Ember itu sekarang punya tempat tetap di kios. {murid} menjaganya seperti menjaga pusaka, dan curiga pada siapa pun yang memuji sepatunya."]},
			{"t": "Ganti dari upahmu, sedikit demi sedikit.", "orang": {"setia": -8, "jasa": 5}, "isi": ["{murid} mengangguk. Sebulan penuh dia yang paling teliti di kios. Dia juga yang paling jarang tertawa."]},
			{"t": "Pasang uang kayunya di dinding, beri tulisan.", "nama": 2, "isi": ["'Hadiah untuk yang bisa menukarnya dengan uang asli.' Tiga hari kemudian ada karung di depan kios, isinya uang asli dan secarik surat: 'Maaf. Sepatunya memang bagus, kok.' Uangnya pas, jadi kamu tidak rugi."]}]}]},

	"satu_terpal": {"judul": "Empat Pedagang Satu Terpal", "jika": "sesudah:dewmarket", "di": "jalan", "jeda": 60, "isi": [
		"Hujan turun mendadak. Di pinggir jalan ada satu terpal kecil, dan di bawahnya sudah berjejal empat pedagang yang biasanya saling menyindir: tukang panci, penjual obat, peramal, dan penjual payung yang payungnya habis terjual.",
		"\"Masuk saja, masuk!\" teriak tukang panci. \"Sikuku memang ada di hidung peramal, tapi dia bilang sudah meramalkannya!\"",
		{"pilih": [
			{"t": "Ikut berteduh, lalu bagi bekalku.", "barang": {"beras": -4}, "nama": 3, "isi": ["Tukang panci memasak di panci dagangannya, penjual obat menyumbang jahe, peramal menyumbang komentar. Sampai hujan reda tidak ada yang berjualan apa pun. Mereka berpisah, dan sepuluh langkah kemudian sudah saling menyindir lagi."]},
			{"t": "Tahan hujannya dengan Qi sampai jalan kering.", "nama": 2, "resah": -1, "isi": ["Air hujan berbelok di atas kepala kalian. Penjual payung menatap langit yang melengkung itu, lalu menatapmu. \"Tolong,\" katanya, \"jangan pernah buka usaha.\""]},
			{"t": "Tawar panci dan jahe mereka. Mumpung tidak bisa lari.", "uang": 50, "nama": -1, "isi": ["Kamu membeli murah di bawah terpal dan menjualnya lagi begitu langit cerah. Mereka tertawa, tapi waktu gerimis turun lagi, terpalnya mendadak terasa sempit."]}]}]},

	"kakek_kelebihan": {"judul": "Kakek yang Kelebihan Bayar", "jika": "sesudah:kios_sendiri", "di": "kota", "jeda": 80, "isi": [
		"Seorang kakek membayar barang seharga dua belas dengan sekantong penuh, lalu berjalan pergi. Di dalam kantong itu ada {u:75} spirit stone dan selembar kertas: 'Untuk atap rumah.'",
		"Dia sudah hampir hilang di keramaian. Jalannya pelan, tapi pasar sedang penuh.",
		{"pilih": [
			{"t": "Kejar. Kembalikan semuanya.", "nama": 4, "isi": ["Kamu menyusulnya di jembatan. Dia menghitung isi kantong itu, lalu memberimu satu buah kesemek dari saku. \"Istriku bilang orang kota jahat-jahat,\" katanya. \"Nanti kubilang ada satu yang salah alamat.\""]},
			{"t": "Titipkan ke pos penjaga kota.", "nama": 1, "resah": -1, "isi": ["Penjaga mencatatnya dengan lidah menjulur. Dua hari kemudian kakek itu mengambilnya. Kabarnya dia sudah tidur dua malam di kantor pos penjaga supaya tidak keduluan orang."]},
			{"t": "Rezeki. Simpan saja.", "uang": 75, "nama": -4, "isi": ["Seminggu kemudian hujan turun deras, dan entah kenapa kamu teringat sebuah atap yang belum pernah kamu lihat."]}]}]},

	"fugui_beli_nama": {"judul": "Harga Sebuah Nama", "jika": "sesudah:jual_pil & !misi:surat_istana & sekte:tetangga:ledger:1", "di": "rumah", "siapa": "fugui", "sekali": true, "isi": [
		{"w": "", "t": "Jin Fugui berdiri di depan kiosmu sejak pagi, ikut antre seperti orang lain. Waktu gilirannya tiba, dia membeli satu bakpao dan menghitung kembaliannya dua kali."},
		"Kembaliannya benar. Dan penjaga kiosmu tersenyum padahal aku cuma beli satu. Aku punya empat ratus kios, dan tidak ada yang tersenyum untuk satu bakpao. Jadi aku mau membeli papan nama kiosmu.",
		{"pilih": [
			{"t": "Papannya saja? Ambil. Senyumnya tidak ikut.", "uang": 260, "nama": -2, "isi": ["Aku tahu senyumnya tidak ikut. Tapi aku harus mencoba dulu supaya bisa kutulis di kolom 'gagal'.", {"w": "", "t": "Papan baru kiosmu dibuat dari peti bekas. Pembelinya tetap sama. Papan yang lama kabarnya dipasang di Ledger City, dan orang-orang bertanya di mana bakpaonya."}]},
			{"t": "Tidak dijual. Tapi bakpaonya boleh nambah.", "nama": 3, "hubungan": {"ledger": 3}, "isi": ["Ditolak, tapi ditawari makan. Itu belum ada kolomnya. ...Yang isi kacang, kalau begitu."]},
			{"t": "Kuajari caranya. Mulai dari menyapa penjaga kiosmu.", "setia": 2, "hubungan": {"ledger": 6}, "isi": ["Menyapa. Gratis? Setiap hari? Kalau dikali empat ratus kios, itu banyak sekali 'selamat pagi'.", {"w": "", "t": "Dia mencatatnya. Sebulan kemudian Clerk Pei mengirim surat singkat: 'Ketua Jin menyapaku. Aku kira aku dipecat.'"}]}]}]},

	"fugui_segenggam": {"judul": "Kursus Menjual Segenggam", "jika": "sesudah:emas_dan_beras & sekte:tetangga:ledger:1", "di": "rumah", "siapa": "fugui", "sekali": true, "isi": [
		{"w": "", "t": "Jin Fugui datang tanpa pengawal, tanpa sempoa, dan dengan celemek. Celemeknya masih ada label harganya."},
		"Waktu kita berperang harga, nenek-nenek itu mengalahkanku dengan beras segenggam. Aku pulang dan mencoba menjual segenggam. Tidak ada yang mau. Kata mereka tanganku kelihatan menghitung. Ajari aku.",
		{"w": "xiaoman", "t": "Master, ini mimpi, ya? Kalau mimpi jangan dibangunin dulu, aku mau lihat dia dimarahin nenek-nenek.", "r": "senyum", "jika": "sekte:tokoh:xiaoman:1"},
		{"pilih": [
			{"t": "Jaga kiosku sehari. Aku duduk di sebelahmu.", "nama": 2, "hubungan": {"ledger": 8}, "isi": [{"w": "", "t": "Sampai siang tidak ada yang mendekat. Lalu seorang anak menangis karena uangnya kurang sekeping, dan Jin Fugui, sesudah berkeringat cukup lama, bilang, 'Bawa saja.'"}, "Aku rugi sekeping. Rasanya seperti menurunkan karung. Ini penyakit apa?"]},
			{"t": "Kursusnya bayar. Kamu pasti mengerti.", "uang": 240, "hubungan": {"ledger": 2}, "isi": ["Akhirnya ada yang masuk akal hari ini. Ini uangnya.", {"w": "", "t": "Pelajaran pertama: berhenti menatap tangan pembeli dan mulai menatap mukanya. Dia gagal sebelas kali, dan membayar sebelas kali tanpa mengeluh."}]},
			{"t": "Belajarnya jangan sama aku. Sama nenek-nenek itu.", "nama": 3, "resah": -2, "isi": ["Mereka menakutkan. ...Baik.", {"w": "", "t": "Besoknya di Dewmarket orang melihat ketua Heavenly Ledger Pavilion disuruh memilah kacang sambil diceramahi soal umur menikah. Dia pulang membawa sekantong kacang. Katanya itu keuntungan pertamanya yang tidak bisa dihitung."}]}]}]},

	"kiriman_tertukar": {"judul": "Gerobak yang Tertukar", "jika": "sesudah:kafilah", "di": "rumah", "jeda": 80, "isi": [
		"Kafilahmu pulang membawa gerobak orang lain. Isinya empat puluh topi pengantin, seekor angsa, dan surat cinta yang belum disegel. Entah siapa yang sekarang memegang barangmu.",
		{"w": "gutao", "t": "Topi, empat puluh. Angsa, satu. Angsanya menggigitku waktu dihitung. Kutulis di kolom kerugian."},
		{"pilih": [
			{"t": "Kirim balik secepatnya, ada yang mau menikah.", "uang": -45, "nama": 4, "isi": ["Gerobaknya tiba satu jam sebelum upacara. Mempelainya sudah siap menikah pakai topi pinjaman. Barangmu dikembalikan bersama undangan dan sepotong kue yang sudah penyok di jalan."]},
			{"t": "Tunggu saja. Pemiliknya pasti datang.", "nama": -1, "setia": 2, "isi": ["Dia datang tiga hari kemudian, menangis, dengan barangmu lengkap. Selama tiga hari itu seisi asrama makan malam memakai topi pengantin. Angsanya tidak mau pulang."]},
			{"t": "Jual topinya. Barang kita juga entah di mana.", "uang": 130, "nama": -4, "isi": ["Topinya laku. Barangmu ternyata dikembalikan sore itu juga, utuh, oleh seorang pemuda berambut berantakan. Dia bertanya soal topi. Kamu mendadak harus ke gudang."]}]}]},

	"pasar_malam": {"judul": "Usul Pasar Malam", "jika": "sesudah:tetangga_baru", "di": "rumah", "jeda": 100, "isi": [
		"Pedagang Market Street mengusulkan pasar malam. Rancangannya digambar di balik kertas bungkus: dua ratus lentera, delapan panggung, dan satu kotak bertulisan 'naga??'.",
		{"w": "gutao", "t": "Lentera boleh. Panggung boleh. Tanda tanya di belakang naga itu yang membuatku tidak tenang."},
		{"pilih": [
			{"t": "Pakai lentera dan panggungnya. Naganya jangan.", "uang": -120, "nama": 5, "resah": -4, "isi": [{"gambar": "cg_p_pesta"}, "Orang datang dari tiga lembah. Tidak ada yang tidur, dan tidak ada yang mau pulang.", {"jika": "sekte:tokoh:heshi:1", "w": "", "t": "He Shi menang lomba makan tanpa tahu dia sedang ikut lomba."}]},
			{"t": "Kecil saja. Yang mau datang bawa lentera sendiri.", "nama": 2, "setia": 1, "isi": ["Lenteranya tidak ada yang sama. Ada yang bentuknya labu, ada yang bentuknya sandal. Dari puncak, jalan pasar itu kelihatan seperti langit yang sedang coba-coba."]},
			{"t": "Setiap lapak bayar sewa tempat.", "uang": 170, "resah": 2, "isi": ["Pasarnya jadi, sewanya masuk, dan semua harga naik sekeping. Anak-anak menghitung uang jajannya di pinggir, lalu memutuskan naik turun tangga saja."]},
			{"t": "Aku mau lihat naganya.", "setia": 4, "resah": 3, "isi": ["Naganya terbuat dari kain, enam orang, dan satu petasan yang terlalu besar. Tidak ada yang terluka. Kepalanya ditemukan besok pagi di atap aula, masih tersenyum."]}]}]},

	"hitungan_baoshan": {"judul": "Harga Pulang", "jika": "sekte:tokoh:fangyu:1 & sesudah:lelang", "di": "kota", "siapa": "baoshan", "sekali": true, "isi": [
		{"w": "", "t": "Bao Shan berdiri di tengah pasar sambil memegang sempoa, tapi manik-maniknya diam. Di depannya ada gerobak penjual ubi, dan antreannya sudah tiga kali melewatinya."},
		"Dulu ubi di gerobak ini dua keping. Sebelas tahun di pulau aku menghitung harganya sekarang, naik sekian tiap tahun. Hitunganku enam keping. Ternyata masih dua.",
		"Penjualnya anak dari penjual yang dulu. Dia bilang, 'Bapak berpesan jangan dinaikkan, nanti Paman Sempoa tidak kenal.' Itu... tidak ada rumusnya.",
		{"pilih": [
			{"t": "Beli dua ubi. Makan bareng dia.", "uang": -10, "nama": 4, "isi": ["Dua ubi, dua orang. Hasilnya pas.", {"w": "", "t": "Dia makan pelan-pelan sampai ke kulitnya. Sempoanya baru dipakai lagi sesudah habis, dan yang dia hitung jumlah hari sejak pulang."}]},
			{"t": "Ajak dia memeriksa harga satu pasar ini, seperti dulu.", "uang": 70, "isi": ["Tujuh belas lapak, empat yang timbangannya miring, dan satu yang tidak tahu garamnya berharga.", {"w": "", "t": "Kamu mengambil garam itu dan menjualnya lagi sebelum sore. Dia tidak bilang terima kasih. Dia bilang, 'Efisien,' dengan mata yang agak merah."}]},
			{"t": "Bilang ke penjualnya: harganya boleh naik, Pamannya sudah pulang.", "nama": 6, "uang": -30, "isi": [{"w": "", "t": "Penjual itu mengganti papannya jadi tiga keping, dan kamu memborong dagangannya hari itu supaya yang antre kebagian gratis."}, "Kenaikan lima puluh persen. ...Aku setuju. Aku setuju sekali."]}]}]},

	"garam_wei": {"judul": "Garam Naik Gunung", "jika": "sekte:tokoh:fangyu:1 & sesudah:kios_sendiri & sesudah:tujuh", "di": "rumah", "siapa": "wei", "sekali": true, "isi": [
		{"w": "", "t": "Granny Wei naik gunung sambil memanggul karung garam. Di tengah jalan tiga murid menawarkan bantuan. Sekarang tiga-tiganya ikut memanggul karung, dan karungnya Granny Wei malah sudah kosong."},
		"Kata Bao Shan di gunungmu ada kios. Kata Sun kiosmu sepi. Aku bawa garam, jadi sekarang kita bisa tahu siapa yang bohong.",
		{"pilih": [
			{"t": "Pakai saja satu kios, Granny. Nggak usah bayar.", "nama": 3, "setia": 2, "isi": ["Siapa yang minta gratis? Sudah, sini, kusapu dulu kiosmu. Debunya bisa ditanami.", {"w": "", "t": "Sorenya garam habis. Yang tersisa di kios cuma lantai paling bersih di seluruh gunung."}]},
			{"t": "Kubeli semua buat dapur kita.", "uang": -70, "barang": {"garam": 20}, "isi": ["Dua puluh takar. Secubit per kuali, ya. SECUBIT. Kalau kudengar ada yang menabur pakai sendok, aku naik lagi ke sini."]},
			{"t": "Jualan bareng, hasilnya bagi dua.", "uang": 80, "setia": -1, "isi": ["Nah, begitu dong. Kamu yang teriak, aku yang menghitung.", {"w": "", "t": "Kamu berteriak sampai serak. Murid yang lewat pura-pura tidak kenal. Granny Wei membagi uangnya pas, lalu mengurangi bagianmu dua keping karena kurang keras."}]}]}]},
}
