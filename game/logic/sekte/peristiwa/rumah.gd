extends RefCounted
## Kejadian sehari-hari di Cloudrest. Format: logic/sekte/peristiwa.gd.
const P := {
	"kelinci_dapur": {"judul": "Pencuri Beras Bertelinga Panjang", "jika": "sesudah:tiga_orang & sekte:bangunan:sawah:1", "di": "rumah", "siapa": "gutao", "isi": [
		"Ketua, beras kita berkurang tiap malam. Sudah kuhitung tiga kali, jadi bukan aku yang salah hitung.",
		{"w": "", "t": "Old Gu membuka pintu gudang. Di dalam ada satu keluarga kelinci gemuk, duduk rapi seperti tamu undangan. Yang paling kecil masih mengunyah."},
		{"pilih": [
			{"t": "Biarkan saja. Anggap mereka penghuni baru.", "barang": {"beras": -25}, "setia": 3, "isi": ["Baik. Kucatat sebagai kerugian tetap. Kolomnya kuberi nama 'telinga'.", {"w": "", "t": "Besoknya murid-murid mengantre di depan gudang. Bukan mau ambil beras, cuma mau mengelus."}]},
			{"t": "Pindahkan ke bukit sebelah, pelan-pelan.", "isi": [{"w": "", "t": "Butuh setengah hari dan enam orang untuk memindahkan tujuh kelinci. Dua murid tergigit. Kelincinya tidak kelihatan menyesal."}, "Beras aman, jari murid tidak. Kucatat dua-duanya."], "setia": -1},
			{"t": "Dapur sedang butuh daging, kan?", "barang": {"daging": 8}, "setia": -4, "isi": [{"w": "", "t": "Makan malam itu enak sekali. Tapi tidak ada yang mau menatap mangkuknya lama-lama, dan seorang murid minta izin makan bubur saja."}, "Dagingnya delapan kati. Yang tidak habis lebih banyak dari itu."]}]}]},

	"sapu_gutao": {"judul": "Sapu Ketiga Tahun Ini", "jika": "sesudah:tiga_orang", "di": "rumah", "siapa": "gutao", "sekali": true, "isi": [
		"Sapu patah satu. Ditemukan di belakang asrama, disembunyikan di balik semak. Tiga bulan ini sudah yang ketiga.",
		{"w": "", "t": "Dia meletakkan dua potong gagang di mejamu, sejajar, seperti menyerahkan barang bukti."},
		{"w": "kau", "t": "Itu sapu yang dari dulu kamu pakai?"},
		"Yang dulu patahnya waktu aku umur empat puluh. Ini cucunya.",
		{"pilih": [
			{"t": "Kubuatkan yang baru, pakai tanganku sendiri.", "barang": {"kayu": -4}, "nanti": {"sapu_tergantung": 9}, "isi": [{"w": "", "t": "Hasilnya agak bengkok dan ikatannya terlalu kencang. Old Gu menimbangnya di tangan, lama sekali."}, "Berat sebelah. ...Terima kasih, Ketua."]},
			{"t": "Kumpulkan murid. Siapa yang mematahkannya?", "setia": -3, "nama": 1, "isi": [{"w": "", "t": "Tidak ada yang mengaku sampai matahari hampir terbenam. Lalu lima orang mengaku bersamaan, supaya yang salah tidak sendirian."}, "Lima pelaku untuk satu sapu. Tidak masuk akal, tapi setidaknya mereka kompak."]},
			{"t": "Beli selusin sekalian, biar awet.", "uang": -60, "setia": 1, "isi": ["Selusin. Berarti tahun depan aku punya dua belas kerugian. Tapi ya, halamannya jadi bersih."]}]}]},
	"sapu_tergantung": {"judul": "Sapu yang Tidak Dipakai", "bobot": 0, "sekali": true, "di": "rumah", "siapa": "gutao", "isi": [
		{"w": "", "t": "Kamu lewat di depan kamar Old Gu. Pintunya terbuka sedikit. Sapu bengkok buatanmu digantung di dinding, bersih, belum pernah menyentuh lantai."},
		{"w": "kau", "t": "Kok nggak dipakai?"},
		"Dipakai. Untuk dilihat.",
		"Empat puluh tahun aku menyapu tempat ini, tidak ada yang pernah memberiku sapu. Kalau kupakai, nanti patah. Kerugian yang satu itu aku tidak mau mencatat.",
		{"pilih": [
			{"t": "Pakai saja. Kalau patah, kubuatkan lagi.", "setia": 3, "isi": ["...Kalau begitu, besok pagi. Bagian halaman yang tidak ada batunya dulu."]},
			{"t": "Ya sudah, biar di situ. Cocok kok di dinding.", "nama": 2, "isi": ["Memang cocok. Tamu yang lewat bertanya itu pusaka apa. Kujawab: pusaka."]}]}]},

	"atap_bocor": {"judul": "Atap Asrama Bocor", "jika": "sekte:bangunan:asrama:1 & sekte:murid:4", "di": "rumah", "jeda": 72, "orang": true, "isi": [
		"Hujan semalam masuk ke asrama. Kasur basah, sepatu mengapung, dan {murid} tidur sambil memegang payung.",
		{"pilih": [
			{"t": "Panggil tukang dari Dewmarket, kerjakan yang benar.", "uang": -90, "setia": 2, "isi": ["Tukangnya datang bertiga, bekerja sehari, dan menghabiskan nasi untuk seminggu. Tapi atapnya rapat."]},
			{"t": "Kita tambal sendiri, ramai-ramai.", "barang": {"kayu": -8}, "setia": 4, "orang": {"luka": 2, "jasa": 3, "riwayat": "Jatuh dari atap asrama waktu menambal bocor. Atapnya selamat."}, "isi": ["Kamu ikut naik ke atap. Semua orang tertawa sampai {murid} terpeleset dan mendarat di tumpukan jerami, agak miring. Kakinya bengkak, tapi dia yang tertawa paling keras."]},
			{"t": "Taruh ember dulu, bulan depan baru dibetulkan.", "setia": -3, "nanti": {"atap_ambruk": 6}, "isi": ["Embernya sebelas. Malam itu tidak ada yang bisa tidur karena bunyinya, tapi setidaknya iramanya bagus."]}]}]},
	"atap_ambruk": {"judul": "Sebelas Ember Tidak Cukup", "bobot": 0, "di": "rumah", "isi": [
		"Kamu bilang bulan depan. Atapnya tidak mau menunggu. Subuh tadi separuh genting asrama ambruk bersama air hujan enam hari.",
		{"w": "gutao", "t": "Tidak ada yang tertimpa. Mereka semua sedang di luar, mengosongkan ember. Embernya yang menyelamatkan mereka. Lucu, ya. Aku tidak tertawa."},
		{"pilih": [
			{"t": "Ini salahku. Ganti semuanya hari ini.", "uang": -200, "setia": 2, "isi": ["Kamu mengakuinya di depan semua orang. Seorang murid diam-diam menaruh payungnya di sebelah kursimu."]},
			{"t": "Pakai kayu gudang, kerjakan malam ini juga.", "barang": {"kayu": -14}, "isi": ["Palu berbunyi sampai pagi. Atapnya tidak lurus, tapi kering."]},
			{"t": "Sementara tidur di aula dulu, ya.", "setia": -6, "isi": ["Mereka menurut. Tidak ada yang mengomel, dan itu justru yang membuatmu tidak enak hati."]}]}]},

	"suara_gudang": {"judul": "Suara dari Gudang", "jika": "sesudah:tiga_orang & sekte:murid:5", "di": "rumah", "sekali": true, "orang": true, "isi": [
		"Tiga malam berturut-turut ada suara melolong dari gudang. Murid-murid mulai tidur berjejal di satu kamar. Kamu datang sendiri tengah malam dan membuka pintunya.",
		"Di dalam cuma ada {murid}, berdiri di atas karung beras, menyanyi dengan mata terpejam. Suaranya memang seperti orang kesurupan.",
		"\"Master! Ini, anu... aku latihan. Ibuku dulu penyanyi. Aku mau bisa juga, tapi aku tahu suaraku begini, makanya kucari tempat yang tidak ada orang.\"",
		{"pilih": [
			{"t": "Lanjutkan. Aku temani, aku dengarkan.", "orang": {"setia": 15, "riwayat": "Pernah bernyanyi semalaman di gudang, dan Master mendengarkannya sampai habis."}, "setia": -1, "isi": ["Kamu bertahan sampai lagu kesembilan. Telingamu berdenging dua hari, dan asrama masih yakin gudang itu berhantu. Kamu tidak membocorkannya."]},
			{"t": "Nyanyi saja di pesta sekte besok, sekalian.", "setia": 3, "orang": {"setia": -4}, "isi": ["{murid} menyanyi dengan lutut gemetar. Semua orang tertawa, tapi tertawanya ramah. Habis itu dia tidak mau bicara denganmu seharian, lalu minta giliran lagi untuk bulan depan."]},
			{"t": "Bilang ke yang lain gudangnya memang berhantu.", "orang": {"setia": 6}, "setia": -3, "barang": {"beras": 10}, "isi": ["Sejak itu tidak ada yang berani mencuri camilan dari gudang. Beras jadi awet, {murid} dapat tempat latihan, dan yang lain tidur sambil memegang jimat."]}]}]},

	"jenderal_hilang": {"judul": "Jenderal Hilang", "jika": "sekte:tokoh:heshi:1 & !misi:heshi_di_gerbang", "di": "rumah", "siapa": "heshi", "sekali": true, "isi": [
		"Jenderal. Hilang.",
		{"w": "", "t": "He Shi berdiri di pintu, sebesar pintu itu sendiri, dan matanya merah. Jenderal adalah ayamnya. Satu-satunya."},
		{"w": "xiaoman", "t": "Dari tadi pagi dia keliling gunung manggil 'Jenderal!'. Dua murid baru sampai baris, dikira ada inspeksi.", "r": "senyum"},
		{"pilih": [
			{"t": "Semua berhenti latihan. Kita cari ayamnya.", "setia": 5, "barang": {"beras": -10}, "isi": [
				{"w": "", "t": "Ketemunya sore hari, di dalam laci mejamu, sedang mengerami stempel sekte. Beras umpan sekarung habis dimakan burung lain."}, {"w": "heshi", "t": "...Terima kasih. Master.", "r": "senyum"}, {"w": "", "t": "Itu kalimat terpanjangnya minggu ini."}]},
			{"t": "Kubelikan ayam baru, yang lebih gemuk.", "uang": -20, "setia": -1, "isi": ["Bukan. Jenderal.", {"w": "", "t": "Malam itu Jenderal pulang sendiri. Ayam barunya jadi bawahan. Pangkatnya, kata He Shi, Kopral."}]},
			{"t": "Aku cari sendiri. Kalian latihan seperti biasa.", "nama": -2, "setia": 1, "beri": {"herb": 5}, "isi": [
				{"w": "", "t": "Ketua sekte Cloudrest merangkak di semak-semak sambil berkotek. Tiga pedagang melihatnya dari jalan. Ceritanya sampai ke Dewmarket sebelum ayamnya ketemu."}, {"w": "heshi", "t": "Mirip. Koteknya."}]}]}]},

	"bangku_kedua": {"judul": "Usulan Soal Bangku", "jika": "sekte:bangunan:rumah_ketua:1 & sekte:murid:6", "di": "rumah", "sekali": true, "isi": [
		"Empat murid datang membawa surat resmi berisi satu permohonan: tolong bangku di berandamu diganti. Basah terus. Kemarin ada tamu duduk di situ lalu pulang dengan jalan yang aneh.",
		"\"Kami sudah patungan, Master,\" kata yang paling berani. \"Bisa dapat bangku yang ada bantalnya.\"",
		{"pilih": [
			{"t": "Bangku itu biar basah. Sini, kuceritakan sebabnya.", "setia": 4, "isi": ["Kamu bercerita tentang Elder Ruan sampai teh habis. Besoknya keempat murid itu duduk berjejer di bangku basah, meringis, tapi tidak ada yang berdiri duluan."]},
			{"t": "Bikin satu lagi di sebelahnya. Yang kering.", "barang": {"kayu": -5}, "nama": 3, "isi": ["Sekarang tamu bisa memilih. Anehnya, yang sudah kenal kamu selalu memilih yang basah."]},
			{"t": "Uangnya simpan saja, belikan makanan enak.", "setia": 6, "nama": -1, "isi": ["Mereka membeli bebek panggang dan menyisakan satu paha untukmu. Tamu berikutnya tetap pulang dengan jalan yang aneh."]}]}]},

	"ikan_menatap": {"judul": "Ikan yang Menatap Balik", "jika": "sekte:bangunan:kolam:1", "di": "rumah", "sekali": true, "isi": [
		"Di kolam ada seekor ikan yang tidak mau dipancing, tidak mau dijaring, dan selalu menatap siapa pun yang lewat. Tadi pagi sisiknya mulai berwarna emas.",
		{"w": "gutao", "t": "Menurut catatan, ikan ini tidak pernah kita beli. Berarti dia bukan aset. Berarti dia tamu."},
		{"pilih": [
			{"t": "Lepaskan ke sungai di bawah gunung.", "nanti": {"ikan_kembali": 14}, "isi": ["Ikan itu berenang melawan arus, berhenti sebentar, lalu menatapmu sekali lagi. Kali ini rasanya seperti dia sedang menghafal wajahmu."]},
			{"t": "Jual. Pasti ada orang kaya yang mau.", "uang": 160, "nama": -2, "isi": ["Pembelinya seorang tuan tanah yang perutnya besar. Waktu ditimbang, ikan itu masih menatapmu. Tidak marah. Cuma mencatat."]},
			{"t": "Biar di sini. Kasih makan yang enak.", "barang": {"beras": -12}, "setia": 3, "isi": ["Murid-murid menamainya Pengawas. Tidak ada yang berani membolos latihan di dekat kolam."]}]}]},
	"ikan_kembali": {"judul": "Hujan dari Bawah", "bobot": 0, "di": "rumah", "sekali": true, "isi": [
		"Subuh ini air sungai di kaki gunung naik lurus ke atas, membentuk tali yang berkilau, lalu jatuh jadi gerimis di atas ladangmu saja. Di ujung awan ada sekelebat ekor emas.",
		"Di pinggir kolam tertinggal tiga helai sisik, masih basah, disusun rapi. Rupanya benar dia menghafal wajahmu.",
		{"pilih": [
			{"t": "Pakai sisiknya untuk meracik.", "beri": {"scale": 3}, "isi": ["Sisiknya hangat waktu kamu ambil. Rasanya seperti sudah dapat izin."]},
			{"t": "Kembalikan ke sungai, bilang terima kasih.", "setia": 4, "barang": {"ikan": 30}, "isi": ["Kamu menaruh sisik itu di air. Sorenya, tiga puluhan ikan biasa melompat sendiri ke dermaga. Old Gu mencatatnya di kolom baru: 'dibalas berlebihan'."]}]}]},

	"jamur_tertawa": {"judul": "Jamur di Kebun Obat", "jika": "sekte:bangunan:kebun:1 & sekte:murid:5", "di": "rumah", "isi": [
		"Kebun obat hari ini terdengar ramai. Enam murid duduk di antara tanaman, tertawa sampai menangis. Di mulut mereka ada sisa jamur ungu yang tidak dikenal siapa pun.",
		"\"Master,\" kata salah satunya sambil memegangi perut, \"batunya... batunya lucu sekali!\"",
		{"pilih": [
			{"t": "Cabut semua jamurnya, bakar.", "setia": -1, "barang": {"herb": 8}, "isi": ["Asapnya terbawa angin ke dapur. Makan malam terlambat dua jam karena juru masak tidak bisa berhenti menertawakan lobak. Tapi lahannya jadi lega untuk ditanami obat."]},
			{"t": "Tanam di pojok, buat hiburan akhir pekan.", "setia": 5, "barang": {"herb": -10}, "isi": ["Jamur itu merebut jatah pupuk tanaman lain. Tapi sejak ada 'malam batu lucu', asrama jauh lebih rukun."]},
			{"t": "Keringkan dan jual ke pedagang keliling.", "uang": 130, "nama": -2, "isi": ["Laku keras. Seminggu kemudian terdengar kabar ada pemakaman di Dewmarket yang berakhir dengan semua pelayat tertawa. Kamu pura-pura tidak tahu."]}]}]},

	"piket_jamban": {"judul": "Perang Jadwal Piket", "jika": "sekte:murid:8", "di": "rumah", "siapa": "gutao", "isi": [
		"Murid lama tidak mau lagi membersihkan jamban. Katanya itu tugas murid baru. Murid baru bilang yang mengotori kan murid lama. Dua-duanya ada benarnya, dan jambannya tetap kotor.",
		{"pilih": [
			{"t": "Aku yang mulai. Sini sikatnya.", "setia": 5, "nama": -2, "isi": [{"w": "", "t": "Kamu menyikat dengan lengan tergulung. Lima menit kemudian ada tujuh orang ikut, semuanya malu. Seorang utusan yang kebetulan datang salah mengira kamu tukang bersih-bersih."}]},
			{"t": "Diundi saja. Tidak peduli lama atau baru.", "setia": 1, "isi": ["Undiannya jatuh padaku. Aku tidak ikut mendaftar. Sudahlah, aku memang lebih bersih kerjanya."]},
			{"t": "Bayar orang desa untuk mengerjakannya.", "uang": -70, "setia": 3, "nama": 1, "isi": ["Yang datang Paman Cao, enam puluh tahun. Dia bekerja sambil bersiul, dan sorenya murid-murid sudah berebut membawakan embernya."]}]}]},

	"lampu_asrama": {"judul": "Asrama yang Terang Terus", "jika": "sekte:tokoh:yuze:1", "di": "rumah", "siapa": "yuze", "sekali": true, "isi": [
		{"w": "gutao", "t": "Minyak lampu habis dua kali lipat. Semua lampu di asrama timur menyala sampai pagi. Yang menghuni cuma satu orang."},
		"Seorang jenius berlatih siang dan malam. Wajar kalau butuh cahaya. Kalian tidak akan mengerti.",
		{"w": "", "t": "Ling Yuze mengatakannya dengan dagu terangkat. Tapi waktu awan menutupi bulan, dia bergeser satu langkah mendekatimu."},
		{"pilih": [
			{"t": "Kalau takut gelap, bilang saja. Aku juga pernah.", "setia": 2, "uang": -30, "isi": [{"w": "yuze", "t": "Takut? Aku?! ...Dulu kalau aku kalah latihan, aku dikunci di gudang. Tanpa lampu. Sudah. Jangan diceritakan ke siapa-siapa.", "r": "sedih"}, {"w": "", "t": "Malam itu Old Gu mengisi penuh semua lampu, dan di buku catatannya tertulis: 'minyak, untuk keperluan jenius'."}]},
			{"t": "Pindahkan dia sekamar dengan He Shi.", "jika": "sekte:tokoh:heshi:1", "setia": 4, "nama": -1, "isi": [{"w": "yuze", "t": "Dia mendengkur seperti longsor! Dan ayamnya tidur di kakiku!", "r": "marah"}, {"w": "", "t": "Tapi lampunya tidak pernah menyala lagi sampai pagi. Rupanya orang yang mendengkur tidak pernah terasa jauh."}]},
			{"t": "Minyak itu mahal. Mulai besok lampunya mati jam sembilan.", "uang": 60, "setia": -4, "isi": [{"w": "yuze", "t": "...Terserah.", "r": "sedih"}, {"w": "", "t": "Besok malamnya kamu melihat dia duduk di tangga aula, tepat di bawah lentera gerbang, pura-pura membaca."}]}]}]},

	"surat_wenyu": {"judul": "Surat Panjang dari Wen Yu", "jika": "misi:dewmarket & !misi:lonceng_pagi | misi:surat_istana & !misi:sidang | misi:doa_pertama", "di": "rumah", "siapa": "kitab", "sekali": true, "isi": [
		{"w": "", "t": "Sepucuk surat datang dari Morning Dew Isle. Dua puluh tiga halaman. Yang penting ada di halaman terakhir, ditulis kecil-kecil."},
		"Eh, anu, sebenarnya aku mau minta tolong, tapi malu, jadi kutulis yang lain dulu. Atap perpustakaan ambrol. Kitabnya kujemur di mana-mana, bebeknya sekarang tidur di bab tujuh.",
		{"pilih": [
			{"t": "Kirim uang untuk memperbaiki perpustakaannya.", "uang": -150, "nama": 3, "nanti": {"kiriman_wenyu": 12}, "isi": [{"w": "", "t": "Kamu menulis balasan satu baris: 'Untuk atap, bukan untuk pagar bebek.'"}]},
			{"t": "Kirim beberapa murid untuk membantunya.", "setia": -1, "nama": 2, "barang": {"kertas": 12}, "isi": [{"w": "", "t": "Mereka pulang membawa setumpuk kertas kosong, dan keluhan yang sama: Ketua Wen baik sekali, tapi kenapa dia menyuruh kami menjaga bebek bergantian?"}]},
			{"t": "Balas suratnya saja, yang panjang.", "setia": 1, "isi": [{"w": "", "t": "Kamu menulis lima halaman tentang murid, nasi gosong, dan bangku. Seminggu kemudian datang balasan tiga puluh halaman. Dia menangis di halaman empat, katanya karena debu."}]}]}]},
	"kiriman_wenyu": {"judul": "Peti dari Pulau Hujan", "bobot": 0, "sekali": true, "di": "rumah", "siapa": "kitab", "isi": [
		{"w": "", "t": "Peti kayu datang dibungkus kain minyak empat lapis. Di atasnya tertulis: JANGAN SAMPAI BASAH. Tulisannya luntur karena basah."},
		"Perpustakaannya sudah berdiri lagi! Ini salinan yang kubuat sendiri. Kalau ada kata yang aneh di halaman sebelas, itu bukan jurus rahasia, itu bebeknya lewat.",
		{"pilih": [
			{"t": "Bagikan ke semua murid.", "setia": 4, "isi": [{"w": "", "t": "Kitabnya jadi bacaan favorit asrama, terutama catatan pinggirnya. Ternyata Wen Yu menggambar kecil-kecil kalau sedang bosan."}]},
			{"t": "Simpan kertas sisanya untuk jimat.", "barang": {"kertas": 25}, "isi": [{"w": "", "t": "Sisa kertasnya banyak sekali. Wen Yu rupanya tidak yakin satu bungkus cukup, jadi dia mengirim lima."}]}]}]},

	"madam_su_datang": {"judul": "Inspeksi Madam Su", "jika": "sekte:bangunan:dapur:1 & sekte:murid:5 & !misi:malam_demam | sekte:bangunan:dapur:1 & sekte:murid:5 & misi:lonceng_pagi", "di": "rumah", "siapa": "alkemis", "sekali": true, "isi": [
		{"w": "", "t": "Madam Su turun dari Cloud Boat, melewati barisan penyambut, dan langsung masuk dapur. Dari dalam terdengar bunyi panci dibanting."},
		"Ini siapa yang masak? Sini, maju! Kuahnya hambar, sayurnya kayak dicuci pakai air mata! Anak-anak sebanyak ini kamu kasih makan begini?",
		{"pilih": [
			{"t": "Maaf, Madam. Tolong ajari kami.", "barang": {"garam": -10}, "setia": 5, "isi": ["Nah, begitu dong. Garamnya mana? Bukan segitu! Kamu mau masak apa mau nangis?", {"w": "", "t": "Tiga hari dia menguasai dapur. Waktu pulang, semua murid mengantarnya sampai dermaga sambil menggendong perut."}]},
			{"t": "Tolong periksa ruang obat juga, sekalian.", "beri": {"p_heal": 4, "p_qi": 2}, "setia": -2, "isi": ["Baru datang sudah disuruh kerja. Untung aku sayang. Mana kualinya?", {"w": "", "t": "Pilnya jadi, mutunya bagus. Tapi enam murid yang disuruh jadi asisten sekarang berjalan pelan-pelan kalau mendengar suara panci."}]},
			{"t": "Di sini aku ketuanya, Madam.", "nama": 2, "setia": -1, "isi": ["Oh, sudah jadi ketua sekarang? Ketua yang dulu minum obat saja harus kupencet hidungnya?", {"w": "", "t": "Seisi dapur mendengarnya. Kewibawaanmu di mata tamu naik, di mata murid turun, dan Madam Su tetap menambahkan garam."}]}]}]},

	"ikan_fangyu": {"judul": "Ikan Asin untuk Seluruh Asrama", "jika": "sekte:tokoh:fangyu:1 & sesudah:dewmarket & sebelum:bertahan_dulu", "di": "rumah", "siapa": "fangyu", "sekali": true, "isi": [
		{"w": "", "t": "Gerobak dari pelabuhan menurunkan enam gentong. Baunya sampai lebih dulu daripada gerobaknya. Di tutupnya ada tulisan: 'Untuk Fang Yu. Jangan dimakan sendiri. Bapak.'"},
		"Kata Bapak ini buat seminggu, Master. Bapak kira aku makan segentong sehari. ...Dia belum pernah naik gunung, jadi dia kira di sini nggak ada apa-apa.",
		{"pilih": [
			{"t": "Bagi ke dapur. Malam ini semua makan ikan bapakmu.", "barang": {"ikan": 18}, "setia": 2, "isi": ["Semua? Aku bilang ke Bapak, ya! Aku tulis siapa saja yang nambah!", {"w": "", "t": "Yang nambah sebelas orang. He Shi ditulis tiga kali."}]},
			{"t": "Jual sebagian di pasar, uangnya kirim ke bapakmu.", "uang": 60, "nama": 2, "isi": [{"w": "", "t": "Bapaknya mengembalikan uang itu bersama dua gentong lagi, dan satu kalimat: 'Bapak kirim ikan, bukan dagangan.' Uangnya akhirnya masuk kas."}]},
			{"t": "Undang bapakmu ke sini, biar dia lihat sendiri.", "uang": -40, "setia": 5, "isi": ["Dia mabuk laut, Master. Nelayan, tapi mabuk laut. Jangan bilang siapa-siapa.", {"w": "", "t": "Dia datang seminggu kemudian, hijau dari kepala sampai kaki. Dia melihat asrama, dapur, dan ranjang anaknya. Lalu dia duduk di tangga gunung, lama, membelakangi semua orang."}]}]}]},
}
