extends RefCounted
## Warga Benua Nine Provinces: tokoh bab 9 sampai 20, ketua sekte, tamu dari pulau lama, perajin tiap kota, warga desa.
## Format: CERITA.md. ada = {daerah: syarat}; obrol = ucapan terakhir yang syaratnya terpenuhi. id warga kota = <daerah>_toko|_racik|_jurus, warga desa = wg_*.
## Tamu lama ditulis ulang di sini (menimpa peta asalnya) hanya untuk menambah "ada" dan "obrol"; isi lamanya diambil lewat preload.
## Bendera pilihan yang boleh dipasang penulis bab: ikut_xiaoman ikut_heshi ikut_yuze (muncul di w63 sebelum bab 10), heshi_gugur, yanzhuo_gugur (tokohnya hilang).
const Embun := preload("res://logic/peta/embun.gd")
const Lentera := preload("res://logic/peta/lentera.gd")
const Kabut := preload("res://logic/peta/kabut.gd")
const Pasir := preload("res://logic/peta/pasir.gd")
const Puncak := preload("res://logic/peta/puncak.gd")
const NPCS := {
	# ---------- rumah: Cloudrest ----------
	"gutao": {"name": "Old Gu", "title": "Steward of Cloudrest", "art": "npc_gutao", "role": "cerita", "ada": {"w63": ""}, "obrol": [
		["", ["Injak batunya, jangan daunnya. Yang sebelah situ baru kusapu.", "Empat puluh tahun aku menyapu di sini. Sapu yang patah empat puluh. Yang ini retak, jadi belum kuhitung."]],
		["sesudah:penyapu", ["Aku sudah mulai buku baru. Halaman satu: ketua datang, satu orang. Barang bawaan sedikit. Utang belum ada, tapi baru hari pertama.", "Kalau lapar, di belakang ada ubi. Jumlahnya sebelas. Kutulis juga, supaya kalau berkurang kita sama-sama tahu siapa."]],
		["sesudah:tiga_orang", ["Penghuni sekarang lima, ditambah satu ayam. Ayamnya makan paling rajin.", "Dulu aku menyapu supaya tempat ini tidak malu kalau ada yang pulang. Sekarang aku menyapu karena kalian semua tidak ada yang mau lepas sepatu."]],
		["sesudah:tiga_orang & sekte:tokoh:fangyu:1", ["Penghuni sekarang tujuh, ditambah satu ayam. Ayamnya makan paling rajin. Fang Yu nomor dua.", "Dulu aku menyapu supaya tempat ini tidak malu kalau ada yang pulang. Sekarang aku menyapu karena kalian semua tidak ada yang mau lepas sepatu. Yang dari pulau paling parah. Lumpurnya dibawa sekalian."]],
		["sesudah:kios_sendiri", ["Pemasukan minggu ini lumayan. Pengeluaran juga lumayan, terutama piring. Xiaoman bilang piringnya jatuh sendiri. Tiga kali."]],
		["sesudah:papan_absen", ["Papan absen di aula kubaca tiap malam sebelum pintu dikunci. Yang terbalik kubaca dua kali, siapa tahu orangnya dengar.", "Lembar nomor tujuh paling sering kupegang. Biar tanganku ingat, kalau kepalaku mulai lupa."]],
		["sesudah:tetangga_baru", ["Kue dari Liu Sanqian sudah kucicipi. Kurang manis. Kutulis di buku sebagai upeti, bagian barang rusak."]],
		["sesudah:naik_kelas", ["Sejak turnamen, orang datang terus ke gerbang. Ada yang mau belajar, ada yang cuma mau pegang tembok. Temboknya sudah kukasih tulisan: boleh dipegang, jangan disandari."]],
		["sesudah:rumah_tangga", ["Di rumahmu sekarang lampu menyala sampai malam. Minyaknya kutulis di kolom baru, 'boros yang tidak perlu ditegur'."]],
		["sesudah:lonceng_pagi", ["Anak-anak sekolah itu menggambar di lantai halaman pakai kapur. Harusnya kusapu. Sudah tiga hari aku menyapu memutarinya."]],
		["misi:absen_kurang & sebelum:wuming", ["Dua malam ini aku tidak tidur. Kuhitung ranjang yang kosong, lalu kuhitung lagi, siapa tahu aku salah. Biasanya aku senang kalau hitunganku tidak pernah salah."]],
		["sesudah:gelap_terang", ["Yang pulang sudah kucatat semua. Kuhitung sambil kupegang pundaknya satu-satu, supaya yakin."]],
		["misi:tiga_panji & sebelum:matahari_terbenam", ["Perban tinggal empat peti, beras cukup dua puluh hari. Sapu sudah kubagikan juga. Gagangnya Ironwood, lumayan buat memukul orang."]],
		["sesudah:papan_baru", ["Papan nama di Ancestral Hall kubersihkan tiap subuh. Aku tahu tidak akan berdebu dalam semalam. Aku cuma mau menyapa mereka."]],
		["sesudah:satu_atap", ["Semalam semua ketua sekte antre ambil nasi di dapur kita. Mereka ribut soal siapa yang paling depan, jadi kusuruh antre menurut umur. Aku yang paling depan."]],
		["sesudah:iman", ["Ada orang menaruh dupa di depan sapuku. Katanya sapu suci. Sudah kubilang ini sapu keseratus dua, dan bulunya rontok."]],
		["misi:tangga", ["Kalau di atas nanti kotor, jangan malu. Bilang saja penyapunya sedang di bawah. Kalau bersih sekali, hati-hati. Tempat yang tidak pernah kotor itu tidak pernah didatangi orang."]],
		["tamat2", ["Bukuku sudah penuh. Di kolom kerugian paling bawah kutulis: sapu patah, seratus tiga. Di kolom sebelahnya: semua sudah pulang. Menurutku kita untung."]]]},
	"xiaoman": {"name": "Tang Xiaoman", "title": "First Disciple", "art": "npc_xiaoman", "role": "cerita", "ada": {"w63": "ikut_xiaoman | misi:dapur_kosong"}, "obrol": [
		["", ["Aku murid pertama, ya, Master. Pertama. Tolong ditulis yang besar.", "Dompetmu jatuh tadi. ...Ini. Isinya lengkap, kok. Coba hitung dulu, biar kita sama-sama enak."]],
		["sesudah:topeng", ["Kuncinya menyamar itu di punggung, Master. Orang kaya punggungnya malas, orang miskin punggungnya siap-siap. Punggungmu masih kelihatan kayak orang yang mau pidato."]],
		["sesudah:lelang", ["Muka tuan muda Red Kite waktu itu... aduh. Tiap mau tidur kuingat-ingat lagi. Bukan karena Master keren, ya! Mukanya aja yang lucu."]],
		["sesudah:papan_absen", ["Aku janji sama Qi An, tiap pagi aku yang teriak namanya duluan. Kemarin aku lupa. Terus aku belikan dia bakpao, dan dia malah minta maaf sama aku. Kan jadi nggak enak."]],
		["sesudah:malam_obor", ["Waktu obornya kelihatan di kaki gunung, aku sudah hitung jalan kabur. Ada tiga. Aku bilang ke He Shi, kita lewat yang mana? Dia malah angkat pintu gerbang. Ya sudah, aku ikut angkat."]],
		["sesudah:final", ["Aku taruh taruhan buat Master menang. Semua tabunganku. ...Bukan karena yakin! Peluangnya bagus, itu saja. Matematika."]],
		["sesudah:lonceng_pagi", ["Aku disuruh mengajar anak-anak kecil berhitung. Sekarang mereka jago menghitung uang kembalian. Guru lain protes, katanya itu bukan pelajaran. Lho, justru itu!"]],
		["misi:absen_kurang & sebelum:wuming", ["Dia sering duduk di sebelahku waktu makan, Master. Tiap hari. Dan aku nggak bisa ingat terakhir kali kami ngobrol soal apa. Jahat banget ya aku."]],
		["misi:tiga_panji & sebelum:matahari_terbenam", ["Dulu kalau ada ribut-ribut aku yang pertama lari. Sekarang kakiku nggak mau. Kurang ajar memang, kaki ini."]],
		["misi:papan_baru", ["Aku nulis nama-nama di papan itu sendiri. Tulisanku jelek, tapi aku yang minta. Soalnya mereka semua pernah kucopet, dan nggak ada satu pun yang marah."]],
		["sesudah:satu_atap", ["Bayangin, Master. Bekas copet Dewmarket sekarang dipanggil 'Senior Tang' sama anaknya ketua sekte. Kusuruh ulang tiga kali. Enak didengarnya."]],
		["misi:tangga", ["Di langit ada pasar nggak? Kalau ada, bawakan aku sesuatu. Kalau nggak ada... cepat pulang aja, deh. Aku nggak bilang kangen, ya. Aku bilang cepat."]],
		["tamat2", ["Master tahu nggak, dompetmu sudah kucopet tiap hari sejak aku masuk sini. Tiap hari juga kukembalikan, kuisi satu keping. Coba dihitung. ...Itu uang sekolahku. Lunas, ya."]]]},
	"heshi": {"name": "He Shi", "title": "Second Disciple", "art": "npc_heshi", "role": "cerita", "ada": {"w63": "ikut_heshi & !heshi_gugur | misi:dapur_kosong & !heshi_gugur"}, "obrol": [
		["", ["Master.", {"w": "", "t": "Dia mengangguk. Di bahunya seekor ayam ikut mengangguk."}, "Ini Jenderal."]],
		["sesudah:kios_sendiri", ["Batu. Sudah kuangkat. Semua.", {"w": "", "t": "Kamu menengok. Tumpukan batu yang kemarin sebesar gubuk sekarang tersusun rapi jadi pagar. Jenderal bertengger di pojoknya, memeriksa."}]],
		["sesudah:misi_pertama", ["Aku kuat. Yang lain cepat. Jadi aku depan.", "Itu saja. Rencananya."]],
		["sesudah:malam_obor", ["Pintu gerbang rusak. Maaf. Kupakai memukul orang."]],
		["sesudah:naik_kelas", ["Banyak murid baru. Mereka takut sama aku. Jadi Jenderal yang kusuruh maju duluan.", {"w": "", "t": "Di belakangnya, tiga murid kecil sedang bergantian memberi makan Jenderal."}]],
		["sesudah:lonceng_pagi", ["Aku ikut sekolah. Belajar menulis. Duduk paling belakang, soalnya bangkunya kecil.", {"w": "", "t": "Dia memperlihatkan kertasnya. Ada satu kata, ditulis tiga puluh kali, makin lama makin bagus: 'rumah'."}]],
		["misi:absen_kurang & sebelum:wuming", ["Aku jaga gerbang. Kalau ada yang pulang malam-malam, pintunya harus sudah terbuka."]],
		["misi:tiga_panji & sebelum:heshi_di_gerbang", ["Gerbang, aku. Jangan khawatir, Master. Tolong jaga Jenderal saja."]],
		["sesudah:heshi_di_gerbang", ["Lukanya sudah kering. Kata tabib, orang lain sudah mati tiga kali. Aku bilang, berarti masih hemat."]],
		["sesudah:satu_atap", ["Dulu orang panggil aku 'hei'. Atau 'kamu yang besar'. Sekarang 'Kakak He'.", "...Aku suka."]],
		["misi:tangga", ["Pergilah, Master. Gerbang kujaga. Terbuka, tapi kujaga."]],
		["tamat2", ["Master sudah pulang. Ya sudah.", {"w": "", "t": "Dia menggeser badannya. Di sebelahnya, di bangku panjang dekat gerbang, sudah ada tempat kosong yang dia lap dengan lengan baju."}]]]},
	"yuze": {"name": "Ling Yuze", "title": "Third Disciple", "art": "npc_yuze", "role": "cerita", "ada": {"w63": "ikut_yuze | misi:dapur_kosong"}, "obrol": [
		["", ["Aku memilih sekte ini karena pemandangannya. Bukan karena sekte lain tidak menerimaku. Mereka menerimaku. Aku yang menolak mereka semua.", "Kamarku yang dekat lampu taman, ya. Kebetulan saja. Aku suka... lampu."]],
		["sesudah:kios_sendiri", ["Aku disuruh menjaga kios. Aku, yang menguasai Sun Palm di umur empat belas. Tadi ada nenek yang menawar, dan aku kalah. Aku tidak mau membicarakannya."]],
		["sesudah:hilang_di_kabut", ["Kabut itu tidak menakutkan. Aku cuma berjalan cepat karena sudah waktunya makan. Sambil menggandeng He Shi. Supaya dia tidak hilang."]],
		["sesudah:malam_obor", ["Di Golden Crow, kalau diserang, yang lemah ditaruh di depan. Semalam Master berdiri di depan kami semua. Aku... sedang memikirkan apakah itu strategi yang bagus."]],
		["sesudah:final", ["Yan Shuo itu dulu kakak seperguruanku. Dia yang diam-diam menyisakan makan malam waktu aku dihukum. Kalau bertemu dia lagi, bilang aku masih lebih tampan."]],
		["sesudah:lonceng_pagi", ["Seorang anak bertanya kenapa aku tidur dengan lampu. Kubilang, supaya gelapnya tidak merasa kesepian. Dia percaya. Sekarang aku juga agak percaya."]],
		["misi:absen_kurang & sebelum:wuming", ["Dia pernah menaruh lampu minyak di depan pintuku, malam-malam, tanpa bilang apa-apa. Baru sekarang aku sadar itu dia. Bawa aku kalau kamu mencarinya. Ke tempat gelap pun tidak apa-apa."]],
		["misi:tiga_panji & sebelum:matahari_terbenam", ["Yang di seberang itu orang-orang yang dulu makan semeja denganku. Aku akan tetap berdiri di sini. Cuma, jangan suruh aku menghitung berapa yang kukenal."]],
		["sesudah:sesudah_perang", ["Beberapa murid Golden Crow yang kalah minta diterima di sini. Aku yang membukakan pintu. Aku bilang kamarnya boleh pilih, asal jangan yang dekat lampu taman."]],
		["sesudah:satu_atap", ["Semalam lampuku kehabisan minyak, dan aku tidak bangun. Sampai pagi! Gelap total! Tolong jangan bilang siapa-siapa. ...Eh, bilang saja, deh. Itu prestasi."]],
		["misi:tangga", ["Kalau kamu tidak kembali, aku yang jadi murid terkuat di sini. Jadi cepat kembali. Aku tidak suka menang tanpa lawan."]],
		["tamat2", ["Aku sudah memutuskan: sekte ini lumayan. Silakan bangga, Master. Aku jarang memuji. Tadi pagi kepada cermin, dan sekarang."]]]},
	"qian7": {"name": "Qi An", "title": "Disciple Number Seven", "art": "npc_qian7", "role": "cerita",
		"ada": {"w63": "misi:nama_yang_lupa & sebelum:emas_dan_beras | misi:bangku_ketujuh", "w36": "misi:pengkhianat & sebelum:pengkhianat"}, "obrol": [
		["", ["Eh. Master menyapaku?", "Nggak apa-apa, aku cuma kaget. Biasanya orang ngomong ke yang di sebelahku. Padahal di sebelahku nggak ada siapa-siapa."]],
		["sesudah:nama_yang_lupa", ["Dulu waktu kecil aku main petak umpet, dan nggak ada yang mencariku. Bukan mereka jahat. Mereka benar-benar lupa kalau aku ikut main. Aku sembunyi sampai pagi."]],
		["sesudah:nama_yang_lupa & ingat_qian", ["Master kemarin manggil namaku dari seberang halaman. Tanpa lihat papan. Aku sampai pura-pura nggak dengar, biar dipanggil sekali lagi."]],
		["sesudah:papan_absen", ["Lembar namaku diukir He Shi, Master. Diukir, lho, bukan ditulis. Jadi nggak bisa luntur.", "Tiap malam kuperiksa apa lembarku masih di pakunya. Masih. Terus aku bisa tidur."]],
		["sesudah:tetangga_baru", ["Waktu penyerangan, ada empat orang Willow Bridge lewat persis di depanku. Nggak ada yang lihat. Jadi kuikat tali sepatu mereka satu sama lain."]],
		["sesudah:naik_kelas", ["Ada orang yang tiap minggu menyapaku di pasar. Bajunya gelap, orangnya sopan. Dia nggak pernah lupa namaku. Aneh, ya, ada orang asing yang ingat terus."]],
		["sesudah:lonceng_pagi", ["Aku dapat giliran jaga malam lagi. Nggak apa-apa. Kayaknya yang membuat jadwal lupa kalau kemarin juga aku."]],
		["sesudah:rapat_tidur", ["Master, kalau suatu hari aku nggak ada, kira-kira berapa lama baru ada yang sadar? ...Bercanda. Tehnya sudah kutaruh di meja."]],
		["peta:w36", ["Master mencariku sampai ke sini? Aku?", {"w": "", "t": "Air kuil memantulkan wajahnya. Baru kali ini kamu sadar, dia kelihatan sangat lelah."}]],
		["misi:bangku_ketujuh & peta:w63", ["Aku pulang, Master. Aku nggak tahu harus berdiri di mana, jadi dari tadi aku berdiri di sini."]],
		["sesudah:bangku_ketujuh", ["Bangku ketujuh dari gerbang itu sekarang ada namanya. Orang lain boleh duduk, tapi harus bilang permisi dulu. Aku suka sekali kalau mereka bilang permisi."]],
		["sesudah:sesudah_perang", ["Yang gugur kutulis semua di bukuku, lengkap sama makanan kesukaannya. Aku tahu rasanya dilupakan. Jadi aku nggak akan melupakan mereka."]],
		["sesudah:satu_atap", ["Tadi pagi tiga orang menyapaku. TIGA, Master. Satu salah nama, tapi dia berusaha."]],
		["misi:tangga", ["Kalau di atas nggak ada yang ingat namamu, Master, ingat saja ada aku. Aku ahlinya mengingat."]],
		["tamat2", ["Hari ini aku iseng main petak umpet sama anak-anak sekolah. Aku ketahuan. Pertama yang ketahuan! Aku senang sekali sampai mereka bingung."]]]},
	# ---------- kota dan istana ----------
	"bibisun": {"name": "Auntie Sun", "title": "Innkeeper of Nine Veins Port", "art": "npc_bibisun", "role": "cerita", "ada": {"w83": ""}, "obrol": [
		["", ["Baru turun kapal? Mukamu masih hijau. Duduk dulu, jangan di dekat jendela, nanti kalau muntah kena jemuranku.", "Semua kapal yang masuk pelabuhan ini aku tahu namanya, muatannya, dan utang kaptennya."]],
		["sesudah:bibi_sun", ["Cloudrest itu di sebelah barat, naik terus. Di sana cuma ada satu orang tua yang menyapu. Baik orangnya, tapi jangan injak daunnya."]],
		["sesudah:tiga_orang", ["Katanya di atas sana sudah ada atap? Bagus! Sudah empat puluh tahun tukang genteng di sini menunggu ada yang pesan ke gunung itu. Yang menunggu sudah ganti dua generasi."]],
		["sesudah:lelang", ["Kabarmu di lelang Dewmarket sampai ke sini lebih cepat dari kapalnya. Di cerita versi sini, kamu tingginya tiga meter. Kubiarkan saja, bagus buat usaha penginapanku."]],
		["sesudah:bajak_lonceng", ["Laut utara sudah aman sejak kamu bereskan bajak itu. Yang rugi cuma satu, si pembuat pedang kayu. Dulu semua nelayan beli dari dia."]],
		["sesudah:rumah_tangga", ["Sudah berumah tangga rupanya! Dengar nasihat Bibi: jangan pernah bilang masakannya 'unik'. Suamiku dulu bilang begitu. Sekali."]],
		["misi:tiga_panji & sebelum:sesudah_perang", ["Pengungsi kutampung di lantai dua, gratis. Jangan bilang siapa-siapa kalau gratis. Kutulis di pintunya 'kamar mahal', supaya yang mampu tidak ikut masuk."]],
		["sesudah:satu_atap", ["Sekarang kapal dari sembilan provinsi antre bongkar muat di sini. Utang para kapten lunas semua. Aku sampai bingung mau mengomel soal apa."]],
		["tamat2", ["Kemarin ada tamu turun dari kapal yang tidak ada di buku pelabuhan. Bajunya bersih sekali. Dia minta kamar yang ada bangkunya. Kuberi dua, biar puas."]]]},
	"lian": {"name": "Zhao Lian", "title": "Princess of Great Zhao", "art": "npc_lian", "role": "cerita", "suka": {"teh": 1, "beras": 1},
		"ada": {"w33": "misi:ke_zhaojing & sebelum:lebih_kuat & !pasangan:lian | misi:rapat_tidur & !pasangan:lian", "w63": "pasangan:lian | misi:surat_istana & sebelum:surat_istana"}, "obrol": [
		["", ["Maaf, aku sedang menghitung. Kalau aku berhenti di tengah, tiga belas gerobak beras bisa hilang tanpa ada yang mencuri."]],
		["sesudah:putri_gandum", ["Di atas kertas, lumbung kita cukup untuk tiga tahun. Aku pernah turun memeriksanya. Cukup untuk tujuh bulan, dan sebagian isinya batu.", "Kamu orang pertama yang bertanya apa yang kulakukan, bukan siapa ayahku. Aku jadi harus memikirkan jawabannya."]],
		["sesudah:naik_kelas", ["Nanti sore ada upacara menyambut upacara besok. Kalau kamu melihat aku keluar lewat jendela dapur, tolong jangan memberi hormat. Nanti ketahuan."]],
		["hati:lian:5", ["Aku menyimpan catatan orang-orang yang bicara jujur kepadaku. Isinya empat orang. Yang satu ayam di dapur istana, soalnya dia selalu protes. Kamu nomor dua."]],
		["peta:w63 & misi:surat_istana & !pasangan:lian", ["Rumahmu enak. Tidak ada yang mengumumkan namaku waktu aku masuk. Aku sampai mundur dan masuk sekali lagi, cuma untuk menikmatinya."]],
		["sesudah:rapat_tidur", ["Sekarang kamu tahu juga soal Ayah. Dulu aku pura-pura percaya dia tidur, dan dia pura-pura percaya aku percaya. Dengkurannya selalu berhenti waktu menteri keuangan bicara."]],
		["sesudah:lumbung_timur", ["Dengan lumbung di timur, harga beras tidak bisa lagi dimainkan satu orang. Dulu aku membayangkan hari ini akan terasa megah. Ternyata rasanya cuma lapar. Ayo makan."]],
		["peta:w63 & pasangan:lian", ["Aku bangun sebelum ayam Jenderal, lalu ingat tidak ada rapat. Jadi aku tidur lagi. Umur segini, baru sekarang aku tahu rasanya tidur lagi.", "Old Gu mengizinkanku memeriksa pembukuan. Kami duduk berdua sepanjang sore tanpa bicara. Menurutku kami bersahabat."]],
		["sesudah:wasiat", ["Ayah meninggalkan cap kerajaan, sebelas gudang kosong, dan sepasang sandal yang sudah tipis. Cap dan gudangnya kuurus. Sandalnya kusimpan di kamarku."]],
		["sesudah:wasiat & takhta_lian", ["Mereka memanggilku Yang Mulia sekarang. Perintah pertamaku, semua upacara di atas satu jam harus menyediakan kursi untuk rakyat yang menonton. Sekarang upacaranya pendek-pendek. Aneh, ya."]],
		["sesudah:wasiat & takhta_kosong", ["Singgasananya kosong, dan ternyata beras tetap sampai ke pasar. Beberapa menteri kecewa sekali melihat itu."]],
		["sesudah:sesudah_perang", ["Aku menulis surat untuk keluarga setiap prajurit yang tidak pulang, dari dua belah pihak. Tanganku kram. Kupikir itu paling sedikit yang bisa kulakukan."]],
		["sesudah:satu_atap", ["Sembilan provinsi, satu daftar harga beras. Aku tahu orang lain bermimpi soal hal yang lebih indah. Tapi aku tidur nyenyak semalam."]],
		["peta:w63 & pasangan:lian & sesudah:satu_atap", ["Kalau kamu berangkat jauh lagi, pamit dulu di dapur, jangan di gerbang. Di gerbang rasanya seperti upacara. Di dapur rasanya seperti kamu pulang nanti sore."]],
		["tamat2 & pasangan:lian", ["Beras barunya sudah matang. Duduk di sini, di sebelahku. Kursinya cuma bangku kayu, tidak ada sandarannya. Aku pernah dekat sekali dengan takhta, dan yang ini lebih enak."]],
		["tamat2 & !pasangan:lian", ["Rakyat mulai lupa siapa nama kaisarnya, tapi semua hafal harga beras minggu ini. Kata Ayah dulu, itu tanda negeri sehat. Kupikir waktu itu dia mengigau."]]],
		"balas_suka": ["Ini wanginya masih baru. Terima kasih. Jangan bilang juru upacara, nanti hadiahnya diberi pidato dulu."],
		"balas": ["Terima kasih. Kusimpan di laci yang tidak diketahui juru upacara."]},
	"shuo": {"name": "Yan Shuo", "title": "The Laughing Blade", "art": "npc_shuo", "role": "cerita", "suka": {"garam": 1, "arak": 1},
		"ada": {"w33": "sesudah:final & sebelum:naik_kelas", "w63": "pasangan:shuo | misi:beranda"}, "obrol": [
		["", ["Ha! Lawan yang bikin rusukku retak dua! Sini, duduk! Aku sudah masak kebanyakan, dan aku tidak percaya sama orang yang makan sedikit."]],
		["sesudah:putri_gandum", ["Ayahku mengirim surat. Isinya satu kalimat: 'Kamu kalah.' Kubalas satu kalimat juga: 'Iya, seru sekali!' Sepertinya aku belum boleh pulang."]],
		["misi:beranda", ["Kebetulan aku lewat, kebetulan dapurmu besar, dan kebetulan aku bawa tujuh wajan. Boleh menumpang? Aku bayar pakai makan malam."]],
		["sesudah:beranda & hati:shuo:5", ["Di rumah ayahku, yang kalah makan paling akhir. Di sini tadi yang makan paling akhir malah kamu, soalnya kamu sibuk mengambilkan piring orang. Aku melihatinya terus sampai supku gosong."]],
		["sesudah:lonceng_pagi", ["Anak-anak itu kuajari dua hal: cara memegang pisau, dan cara mengiris daun bawang. Gerakannya sama persis. Yang kedua lebih berguna."]],
		["pasangan:shuo", ["Kamu mau makan apa malam ini? Jangan jawab 'terserah'. Terakhir kali kamu bilang terserah, aku masak sebelas macam."]],
		["misi:absen_kurang & sebelum:gelap_terang", ["Tiap malam kusisakan nasi buat yang belum pulang. Paginya masih utuh. Tidak apa-apa. Malam ini kumasak lagi."]],
		["misi:tiga_panji & sebelum:matahari_terbenam", ["Dari kecil aku tahu suara genderang ayahku. Dulu artinya makan malam. Aku tidak akan minta kamu mengampuninya. Aku cuma minta, kalau bisa, tanya dulu apa dia sudah makan."]],
		["sesudah:matahari_terbenam & yanzhuo_gugur", ["Aku masak makanan kesukaannya tadi. Telur dan nasi gosong. Orang sekaya itu, kesukaannya nasi gosong. Baru sekarang aku tahu dia tidak pernah berani bilang ke siapa-siapa."]],
		["sesudah:matahari_terbenam & !yanzhuo_gugur", ["Ayahku duduk di teras tadi pagi, melihat matahari terbit tanpa mengatur siapa pun. Aku kirim sup. Mangkuknya dikembalikan kosong. Itu surat paling panjang yang pernah dia kirim."]],
		["sesudah:satu_atap", ["Masak untuk satu sekte itu gampang. Masak untuk semua sekte sekaligus baru perang. Yang satu tidak makan daging, yang satu cuma makan daging, yang satu mau dagingnya minta izin dulu."]],
		["pasangan:shuo & sesudah:satu_atap", ["Sebelum kamu pergi jauh, kubekali dendeng, garam, dan arak kecil. Yang arak buat orang yang kamu temui di jalan. Orang asing jadi cepat jujur kalau dikasih arak."]],
		["tamat2", ["Katanya di atas sana tidak ada dapur? Pantas mereka semua pucat. Kalau mereka turun, suruh ke sini. Panci besarnya sudah kusiapkan."]]],
		"balas_suka": ["Wah, ini yang bagus! Kamu tahu saja! Malam ini kumasak sesuatu, dan kamu yang dapat suapan pertama."],
		"balas": ["Ha, terima kasih! Aku tidak tahu ini buat apa, tapi pasti bisa dimasukkan ke sup."]},
	"zhaoheng": {"name": "Emperor Zhao Heng", "title": "Emperor of Great Zhao", "art": "npc_zhaoheng", "role": "cerita", "ada": {"w33": "sebelum:wasiat"}, "obrol": [
		["", [{"w": "", "t": "Kaisar Zhao Heng mendengkur di singgasananya. Dengkurannya teratur sekali, malah terlalu teratur."}, "...Zzz. Kalau mau mencuri, vas yang kiri. Yang kanan tiruan. Zzz."]],
		["sesudah:final", ["...Zzz. Pertandingannya bagus. Aku menonton dari balik tirai sambil tidur. Zzz."]],
		["sesudah:rapat_tidur", ["Oh, kamu. Boleh, aku bangun sebentar.", "Waktu muda aku selalu bicara di rapat, dan semua orang setuju. Sejak aku pura-pura tidur, baru aku tahu isi kepala mereka. Harusnya dari umur tiga puluh aku tidur."]],
		["sesudah:perang_harga", ["Anak perempuanku menghitung beras, anak laki-lakiku menghitung pasukan. Dua-duanya benar. Itu yang bikin orang tua susah tidur sungguhan."]],
		["misi:wasiat", ["Mendekat sedikit. Suaraku tinggal sedikit, jadi harus dihemat untuk hal yang penting. Bukan soal negeri. Soal anak-anakku."]]]},
	"kun": {"name": "Prince Zhao Kun", "title": "Crown Prince of Great Zhao", "art": "npc_kun", "role": "cerita",
		"ada": {"w33": "misi:ke_zhaojing & sebelum:gelap_terang | sesudah:sesudah_perang & takhta_kun", "w22": "sesudah:sesudah_perang & !takhta_kun"}, "obrol": [
		["", ["Jalanan kota ini kuperlebar dua tahun lalu. Orang menggerutu karena rumahnya digeser. Sekarang gerobak obat sampai sejam lebih cepat, dan tidak ada yang berterima kasih. Tidak apa-apa. Aku tidak melakukannya untuk itu."]],
		["sesudah:final", ["Kamu menang dengan rapi. Kalau sembilan provinsi dipimpin satu orang yang bisa bertarung seperti kamu dan berhitung seperti aku, tidak akan ada lagi desa yang terbakar karena dua sekte berebut sumur."]],
		["sesudah:rapat_tidur", ["Aku melihat tiga desa mati kelaparan waktu para ketua sekte bersidang sebelas hari soal tempat duduk. Umurku empat belas. Jadi maaf kalau aku tidak sabar dengan sidang."]],
		["sesudah:wasiat & takhta_lian", ["Ayah memilih Lian. Aku sudah membaca suratnya enam kali, mencari kalimat yang bisa kubantah. Tulisannya jelek sekali di bagian akhir. Tangannya pasti sudah gemetar."]],
		["sesudah:wasiat & takhta_kosong", ["Takhta kosong. Kalian menyebutnya kebijaksanaan. Aku menyebutnya pintu yang dibiarkan terbuka di malam hari."]],
		["sesudah:wasiat & takhta_kun", ["Kamu mendukungku. Aku tahu kamu sebetulnya ragu. Aku akan bekerja supaya kamu berhenti ragu, bukan supaya kamu diam. Beda, kan?"]],
		["peta:w22", ["Jangan panggil Pangeran. Di sini aku 'Kun yang cangkulnya bengkok'.", "Dulu aku pikir seratus karung itu angka. Ternyata seratus karung itu punggung. Kamu mau bantu mengangkat, atau cuma mau melihat?"]],
		["peta:w33 & takhta_kun & sesudah:sesudah_perang", ["Aku memulai perang itu karena yakin. Sampai sekarang masih ada orang yang menunduk kalau aku lewat, dan aku tidak tahu itu hormat atau takut. Aku mulai bertanya. Jawabannya lama datangnya."]],
		["tamat2", ["Kemarin seorang anak bertanya siapa penguasa dunia. Orang-orang menunjuk ke arah berbeda-beda, lalu mereka tertawa. Dulu aku akan marah. Kemarin aku ikut menunjuk, ke arah dapur."]]]},
	"fugui": {"name": "Jin Fugui", "title": "Master of the Heavenly Ledger", "art": "npc_fugui", "role": "cerita",
		"ada": {"w43": "!misi:dewmarket | misi:jual_pil", "w73": "misi:dewmarket & !misi:jual_pil"}, "obrol": [
		["", ["Selamat datang. Menyapaku gratis. Kujawab dengan senyum, juga gratis. Yang sesudah itu mulai dihitung.", "Aku tidak pernah menipu, Ketua. Aku hanya menunggu orang salah hitung, lalu mengucapkan terima kasih."]],
		["peta:w73", ["Kota kecil, harga kecil, tapi mulutnya besar. Aku suka datang ke sini. Di Ledger City semua orang sudah tahu kapan aku berbohong."]],
		["sesudah:lelang", ["Malam lelang itu kucatat sebagai hiburan. Tuan muda Red Kite pulang tanpa papan dan tanpa harga diri. Yang kedua tidak laku kujual lagi, barangnya sudah rusak."]],
		["sesudah:jual_pil & peta:w43", ["Pil buatanmu laku. Aku beli sepuluh, kubongkar, dan kuhitung ongkosnya. Untungmu kecil sekali. Kamu orang jujur, atau pedagang yang buruk. Dua-duanya bisa kumanfaatkan, dan sekarang kamu sudah kuberi tahu."]],
		["sesudah:kafilah", ["Kafilahmu mulai lewat jalan yang biasanya cuma dilewati kafilahku. Aku tidak marah. Aku cuma membeli semua penginapan di jalan itu tadi pagi."]],
		["misi:perang_harga & sebelum:perang_harga", ["Beras, Ketua. Aku membeli semuanya. Tidak ada aturan yang kulanggar, sudah kuperiksa dua kali. Kalau menurutmu itu jahat, buatlah aturannya. Aku akan patuh sampai aku menemukan celahnya."]],
		["sesudah:perang_harga", ["Kamu menang. Aku rugi empat puluh satu ribu, sembilan keping. Yang sembilan keping itu untuk makan siang yang tidak jadi kumakan. Boleh kutanya siapa yang mengajarimu bersabar? Aku mau membelinya."]],
		["sesudah:sesudah_perang", ["Perang itu bagus untuk dagang, kata orang. Orang itu tidak pernah menghitung pembeli yang mati. Aku pernah. Rugi, Ketua. Selalu rugi."]],
		["sesudah:satu_atap", ["Satu atap, satu timbangan, satu mata uang. Celahnya tinggal sedikit sekali. Ini tantangan terbesar dalam hidupku. Terima kasih, sungguh."]],
		["tamat2", ["Aku menghitung harga sebuah bangku kayu: enam keping. Lalu kuhitung berapa orang mau bayar supaya boleh duduk di bangkumu. Angkanya bikin aku menutup sempoa. Ada barang yang rusak kalau diberi harga."]]]},
	# ---------- lawan ----------
	"wuming": {"name": "Ye Wuming", "title": "Master of the Nether Moon", "art": "npc_wuming", "role": "cerita", "ada": {"w06": "misi:bangku_ketujuh"}, "obrol": [
		["", ["Kamu datang lagi, padahal sudah menang. Orang biasanya cuma datang ke sini kalau tidak punya tempat lain.", "Aku masih ingat semua nama mereka yang datang kepadaku. Seribu empat ratus dua belas orang. Kalau sektemu mau mengambil alih pekerjaan itu, silakan. Hafalannya mulai malam ini."]],
		["sesudah:sesudah_perang", ["Selama perang, tidak ada satu pun sekte yang meminta kembali jasad murid luar mereka. Kami yang menguburkan. Bukan karena baik. Kami sudah biasa membereskan yang ditinggal orang."]],
		["sesudah:satu_atap", ["Mereka memberiku kursi di sidang kalian. Kursi, dengan namaku. Aku duduk di lantai sepanjang hari pertama. Hari kedua aku duduk di ujungnya saja."]],
		["tamat2", ["Orang yang datang ke jurang ini makin sedikit. Kupikir aku akan kesepian. Ternyata aku menanam lobak. Lobaknya jelek, tapi tidak ada satu pun yang merasa dilupakan."]]]},
	"yanzhuo": {"name": "Yan Zhuo", "title": "The Setting Sun", "art": "npc_yanzhuo", "role": "cerita",
		"ada": {"w33": "misi:ke_zhaojing & sebelum:naik_kelas", "w46": "misi:papan_baru & !yanzhuo_gugur"}, "obrol": [
		["", ["Kamu berdiri di antara aku dan cahaya. Geser.", "Matahari tidak pernah minta izin untuk terbit. Ingat itu waktu tamuku duduk di kursi yang lebih tinggi darimu."]],
		["sesudah:final", ["Kamu mengalahkan anakku, dan dia tertawa. Tertawa! Aku membesarkannya dua puluh delapan tahun supaya tidak pernah punya alasan untuk itu. Kita akan bertemu lagi, dan aku tidak akan tertawa."]],
		["peta:w46", ["Duduklah. Bukan perintah. Aku... sedang belajar kalimat yang bukan perintah.", "Umur enam puluh enam, baru kulihat matahari terbenam dari awal sampai habis. Dari dulu aku selalu masuk ke dalam sebelum selesai. Ternyata sesudahnya ada bintang. Tidak ada yang berani memberitahuku."]],
		["peta:w46 & sesudah:satu_atap", ["Anakku mengirim resep nasi gosong. Di bawahnya dia tulis 'jangan suruh orang lain, masak sendiri'. Sudah tiga kali kucoba. Gosongnya selalu berlebihan."]],
		["peta:w46 & tamat2", ["Puncak ini mengaku tempat matahari tidur. Aku yang membuat cerita itu. Sekarang kalau ada anak bertanya, kujawab matahari tidak tidur, dia cuma gantian menerangi rumah orang lain."]]]},
	"lingxiao": {"name": "Ling Xiao", "title": "Envoy of the Heavenly Court", "art": "npc_lingxiao", "role": "cerita",
		"ada": {"w63": "misi:utusan_bersih & sebelum:utusan_bersih | tamat2 & akhir_bangku", "surga": "misi:tangga & sebelum:pilar_pilar | misi:yuncang & !tamat2 | tamat2 & !akhir_bangku"}, "obrol": [
		["", ["Selamat pagi. Terima kasih atas tawaran kursinya. Saya berdiri saja. Saya selalu berdiri."]],
		["peta:surga", ["Selamat datang. Mohon tidak bersandar pada pilar. Mereka sedang bekerja.", "Anda mencari tempat duduk? Tidak ada. Bukan karena kami lupa. Orang yang duduk mulai mengobrol, lalu mulai rindu, lalu ingin pulang. Itu sangat merepotkan."]],
		["peta:surga & misi:yuncang", ["Anda mengalahkan saya. Lutut saya gemetar. Tiga ratus delapan puluh tahun saya tidak tahu lutut bisa begitu.", {"w": "", "t": "Dia memandang anak tangga di sebelahmu. Pelan sekali, seperti orang yang melanggar hukum, dia duduk."}, "Oh. ...Oh. Jadi begini rasanya."]],
		["tamat2", ["Saya sudah duduk empat puluh satu kali hari ini. Saya mencatatnya. Kebiasaan lama."]],
		["tamat2 & akhir_bangku", ["Selamat pagi. Saya datang membawa formulir, tapi Old Gu menyuruh saya menyapu dulu. Lalu dia menyuruh saya minum teh. Formulirnya jadi alas cangkir. Saya rasa itu guna terbaiknya."]]]},
	"yuncang": {"name": "Yun Cang", "title": "Founder of Cloudrest", "art": "npc_yuncang", "role": "cerita",
		"ada": {"surga": "misi:pulang_lagi & !tamat2 | tamat2 & !akhir_bangku", "w63": "tamat2 & akhir_bangku"}, "obrol": [
		["", ["Empat ratus tahun aku mendengar mereka berdoa, dan tidak pernah kujawab. Bukan karena tidak peduli. Aku takut, kalau kujawab satu, aku akan turun.", "Bangku itu kubuat dari kayu sisa kandang ayam. Kakinya miring. Kalian menyimpannya sebagai pusaka? Ya ampun."]],
		["tamat2 & akhir_takhta", ["Takhtamu sudah kulihat. Kamu menaruh kursi lain di depannya, untuk yang datang mengadu. Hal sesederhana itu tidak pernah terpikir olehku. Aku kira adil itu artinya tidak punya tamu."]],
		["tamat2 & akhir_pilar", ["Giliranku menahan langit hari ini sampai sore. Sesudahnya giliran Stone Frog Sect. Mereka tidak pernah minta diganti, jadi harus diingatkan. Berat, tapi sekarang ada jam pulangnya."]],
		["peta:w63", ["Pohon itu dulu setinggi lututku.", {"w": "", "t": "Dia duduk di bangku pertama yang miring kakinya. Old Gu datang, melihat jejak sepatunya di daun yang baru disapu, menghela napas, lalu menyodorkan sapu."}, "Dia benar. Aku pergi empat ratus tahun tanpa piket."]]]},
	# ---------- ketua sekte ----------
	"liusan": {"name": "Liu Sanqian", "title": "Master of Willow Bridge Sect", "art": "npc_liusan", "role": "cerita",
		"ada": {"w53": "!misi:tagihan | misi:tangan_kosong", "w63": "misi:tagihan & !misi:tangan_kosong"}, "obrol": [
		["", ["Lewat jembatan tiga keping. Berdiri di jembatan dua keping. Bertanya harga, satu keping. Nah, sudah satu.", "Namaku Sanqian, artinya tiga keping. Kakakku Wuqian, lima keping. Dari lahir aku sudah didiskon."]],
		["peta:w63", ["Tol langit! Ada peraturannya! Burung kena, awan kena, apalagi orang yang terbang bolak-balik ke rumahnya sendiri. Aku bawa kuitansinya."]],
		["misi:malam_obor & sebelum:malam_obor", ["Aku tidak mau bicara sama kamu sekarang. Diam itu juga ada tarifnya, dan kamu belum bayar."]],
		["sesudah:malam_obor", ["Obornya mahal, tahu! Dua ratus batang! Terus kalian menang, dan obornya kalian simpan! Setidaknya kembalikan gagangnya!"]],
		["sesudah:tetangga_baru", ["Tetangga! Masuk, masuk! Hari ini gratis. Besok juga, sih. Aduh, setiap kali kubilang gratis, gigiku ngilu."]],
		["misi:tiga_panji & sebelum:matahari_terbenam", ["Jembatannya sudah kututup buat pasukan mereka. Kubilang tarifnya naik seribu kali lipat. Mereka mendobrak. Jadi sekarang mereka punya utang empat juta sama aku, dan itu masalah pribadi."]],
		["sesudah:satu_atap", ["Orang lewat jembatanku sekarang sehari dua ribu. Kuturunkan jadi satu keping. Hasilnya lebih banyak! Kenapa tidak ada yang bilang dari dulu? ...Ada yang bilang? Istriku? Dua puluh tahun lalu?"]],
		["tamat2", ["Aku pasang bangku di tengah jembatan. Duduknya gratis. Iya, GRATIS. Tolong pegangi aku sebentar."]]]},
	"fengbaobao": {"name": "Feng Baobao", "title": "Master of Red Kite Sect", "art": "npc_fengbaobao", "role": "cerita", "ada": {"w72": ""}, "obrol": [
		["", ["SIAPA ITU? OH, TAMU! MASUK! Eh, awas talinya! AWAS TALINYA! ...Ya sudah, nanti kusambung lagi.", "Kami bukan berisik! Kami ini bicara di tempat berangin!"]],
		["sesudah:lelang", ["Keponakanku pulang dari lelang sambil menangis! Dia bilang kamu curang! Kutanya curangnya di mana, dia jawab, 'Dia lebih kaya!' SUDAH KUHUKUM! Menerbangkan layangan tanpa angin, seminggu!"]],
		["sesudah:tetangga_baru", ["Tetangga! Dari bukitku kelihatan jemuranmu! Yang warna biru bagus! ...Memangnya itu rahasia? KOK MUKAMU BEGITU?"]],
		["misi:tiga_panji & sebelum:matahari_terbenam", ["Layanganku sekarang jadi pengintai! Kalau merah naik, musuh dari timur! Kalau dua merah naik, itu aku kangen, tolong datang!"]],
		["sesudah:satu_atap", ["Di sidang aku disuruh bicara pelan. Aku bicara pelan. Tidak ada yang dengar. AKU BICARA BIASA, LANGSUNG DISETUJUI SEMUA! Lihat? Gunanya suara!"]],
		["tamat2", ["Layanganku pernah sampai ke langit, lalu ada yang narik dari atas! Dua kali! PELAN! Aku nangis tiga hari! Kamu kenal orangnya, tidak?!"]]]},
	"hebairong": {"name": "He Bairong", "title": "Master of Nine Crane Sect", "art": "npc_hebairong", "role": "cerita", "ada": {"w62": ""}, "obrol": [
		["", ["Oh, maaf. Maaf, aku tidak lihat ada tamu. Maaf tempatnya becek. Ini memang rawa. Maaf.", "Bangau kami sembilan. Kalau ada yang mematukmu, itu nomor empat. Maaf atas nama nomor empat."]],
		["sesudah:tetangga_baru", ["Aku dengar kalian diserang tetangga. Aku mau datang membantu, sungguh, tapi aku takut mengganggu perangnya. Maaf."]],
		["sesudah:naik_kelas", ["Kami selalu juara terakhir di turnamen. Bukan karena lemah, tapi murid kami minta maaf dulu sebelum memukul, dan lawannya jadi sempat."]],
		["sampingan:kisah_bangau4", ["Hari ini aku baru minta maaf sembilan kali. Guruku menghitungnya pakai kaki. Kalau sudah sepuluh, aku dipatuk."]],
		["misi:tiga_panji & sebelum:matahari_terbenam", ["Kami membuka rawa untuk pengungsi. Kemarin pasukan Golden Crow minta lewat. Aku bilang tidak. TIDAK! Lalu aku minta maaf, tapi tetap tidak."]],
		["tamat2", ["Kemarin aku tidak minta maaf seharian. Rasanya aneh, seperti lupa pakai celana. Maaf, perumpamaannya kurang sopan."]]]},
	"ou": {"name": "Granny Ou", "title": "Master of Mud Lotus Sect", "art": "npc_ou", "role": "cerita", "ada": {"w86": ""}, "obrol": [
		["", ["Lepas sepatunya, Cu. Bukan supaya lantainya bersih. Supaya sepatumu tidak hilang ditelan lumpur.", "Orang bilang sekte kami bau. Ya memang. Teratai yang wangi itu, akarnya kan di sini."]],
		["sesudah:tetangga_baru", ["Nenek dengar kamu sudah punya tetangga yang akur. Bagus. Tetangga itu seperti lumpur, Cu. Lengket, tapi kalau tidak ada, tidak ada yang tumbuh."]],
		["sesudah:rumah_tangga", ["Mukamu cerah. Nah, sudah ada yang menunggu di rumah, ya? Bawa ini, lumpur hangat, buat pegal. Dipakai berdua."]],
		["misi:tiga_panji & sebelum:matahari_terbenam", ["Enam ratus tentara lewat sini kemarin, sepatunya bagus-bagus. Sekarang Nenek punya enam ratus pasang sepatu bagus."]],
		["sesudah:satu_atap", ["Ketua-ketua besar itu sekarang datang ke sini, melepas sepatu, dan menjerit kedinginan. Sesudah itu baru bisa diajak bicara."]],
		["tamat2", ["Orang yang turun dari langit itu bersih sekali ya, Cu. Kasihan. Nenek ajak main lumpur sebentar, dia menangis. Katanya sudah empat ratus tahun tidak kotor."]]]},
	"luheizi": {"name": "Lu Heizi", "title": "Master of Black Reed Sect", "art": "npc_luheizi", "role": "cerita", "ada": {"w84": ""}, "obrol": [
		["", ["Kamu tidak pernah melihatku. Aku juga tidak pernah melihatmu. Nah, sekarang kita bisa bicara.", "Kami bukan penyelundup. Kami pengantar barang yang pemalu."]],
		["sesudah:jual_pil", ["Pilmu sudah beredar di jalurku. Bukan aku yang mengambil! Aku yang mengembalikan. Yang mengambil orang bodoh, dan sekarang dia jaga kandang bebek."]],
		["sesudah:tetangga_baru", ["Liu Sanqian memasang tol di jembatan. Aku tidak pernah lewat jembatan. Sudah sembilan tahun dia mengirim tagihan ke rawa ini, dan suratnya kupakai untuk membungkus ikan."]],
		["sampingan:kisah_ah_luo", ["Semua kurirku sekarang bisa membaca. Celakanya, mereka jadi bisa membaca kontrak kerjanya. Gajinya terpaksa kunaikkan."]],
		["misi:tiga_panji & sebelum:matahari_terbenam", ["Perang menutup semua jalan resmi. Jalan tidak resmi masih buka. Obat, beras, orang tua, anak kecil. Tarifnya nol, dan kalau kamu cerita ke orang, kubilang kamu bohong."]],
		["sesudah:satu_atap", ["Pajak dihapus, bea dihapus, gerbang dibuka. Kalau semua boleh lewat, terus aku menyelundupkan apa? Kemarin aku menyelundupkan kue ulang tahun, cuma supaya tidak lupa caranya."]],
		["tamat2", ["Ada penyelundup yang lebih hebat dari aku. Kamu. Kamu menyelundupkan pintu rumah ke langit. Hormatku."]]]},
	"shidadan": {"name": "Shi Dadan", "title": "Master of Stone Frog Sect", "art": "npc_shidadan", "role": "cerita", "ada": {"w21": ""}, "obrol": [
		["", [{"w": "", "t": "Shi Dadan duduk diam. Kamu menunggu. Seekor kodok lewat. Kamu masih menunggu."}, "...Selamat pagi.", {"w": "", "t": "Hari sudah sore."}]],
		["sesudah:naik_kelas", ["...Kami terlambat ke turnamen.", {"w": "", "t": "Dia diam sejenak."}, "...Turnamen dua belas tahun lalu.", "...Ada murid kami yang sampai di Dao of the Unmoved.", {"w": "", "t": "Kamu menunggu lanjutannya."}, "...Atau dia ketiduran. Kami belum yakin."]],
		["sampingan:kisah_rapat_batu", ["...Hari ini nasi goreng.", {"w": "", "t": "Dia terlihat puas. Memutuskannya cuma perlu dua jam."}]],
		["sesudah:sesudah_perang", ["...Pasukan mereka berkemah di lembah kami. Kami diam. Mereka kira kami batu.", "...Di hari keempat, batunya berdiri."]],
		["tamat2", ["...Langit sudah buka, ya.", {"w": "", "t": "Dia berpikir lama sekali."}, "...Pantas agak terang."]]]},
	"jianwuchen": {"name": "Jian Wuchen", "title": "Master of Azure Sword Palace", "art": "npc_jianwuchen", "role": "cerita", "ada": {"w64": ""}, "obrol": [
		["", ["Punggung bukit ini ditebas leluhurku dengan satu ayunan. Murid-muridku mengagumi bukitnya. Aku menghitung berapa banyak pohon yang jadi korban.", "Pedangmu berisik waktu ditarik. Pedang yang baik seharusnya minta maaf dulu."]],
		["sesudah:final", ["Aku menonton pertandinganmu. Ada satu jurusmu yang salah, dan justru yang salah itu yang menang. Sudah tiga malam aku mencoba membuat kesalahan yang sama. Tidak bisa.", "Murid-muridku mengisi cabang Jian sampai penuh, lalu heran kenapa Dao Tree mereka miring. Kusuruh mereka menonton pertandinganmu sekali lagi."]],
		["sampingan:kisah_panda", ["Guru baruku malas, gemuk, dan cuma makan. Aku belum pernah belajar sebanyak ini."]],
		["sesudah:sesudah_perang", ["Muridku yang gugur ada empat puluh. Pedang mereka kutancapkan di lereng, gagangnya menghadap rumah masing-masing."]],
		["sesudah:satu_atap", ["Sekteku dan Golden Crow berebut mata air selama enam puluh tahun. Kemarin murid mereka dan muridku mandi di situ bersama-sama. Ternyata airnya cukup. Tidak ada yang pernah mengukurnya."]],
		["tamat2", ["Aku menyarungkan pedangku sebulan yang lalu dan belum pernah mencabutnya lagi. Kemarin kupakai mengupas pir. Potongannya sempurna."]]]},
	"huomei": {"name": "Huo Mei", "title": "Matron of Crimson Furnace Valley", "art": "npc_huomei", "role": "cerita", "ada": {"w54": ""}, "obrol": [
		["", ["Jangan pegang yang merah! Yang biru juga jangan! Yang hijau boleh, tapi nanti kamu bisa mencium warna selama seminggu.", "Alisku? Alis itu cuma soal waktu. Resep yang bagus itu abadi."]],
		["sesudah:jual_pil", ["Aku sudah coba pilmu. Apinya kurang tujuh hitungan, tapi rasanya jujur. Pil buatan muridku apinya pas semua, rasanya seperti orang takut dimarahi.", "Cabang Vermilion Flame di Dao Tree itu gampang memeriksanya. Kalau lengan bajumu masih utuh, berarti belum tinggi."]],
		["sampingan:kisah_tungku1000", ["Tungku nomor seribu sekarang dipakai menghangatkan bekal. Hasilnya lebih banyak daripada sembilan ratus sembilan puluh sembilan yang lain."]],
		["sesudah:sesudah_perang", ["Perang itu orang datang minta pil peledak, lalu besoknya datang minta salep luka bakar. Kubilang, kalian sadar tidak ini urutannya lucu? Tidak ada yang tertawa. Aku juga tidak."]],
		["tamat2", ["Aku sedang meracik pil yang bikin orang ingat rasa masakan ibunya. Meledak terus. Tapi ledakannya wangi bawang goreng, jadi aku yakin sudah dekat."]]]},
	"tieshan": {"name": "Tie Shan", "title": "Master of Iron Mountain Hall", "art": "npc_tieshan", "role": "cerita", "ada": {"w10": ""}, "obrol": [
		["", ["Pil itu jalan pintas. Palu itu jalan.", "Diam sebentar. ...Dengar? Itu besi yang sudah capek. Orang juga ada bunyinya kalau capek. Bunyimu begitu."]],
		["sesudah:naik_kelas", ["Pedang juara dipamerkan di aula kota. Jelek. Pedang yang tidak pernah dipamerkan biasanya karena sedang dipakai.", "Dari semua senjata, War Hammer yang paling jujur. Berat, lambat, dan kalau sudah kena tidak perlu dijelaskan lagi."]],
		["sampingan:kisah_palu", ["Murid-muridku sekarang membaca warna api untukku, keras-keras. Suaranya sumbang semua. Pedangku belum pernah sebagus ini."]],
		["sesudah:sesudah_perang", ["Aku menempa delapan ribu tombak untuk perang itu. Sekarang kulebur lagi satu-satu jadi cangkul. Meleburnya lebih lama. Yang bengkok harus dibujuk."]],
		["tamat2", ["Aku menempa sebuah bangku besi untukmu. Berat. Panas kalau siang, dingin kalau malam. Tidak nyaman. Tapi tidak akan ada yang bisa memindahkannya."]]]},
	"manqiu": {"name": "Man Qiu", "title": "Speaker of Thousand Beast Ridge", "art": "npc_manqiu", "role": "cerita", "ada": {"w25": ""}, "obrol": [
		["", ["Jangan tatap matanya. Bukan mata harimaunya, mata kambing di sebelahnya. Yang itu gampang tersinggung.", "Kalian menyebut tempat ini rimba liar. Harimau di sini mengantre minum. Coba lihat pasar kalian."]],
		["sampingan:kisah_izin", ["Harimau itu menitip salam. Artinya dia mengencingi pohon di jalan pulangmu. Itu kehormatan besar."]],
		["sesudah:lumbung_timur", ["Kamu mengambil tanah lagi? Tikus tanah menitip pertanyaan: apa kamu sudah bilang permisi ke yang tinggal di bawahnya?"]],
		["sesudah:sesudah_perang", ["Sesudah pasukan lewat, burung tidak bernyanyi sembilan hari. Di hari kesepuluh satu burung mulai, suaranya jelek sekali. Semua binatang diam mendengarkan."]],
		["tamat2", ["Rusa-rusa sekarang turun sampai ke sawah kalian, dan kalian tidak memanah. Mereka bertanya kepadaku kenapa. Kubilang, manusia sedang belajar mengantre."]]]},
	"miaoyin": {"name": "Abbess Miaoyin", "title": "Abbess of Jade Lotus Convent", "art": "npc_miaoyin", "role": "cerita", "ada": {"w65": ""}, "obrol": [
		["", ["Masuklah. Di sini tidak ada yang bertanya kamu dari sekte mana, hanya sakitnya di sebelah mana.", "Kalau kamu bersikeras membayar, cuci mangkuk saja. Mangkuk kami banyak."]],
		["sampingan:kisah_koi_koin", ["Atap baru kami tidak bocor. Pasien yang biasa tidur di bawah atap yang bocor mengeluh, katanya jadi susah tidur tanpa bunyi tetesan. Jadi kutaruh satu ember dan kuteteskan air dengan sendok."]],
		["sesudah:gelap_terang", ["Beberapa orang dari Nether Moon datang malam-malam minta dirawat. Murid-muridku takut. Kusuruh mereka memegang tangan yang dibalut itu sampai tahu bahwa tangan itu juga gemetar.", "Orang mengira cabang Quiet Souls itu hanya untuk bertarung. Di sini kami memakainya supaya orang yang kesakitan bisa tidur."]],
		["sesudah:sesudah_perang", ["Dua prajurit yang saling menusuk kurawat di kamar yang sama. Hari pertama mereka saling melotot. Hari kelima mereka bertengkar soal jendela. Kalau orang sudah bertengkar soal jendela, mereka akan sembuh."]],
		["tamat2", ["Semalam tidak ada seorang pun yang sakit. Kami semua duduk kebingungan. Akhirnya kami tidur. Tidak ada yang tahu ternyata Suster Ming mendengkur."]]]},
	"leiyin": {"name": "Abbot Lei Yin", "title": "Abbot of Thunder Drum Monastery", "art": "npc_leiyin", "role": "cerita", "ada": {"w32": ""}, "obrol": [
		["", ["SELAMAT PAGI! Apa? Sudah siang? KALAU BEGITU SELAMAT PAGI YANG TERTUNDA!", "Kami membangunkan guntur tiap subuh! Kalau tidak dibangunkan, dia malas, dan hujannya jatuh tanpa pengumuman!"]],
		["sampingan:kisah_genderang", ["Selamat pagi. ...Lihat? Aku bisa pelan. Itu tadi memakai seluruh tenagaku.", "Muridku yang cabang petirnya paling tinggi ternyata yang paling gampang kaget. Selama ini dia tidak berani bilang. Dia kira aku tidak akan dengar."]],
		["sesudah:sesudah_perang", ["Selama perang, genderang kami dipakai memberi aba-aba menyerang. Sesudahnya kulitnya kukupas dan kuganti. Bunyi yang lama tidak mau hilang."]],
		["misi:hujan_hukuman", ["Kami kenal semua guntur di benua ini! Yang turun di gunungmu itu BUKAN dari sini! Dia tidak menyahut waktu kupanggil! Tidak sopan!"]],
		["tamat2", ["GUNTUR SEKARANG BANGUN SENDIRI! Aku menganggur! Sudah tiga hari aku tidur sampai siang! ...Rasanya enak sekali. Jangan bilang murid-muridku."]]]},
	"xinglan": {"name": "Xing Lan", "title": "Keeper of the Star Gazer Observatory", "art": "npc_xinglan", "role": "cerita", "ada": {"w61": ""}, "obrol": [
		["", ["Kamu datang delapan belas detik lebih awal dari ramalanku. Tolong keluar dulu, lalu masuk lagi.", "Orang selalu bertanya kapan mereka mati. Tidak ada yang bertanya kapan mereka akan tertawa paling keras. Padahal aku juga tahu yang itu."]],
		["sampingan:kisah_sempoa", ["Sejak manik sempoanya lengkap, ramalanku tepat lagi. Agak membosankan. Kemarin sengaja kuselipkan satu ronde, supaya ada kejutan."]],
		["sesudah:lonceng_pagi", ["Ada bintang kecil baru di atas gunungmu. Bintangnya goyang-goyang. Biasanya itu artinya anak kecil yang disuruh tidur dan tidak mau.", "Semalam Dao Tree-mu kubandingkan dengan peta bintangku. Titiknya beda satu. Aku curiga yang salah langitnya."]],
		["sesudah:kuil", ["Bintangmu berpindah tempat, Ketua. Sekarang letaknya di antara bintang para dewa. Dia satu-satunya yang berkedip. Yang lain seperti sudah lupa caranya."]],
		["misi:tangga", ["Aku tidak bisa membaca langit di atasmu lagi. Kosong. Bukan karena kamu akan mati. Kosongnya seperti halaman yang belum ditulis. Dua puluh tahun jadi peramal, baru kali ini aku iri."]],
		["tamat2", ["Bintang-bintang bergeser semua. Empat ratus tahun peta kami jadi salah dalam semalam. Muridku menangis. Aku mengambil kertas baru, dan aku senang sekali."]]]},
	"hanyuxi": {"name": "Han Yuxi", "title": "Mistress of Frost Feather Palace", "art": "npc_hanyuxi", "role": "cerita", "ada": {"w40": ""}, "obrol": [
		["", [{"w": "", "t": "Han Yuxi menaruh jari di bibirnya. Dia menunjuk sepatumu, lalu menunjuk permadani."}, "Terima kasih. Langkahmu terdengar dari lereng. Kami sudah tahu kamu akan datang sejak kemarin."]],
		["sampingan:kisah_nyanyian_es", ["Malam ini ada pertunjukan musik di aula. Baru satu lagu, dimainkan pelan-pelan. Tapi ada yang bertepuk tangan, dan aku tidak menghukumnya."]],
		["sesudah:sesudah_perang", ["Suara perang sampai ke puncak ini. Seumur hidup aku melarang orang bersuara keras, dan malam itu aku berharap ada yang berteriak menyuruh mereka berhenti. Akhirnya aku sendiri yang berteriak. Suaraku serak sebulan."]],
		["sesudah:satu_atap", ["Di sidang aku duduk di sebelah Feng Baobao. Kusumpal telingaku dengan bulu angsa. Di hari ketiga kulepas satu. Ternyata dia lucu.", "Dia juga bertanya kenapa Guqin di aula kami tidak bersenar. Kujawab, justru itu lagunya. Dia bertepuk tangan. Keras sekali."]],
		["tamat2", ["Salju tadi pagi berbunyi waktu jatuh. Selama ini kukira salju tidak ada bunyinya. Mungkin aku yang tidak pernah betul-betul diam."]]]},
	"shalang": {"name": "Sha Lang", "title": "Big Brother of the Drifting Sand", "art": "npc_shalang", "role": "cerita", "ada": {"w03": ""}, "obrol": [
		["", ["Selamat datang di sarang bandit. Lepas senjata, taruh di rak, ambil nomornya. Jangan sampai tertukar, kami ini orang tertib.", "Aturan nomor satu: ucapkan permisi. Nomor dua: jangan merampok orang yang sedang makan. Itu biadab."]],
		["sampingan:kisah_aturan9", ["Aturan kami sekarang sepuluh. Nomor sepuluh: Ibu tidak boleh ikut merampok lebih dari dua kali seminggu. Beliau menawar jadi tiga."]],
		["sesudah:kafilah", ["Kafilahmu lewat kemarin. Tidak kurampok, soalnya pemimpinnya menyapa duluan dan menanyakan kabar untaku. Sudah lama tidak ada yang bertanya soal untaku.", "Anak buahku bertaruh senjata apa yang paling enak dibawa naik unta. Twin Daggers menang tipis. Aku sendiri pilih Spear, soalnya bisa sekalian buat menjemur baju."]],
		["sesudah:sesudah_perang", ["Yang ikut menyerangmu itu pecahan kami yang tidak mau pakai aturan. Aku tidak minta maaf atas nama mereka. Aku minta maaf atas namaku, karena mereka dulu kuajari naik unta."]],
		["tamat2", ["Kami sekarang mengawal kafilah. Kerjanya sama persis dengan merampok, cuma barangnya sampai. Ibu kecewa."]]]},
	# ---------- tamu dari pulau lama ----------
	"kitab": {"name": Embun.NPCS.kitab.name, "title": Embun.NPCS.kitab.title, "art": Embun.NPCS.kitab.art, "role": Embun.NPCS.kitab.role,
		"ada": {"embun": "!misi:dapur_kosong | misi:dewmarket & !misi:lonceng_pagi | misi:surat_istana & !misi:sidang | misi:doa_pertama", "w63": "misi:dapur_kosong & !misi:dewmarket | misi:lonceng_pagi & !misi:surat_istana | misi:sidang & !misi:doa_pertama"},
		"obrol": Embun.NPCS.kitab.obrol + [
			["misi:seberang & peta:embun", ["Peta itu kusimpan bertahun-tahun, lho, kukira cuma halaman kosong! Eh, anu, kamu hati-hati, ya. Kalau sampai di sana, tulis surat. Pendek saja boleh. Panjang lebih bagus."]],
			["misi:dapur_kosong & peta:w63", ["Aku mabuk laut dua hari, terus tersesat, terus dikejar domba! Tapi aku harus lihat sendiri. Ini Cloudrest yang di halaman pertama itu, kan? Tempat pendiri kita lari dari hujan? Aku... boleh pegang temboknya sebentar?"]],
			["misi:lonceng_pagi & peta:w63", ["Aku ke sini mau bantu buka Little School. Kapurnya kubawa sendiri. Eh, bebeknya ikut. Aku nggak ngajak. Dia sudah ada di kapal waktu aku naik."]],
			["misi:sidang & peta:w63", ["Aku ditunjuk jadi juru catat sidang sembilan provinsi! Tanganku gemetar terus, jadi catatannya agak bergelombang. Tapi ketua yang marah-marah kutulis 'berpendapat dengan hangat'."]],
			["tamat2 & peta:embun", ["Jilid dua sudah selesai! Halaman terakhirnya kukosongkan lagi. Habisnya, tiap kali kukosongkan, kamu selalu pulang membawa isinya."]]]},
	"alkemis": {"name": Embun.NPCS.alkemis.name, "title": Embun.NPCS.alkemis.title, "art": Embun.NPCS.alkemis.art, "role": Embun.NPCS.alkemis.role,
		"ada": {"embun": "!misi:malam_demam | misi:lonceng_pagi", "w63": "misi:malam_demam & !misi:lonceng_pagi"},
		"obrol": Embun.NPCS.alkemis.obrol + [
			["misi:dewmarket & peta:embun", ["Di seberang kamu makan apa? Jangan bilang ubi. ...Ubi, ya? Bawa ini. Sudah, jangan banyak tanya, masukkan tas."]],
			["misi:malam_demam & peta:w63", ["Begitu dengar ada yang demam, aku naik perahu malam itu juga. Jangan berdiri di situ saja, ambilkan air. Demam itu lawannya bukan pil. Lawannya orang yang mau begadang.", "Kuali di sini bersih sekali. Pasti jarang dipakai. Sini, kupinjam."]],
			["tamat2 & peta:embun", ["Kamu ini, langit dibetulkan dua kali, tapi kancing baju masih copot. Sini. Diam. Jangan bergerak, nanti ketusuk jarum."]]]},
	"pedagang": {"name": Embun.NPCS.pedagang.name, "title": Embun.NPCS.pedagang.title, "art": Embun.NPCS.pedagang.art, "role": Embun.NPCS.pedagang.role,
		"ada": {"embun": "!misi:kios_sendiri | misi:jual_pil & !misi:sidang | misi:kursi_kosong", "w63": "misi:kios_sendiri & !misi:jual_pil | misi:sidang & !misi:kursi_kosong"},
		"obrol": Embun.NPCS.pedagang.obrol + [
			["misi:kios_sendiri & peta:w63", ["Bos mau buka kios dan tidak mengajak aku? Sakit hatiku, Bos! Dengar, rahasia dagang cuma satu: taruh barang yang paling mahal di depan, supaya yang lain kelihatan murah. Nasihatnya gratis. Aduh, kok gratis."]],
			["misi:sidang & peta:w63", ["Semua ketua sekte di satu ruangan, Bos! Aku jualan bantal duduk. Laku keras, soalnya sidangnya lama. Yang Stone Frog beli dua, katanya buat tahun depan juga."]],
			["tamat2 & peta:embun", ["Cloud Boat sekarang tidak mau makan kerupuk lagi, Bos. Maunya kerupuk dari benua. Ini pasti gara-gara Bos."]]]},
	"sumi": {"name": Lentera.NPCS.sumi.name, "title": Lentera.NPCS.sumi.title, "art": Lentera.NPCS.sumi.art, "role": Lentera.NPCS.sumi.role,
		"ada": {"lentera": "!misi:hilang_di_kabut | misi:papan_absen", "w83": "misi:hilang_di_kabut & !misi:papan_absen"},
		"obrol": Lentera.NPCS.sumi.obrol + [
			["peta:w83", ["Nah, ketemu juga! Aku dengar ada bajak laut di Fogbell, jadi aku menyeberang. Tiga puluh tahun aku menunggu alasan yang bagus buat naik kapal lagi. Kaki kayuku sampai kupelitur!", "Sun dan aku sudah tukar gosip semalaman. Aku kalah. Belum pernah aku kalah gosip!"]]]},
	"nadira": {"name": Pasir.NPCS.nadira.name, "title": Pasir.NPCS.nadira.title, "art": Pasir.NPCS.nadira.art, "role": Pasir.NPCS.nadira.role, "suka": Pasir.NPCS.nadira.suka,
		"ada": {"pasir": "!misi:perang_harga | misi:lumbung_timur", "w13": "misi:perang_harga & !misi:lumbung_timur"},
		"obrol": Pasir.NPCS.nadira.obrol + [
			["peta:w13", ["Gurun di sini lebih luas dari gurunku. Pasirnya juga lebih sombong. Aku datang melihat bagaimana kamu mengurus kafilah. Sejauh ini untanya masih hidup semua. Itu sudah di atas rata-rata."]]]},
	"wei": {"name": Embun.NPCS.wei.name, "title": Embun.NPCS.wei.title, "art": Embun.NPCS.wei.art, "role": Embun.NPCS.wei.role, "ada": Embun.NPCS.wei.ada, "suka": Embun.NPCS.wei.suka,
		"obrol": Embun.NPCS.wei.obrol + [
			["peta:w83 & misi:hilang_di_kabut & sebelum:papan_absen", ["Lonceng Fogbell diam, dan semua orang di sini pura-pura tidak dengar. Tidak dengar kok serempak. Cepat cari anakmu itu, Nak."]],
			["peta:w83 & sesudah:papan_absen", ["Tiap pagi Sun mengomeli jemuranku, tiap sore dia minta garamku. Empat puluh tahun begitu. Waktu aku di pulau, katanya dia mengomeli tembok."]],
			["peta:w83 & sesudah:perang_harga", ["Garamku sekarang sampai ke gunung, ikut kafilahmu. Tolong sampaikan ke mereka: secubit. SECUBIT. Orang gunung itu menabur garam seperti menabur tepung."]],
			["peta:w83 & misi:tiga_panji & sebelum:matahari_terbenam", ["Kapal sudah kusiapkan. Bukan buat kabur. Buat memukul orang yang kabur."]],
			["peta:w83 & sesudah:sesudah_perang", ["Timbanganku yang dulu dibakar sudah ada gantinya. Yang mengirim bekas prajurit panji matahari. Miring sedikit. Kubiarkan, dia masih belajar."]],
			["peta:w83 & sesudah:satu_atap", ["Tadi gerimis, dan tidak ada yang lari. Garamku basah semua. Baru kali ini aku rugi sambil senyum-senyum."]],
			["peta:w83 & tamat2", ["Umurku sudah lewat tujuh puluh, dan aku masih punya rumah, tetangga galak, dan garam. Kalau kamu kelihatan kurus lagi, kuseret ke sini. Duduk. Makan."]]]},
	"baoshan": {"name": Lentera.NPCS.baoshan.name, "title": Lentera.NPCS.baoshan.title, "art": Lentera.NPCS.baoshan.art, "role": Lentera.NPCS.baoshan.role, "ada": Lentera.NPCS.baoshan.ada, "suka": Lentera.NPCS.baoshan.suka,
		"obrol": Lentera.NPCS.baoshan.obrol + [
			["peta:w43 & sesudah:lelang", ["Ketua Jin menaikkan pangkatku gara-gara buku dagangmu. Mejaku sekarang di dekat jendela. Aku jadi tiga persen lebih lambat, karena ada pemandangannya."]],
			["peta:w43 & misi:perang_harga & sebelum:perang_harga", ["Aku pegawai Ledger, jadi secara resmi aku berharap kamu kalah. Secara tidak resmi, tikar lamamu masih kusimpan. Sudah kuangin-anginkan."]],
			["peta:w43 & sesudah:perang_harga", ["Kerugian kami waktu itu empat puluh satu halaman. Kujilid rapi. Halaman terakhir kosong, jadi kutulisi namamu, kecil saja."]],
			["peta:w43 & sesudah:sesudah_perang", ["Orang bertanya berapa untungnya damai. Kuhitung tiga malam. Angkanya tidak habis-habis, jadi aku tidur saja."]],
			["peta:w43 & tamat2", ["Sebelas tahun di pulau, sekian tahun di sini. Kalau dijumlahkan, aku punya dua tempat untuk dirindukan. Dulu kukira itu rugi dua kali."]]]},
	"fangyu": {"name": Lentera.NPCS.fangyu.name, "title": Lentera.NPCS.fangyu.title, "art": Lentera.NPCS.fangyu.art, "role": Lentera.NPCS.fangyu.role, "ada": Lentera.NPCS.fangyu.ada, "suka": Lentera.NPCS.fangyu.suka,
		"obrol": Lentera.NPCS.fangyu.obrol + [
			["peta:w63 & sesudah:papan_absen", ["Aku yang mengikat papan absennya, Master! Kena badai pun nggak bakal jatuh. Old Gu mau menurunkannya buat dilap, sudah dua jam belum bisa."]],
			["peta:w63 & misi:absen_kurang & sebelum:wuming", ["Aku ikat tali dari pintu gerbang ke lampu lorong, Master. Kalau Qi An pulang malam-malam, tinggal pegang. Nggak usah ada yang ingat."]],
			["peta:w63 & misi:tiga_panji & sebelum:matahari_terbenam", ["Aku takut laut dalam, Master. Ternyata lihat pasukan sebanyak itu dari atas tembok, rasanya sama. Untung yang ini bisa diikat."]],
			["peta:w63 & sesudah:sesudah_perang", ["Bapakku nggak mau pulang-pulang. Katanya di sini nggak ada ombak, jadi baru kali ini tidurnya nyenyak. Padahal dia nelayan."]],
			["peta:w63 & tamat2", ["Aku sudah menyeberangi laut dalam sebelas kali, Master! Matanya merem semua, sih. Tapi tetap dihitung, kan?"]]]},
	"qiaoqiao": {"name": Kabut.NPCS.qiaoqiao.name, "title": Kabut.NPCS.qiaoqiao.title, "art": Kabut.NPCS.qiaoqiao.art, "role": Kabut.NPCS.qiaoqiao.role, "ada": Kabut.NPCS.qiaoqiao.ada,
		"obrol": Kabut.NPCS.qiaoqiao.obrol + [
			["peta:w63 & sesudah:papan_absen", ["Aku mengukir hidung Yuze sesuai aslinya. Dia bilang terlalu besar. Aku bilang ukur saja. Sekarang dia tidak mau bicara denganku. Hidungnya tetap segitu."]],
			["peta:w63 & misi:absen_kurang & sebelum:wuming", ["Aku mengukir lagi boneka yang memegang teko. Kepalaku lupa mukanya, tanganku tidak. Yang ini kutaruh di sebelah bantal, supaya tiap bangun aku lihat dia dulu."]],
			["peta:w63 & misi:tiga_panji & sebelum:matahari_terbenam", ["Bonekaku di atas tembok sudah kena panah empat belas. Berarti ada empat belas panah yang tidak kena orang. Aku buat lagi."]],
			["peta:w63 & sesudah:sesudah_perang", ["Pohon dari peti itu berbunga di sebelah tiang. Aku tidak mengukirnya. Yang sudah ada di tiang lebih bagus dari punyaku. Aku jujur saja."]],
			["peta:w63 & tamat2", ["Aku mengukir satu bangku kecil, sebesar jempol. Belum ada yang duduk. Kubiarkan kosong. Begitu lebih benar."]]]},
	"laras": {"name": Lentera.NPCS.laras.name, "title": Lentera.NPCS.laras.title, "art": Lentera.NPCS.laras.art, "role": Lentera.NPCS.laras.role, "suka": Lentera.NPCS.laras.suka,
		"ada": {"lentera": "sebelum:karam | tamat & !pasangan:laras | tamat & !sekte:bangunan:rumah_ketua:1", "pasir": "misi:cacing & sebelum:cacing", "embun": "laras_pulang & !pasangan:laras | laras_pulang & !sekte:bangunan:rumah_ketua:1", "w63": "pasangan:laras & sekte:bangunan:rumah_ketua:1"},
		"obrol": Lentera.NPCS.laras.obrol + [
			["peta:w63", ["Lentera di sini baru sembilan belas. Sepi banget. Tapi tenang, aku udah pesan seribu. Old Gu tahu? Belum. Nanti aja, kalau udah dipasang.", "Di sini nggak ada yang tahu aku dulu mata-mata. Xiaoman langsung tahu, sih. Katanya dari cara aku berdiri. Kami cocok banget."]],
			["peta:w63 & sesudah:sesudah_perang", ["Selama kamu di luar sana, tiap malam aku nyalain satu lentera di gerbang. Kalau kamu pulang, kutiup. Sekarang tiupan aku kuat banget, coba tanya He Shi."]],
			["peta:w63 & tamat2", ["Seribu dua ratus tujuh. Pas. Udah kuhitung dua kali, terus aku berhenti, soalnya kamu udah di sini dan ngapain aku ngitung lampu."]]]},
	"bayu": {"name": Kabut.NPCS.bayu.name, "title": Kabut.NPCS.bayu.title, "art": Kabut.NPCS.bayu.art, "role": Kabut.NPCS.bayu.role, "suka": Kabut.NPCS.bayu.suka,
		"ada": {"kabut": "sebelum:ambar", "embun": "sesudah:ambar & !pasangan:bayu | sesudah:ambar & !sekte:bangunan:rumah_ketua:1", "w63": "pasangan:bayu & sekte:bangunan:rumah_ketua:1"},
		"obrol": Kabut.NPCS.bayu.obrol + [
			["peta:w63", ["Anak tangga di sini belum rata. Aku sudah menghitungnya: dua ratus empat belas, dan enam belas di antaranya bergoyang. Aku membetulkan satu setiap pagi. Tolong jangan dibantu, aku menikmatinya.", "Yuze menantangku berduel. Aku menolak dengan sopan. Dia menantang lagi. Kutolak dengan lelucon. Dia pergi sendiri."]],
			["peta:w63 & sesudah:sesudah_perang", ["Aku menunggumu pulang sambil mengasah pedang. Pedangnya sekarang setipis kertas. Lain kali, boleh aku ikut saja?"]],
			["peta:w63 & tamat2", ["Kenapa langit sekarang punya bangku? ...Supaya bintangnya bisa bintang tamu. Aku sudah menyiapkannya sejak kamu berangkat. Silakan dinilai."]]]},
	"kirana": {"name": Puncak.NPCS.kirana.name, "title": Puncak.NPCS.kirana.title, "art": Puncak.NPCS.kirana.art, "role": Puncak.NPCS.kirana.role, "suka": Puncak.NPCS.kirana.suka, "balas_suka": Puncak.NPCS.kirana.balas_suka,
		"ada": {"puncak": "kenal_kirana & sebelum:asap", "embun": "sesudah:asap & !pasangan:kirana | sesudah:asap & !sekte:bangunan:rumah_ketua:1", "w63": "pasangan:kirana & sekte:bangunan:rumah_ketua:1"},
		"obrol": Puncak.NPCS.kirana.obrol + [
			["peta:w63", ["Aku berteman dengan Jenderal! Dia suka tidur di topiku. Kata He Shi itu kehormatan. Jadi kalau hujan, yang kepalanya basah aku, tapi yang terhormat juga aku.", "Awan di sini benar-benar duduk di puncak. Tadi pagi aku duduk di sebelahnya. Kami berdua basah."]],
			["peta:w63 & sesudah:sesudah_perang", ["Waktu kamu pergi berperang, jantungku berdetak keras sekali. Kata tabib itu khawatir. Aku tidak suka khawatir. Tapi kata tabib, itu satu paket dengan sayang, tidak bisa dibeli terpisah."]],
			["peta:w63 & tamat2", ["Daftarku sudah sampai nomor dua ribu! Yang nomor dua ribu: hari biasa, tidak ada apa-apa, kamu di rumah. Sudah kucentang. Besok mau kucentang lagi."]]]},
	"tetua": {"name": Embun.NPCS.tetua.name, "title": Embun.NPCS.tetua.title, "art": Embun.NPCS.tetua.art, "role": Embun.NPCS.tetua.role, "ada": {"embun": "!ranu_gugur", "surga": "misi:pilar_pilar"},
		"obrol": Embun.NPCS.tetua.obrol + [
			["peta:surga", ["Lho, Nak? Kamu sampai ke sini juga?", {"w": "", "t": "Elder Ruan berdiri tegak dengan kedua tangan menopang langit. Dia tersenyum, tapi tidak bisa menurunkan tangannya."}, "Maaf, tidak bisa menyeduhkan teh. Tanganku sedang dipakai. Bangku di beranda itu... masih basah, tidak?"]],
			["peta:surga & tamat2", ["Sekarang sudah ada yang menggantikan sebentar-sebentar, Nak. Aku pakai istirahatnya buat duduk. Cuma duduk. Kamu tidak akan percaya betapa enaknya."]]]},
	"shen": {"name": "Master Shen", "title": "A Pillar of Heaven", "art": "npc_tetua", "role": "cerita", "ada": {"surga": "misi:pilar_pilar"}, "obrol": [
		["", ["Tolong jangan panik. Kelihatannya memang berat, tapi lama-lama yang terasa cuma sepinya.", "Ikan mas itu masih suka muncul kalau dipanggil? Yang belang di punggungnya? ...Syukurlah. Jangan bilang dia aku di sini. Nanti dia nekat berenang ke atas."]],
		["tamat2", ["Aku sempat menulis surat lagi untuk Su Hua. Kali ini kubaca ulang tiga kali. Namanya sudah benar."]]]},
	"pilar_tua": {"name": "The First Pillar", "title": "A Name Nobody Kept", "art": "o_langit", "role": "cerita", "ada": {"surga": "misi:ke_langit"}, "obrol": [
		["", ["Ada langkah kaki. Sudah berapa tahun, ya? Coba berdiri di depanku. Leherku tidak bisa menoleh.", "Dulu aku punya nama. Tiap abad copot satu huruf. Sekarang tinggal bunyi 'u' di tengahnya. Kalau kamu tahu nama yang ada 'u'-nya, sebutkan pelan-pelan, siapa tahu itu aku."]],
		["tamat2", ["Murid ketujuhmu, Qi An, menitipkan daftar nama lewat kamu, ya? Dibacakan satu-satu di depanku. Di nama ke dua ratus sembilan aku menangis. Namaku Lu Zhou. Aku tukang perahu."]]]},
	"juru_arsip": {"name": "Archive Scribe", "title": "Keeper of Fallen Names", "art": "o_langit", "role": "cerita", "ada": {"surga": "misi:ke_langit"}, "obrol": [
		["", ["Mohon tunggu. Saya sedang mencoret nama. Yang sudah naik tidak perlu nama. Begitu bunyi aturannya.", "Jangan dilihat tumpukan yang di belakang. Itu nama yang seharusnya sudah saya coret. Saya... tertinggal pekerjaan. Sudah dua ratus tahun saya tertinggal pekerjaan."]],
		["tamat2", ["Aturan yang baru datang tadi pagi, cuma satu baris: 'Tolong ditulis kembali.' Saya sudah menyiapkan tinta dua ratus tahun untuk ini."]]]},
	# ---------- perajin kota ----------
	"w11_toko": {"name": "Hammer Bo", "title": "Ironmonger of Hammerfall", "art": "o_pedagang1", "role": "toko", "ada": {"w11": ""}, "obrol": [
		["", ["HA? BICARA YANG KERAS! Dari kecil aku tidur di sebelah landasan!", "Yang di rak kiri itu paku, yang kanan juga paku. Yang tengah pedang, tapi pembelinya kebanyakan salah sangka."]],
		["misi:tiga_panji", ["Tombak habis, perisai habis. Yang tersisa pot bunga. Sudah kubuat setebal tiga jari. Siapa tahu ada yang mau berperang sambil berkebun."]]]},
	"w11_racik": {"name": "Sister Qiao", "title": "Burn Doctor", "art": "o_tetua_p", "role": "racik", "ada": {"w11": ""}, "obrol": [
		["", ["Penempa di kota ini datang kepadaku cuma kalau jarinya sudah hitam. Kalau masih merah, kata mereka, itu 'hangat'.", "Pakai saja tungkuku. Tie Shan benci pil, jadi kalau dia lewat, bilang kita sedang masak sup."]]]},
	"w11_jurus": {"name": "Anvil Ren", "title": "Retired Champion", "art": "o_inti_l", "role": "jurus", "ada": {"w11": ""}, "obrol": [
		["", ["Jurus itu seperti menempa. Dipukul seribu kali baru berbentuk. Bedanya, di sini kamu yang jadi besinya."]],
		["sesudah:final", ["Aku menonton finalmu dari atap orang. Atapnya ambruk waktu kamu menang. Aku masih mencicil gentingnya. Sepadan."]]]},
	"w31_toko": {"name": "Widow Sable", "title": "Furrier of Pinefrost", "art": "o_pedagang2", "role": "toko", "ada": {"w31": ""}, "obrol": [
		["", ["Sarung tangan dijual satuan. Di kota ini banyak yang jarinya tinggal separuh, jadi orang sering cari pasangan ukuran. Semua orang di sini punya kembaran sarung tangan."]],
		["sesudah:kafilah", ["Kafilahmu bawa garam sampai ke sini? Akhirnya sup kami punya rasa lagi! Suamiku dulu bilang supku hambar. Ternyata bukan salahku!"]]]},
	"w31_racik": {"name": "Old Resin", "title": "Pine Herbalist", "art": "o_tetua_l", "role": "racik", "ada": {"w31": ""}, "obrol": [
		["", ["Getah pinus bisa menyembuhkan batuk, luka, dan patah hati. Yang terakhir caranya ditempel di mulut, supaya tidak mengirim surat malam-malam."]]]},
	"w31_jurus": {"name": "Quiet Instructor Mei", "title": "Expelled from Frost Feather", "art": "o_inti_p", "role": "jurus", "ada": {"w31": ""}, "obrol": [
		["", ["Aku dikeluarkan dari istana gara-gara bersin. Sekali. Bersinnya lama.", "Di sini muridku boleh berteriak. Pukulan mereka jadi dua kali lebih kuat. Tetanggaku pindah semua, tapi itu urusan lain."]]]},
	"w71_toko": {"name": "Cousin Dipper", "title": "Seller of Lucky Things", "art": "o_pedagang1", "role": "toko", "ada": {"w71": ""}, "obrol": [
		["", ["Jimat ini dijamin bikin untung! Untungnya buatku dulu, baru menular ke pembeli.", "Kalau tersesat, ikuti rasi Biduk sampai kedai pangsit. Semua jalan di kota ini ujungnya kedai pangsit. Yang merancang kota orangnya lapar."]]]},
	"w71_racik": {"name": "Madam Eclipse", "title": "Night Apothecary", "art": "o_tetua_p", "role": "racik", "ada": {"w71": ""}, "obrol": [
		["", ["Aku cuma buka malam hari. Sekarang siang? Kalau begitu kamu melihat orang tidur sambil berdiri. Hati-hati, yang ini bisa meracik juga."]]]},
	"w71_jurus": {"name": "Scholar Vega", "title": "Reader of Star Manuals", "art": "o_inti_p", "role": "jurus", "ada": {"w71": ""}, "obrol": [
		["", ["Kitab jurus itu ditulis orang yang sudah bisa, jadi bagian susahnya selalu dilewati. Bagian susahnya kutulis ulang di pinggir halaman. Pinggirnya sekarang lebih tebal dari kitabnya."]],
		["misi:tangga", ["Kemarin satu rasi hilang dari peta. Besoknya kembali, tapi bentuknya jadi mirip orang melambai. Itu ulahmu?"]]]},
	"w13_toko": {"name": "Uncle Mirage", "title": "Merchant of Thousand Tents", "art": "o_pedagang2", "role": "toko", "ada": {"w13": ""}, "obrol": [
		["", ["Cepat pilih, besok tokonya mungkin pindah. Kemarin aku tidur di utara, bangun di barat. Istriku yang memutuskan, aku cuma ikut tendanya.", "Air satu kendi, garam dua kendi. Iya, airnya lebih mahal. Di sini yang asin cuma kenangan."]],
		["sesudah:kafilah", ["Kafilah dari timur bawa beras! Anakku kira itu pasir jenis baru. Sekarang dia sudah tahu bedanya, dan tidak mau berhenti makan."]]]},
	"w13_racik": {"name": "Aunt Scorpion", "title": "Poison and Cure", "art": "o_tetua_p", "role": "racik", "ada": {"w13": ""}, "obrol": [
		["", ["Racun di botol merah, obatnya di botol biru. Atau sebaliknya. Tenang, aku sudah mencoba dua-duanya, dan aku masih hidup di sebagian besar badan."]]]},
	"w13_jurus": {"name": "Blind Falconer Asad", "title": "Teacher of Wind Reading", "art": "o_inti_l", "role": "jurus", "ada": {"w13": ""}, "obrol": [
		["", ["Badai pasir membutakan semua orang, jadi waktu badai akulah yang paling jago melihat. Muridku kusuruh berlatih dengan mata tertutup. Yang mengintip ketahuan dari bunyi alisnya."]]]},
	"w33_toko": {"name": "Purveyor Tong", "title": "By Appointment to the Palace", "art": "o_bangsawan1", "role": "toko", "ada": {"w33": ""}, "obrol": [
		["", ["Selamat datang di toko resmi istana. Kaisar pernah batuk di depan etalase ini. Papannya kupasang: 'Disukai Kaisar'."]],
		["sesudah:wasiat", ["Papan 'Disukai Kaisar' kuturunkan. Rasanya tidak sopan. Kuganti dengan kain putih. Ternyata aku memang benar-benar sayang sama orang tua itu."]],
		["sesudah:satu_atap", ["Sekarang rakyat biasa juga masuk ke toko ini! Mereka menawar! MENAWAR! Aku... sudah lama tidak merasa sehidup ini."]]]},
	"w33_racik": {"name": "Physician Bian", "title": "Former Imperial Doctor", "art": "o_tetua_l", "role": "racik", "ada": {"w33": ""}, "obrol": [
		["", ["Aku dipecat dari istana karena bilang Kaisar tidak sakit, cuma malas rapat. Diagnosisku tepat, dan justru itu masalahnya."]],
		["sesudah:wasiat", ["Beliau diam-diam datang kepadaku tahun lalu, dan kali itu sungguh sakit. Beliau minta aku diam sampai anak-anaknya siap. Dokter itu tugasnya bukan cuma mengobati."]]]},
	"w33_jurus": {"name": "Arena Master Guo", "title": "Keeper of the Tournament Ring", "art": "o_inti_l", "role": "jurus", "ada": {"w33": ""}, "obrol": [
		["", ["Lantai arena ini sudah kuganti dua puluh kali. Tiap papan yang patah kutulisi nama siapa yang jatuh di situ. Rumahku lantainya dari papan-papan itu."]],
		["sesudah:final", ["Papan bekas jatuhnya Yan Shuo kusimpan khusus. Dia mampir kemarin, minta tanda tangan di papannya sendiri, lalu tertawa sampai papannya patah lagi."]]]},
	"w43_toko": {"name": "Clerk Nine", "title": "Licensed Seller, Ledger City", "art": "o_pedagang1", "role": "toko", "ada": {"w43": ""}, "obrol": [
		["", ["Harga sudah termasuk senyum. Kalau tidak perlu senyum, dapat potongan satu persen.", {"w": "", "t": "Kamu mengangguk. Wajahnya langsung datar, dan dia kelihatan lega sekali."}]]]},
	"w43_racik": {"name": "Actuary Fen", "title": "Pills by Probability", "art": "o_tetua_p", "role": "racik", "ada": {"w43": ""}, "obrol": [
		["", ["Peluang kualiku meledak tiga dari seribu. Kamu orang yang ke sembilan ratus sembilan puluh delapan bulan ini. Silakan. Aku menonton dari luar."]]]},
	"w43_jurus": {"name": "Broker Shan", "title": "Lender of Techniques", "art": "o_inti_p", "role": "jurus", "ada": {"w43": ""}, "obrol": [
		["", ["Di kota lain jurus diwariskan turun-temurun. Di sini disewakan. Lebih adil. Anak guru yang malas tidak dapat apa-apa, dan anak tukang sapu boleh mencicil."]],
		["sesudah:perang_harga", ["Kemarin Tuan Jin datang mau menyewa jurus 'sabar'. Kubilang tidak ada di daftar. Dia menawar sampai tiga kali lipat."]]]},
	"w73_toko": {"name": "Boss Jiu", "title": "Biggest Small Shop in Dewmarket", "art": "o_pedagang2", "role": "toko", "ada": {"w73": ""}, "obrol": [
		["", ["Selamat datang di toko terbesar di Dewmarket! Jangan lihat toko sebelah. Itu cuma kelihatan lebih besar karena catnya terang."]],
		["sesudah:lelang", ["Waktu kamu masih pakai baju lusuh itu aku sempat menyuruhmu minggir. Aku ingat. Kamu ingat? ...Silakan ambil kacang. Semuanya. Sama toplesnya."]],
		["sesudah:satu_atap", ["Dewmarket sekarang masuk peta! Dulu petanya berhenti persis sebelum kota kami, ditulis 'dan seterusnya'. Sekarang kami bukan lagi 'dan seterusnya'!"]]]},
	"w73_racik": {"name": "Granny Mint", "title": "Dewmarket Herbalist", "art": "o_tetua_p", "role": "racik", "ada": {"w73": ""}, "obrol": [
		["", ["Batuk? Pilek? Patah tulang? Semuanya kukasih daun mint. Sembuh atau tidak, minimal napasnya segar.", "Kualinya pakai saja, Nak. Aku sudah tua, sekarang aku lebih suka melihat orang lain kepanasan."]]]},
	"w73_jurus": {"name": "Storyteller Hu", "title": "Knows Every Technique by Rumor", "art": "o_inti_l", "role": "jurus", "ada": {"w73": ""}, "obrol": [
		["", ["Aku tidak bisa jurus apa-apa, tapi semua ceritanya kuhafal sampai ke gerakan tangannya. Sudah enam muridku jadi pendekar. Mereka kira aku merendah."]],
		["sesudah:final", ["Kisah finalmu kuceritakan tiap malam. Di versiku ada naga. Penonton suka naga. Kalau ada yang tanya, tolong bilang memang ada naganya."]]]},
	"w83_toko": {"name": "Net-Mender Shu", "title": "Sells What the Sea Returns", "art": "o_pedagang1", "role": "toko", "ada": {"w83": ""}, "obrol": [
		["", ["Semua daganganku hasil jaring. Kemarin dapat sepatu kiri, hari ini dapat sepatu kanan. Beda ukuran, tapi namanya jodoh."]],
		["sesudah:bajak_lonceng", ["Sejak bajak lautnya bubar, jaringku penuh topi bertulang tengkorak. Anak-anak memakainya ke pasar. Kota ini sekarang kelihatan paling seram dan paling aman."]]]},
	"w83_racik": {"name": "Ship's Cook Lao", "title": "Seasick Remedies", "art": "o_tetua_l", "role": "racik", "ada": {"w83": ""}, "obrol": [
		["", ["Dulu aku juru masak kapal. Kualinya sama, yang dimasak saja sekarang pil. Pelanggan lebih sopan, soalnya pil tidak ada yang bilang kurang asin."]]]},
	"w83_jurus": {"name": "One-Oar Bai", "title": "Dockside Instructor", "art": "o_inti_l", "role": "jurus", "ada": {"w83": ""}, "obrol": [
		["", ["Jurus pertama yang kuajarkan: jangan jatuh ke laut. Jurus kedua: kalau jatuh, jangan minum. Banyak orang sakti tenggelam karena langsung mau belajar jurus ketiga."]]]},
	"w45_toko": {"name": "Soot Merchant Kang", "title": "Everything Is Slightly Burnt", "art": "o_pedagang2", "role": "toko", "ada": {"w45": ""}, "obrol": [
		["", ["Barangku agak gosong, harganya juga agak gosong. Bajuku dulu putih, lho. Eh, atau biru, ya?"]],
		["sesudah:sesudah_perang", ["Barak di utara kosong. Dulu tiap pagi tentaranya beli kacang di sini dan mengeluh keasinan. Aku masih memasak porsi mereka. Tanganku belum mau belajar."]]]},
	"w45_racik": {"name": "Nurse Cinder", "title": "Lung Doctor", "art": "o_tetua_p", "role": "racik", "ada": {"w45": ""}, "obrol": [
		["", ["Tarik napas. Tahan. Keluarkan. ...Nah, asapnya masih abu-abu muda, berarti kamu baru datang. Orang sini napasnya sudah bisa dipakai menulis."]]]},
	"w45_jurus": {"name": "Deserter Qi", "title": "Used to Teach the Golden Crow", "art": "o_inti_p", "role": "jurus", "ada": {"w45": ""}, "obrol": [
		["", ["Jangan keras-keras. Dulu aku melatih barisan depan Golden Crow. Suatu hari aku sadar muridku tidak pernah ada yang jadi senior. Besoknya aku berhenti."]],
		["sesudah:matahari_terbenam", ["Sekarang aku boleh mengajar terang-terangan. Pelajaran pertama hari ini: cara mundur. Semua muridku mencatat. Beberapa menangis."]]]},
	"w75_toko": {"name": "Silk Auntie Rong", "title": "Bamboo Rain Silk House", "art": "o_bangsawan2", "role": "toko", "ada": {"w75": ""}, "obrol": [
		["", ["Pegang, pegang saja! Sutra itu harus dipegang dulu. Nah, sekarang ada bekas tanganmu, berarti harus dibeli. Bercanda! ...Setengah bercanda."]],
		["sesudah:rumah_tangga", ["Kudengar di Cloudrest sudah ada yang berumah tangga! Tidak pesan di sini?! Sebelas tahun aku menyimpan kain merah terbaik buat acara begitu. Hatiku robek, dan robeknya rapi."]]]},
	"w75_racik": {"name": "Tea Doctor Min", "title": "Medicine That Tastes Good", "art": "o_tetua_l", "role": "racik", "ada": {"w75": ""}, "obrol": [
		["", ["Obat harus pahit, kata guruku. Aku tidak setuju, lalu aku diusir. Sekarang pasienku pura-pura sakit supaya boleh minum lagi. Jadi mungkin guruku ada benarnya."]]]},
	"w75_jurus": {"name": "Leaf Dancer Yun", "title": "Teaches Sword to Weavers", "art": "o_inti_p", "role": "jurus", "ada": {"w75": ""}, "obrol": [
		["", ["Coba tangkap satu daun bambu sebelum sampai tanah. Pakai dua jari. Sudah? Kalau sudah, seratus lagi. Kota ini jadi bersih karena murid-muridku."]]]},
	"w26_toko": {"name": "Rootfoot Han", "title": "Shop on the Third Root", "art": "o_pedagang1", "role": "toko", "ada": {"w26": ""}, "obrol": [
		["", ["Tokoku tadi pagi di sebelah sumur, sekarang di belakang sumur. Akarnya tumbuh lagi. Pelanggan tetapku menemukan toko ini dari baunya."]]]},
	"w26_racik": {"name": "Fungus Witch Lin", "title": "Do Not Lick the Counter", "art": "o_tetua_p", "role": "racik", "ada": {"w26": ""}, "obrol": [
		["", ["Baca tulisannya: jangan menjilat meja. Kamu tertawa. Semua orang tertawa. Kamu tidak mau tahu kenapa tulisan itu sampai harus kupasang."]]]},
	"w26_jurus": {"name": "Vine Swinger Dao", "title": "Learned from Gibbons", "art": "o_inti_l", "role": "jurus", "ada": {"w26": ""}, "obrol": [
		["", ["Guruku seekor kera. Orangnya galak. Maksudku, keranya galak. Kalau salah jurus, aku dilempar buah. Sampai sekarang kalau lihat mangga, aku langsung pasang kuda-kuda."]]]},
	# ---------- warga desa dan pemberi kisah ----------
	"wg_lonceng": {"name": "Old Fu", "title": "Bell Keeper of Fogbell", "art": "o_warga1", "role": "cerita", "ada": {"w82": ""}, "obrol": [
		["", ["Bicaranya menghadap ke sini, ya, biar bibirmu kelihatan. Telingaku sudah pensiun duluan.", "Tiap malam berkabut lonceng itu kubunyikan sembilan kali. Kapal yang dengar bisa pulang."]],
		["sampingan:kisah_lonceng", ["Semalam bunyinya beda. Lebih dalam, getarannya enak di telapak kaki. Terima kasih, ya. ...Tapi wajannya tetap kusimpan di atas sana. Siapa tahu ada yang kangen."]]]},
	"wg_dermaga": {"name": "Crab Boy Tao", "title": "Fogbell Fisherman", "art": "o_remaja_l", "role": "cerita", "ada": {"w82": ""}, "obrol": [
		["", ["Kabut di sini ada jam kerjanya, lho. Datang sore, pulang pagi. Kalau siang ada kabut, itu bukan kabut. Jangan disapa."]],
		["sesudah:bajak_lonceng", ["Bajaknya sudah nggak ada! Kakakku pulang juga! Dia bilang dia diculik. Ibu bilang dia ikut-ikutan. Yang jelas sekarang dia disuruh cuci piring setahun."]]]},
	"wg_tengah": {"name": "The Man in the Middle", "title": "Bridge Inspector, Nine Years Unpaid", "art": "o_warga3", "role": "cerita", "ada": {"w53": "sampingan:kisah_tengah"}, "obrol": [
		["", ["Pilarnya sudah disambung baja, jadi aku boleh lepas tangan. Sembilan tahun! Tanganku sampai lupa caranya memegang sumpit.", "Aku masih sering berdiri di tengah jembatan. Kebiasaan. Bedanya sekarang aku bisa jalan ke dua arah."]]]},
	"wg_komet": {"name": "Old Luo", "title": "Waiting for a Comet", "art": "o_warga1", "role": "cerita", "ada": {"w52": ""}, "obrol": [
		["", ["Komet itu lewat tiap enam puluh tahun. Yang terakhir, umurku dua belas. Sekarang umurku tujuh puluh dua. Hitunganku pas, tinggal lututku yang tidak."]],
		["sampingan:kisah_komet", ["Pagar ayamnya sudah kubongkar. Sekarang ayamnya campur, dan kami bertengkar soal telur yang mana punya siapa. Aku bahagia sekali."]]]},
	"wg_kawah": {"name": "Miner Shi", "title": "Digs in Falling Star Crater", "art": "o_warga2", "role": "cerita", "ada": {"w70": ""}, "obrol": [
		["", ["Bintang ini jatuh dua ratus tahun lalu. Orang-orang bilang bintangnya salah alamat. Kakekku menulis surat ke langit supaya diambil lagi. Belum dibalas."]],
		["sampingan:kisah_bintang_salah", ["Capnya kupakai buat menandai karung bijih. Semua karungku sekarang tulisannya BELUM LUNAS. Pembelinya jadi rajin bayar!"]]]},
	"wg_sumur": {"name": "Little Pan", "title": "Grandson of the Moonwell Keeper", "art": "o_anak_l", "role": "cerita", "ada": {"w81": ""}, "obrol": [
		["", ["Mau lihat bulan di dalam sumur? Bayar satu keping. Kata Kakek, kalau gratis orangnya lihat cuma sebentar."]],
		["sampingan:kisah_bulan_sumur", ["Aku nggak jual karcis lagi. Orang boleh lihat asal cerita dulu soal siapa yang mereka kangenin. Bulannya jadi lebih terang, beneran!"]]]},
	"wg_liang": {"name": "Farmer Liang", "title": "Rice Grower of Jade Delta", "art": "o_warga3", "role": "cerita", "ada": {"w74": ""}, "obrol": [
		["", ["Orang-orangan sawahku bagus sekali. Tiga tahun tidak ada satu burung pun yang berani. Harusnya dia yang dapat upah, bukan aku."]],
		["sampingan:kisah_orangan", ["Dia sekarang mandor. Kalau capek, dia masih suka berdiri di tengah sawah merentangkan tangan. Kami biarkan. Katanya di situ dia paling tenang."]]]},
	"wg_sawah": {"name": "The Scarecrow", "title": "Employee of the Year, Three Times", "art": "o_warga6", "role": "cerita", "ada": {"w74": "sampingan:kisah_orangan"}, "obrol": [
		["", ["Bergerak itu enak ya. Tadi hidungku gatal, terus kugaruk. Begitu saja! Tiga tahun aku memimpikan itu."]]]},
	"wg_tenun": {"name": "Weaver Su Lan", "title": "Wedding Clothes to Order", "art": "o_warga4", "role": "cerita", "ada": {"w75": ""}, "obrol": [
		["", ["Baju pengantin itu jujur. Yang menikah karena cinta minta kantongnya banyak. Yang menikah karena disuruh, tanya kancingnya kuat atau tidak."]],
		["sampingan:kisah_gaun", ["Mereka pesan lagi. Kali ini baju yang tidak bisa robek, buat bayi. Kubilang, bayi umur segitu yang robek bukan bajunya, tapi tidur kalian."]]]},
	"wg_mutiara": {"name": "Diver Zhu", "title": "Can Hold Her Breath an Hour", "art": "o_warga8", "role": "cerita", "ada": {"w85": ""}, "obrol": [
		["", ["Rekorku satu jam empat menit. Yang empat menit itu aku lupa sedang menyelam. Aku memikirkan mau masak apa.", "Kerang yang paling bagus itu yang paling keras kepala. Aku bujuk dulu. Kalau menolak tiga kali, kutinggal. Harga dirinya kuhormati."]],
		["sesudah:sesudah_perang", ["Waktu perang, ada kapal tenggelam di karang kami. Aku menyelam sebelas kali. Yang kubawa naik bukan mutiara. Dua orang masih hidup. Itu tangkapanku yang paling bagus."]]]},
	"wg_teras": {"name": "Tea Picker Hua", "title": "Emerald Terraces", "art": "o_warga4", "role": "cerita", "ada": {"w76": ""}, "obrol": [
		["", ["Undakannya ada seribu. Kata orang, kakek yang membuatnya cuma mau cari tempat duduk yang pemandangannya bagus, terus tiap kali kurang cocok, jadi dia bikin satu lagi di atasnya."]],
		["tamat2", ["Aku naik sampai undakan ke seribu kemarin. Di sana ada bangku. Bangku itu dari dulu di situ, ternyata. Kita semua berhenti di undakan sembilan ratus sembilan puluh sembilan, karena capek."]]]},
	"wg_cao": {"name": "Weigher Cao", "title": "New Clerk of the Northern Granary", "art": "o_warga2", "role": "cerita", "ada": {"w22": ""}, "obrol": [
		["", ["Tiap butir beras di lumbung ini kucatat. Enam bulan aku bekerja, belum pernah salah satu karung pun. Dulu, sebelum aku datang, tiap tahun hilang tepat dua belas karung!"]],
		["sampingan:kisah_belalang", ["Di bukuku sekarang ada baris baru: 'Untuk tetangga yang bersayap, dua belas karung.' Pengawas dari ibu kota bertanya. Kutunjukkan capnya."]]]},
	"wg_niu": {"name": "Farmer Niu", "title": "Legally a Deer", "art": "o_warga5", "role": "cerita", "ada": {"w34": ""}, "obrol": [
		["", ["Rusa di hutan ini dapat garam, selimut, dan tabib. Rusa! Kemarin satu lewat depan rumahku. Aku yang disuruh membungkuk."]],
		["sampingan:kisah_rusa", ["Pajak nol, selimut dapat, tabib datang tiap bulan. Tabibnya heran kenapa rusa sekarang minta obat encok. Kubilang, namanya juga rusa tua."]]]},
	"wg_perahu": {"name": "Ferryman Hai", "title": "Golden Canal Ferry", "art": "o_warga1", "role": "cerita", "ada": {"w23": ""}, "obrol": [
		["", ["Terusan ini panjangnya sembilan puluh li. Kaisar yang menyuruh menggali dapat patung. Yang menggali dapat hari libur, satu, waktu mati."]],
		["sampingan:kisah_penumpang", ["Tiap perahu yang lewat tiang kedua sekarang berhenti sebentar. Tidak ada aturannya. Penumpangnya sendiri yang minta."]]]},
	"wg_pemburu": {"name": "Hunter Bo", "title": "Wolfmoon Tundra", "art": "o_warga6", "role": "cerita", "ada": {"w51": ""}, "obrol": [
		["", ["Serigala di sini melolong bergiliran. Urutannya tetap, seperti antre. Dengar saja semalam, kamu akan hafal siapa sesudah siapa."]],
		["sampingan:kisah_lolongan", ["Suaraku serak tiap pagi. Kata istriku aku konyol. Kemarin malam, waktu aku flu, dia yang keluar dan menggantikan giliranku."]]]},
	"wg_shuang": {"name": "Shuang", "title": "Ice Cutter of Mirror Lake", "art": "o_warga8", "role": "cerita", "ada": {"w41": ""}, "obrol": [
		["", ["Danau ini memantulkan wajah orang lain, bukan wajahmu. Orang luar takut. Kami sih sudah biasa. Repotnya cuma kalau mau sisiran."]],
		["sampingan:kisah_wajah_danau", ["Dia masih bilang mukanya jelek. Kusuruh dia lihat ke danau lagi. Yang muncul wajahku, senyum-senyum sendiri. Sekarang dia diam kalau kupuji."]]]},
	"wg_kuncen": {"name": "Shrine Keeper Jun", "title": "Mirror Lake Shrine", "art": "o_warga3", "role": "cerita", "ada": {"w41": ""}, "obrol": [
		["", ["Maaf, kuilnya buka, tapi orangnya agak... tutup. Kalau mau berdoa silakan. Aku di belakang tiang saja."]],
		["sampingan:kisah_wajah_danau", ["Tiangnya sudah tidak kupakai sembunyi. Sekarang kupakai menggantung mantelnya. Dia datang tiap sore."]]]},
	"wg_gema": {"name": "Woodcutter Feng", "title": "Shouts at an Empty Field", "art": "o_warga1", "role": "cerita", "ada": {"w50": ""}, "obrol": [
		["", ["Di padang ini gema tidak pernah kembali. Kamu teriak, terus hilang begitu saja. Orang bilang salju memakannya."]],
		["sampingan:kisah_gema", ["Tadi sore masih ada jawabannya. Katanya, 'Sepatunya dilepas dulu!' Aku lepas. Kakiku beku, tapi aku lepas."]]]},
	"wg_utara": {"name": "Fisher Ina", "title": "Northlight Cape", "art": "o_warga8", "role": "cerita", "ada": {"w60": ""}, "obrol": [
		["", ["Cahaya hijau di langit itu namanya Tetangga. Soalnya datangnya malam-malam, tidak bilang apa-apa, terus pergi. Persis tetanggaku."]]]},
	"wg_dun": {"name": "Headman Dun", "title": "Village Below Hollow Anvil", "art": "o_warga2", "role": "cerita", "ada": {"w00": ""}, "obrol": [
		["", ["Tiap tengah malam gunungnya berdentang. TANG! Tiga ratus tahun. Bayi di sini lahirnya sudah kaget."]],
		["sampingan:kisah_jarum", ["Sekarang kami gantian memukul wajan tiap tengah malam. Sekali saja, pelan. Baru semua orang bisa tidur."]]]},
	"wg_tembaga": {"name": "Copper Mai", "title": "Copper Vein Vale", "art": "o_warga4", "role": "cerita", "ada": {"w01": ""}, "obrol": [
		["", ["Sungai kami merah karena tembaga. Pengantin di sini mencuci gaunnya di sungai supaya merahnya awet. Masalahnya, celana suaminya juga ikut merah."]]]},
	"wg_wei": {"name": "Sentry Wei", "title": "Twelve Years at Greywind Pass", "art": "o_prajurit", "role": "cerita", "ada": {"w20": "!sampingan:kisah_surat_angin"}, "obrol": [
		["", ["Angin di celah ini tidak pernah berhenti. Dua belas tahun aku jaga di sini, belum pernah topiku awet lebih dari sehari.", "Surat? Tidak ada surat. Dua belas tahun tidak ada satu pun. Ya sudah. Mungkin dia sibuk."]]]},
	"wg_angin": {"name": "Sentry Pu", "title": "New Guard of Greywind Pass", "art": "o_prajurit", "role": "cerita", "ada": {"w20": "sampingan:kisah_surat_angin"}, "obrol": [
		["", ["Aku pengganti Kakak Wei. Tombaknya masih yang dia tinggal. Di gagangnya ada tulisan: 'Kalau ada surat, KEJAR.' Aku belum tahu maksudnya, tapi kakiku sudah siap."]]]},
	"wg_ding": {"name": "Digger Ding", "title": "Counts the Lost Caravans", "art": "o_warga5", "role": "cerita", "ada": {"w02": ""}, "obrol": [
		["", ["Satu kafilah tiap tahun, selalu di musim angin. Pasirnya membuka, lalu menutup lagi. Bersih, tidak ada sisa seutas tali pun."]],
		["sampingan:kisah_pasar_bawah", ["Aku masih bilang ke semua orang bahwa mereka hilang. Suaraku kubuat sedih. Tiap bulan ada sekeranjang kurma muncul dari pasir di depan tendaku."]]]},
	"wg_tu": {"name": "Tomb Warden Tu", "title": "Buries the Same King Daily", "art": "o_warga1", "role": "cerita", "ada": {"w14": ""}, "obrol": [
		["", ["Pagi-pagi peti rajanya sudah di luar lagi. Kudorong masuk, besok keluar lagi. Punggungku sudah lebih tua dari rajanya."]],
		["sampingan:kisah_raja_gelap", ["Petinya tidak pernah keluar lagi. Kadang jendelanya terbuka sendiri kalau bulannya bagus. Aku ketuk dulu sebelum masuk, sekarang. Kan ada orangnya."]]]},
	"wg_untas": {"name": "Granny Bells", "title": "Keeper of Camel Bell Road", "art": "o_warga7", "role": "cerita", "ada": {"w15": ""}, "obrol": [
		["", ["Tiap lonceng di jalan ini punya satu orang. Kalau orangnya hilang di gurun, loncengnya digantung di tiang, supaya dia dengar jalan pulangnya. Jumlahnya seratus."]],
		["sampingan:kisah_seratus_lonceng", ["Tiangnya kosong, dan gurunnya sekarang berbunyi dari segala arah. Aku tidak kesepian. Aku tahu mereka di mana."]]]},
	"mama_sha": {"name": "Mama Sha", "title": "Author of the Nine Rules", "art": "o_warga7", "role": "cerita", "ada": {"w03": "sampingan:kisah_aturan9"}, "obrol": [
		["", ["Anakku itu pemimpin yang baik, tapi pinggangnya kurus sekali. Kamu juga. Bandit macam apa yang kurus begini? Eh, kamu bukan bandit? Tetap makan."]]]},
	"wg_rou": {"name": "Climber Rou", "title": "Has Never Touched the Ground", "art": "o_remaja_p", "role": "cerita", "ada": {"w35": ""}, "obrol": [
		["", ["Kamu datang dari bawah? Dari TANAH? Nenek bilang tanah itu cuma dongeng supaya anak-anak tidak lompat."]],
		["sampingan:kisah_tanah", ["Aku sudah menginjaknya! Dingin, terus empuk, terus ada cacingnya! Kenapa tidak ada yang cerita soal cacing?! Itu bagian terbaiknya!"]]]},
	"wg_pei": {"name": "Surveyor Pei", "title": "Maps a City That Moves", "art": "o_warga2", "role": "cerita", "ada": {"w26": ""}, "obrol": [
		["", ["Peta ini berlaku sampai sore. Kota ini duduk di atas akar yang masih tumbuh, jadi tiap rumah bergeser. Rumahku sendiri sudah sebelas tahun berjalan ke arah timur."]],
		["sampingan:kisah_kota_geser", ["Dinding rumahku dan rumahnya sudah menempel. Tukang kayu menyarankan bikin pintu tembus. Kami bilang nanti dulu. Terus kami berdua malam itu sama-sama mengetuk dinding."]]]},
	"wg_yin": {"name": "Gardener Yin", "title": "Bone Orchard", "art": "o_warga6", "role": "cerita", "ada": {"w16": ""}, "obrol": [
		["", ["Jangan dimakan buahnya. Bukan beracun. Buah itu ada pemiliknya, dan pemiliknya sudah tidak punya apa-apa lagi selain itu."]],
		["sampingan:kisah_buah_nama", ["Pohon yang di pojok itu mulai berbunga putih. Dia tidak pernah berbunga sebelumnya. Kurasa ada orang di tempatmu yang menyebut namanya tiap pagi."]]]},
	"wg_payung": {"name": "Umbrella Mi", "title": "Keeps the Ash Off", "art": "o_warga4", "role": "cerita", "ada": {"w45": ""}, "obrol": [
		["", ["Payungku tahan abu, tahan bara, tahan suami yang cerewet. Yang terakhir caranya dipukulkan."]],
		["sampingan:kisah_abu_surat", ["Kemarin ada ibu yang beli payung, terus dia buka di tengah jalan, membaca, lalu duduk begitu saja di tanah sambil memeluk payungnya. Hari itu tidak ada abu sama sekali."]]]},
	"wg_yu": {"name": "Auntie Yu", "title": "Fisherwoman of Boiling Sea", "art": "o_warga7", "role": "cerita", "ada": {"w66": ""}, "obrol": [
		["", ["Di sini ikannya sudah matang waktu diangkat. Enak, kan? Tinggal cari nasinya."]],
		["sampingan:kisah_sup_laut", ["Anaknya Yu Er itu datang ke sini, lho. Tertawanya persis ibunya. Satu desa sampai keluar rumah, dikira dia pulang."]]]},
}
