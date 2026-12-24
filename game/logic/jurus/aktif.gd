extends RefCounted
## Jurus aktif Dao Tree. Lima jurus lama tetap di D.SKILLS; pelaksananya actors/jurus_aksi.gd, kontraknya JURUS.md bagian 3.
## daya = pengali atk() untuk seluruh jurus pada satu sasaran (untuk lagu dan medan: seluruh lamanya). p = angka milik polanya.
const UNSUR := ["api", "es", "petir", "angin", "tanah"]
const AKTIF := {
	"api_a": {"n": "Falling Sun Seal", "unsur": "api", "qi": 26, "cd": 6.0, "daya": 4.6, "pola": "segel", "p": {"r": 46.0, "tunda": 0.75}, "t": "Segel menyala di tanah, lalu matahari kecil jatuh di sana. Yang berdiri tepat di tengah kena 35% lebih sakit. Rumputnya ikut terbakar."},
	"api_b": {"n": "Hundred Li Wildfire", "unsur": "api", "qi": 20, "cd": 4.5, "daya": 1.9, "pola": "rantai", "p": {"n": 5, "jarak": 105.0}, "t": "Lidah api melompat ke 5 musuh berturut-turut dan membakar semuanya, juga rumput di kaki mereka."},
	"api_c": {"n": "Nirvana Robe", "unsur": "api", "qi": 26, "cd": 12.0, "daya": 3.0, "pola": "perisai", "p": {"bagian": 0.2, "lama": 4.0, "r": 66.0, "pulih": 0.08}, "t": "Jubah api menahan luka sebesar 20% darahmu selama 4 detik, lalu mekar, membakar sekitar, dan memulihkan 8% darah. Masuk ke air memadamkannya lebih cepat."},
	"es_a": {"n": "Crystal Coffin", "unsur": "es", "qi": 22, "cd": 7.0, "daya": 4.0, "pola": "tangkap", "p": {"r": 46.0, "lama": 1.7}, "t": "Satu musuh dikurung peti es selama 1,7 detik. Waktu petinya pecah, serpihannya juga melukai yang di dekatnya."},
	"es_b": {"n": "Thousand Mile Snow", "unsur": "es", "qi": 28, "cd": 10.0, "daya": 3.2, "pola": "medan", "p": {"r": 78.0, "lama": 5.0}, "t": "Salju turun 5 detik di tempat yang kamu tunjuk. Musuh melambat, yang terlalu lama di sana membeku. Air ikut beku, api padam, dan hujan membuatnya 30% lebih kuat."},
	"es_c": {"n": "Black Ice Mirror", "unsur": "es", "qi": 24, "cd": 11.0, "daya": 2.6, "pola": "perisai", "p": {"bagian": 0.16, "lama": 5.0, "n": 5}, "t": "5 cermin es berputar selama 5 detik. Cermin menahan luka sebesar 16% darahmu dan memulangkan peluru, lalu pecah jadi serpihan yang mencari musuh."},
	"petir_a": {"n": "Thunder Serpent Leash", "unsur": "petir", "qi": 24, "cd": 6.5, "daya": 3.2, "pola": "rantai", "p": {"n": 4, "jarak": 120.0, "ikat": 2.2}, "t": "Ular petir merambat ke 4 musuh dan mengikat mereka 2,2 detik. Selama terikat mereka melambat dan terus tersengat. Musuh basah kena lebih sakit."},
	"petir_b": {"n": "Heaven's Gavel", "unsur": "petir", "qi": 34, "cd": 9.0, "daya": 6.5, "pola": "segel", "p": {"r": 50.0, "tunda": 1.0}, "t": "Langit menahan napas 1 detik, lalu satu tiang petir jatuh tepat di segelnya. Merambat lewat air, jadi jangan berdiri di genangan yang sama."},
	"petir_c": {"n": "Ninefold Flash Step", "unsur": "petir", "qi": 26, "cd": 7.0, "daya": 3.4, "pola": "sentakan", "p": {"jauh": 175.0, "lebar": 26.0}, "t": "Kamu jadi kilat dan menembus barisan musuh. Gunturnya baru menyambar jalur itu 0,3 detik sesudah kamu lewat."},
	"angin_a": {"n": "Thousand-Li Edge", "unsur": "angin", "qi": 18, "cd": 4.5, "daya": 2.6, "pola": "garis", "p": {"jauh": 400.0, "lebar": 17.0}, "t": "Satu sabetan lurus yang sangat jauh. Semua di garisnya terpotong, peluru musuh juga, dan api yang dilewati terbawa ke depan."},
	"angin_b": {"n": "Nine Palace Cyclone", "unsur": "angin", "qi": 26, "cd": 9.0, "daya": 3.6, "pola": "pusaran", "p": {"r": 44.0, "lama": 3.6, "laju": 42.0}, "t": "Pusaran berjalan pelan ke tempat yang kamu tunjuk selama 3,6 detik, menyeret musuh dan peluru ke tengahnya. Lewat air ia membasahi, lewat api ia menyebarkannya."},
	"angin_c": {"n": "Swallow Crossing", "unsur": "angin", "qi": 16, "cd": 5.0, "daya": 2.6, "pola": "terjang", "p": {"jauh": 165.0, "laju": 560.0, "r": 24.0}, "t": "Melesat menembus musuh sambil kebal. Yang kamu lewati tersabet dua kali, yang kedua sesaat sesudah kamu lewat."},
	"tanah_a": {"n": "Black Tortoise Shell", "unsur": "tanah", "qi": 26, "cd": 13.0, "daya": 3.0, "pola": "perisai", "p": {"bagian": 0.3, "lama": 5.0, "r": 72.0}, "t": "Tempurung batu menahan luka sebesar 30% darahmu selama 5 detik, tapi langkahmu lebih berat. Waktu pecah, ia menghantam sekeliling dan memadamkan api."},
	"tanah_b": {"n": "Dragon Vein Rupture", "unsur": "tanah", "qi": 22, "cd": 6.0, "daya": 3.0, "pola": "garis", "p": {"jauh": 215.0, "lebar": 17.0}, "t": "Tanah retak lurus ke depan. Yang di atasnya pusing, dan di ujungnya berdiri dinding batu 4 detik. Tebing dan dinding menghentikannya."},
	"tanah_c": {"n": "Terracotta Guard", "unsur": "tanah", "qi": 30, "cd": 16.0, "daya": 5.0, "pola": "panggil", "p": {"n": 1, "lama": 12.0, "r": 36.0}, "t": "Prajurit tanah liat bangun selama 12 detik. Ia menghantam musuh dan memancing yang bukan bos supaya menjauh darimu."},
	"pedang_a": {"n": "Homing Sword Flock", "senjata": "pedang", "qi": 22, "cd": 6.0, "daya": 3.4, "pola": "peluru", "p": {"n": 6}, "t": "6 pedang terbang berbaris di belakangmu, lalu mencari musuh satu per satu. Tiap pedang berbalik dan menebas sekali lagi."},
	"pedang_b": {"n": "Three Moons", "senjata": "pedang", "qi": 18, "cd": 5.0, "daya": 3.0, "pola": "bilah", "p": {"n": 3}, "t": "3 sabit pedang melaju ke depan, tiap sabit lebih besar dan lebih sakit dari sebelumnya. Peluru musuh yang tersentuh berbalik arah."},
	"golok_a": {"n": "Blood Tide Cleave", "senjata": "golok", "qi": 20, "cd": 5.5, "daya": 3.6, "pola": "kerucut", "p": {"r": 76.0, "sudut": 1.15}, "t": "3 sabetan yang makin lebar. Sabetan ketiga membuat musuh berdarah 5 detik."},
	"golok_b": {"n": "Tiger Descends", "senjata": "golok", "qi": 20, "cd": 7.0, "daya": 3.4, "pola": "terjang", "p": {"jauh": 120.0, "r": 46.0, "lompat": 22.0}, "t": "Melompat ke tempat yang kamu tunjuk lalu membelah dari atas. Musuh yang darahnya di bawah 30% kena 60% lebih sakit, dan kalau ada yang tumbang, jedanya tinggal separuh."},
	"tombak_a": {"n": "Dragon Parts the Sea", "senjata": "tombak", "qi": 20, "cd": 6.0, "daya": 2.8, "pola": "terjang", "p": {"jauh": 200.0, "laju": 480.0, "r": 22.0}, "t": "Menusuk lurus sejauh 12 petak. Musuh terseret di ujung tombak lalu terlempar, dan air tersibak di jalurmu."},
	"tombak_b": {"n": "Forest of Spears", "senjata": "tombak", "qi": 26, "cd": 9.0, "daya": 3.6, "pola": "hujan", "p": {"n": 9, "r": 58.0, "lama": 0.8}, "t": "9 tombak jatuh berbaris dan menancap 2,5 detik. Musuh di antara tombak itu susah bergerak."},
	"palu_a": {"n": "Mountain Drop", "senjata": "palu", "qi": 24, "cd": 8.0, "daya": 4.2, "pola": "lingkar", "p": {"jauh": 95.0, "r": 60.0, "lompat": 34.0}, "t": "Melompat tinggi lalu menghantam satu titik. Semua di bawahnya pusing 1 detik, getarannya merambat keluar, dan dinding batu ikut runtuh."},
	"palu_b": {"n": "Rolling Boulder", "senjata": "palu", "qi": 20, "cd": 6.5, "daya": 3.0, "pola": "peluru", "p": {"n": 1}, "t": "Batu besar menggelinding lurus, menggilas barisan musuh, dan memadamkan api. Ia pecah kalau menabrak tebing dan tenggelam di air."},
	"kipas_a": {"n": "Moon Mirror Fan", "senjata": "kipas", "qi": 16, "cd": 8.0, "daya": 1.6, "pola": "perisai", "p": {"bagian": 0.22, "lama": 1.6, "r": 52.0}, "t": "Kipas besar terbuka di depanmu selama 1,6 detik. Peluru dipulangkan ke pengirimnya, dan luka dari depan tertahan sampai 22% darahmu."},
	"kipas_b": {"n": "Ember-Stealing Gust", "senjata": "kipas", "unsur": "angin", "qi": 18, "cd": 5.0, "daya": 2.2, "pola": "kerucut", "p": {"r": 135.0, "sudut": 0.6}, "t": "Satu kibasan lebar yang mendorong musuh. Kalau ada api di jalurnya, apinya terbawa. Musuh yang sedang terbakar kena 50% lebih sakit dan terbakar lebih lama."},
	"busur_a": {"n": "Sun-Felling Arrow", "senjata": "busur", "qi": 22, "cd": 7.0, "daya": 4.6, "pola": "garis", "p": {"jauh": 360.0, "lebar": 13.0, "tunda": 0.5}, "t": "Busur ditarik setengah detik, lalu satu panah cahaya menembus sampai 5 musuh yang berbaris. Makin jauh musuhnya makin sakit, sampai 50% lebih."},
	"busur_b": {"n": "Swallow Rain", "senjata": "busur", "qi": 26, "cd": 9.0, "daya": 3.8, "pola": "hujan", "p": {"n": 18, "r": 62.0, "lama": 1.8}, "t": "Menembak ke langit, lalu 18 panah berjatuhan di satu tempat selama 1,8 detik. Kamu bebas bergerak."},
	"belati_a": {"n": "Moonless Step", "senjata": "belati", "qi": 16, "cd": 5.0, "daya": 3.0, "pola": "sentakan", "p": {"jauh": 150.0, "lebar": 18.0}, "t": "Melesat menembus musuh, lalu menebas menyilang dari belakangnya. Yang kamu lewati ikut tergores."},
	"belati_b": {"n": "Hundred Needle Fan", "senjata": "belati", "qi": 16, "cd": 4.5, "daya": 2.4, "pola": "peluru", "p": {"n": 11}, "t": "11 jarum beracun menyebar seperti kipas. Makin dekat musuhnya makin banyak jarum yang kena."},
	"kecapi_a": {"n": "Leaping Refrain", "senjata": "kecapi", "qi": 18, "cd": 5.0, "daya": 2.4, "pola": "rantai", "p": {"n": 6, "jarak": 130.0}, "t": "Satu nada melompat 6 kali dari musuh ke musuh, dan tiap lompatan 15% lebih nyaring. Kalau musuhnya cuma satu, nadanya memantul balik lewat kecapimu."},
	"kecapi_b": {"n": "Courtyard Lullaby", "senjata": "kecapi", "qi": 28, "cd": 15.0, "daya": 1.2, "pola": "lagu", "p": {"r": 120.0, "lama": 4.5}, "t": "Lagu 4,5 detik yang memulihkan 2% darahmu tiap detik, menambah seranganmu 12%, dan membuat pendamping di dekatmu menyerang lebih cepat. Musuh melambat, dan di ketukan ketiga mereka tertidur 1,2 detik."},
	"tubuh_a": {"n": "Vajra Bell", "qi": 22, "cd": 12.0, "daya": 2.6, "pola": "perisai", "p": {"bagian": 0.24, "lama": 3.0, "r": 84.0, "balik": 1.0}, "t": "Kuda-kuda di dalam lonceng emas selama 3 detik. Lonceng menahan luka sebesar 24% darahmu, lalu berdentang: musuh di sekitarmu pusing dan kena semua luka yang tadi ditahan."},
	"langkah_a": {"n": "Moonless Exchange", "qi": 20, "cd": 7.0, "daya": 3.0, "pola": "sentakan", "p": {"jauh": 160.0, "lebar": 18.0, "n": 1, "lama": 4.0}, "t": "Melesat menembus musuh dan muncul di belakangnya. Di tempatmu tadi tertinggal 1 bayangan yang ikut menebas selama 4 detik."},
	"qi_a": {"n": "Sea-Splitting Breath", "qi": 34, "cd": 8.0, "daya": 5.0, "pola": "garis", "p": {"jauh": 260.0, "lebar": 15.0, "lama": 1.0}, "t": "Hembusan Qi lurus selama 1 detik dengan unsur akar rohmu. Sinarnya menembus semua musuh, menghapus peluru, dan membelah air. Kamu bisa mengarahkannya pelan-pelan."},
	"sukma_a": {"n": "Lantern Circle", "unsur": "es", "qi": 26, "cd": 9.0, "daya": 3.8, "pola": "segel", "p": {"n": 8, "r": 62.0, "lama": 3.5}, "t": "8 lentera biru melingkar selama 3,5 detik dan membuat musuh di dalamnya rapuh. Lalu semuanya padam bersamaan dan meledak dingin."},
	"ikatan_a": {"n": "Hundred Lantern Call", "qi": 32, "cd": 18.0, "daya": 5.0, "pola": "panggil", "p": {"n": 2, "lama": 10.0}, "t": "Lentera naik ke langit, lalu 2 roh sahabat turun dan bertarung di sampingmu selama 10 detik."},
}
const NAIK := [1.0, 1.25, 1.5, 1.85, 2.3]      # pengali per wujud, sepadan dengan tambahan evolusi jurus lama

static func cabang(id: String) -> String: return id.get_slice("_", 0)
static func ikon(id: String) -> String: return "dao_j_" + id      # berkas art, 24 px
static func unsur(id: String) -> String: return AKTIF[id].get("unsur", "phys")
static func senjata(id: String) -> String: return AKTIF[id].get("senjata", "")

## Jurus unsur ikut tingkat jurus lama seunsur; jurus senjata dan laku ikut tingkat tempa (30 tempaan = tingkat 20).
static func tingkat(id: String, gs: Node) -> int:
	return maxi(1, gs.skills.get(cabang(id), 0)) if cabang(id) in UNSUR else 1 + gs.sword * 19 / 30
static func wujud(id: String, gs: Node) -> int:
	var lv := tingkat(id, gs)
	return 1 + gs.D.EVO_LV.filter(func(x: int) -> bool: return lv >= x).size()
## Pengali atk(), seperti GS.skill_mult.
static func kali(id: String, gs: Node) -> float:
	var akar := 1.25 if not cabang(id) in UNSUR else 1.5 if cabang(id) == gs.root_element else 1.0
	return AKTIF[id].daya * (1.0 + 0.2 * (tingkat(id, gs) - 1)) * NAIK[wujud(id, gs) - 1] * akar
