extends RefCounted
## Kejadian tentang murid. Format: logic/sekte/peristiwa.gd.
const P := {
	"murid_mencuri": {"judul": "Laci Kas yang Terbuka", "jika": "sesudah:tiga_orang & sekte:murid:4", "di": "rumah", "sekali": true, "orang": true, "genting": true, "isi": [
		"Old Gu menangkap {murid} di depan laci kas, tengah malam, dengan segenggam spirit stone. Dia tidak lari. Dia malah kelihatan lega karena ketahuan.",
		"\"Ibu sakit, Master. Obatnya mahal. Aku mau bilang, tapi tiap pagi lihat Master sibuk terus, jadinya kutunda. Terus tadi sore ada surat lagi.\"",
		{"w": "gutao", "t": "Jumlahnya kecil. Tapi yang kecil juga tetap dicatat."},
		{"pilih": [
			{"t": "Bawa uangnya. Pulang dulu, rawat ibumu.", "uang": -120, "orang": {"setia": 10, "riwayat": "Tertangkap mencuri untuk obat ibunya, dan diizinkan pulang membawa uangnya."}, "nanti": {"murid_pulang": 11}, "isi": ["{murid} membungkuk sampai dahinya menyentuh lantai. Beberapa murid lain bergumam di belakang: enak ya, mencuri malah dikasih."], "setia": -2},
			{"t": "Aturan tetap aturan. Sebulan membersihkan jamban.", "setia": 2, "orang": {"setia": -15, "jasa": 5}, "isi": ["Hukumannya dijalani tanpa mengeluh. Yang lain jadi segan, dan Old Gu menemukan surat dari ibunya, terlipat rapi di tempat sampah."]},
			{"t": "Kamu tidak bisa tinggal di sini lagi.", "setia": -3, "nama": 2, "orang": {"pergi": true}, "isi": ["Dia berjalan turun gunung sebelum fajar. Di atas bantalnya ada jubah murid, sudah dicuci dan dilipat. Orang di Dewmarket bilang sekte ini tegas."]}]}]},
	"murid_pulang": {"judul": "Yang Kembali Naik Gunung", "bobot": 0, "sekali": true, "di": "rumah", "orang": true, "isi": [
		"{murid} kembali. Bajunya penuh debu, dan di punggungnya ada bakul besar yang ditutup kain.",
		"\"Ibu sudah bisa jalan, Master. Katanya aku tidak boleh pulang ke sini dengan tangan kosong. Ini acar buatannya. Banyak sekali. Aku sudah bilang kebanyakan, tapi Ibu itu kalau berterima kasih memang tidak bisa sedikit.\"",
		{"pilih": [
			{"t": "Panggil semuanya. Malam ini kita makan acar.", "setia": 5, "isi": ["Acarnya asam luar biasa. Semua orang meringis, semua orang menambah. Yang dulu bergumam di belakang sekarang duduk paling dekat dengan {murid}."]},
			{"t": "Ibumu boleh tinggal di desa bawah, dekat sini.", "uang": -60, "orang": {"setia": 20, "riwayat": "Ibunya pindah ke desa di kaki Cloudrest."}, "nama": 2, "isi": ["Seminggu kemudian ada warung kecil di kaki gunung. Menunya cuma acar. Ramai."]}]}]},

	"dua_murid_berkelahi": {"judul": "Hidung Berdarah di Arena", "jika": "sekte:murid:6", "di": "rumah", "orang": true, "jeda": 60, "isi": [
		"{murid} berkelahi dengan teman sekamarnya. Bukan latihan, sungguhan. Sebabnya: siapa yang menghabiskan selai persik.",
		{"pilih": [
			{"t": "Dua-duanya duduk. Cerita, bergantian.", "setia": 2, "isi": ["Ternyata bukan soal selai. Yang satu baru gagal naik tingkat, yang satu lupa menghiburnya. Butuh dua jam. Selainya, ternyata, dimakan kelinci."]},
			{"t": "Selesaikan di arena, pakai aturan.", "orang": {"luka": 2, "jasa": 6, "setia": 4, "riwayat": "Duel resmi memperebutkan selai persik."}, "isi": ["Pertandingannya seru, penontonnya banyak, dan keduanya tumbang bersamaan. Mereka dirawat di ranjang bersebelahan dan berbagi bubur."]},
			{"t": "Satu asrama lari keliling gunung.", "setia": -4, "nama": 1, "uang": 40, "isi": ["Mereka berlari sampai bintang keluar sambil memunguti kayu bakar untuk dijual. Pedagang yang lewat kagum: disiplin sekali sekte ini. Yang berlari tidak sependapat."]}]}]},

	"murid_menyerah": {"judul": "Tas di Depan Pintu", "jika": "sekte:murid:5", "di": "rumah", "orang": true, "genting": true, "jeda": 90, "isi": [
		"Pagi-pagi sekali {murid} duduk di tangga dengan tas yang sudah dikemas.",
		"\"Aku sudah berusaha, Master. Yang masuk belakangan sudah melewatiku semua. Kayaknya aku memang nggak ada bakatnya. Daripada menghabiskan beras...\"",
		{"pilih": [
			{"t": "Duduk dulu. Ceritakan, kenapa dulu kamu datang ke sini?", "orang": {"setia": 14, "jasa": 2, "riwayat": "Hampir pergi, tapi tidak jadi."}, "barang": {"teh": -2}, "isi": ["\"Karena... karena waktu itu aku lihat orang terbang, terus aku nangis, nggak tahu kenapa.\" Tehnya habis tiga teko. Tasnya dibawa masuk lagi."]},
			{"t": "Kulatih sendiri kamu, tiap subuh, sebulan ini.", "setia": -3, "orang": {"bakat": 3, "setia": 8, "luka": 3, "riwayat": "Dilatih langsung oleh Ketua sebulan penuh."}, "isi": ["Dia muntah di hari pertama, pingsan di hari ketiga, dan tersenyum di hari kesembilan. Murid lain iri setengah mati."]},
			{"t": "Pergilah dengan tenang. Pintunya tidak dikunci.", "nama": 3, "orang": {"pergi": true}, "isi": ["Kamu mengantarnya sampai kaki gunung dan memberinya bekal. Beberapa bulan kemudian, warung mi di Dewmarket memasang papan: 'Diajari hidup sabar di Cloudrest'."]}]}]},

	"judi_dadu": {"judul": "Kasino di Kolong Asrama", "jika": "sesudah:dewmarket & sekte:murid:7 & sekte:tokoh:xiaoman:1", "di": "rumah", "siapa": "xiaoman", "sekali": true, "isi": [
		{"w": "", "t": "Di kolong asrama ada tikar, lampu, dua belas murid, dan dadu. Bandarnya menoleh, melihatmu, lalu tersenyum lebar sekali."},
		"Master! Ini, anu, latihan peluang. Pelajaran hitungan. Dadunya cuma alat peraga.",
		{"pilih": [
			{"t": "Aku ikut main. Taruhannya jaga malam.", "setia": 6, "nama": -2, "isi": [{"acak": [[1, [{"w": "", "t": "Kamu kalah sebelas kali berturut-turut dan jaga malam sebelas hari. Tidak ada yang pernah melihat murid-murid sebahagia itu."}]], [1, [{"w": "", "t": "Kamu menang terus sampai Xiaoman memeriksa dadumu, lalu lengan bajumu, lalu kursimu."}, {"w": "xiaoman", "t": "Master curang! Aku tahu Master curang, cuma aku nggak tahu caranya! Ajarin!", "r": "kaget"}]]]}]},
			{"t": "Sita dadunya dan uang taruhannya.", "uang": 80, "setia": -4, "isi": ["Yah... Padahal aku lagi menang. Maksudku, padahal pelajarannya lagi seru."]},
			{"t": "Xiaoman, periksa. Dadunya berat sebelah, kan?", "setia": 2, "nama": 1, "isi": [{"w": "", "t": "Dua belas kepala menoleh serentak ke Xiaoman. Uangnya kembali ke pemiliknya dalam sepuluh hitungan."}, "Master jahat. Aku kagum, tapi Master jahat."]}]}]},

	"pembajak_murid": {"judul": "Tamu yang Terlalu Ramah", "jika": "sesudah:tujuh & sekte:murid:8", "di": "rumah", "orang": true, "genting": true, "jeda": 80, "isi": [
		"Seorang pria berjubah mahal ketahuan mengobrol dengan {murid} di belakang gudang. Dia dari sekte besar, katanya cuma lewat. Di tangannya ada kontrak dan sekotak pil.",
		"\"Muridmu ini berbakat,\" katanya santai. \"Di tempat kami dia dapat kamar sendiri. Ayolah, Ketua, jangan menghalangi masa depan anak orang.\"",
		{"pilih": [
			{"t": "{murid}, kamu yang memutuskan. Aku tidak akan marah.", "isi": [{"acak": [
				[3, [{"w": "", "t": "{murid} menatap kontrak itu lama, lalu mengembalikannya. \"Kamar sendiri itu sepi,\" katanya. Pria itu pulang membawa pilnya.", "orang": {"setia": 20, "riwayat": "Menolak kontrak sekte besar."}, "setia": 3}]],
				[1, [{"w": "", "t": "{murid} menangis waktu berpamitan, tapi tetap pergi. Seminggu kemudian datang uang kiriman pertamanya, dengan catatan: 'untuk beras yang kuhabiskan'.", "orang": {"pergi": true}, "uang": 200}]]]}]},
			{"t": "Pukul gong. Tunjukkan jalan keluar kepada tamu kita.", "setia": 4, "nama": -3, "isi": ["Dia turun gunung lebih cepat daripada naiknya. Besoknya beredar cerita bahwa Cloudrest mengurung muridnya."]},
			{"t": "Naikkan jatah {murid}, sekarang juga.", "uang": -110, "orang": {"setia": 12}, "setia": -2, "isi": ["Pria itu mengangkat bahu dan pergi. {murid} senang. Yang lain mulai bertanya, kira-kira ada tamu ramah lagi tidak minggu depan."]}]}]},

	"murid_diari": {"judul": "Buku Harian yang Tertukar", "jika": "sekte:murid:6", "di": "rumah", "orang": true, "sekali": true, "isi": [
		"Di antara laporan panen ada buku harian {murid}. Terselip, tidak sengaja. Halaman yang terbuka berbunyi: 'Hari ini Master salah menyebut namaku lagi. Yang keempat.'",
		{"pilih": [
			{"t": "Tutup bukunya, kembalikan diam-diam.", "orang": {"setia": 5}, "isi": ["Kamu menaruhnya di bawah pintu. Besoknya, waktu absen, kamu menyebut namanya dengan benar dan sedikit terlalu keras. {murid} menatapmu curiga seharian."]},
			{"t": "Baca terus. Ketua harus tahu isi hati muridnya.", "setia": 4, "orang": {"setia": -12}, "isi": ["Kamu jadi tahu: bubur terlalu encer, latihan terlalu pagi, dan semua orang rindu rumah di hari hujan. Kamu memperbaiki semuanya. Tapi {murid} tahu dari mana kamu tahu."]},
			{"t": "Hafalkan semua nama murid malam ini juga.", "setia": 3, "nama": -1, "isi": ["Kamu begadang bersama daftar absen. Paginya semua orang disapa dengan nama lengkap. Tamu yang datang siang itu kamu sambut sambil tertidur berdiri."]}]}]},

	"murid_enam_puluh": {"judul": "Calon Murid Berumur Enam Puluh Satu", "jika": "sesudah:tiga_orang", "di": "rumah", "sekali": true, "isi": [
		"Di gerbang berdiri seorang kakek kurus membawa buntalan. Dia sudah menunggu sejak subuh, dan waktu ditanya mau menjenguk siapa, dia malah tersinggung.",
		"\"Aku mau mendaftar. Dari umur dua puluh aku mau, tapi sawah tidak ada yang mengurus. Lalu istri sakit. Lalu cucu. Sekarang semuanya sudah beres. Masih boleh, kan?\"",
		{"pilih": [
			{"t": "Boleh. Namanya siapa, Kek?", "calon": {"nama": "Bo Laoshi", "jk": "l", "bakat": 34, "akar": "tanah", "umur": 61, "asal": "petani", "riwayat": ["Menunggu empat puluh tahun sampai sawah, istri, dan cucunya beres, baru mendaftar."]}, "nama": 3, "setia": -2, "isi": ["\"Bo Laoshi,\" katanya, lalu menunduk sebentar supaya kamu tidak melihat matanya. Murid muda ada yang mengeluh harus memperlambat lari pagi."]},
			{"t": "Bukan sebagai murid. Mengurus sawah kami, mau?", "barang": {"beras": 40}, "nama": -1, "isi": ["Dia diam agak lama, lalu mengangguk. Panenmu naik. Setiap sore dia duduk di pinggir arena, menonton, meniru gerakannya sedikit-sedikit dengan tangan."]},
			{"t": "Latihannya berat, Kek. Aku tidak mau Kakek celaka.", "setia": 1, "uang": 30, "isi": ["Dia bilang mengerti, lalu meninggalkan uang persembahan yang sudah dia siapkan. Kamu menolak. Uangnya tetap dia tinggal, di bawah batu, dan dia turun pelan-pelan."]}]}]},

	"kembar_di_gerbang": {"judul": "Kembar yang Tidak Mau Dipisah", "jika": "sesudah:misi_pertama", "di": "rumah", "sekali": true, "isi": [{"gambar": "cg_p_tamu"},
		"Dua saudara kembar datang mendaftar, umur dua puluhan. Waktu diuji, bakat kakaknya luar biasa. Bakat adiknya nyaris tidak ada.",
		"\"Kami satu paket,\" kata si kakak. Si adik menendang kakinya. \"Dia bohong. Ambil dia saja, aku bisa kerja di pasar.\"",
		{"pilih": [
			{"t": "Dua-duanya masuk. Ranjangnya bersebelahan.", "calon": {"nama": "Mu Qing", "jk": "p", "bakat": 72, "akar": "angin", "asal": "pengembara", "umur": 22, "riwayat": ["Datang satu paket dengan saudari kembarnya, yang sekarang memegang dapur."]}, "barang": {"beras": -30}, "setia": 1, "isi": [{"w": "", "t": "Si adik ternyata pandai memasak. Dia diterima di dapur, dan sejak itu si kakak berlatih dua kali lebih keras karena ada yang menonton."}]},
			{"t": "Kakaknya saja. Maaf, tempat kami terbatas.", "calon": {"nama": "Mu Qing", "jk": "p", "bakat": 66, "akar": "angin", "asal": "pengembara", "umur": 22, "riwayat": ["Saudari kembarnya mendorongnya masuk gerbang, lalu pulang sendirian."]}, "nama": -3, "isi": ["Si adik mendorong punggung kakaknya ke dalam gerbang, lalu melambai sampai gerbangnya tertutup. Yang di dalam tidak bicara seharian."]},
			{"t": "Kutulis surat pengantar ke sekte yang bisa menerima dua.", "nama": 4, "hubungan": {"ninecrane": 6}, "isi": ["Nine Crane Sect menerima keduanya. He Bairong membalas suratmu dengan gambar dua bangau. Gambarnya jelek, tapi kelihatan dia senang."]}]}]},

	"ibu_di_leluhur": {"judul": "Ibu yang Datang Terlambat", "jika": "sekte:gugur:1 & sekte:bangunan:leluhur:1", "di": "rumah", "sekali": true, "isi": [
		"Seorang ibu naik ke Cloudrest membawa sepasang sepatu baru. Dia bilang kaki anaknya cepat besar, jadi sengaja dibuat longgar. Dia belum menerima suratnya.",
		"Old Gu, yang biasanya tahu harus bicara apa, melihat ke arahmu.",
		{"pilih": [
			{"t": "Antar dia sendiri ke papan nama anaknya.", "setia": 5, "isi": ["Kamu tidak pandai memilih kata, jadi kamu ceritakan saja apa adanya: dia suka mendengkur, dia selalu menyisakan daging untuk temannya. Ibunya tertawa, lalu tidak tertawa lagi. Sepatunya ditaruh di bawah papan itu."]},
			{"t": "Beri santunan, seumur hidup.", "uang": -180, "nama": 4, "isi": ["Dia menerimanya dengan dua tangan. \"Aku tidak butuh ini,\" katanya, \"tapi kalau kutolak, nanti Ketua yang sedih.\" Tiap musim dia tetap datang, menyapu depan papan nama."]},
			{"t": "Minta maaf. Berlutut di depannya.", "nama": -3, "setia": 8, "isi": ["Seorang ketua sekte berlutut di pelataran, di depan semua orang. Beberapa tamu menganggapnya memalukan. Ibu itu mengangkatmu berdiri dan membersihkan lututmu, seperti yang biasa dia lakukan."]}]}]},

	"xiaoman_copet": {"judul": "Dompet Tamu Penting", "jika": "sekte:tokoh:xiaoman:1 & sesudah:dewmarket & sekte:tetangga:redkite:1", "di": "rumah", "siapa": "xiaoman", "sekali": true, "genting": true, "isi": [
		{"w": "", "t": "Utusan Red Kite Sect baru saja pulang. Tang Xiaoman berdiri di depanmu dengan muka pucat, memegang dompet bersulam layang-layang."},
		"Sumpah, Master, ini kebiasaan tangan! Aku lagi mikirin makan siang, terus tahu-tahu sudah di sakuku! Aku sudah lama nggak begini!",
		{"pilih": [
			{"t": "Kejar dia. Kembalikan, dan minta maaf sendiri.", "hubungan": {"redkite": 5}, "setia": -1, "isi": [{"w": "", "t": "Dia berlari turun gunung. Pulangnya malam, bajunya penuh lumpur."}, "Dia nggak marah. Dia malah bilang belum pernah ketemu copet yang ngos-ngosan mengembalikan. Terus aku diajari main layangan. Jangan ketawa, Master."]},
			{"t": "Taruh di jalan, biar seolah-olah jatuh.", "setia": 3, "nama": -1, "isi": [{"w": "", "t": "Berhasil. Utusan itu menemukannya, lalu memberi upah kepada petani yang kebetulan lewat. Petani itu bercerita ke semua orang bahwa jalan ke Cloudrest berbuah dompet."}]},
			{"t": "Ada surat di dalamnya. Baca dulu.", "uang": 70, "hubungan": {"redkite": -6}, "isi": ["Isinya daftar belanja, terus puisi. Puisinya buat bangau. Aku merasa berdosa, Master. Uangnya kita simpan, tapi aku tetap merasa berdosa."]}]}]},

	"yuze_menantang": {"judul": "Tantangan Sang Jenius", "jika": "sekte:tokoh:yuze:1 & sekte:murid:6 & sekte:bangunan:arena:1", "di": "rumah", "siapa": "yuze", "jeda": 100, "isi": [
		"Master. Aku sudah menciptakan jurus baru. Aku menantangmu, sekarang, di depan semua orang.",
		{"w": "", "t": "Arena sudah penuh. Seseorang bahkan menjual kacang."},
		{"pilih": [
			{"t": "Kalahkan dia dengan satu jari.", "nama": 3, "setia": -2, "isi": [{"w": "", "t": "Satu ketukan di dahi. Ling Yuze duduk di pasir, terkejut, lalu lama tidak bangun."}, {"w": "yuze", "t": "...Baru belajar tiga hari, sih. Jurusnya.", "r": "sedih"}]},
			{"t": "Hadapi sungguhan, lalu tunjukkan celahnya.", "setia": 5, "nama": -1, "isi": [{"w": "", "t": "Pertarungannya panjang dan jelek dilihat. Kamu berhenti berkali-kali untuk membetulkan letak kakinya. Penonton bubar satu-satu. Dia tidak memperhatikan."}, {"w": "yuze", "t": "Sekali lagi! Yang tadi, yang siku itu! Eh, maksudku, kalau Master sempat.", "r": "senyum"}]},
			{"t": "Aku mengaku kalah. Hebat sekali jurusmu.", "setia": 7, "nama": -4, "isi": [{"w": "yuze", "t": "Jangan bohong! ...Memang hebat, sih. Tapi jangan bohong!", "r": "marah"}, {"w": "", "t": "Tiga hari dia berjalan dengan dagu lebih tinggi dari biasanya. Di pasar orang-orang bilang ketua Cloudrest kalah oleh muridnya sendiri."}]}]}]},

	"qian_absen": {"judul": "Dua Puluh Satu Mangkuk", "jika": "sesudah:papan_absen & !misi:absen_kurang & sekte:tokoh:qian7:1", "di": "rumah", "siapa": "qian7", "sekali": true, "isi": [
		{"w": "", "t": "Makan malam. Mangkuknya selalu kurang satu, dan yang berdiri tanpa mangkuk selalu orang yang sama. Dia sendiri yang akhirnya mencuci satu lagi, tanpa bilang apa-apa."},
		"Nggak apa-apa, Master. Aku sudah biasa kok. Lagian kalau makan belakangan, kerak nasinya buatku semua.",
		{"pilih": [
			{"t": "Buatkan mangkuk dengan namanya, taruh paling atas.", "uang": -20, "setia": 3, "isi": [{"w": "qian7", "t": "...Ini buat aku? Ada namanya. Tulisannya benar lagi.", "r": "kaget"}, {"w": "", "t": "Dia makan pelan sekali malam itu. Mangkuknya dibawa ke kamar, bukan ke rak."}]},
			{"t": "Mulai besok, semua orang menghitung mangkuk bergiliran.", "setia": 1, "nama": 1, "isi": ["Kasihan yang dapat giliran, Master. Tapi, em, terima kasih."]},
			{"t": "Kerak nasi memang paling enak. Bagi dua, ya?", "setia": 2, "isi": [{"w": "", "t": "Kalian duduk di belakang dapur memecahkan kerak nasi dengan gagang pisau. Dia ternyata lucu kalau ada yang mendengarkan."}]}]}]},

	"murid_sombong": {"judul": "Jenius Bulan Ini", "jika": "sesudah:naik_kelas & sekte:murid:12", "di": "rumah", "orang": true, "sekali": true, "isi": [
		"{murid} naik dua lapis dalam sebulan, dan sekarang tidak mau lagi mengepel. Katanya, tangan yang ditakdirkan memegang pedang langit tidak pantas memegang kain pel.",
		{"pilih": [
			{"t": "Beri dia tempat khusus dan pil terbaik.", "barang": {"p_latih": -1}, "orang": {"bakat": 6, "setia": 4, "riwayat": "Dimanja sebagai jenius bulan ini."}, "setia": -5, "isi": ["Kemajuannya makin cepat. Meja makannya juga makin sepi."]},
			{"t": "Suruh dia mengajari murid paling lambat.", "orang": {"setia": 6, "jasa": 10, "riwayat": "Mengajar murid paling lambat sampai suaranya habis."}, "setia": 2, "isi": ["Hari pertama dia berteriak. Hari kelima dia menggaruk kepala. Hari kesepuluh muridnya berhasil, dan {murid} melompat lebih tinggi daripada waktu dia sendiri yang naik lapis."]},
			{"t": "Lawan aku. Kalau menang, bebas mengepel selamanya.", "nama": 2, "orang": {"setia": -6, "luka": 1}, "isi": ["Arena jadi mengilap sekali. Dia mengepelnya dua kali, supaya tidak ada yang melihat dia menangis di putaran pertama."]}]}]},

	"boneka_qiaoqiao": {"judul": "Boneka yang Terlalu Mirip", "jika": "sekte:tokoh:fangyu:1 & sesudah:papan_absen", "di": "rumah", "siapa": "qiaoqiao", "sekali": true, "isi": [
		{"w": "", "t": "Lima murid menggiring Qiao Qiao ke mejamu. Masing-masing memegang boneka bambu dirinya sendiri, dan masing-masing tersinggung."},
		{"w": "gutao", "t": "Keluhannya sudah kudata. Hidung kebesaran, dua. Kelihatan malas, dua. Yang satu lagi protes karena bonekanya sedang tidur waktu jaga."},
		"Dia memang tidur waktu jaga.",
		{"pilih": [
			{"t": "Lain kali tanya dulu orangnya mau dibuat seperti apa.", "setia": 3, "isi": ["Sudah kutanya. Katanya, 'Yang mirip.'", {"w": "", "t": "Tidak ada yang bisa membantah. Besoknya antrean pemesan boneka lebih panjang daripada antrean makan."}]},
			{"t": "Pajang semuanya di kios. Orang luar pasti suka.", "uang": 90, "setia": -2, "isi": [{"w": "", "t": "Laku sebelum siang. Sejak itu orang di Dewmarket menyapa para murid dengan 'Oh, yang hidungnya besar, ya?'"}]},
			{"t": "Buatkan bonekaku juga, sejujur-jujurnya.", "nama": -1, "setia": 5, "isi": ["Sudah lama jadi. Aku menunggu diminta.", {"w": "", "t": "Bonekanya sedang bersemedi dengan nasi menempel di pipi. Lima orang yang tadi tersinggung tertawa sampai harus berpegangan pada meja."}]}]}]},

	"bukan_pedang": {"judul": "Tiga Pedang Patah", "jika": "sekte:bangunan:tempa:1 & sesudah:misi_pertama", "di": "rumah", "jeda": 110, "orang": true, "isi": [
		"{murid} berdiri di depan Sword Forge sejak pagi. Di kakinya ada tiga pedang latihan, dan semuanya patah di gagang.",
		{"w": "gutao", "t": "Dia memegang pedang seperti orang memegang sapu. Aku tahu, soalnya caraku memegang sapu juga begitu."},
		{"pilih": [
			{"t": "Tempakan tombak. Gagangnya kan mirip sapu.", "barang": {"ore": -4, "kayu": -1}, "orang": {"setia": 7, "jasa": 5, "riwayat": "Menaruh pedang dan memilih tombak."}, "isi": ["Besoknya {murid} menusuk sasaran tepat di tengah dari ujung halaman. Lalu dia menyapu halamannya sekalian, pakai tombak yang sama."]},
			{"t": "Pukul saja pakai palu tukang. Cocok nggak?", "orang": {"setia": 4, "luka": 1, "riwayat": "Sekali mencoba palu tukang, dan jempolnya masih ingat."}, "nama": 2, "isi": ["Sasarannya hancur, tiangnya hancur, dan jempolnya bengkak. {murid} tertawa paling keras dari semua yang menonton."]},
			{"t": "Latihan pedang lagi, seribu ayunan.", "orang": {"setia": -4, "bakat": 2, "riwayat": "Mengayun pedang seribu kali dengan gagang diikat tali."}, "isi": ["Ayunan keseribu akhirnya lurus. {murid} tidak bisa memegang sumpit selama dua hari."]},
			{"t": "Biar dia pilih sendiri dari rak senjata.", "orang": {"setia": 5}, "isi": [{"acak": [[2, [{"w": "", "t": "{murid} mengambil kecapi. Suaranya sumbang, tapi ayam satu halaman mendadak berbaris rapi."}]], [2, [{"w": "", "t": "{murid} mengambil kipas besi. Sekali kibas, semua jemuran pindah ke gunung sebelah."}]], [1, [{"w": "", "t": "{murid} lama sekali melihat rak itu, lalu mengambil sapu. Old Gu tidak bilang apa-apa, tapi hari itu dia tersenyum terus."}]]]}]}]}]},
}
