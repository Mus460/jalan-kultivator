extends RefCounted
## Kejadian seputar perang dan prajurit. Format: logic/sekte/peristiwa.gd.
const P := {
	"desertir": {"judul": "Prajurit yang Lari", "jika": "sesudah:malam_obor & sekte:prajurit:15", "di": "rumah", "genting": true, "jeda": 80, "isi": [
		"Penjaga menyeret seorang prajurit muda. Dia kabur dari pos semalam, dan ketemunya di kandang ayam, tidur memeluk tombak.",
		"\"Aku tidak takut mati, Ketua,\" katanya, dan giginya bergemeletuk. \"Aku takut yang di sebelahku yang mati. Seperti kemarin.\"",
		{"pilih": [
			{"t": "Pindahkan dia ke dapur. Kita juga butuh tukang masak.", "prajurit": -1, "setia": 3, "isi": ["Buburnya ternyata enak. Prajurit lain berhenti mengejeknya di mangkuk kedua."]},
			{"t": "Malam ini kamu jaga bersamaku.", "nama": -1, "setia": 2, "resah": -1, "isi": ["Kalian berjaga tanpa bicara. Menjelang pagi dia bertanya apa kamu pernah takut. Kamu menjawab jujur. Dia kembali ke posnya, dan ceritanya menyebar ke seluruh barak: ketua kita juga takut."]},
			{"t": "Hukum di depan barisan. Kalau tidak, besok sepuluh yang lari.", "nama": 2, "setia": -5, "prajurit": 2, "isi": ["Besoknya tidak ada yang lari. Malah ada yang mendaftar, terkesan oleh ketegasanmu. Tidak ada juga yang menyanyi di barak malam itu."]}]}]},

	"tawanan_lapar": {"judul": "Tawanan yang Minta Tambah", "jika": "sekte:bertahan:1", "di": "rumah", "sekali": true, "isi": [
		"Tujuh tawanan dari pertempuran terakhir duduk di gudang kosong. Yang paling besar mengangkat mangkuknya dengan dua tangan. \"Maaf. Boleh tambah? Di sana kami makan sehari sekali.\"",
		{"pilih": [
			{"t": "Kasih makan sampai kenyang, lalu pulangkan.", "barang": {"beras": -15}, "nama": 4, "isi": ["Mereka pulang membawa bekal dan cerita. Di seberang perbatasan, sekarang ada orang yang bertanya kenapa mereka berperang melawan yang masakannya seenak itu."]},
			{"t": "Yang mau, boleh tinggal dan berjaga di sini.", "barang": {"beras": -20}, "prajurit": 5, "setia": -3, "isi": ["Lima tinggal. Murid-muridmu makan sambil melirik mereka. Bulan lalu mereka masih saling lempar tombak."]},
			{"t": "Minta tebusan.", "uang": 170, "nama": -3, "isi": ["Tebusannya dibayar, sangat lambat, dalam recehan. Baru kemudian kamu tahu yang mengumpulkannya bukan sekte mereka, tapi keluarga mereka."]}]}]},

	"tangan_satu": {"judul": "Prajurit Bertangan Satu", "jika": "sekte:bertahan:1 & sekte:murid:10", "di": "rumah", "sekali": true, "siapa": "", "isi": [
		"Kapten Bo kehilangan tangan kanannya waktu menjaga gerbangmu. Pagi ini dia datang mengembalikan seragam, sudah dicuci. \"Barak butuh orang yang utuh, Ketua,\" katanya, ringan sekali.",
		{"pilih": [
			{"t": "Barak butuh orang yang mengajari cara pulang hidup-hidup.", "uang": -60, "setia": 6, "isi": ["Dia mengajar dengan tangan kiri dan suara keras. Pelajaran pertamanya: cara lari yang benar. Murid-murid tertawa. Dia tidak."]},
			{"t": "Pakai tangan besi. Kutempa yang terbaik.", "barang": {"ore": -20}, "nama": 2, "prajurit": 1, "isi": ["Tangan besinya bisa memegang tombak, membuka kacang, dan mengetuk kepala orang yang melamun. Dia kembali ke gerbang di hari yang sama."]},
			{"t": "Terima kasih, Kapten. Pulanglah, istirahat.", "nama": 1, "setia": -1, "isi": ["Kamu bermaksud baik. Dia memberi hormat dengan tangan yang salah, dan baru sadar di tengah jalan."]}]}]},

	"surat_prajurit": {"judul": "Dua Puluh Surat dalam Semalam", "jika": "sesudah:malam_obor & sekte:prajurit:20", "di": "rumah", "jeda": 90, "isi": [
		"Sebagian besar prajuritmu tidak bisa menulis. Malam ini mereka berbaris di depan ruang kerjamu, membawa kertas kosong dan wajah malu. Mereka ingin mengirim surat ke rumah.",
		{"pilih": [
			{"t": "Aku yang menulis. Satu-satu, ceritakan.", "barang": {"kertas": -4}, "setia": 6, "nama": -1, "isi": ["Isinya hampir sama semua: aku sehat, makannya enak, jangan khawatir. Yang nomor sembilan belas minta kamu menulis 'maaf' tiga kali. Kamu tidak bertanya. Rapat paginya kamu tertidur."]},
			{"t": "Buka kelas menulis untuk mereka.", "uang": -50, "nama": 3, "setia": 2, "isi": ["Tiga minggu kemudian surat pertama ditulis sendiri. Hurufnya besar dan miring. 'IBU INI AKU YANG MENULIS'. Cuma itu, satu halaman penuh."]},
			{"t": "Surat bisa bocor ke musuh. Tunda dulu.", "setia": -4, "resah": -2, "prajurit": 1, "isi": ["Alasanmu benar. Mereka memberi hormat dan melipat kertasnya, dan malam itu barak gelap lebih cepat."]}]}]},

	"pengungsi": {"judul": "Orang-orang di Kaki Gunung", "jika": "sesudah:tetangga_baru & sekte:bangunan:aula:3", "di": "rumah", "genting": true, "jeda": 100, "isi": [
		"Kira-kira seratus orang duduk di kaki gunung. Kampung mereka jadi medan perang dua sekte yang bahkan tidak mereka kenal namanya. Mereka membawa panci, kakek, dan satu pintu. Tidak ada yang bisa menjelaskan kenapa pintu.",
		{"pilih": [
			{"t": "Buka gerbang. Semuanya masuk.", "barang": {"beras": -60}, "nama": 6, "setia": -2, "nanti": {"kampung_baru": 14}, "isi": ["Semua kamar jadi sempit dan semua bubur jadi encer. Tidak ada yang tidur di luar malam itu."]},
			{"t": "Yang kuat boleh tinggal dan bekerja.", "barang": {"beras": -20}, "prajurit": 6, "nama": -2, "isi": ["Enam pemuda naik. Yang lain mengemasi pancinya. Pintu itu juga dibawa pergi."]},
			{"t": "Kirim makanan dan tunjukkan jalan ke Jade River.", "barang": {"beras": -30}, "nama": 2, "resah": 1, "isi": ["Mereka berterima kasih dan berjalan ke selatan. Dari menara, barisannya kelihatan sampai sore."]},
			{"t": "Kita tidak sanggup. Tutup gerbangnya.", "setia": -3, "nama": -5, "isi": ["Besok paginya mereka sudah tidak ada. Tertinggal pintu itu, berdiri sendiri di tengah rumput, tertutup."]}]}]},
	"kampung_baru": {"judul": "Kampung Pintu", "bobot": 0, "di": "rumah", "isi": [
		"Para pengungsi sudah membangun kampung di lereng bawah. Rumah pertama dibangun mengelilingi pintu yang mereka bawa dulu. Seorang nenek datang mewakili mereka.",
		"\"Kami mau membayar, Ketua, tapi yang kami punya cuma tangan. Bilang saja, tangan ini mau dipakai apa.\"",
		{"pilih": [
			{"t": "Bangun sawah bersama kami.", "barang": {"beras": 60}, "setia": 1, "isi": ["Sawahnya jadi dalam sebulan. Panen pertamanya tepat sebanyak yang dulu mereka makan, ditambah satu karung. Nenek itu yang menghitung."]},
			{"t": "Ada yang mau jadi murid?", "calon": {"nama": "Nan Er", "jk": "p", "bakat": 58, "akar": "api", "asal": "petani", "umur": 23, "riwayat": ["Memanggul pintu rumahnya dari kampung yang terbakar sampai ke Cloudrest."]}, "setia": -1, "isi": ["Seorang gadis dua puluhan maju sebelum pertanyaanmu selesai. Dia yang memanggul pintu itu sepanjang jalan. \"Itu pintu rumahku,\" katanya. \"Cuma itu yang nggak terbakar.\""]},
			{"t": "Pakai untuk hidup tenang. Itu saja.", "nama": 3, "resah": -4, "isi": ["Nenek itu diam lama, lalu memukul lenganmu pelan. Sejak itu tiap malam ada lampu di Kampung Pintu, dan pintunya, kata orang, tidak pernah dikunci."]}]}]},

	"pedagang_senjata": {"judul": "Harga Khusus untuk Dua Pihak", "jika": "sesudah:tetangga_baru", "di": "rumah", "jeda": 90, "isi": [
		"Seorang pedagang menggelar tombak di aulamu. Tajam, murah, siap antar. Xiaoman menarik lengan bajumu dan menunjuk peti sebelahnya: di situ ada label nama sekte lain.",
		{"pilih": [
			{"t": "Beli semuanya, termasuk yang untuk mereka.", "uang": -190, "prajurit": 6, "nama": 1, "isi": ["Pedagang itu gembira sekali. Sekte sebelah menunggu kiriman yang tidak pernah datang, dan enam orang datang melamar karena mendengar tombaknya bagus."]},
			{"t": "Kamu menjual ke dua pihak sekaligus?", "nama": 2, "resah": -1, "isi": ["\"Tiga,\" katanya jujur. \"Yang ketiga itu yang membuat perban.\" Kamu mengantarnya sampai gerbang sendiri, supaya yakin dia pergi."]},
			{"t": "Boleh. Tapi komisinya buatku.", "uang": 130, "nama": -5, "setia": -3, "isi": ["Uangnya masuk. Beberapa minggu kemudian, seorang muridmu membawa pulang tombak rampasan. Capnya kamu kenal."]}]}]},

	"dua_penjaga": {"judul": "Penjaga dari Seberang", "jika": "sesudah:tetangga_baru & sekte:wilayah:3", "di": "daerah", "sekali": true, "isi": [
		"Di perbatasan, penjagamu dan penjaga sekte sebelah ketahuan main catur bersama. Papannya digambar tepat di garis batas. Masing-masing duduk di tanahnya sendiri.",
		"\"Kami tidak membocorkan apa-apa, Ketua!\" kata penjagamu. \"Kecuali kudanya,\" kata yang seberang. \"Dia selalu membocorkan kudanya.\"",
		{"pilih": [
			{"t": "Lanjutkan. Siapa yang menang?", "resah": -4, "setia": 2, "nama": -1, "isi": ["Ternyata skornya sudah seratus dua belas lawan seratus sebelas. Perbatasan itu yang paling tenang di seluruh benua. Seorang perwira tua menganggapnya aib."]},
			{"t": "Ganti dengan penjaga yang lebih tegas.", "nama": 2, "resah": 3, "setia": -2, "isi": ["Penjaga baru berdiri tegap menatap ke depan. Yang di seberang juga diganti. Seminggu kemudian ada yang melempar batu, tidak jelas siapa duluan."]},
			{"t": "Biar kuajari satu langkah.", "setia": 3, "uang": -10, "isi": ["Penjagamu menang tiga kali berturut-turut sampai kamu ketahuan memberi kode dari balik pohon. Kamu didenda satu kendi arak oleh kedua belah pihak."]}]}]},

	"panji_robek": {"judul": "Panji yang Dijahit Terbalik", "jika": "sekte:menang:1 & sekte:bangunan:barak:1", "di": "rumah", "sekali": true, "siapa": "gutao", "isi": [{"gambar": "cg_p_menang"},
		"Panji sekte robek di pertempuran terakhir. Pasukan menjahitnya sendiri. Lambangnya terbalik, benangnya merah muda, dan di pojoknya ada gambar ayam. Besok ada tamu.",
		{"pilih": [
			{"t": "Kibarkan yang itu. Yang tinggi.", "setia": 6, "nama": -3, "isi": [{"w": "", "t": "Tamunya bertanya apa arti ayam itu. Seorang prajurit menjawab dengan sangat serius, \"Jenderal kami.\" Kamu tidak membetulkan."}]},
			{"t": "Pesan yang baru. Yang ini simpan di aula leluhur.", "uang": -70, "nama": 2, "setia": 2, "isi": ["Yang baru bagus. Kucatat harganya. Yang lama kugantung di tempat yang tidak kena matahari. Itu tidak kucatat."]},
			{"t": "Jangan pasang apa-apa sampai rapi.", "setia": -3, "uang": 20, "isi": ["Hemat. Mereka bertanya apa salahnya jahitan itu. Kujawab, lambangnya. Mereka bilang, kan kami melihatnya dari bawah."]}]}]},

	"lagu_barak": {"judul": "Lagu Tentang Ketua", "jika": "sekte:prajurit:30 & sesudah:sekutu_pertama", "di": "rumah", "sekali": true, "isi": [
		"Dari barak terdengar nyanyian. Kamu mendekat, terharu, sampai liriknya jelas. Lagunya tentang kamu. Iramanya mars. Isinya tentang waktu kamu tersandung di tangga aula saat upacara.",
		{"pilih": [
			{"t": "Masuk dan nyanyikan bait yang belum mereka tahu.", "setia": 6, "nama": -3, "isi": ["Kamu menambahkan kejadian dengan ember. Hening dua detik, lalu barak runtuh oleh tawa. Lagu itu sekarang dua belas bait dan sudah sampai ke Dewmarket."]},
			{"t": "Batuk keras-keras dari luar.", "setia": -1, "nama": 1, "isi": ["Lagunya berubah di tengah nada menjadi pujian tentang kegagahanmu. Rimanya dipaksakan. Kamu memberi mereka nilai enam."]},
			{"t": "Pergi diam-diam. Biarkan mereka.", "setia": 2, "isi": ["Kamu bersenandung sepanjang jalan ke rumah. Kakimu berjalan mengikuti irama. Di tangga aula, kamu tersandung."]}]}]},
}
