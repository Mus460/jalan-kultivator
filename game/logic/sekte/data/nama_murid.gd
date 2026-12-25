extends RefCounted
## Bahan pembentuk murid: nama, watak, asal, kejadian kecil, dan papan misi luar. Dipakai logic/sekte/murid.gd dan boleh dipakai keluarga.gd.
const MARGA := ["Li", "Wang", "Zhang", "Chen", "Liu", "Zhao", "Huang", "Zhou", "Wu", "Xu", "Sun", "Hu", "Zhu", "Gao", "Lin", "He", "Guo", "Ma", "Luo", "Liang",
	"Song", "Zheng", "Xie", "Han", "Tang", "Feng", "Yu", "Dong", "Xiao", "Cheng", "Cao", "Yuan", "Deng", "Fu", "Shen", "Zeng", "Peng", "Lu", "Su", "Jiang",
	"Cai", "Jia", "Ding", "Wei", "Xue", "Ye", "Yan", "Pan", "Du", "Dai", "Xia", "Zhong", "Tian", "Ren", "Fan", "Fang", "Shi", "Yao", "Tan", "Liao",
	"Bai", "Qin", "Meng", "Mu", "Ouyang", "Sima", "Shangguan", "Murong", "Nangong", "Helian"]
const DEPAN := {
	"l": ["Jun", "Wei", "Hao", "Ming", "Lei", "Tao", "Bo", "Chao", "Dong", "Gang", "Heng", "Jian", "Kang", "Long", "Peng", "Qiang", "Rui", "Shan", "Tian", "Xin",
		"Yang", "Yong", "Zhen", "Zihan", "Haoran", "Yichen", "Tianyu", "Muchen", "Jinghai", "Changfeng", "Dabao", "Erniu", "Shitou", "Xuan", "Yunfei", "Zhiyuan",
		"Wuji", "Qingshan", "Baichuan", "Hanlin", "Xiaotian", "Mingzhe", "Guowei", "Laosan", "Daniu"],
	"p": ["Mei", "Lan", "Xiu", "Ying", "Hua", "Jing", "Li", "Min", "Na", "Ping", "Qing", "Rong", "Shu", "Ting", "Xia", "Yan", "Yue", "Zhen", "Ruolan", "Qiuyue",
		"Xiaoyu", "Wanqing", "Shuang", "Yuhan", "Zixuan", "Mengyao", "Xueer", "Lingling", "Caixia", "Chunhua", "Yunxi", "Ruyi", "Jinghua", "Qianqian", "Ningxia",
		"Biyu", "Feifei", "Xiaohe", "Lianhua", "Suyin", "Meixiang", "Yaya", "Hongyu", "Danfeng", "Xiaoqin"],
}
const ELEMEN := ["api", "es", "petir", "angin", "tanah"]

