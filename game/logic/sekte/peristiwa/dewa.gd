extends RefCounted
## Kejadian sesudah orang mulai berdoa kepada pemain. Format: logic/sekte/peristiwa.gd.
const P := {
	"doa_judi": {"judul": "Doa Nomor Empat Belas", "jika": "sekte:bangunan:kuil_dewa:1", "di": "rumah", "jeda": 50, "isi": [
		"Kamu bisa mendengar doa sekarang. Kebanyakan soal panen dan batuk. Yang keempat belas pagi ini berbunyi: 'Ya Dewa Cloudrest, tolong dadunya enam. Sekali saja. Kali ini aku sungguh berhenti.'",
		{"pilih": [
			{"t": "Kabulkan. Dadunya enam.", "iman": 12, "resah": 3, "isi": ["Dia menang besar dan menyumbang lampion untuk kuilmu. Dia tidak berhenti. Tujuh temannya mulai berdoa juga."]},
			{"t": "Biarkan dadunya jatuh sendiri.", "nama": 1, "isi": ["Dadunya satu. Dia memandang langit lama sekali, lalu pulang lebih awal. Istrinya mengirim doa terima kasih. Dewa mana yang dimaksud, tidak disebut."]},
			{"t": "Berdirikan dadunya di ujung.", "iman": 5, "resah": -2, "nama": -1, "isi": ["Dadu itu berdiri di ujungnya, berputar pelan, tidak pernah jatuh. Seisi rumah judi bubar sambil menjerit. Pemilik rumah judinya mengirim protes ke kuil, tertulis, tiga lembar."]}]}]},

	"dua_petani": {"judul": "Hujan atau Cerah", "jika": "sekte:bangunan:kuil_dewa:1", "di": "rumah", "jeda": 70, "isi": [
		"Dua petani berdoa bersamaan. Yang satu minta hujan untuk padinya. Yang satu minta cerah untuk garam jemurannya. Mereka bertetangga. Mereka juga kakak beradik.",
		{"pilih": [
			{"t": "Hujan. Orang butuh nasi.", "barang": {"beras": 45}, "iman": -4, "isi": ["Sawahnya menghijau. Garamnya kembali jadi laut. Si adik membawa persembahannya pulang lagi dari kuil, sambil minta maaf ke patungmu."]},
			{"t": "Cerah. Garam juga tidak bisa menunggu.", "barang": {"garam": 30}, "iman": -4, "isi": ["Garamnya putih menggunung. Si kakak mengangkut air dari sungai seharian. Malamnya si adik ikut mengangkut."]},
			{"t": "Hujan di sebelah kiri pagar, cerah di kanan.", "iman": 10, "nama": 2, "resah": 3, "isi": ["Garis hujannya lurus seperti penggaris. Orang berdatangan untuk melihat. Dalam seminggu ada empat puluh tetangga lain yang mengirim denah kebunnya."]}]}]},

	"nabi_palsu": {"judul": "Kitab yang Tidak Pernah Kamu Tulis", "jika": "sekte:bangunan:kuil_dewa:1 & sekte:iman:200 & !sekte:bertopeng:1", "di": "kota", "sekali": true, "isi": [
		"Di alun-alun, seorang pria berjubah emas berkhotbah atas namamu. Menurut kitabnya, kamu melarang orang makan bawang, dan setiap pengikut wajib menyerahkan sepersepuluh hartanya. Kepadanya.",
		{"pilih": [
			{"t": "Muncul di sebelahnya, sambil makan bawang.", "iman": 15, "nama": 3, "resah": 2, "isi": ["Kerumunan melihatmu mengunyah. Pria itu mencoba menafsirkannya sebagai ujian. Tidak berhasil. Pengikutnya yang sudah telanjur membuang bawang minta ganti rugi."]},
			{"t": "Datangi dia malam-malam, berdua saja.", "iman": -5, "calon": {"nama": "Ren Fu", "jk": "l", "bakat": 52, "akar": "petir", "asal": "juru_tulis", "umur": 38, "riwayat": ["Pernah jadi nabi palsu atas nama Ketua. Kitabnya sudah dibakar sendiri."]}, "isi": ["Dia menangis. Dulu dia sungguh percaya, katanya, lalu ada yang memberinya uang, lalu dia lupa yang mana duluan. Dia bertanya apakah tempatmu menerima orang yang pandai bicara."]},
			{"t": "Kitabnya lumayan. Cabut soal bawang, setor hasilnya.", "uang": 260, "iman": 5, "nama": -8, "isi": ["Kas kuil penuh. Seorang nenek menyerahkan satu dari sepuluh telurnya sambil tersenyum. Kamu tidak bisa memakan telur itu."]}]}]},

	"hidung_patung": {"judul": "Hidung Patungmu", "jika": "sekte:bangunan:patung:1", "di": "rumah", "sekali": true, "siapa": "gutao", "isi": [
		"Hidung patung Ketua aus. Orang percaya kalau diusap dapat jodoh. Setahun lagi rata dengan pipi. Ini perkiraannya, kugambar.",
		{"w": "", "t": "Gambarnya sangat teliti dan sangat tidak menyenangkan untuk dilihat."},
		{"pilih": [
			{"t": "Biarkan. Hidungku memang untuk umum.", "nama": 4, "setia": 1, "uang": -20, "isi": ["Baik. Kubuatkan antrean dan talinya. Pagi untuk yang mencari jodoh, sore untuk yang mau mengembalikan."]},
			{"t": "Pagari patungnya.", "nama": -3, "setia": 2, "uang": 30, "isi": ["Sudah dipagari. Sekarang mereka mengusap pagarnya. Ada yang membeli bekas serpihan hidungnya. Kucatat sebagai pemasukan lain-lain."]},
			{"t": "Hidungnya ganti pakai emas.", "uang": -220, "nama": 9, "isi": ["Dua malam sesudah dipasang, hidungnya dicuri. Pencurinya mengembalikan seminggu kemudian. Katanya dia langsung dapat jodoh dan merasa tidak enak."]}]}]},

	"anak_sakit_doa": {"judul": "Doa yang Tidak Bisa Ditawar", "jika": "sekte:bangunan:kuil_dewa:1 & sekte:iman:100", "di": "rumah", "genting": true, "sekali": true, "isi": [
		"Di antara ratusan doa, ada satu yang tidak meminta apa-apa. Seorang ayah menggendong anaknya menaiki seribu anak tangga, duduk di lantai kuil, dan hanya bilang, \"Tolong temani kami.\"",
		"Kamu melihat napas anak itu. Kamu dewa, atau hampir. Kamu tahu mana yang masih bisa ditolong dan mana yang sudah tidak.",
		{"pilih": [
			{"t": "Bakar kekuatanku. Coba saja, walau mustahil.", "iman": -40, "nama": 6, "isi": [{"acak": [
				[1, ["Subuhnya anak itu bangun dan minta bubur. Kamu tidak pernah bisa menjelaskan kenapa kali itu berhasil. Ayahnya memeluk kakimu, dan kamu ikut duduk di lantai karena lututmu tidak kuat."]],
				[1, ["Kamu mencoba sampai pagi. Anak itu pergi sebentar sebelum matahari terbit, hangat, sambil memegang jarimu. Ayahnya bilang terima kasih. Kata itu tidak pernah seberat ini."]]]}]},
			{"t": "Duduk di sebelah mereka, sampai selesai.", "setia": 5, "iman": -5, "isi": ["Kamu tidak berjanji apa-apa. Kalian bertiga melihat lampu-lampu desa. Anak itu bertanya bintang itu siapa yang memasang. Kamu bilang tidak tahu. Dia bilang, \"Bagus, ya.\" Itu kalimat terakhirnya."]},
			{"t": "Suruh pendeta mengurus. Aku tidak sanggup melihat.", "iman": 10, "setia": -5, "isi": ["Upacaranya indah, dan orang-orang memuji kebesaran kuilmu. Ayah itu beberapa kali menoleh ke arah patungmu, seperti menunggu seseorang keluar dari dalamnya."]}]}]},

	"surat_untuk_dewa": {"judul": "Surat dengan Gambar Kucing", "jika": "sekte:bangunan:kuil_dewa:1", "di": "rumah", "sekali": true, "isi": [
		"Di kotak persembahan ada surat dengan tulisan anak-anak. 'Dewa yang baik, kucingku mati. Kata Ibu dia ikut Dewa. Dia suka ikan tapi durinya dibuang dulu. Tolong ya. Dari Lin, umur enam.' Ada gambar kucingnya. Kakinya lima.",
		{"pilih": [
			{"t": "Balas suratnya, tulisan tangan sendiri.", "iman": 8, "nama": -1, "isi": ["'Dia sudah sampai. Durinya sudah kubuang.' Seminggu kemudian datang tiga ratus surat dari anak-anak lain, dan satu dari orang dewasa yang pura-pura jadi anak-anak. Kamu tidak keluar kamar empat hari."]},
			{"t": "Kirim seekor anak kucing ke rumahnya.", "iman": 4, "uang": -20, "nama": 2, "isi": ["Anak kucing itu tidur di pangkuan Lin sebelum pintunya tertutup. Suratnya yang kedua: 'Yang ini beda, tapi dia juga suka ikan. Tolong bilang ke yang lama aku nggak lupa.'"]},
			{"t": "Simpan suratnya di laci. Diam-diam.", "setia": 3, "isi": ["Kamu belum tahu harus menjawab apa. Suratnya kamu baca lagi tiap kali rapat terlalu panjang. Pernah sekali seorang tetua melihatmu mengusap mata dan rapatnya selesai lebih cepat."]}]}]},

	"formulir_langit": {"judul": "Formulir dari Atas", "jika": "sesudah:utusan_bersih & !sesudah:lingxiao", "di": "rumah", "siapa": "lingxiao", "sekali": true, "genting": true, "isi": [
		{"w": "", "t": "Ling Xiao berdiri di aulamu. Lantai di bawah kakinya jadi lebih bersih daripada sebelum dia datang. Dia membawa gulungan yang ujungnya menggelinding sampai ke pintu."},
		"Mohon maaf mengganggu. Ini hanya soal administrasi. Makhluk yang menerima doa wajib mendaftarkan diri. Lampiran sembilan tentang jumlah lilin. Silakan diisi. Saya akan berdiri saja.",
		{"pilih": [
			{"t": "Isi semuanya, dengan jujur.", "iman": -15, "nama": 3, "isi": ["Rapi sekali. Terima kasih. Belum pernah ada yang mengisi kolom 'alasan'.", {"w": "", "t": "Dia membaca jawabanmu di kolom itu dua kali, melipatnya terpisah, dan menyimpannya di lengan baju."}]},
			{"t": "Isi dengan nama ayam He Shi.", "setia": 5, "iman": -5, "isi": ["'Jenderal'. Pangkat, jenderal. Persembahan, jagung. Baik. Semua kolom terisi, jadi ini sah.", {"w": "", "t": "Kamu tidak yakin apakah dia tidak mengerti, atau mengerti sekali."}]},
			{"t": "Duduk dulu. Baru kita bicara.", "iman": 10, "nama": -3, "isi": [{"w": "", "t": "Dia melihat kursi itu lama. Tangannya bergerak sedikit, lalu berhenti."}, "Terima kasih. Itu tidak ada dalam prosedur.", {"w": "", "t": "Gulungannya dia bawa pulang, kosong. Kata orang kota, ketua Cloudrest membuat marah langit."}]}]}]},

	"umat_bertengkar": {"judul": "Dua Aliran Satu Bangku", "jika": "sekte:bangunan:kuil_dewa:2 & sekte:iman:300", "di": "rumah", "sekali": true, "isi": [
		"Umatmu pecah jadi dua. Kelompok pertama yakin bangku di berandamu suci karena basah. Kelompok kedua yakin bangkunya suci dan basahnya cobaan. Mereka sudah saling melempar bantal.",
		{"pilih": [
			{"t": "Duduk di bangku itu, sambil makan semangka.", "iman": -10, "setia": 5, "isi": ["Kamu menawari semua orang. Tidak ada yang bisa bertengkar dengan mulut penuh semangka. Beberapa pengikut kecewa berat: dewanya meludahkan biji."]},
			{"t": "Dua-duanya benar.", "iman": 20, "resah": 5, "isi": ["Dua aliran jadi tiga. Yang ketiga percaya bahwa 'dua-duanya benar' adalah ajaran tertinggi, dan mereka yang paling galak."]},
			{"t": "Itu cuma bangku. Bangku guruku.", "iman": -15, "nama": 5, "isi": ["Kamu bercerita tentang seorang kakek yang suka teh encer. Banyak yang pulang. Yang tinggal bertanya apakah mereka boleh mengelapnya. Percuma, katamu, sebentar juga basah lagi."]}]}]},
}
