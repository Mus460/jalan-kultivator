extends RefCounted
## Ucapan orang lalu-lalang (ramai.gd). Murid menjawab menurut watak, asal, kesetiaan, tugas, dan kejadian terakhirnya.

const WATAK := {
	"rajin": ["Aku sudah latihan dari sebelum ayam bangun. Ayamnya sampai minder.", "Halaman belakang sudah kusapu, Ketua. Yang depan juga. Boleh minta kerjaan lagi?"],
	"malas": ["Aku tidak tidur, Ketua. Aku cuma memeriksa kelopak mataku dari dalam.", "Latihannya besok saja, ya? Besok aku pasti lebih kuat, soalnya sudah istirahat."],
	"cerdas": ["Kitab yang Ketua kasih sudah selesai. Halaman empat puluh salah tulis, sudah kubetulkan.", "Aku bosan, Ketua. Ada kitab yang lebih susah tidak?"],
	"polos": ["Kata Kakak Senior, kalau pedangnya dicium tiap pagi, jurusnya cepat jadi. Aku sudah cium tiga hari.", "Ketua beneran bisa terbang? Tidak pakai tali?"],
	"ceroboh": ["Ketua lihat sandalku? Yang kupakai ini ternyata bukan punyaku.", "Yang pecah tadi bukan aku, Ketua. Eh, belum ada yang bilang ada yang pecah, ya?"],
	"hatihati": ["Awas lantainya licin, Ketua. Sudah kuberi tanda di tiga tempat.", "Aku menerobosnya pelan-pelan saja. Yang buru-buru biasanya pulang digotong."],
	"berani": ["Kalau ada yang bahaya, kirim aku duluan, Ketua!", "Semalam ada suara aneh di hutan. Sudah kudatangi. Ternyata cuma burung, sayang sekali."],
	"nekat": ["Aku punya rencana, Ketua. Kita serbu! ...Itu saja rencananya.", "Lukaku kemarin sudah sembuh. Hampir. Boleh berangkat lagi, kan?"],
	"penakut": ["Ketua, jangan muncul tiba-tiba begitu! Jantungku hampir copot.", "Aku bukan takut, aku cuma berdiri di tempat yang gampang buat lari."],
	"setiakawan": ["Kalau ada yang mau dihukum, hukum aku juga, ya. Biar ada temannya.", "Temanku belum makan. Boleh kubawakan satu mangkuk ke asrama?"],
	"licik": ["Tenang, Ketua. Ada caranya, asal Ketua jangan tanya caranya.", "Jadwal piket sudah kuatur. Entah kenapa namaku tidak ada di situ."],
	"jujur": ["Jubah Ketua ada bekas kuahnya. Maaf, aku tidak bisa pura-pura tidak lihat.", "Kemarin aku ketiduran waktu jaga. Tidak ada yang tahu, tapi aku harus bilang."],
	"sombong": ["Kalau aku sudah setinggi Ketua nanti, patungku taruh di sebelah sana saja.", "Latihan tadi terlalu gampang. Lawannya yang kurang, bukan aku yang hebat. Eh, dua-duanya sih."],
	"rendahhati": ["Aku masih banyak salahnya, Ketua. Yang bagus tadi kebetulan saja.", "Jangan dipuji, Ketua. Nanti aku bingung mau menaruh tangan di mana."],
	"rakus": ["Ketua cium baunya? Hari ini dapur masak iga!", "Aku kuat latihan sehari penuh, asal sarapannya dua kali."],
	"hemat": ["Lilin sisa semalam masih bisa dipakai empat malam lagi. Sudah kuhitung.", "Tolong jangan beli sapu baru dulu, Ketua. Yang lama cuma kurang tali."],
	"matre": ["Gaji bulan ini sudah kuhitung tiga kali, Ketua. Pas, kok. Cuma memastikan.", "Kalau tugasnya berbahaya aku mau, asal bayarannya juga bikin deg-degan."],
	"tangguh": ["Kemarin aku jatuh dari atap. Atapnya sudah kuperbaiki.", "Ini cuma lecet, Ketua. Tulangnya masih di dalam semua."],
	"rapuh": ["Uhuk. Tidak apa-apa, Ketua. Kalau badanku lagi begini, kepalaku malah jernih.", "Obatku sudah kuminum. Pahitnya masih terasa sampai sekarang."],
	"tenang": ["Mau duduk sebentar, Ketua? Tehnya masih hangat.", "Anginnya enak hari ini. Kalau pikiran ikut diam, latihan jadi ringan."],
	"pemarah": ["Siapa yang pindahkan pedangku?! ...Oh, Ketua. Maaf. Selamat siang.", "Pintu kamarku lepas lagi. Pintunya yang jelek, bukan aku yang kasar!"],
	"periang": ["Ketua! Hari ini bagus, ya? Kemarin juga bagus. Besok pasti bagus.", "Aku baru bikin lagu soal asrama. Baitnya baru satu, tapi sudah kunyanyikan tujuh kali."],
	"pendiam": ["...Selamat datang, Ketua.", "...Hm. Latihannya lancar."],
	"gigih": ["Gagal sebelas kali hari ini. Tinggal sedikit lagi, aku yakin!", "Boleh pinjam halamannya sampai malam, Ketua? Yang satu ini belum bisa-bisa."],
	"penasaran": ["Ketua, peti di gudang yang tulisannya 'jangan dibuka' itu isinya apa?", "Kalau pil dimakan terbalik, hasilnya beda tidak? Aku cuma tanya, kok. Belum kucoba."],
	"jahil": ["Ketua sudah minum teh pagi ini? Belum? Bagus. Eh, maksudku, ya sudah.", "Kalau gula di dapur rasanya asin, aku tidak tahu apa-apa, lho."],
	"pemimpi": ["Awan yang itu mirip naga. Sekarang mirip bakpao. Dalam maknanya, Ketua.", "Tadi aku melamun, terus hampir paham sesuatu. Terus lonceng bunyi."],
	"lincah": ["Ketua cari aku? Aku sudah di sini dari tadi!", "Barusan aku lari keliling tembok dua kali. Mau taruhan yang ketiga?"],
}

