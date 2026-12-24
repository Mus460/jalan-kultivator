extends RefCounted
## Cabang api. Kiri (lajur -4..-2): ledakan sekali besar, menabung "matahari". Tengah (-1..1): terbakar lama dan menular.
## Kanan (2..4): api yang menghidupkan, menabung "bulu". Kosakata efek: JURUS.md bagian 2.
const NAMA := "Vermilion Flame"
const WARNA := Color("e2503c")
const SIMPUL := {
	# Cincin 1 sampai 3: langsung terasa dengan Fireball saja
	"api_01": {"n": "Ember Root", "j": "kecil", "at": Vector2i(0, 1), "dari": ["inti"], "maks": 3, "e": [["api_daya", 0.04]],
		"t": "Tiap tingkat, jurus api 4% lebih kuat."},
	"api_02": {"n": "Wide Kindling", "j": "kecil", "at": Vector2i(-2, 2), "dari": ["api_01"], "maks": 2, "e": [["api_luas", 0.05]],
		"t": "Tiap tingkat, ledakan dan sapuan api 5% lebih luas."},
	"api_03": {"n": "Catching Spark", "j": "besar", "at": Vector2i(0, 2), "dari": ["api_01"], "e": [{"saat": "kena", "jika": ["unsur:api"], "maka": ["status", {"nama": "terbakar", "lama": 3.0}], "jeda": 1.0}],
		"t": "Musuh yang kena jurus api ikut terbakar 3 detik. Bisa terjadi tiap 1 detik."},
	"api_04": {"n": "Warm Meridians", "j": "kecil", "at": Vector2i(2, 2), "dari": ["api_01"], "maks": 2, "e": [["pulih_darah", 0.002]],
		"t": "Tiap tingkat, darahmu pulih 0,2% per detik."},
	"api_05": {"n": "Held Breath", "j": "besar", "at": Vector2i(-3, 3), "dari": ["api_02"], "e": [{"saat": "kena", "jika": ["unsur:api", "aku:diam"], "maka": ["ledak", {"daya": 0.6, "r": 32, "unsur": "api"}], "jeda": 2.5}],
		"t": "Kalau kamu berdiri diam saat jurus apimu kena, muncul ledakan kedua sebesar 0,6 kali seranganmu. Bisa terjadi tiap 2,5 detik."},
	"api_06": {"n": "Dry Kindling", "j": "kecil", "at": Vector2i(-1, 3), "dari": ["api_02", "api_03"], "maks": 3, "e": [["terbakar_daya", 0.05]],
		"t": "Tiap tingkat, luka bakar 5% lebih sakit."},
	"api_07": {"n": "Long Wick", "j": "kecil", "at": Vector2i(1, 3), "dari": ["api_03", "api_04"], "maks": 2, "e": [["terbakar_lama", 0.08]],
		"t": "Tiap tingkat, musuh terbakar 8% lebih lama."},
	"api_08": {"n": "Hearthkeeper", "j": "besar", "at": Vector2i(3, 3), "dari": ["api_04"], "e": [{"saat": "bunuh", "jika": ["target:terbakar"], "maka": ["pulih", {"darah": 0.02}], "jeda": 1.0}],
		"t": "Mengalahkan musuh yang sedang terbakar memulihkan 2% darahmu. Bisa terjadi tiap 1 detik."},

	# Cincin 4 dan 5: tiap jalan mendapat penggeraknya, lalu persimpangan pertama
	"api_09": {"n": "Heavy Ember", "j": "kecil", "at": Vector2i(-4, 4), "dari": ["api_05"], "maks": 3, "e": [["krit_daya", 0.05]],
		"t": "Tiap tingkat, pukulan kritis 5% lebih sakit."},
	"api_10": {"n": "Five Suns Core", "j": "besar", "at": Vector2i(-2, 4), "dari": ["api_02", "api_05", "api_06"], "e": [
		{"saat": "rapal", "jika": ["unsur:api"], "maka": ["tumpuk", {"nama": "matahari", "maks": 5, "lama": 12.0}]},
		{"saat": "kena", "jika": ["unsur:api", "tumpuk:matahari:5"], "maka": ["habiskan", {"nama": "matahari", "maka": ["ledak", {"daya": 2.0, "r": 60, "unsur": "api"}]}]}],
		"t": "Tiap merapal jurus api kamu menyimpan 1 matahari selama 12 detik, paling banyak 5. Begitu ada 5, jurus api berikutnya yang kena menghabiskan semuanya jadi ledakan 2 kali seranganmu."},
	"api_11": {"n": "Ash Remembers", "j": "besar", "at": Vector2i(0, 4), "dari": ["api_06", "api_07"], "e": [{"saat": "bunuh", "jika": ["target:terbakar"], "maka": ["ledak", {"daya": 0.8, "r": 34, "unsur": "api"}], "jeda": 0.5}],
		"t": "Musuh yang kalah saat terbakar meledak sebesar 0,8 kali seranganmu dan melukai temannya. Bisa terjadi tiap 0,5 detik."},
	"api_12": {"n": "Vermilion Feather", "j": "besar", "at": Vector2i(2, 4), "dari": ["api_07", "api_08"], "e": [
		{"saat": "hindar_tepat", "maka": ["tumpuk", {"nama": "bulu", "maks": 3, "lama": 25.0}]},
		{"saat": "luka", "jika": ["tumpuk:bulu:3"], "maka": ["habiskan", {"nama": "bulu", "maka": ["pulih", {"darah": 0.08}]}]}],
		"t": "Menghindar tepat waktu memberi 1 bulu phoenix selama 25 detik, paling banyak 3. Kalau kamu terluka saat punya 3 bulu, semuanya terbakar dan memulihkan 8% darahmu."},
	"api_13": {"n": "Ember Skin", "j": "kecil", "at": Vector2i(4, 4), "dari": ["api_08"], "maks": 3, "e": [["tahan", 0.02]],
		"t": "Tiap tingkat, luka yang kamu terima berkurang 2%."},
	"api_14": {"n": "Quiet Furnace", "j": "kecil", "at": Vector2i(-3, 5), "dari": ["api_09", "api_10"], "maks": 2, "e": [["qi", 0.04]],
		"t": "Tiap tingkat, Qi maksimummu bertambah 4%."},
	"api_15": {"n": "Short Fuse", "j": "besar", "at": Vector2i(-1, 5), "dari": ["api_10", "api_11"], "grup": "api_sumbu", "e": [
		["terbakar_lama", -0.3], {"saat": "krit", "jika": ["target:terbakar"], "maka": ["ledak", {"daya": 1.2, "r": 40, "unsur": "api"}], "jeda": 2.5}],
		"t": "Pukulan kritis ke musuh yang terbakar meledakkan apinya sebesar 1,2 kali seranganmu, bisa tiap 2,5 detik. Tapi semua luka bakar padam 30% lebih cepat. Pilih ini atau Endless Wick."},
	"api_16": {"n": "Endless Wick", "j": "besar", "at": Vector2i(1, 5), "dari": ["api_11", "api_12"], "grup": "api_sumbu", "e": [
		["terbakar_lama", 0.4], ["terbakar_daya", 0.12], ["krit_daya", -0.15]],
		"t": "Musuh terbakar 40% lebih lama dan 12% lebih sakit, tapi pukulan kritismu 15% lebih lemah. Pilih ini atau Short Fuse."},
	"api_17": {"n": "Open Hearth", "j": "kecil", "at": Vector2i(3, 5), "dari": ["api_12", "api_13"], "maks": 3, "e": [["darah", 0.03]],
		"t": "Tiap tingkat, darah maksimummu bertambah 3%."},

	# Cincin 6 sampai 8: jurus baru dan simpul yang memakainya
	"api_18": {"n": "Swollen Sun", "j": "besar", "at": Vector2i(-4, 6), "dari": ["api_09", "api_14"], "e": [
		["bentuk", "api", {"luas": 0.3}], ["api_daya", 0.18], ["api_jeda", -0.12]],
		"t": "Ledakan Fireball 30% lebih luas dan semua jurus api 18% lebih kuat, tapi jedanya 12% lebih lama. Jangan sampai meleset."},
	"api_19": {"n": "Falling Sun Seal", "j": "jurus", "jurus": "api_a", "at": Vector2i(-2, 6), "dari": ["api_10", "api_14", "api_15"], "e": [["jurus", "api_a"]],
		"t": "Jurus baru: Falling Sun Seal. Tandai tanah, lalu matahari kecil jatuh tepat di sana."},
	"api_20": {"n": "Neighbor's Roof", "j": "besar", "at": Vector2i(0, 6), "dari": ["api_11", "api_15", "api_16"], "e": [{"saat": "status:terbakar", "jika": ["dekat:3"], "maka": ["sebar", {"status": "terbakar", "r": 52}], "jeda": 4.0}],
		"t": "Kalau ada 3 musuh atau lebih di dekatmu, musuh yang baru terbakar menularkan apinya ke sekitarnya. Bisa terjadi tiap 4 detik."},
	"api_21": {"n": "Nirvana Robe", "j": "jurus", "jurus": "api_c", "at": Vector2i(2, 6), "dari": ["api_12", "api_16", "api_17"], "e": [["jurus", "api_c"]],
		"t": "Jurus baru: Nirvana Robe. Jubah api yang menahan luka, lalu mekar dan memulihkan darahmu."},
	"api_22": {"n": "Blood Is Oil", "j": "besar", "at": Vector2i(4, 6), "dari": ["api_13", "api_17"], "e": [{"saat": "rapal", "jika": ["unsur:api", "aku:penuh"], "maka": ["tukar", {"darah": 0.03, "qi": 0.06}], "jeda": 3.0}],
		"t": "Merapal jurus api saat darahmu penuh menukar 3% darah jadi 6% Qi. Bisa terjadi tiap 3 detik."},
	"api_23": {"n": "White Core", "j": "kecil", "at": Vector2i(-3, 7), "dari": ["api_18", "api_19"], "maks": 3, "e": [["krit", 0.02]],
		"t": "Tiap tingkat, peluang pukulan kritis bertambah 2%."},
	"api_24": {"n": "Hundred Li Wildfire", "j": "jurus", "jurus": "api_b", "at": Vector2i(-1, 7), "dari": ["api_19", "api_20"], "e": [["jurus", "api_b"]],
		"t": "Jurus baru: Hundred Li Wildfire. Lidah api melompat dari satu musuh ke musuh lain dan membakar semuanya."},
	"api_25": {"n": "Oil on the Market Road", "j": "kecil", "at": Vector2i(1, 7), "dari": ["api_20", "api_21"], "maks": 3, "e": [["ke_banyak", 0.04]],
		"t": "Tiap tingkat, seranganmu 4% lebih sakit saat dikerumuni 4 musuh atau lebih."},
	"api_26": {"n": "Nest of Cinders", "j": "besar", "at": Vector2i(3, 7), "dari": ["api_21", "api_22"], "e": [{"saat": "rapal:api_c", "maka": ["panggil", {"jenis": "burung api", "lama": 7.0, "daya": 0.35}], "jeda": 10.0}],
		"t": "Memakai Nirvana Robe menetaskan burung api yang ikut bertarung 7 detik, tiap serangannya 0,35 kali seranganmu. Bisa terjadi tiap 10 detik."},
	"api_27": {"n": "Dance Around the Sun", "j": "besar", "at": Vector2i(-4, 8), "dari": ["api_18", "api_23"], "e": [
		{"saat": "hindar_tepat", "maka": ["tumpuk", {"nama": "matahari", "maks": 5, "lama": 12.0}], "jeda": 1.0}, ["hindar_jauh", 0.08]],
		"t": "Menghindar tepat waktu juga memberi 1 matahari selama 12 detik, paling banyak 5, bisa tiap 1 detik. Hindaranmu 8% lebih jauh."},
	"api_28": {"n": "Sunward Fall", "j": "besar", "at": Vector2i(-2, 8), "dari": ["api_19", "api_23", "api_24"], "e": [{"saat": "rapal:api_a", "maka": ["tarik", {"r": 76, "daya": 1.0}]}],
		"t": "Begitu Falling Sun Seal dipasang, musuh di sekitarnya terseret ke tengah tanda sebelum mataharinya jatuh."},
	"api_29": {"n": "Down to the Wick", "j": "besar", "at": Vector2i(0, 8), "dari": ["api_20", "api_24", "api_25"], "e": [{"saat": "kena", "jika": ["target:terbakar", "target:sekarat"], "maka": ["eksekusi", {"batas": 0.1}], "jeda": 1.0}],
		"t": "Memukul musuh terbakar yang darahnya tinggal 10% langsung mengalahkannya. Tidak berlaku untuk bos. Bisa terjadi tiap 1 detik."},
	"api_30": {"n": "Borrowed Warmth", "j": "besar", "at": Vector2i(2, 8), "dari": ["api_21", "api_25", "api_26"], "e": [{"saat": "status:terbakar", "maka": ["pulih", {"darah": 0.01}], "jeda": 1.5}],
		"t": "Tiap ada musuh yang baru terbakar, darahmu pulih 1%. Bisa terjadi tiap 1,5 detik, jadi cari terus musuh yang belum menyala."},
	"api_31": {"n": "Phoenix Marrow", "j": "kecil", "at": Vector2i(4, 8), "dari": ["api_22", "api_26"], "maks": 3, "e": [["pulih_qi", 0.04]],
		"t": "Tiap tingkat, Qi pulih 4% lebih cepat."},

	# Cincin 9 sampai 11: persimpangan kedua dan penguat jurus
	"api_32": {"n": "Tempered Patience", "j": "kecil", "at": Vector2i(-3, 9), "dari": ["api_27", "api_28"], "maks": 3, "e": [["ke_penuh", 0.05]],
		"t": "Tiap tingkat, seranganmu 5% lebih sakit ke musuh yang darahnya masih di atas 80%."},
	"api_33": {"n": "Burning Lens", "j": "besar", "at": Vector2i(-1, 9), "dari": ["api_28", "api_29"], "grup": "api_bara", "e": [
		["bentuk", "api", {"kejar": 1}], ["ke_sendiri", 0.12], ["api_luas", -0.15]],
		"t": "Fireball mengejar sasarannya dan seranganmu 12% lebih sakit ke musuh yang sendirian, tapi semua jurus api 15% lebih sempit. Pilih ini atau Scattered Coals."},
	"api_34": {"n": "Scattered Coals", "j": "besar", "at": Vector2i(1, 9), "dari": ["api_29", "api_30"], "grup": "api_bara", "e": [
		["bentuk", "api", {"pecah": 3}], ["ke_sendiri", -0.08]],
		"t": "Fireball pecah jadi 3 bara kecil sesudah meledak, tapi seranganmu 8% lebih lemah ke musuh yang sendirian. Pilih ini atau Burning Lens."},
	"api_35": {"n": "Shared Hearth", "j": "besar", "at": Vector2i(3, 9), "dari": ["api_30", "api_31"], "e": [
		{"saat": "rapal:api_c", "maka": ["kuat", {"kunci": "pendamping_daya", "nilai": 0.2, "lama": 8.0}]},
		{"saat": "rapal:api_c", "maka": ["kuat", {"kunci": "murid_daya", "nilai": 0.2, "lama": 8.0}]}],
		"t": "Memakai Nirvana Robe juga menghangatkan kawanmu: pendamping dan murid 20% lebih kuat selama 8 detik."},
	"api_36": {"n": "Eye of Noon", "j": "kecil", "at": Vector2i(-4, 10), "dari": ["api_27", "api_32"], "maks": 3, "e": [["ke_bos", 0.03]],
		"t": "Tiap tingkat, seranganmu 3% lebih sakit ke bos."},
	"api_37": {"n": "Second Dawn", "j": "besar", "at": Vector2i(-2, 10), "dari": ["api_32", "api_33"], "e": [{"saat": "krit", "jika": ["unsur:api"], "maka": ["kurangi_jeda", {"jurus": "api_a", "detik": 1.0}], "jeda": 1.0}],
		"t": "Tiap jurus api kena kritis, jeda Falling Sun Seal berkurang 1 detik. Bisa terjadi tiap 1 detik."},
	"api_38": {"n": "Grassfire Road", "j": "besar", "at": Vector2i(0, 10), "dari": ["api_29", "api_33", "api_34"], "e": [
		{"saat": "hindar", "maka": ["medan", {"unsur": "api", "r": 26, "lama": 3.0, "daya": 0.25}], "jeda": 2.0}, ["bentuk", "api_b", {"jejak": "api"}]],
		"t": "Menghindar meninggalkan api di tanah selama 3 detik, lukanya 0,25 kali seranganmu per detik, bisa tiap 2 detik. Hundred Li Wildfire juga meninggalkan jejak api."},
	"api_39": {"n": "Throat Full of Smoke", "j": "besar", "at": Vector2i(2, 10), "dari": ["api_30", "api_34", "api_35"], "e": [{"saat": "tebas3", "jika": ["target:terbakar"], "maka": ["status", {"nama": "bungkam", "lama": 2.0}], "jeda": 6.0}],
		"t": "Pukulan penutup ke musuh yang terbakar membuatnya tersedak asap dan tidak bisa memakai jurus 2 detik. Bisa terjadi tiap 6 detik."},
	"api_40": {"n": "Warm Ash Bed", "j": "kecil", "at": Vector2i(4, 10), "dari": ["api_31", "api_35"], "maks": 2, "e": [["serap", 0.005]],
		"t": "Tiap tingkat, 0,5% dari luka yang kamu buat kembali jadi darahmu."},
	"api_41": {"n": "First Light", "j": "besar", "at": Vector2i(-3, 11), "dari": ["api_36", "api_37"], "e": [{"saat": "mulai", "maka": ["kuat", {"kunci": "api_daya", "nilai": 0.35, "lama": 5.0}], "jeda": 20.0}],
		"t": "Selama 5 detik pertama pertarungan, jurus api 35% lebih kuat. Bisa terjadi tiap 20 detik, jadi buka dengan jurus terbesarmu."},
	"api_42": {"n": "Charcoal Heart", "j": "kecil", "at": Vector2i(-1, 11), "dari": ["api_37", "api_38"], "maks": 2, "e": [["terbakar_daya", 0.04], ["api_daya", 0.02]],
		"t": "Tiap tingkat, luka bakar 4% lebih sakit dan jurus api 2% lebih kuat."},
	"api_43": {"n": "Thrifty Flame", "j": "kecil", "at": Vector2i(1, 11), "dari": ["api_38", "api_39"], "maks": 3, "e": [["api_ongkos", 0.04]],
		"t": "Tiap tingkat, jurus api memakai 4% lebih sedikit Qi."},
	"api_44": {"n": "Cornered Phoenix", "j": "besar", "at": Vector2i(3, 11), "dari": ["api_39", "api_40"], "e": [
		{"saat": "sekarat", "maka": ["dorong", {"r": 70, "daya": 1.5}], "jeda": 40.0},
		{"saat": "sekarat", "maka": ["perisai", {"bagian": 0.15, "lama": 6.0}], "jeda": 40.0}],
		"t": "Saat darahmu turun di bawah 30%, semua musuh di dekatmu terpental dan kamu dapat perisai sebesar 15% darah selama 6 detik. Bisa terjadi tiap 40 detik."},

	# Cincin 12 dan 13: rangkaian puncak, juga sambungan ke angin dan air
	"api_45": {"n": "Molten Armor", "j": "besar", "at": Vector2i(-4, 12), "dari": ["api_36", "api_41"], "e": [{"saat": "kena", "jika": ["jurus:api_a"], "maka": ["status", {"nama": "rapuh", "lama": 4.0}]}],
		"t": "Musuh yang tertimpa Falling Sun Seal jadi rapuh 4 detik, jadi luka apa pun sesudahnya lebih besar."},
	"api_46": {"n": "The Archer Missed One", "j": "besar", "at": Vector2i(-2, 12), "dari": ["api_37", "api_41", "api_42"], "e": [{"saat": "rapal:api_a", "jika": ["tumpuk:matahari:4"], "maka": ["habiskan", {"nama": "matahari", "maka": ["rapal", {"jurus": "api_a", "daya": 0.6}]}], "jeda": 6.0}],
		"t": "Memakai Falling Sun Seal saat punya 4 matahari atau lebih menghabiskan semuanya, lalu matahari kedua ikut jatuh dengan kekuatan 0,6 kali. Bisa terjadi tiap 6 detik."},
	"api_47": {"n": "Hungry Smoke", "j": "besar", "at": Vector2i(0, 12), "dari": ["api_38", "api_42", "api_43"], "e": [
		{"saat": "bunuh", "jika": ["target:terbakar"], "maka": ["tumpuk", {"nama": "asap", "maks": 4, "lama": 15.0}]},
		{"saat": "rapal:api_b", "jika": ["tumpuk:asap:4"], "maka": ["habiskan", {"nama": "asap", "maka": ["medan", {"unsur": "api", "r": 84, "lama": 6.0, "daya": 0.4}]}]}],
		"t": "Tiap musuh terbakar yang kalah memberi 1 asap selama 15 detik, paling banyak 4. Memakai Hundred Li Wildfire saat ada 4 asap membuat lautan api selama 6 detik, lukanya 0,4 kali seranganmu per detik."},
	"api_48": {"n": "Feathers Take Wing", "j": "besar", "at": Vector2i(2, 12), "dari": ["api_39", "api_43", "api_44"], "e": [{"saat": "rapal:api", "jika": ["tumpuk:bulu:2"], "maka": ["habiskan", {"nama": "bulu", "maka": ["peluru", {"jenis": "fireball", "jumlah": 4, "daya": 0.5, "kejar": 1}]}]}],
		"t": "Memakai Fireball saat punya 2 bulu phoenix atau lebih menghabiskan semuanya jadi 4 bola api pengejar, masing-masing 0,5 kali seranganmu. Tahan Fireball kalau bulunya mau kamu simpan untuk memulihkan darah."},
	"api_49": {"n": "Unburnt Robe", "j": "kecil", "at": Vector2i(4, 12), "dari": ["api_40", "api_44"], "maks": 2, "e": [["api_tahan", 0.05], ["tahan", 0.01]],
		"t": "Tiap tingkat, luka dari api berkurang 5% dan luka apa pun berkurang 1%."},
	"api_50": {"n": "Breath Before Dawn", "j": "kecil", "at": Vector2i(-3, 13), "dari": ["api_45", "api_46"], "maks": 3, "e": [["api_jeda", 0.03]],
		"t": "Tiap tingkat, jeda jurus api 3% lebih singkat."},
	"api_51": {"n": "Bellows of Heaven", "j": "besar", "at": Vector2i(-1, 13), "dari": ["api_46", "api_47"], "e": [{"saat": "kena", "jika": ["unsur:angin", "target:terbakar"], "maka": ["ledak", {"daya": 1.0, "r": 48, "unsur": "api"}], "jeda": 2.0}],
		"t": "Jurus angin yang mengenai musuh terbakar meniup apinya jadi ledakan 1 kali seranganmu. Bisa terjadi tiap 2 detik."},
	"api_52": {"n": "Boiling Rain", "j": "besar", "at": Vector2i(1, 13), "dari": ["api_47", "api_48"], "e": [{"saat": "kena", "jika": ["unsur:api", "target:basah"], "maka": ["status", {"nama": "pusing", "lama": 1.0}], "jeda": 5.0}],
		"t": "Jurus api yang mengenai musuh basah meledakkan uap panas dan membuatnya pusing 1 detik. Bisa terjadi tiap 5 detik."},
	"api_53": {"n": "Light as Ash", "j": "kecil", "at": Vector2i(3, 13), "dari": ["api_48", "api_49"], "maks": 2, "e": [["hindar_jeda", 0.05]],
		"t": "Tiap tingkat, kamu bisa menghindar lagi 5% lebih cepat."},

	# Cincin 14: hanya satu yang boleh dimiliki
	"api_54": {"n": "Dao of the Last Sun", "j": "dao", "at": Vector2i(-2, 14), "dari": ["api_50", "api_51"], "grup": "api_dao", "e": [
		["api_daya", 0.3], ["api_jeda", -0.25], ["api_ongkos", -0.25],
		{"saat": "kena", "jika": ["jurus:api_a", "qi_atas:0.6"], "maka": ["ledak", {"daya": 3.0, "r": 100, "unsur": "api"}], "jeda": 8.0}],
		"t": "Jurus api 30% lebih kuat. Falling Sun Seal yang kena saat Qi kamu di atas 60% meledak lagi sebesar 3 kali seranganmu, bisa tiap 8 detik. Bayarannya, semua jurus api butuh 25% lebih banyak Qi dan jedanya 25% lebih lama."},
	"api_55": {"n": "Dao of the Endless Field", "j": "dao", "at": Vector2i(0, 14), "dari": ["api_51", "api_52"], "grup": "api_dao", "e": [
		["terbakar_lama", 1.0], ["terbakar_daya", 0.4], ["api_daya", -0.2], ["darah", -0.12],
		{"saat": "kena", "jika": ["target:terbakar"], "maka": ["sebar", {"status": "terbakar", "r": 90}], "jeda": 3.0}],
		"t": "Musuh terbakar 100% lebih lama dan 40% lebih sakit, dan memukul musuh yang terbakar menularkan apinya ke sekitarnya, bisa tiap 3 detik. Bayarannya, pukulan langsung jurus api 20% lebih lemah dan darah maksimummu berkurang 12%."},
	"api_56": {"n": "Dao of Vermilion Rebirth", "j": "dao", "at": Vector2i(2, 14), "dari": ["api_52", "api_53"], "grup": "api_dao", "e": [
		{"saat": "sekarat", "maka": ["pulih", {"darah": 0.35}], "jeda": 60.0},
		{"saat": "sekarat", "maka": ["kebal", {"lama": 2.0}], "jeda": 60.0},
		{"saat": "sekarat", "maka": ["kuat", {"kunci": "api_daya", "nilai": 0.4, "lama": 12.0}], "jeda": 60.0},
		["larang", "pil"], ["darah", -0.1]],
		"t": "Saat darahmu turun di bawah 30%, kamu lahir kembali: darah pulih 35%, kebal 2 detik, dan jurus api 40% lebih kuat selama 12 detik. Bisa terjadi tiap 60 detik. Bayarannya, kamu tidak bisa minum pil dan darah maksimummu berkurang 10%."},
}