## Angka watak: latih, tempur, pulih, makan, gaji = tambahan pengali. terobos, misi, selamat = tambahan peluang. setia = geseran titik betah.
## suasana = geseran titik betah SEMUA murid. lawan = watak yang tidak mungkin serumah dengannya.
const WATAK := {
	"rajin": {"nama": "Rajin", "ket": "Bangun sebelum lonceng, tidur sesudah semua orang.", "latih": 0.15, "setia": 2, "lawan": ["malas"]},
	"malas": {"nama": "Malas", "ket": "Bisa tidur sambil berdiri di barisan.", "latih": -0.2, "pulih": 0.2, "setia": 5, "lawan": ["rajin", "gigih"]},
	"cerdas": {"nama": "Cerdas", "ket": "Sekali baca langsung paham, terus bosan.", "latih": 0.25, "terobos": 0.04, "setia": -6, "lawan": ["polos"]},
	"polos": {"nama": "Polos", "ket": "Percaya semua omongan orang, termasuk yang jelas bohong.", "latih": -0.05, "setia": 12, "misi": -0.04, "lawan": ["cerdas", "licik"]},
	"ceroboh": {"nama": "Ceroboh", "ket": "Sudah tiga kali salah pakai sandal orang.", "terobos": -0.1, "tempur": 0.08, "selamat": -0.05, "lawan": ["hatihati"]},
	"hatihati": {"nama": "Hati-hati", "ket": "Mengetuk lantai dulu sebelum duduk.", "terobos": 0.08, "selamat": 0.1, "latih": -0.05, "lawan": ["ceroboh", "nekat"]},
	"berani": {"nama": "Pemberani", "ket": "Selalu maju duluan, juga saat antre makan.", "tempur": 0.15, "selamat": -0.04, "lawan": ["penakut"]},
	"nekat": {"nama": "Nekat", "ket": "Rencananya cuma satu: serbu.", "tempur": 0.22, "selamat": -0.12, "terobos": 0.03, "lawan": ["hatihati", "penakut"]},
	"penakut": {"nama": "Penakut", "ket": "Larinya cepat, dan ia bangga soal itu.", "tempur": -0.15, "selamat": 0.18, "lawan": ["berani", "nekat"]},
	"setiakawan": {"nama": "Setia Kawan", "ket": "Kalau temannya dihukum, ia ikut berdiri di sebelahnya.", "setia": 12, "misi": 0.03, "suasana": 0.2, "lawan": ["licik"]},
	"licik": {"nama": "Licik", "ket": "Jalan pintas apa pun pasti ia temukan.", "misi": 0.1, "setia": -8, "lawan": ["polos", "jujur", "setiakawan"]},
	"jujur": {"nama": "Jujur", "ket": "Tidak bisa bohong, padahal kadang perlu.", "setia": 7, "gaji": -0.1, "lawan": ["licik"]},
	"sombong": {"nama": "Sombong", "ket": "Yakin patungnya nanti lebih besar dari patungmu.", "latih": 0.08, "tempur": 0.08, "setia": -6, "suasana": -0.2, "lawan": ["rendahhati"]},
	"rendahhati": {"nama": "Rendah Hati", "ket": "Kalau dipuji malah menyapu halaman.", "setia": 6, "terobos": 0.05, "lawan": ["sombong"]},
	"rakus": {"nama": "Doyan Makan", "ket": "Hafal jadwal dapur, tidak hafal jadwal latihan.", "makan": 1.0, "tempur": 0.1, "pulih": 0.3, "lawan": ["hemat"]},
	"hemat": {"nama": "Hemat", "ket": "Menyimpan sisa lilin sejak hari pertama.", "gaji": -0.3, "makan": -0.3, "lawan": ["rakus", "matre"]},
	"matre": {"nama": "Mata Duitan", "ket": "Menghitung gaji tiga kali di depan orangnya.", "gaji": 0.5, "misi": 0.08, "setia": -3, "lawan": ["hemat"]},
	"tangguh": {"nama": "Tangguh", "ket": "Pernah jatuh dari tebing, lalu mengeluh soal pemandangannya.", "pulih": 0.6, "selamat": 0.1, "lawan": ["rapuh"]},
	"rapuh": {"nama": "Sakit-sakitan", "ket": "Badannya lemah, makanya kepalanya terpaksa bekerja lebih keras.", "pulih": -0.4, "selamat": -0.05, "latih": 0.12, "terobos": 0.05, "lawan": ["tangguh"]},
	"tenang": {"nama": "Tenang", "ket": "Teh di tangannya tidak tumpah walau ada gempa.", "terobos": 0.12, "setia": 3, "lawan": ["pemarah"]},
	"pemarah": {"nama": "Pemarah", "ket": "Pintu kamarnya sudah diganti empat kali.", "tempur": 0.14, "terobos": -0.06, "suasana": -0.2, "lawan": ["tenang", "periang"]},
	"periang": {"nama": "Periang", "ket": "Kalau ia sakit, asrama terasa sepi.", "setia": 5, "suasana": 0.5, "lawan": ["pemarah", "pendiam"]},
	"pendiam": {"nama": "Pendiam", "ket": "Sebulan di sini baru bilang 'permisi'.", "latih": 0.08, "selamat": 0.03, "lawan": ["periang"]},
	"gigih": {"nama": "Gigih", "ket": "Gagal sepuluh kali, terus tanya boleh coba lagi atau tidak.", "latih": 0.1, "terobos": 0.03, "setia": 3, "lawan": ["malas"]},
	"penasaran": {"nama": "Penasaran", "ket": "Tulisan 'jangan dibuka' baginya undangan.", "misi": 0.1, "latih": 0.05, "selamat": -0.04},
	"jahil": {"nama": "Jahil", "ket": "Garam dan gula di dapur tertukar? Tanya dia.", "suasana": 0.3, "misi": 0.04, "latih": -0.05},
	"pemimpi": {"nama": "Pemimpi", "ket": "Sering melamun ke arah awan, tapi kadang pulang membawa pencerahan.", "terobos": 0.1, "latih": -0.08},
	"lincah": {"nama": "Lincah", "ket": "Kamu belum selesai memanggil, ia sudah di belakangmu.", "misi": 0.07, "selamat": 0.07, "makan": -0.1},
}