const ASAL := {
	"petani": "Dulu aku menanam padi, Ketua. Tanah di sini bagus, sayang kalau cuma diinjak-injak.",
	"nelayan": "Aku masih suka bangun mencari suara laut. Yang ada malah suara asrama mendengkur.",
	"yatim": "Semalam aku tidur nyenyak. Aneh juga, ya, punya kasur yang tidak perlu kukembalikan.",
	"kuli": "Kalau ada batu yang mau dipindah, bilang saja. Dulu itu kerjaanku, dan aku masih kangen sedikit.",
	"juru_tulis": "Tulisan di papan pengumuman sudah kurapikan. Tangan juru tulis tidak tahan lihat yang miring.",
	"saudagar": "Ayahku kirim surat lagi. Katanya anak pemasok kecap itu masih belum menikah.",
	"tabib": "Kalau ada yang sakit, panggil aku. Bayarannya terserah, kosong juga tidak apa-apa.",
	"pengembara": "Sudah lama aku tidak tinggal di satu tempat selama ini. Kakiku belum protes, tuh.",
	"buangan": "Di sekte lama aku tidak pernah diajak bicara begini, Ketua. Terima kasih.",
	"juru_masak": "Sup biru itu sudah kucoba lagi. Sekarang apinya hijau. Lumayan, kan?",
	"gembala": "Kambingku dulu lebih nurut daripada adik-adik seperguruan di sini.",
	"penjudi": "Mau taruhan, Ketua? Bukan uang, kok. Cuma piring kotor.",
	"serdadu": "Di sini kalau malam sepi. Aku butuh waktu lama sampai bisa tidur di tempat sepi.",
	"pencopet": "Ini dompet Ketua, tadi hampir jatuh. Betul, hampir jatuh. Bukan kuambil.",
	"penyanyi": "Kalau suaraku mengganggu, bilang saja, ya. Tapi jangan bilang jelek.",
	"bangsawan": "Aku sudah bisa mencuci baju sendiri, Ketua! Warnanya memang jadi berubah semua.",
	"sepuh": "Lututku bunyi, tapi hatiku enteng. Harusnya aku ke sini empat puluh tahun lalu.",
	"anak": "Di depan orang aku panggil 'Ketua', ya. Tapi nanti malam makan di rumah, kan?",
}

