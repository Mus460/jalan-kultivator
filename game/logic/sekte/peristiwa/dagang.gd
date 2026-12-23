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
}
