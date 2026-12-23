extends RefCounted
## Kejadian yang tidak masuk akal. Format: logic/sekte/peristiwa.gd.
const P := {
	"awan_parkir": {"judul": "Awan yang Tidak Mau Pergi", "jika": "sesudah:tiga_orang", "di": "rumah", "sekali": true, "isi": [
		"Sebuah awan kecil parkir di depan aula sejak pagi. Sudah diusir pakai kipas. Sudah dimarahi. Kalau ada yang duduk di atasnya, dia mendengkur.",
		{"w": "gutao", "t": "Dia menghalangi jalan gerobak. Tapi debu di bawahnya hilang. Kerugian dan keuntungannya seri."},
		{"pilih": [
			{"t": "Jadikan tempat tidur siang bersama.", "setia": 6, "uang": -40, "isi": ["Daftar antreannya panjang. Latihan sore berantakan selama seminggu, sampai awan itu bosan dan pindah ke rumah tetangga."]},
			{"t": "Peras. Embunnya mahal.", "barang": {"embun_awan": 1}, "setia": -3, "isi": ["Awan itu mengecil, mengecil, lalu terbang rendah sambil tersedu. Tiga murid menatapmu seolah kamu menendang anak anjing."]},
			{"t": "Ikat pakai tali, jadikan papan nama melayang.", "nama": 5, "setia": -1, "barang": {"kayu": -3}, "isi": ["CLOUDREST, dengan awan sungguhan. Pedagang berhenti untuk melihat. Tiap malam talinya harus dipegangi bergantian karena awannya suka mengigau."]}]}]},

	"pedang_cerewet": {"judul": "Pedang yang Banyak Omong", "jika": "sekte:bangunan:tempa:1", "di": "rumah", "sekali": true, "isi": [
		"Pedang yang baru jadi pagi ini bisa bicara. \"Panas! Panas! Oh. Sudah tidak. Halo. Kamu siapa? Itu siapa? Kenapa orang itu hidungnya begitu?\" Sudah empat jam, dan dia belum menarik napas karena memang tidak punya.",
		{"pilih": [
			{"t": "Pasang di gerbang, jadi penyambut tamu.", "nama": 4, "hubungan": {"redkite": -3}, "isi": ["Tamu senang. Kecuali Feng Baobao, yang berdebat dengannya satu jam penuh dan kalah."]},
			{"t": "Lebur lagi. Maaf, ya.", "barang": {"ore": 15}, "setia": -4, "isi": ["\"Oh. Oh, begitu. Hangat, ya,\" katanya, lalu diam. Bengkelmu sepi sekali sisa hari itu. Tukang tempanya minta pulang lebih awal."]},
			{"t": "Taruh di ruang belajar anak-anak.", "setia": 3, "uang": -20, "isi": ["Akhirnya ada yang mau menjawab semua pertanyaan anak kecil, dan ada yang mau menjawab semua pertanyaannya. Gurunya minta kenaikan gaji."]}]}]},

	"pintu_di_pohon": {"judul": "Pintu di Batang Pohon", "jika": "sesudah:puncak_awan", "di": "daerah", "jeda": 60, "isi": [
		"Di batang pohon tua ada pintu kecil, setinggi lutut, dengan lampu menyala di celahnya. Dari dalam terdengar suara sendok beradu dengan mangkuk. Baunya seperti sup jamur.",
		{"pilih": [
			{"t": "Ketuk, lalu tunggu dengan sopan.", "beri": {"p_qi": 1, "herb": 3}, "isi": ["Suara sendok berhenti. Pintunya terbuka secelah, sebuah tangan mungil menyodorkan bungkusan daun, dan pintunya menutup lagi. Waktu kamu berkedip, tinggal pohon biasa."]},
			{"t": "Tinggalkan sedikit beras di depannya.", "barang": {"beras": -3}, "nanti": {"pintu_membalas": 8}, "isi": ["Kamu sudah berjalan sepuluh langkah waktu terdengar bunyi pintu dibuka, bunyi terkejut yang kecil sekali, dan bunyi sesuatu diseret masuk."]},
			{"t": "Intip lewat celahnya.", "nama": -1, "barang": {"tinta": 4}, "isi": ["Sebuah mata mengintip balik. Sedetik kemudian mukamu penuh tinta. Tintanya bagus, sayangnya tidak hilang sampai tiga hari. Sisa botolnya kamu bawa pulang."]}]}]},
	"pintu_membalas": {"judul": "Meja yang Sudah Ditata", "bobot": 0, "di": "", "isi": [
		"Waktu kamu bangun, di sebelah kepalamu ada meja sebesar telapak tangan lengkap dengan taplak. Di atasnya ada panci seukuran ibu jari. Isinya sup jamur, masih panas.",
		{"pilih": [
			{"t": "Minum supnya.", "beri": {"p_qi": 2, "p_heal": 2}, "isi": ["Satu tetes, dan seluruh lelahmu pergi. Waktu menoleh, mejanya sudah tidak ada, tapi di tanah tertulis: PANCINYA TOLONG DIKEMBALIKAN."]},
			{"t": "Simpan untuk muridku yang sakit.", "setia": 3, "barang": {"p_heal": 2}, "isi": ["Klinik jadi bau hutan selama sehari. Yang tadinya mengerang sekarang tidur sambil tersenyum. Pancinya kamu kembalikan ke bawah pohon, sudah dicuci."]}]}]},

	"kambing_bijak": {"judul": "Kambing yang Tahu Jawabannya", "jika": "sesudah:papan_absen", "di": "daerah", "sekali": true, "isi": [
		"Seekor kambing berdiri di atas batu, dikelilingi enam orang yang bersila. Mereka percaya kambing itu guru besar. Kalau ditanya, dia mengembik satu kali untuk ya, dua kali untuk tidak.",
		{"pilih": [
			{"t": "Tanya: 'Apa aku ketua yang baik?'", "setia": 2, "nama": -1, "isi": ["Kambing itu menatapmu, lama. Lalu dia memakan ujung jubahmu. Keenam muridnya terkesiap. \"Belum pernah,\" bisik mereka. \"Belum pernah dia menjawab sedalam itu.\""]},
			{"t": "Bilang ke mereka itu cuma kambing.", "nama": 1, "resah": 2, "isi": ["\"Kami tahu,\" kata yang paling tua, tenang. \"Dulu kami punya guru manusia. Yang ini tidak pernah minta uang.\""]},
			{"t": "Tawar kambingnya.", "uang": -50, "barang": {"daging": 4, "kulit": 3}, "nama": -2, "isi": ["Mereka menjualnya sambil menangis, lalu duduk mengelilingi batunya. Batunya, kata mereka, lebih pendiam, jadi mungkin lebih bijak."]}]}]},

	"pertapa_salah": {"judul": "Pertapa Salah Gunung", "jika": "sesudah:papan_absen", "di": "rumah", "sekali": true, "isi": [
		"Dinding belakang aula retak. Dari dalamnya keluar seorang pertapa berjanggut sampai lutut. Dia bertapa seratus tahun di dalam batu, lalu menerobos keluar dengan gagah. Dia melihat sekeliling. \"Ini bukan Iron Spine, ya?\"",
		{"pilih": [
			{"t": "Bukan, Senior. Salah gunung. Ini tehnya.", "barang": {"teh": -3}, "beri": {"p_heal": 3, "p_qi": 3}, "isi": ["Dia minum tiga teko sambil bertanya siapa kaisar sekarang. Tiap kali dijawab dia bilang, \"Wah, masih?\" Sebagai ganti temboknya, dia meninggalkan pil dari sakunya. Masa berlakunya diragukan."]},
			{"t": "Senior mau tinggal dan mengajar?", "setia": -3, "uang": -60, "nama": 6, "isi": ["Dia mengajar sebulan. Ilmunya luar biasa, bahasanya dari abad lalu, dan lelucon jorok zaman itu ternyata butuh catatan kaki. Setelah itu dia masuk lagi ke tembok yang lain."]},
			{"t": "Itu dinding baru. Ganti rugi, Senior.", "uang": 120, "nama": -3, "isi": ["Dia membayar dengan uang kuno yang nilainya sepuluh kali lipat untuk kolektor, dan kamu yang sadar belakangan. Old Gu sadar duluan. Dia tidak bilang apa-apa di depan orangnya, cuma batuk."]}]}]},

	"hujan_ikan": {"judul": "Hujan Ikan", "jika": "sesudah:papan_nama & sesudah:tiga_orang", "di": "rumah", "jeda": 96, "isi": [
		"Pluk. Pluk. Pluk pluk pluk. Hujan sore ini isinya ikan. Hidup, segar, dan jelas sama bingungnya dengan kalian.",
		{"pilih": [
			{"t": "Semua keluar, bawa ember!", "barang": {"ikan": 35}, "setia": -2, "isi": ["Kalian makan ikan bakar, ikan kukus, bubur ikan, dan ikan dengan ikan. Hari kelima, seorang murid menangis melihat sup."]},
			{"t": "Selamatkan dulu yang masih hidup ke sungai.", "nama": 2, "setia": 3, "isi": ["Satu sekte berlari ke sungai sambil memeluk ikan. Desa di bawah melihatnya. Mereka menamai hari itu Festival Mengantar Ikan, dan tahun depan mau diadakan lagi."]},
			{"t": "Undang seluruh desa, kita bakar bersama.", "resah": -5, "nama": 1, "barang": {"garam": -5}, "isi": ["Asapnya sampai Willow Bridge. Liu Sanqian mengirim surat, bertanya apakah ada tarif untuk ikut mencium baunya."]}]}]},

	"bayangan_telat": {"judul": "Bayangan yang Terlambat", "jika": "sesudah:papan_absen & sekte:murid:9", "orang": true, "di": "rumah", "sekali": true, "isi": [
		"Bayangan {murid} terlambat setengah detik. Kalau dia melambai, bayangannya melambai belakangan. Kalau dia duduk, bayangannya masih berdiri sebentar, seperti sedang berpikir dulu.",
		{"pilih": [
			{"t": "Bicara dengan bayangannya.", "orang": {"bakat": 4, "riwayat": "Bayangannya terlambat setengah detik, dan mereka sudah berdamai."}, "setia": -2, "isi": ["Bayangan itu ternyata capek. Kalian sepakat: latihannya dikurangi satu jam, dan {murid} berlatih berdua dengan bayangannya sendiri. Kemajuannya aneh tapi cepat. Teman sekamarnya pindah."]},
			{"t": "Bawa ke Madam Su.", "uang": -50, "orang": {"setia": 8}, "isi": [{"w": "alkemis", "t": "Kurang tidur! Bayangan juga butuh tidur! Kalian ini, ilmunya setinggi langit, tidurnya empat jam!"}, "Tiga malam tidur nyenyak, dan bayangannya tepat waktu lagi."]},
			{"t": "Lucu juga. Jadikan tontonan di festival.", "uang": 70, "nama": 1, "orang": {"setia": -10}, "isi": ["Orang membayar untuk melihatnya. {murid} melambai seharian. Malamnya, waktu tidak ada yang melihat, bayangannya duduk memeluk lutut lebih dulu."]}]}]},

	"cermin_embun": {"judul": "Genangan yang Memantulkan Kemarin", "jika": "sesudah:papan_absen & ranu_gugur", "di": "rumah", "sekali": true, "isi": [
		"Sesudah hujan, ada genangan di pelataran yang memantulkan hari kemarin. Lalu, kalau kamu menatap lebih lama, hari-hari sebelumnya. Lebih lama lagi, dan ada beranda di pulau hujan, dan seorang kakek menuang teh.",
		"Elder Ruan mengangkat cangkirnya ke arahmu. Dia tidak bisa melihatmu. Mungkin.",
		{"pilih": [
			{"t": "Duduk di situ sampai genangannya kering.", "setia": -2, "beri": {"p_qi2": 1}, "isi": ["Kamu tidak memimpin rapat hari itu. Tidak ada yang bertanya. Waktu genangannya tinggal sebesar telapak tangan, kakek itu berdiri, merapikan bangkunya, dan menoleh. Dadamu terasa ringan dan penuh sekaligus."]},
			{"t": "Panggil murid-murid, biar mereka kenal dia.", "setia": 6, "isi": ["Mereka berjongkok mengelilingi genangan. \"Itu yang punya bangku basah?\" Kamu bercerita. Karena berebut melihat, ada yang tersandung dan genangannya tumpah. Tidak ada yang marah. Dia pasti tertawa."]},
			{"t": "Tuangkan secangkir teh ke dalamnya.", "barang": {"teh": -1}, "nama": 2, "setia": 2, "isi": ["Permukaannya beriak. Kakek di dalam sana melihat cangkirnya yang tiba-tiba penuh, lalu tertawa tanpa suara. Tehnya encer, seperti yang dia suka."]}]}]},

	"telur_besar": {"judul": "Telur Sebesar Tong", "jika": "sesudah:tetangga_baru", "di": "daerah", "sekali": true, "isi": [
		"Di tengah jalan tergeletak telur sebesar tong. Hangat. Waktu kamu menempelkan telinga, ada yang mengetuk dari dalam. Dua ketukan. Kamu membalas dua. Dari dalam: tiga.",
		{"pilih": [
			{"t": "Bawa pulang, erami bergantian.", "setia": -1, "barang": {"kulit": -4}, "nanti": {"telur_menetas": 16}, "isi": ["Jadwal mengerami ditempel di aula. Old Gu dapat giliran Selasa. Dia membawa buku catatannya dan, menurut saksi, membacakan angka dengan lembut."]},
			{"t": "Cari induknya.", "nama": 3, "beri": {"core": 2}, "isi": ["Induknya menemukanmu duluan. Seekor burung sebesar rumah. Dia memeriksa telurnya, memeriksamu, lalu memuntahkan dua inti siluman di kakimu. Rupanya itu ucapan terima kasih."]},
			{"t": "Telur dadar untuk satu sekte.", "barang": {"daging": 25}, "setia": -5, "isi": ["Cukup untuk semua orang, dua kali. Yang mendengar ketukan itu bersamamu tidak ikut makan."]}]}]},
	"telur_menetas": {"judul": "Yang Mengetuk dari Dalam", "bobot": 0, "di": "rumah", "sekali": true, "genting": true, "isi": [
		"Krak. Semua orang berhenti bekerja. Dari cangkangnya keluar anak burung basah sebesar anjing, dengan bulu mencuat ke mana-mana. Dia melihat sekeliling, melihat Old Gu, dan berseru, \"KWEK!\"",
		{"w": "gutao", "t": "Aku bukan ibumu. ...Jangan ikuti aku. ...Dia mengikutiku."},
		{"pilih": [
			{"t": "Pelihara. Old Gu, selamat, ya.", "barang": {"ikan": -15}, "setia": 7, "isi": [{"w": "gutao", "t": "Makannya enam ekor ikan sekali duduk. Kucatat. Namanya Rugi."}, "Rugi mengikuti Old Gu ke mana-mana. Kalau Old Gu menyapu, dia ikut menyapu dengan ekornya, ke arah yang salah."]},
			{"t": "Latih terbang, lalu lepaskan.", "nama": 4, "setia": 1, "isi": ["Butuh sebulan, dan butuh Old Gu berlari di pelataran sambil mengepakkan lengan. Waktu burung itu akhirnya pergi, Old Gu menyapu tempat yang sama lama sekali."]},
			{"t": "Jual ke penangkar di ibu kota.", "uang": 230, "setia": -6, "isi": ["Harganya bagus. Old Gu mencatat angkanya tanpa mengatakan apa-apa. Hari Selasa berikutnya dia tetap duduk di sebelah kotak jerami yang kosong."]}]}]},

	"batu_pindah": {"judul": "Batu yang Minta Digeser", "jika": "sesudah:tiga_orang", "di": "jalan", "sekali": true, "isi": [
		"\"Permisi.\" Kamu menoleh. Tidak ada siapa-siapa, cuma batu besar di pinggir jalan. \"Permisi, maaf merepotkan. Bisa tolong geser aku sedikit ke kiri? Sudah enam ratus tahun aku melihat pantat batu yang di depan itu.\"",
		{"pilih": [
			{"t": "Geser. Ke pemandangan yang bagus sekalian.", "nama": 2, "barang": {"giok": 1}, "isi": ["Kamu menghadapkannya ke lembah. Batu itu diam lama. \"Oh,\" katanya. \"Oh, ternyata ada sungai.\" Di bekas tempatnya kamu menemukan bongkah giok."]},
			{"t": "Geser batu yang di depannya saja.", "barang": {"batu": 20}, "isi": ["Batu depan ternyata cuma batu biasa, jadi kamu bawa pulang sebagai bahan bangunan. Batu yang bicara mengucapkan terima kasih, lalu mulai bercerita. Kamu pergi di abad ketiga."]},
			{"t": "Ajak pulang ke Cloudrest.", "setia": 4, "uang": -30, "isi": ["Ongkos gerobaknya mahal. Sekarang dia berdiri di pinggir arena dan mengomentari semua jurus. Komentarnya cuma satu: \"Terburu-buru.\""]}]}]},

	"teh_mochen": {"judul": "Tiga Cangkir dari Pulau Hujan", "jika": "akhir_damai & sesudah:papan_leluhur", "di": "rumah", "siapa": "arga", "sekali": true, "isi": [
		{"w": "", "t": "Mo Chen berdiri di gerbang memakai jubah abu-abu, membawa teko yang dibungkus kain. Dia sudah berdiri cukup lama. Rupanya dia memeriksa apakah sepatunya kotor."},
		"Aku diajari membuat teh encer. Kata mereka sudah bisa diminum. Aku... ingin bertanya, apakah di sini ada yang kehilangan seseorang. Aku tidak pandai menghibur. Tapi aku tahu rasanya, dan aku bisa menuangkan teh.",
		{"pilih": [
			{"t": "Masuk saja. Sepatumu tidak apa-apa.", "setia": 6, "nama": -4, "isi": [{"w": "", "t": "Dia duduk di Ancestral Hall sampai malam. Satu per satu ada yang datang menemaninya, dan tidak ada yang banyak bicara. Di pelabuhan, pelaut dari Lantern Harbor mengenali wajahnya dan mulai berbisik."}]},
			{"t": "Ajari kami membuat tehnya.", "barang": {"teh": 15}, "setia": 1, "isi": ["Airnya jangan mendidih. Daunnya jangan banyak. Lalu ditunggu. Bagian menunggu itu yang paling lama kupelajari."]},
			{"t": "Belum semua orang bisa memaafkanmu.", "nama": 3, "setia": -1, "isi": ["Aku tahu. Aku juga belum. Tekonya kutinggal, ya.", {"w": "", "t": "Dia turun gunung dalam gerimis. Tekonya masih hangat sampai besok pagi, entah bagaimana."}]}]}]},
}