## [awal catatan riwayat, ucapan]. {x} = kelanjutan catatannya.
const RIWAYAT := [
	["Gagal menerobos", "Terobosanku gagal. Aku sudah tahu salahnya di mana, jadi lain kali pasti lewat."],
	["Berhasil menerobos ke ", "Aku sudah sampai {x}, Ketua! Dari tadi mau cerita, tapi semua orang sudah bosan mendengarnya."],
	["Bakat yang selama ini", "Ternyata aku berbakat, Ketua. Ibuku pasti tidak percaya. Aku saja tidak."],
	["Diangkat jadi ", "Sekarang aku {x}. Tadi pagi ada yang membungkuk ke aku, terus aku ikut membungkuk."],
	["Minum Root Washing", "Jangan tanya soal pil pencuci akar itu, Ketua. Aku baru bisa makan lagi hari ini."],
	["Menerima ", "Pemberian Ketua kurawat baik-baik. Semalam kutaruh di sebelah bantal."],
	["Terluka", "Lukanya sudah mendingan. Aku kepikiran terus, harusnya waktu itu aku mundur selangkah."],
	["Kehilangan ", "Piringnya masih kusiapkan tiap makan, Ketua. Aku tahu dia tidak akan datang. Tapi tetap kusiapkan."],
	["Sejak hari ini bersahabat dengan ", "Aku sekarang berteman dengan {x}. Dia yang mulai, lho. Aku cuma kebetulan bawa bakpao dua."],
	["Pulang dari ", "Baru pulang dari luar, Ketua. Sepatuku habis, tapi ceritaku banyak."],
	["Gagal di ", "Misi kemarin gagal. Aku yang bertanggung jawab, jangan salahkan yang lain."],
	["Rindu rumah", "Kadang aku kangen rumah. Tapi sudah tidak separah kemarin, kok."],
	["Menerima surat dari rumah", "Ada surat dari rumah! Ibu tanya, Ketua orangnya galak atau tidak. Kubilang lumayan."],
	["Terpeleset", "Tangga yang baru dipel itu musuh terkuat yang pernah kulawan."],
	["Memperbaiki atap", "Atap asrama sudah tidak bocor, Ketua. Entah siapa yang memperbaiki. Bukan aku. Palunya memang punyaku."],
	["Kalah latih tanding", "Aku kalah latih tanding kemarin. Nanti sore minta ulang lagi, sampai dia bosan."],
	["Melamun di bawah hujan", "Hujan kemarin mengajariku satu kalimat. Sekalian bikin aku pilek."],
	["Rambutnya sudah putih", "Barang-barangku mulai kubagikan, Ketua. Tenang, sapunya belum. Sapunya masih kupakai."],
	["Bertengkar dengan ", "Soal selimut itu, tetap aku yang benar. Tapi sudah kami bagi dua."],
]

