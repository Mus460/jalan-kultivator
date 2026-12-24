extends RefCounted
## Kejadian di kota, juga saat menyamar. Format: logic/sekte/peristiwa.gd.
const P := {
	"warung_sombong": {"judul": "Meja di Dekat Jamban", "jika": "sesudah:topeng & sekte:bertopeng:1", "di": "kota", "jeda": 45, "isi": [
		"Pelayan restoran melirik bajumu, lalu mengantarmu ke meja paling belakang, persis di sebelah pintu jamban. \"Yang depan untuk tamu,\" katanya. Kamu kira kamu tamu.",
		{"pilih": [
			{"t": "Duduk saja, makan dengan tenang.", "beri": {"p_heal": 1}, "isi": ["Mi-nya enak sekali. Tukang cuci piring diam-diam menambah daging dan pil kecil di mangkukmu. \"Kita-kita harus saling jaga,\" bisiknya. Kamu mengingat wajahnya."]},
			{"t": "Pesan semua menu, bayar tunai di muka.", "uang": -50, "nama": 3, "isi": ["Restoran itu hening. Mejamu dipindah ke depan, lalu ke balkon, lalu pemiliknya sendiri yang mengipasi. Kamu membungkus semuanya untuk anak-anak di gang belakang."]},
			{"t": "Lepas penyamaran, tanya ulang mejanya di mana.", "buka_topeng": true, "nama": 5, "resah": 2, "isi": [{"gambar": "cg_p_topeng"}, "Pelayan itu menjatuhkan nampan. Satu restoran berlutut, termasuk yang sedang di jamban. Mulai besok semua orang berbaju lusuh dilayani dengan ketakutan, dan pengemis asli jadi salah tingkah."]}]}]},

	"preman_pasar": {"judul": "Uang Keamanan", "jika": "sesudah:topeng & sekte:bertopeng:1", "di": "kota", "jeda": 50, "isi": [
		"Tiga preman menghadang. Yang di tengah memutar-mutar pisau, lalu menjatuhkannya, lalu mengambilnya lagi. \"Uang keamanan,\" katanya. \"Keamanan dari kami.\"",
		{"pilih": [
			{"t": "Aku orang miskin, Bang. Ini cuma ada roti.", "nama": 1, "calon": {"nama": "Gao Er", "jk": "l", "bakat": 45, "akar": "tanah", "asal": "penjudi", "umur": 22, "riwayat": ["Bekas preman pasar. Berhenti sesudah korbannya memberi dia roti."]}, "setia": -2, "isi": ["Yang paling muda menerima roti itu dan mulai menangis. Seminggu kemudian dia berdiri di gerbang Cloudrest dan mengenali wajahmu. Dia pingsan."]},
			{"t": "Jatuhkan ketiganya dengan sumpit.", "nama": 3, "uang": 40, "isi": ["Tiga detik. Sumpitnya masih bisa dipakai. Pedagang di sekitar bersorak dan mengembalikan uang setoran mereka lewat kamu, sebagian."]},
			{"t": "Bayar, lalu ikuti mereka diam-diam.", "uang": -30, "resah": -5, "isi": ["Uangnya mengalir ke rumah seorang petugas pasar. Besok paginya rumah itu kosong, dan di pintunya tertempel daftar utang kepada setiap pedagang, lengkap."]}]}]},

	"peramal_jalanan": {"judul": "Peramal Setengah Harga", "jika": "sesudah:dewmarket", "di": "kota", "sekali": true, "isi": [
		"Seorang peramal tua memegang tanganmu tanpa diminta. Alisnya naik. \"Wah. Wah, wah, wah. Setengah garis tanganmu kabur dari telapaknya.\"",
		{"pilih": [
			{"t": "Bayar, dengar ramalan lengkapnya.", "uang": -30, "nanti": {"ramalan_jadi": 10}, "isi": ["\"Dalam sepuluh hari ada yang datang membawa sesuatu yang bukan miliknya. Terima atau tolak, dua-duanya benar. Jangan makan kerang.\" Kamu bertanya soal kerangnya. Dia pura-pura kesurupan."]},
			{"t": "Biar kubaca tanganmu, Kek.", "nama": 2, "isi": ["Kamu melihat bekas cangkul, bekas bakar, dan kapalan bekas menggendong sesuatu yang berat bertahun-tahun. Kamu bilang, \"Kakek ayah yang baik.\" Dia menarik tangannya, lalu memberi diskon kepada semua orang hari itu."]},
			{"t": "Tidak usah, aku lebih suka tidak tahu.", "setia": 1, "isi": ["\"Persis,\" kata peramal itu. \"Itu juga yang kutulis di sini.\" Dia menunjukkan kertasnya. Memang tertulis begitu."]}]}]},
	"ramalan_jadi": {"judul": "Yang Bukan Miliknya", "bobot": 0, "di": "", "sekali": true, "isi": [
		"Seorang anak kecil berlari menghampirimu dan menyodorkan bungkusan. \"Ini jatuh dari kereta orang kaya. Aku nggak nyuri! Aku mau kembalikan, tapi keretanya cepat. Kata Kakek peramal, kasih ke kamu.\" Isinya giok.",
		{"pilih": [
			{"t": "Cari pemiliknya sampai ketemu.", "nama": 5, "isi": ["Pemiliknya seorang janda pedagang yang sudah menangis dua hari. Anak itu mendapat sekantong permen, dan menawarimu satu. Hanya satu."]},
			{"t": "Simpan gioknya, beri anak itu upah.", "barang": {"giok": 3}, "uang": -20, "isi": ["Anak itu senang sekali. Kamu juga, sampai malamnya kamu mencoba tidur."]},
			{"t": "Jual, lalu bagikan ke anak-anak gang itu.", "resah": -4, "nama": 1, "setia": 1, "isi": ["Mereka membeli sepatu. Semuanya, empat belas pasang, ukuran kira-kira. Yang kebesaran diisi jerami."]}]}]},

	"pendongeng": {"judul": "Kisah Ketua Bertangan Enam", "jika": "sesudah:papan_absen", "di": "kota", "jeda": 80, "isi": [
		"Di kedai teh, pendongeng sedang bercerita tentang ketua Cloudrest: tinggi tiga meter, tangannya enam, sarapan naga, dan tidak pernah tertawa sejak lahir. Kursinya penuh.",
		{"pilih": [
			{"t": "Tangannya delapan. Aku lihat sendiri.", "nama": 4, "hubungan": {"azure": -2, "crimson": -2}, "isi": ["Pendongeng itu berterima kasih atas koreksinya. Minggu depan tanganmu dua belas, dan dua sekte besar mengirim orang untuk memastikan kamu bukan siluman."]},
			{"t": "Berdiri dan ceritakan yang sebenarnya.", "nama": -1, "setia": 5, "isi": ["Kamu bercerita tentang atap bocor dan ayam yang hilang. Separuh penonton pergi. Separuhnya lagi tinggal sampai tutup, dan ada yang bertanya bagaimana cara jadi muridmu."]},
			{"t": "Minta bagian dari hasil jualan ceritanya.", "uang": 60, "nama": -2, "isi": ["Kalian bernegosiasi. Dia dapat hak atas naga, kamu dapat sepersepuluh tiket. Sejak itu di dongengnya kamu jadi agak pelit."]}]}]},

	"lomba_mi": {"judul": "Lomba Makan Mi Pedas", "jika": "sesudah:dewmarket", "di": "kota", "jeda": 60, "isi": [
		"SELAMAT DATANG DI LOMBA MI NERAKA, bunyi spanduknya. Juara bertahan: seorang nenek mungil bernama Popo Jin, sudah sembilan tahun tidak terkalahkan. Dia tersenyum padamu. Giginya tinggal empat.",
		{"pilih": [
			{"t": "Ikut, tanpa memakai Qi.", "uang": -20, "isi": [{"acak": [
				[1, [{"w": "", "t": "Mangkuk kesebelas. Popo Jin meletakkan sumpitnya. Kota itu meledak. Kamu dibopong keliling pasar, tidak bisa merasakan lidahmu sampai lusa.", "nama": 6}]],
				[2, [{"w": "", "t": "Kamu tumbang di mangkuk keenam sambil menangis. Popo Jin menepuk punggungmu dan mengelap mukamu pakai celemeknya. Seisi pasar menyukaimu sejak itu.", "nama": 2, "resah": -2}]]]}]},
			{"t": "Ikut, dan diam-diam pakai Qi.", "uang": 90, "nama": -2, "isi": ["Kamu menang. Popo Jin memandangi asap tipis yang keluar dari telingamu, lama. \"Hm,\" katanya. Hadiahnya kamu terima dengan perasaan tidak enak."]},
			{"t": "Bertaruh untuk Popo Jin.", "uang": -40, "isi": [{"acak": [
				[4, [{"w": "", "t": "Dia menang sambil merajut. Taruhanmu kembali dengan sedikit tambahan, dipotong pajak pasar.", "uang": 55}]],
				[1, [{"w": "", "t": "Untuk pertama kalinya dalam sembilan tahun, Popo Jin tersedak. Tidak ada yang peduli siapa yang menang. Semua orang, termasuk penantangnya, menepuk punggungnya. Taruhanmu hilang.", "nama": 1}]]]}]}]}]},

	"anak_pencopet": {"judul": "Tangan Kecil di Sakumu", "jika": "sesudah:topeng", "di": "kota", "sekali": true, "isi": [
		"Ada tangan kecil di dalam sakumu. Pemiliknya, anak perempuan umur tujuh atau delapan, membeku. Dia tidak mencoba lari. Kakinya diperban.",
		{"pilih": [
			{"t": "Little School di tempatku masih ada bangku kosong.", "jika": "sekte:bangunan:sekolah:1", "barang": {"beras": -10}, "nama": 3, "setia": 2, "isi": ["Dia bertanya apakah sekolah itu ada makan siangnya. Ada. Dia bertanya apakah harus bayar. Tidak. Dia bertanya apakah kamu penculik. Butuh dua jam sampai dia mau ikut."]},
			{"t": "Kasih semua uang di sakumu.", "uang": -25, "nama": 2, "isi": ["Dia menghitungnya, lalu mengembalikan separuh. \"Kebanyakan nanti dirampas yang besar,\" katanya, sambil menjelaskan cara menyimpan uang di dalam sepatu."]},
			{"t": "Tahan tangannya. Siapa yang menyuruhmu?", "resah": -4, "nama": -2, "uang": 40, "isi": ["Dia menunjukkan sebuah gudang. Bosnya kamu serahkan ke petugas, sepuluh anak dipulangkan. Yang melihat dari jauh cuma tahu kamu mencengkeram anak kecil sampai menangis."]}]}]},

	"toko_palsu": {"judul": "Pil Resmi Cloudrest, Katanya", "jika": "sesudah:papan_absen", "di": "kota", "sekali": true, "isi": [
		"Sebuah toko menjual 'Pil Resmi Cloudrest Sect, Diberkati Ketuanya Langsung'. Ada gambarmu di papan. Matanya terlalu besar dan kamu diberi kumis.",
		"Penjualnya merayumu, tidak sadar siapa yang sedang dia rayu. \"Ketuanya sendiri langganan di sini, lho!\"",
		{"pilih": [
			{"t": "Oh, ya? Ketuanya bilang apa soal kumisnya?", "nama": 3, "setia": 2, "isi": ["Dia melihat papan, melihatmu, melihat papan lagi. Kumisnya dia hapus dengan lengan baju di depan matamu. Tokonya tutup sebelum matahari terbenam."]},
			{"t": "Jadikan dia agen resmi, asal pilnya asli.", "uang": 110, "nama": -3, "isi": ["Dia memelukmu. Papannya diganti: 'SEKARANG BENARAN RESMI'. Orang jadi bertanya-tanya, yang kemarin itu apa."]},
			{"t": "Bakar semua pilnya di jalan.", "resah": 2, "nama": 5, "uang": -30, "isi": ["Asapnya bau kentang. Yang pernah membeli bertepuk tangan. Kamu mengganti uang mereka satu per satu dari kasmu sendiri."]}]}]},

	"tamu_menghina": {"judul": "Obrolan di Meja Sebelah", "jika": "sesudah:papan_absen & sekte:bertopeng:1", "di": "kota", "sekali": true, "isi": [
		"Tiga murid sekte lain mengobrol keras di meja sebelah. \"Cloudrest? Isinya copet, kuli, sama orang buangan. Ketuanya mungkin cuma tukang kebun yang menemukan jubah.\"",
		{"pilih": [
			{"t": "Tukang kebun juga bisa kesal, lho.", "nama": 4, "resah": 1, "isi": ["Kamu menuangkan teh untuk mereka. Tehnya berhenti di udara, berputar tiga kali di atas kepala masing-masing, lalu masuk ke cangkir tanpa tumpah. Mereka membayar tagihanmu dan lupa mengambil kembaliannya."]},
			{"t": "Dengarkan saja. Copet, kuli, orang buangan. Benar kok.", "setia": 6, "nama": -1, "isi": ["Kamu menceritakannya waktu makan malam di rumah. Hening sebentar, lalu semuanya tertawa sampai ada yang tersedak. Besoknya di pintu asrama ada tulisan: COPET, KULI, DAN ORANG BUANGAN. Hurufnya rapi, dengan bunga."]},
			{"t": "Ajak mereka bertaruh soal turnamen antarsekte.", "uang": 100, "nama": -2, "isi": ["Mereka kalah taruhan bulan berikutnya dan membayar sambil bersungut-sungut. Kamu tidak pernah memberitahu siapa kamu, dan itu mengganggu tidurmu lebih dari yang kamu kira."]}]}]},

	"meng_singgah": {"judul": "Gosip Captain Meng", "jika": "sesudah:tiga_orang & !sekte:bertopeng:1", "di": "kota", "siapa": "sumi", "sekali": true, "isi": [
		{"w": "", "t": "Suara kaki kayu di atas papan. Captain Meng merangkulmu dari belakang dan hampir mematahkan lehermu."},
		"Nah, ini dia orangnya! Di Lantern Harbor kamu sudah jadi lagu, tahu nggak? Lagunya jelek! Aku yang bikin! Sini, minum dulu, aku punya tiga gosip dan cuma satu yang benar.",
		{"pilih": [
			{"t": "Kutraktir. Ceritakan ketiganya.", "barang": {"arak": -2}, "nama": 2, "hubungan": {"ledger": 3}, "isi": ["Satu, ada naga pakai kacamata. Dua, orang Ledger sedang memborong garam, dan mereka suka kalau ditanya duluan. Tiga, aku mau pensiun! Hahaha! Tebak sendiri mana yang bohong."]},
			{"t": "Ajari lagunya ke murid-muridku.", "setia": 4, "nama": -1, "isi": ["Siap! Bait keempat jangan dinyanyikan di depan anak kecil! Bait kelima jangan di depan siapa pun!"]},
			{"t": "Muatan kapalmu apa hari ini?", "uang": -60, "barang": {"garam": 40}, "isi": ["Hahaha! Sudah jadi pedagang rupanya! Garam, kering, asin, persis omonganku. Ambil, harga kawan."]}]}]},

	"gerbang_kota": {"judul": "Antrean di Gerbang", "jika": "sesudah:ke_zhaojing & !sekte:bertopeng:1", "di": "kota", "jeda": 70, "isi": [
		"Penjaga gerbang menahan barisan panjang petani karena 'cap surat jalannya kurang bulat'. Matahari terik. Sayuran mereka mulai layu. Kamu boleh lewat, kata penjaga, sambil membungkuk.",
		{"pilih": [
			{"t": "Aku ikut mengantre, di paling belakang.", "nama": 3, "hubungan": {"zhao": -3}, "isi": ["Penjaga itu berkeringat dingin melihatmu berdiri di belakang gerobak lobak. Dalam sepuluh menit semua cap mendadak cukup bulat."]},
			{"t": "Bayari capnya, semuanya.", "uang": -70, "resah": -4, "nama": 1, "isi": ["Seorang petani memaksamu menerima lobak. Lalu petani berikutnya. Kamu masuk kota dengan tiga puluh lobak."]},
			{"t": "Lewat saja. Itu bukan urusanku.", "hubungan": {"zhao": 4}, "nama": -2, "isi": ["Kamu lewat. Di belakangmu seorang nenek bertanya pelan ke cucunya, itu tadi siapa. \"Bukan siapa-siapa, Nek,\" jawab cucunya."]}]}]},
}
