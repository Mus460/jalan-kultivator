extends RefCounted
## Kejadian rumah tangga dan anak; "@pasangan" = penutur pasangan pemain. Format: logic/sekte/peristiwa.gd.
const P := {
	"bubur_gosong": {"judul": "Sarapan Berwarna Hitam", "jika": "sekte:menikah:1", "di": "rumah", "jeda": 72, "isi": [
		"{pasangan} bangun lebih dulu dan membuatkanmu sarapan. Baunya sudah sampai ke arena. Di mangkuk ada sesuatu yang hitam, mengilap, dan mungkin tadinya bubur.",
		{"w": "@pasangan", "t": "Aku sudah ikuti resepnya, kok. Kayaknya. Bagaimana?", "r": "senyum"},
		{"pilih": [
			{"t": "Habiskan sampai mangkuknya bersih.", "nama": -1, "setia": 3, "isi": ["Kamu menghabiskannya. {pasangan} terharu, lalu mencicipi sisa di panci, lalu memukul lenganmu. \"Kenapa nggak bilang!\" Rapat pagi kamu pimpin dengan gigi hitam."]},
			{"t": "Ini gosong. Sini, kita masak lagi berdua.", "barang": {"beras": -4}, "setia": 4, "isi": ["Percobaan kedua terlalu asin. Yang ketiga lumayan. Murid-murid yang lewat pura-pura tidak melihat ketua mereka tertawa dengan muka penuh tepung."]},
			{"t": "Ajak makan di Dewmarket saja.", "uang": -40, "nama": 2, "isi": ["Kalian sarapan mi di pinggir jalan sambil menonton pasar buka. Pemilik warung menolak dibayar, kalian memaksa, dan akhirnya uangnya diselipkan di bawah mangkuk."]}]}]},

	"hari_penting": {"judul": "Kamu Lupa Ini Hari Apa", "jika": "sekte:menikah:1", "di": "rumah", "jeda": 96, "isi": [
		{"w": "@pasangan", "t": "Hari ini hari apa, ya?"},
		"Nada suaranya ringan. Terlalu ringan. Di belakangnya, Old Gu menggeleng pelan sambil menunjuk kalender, tapi terhalang pot bunga.",
		{"pilih": [
			{"t": "Aku lupa. Maaf. Hari apa?", "nama": -1, "setia": 2, "isi": [{"w": "@pasangan", "t": "Hari pertama kali kita makan bareng. Yang kamu ketumpahan sup itu. Sudah, aku juga baru ingat tadi pagi, kok."}, "Kalian tertawa. Malamnya kamu ketumpahan sup lagi, kali ini sengaja, dan seorang tamu ikut kecipratan."]},
			{"t": "Aku ingat, dong! Kejutannya nanti malam!", "uang": -80, "setia": 3, "isi": ["Kamu punya enam jam. Seluruh sekte dikerahkan: lentera, kue, lagu. Hari itu ternyata hari pertama kalian makan bersama. Kuenya bertulisan 'SELAMAT'. Selamat apa, tidak ada yang berani menulis."]},
			{"t": "Hari... panen?", "barang": {"beras": 20}, "setia": -1, "isi": ["Kamu menghabiskan sisa hari itu di sawah. Panennya bagus. Malamnya ada selimut tambahan di kursi ruang kerjamu, terlipat rapi, dengan bantal."]}]}]},

	"kencan_batal": {"judul": "Janji Melihat Bintang", "jika": "sekte:menikah:1 & sekte:murid:12", "di": "rumah", "sekali": true, "genting": true, "isi": [
		"Kamu sudah berjanji pada {pasangan}: malam ini, cuma berdua, melihat bintang dari puncak. Sudah tiga kali batal. Baru dua langkah dari pintu, Old Gu datang berlari. Selama ini kamu belum pernah melihat dia berlari.",
		{"w": "gutao", "t": "Saluran air utama jebol. Sawah bawah bisa habis malam ini."},
		{"pilih": [
			{"t": "Old Gu, tolong urus. Malam ini aku berjanji.", "barang": {"beras": -30}, "setia": 1, "nanti": {"bintang_lagi": 15}, "isi": [{"w": "gutao", "t": "...Baik. Aku memang lebih mengerti salurannya. Pergilah."}, "Bintangnya banyak sekali. {pasangan} tertidur di bahumu sebelum hitungan keempat puluh. Kamu tidak bergerak sampai pagi, dan lenganmu mati rasa sampai siang."]},
			{"t": "Maaf. Sawah itu makanan semua orang.", "setia": 4, "nama": 1, "isi": [{"w": "@pasangan", "t": "Aku tahu. Makanya aku sudah bawa sekop."}, "Kalian berdua berlumpur sampai dada. Menjelang subuh, dari dalam parit, kalian melihat bintang terakhir."]}]}]},
	"bintang_lagi": {"judul": "Yang Tidak Kamu Tahu Malam Itu", "bobot": 0, "di": "rumah", "sekali": true, "isi": [
		"Kamu baru tahu hari ini. Waktu kamu melihat bintang, Old Gu berdiri di dalam saluran yang jebol semalaman bersama belasan murid. Umurnya hampir tujuh puluh. Sejak itu dia batuk dan menyembunyikannya.",
		{"w": "gutao", "t": "Siapa yang cerita? Sudahlah. Aku pernah muda, dan tidak pernah sempat melihat bintang dengan siapa pun. Itu kerugian yang tidak ada kolomnya."},
		{"pilih": [
			{"t": "Istirahat seminggu. Ini perintah ketua.", "barang": {"beras": -15}, "setia": 4, "isi": ["Tanpa Old Gu, gudang kacau dalam dua hari. Di hari ketiga dia mengurusnya diam-diam dari tempat tidur lewat jendela, pakai teriakan."]},
			{"t": "Malam ini kita bertiga ke puncak.", "nama": 1, "setia": 2, "isi": ["Dia menolak empat kali. Di puncak dia duduk tegak dengan tangan di lutut dan menghitung bintang dengan suara pelan, supaya bisa dicatat."]}]}]},

	"rumah_sendiri": {"judul": "Pertanyaan Bibi-Bibi Desa", "jika": "sendiri & !sekte:menikah:1", "di": "rumah", "sekali": true, "isi": [
		"Lima bibi dari desa bawah datang membawa kue, senyum, dan gulungan berisi lukisan calon jodoh. \"Ketua kan masih sendiri,\" kata yang tertua. \"Rumah sebesar ini, sepi amat.\" Tepat waktu itu tiga murid berlari lewat dikejar ayam.",
		{"pilih": [
			{"t": "Sepi dari mana, Bi? Ayo ikut makan malam.", "barang": {"beras": -8}, "setia": 5, "isi": ["Makan malam itu ada tujuh percakapan sekaligus, satu perkelahian sendok, dan satu lagu. Bibi-bibi pulang agak pusing. Lukisannya ditinggal, dipakai Xiaoman jadi sasaran lempar kacang."]},
			{"t": "Aku bahagia begini, Bi. Sungguh.", "nama": 2, "isi": ["Yang tertua menatapmu lama. \"Iya,\" katanya akhirnya. \"Kelihatan, kok.\" Dia mengambil kembali gulungannya, dan meninggalkan kuenya."]},
			{"t": "Kue ini enak. Bibi mau berjualan di pasarku?", "uang": 60, "nama": -1, "isi": ["Mereka lupa soal jodoh dalam sekejap. Kiosnya buka lusa. Tapi di sana, sambil membungkus kue, mereka menceritakan urusanmu kepada setiap pembeli."]}]}]},

	"anak_pertanyaan": {"judul": "Pertanyaan Sebelum Tidur", "jika": "sesudah:rumah_tangga", "anak": ["kecil"], "di": "rumah", "jeda": 40, "isi": [
		"{anak} seharusnya sudah tidur sejam yang lalu. Dari balik selimut terdengar suara kecil. \"Kalau orang mati, dia tahu nggak kalau dia sudah mati?\"",
		{"pilih": [
			{"t": "Aku juga tidak tahu. Menurutmu bagaimana?", "kasih": 8, "nama": -1, "isi": ["Kata {anak}, mungkin orang mati mengira mereka sedang menunggu giliran main. Kalian membahasnya sampai larut, dan besoknya kamu memimpin upacara sambil menguap."]},
			{"t": "Tidur dulu. Besok kita bahas.", "kasih": -2, "setia": 1, "isi": ["Paginya dia sudah lupa. Kamu belum. Kamu memikirkannya seharian, dan tidak menemukan jawaban yang lebih bagus daripada diam."]},
			{"t": "Panggil Old Gu. Dia tahu segalanya.", "kasih": 3, "isi": [{"w": "gutao", "t": "Mereka tahu selama masih ada yang menyebut namanya. Makanya aku menghafal semua papan nama. Sekarang tidur. Lampu itu ada biayanya."}]}]}]},

	"anak_berkelahi": {"judul": "Dipanggil Guru Sekolah", "jika": "sekte:bangunan:sekolah:1", "anak": ["kecil"], "di": "rumah", "jeda": 60, "isi": [
		"Guru Little School memanggilmu. {anak} duduk di kursi kecil dengan dahi benjol. Di seberangnya ada anak tukang kayu dengan hidung disumbat kapas.",
		"\"Dia bilang aku menang karena anak ketua,\" kata {anak}. \"Terus kubilang nggak. Terus dia bilang iya. Terus, ya, gitu.\"",
		{"pilih": [
			{"t": "Minta maaf berdua, lalu sapu kelas berdua.", "kasih": 3, "nama": 2, "isi": ["Sapunya cuma satu, jadi mereka rebutan. Sorenya mereka pulang sambil berangkulan, sudah punya markas rahasia dan kata sandi."]},
			{"t": "Mulai besok tidak ada yang tahu kamu anak ketua.", "kasih": -5, "setia": 3, "isi": ["{anak} dipindah ke kelas lain memakai nama samaran. Dia menang dan kalah seperti anak lain. Tapi waktu mengambil rapor, dia tidak boleh memanggilmu, dan dia sedih soal itu."]},
			{"t": "Anak tukang kayu itu berani. Aku suka.", "kasih": -2, "setia": 2, "nama": 1, "isi": ["Ayahnya datang sambil gemetar untuk minta maaf, dan pulang membawa pesanan dua puluh meja. {anak} cemberut sampai makan malam, lalu mengaku anak itu memang lucu."]}]}]},

	"anak_kabur": {"judul": "Surat di Atas Bantal", "anak": ["remaja"], "di": "rumah", "genting": true, "sekali": true, "isi": [
		"Di atas bantal {anak} ada surat: 'Aku pergi melihat dunia. Jangan dicari. Aku bawa roti. Rotinya kurang, jadi mungkin aku pulang hari Kamis.'",
		{"pilih": [
			{"t": "Ikuti diam-diam dari jauh.", "kasih": 6, "nama": -2, "isi": ["Selama tiga hari kamu jadi semak-semak, tukang sayur, dan sekali jadi patung. Hari Kamis {anak} pulang. \"Dunia aman-aman saja,\" lapornya. \"Banyak patung.\""]},
			{"t": "Jemput sekarang juga.", "kasih": -8, "setia": 2, "isi": ["Ketemunya di jembatan, sedang menghitung sisa roti. Dia tidak membantah. Itu yang bikin perjalanan pulang terasa panjang."]},
			{"t": "Percaya. Tunggu sampai Kamis.", "kasih": 12, "setia": -2, "isi": ["Kamu tidak tidur sampai Kamis, dan semua orang di dekatmu ikut menderita. {anak} muncul di gerbang saat matahari terbenam, dengan sepatu jebol dan cerita yang tidak habis sebulan."]}]}]},

	"anak_cita_cita": {"judul": "Mau Jadi Apa Nanti", "anak": ["remaja"], "di": "rumah", "sekali": true, "isi": [
		"{anak} meletakkan pedang latihannya di mejamu. Pelan, tapi jelas sudah dipikirkan lama. \"Aku nggak mau jadi pendekar. Aku mau membuat roti.\" Dia menunggu, seperti menunggu petir.",
		{"pilih": [
			{"t": "Roti yang bagaimana? Coba buatkan aku.", "kasih": 15, "barang": {"beras": -10}, "isi": ["Rotinya keras seperti batu bata. Kamu menghabiskannya. Yang kedua sudah seperti kayu. Yang kesepuluh, Old Gu meminta tambah dan tidak mencatatnya sebagai kerugian."]},
			{"t": "Latihan tetap jalan. Rotinya sesudah itu.", "kasih": -3, "setia": 2, "nama": 1, "isi": ["Dia menurut. Sekarang ada pendekar muda yang memukul adonan dengan jurus telapak tangan. Rotinya mengembang luar biasa. Senyumnya agak lelah."]},
			{"t": "Setelah semua yang kubangun ini?", "kasih": -15, "nama": 3, "isi": ["Kamu menyesal bahkan sebelum kalimatnya selesai. {anak} mengambil pedangnya lagi. Tamu-tamu memuji betapa patuhnya anakmu."]}]}]},

	"anak_demam_takut": {"judul": "Hantu di Bawah Ranjang", "anak": ["kecil"], "di": "rumah", "sekali": true, "isi": [
		"Jam dua pagi, {anak} berdiri di sebelah ranjangmu, menatap wajahmu dari jarak sejengkal. \"Ada hantu di bawah ranjangku. Dia kedinginan.\"",
		"Kamu memeriksanya. Memang ada hantu. Kecil, tembus pandang, dan menggigil. Dia melambai dengan sopan.",
		{"pilih": [
			{"t": "Kasih dia selimut.", "kasih": 6, "setia": -1, "barang": {"kulit": -2}, "isi": ["Hantu itu tinggal sampai musim berganti. Kadang murid-murid mendengar dua anak tertawa di kamar yang isinya satu. Mereka berjalan lebih cepat."]},
			{"t": "Tanyakan rumahnya di mana, lalu antar.", "kasih": 4, "nama": 3, "isi": ["Rumahnya sudah jadi sawah. Kalian bertiga berdiri di pinggirnya sampai fajar, dan waktu matahari muncul tinggal kalian berdua. {anak} melambai ke arah sawah itu lama sekali."]},
			{"t": "Jimat penolak hantu. Beres.", "kasih": -5, "barang": {"jim1": 1}, "isi": ["Muridmu membuat dua jimat dan memakai satu. Bawah ranjang itu kosong. {anak} tidak takut lagi, tapi juga tidak mau bicara denganmu saat sarapan. \"Dia cuma kedinginan,\" katanya."]}]}]},
}