const SETIA_RENDAH := ["Oh, Ketua. Masih ingat sama kami rupanya.", "Tadi ada yang menawariku pindah ke sekte lain. Belum kujawab.", "Gaji, makan, tidur. Tiga itu saja, Ketua. Aku tidak minta yang aneh-aneh.", "Aku masih di sini, sih. Untuk sekarang."]
const SETIA_TINGGI := ["Kalau Ketua butuh apa-apa, aku duluan yang dipanggil, ya.", "Aku pernah punya rumah, Ketua. Tapi baru di sini aku merasa pulang.", "Ada yang menjelek-jelekkan Ketua di kedai. Sudah kuajak keluar, dan sekarang dia minta dikenalkan sama Ketua.", "Bangku Ketua sudah kulap. Kalau nanti basah lagi, kulap lagi."]
const LUKA := ["Aduh, jangan suruh aku ketawa, Ketua. Jahitannya masih baru.", "Tabibnya bilang aku harus duduk diam. Ini baru sejam, rasanya sudah setahun.", "Sebentar lagi aku bisa latihan lagi. Tinggal tunggu tangan kiriku setuju."]
const MALAM := ["Belum tidur, Ketua? Aku juga.", "Kalau malam begini, seluruh gunung kedengaran bernapas."]
const HUJAN := ["Hujan begini enaknya makan yang berkuah, Ketua.", "Jemuranku! ...Ya sudahlah, toh sudah basah."]
const PAGI := ["Pagi, Ketua! Sudah sarapan?", "Lonceng sudah bunyi, tapi nyawaku belum kumpul semua."]
## Menurut kelompok atau id bangunan tempatnya bertugas.
const TUGAS := {
	"sawah": ["Padinya sudah setinggi lutut. Sebentar lagi kita makan nasi baru, Ketua.", "Burung pipitnya sudah kuajak bicara baik-baik. Mereka tidak mau dengar."],
	"kebun": ["Awas, Ketua, itu yang kamu injak hampir jadi obat.", "Rumput rohnya tumbuh lebih rajin daripada kami."], "kebun_teh": ["Daun yang paling atas khusus untuk Ketua. Jangan bilang yang lain."],
	"kolam": ["Ikan yang besar itu menatapku terus. Aku curiga dia naga."], "dapur": ["Jangan buka tutupnya dulu, Ketua! Belum matang!", "Hari ini ada yang tambah nasi empat kali. Aku tidak akan sebut nama."],
	"tambang": ["Bijihnya masih banyak, cuma punggungku yang mulai habis."], "penggergajian": ["Kayu besi itu keras kepala. Sama seperti mandor kami."],
	"alkimia": ["Asapnya sudah tidak ungu lagi. Itu kemajuan, Ketua.", "Pilnya bulat semua hari ini! Kemarin ada yang kotak."], "tempa": ["Mundur sedikit, Ketua. Apinya suka meloncat ke orang yang dia suka.", "Dengar bunyinya? Kalau nyaring begitu, bajanya sudah jadi."],
	"tenun": ["Jubah yang ini untuk siapa pun yang paling sering jatuh."], "arena": ["Kakinya dibuka lagi, bahunya turun! Eh, bukan Ketua, maaf. Mereka."], "pustaka": ["Ssst. Oh, Ketua boleh ribut, tapi sedikit saja."],
	"pasar": ["Hari ini ramai, Ketua! Yang menawar banyak, yang bayar lumayan.", "Senyum terus dari pagi, pipiku pegal. Tapi laku."], "penginapan": ["Tamu kamar tiga tanya, bintang di sini memang seterang ini, ya?"], "kedai_teh": ["Ada tamu yang bercerita soal Zhaojing. Nanti kuceritakan, sekarang airnya mendidih."],
	"dermaga": ["Perahu berikutnya datang sore. Katanya, sih. Kemarin juga katanya."], "menara": ["Dari atas kelihatan semua, Ketua. Termasuk yang tidur di belakang gudang."], "formasi": ["Garis formasinya jangan dilangkahi, ya. Kemarin ada kucing lewat, sampai sekarang bulunya berdiri."],
	"barak": ["Prajurit sudah berbaris rapi. Kurang lebih."], "klinik": ["Duduk dulu, Ketua. Semua yang masuk sini harus diperiksa lidahnya."], "sekolah": ["Hari ini mereka belajar menulis 'sabar'. Yang mengajar juga."], "aula_misi": ["Papan misi sudah kurapikan. Yang soal ayam hilang ada lagi, Ketua."],
	"paviliun_tamu": ["Tehnya sudah, bantalnya sudah. Tinggal tamunya, Ketua."],
	"kandang": ["Kambing yang itu mogok lagi. Dia minta dipanggil Kakak Senior."], "kuil_dewa": ["Yang berdoa hari ini banyak. Ada yang minta jodoh. Itu masuk urusan Ketua juga?"], "istana": ["Lantainya baru dipel dari ujung ke ujung. Berangkatnya kemarin."],
	"garnisun": ["Daerah ini aman, Ketua. Yang paling berbahaya cuma masakan kami sendiri.", "Warga sini mulai hafal namaku. Tadi ada yang kasih ubi."],
	"": ["Hari ini aku latihan dasar lagi. Kata Ketua kan dasar dulu.", "Aku sudah bisa menahan napas seratus hitungan. Hitungannya memang agak cepat."],
}
const TETUA := ["Anak-anak itu makin hari makin kuat, Ketua. Telingaku saja yang makin sakit.", "Biar urusan kecil kupegang, Ketua. Kamu lihat yang jauh saja."]
const CALON := ["Aku datang dari jauh, Ketua! Mohon diterima, aku kuat, rajin, dan makannya sedikit. Yang terakhir bohong.", "Katanya di sini semua orang dapat bangku. Aku boleh ikut duduk?", "Aku sudah menunggu dari pagi. Tidak apa-apa, aku tunggu lagi."]
const LUTUT := ["Aku tidak akan berdiri sebelum Ketua berubah pikiran.", "Lututku sudah mati rasa. Bagus, jadi aku bisa lebih lama di sini."]