## Asal calon: [sebutan, kalimat pertama di riwayat ({w} = nama daerah), bobot, umur termuda, umur tertua, tambahan bakat, tahap awal tertinggi]
const ASAL := {
	"petani": ["Anak petani", "Dulu menanam padi di {w}. Datang membawa sekarung beras karena mengira masuk sekte harus bayar.", 10, 17, 26, 0, 1],
	"nelayan": ["Anak nelayan", "Besar di atas perahu dekat {w}. Pertama kali naik gunung langsung mabuk darat.", 7, 17, 26, 0, 1],
	"yatim": ["Yatim piatu", "Tidak punya siapa-siapa di {w}. Yang dicarinya pertama kali di sini bukan kitab, tapi tempat tidur.", 8, 16, 21, 3, 1],
	"kuli": ["Bekas kuli", "Bertahun-tahun mengangkut batu di {w}. Katanya sekte ini kelihatan kurang orang kuat.", 7, 19, 32, -4, 2],
	"juru_tulis": ["Bekas juru tulis", "Bosan menyalin surat utang di {w}, makanya sekarang mau menyalin kitab jurus.", 5, 20, 35, 4, 0],
	"saudagar": ["Anak saudagar", "Kabur dari toko keluarganya di {w} karena dijodohkan dengan anak pemasok kecap.", 5, 18, 25, 2, 2],
	"tabib": ["Murid tabib", "Pernah magang di klinik {w}, dan dipecat karena mengobati orang yang tidak bisa bayar.", 4, 18, 28, 5, 2],
	"pengembara": ["Pengembara", "Sudah berjalan kaki dari {w}. Begitu melihat gerbang, ia bilang kakinya yang memilih tempat ini.", 6, 20, 40, 3, 6],
	"buangan": ["Buangan sekte lain", "Diusir dari sekte lamanya di {w} karena dianggap tidak berbakat. Surat pengusirannya masih ia simpan.", 5, 19, 34, -2, 10],
	"juru_masak": ["Bekas juru masak", "Memasak untuk penginapan di {w} sampai suatu malam supnya menyala biru dan tidak ada yang bisa menjelaskan.", 4, 19, 36, 4, 1],
	"gembala": ["Gembala", "Menggembala kambing di {w}. Kambingnya yang duluan menemukan jalan ke puncak ini.", 5, 16, 24, 3, 0],
	"penjudi": ["Bekas penjudi", "Kalah taruhan di {w}, dan hukumannya harus melamar ke sekte pertama yang ia temui.", 4, 21, 38, 0, 3],
	"serdadu": ["Bekas serdadu", "Pernah jadi serdadu di {w}. Pulang perang, dan desanya sudah tidak ada.", 5, 22, 40, -2, 8],
	"pencopet": ["Bekas pencopet", "Hidup dari kantong orang di pasar {w}. Mencoba mencopet penjaga gerbang kita, dan hampir berhasil.", 4, 17, 25, 4, 2],
	"penyanyi": ["Bekas penyanyi", "Bernyanyi di kedai {w} sampai seorang tamu bilang suaranya menggetarkan Qi di cangkir.", 3, 19, 30, 6, 1],
	"bangsawan": ["Anak bangsawan", "Keluarganya jatuh miskin di {w}. Masih suka mencari pelayan yang sudah tidak ada.", 3, 18, 27, 8, 4],
	"sepuh": ["Orang tua", "Seumur hidup menunda. Di umur setua ini ia mendaki dari {w} karena ingin mencoba sekali saja sebelum terlambat.", 2, 98, 112, 6, 3],
}

