extends RefCounted
## Bangunan sekte. Kolom: nama, kelompok, tapak petak [lebar, dalam], tingkat maks, aula minimum, batas jumlah, biaya {spirit stone, kayu, batu, ...} tingkat 1,
## hari kerja tingkat 1, murid petugas per tingkat, gambar (b_<nama>.png dan iso), efek per tingkat, keterangan.
## Biaya tingkat n = biaya x 1,75^(n-1); hari = hari x (1 + 0,5(n-1)). Efek dijumlah menurut tingkat (nilai_efek); lihat RANCANGAN.md bagian Efek.
const KELOMPOK := ["inti", "pangan", "produksi", "latihan", "dagang", "pertahanan", "kehidupan", "agung"]
const B := {
	"aula": ["Main Hall", "inti", [9, 4], 10, 0, 1, {"stone": 500, "kayu": 20, "batu": 20}, 1, 0, "b_s_aula", {"batas_wilayah": 1, "nama": 5}, "Jantung sekte. Tingkatnya membatasi tingkat semua bangunan lain."],
	"asrama": ["Disciple Dormitory", "inti", [6, 3], 8, 1, 12, {"stone": 300, "kayu": 30, "batu": 10}, 1, 0, "b_s_asrama", {"tempat": 6}, "Tempat tidur murid. Tanpa ini tidak ada yang bisa diterima."],
	"gudang": ["Storehouse", "inti", [5, 3], 8, 1, 6, {"stone": 250, "kayu": 25, "batu": 15}, 1, 0, "b_s_gudang", {"gudang": 400}, "Menambah isi gudang sekte."],
	"perbendaharaan": ["Treasury", "inti", [4, 3], 8, 3, 1, {"stone": 2500, "batu": 80, "ore": 30}, 2, 0, "b_s_harta", {"brankas": 0.75}, "Melindungi spirit stone dari pencurian dan penjarahan."],
	"sawah": ["Spirit Rice Field", "pangan", [6, 5], 6, 1, 12, {"stone": 150, "kayu": 10}, 1, 2, "b_s_sawah", {"hasil:beras": 14}, "Padi roh untuk makan murid."],
	"kebun": ["Herb Garden", "pangan", [5, 4], 8, 1, 8, {"stone": 220, "kayu": 12, "batu": 6}, 1, 2, "b_s_kebun", {"hasil:herb": 5, "hasil:lotus": 2}, "Kebun obat."],
	"kebun_teh": ["Tea Terrace", "pangan", [6, 4], 6, 2, 4, {"stone": 500, "kayu": 25}, 1, 2, "b_s_teh", {"hasil:teh": 4}, "Teras teh. Laku di kota, dan murid senang kalau diberi secangkir."],
	"kolam": ["Carp Pond", "pangan", [5, 4], 5, 1, 4, {"stone": 200, "batu": 20}, 1, 1, "b_s_kolam", {"hasil:ikan": 6}, "Kolam ikan. Beberapa ikannya mungkin naga."],
	"dapur": ["Great Kitchen", "pangan", [5, 3], 6, 1, 2, {"stone": 260, "kayu": 18, "batu": 12}, 1, 1, "b_s_dapur", {"hemat_pangan": 0.05, "betah": 1}, "Makan jadi hemat dan enak."],
	"tambang": ["Spirit Mine", "produksi", [5, 4], 8, 2, 3, {"stone": 800, "kayu": 40, "batu": 10}, 2, 3, "b_s_tambang", {"hasil:ore": 5, "hasil:batu": 8}, "Tambang di kaki puncak."],
	"penggergajian": ["Ironwood Mill", "produksi", [5, 3], 6, 1, 3, {"stone": 300, "batu": 20}, 1, 2, "b_s_gergaji", {"hasil:kayu": 9}, "Kayu besi untuk membangun."],
	"alkimia": ["Alchemy Pavilion", "produksi", [5, 4], 9, 2, 4, {"stone": 900, "batu": 50, "kayu": 30}, 2, 2, "b_s_alkimia", {"racik": 1}, "Murid meracik pil di sini."],
	"tempa": ["Sword Forge", "produksi", [5, 4], 9, 2, 4, {"stone": 900, "batu": 50, "ore": 20}, 2, 2, "b_s_tempa", {"tempa": 1}, "Murid menempa senjata dan jimat."],
	"tenun": ["Weaving House", "produksi", [5, 3], 7, 2, 3, {"stone": 600, "kayu": 40}, 1, 2, "b_s_tenun", {"tenun": 1}, "Kulit dan sutra jadi jubah."],
	"meditasi": ["Meditation Pavilion", "latihan", [4, 4], 9, 1, 6, {"stone": 400, "kayu": 20, "batu": 20}, 1, 0, "b_s_meditasi", {"latih": 0.06, "qi": 0.15}, "Mempercepat latihan murid dan meditasimu di rumah."],
	"arena": ["Training Ground", "latihan", [8, 6], 8, 1, 3, {"stone": 350, "batu": 30}, 1, 1, "b_s_arena", {"tempur": 0.05}, "Murid belajar bertarung tanpa mati."],
	"pustaka": ["Scripture Pavilion", "latihan", [5, 4], 9, 2, 2, {"stone": 1000, "kayu": 60, "kertas": 20}, 2, 1, "b_s_pustaka", {"latih": 0.05, "jurus": 1}, "Kitab jurus. Tingkatnya membuka jurus agung."],
	"urat_roh": ["Spirit Vein Altar", "latihan", [4, 4], 9, 4, 1, {"stone": 6000, "batu": 150, "giok": 30}, 3, 0, "b_s_urat", {"latih": 0.10, "qi": 0.5}, "Memanggil urat roh ke permukaan."],
	"altar_petir": ["Tribulation Altar", "latihan", [5, 5], 6, 4, 1, {"stone": 5000, "batu": 120, "ore": 80}, 3, 0, "b_s_petir", {"tahan_petir": 0.05}, "Mengurangi sakitnya petir terobosan, untukmu dan murid."],
	"pasar": ["Market Street", "dagang", [8, 4], 9, 2, 3, {"stone": 1200, "kayu": 60, "batu": 40}, 2, 2, "b_s_pasar", {"kios": 2, "pendatang": 12}, "Kios sekte dan pedagang keliling. Orang berdatangan."],
	"penginapan": ["Traveler's Inn", "dagang", [5, 4], 6, 3, 3, {"stone": 1500, "kayu": 80, "batu": 30}, 2, 1, "b_s_inap", {"pendatang": 15, "calon": 0.1}, "Tamu menginap, sebagian ingin jadi murid."],
	"kedai_teh": ["Tea House", "dagang", [4, 3], 5, 2, 3, {"stone": 700, "kayu": 40}, 1, 1, "b_s_kedai", {"pendatang": 6, "kabar": 1, "betah": 1}, "Tempat kabar benua sampai lebih dulu."],
	"dermaga": ["Cloud Dock", "dagang", [6, 4], 6, 2, 1, {"stone": 1000, "kayu": 100}, 2, 1, "b_s_dermaga", {"karavan": 1}, "Memanggil Cloud Boat dari mana saja lewat peta. Tiap tingkat membuat ongkos dan waktunya berkurang."],
	"tembok": ["Outer Gate & Wall", "pertahanan", [8, 1], 9, 1, 1, {"stone": 600, "batu": 80}, 2, 0, "b_s_gerbang", {"bertahan": 0.10}, "Gerbang dan tembok gunung."],
	"menara": ["Watch Tower", "pertahanan", [3, 3], 8, 2, 8, {"stone": 500, "batu": 40, "kayu": 20}, 1, 1, "b_s_menara", {"bertahan": 0.04, "waspada": 1}, "Melihat musuh lebih awal."],
	"formasi": ["Formation Core", "pertahanan", [4, 4], 9, 4, 1, {"stone": 7000, "giok": 40, "formasi": 2}, 3, 1, "b_s_formasi", {"bertahan": 0.15}, "Kubah pelindung seluruh gunung."],
	"barak": ["Guard Barracks", "pertahanan", [7, 4], 8, 2, 4, {"stone": 900, "kayu": 50, "batu": 50}, 2, 1, "b_s_barak", {"prajurit": 25}, "Prajurit bayaran yang akhirnya betah."],
	"klinik": ["Healing Hall", "kehidupan", [5, 3], 7, 1, 2, {"stone": 400, "kayu": 25, "herb": 20}, 1, 1, "b_s_klinik", {"sembuh": 0.25, "selamat": 0.04}, "Yang terluka cepat pulih, yang sekarat punya harapan."],
	"leluhur": ["Ancestral Hall", "kehidupan", [6, 4], 6, 1, 1, {"stone": 500, "kayu": 30, "batu": 30}, 1, 0, "b_s_leluhur", {"setia": 1}, "Papan nama mereka yang sudah pergi. Tidak ada yang dilupakan."],
	"sekolah": ["Little School", "kehidupan", [5, 4], 5, 2, 2, {"stone": 700, "kayu": 50, "kertas": 10}, 1, 1, "b_s_sekolah", {"didik": 0.2, "nama": 2}, "Anak-anak belajar membaca sebelum belajar terbang."],
	"rumah_ketua": ["Sect Master's House", "kehidupan", [6, 4], 6, 1, 1, {"stone": 800, "kayu": 60, "batu": 30}, 2, 0, "b_s_rumah", {"keluarga": 1}, "Rumahmu. Ada beranda, dan bangkunya basah."],
	"taman": ["Peach Garden", "kehidupan", [6, 5], 5, 1, 4, {"stone": 300, "kayu": 10, "batu": 10}, 1, 0, "b_s_taman", {"betah": 2}, "Taman persik untuk melamun."],
	"aula_misi": ["Mission Hall", "kehidupan", [5, 3], 7, 2, 1, {"stone": 800, "kayu": 40, "kertas": 10}, 1, 1, "b_s_misi", {"regu": 1}, "Tempat murid mengambil tugas keluar."],
	"paviliun_tamu": ["Envoy Pavilion", "kehidupan", [6, 4], 6, 3, 1, {"stone": 2000, "kayu": 80, "sutra": 10}, 2, 1, "b_s_tamu", {"diplomasi": 1}, "Utusan sekte lain disambut di sini."],
	"kandang": ["Spirit Beast Stable", "kehidupan", [6, 5], 6, 3, 2, {"stone": 1800, "kayu": 90, "daging": 30}, 2, 2, "b_s_kandang", {"tempur": 0.04, "karavan": 1}, "Kuda angin, bangau, dan satu kambing yang sombong."],
	"menara_lonceng": ["Dawn Bell Tower", "agung", [4, 4], 5, 4, 1, {"stone": 6000, "ore": 120, "kayu": 100}, 3, 0, "b_s_lonceng", {"setia": 1, "waspada": 1, "nama": 10}, "Dibunyikan tiap subuh. Semua orang mengeluh, tidak ada yang mau ini hilang."],
	"kuil_dewa": ["Temple of the Living God", "agung", [8, 6], 9, 6, 1, {"stone": 30000, "batu": 400, "giok": 80}, 4, 2, "b_s_kuil", {"iman": 20}, "Orang datang berdoa kepadamu. Canggung, tapi manjur."],
	"patung": ["Founder's Statue", "agung", [3, 3], 5, 5, 1, {"stone": 12000, "batu": 300, "ore": 100}, 3, 0, "b_s_patung", {"nama": 25, "iman": 5}, "Patungmu. Hidungnya dibuat dua kali."],
	"istana": ["Sky Palace", "agung", [12, 7], 5, 9, 1, {"stone": 400000, "batu": 2500, "giok": 600, "sutra": 300}, 8, 4, "b_s_istana", {"nama": 100, "latih": 0.2, "bertahan": 0.3}, "Istana di atas awan. Dari sini sembilan provinsi terlihat."],
}
static func nilai(id: String, k: int) -> Variant: return B[id][k]
static func biaya(id: String, lv: int) -> Dictionary:
	var out := {}
	for b: String in B[id][6]: out[b] = ceili(B[id][6][b] * pow(1.75, lv - 1))
	return out
## Efek e di tingkat lv. Hasil bumi tambah 15% tiap tingkat, supaya tingkat atas tidak kalah oleh ongkos rawatnya.
static func nilai_efek(id: String, e: String, lv: int) -> float: return B[id][10][e] * lv * (1.0 + 0.15 * (lv - 1) if e.begins_with("hasil:") else 1.0)
static func hari(id: String, lv: int) -> int: return ceili(B[id][7] * (1.0 + 0.5 * (lv - 1)))