const ANAKKU := {
	"bayi": ["Baa!", "Uu... ba!", "*Jarimu digenggam erat, terus dicoba dimakan.*"],
	"kecil": ["Lihat! Aku bisa terbang! ...Tadi hampir!", "Gendong! Gendong! Yang tinggi!", "Aku mau jadi naga kalau sudah besar. Kalau tidak boleh, jadi kucing.", "Tadi aku kasih makan ikan. Pakai bakpaomu."],
	"remaja": ["Aku sudah hafal jurus dasarnya. Kapan diajari yang keren?", "Jangan panggil nama kecilku di depan murid-murid, dong.", "Aku nggak ngambek. Aku cuma lagi mikir."],
	"dewasa": ["Dulu tangga ini tinggi sekali. Sekarang aku melangkahinya dua-dua.", "Istirahat juga, ya. Biar aku yang jaga rumah."],
}

const WARGA := ["Bakpao di ujung jalan itu enak, tapi antrenya bikin tua.", "Anakku ingin jadi kultivator. Kubilang, cuci piring dulu.", "Harga beras kemarin dua, sekarang tiga. Perutku tetap satu.", "Tetanggaku bilang melihat naga. Minggu lalu dia bilang melihat hantu. Sama-sama ternyata jemuran.",
	"Permisi, permisi! Berat nih!", "Lututku ngilu. Sebentar lagi pasti hujan.", "Kamu baru datang, ya? Jangan beli jamu dari orang yang jenggotnya palsu.", "Hari ini jalanan ramai. Untung dompetku memang sudah kosong."]