## Tokoh cerita yang masuk lewat efek murid_tokoh.
const TOKOH := {
	"xiaoman": {"nama": "Tang Xiaoman", "jk": "p", "umur": 19, "akar": "angin", "bakat": 72, "watak": ["lincah", "jahil"], "tahap": 5, "setia": 60,
		"riwayat": "Bekas pencopet dari Dewmarket City. Murid pertama sekte ini, dan ia mengingatkan soal itu tiap hari."},
	"heshi": {"nama": "He Shi", "jk": "l", "umur": 20, "akar": "tanah", "bakat": 58, "watak": ["tangguh", "pendiam"], "tahap": 6, "setia": 70,
		"riwayat": "Bekas kuli batu. Datang membawa seekor ayam bernama Jenderal, dan ayamnya minta kamar sendiri."},
	"yuze": {"nama": "Ling Yuze", "jk": "l", "umur": 21, "akar": "api", "bakat": 94, "watak": ["sombong", "cerdas"], "tahap": 14, "setia": 45,
		"riwayat": "Kabur dari Golden Crow Sect. Mengaku tidak takut apa-apa, tapi lampu kamarnya tidak pernah padam."},
	"qian7": {"nama": "Qi An", "jk": "p", "umur": 22, "akar": "es", "bakat": 66, "watak": ["rajin", "tenang"], "tahap": 9, "setia": 65,
		"riwayat": "Murid nomor tujuh. Sudah tiga hari tinggal di asrama sebelum ada yang sadar."},
}

## Kejadian kecil harian: [teks riwayat ({t} = nama teman, tanpa {t} = sendirian), {efek}]. xp dalam hari latihan; barang masuk gudang.
const KEJADIAN := [
	["Berlatih sampai larut dan ketiduran di tangga aula.", {"xp": 0.5}],
	["Bertengkar dengan {t} soal selimut. Dua-duanya merasa benar.", {"setia": -2}],
	["Berbagi bakpao terakhir dengan {t}, dan sejak malam itu mereka selalu duduk semeja.", {"setia": 3, "sahabat": true}],
	["Menemukan rumpun rumput roh di belakang asrama, lalu menyerahkannya ke gudang.", {"barang": {"herb": 3}, "jasa": 2}],
	["Melamun di bawah hujan dan tiba-tiba paham satu kalimat kitab yang sudah lama bikin bingung.", {"xp": 1.0}],
	["Terpeleset di tangga yang baru dipel. Yang mengepel {t}.", {"sehat": -0.15}],
	["Mengajari {t} memegang pedang dengan benar, padahal ia sendiri baru bisa kemarin.", {"xp": 0.4, "sahabat": true}],
	["Menerima surat dari rumah, membacanya empat kali, lalu latihan seperti orang kesurupan.", {"xp": 0.7, "setia": 1}],
	["Memancing sepulang tugas dan menyumbangkan hasilnya ke dapur.", {"barang": {"ikan": 3}, "jasa": 1}],
	["Kalah latih tanding dari {t}, terus minta diulang sampai tiga kali.", {"xp": 0.6}],
	["Menjaga {t} yang demam semalaman. Paginya dua-duanya bersin.", {"setia": 2, "jasa": 2, "sahabat": true}],
	["Rindu rumah dan duduk sendirian di gerbang sampai gelap.", {"setia": -3}],
	["Memperbaiki atap bocor tanpa disuruh, dan tidak bilang siapa-siapa. Ketahuan karena palunya tertinggal.", {"jasa": 4}],
	["Menang taruhan dari {t}, dan hadiahnya bebas mencuci piring seminggu.", {"setia": 2}],
]

## Misi luar: [nama, keterangan ({w} = daerah), tingkat terendah, tertinggi, hadiah barang, bahaya, orang paling sedikit, paling banyak, hari tambahan]
## hadiah barang: hasil (hasil bumi daerah) | khas (bahan khas provinsi) | inti (inti siluman) | obat | mewah
const MISI := {
	"antar_surat": ["Surat yang Tidak Boleh Basah", "Antarkan surat ke {w}. Pengirimnya wanti-wanti jangan dibaca, jadi pasti ada isinya.", 1, 3, "hasil", 0.2, 1, 2, 0],
	"cari_ayam": ["Ayam Hilang", "Ayam petelur kepala desa di {w} hilang. Hadiahnya kecil, tapi kepala desanya sampai menangis.", 1, 1, "hasil", 0.1, 1, 2, 0],
	"panen": ["Bantu Panen", "Orang {w} kekurangan tangan sebelum hujan turun. Bawa sabit sendiri.", 1, 2, "hasil", 0.1, 1, 4, 1],
	"obat_desa": ["Demam di Desa", "Banyak yang demam di {w}. Antarkan ramuan dan tunggui sampai mereka bisa makan.", 1, 4, "obat", 0.3, 1, 3, 1],
	"babi_ladang": ["Babi di Ladang", "Babi siluman merusak ladang di {w} tiap malam. Usir, atau sekalian bawa pulang dagingnya.", 1, 3, "hasil", 0.5, 1, 3, 0],
	"kawal_gerobak": ["Kawal Gerobak", "Seorang pedagang mau lewat {w} dan tidak berani sendirian. Gerobaknya berat dan mulutnya ramai.", 1, 5, "hasil", 0.5, 2, 4, 1],
	"petik_herbal": ["Petik Herbal", "Rumput roh sedang tumbuh lebat di {w}. Petik sebelum keduluan sekte lain.", 1, 4, "obat", 0.4, 1, 3, 1],
	"jembatan": ["Jembatan Putus", "Banjir memutus jembatan di {w}. Tahan talinya sampai tukang selesai bekerja.", 2, 4, "hasil", 0.3, 2, 5, 1],
	"hantu_sumur": ["Suara di Sumur", "Sumur di {w} menangis tiap malam. Warga minta ada yang turun dan melihat.", 2, 5, "khas", 0.6, 1, 3, 0],
	"bandit": ["Sarang Bandit", "Bandit menutup jalan ke {w}. Bubarkan mereka, dan kembalikan barang warga.", 2, 6, "mewah", 0.9, 2, 5, 1],
	"anak_hilang": ["Anak yang Tersesat", "Seorang anak belum pulang sejak kemarin di {w}. Ibunya menunggu di gerbang kita sekarang.", 2, 5, "hasil", 0.5, 1, 4, 0],
	"buru_inti": ["Berburu Inti Siluman", "Kawanan siluman tua turun ke {w}. Intinya mahal, giginya juga.", 3, 9, "inti", 1.0, 2, 5, 1],
	"bahan_khas": ["Bahan dari Tempat Sulit", "Ada bahan langka yang cuma bisa diambil di {w}. Tempatnya susah, makanya masih ada.", 3, 9, "khas", 0.8, 2, 4, 2],
	"makam": ["Makam yang Terbuka", "Pintu makam tua di {w} terbuka sendiri. Periksa, catat, dan jangan sentuh petinya.", 3, 8, "mewah", 0.9, 2, 4, 1],
	"mata_mata": ["Menguping di Kedai", "Duduk di kedai {w} selama beberapa hari dan ingat semua yang diomongkan orang.", 3, 7, "mewah", 0.5, 1, 2, 2],
	"utusan": ["Kawal Utusan", "Seorang utusan harus sampai di {w} dalam keadaan hidup. Banyak yang tidak setuju.", 4, 8, "mewah", 0.9, 3, 5, 1],
	"formasi_tua": ["Formasi yang Bocor", "Formasi peninggalan lama di {w} bocor dan hewan di sekitarnya mulai aneh. Tambal sebelum meluas.", 4, 9, "khas", 0.8, 2, 4, 1],
	"siluman_besar": ["Penguasa Bukit", "Siluman besar menguasai bukit di {w} dan minta upeti kerbau. Tolak dengan tegas.", 5, 9, "inti", 1.2, 3, 5, 1],
	"raja_siluman": ["Raja Siluman", "Seekor raja siluman turun gunung di {w}. Kirim muridmu yang paling kuat, sendirian kalau berani.", 3, 9, "inti", 1.2, 1, 5, 1],
	"perang_arwah": ["Medan yang Belum Selesai", "Arwah dua pasukan masih bertempur di {w}. Seseorang harus memberi tahu bahwa perangnya sudah usai.", 6, 9, "khas", 1.1, 3, 5, 2],
	"naga_tidur": ["Napas dari Dalam Gua", "Ada yang bernapas di gua dekat {w}, satu tarikan sehari. Pastikan ia tetap tidur.", 7, 9, "inti", 1.2, 3, 5, 2],
}
const BERHASIL := ["Pulang dari {w} dengan baju robek dan muka bangga.", "Menyelesaikan \"{m}\" di {w}, dan warganya membekali kue.", "Berhasil di {w}. Ceritanya makin seru tiap kali diulang.",
	"Pulang dari {w} sambil bernyanyi. Nadanya salah semua."]
const GAGAL := ["Gagal di {w}, dan sepanjang jalan pulang tidak bicara.", "Pulang dari {w} dengan tangan kosong, lalu langsung ke lapangan latihan.", "\"{m}\" di {w} gagal. Ia masih memikirkan di mana salahnya."]