const BANGSAWAN := ["Kipasku ini buatan Zhaojing. Yang asli, bukan yang dijual di pasar.", "Hati-hati jubahku. Lebih mahal dari rumahmu, mungkin.", "Cari sutra yang bagus itu susah. Semua bilang asli, semua luntur."]
const PEDAGANG := ["Mari, mari! Lihat dulu, menawar belakangan!", "Barangnya baru turun dari karavan, masih ada debunya!", "Murah, Kak! Kalau lebih murah lagi, aku yang menangis!", "Garam! Teh! Sisir! Sisirnya juga bisa buat kucing!"]
const PRAJURIT := ["Jalan terus, jangan berkerumun.", "Semua aman. Kecuali kakiku, pegal.", "Kalau lihat pencopet, teriak saja. Kami dengar. Biasanya."]
const MURID_LAIN := ["Sekteku tidak menerima tamu hari ini. Ketuanya lagi tidak enak hati.", "Kamu dari sekte mana? Wah, belum pernah dengar. Maaf."]
const ANAK := ["Kejar aku kalau bisa!", "Kakak, pedangnya asli? Boleh pegang? Sedikit saja?", "Aku kapten, kamu silumannya!", "Permenku jatuh. Belum tiga hitungan, masih boleh!"]
const TIDUR := ["Hoaam. Kedainya tutup sebentar lagi, lho.", "Malam-malam begini jangan jalan sendirian, ya."]
const BASAH := ["Aduh, hujan! Cucian! Cucian!", "Sini, sini, berteduh dulu.", "Hujan begini siapa yang mau beli kerupuk..."]
const KABAR := {
	"paceklik": ["Panen gagal lagi. Bubur di rumahku sudah bening seperti kaca.", "Beras naik terus. Kalau kamu punya beras, jual di sini saja, orang pasti rebutan."],
	"perang": ["Katanya perang sebentar lagi. Suamiku beli jubah tebal, padahal dia tukang sayur.", "Pandai besi sampai tidak tidur. Semua orang minta pedang."],
	"pesta": ["Malam ini pesta! Araknya datang dari tiga kota!", "Teh, kue, musik! Kalau tiap hari begini, aku cepat miskin."],
	"wabah": ["Jangan dekat-dekat, ya. Separuh gang kami lagi batuk.", "Pil sudah habis di semua toko. Kalau ada yang jual, berapa pun kubeli."],
	"panen": ["Panen melimpah! Ambil labunya satu, rumahku sudah penuh labu.", "Beras murah, orang senang. Yang cemberut cuma tikusnya, kekenyangan."],
}
const KITA := ["Itu Ketua! Jalan kami sudah diperbaiki, terima kasih, ya!", "Sejak panji kalian dipasang, malam di sini jadi tenang."]
const RESAH := ["Pajak, pajak, pajak. Napas juga sebentar lagi kena.", "Kemarin tetanggaku dibawa prajurit. Cuma karena mengeluh. Jadi aku tidak mengeluh, ya."]
const KAGUM := ["A-auranya... kakiku lemas.", "Minggir, minggir! Ada kultivator hebat lewat!", "Itu manusia atau dewa? Jangan ditunjuk, Nak!", "Lampunya sampai ikut goyang waktu dia lewat..."]
const KAGUM_ANAK := ["Waaah! Badannya nyala!", "Aku mau jadi seperti itu!"]
const TAKUT := ["Lari! Lari!", "Ada yang berkelahi! Masuk, masuk!", "Aku cuma mau beli tahu!"]
const SAMAR := {
	"pengemis": ["Pindah sana, jangan di depan tokoku.", "Kasihan. Nih, setengah bakpao. Setengahnya sudah kugigit."],
	"kuli": ["Hei, kuli! Karung di gudang belum diangkat!", "Kuat juga kamu. Mau angkat lemariku?"],
	"murid": ["Gagal ujian lagi? Tahun depan coba jadi tukang kayu saja.", "Jubahmu kepanjangan, Dik."],
	"pedagang": ["Garammu asin tidak? Yang kemarin rasanya seperti pasir.", "Pedagang garam lagi. Sudah ada empat hari ini."],
	"tabib": ["Tabib, tolong lihat jempolku. Bukan yang ini, yang satunya.", "Obatmu pahit tidak? Kalau tidak pahit, aku tidak percaya."],
	"bangsawan": ["Jubahnya sutra, tapi tambalannya lebih banyak dari sutranya.", "Dulu keluarganya kaya, katanya. Dulu."],
}
