extends RefCounted
## Benua Nine Provinces: 9 x 7 daerah, tiap daerah satu peta 256x256 petak. id = "w<x><y>", x ke timur, y ke selatan.
## Kolom: nama, provinsi, tingkat 1..9, pemilik awal ("" = tak bertuan), situs, hasil bumi (barang: bobot), judul.
## Situs: ibukota | kota | pelabuhan | desa | benteng | markas:<faksi> | tambang | kuil | reruntuhan | rumah (tempat sekte pemain).
const LEBAR := 9
const TINGGI := 7
const RUMAH := "w63"
const PELABUHAN := "w83"
const TK_LV: Array[int] = [0, 22, 27, 33, 40, 47, 54, 61, 68, 75]      # tingkat musuh dasar tiap tingkat daerah
## Daerah yang didatangi cerita jauh sebelum pemain setingkat: selama bab itu siluman liarnya ditahan di tingkat ini, kalau tidak satu gigitan saja mematikan.
const LV_CERITA := {
	"w33": ["misi:ke_zhaojing & sebelum:lebih_kuat", 35.0], "w43": ["misi:ke_zhaojing & sebelum:lebih_kuat", 34.0],      # w43 = satu-satunya jalan ke sana
	"w16": ["misi:jejak_teratai & sebelum:gelap_terang", 52.0], "w36": ["misi:jejak_teratai & sebelum:gelap_terang", 52.0], "w06": ["misi:jejak_teratai & sebelum:gelap_terang", 53.0],
	"w11": ["misi:beranda & sebelum:lebih_kuat", 42.0],      # kota Iron Heart, bahan pil yang diminta bab 14
	"w46": ["misi:tiga_panji & sebelum:sesudah_perang", 58.0],
	"w31": ["misi:malam_demam & sebelum:lebih_kuat", 40.0], "w41": ["misi:malam_demam & sebelum:lebih_kuat", 40.0],      # misinya sendiri menawarkan pasar kota w31; w41 jalannya
}
## bioma = tema gambar dan cara medan dibentuk; khas = bahan khusus provinsi untuk pil ranah tinggi
const PROVINSI := {
	"gunung": {"nama": "Iron Spine", "bioma": "gunung", "khas": "inti_besi"},
	"salju": {"nama": "Frostcrown", "bioma": "salju", "khas": "sumsum_es"},
	"bintang": {"nama": "Stargaze Highlands", "bioma": "bintang", "khas": "debu_bintang"},
	"pasir": {"nama": "Drifting Sands", "bioma": "pasir", "khas": "tulang_gurun"},
	"pusat": {"nama": "Imperial Heartland", "bioma": "padang", "khas": "tinta_naga"},
	"awan": {"nama": "Cloudrest", "bioma": "awan", "khas": "embun_awan"},
	"rimba": {"nama": "Thousand Beast Wilds", "bioma": "rimba", "khas": "taring_purba"},
	"api": {"nama": "Crimson Basin", "bioma": "api", "khas": "bara_matahari"},
	"sungai": {"nama": "Jade River", "bioma": "bambu", "khas": "akar_giok"},
}
const W := {
	"w00": ["Hollow Anvil Ridge", "gunung", 5, "", ["tambang", "desa"], {"ore": 5, "batu": 4}, "Gunung yang berdentang sendiri tiap tengah malam"],
	"w10": ["Ironspine Summit", "gunung", 5, "iron", ["markas:iron"], {"ore": 6, "batu": 3}, "Rumah para penempa yang tidak percaya pada pil"],
	"w20": ["Greywind Pass", "gunung", 4, "", ["benteng", "desa"], {"batu": 5, "kulit": 2}, "Satu-satunya jalan yang tidak pernah sepi angin"],
	"w30": ["Whitebone Glacier", "salju", 6, "", ["reruntuhan"], {"garam": 3, "batu": 3}, "Es yang menyimpan jejak kaki raksasa"],
	"w40": ["Frost Feather Peak", "salju", 6, "frost", ["markas:frost"], {"mutiara": 1, "herb": 3}, "Istana yang melarang siapa pun berbicara keras"],
	"w50": ["Silent Snowfield", "salju", 5, "", ["kuil", "desa"], {"kulit": 4, "daging": 3}, "Padang putih tempat gema tidak pernah kembali"],
	"w60": ["Northlight Cape", "salju", 5, "frost", ["desa"], {"ikan": 5, "garam": 4}, "Tanjung dengan cahaya hijau di langit malam"],
	"w70": ["Falling Star Crater", "bintang", 5, "", ["reruntuhan", "tambang"], {"ore": 4, "giok": 3}, "Lubang bekas bintang yang salah alamat"],
	"w80": ["Edge-of-Sky Cliffs", "bintang", 5, "star", ["kuil"], {"herb": 4, "batu": 2}, "Tebing tempat orang belajar takut ketinggian"],
	"w01": ["Copper Vein Vale", "gunung", 5, "iron", ["tambang", "desa"], {"ore": 6, "kayu": 2}, "Lembah merah tembaga dengan sungai keruh"],
	"w11": ["Hammerfall City", "gunung", 5, "iron", ["kota"], {"ore": 3, "arak": 3}, "Kota yang jam bangunnya adalah bunyi palu"],
	"w21": ["Stonefrog Hollow", "gunung", 4, "stonefrog", ["markas:stonefrog"], {"batu": 5, "herb": 2}, "Lembah kodok batu dan sekte yang sangat sabar"],
	"w31": ["Pinefrost City", "salju", 5, "frost", ["kota"], {"kulit": 4, "kayu": 4}, "Kota pinus dengan atap yang selalu putih"],
	"w41": ["Mirror Ice Lake", "salju", 5, "", ["desa", "kuil"], {"ikan": 6, "lotus": 2}, "Danau beku yang memantulkan wajah orang lain"],
	"w51": ["Wolfmoon Tundra", "salju", 4, "", ["desa"], {"kulit": 5, "daging": 4}, "Tempat serigala melolong bergiliran"],
	"w61": ["Star Gazer Terrace", "bintang", 4, "star", ["markas:star"], {"kertas": 3, "tinta": 3}, "Teras batu tempat nasib dihitung dengan sempoa"],
	"w71": ["Constellation City", "bintang", 4, "star", ["kota"], {"kertas": 4, "tinta": 4}, "Kota yang jalannya mengikuti rasi bintang"],
	"w81": ["Moonwell Coast", "bintang", 4, "", ["desa"], {"ikan": 5, "mutiara": 2}, "Pantai dengan sumur berisi bulan"],
	"w02": ["Sunken Caravan Dunes", "pasir", 6, "", ["reruntuhan"], {"garam": 4, "keramik": 2}, "Bukit pasir yang menelan satu kafilah setahun"],
	"w12": ["Rustwater Gorge", "gunung", 4, "", ["tambang"], {"ore": 5, "garam": 2}, "Jurang berair karat tempat baja lama dibuang"],
	"w22": ["Northern Imperial Granary", "pusat", 4, "zhao", ["desa", "benteng"], {"beras": 8, "arak": 2}, "Lumbung yang memberi makan separuh benua"],
	"w32": ["Thunder Drum Mountain", "pusat", 4, "thunder", ["markas:thunder"], {"kayu": 4, "teh": 3}, "Biara yang membangunkan guntur tiap subuh"],
	"w42": ["Jade Gate Fortress", "pusat", 4, "zhao", ["benteng"], {"beras": 3, "ore": 3}, "Gerbang yang belum pernah jatuh, katanya"],
	"w52": ["Quiet Comet Plateau", "bintang", 3, "", ["desa", "kuil"], {"teh": 4, "herb": 4}, "Dataran tinggi yang paling dekat dengan komet"],
	"w62": ["Nine Crane Marsh", "bintang", 2, "ninecrane", ["markas:ninecrane"], {"lotus": 4, "ikan": 3}, "Rawa bangau dan sekte kecil yang terlalu ramah"],
	"w72": ["Red Kite Hills", "awan", 2, "redkite", ["markas:redkite"], {"kayu": 4, "herb": 3}, "Bukit layang-layang merah, sekte paling berisik"],
	"w82": ["Fogbell Coast", "awan", 1, "", ["desa"], {"ikan": 5, "garam": 4}, "Pantai kabut dengan lonceng penunjuk jalan"],
	"w03": ["Brotherhood's Den", "pasir", 6, "sand", ["markas:sand"], {"garam": 3, "kulit": 3}, "Sarang bandit yang punya aturan tata krama"],
	"w13": ["Oasis of Thousand Tents", "pasir", 6, "sand", ["kota"], {"garam": 4, "keramik": 4}, "Kota tenda yang pindah kalau bosan"],
	"w23": ["Golden Canal", "pusat", 4, "zhao", ["desa"], {"beras": 6, "sutra": 3}, "Terusan emas tempat semua barang lewat"],
	"w33": ["Zhaojing", "pusat", 5, "zhao", ["ibukota", "markas:zhao"], {"sutra": 4, "keramik": 4}, "Ibu kota Great Zhao, kota yang tidak pernah gelap"],
	"w43": ["Ledger City", "pusat", 4, "ledger", ["kota", "markas:ledger"], {"kertas": 3, "sutra": 3}, "Kota tempat semua hal punya harga, termasuk diam"],
	"w53": ["Willow Bridge", "awan", 2, "willow", ["markas:willow", "desa"], {"beras": 4, "teh": 3}, "Jembatan dedalu dan sekte yang menagih tol"],
	"w63": ["Cloudrest Peak", "awan", 1, "", ["rumah"], {"embun_awan": 1, "herb": 3, "kayu": 3}, "Puncak tempat awan duduk beristirahat"],
	"w73": ["Dewmarket City", "awan", 1, "", ["kota"], {"beras": 4, "herb": 4}, "Kota dagang kecil yang mimpinya besar"],
	"w83": ["Nine Veins Port", "awan", 1, "", ["pelabuhan"], {"ikan": 6, "garam": 4}, "Pelabuhan pertama di seberang badai"],
	"w04": ["Glass Desert", "pasir", 6, "", ["reruntuhan"], {"keramik": 4, "giok": 2}, "Pasir yang meleleh jadi kaca oleh perang lama"],
	"w14": ["Buried King Valley", "pasir", 6, "", ["reruntuhan", "kuil"], {"giok": 4, "garam": 2}, "Lembah raja yang tidak mau dikubur"],
	"w24": ["Vine Wall Frontier", "rimba", 6, "zhao", ["benteng"], {"kayu": 6, "herb": 3}, "Tembok terakhir kekaisaran sebelum rimba"],
	"w34": ["Imperial Hunting Grounds", "pusat", 5, "zhao", ["desa"], {"daging": 6, "kulit": 4}, "Hutan yang rusanya lebih kaya dari petaninya"],
	"w44": ["Cinder Gate", "api", 5, "crow", ["benteng"], {"flame": 4, "batu": 3}, "Gerbang abu di tepi cekungan merah"],
	"w54": ["Crimson Furnace Valley", "api", 5, "crimson", ["markas:crimson"], {"flame": 6, "ore": 2}, "Lembah seribu tungku, semuanya menyala"],
	"w64": ["Azure Sword Ridge", "sungai", 3, "azure", ["markas:azure"], {"teh": 4, "ore": 2}, "Punggung bukit yang bentuknya ditebas orang"],
	"w74": ["Jade River Delta", "sungai", 2, "", ["desa"], {"beras": 7, "ikan": 4}, "Muara hijau yang memberi makan siapa saja"],
	"w84": ["Black Reed Fen", "awan", 2, "blackreed", ["markas:blackreed"], {"kertas": 3, "ikan": 3}, "Rawa alang-alang hitam dan sekte penyelundup"],
	"w05": ["Salt Bone Flats", "pasir", 6, "sand", ["tambang"], {"garam": 8}, "Dataran garam di atas tulang laut lama"],
	"w15": ["Camel Bell Road", "pasir", 6, "", ["desa"], {"keramik": 3, "kulit": 3}, "Jalan yang ditandai bunyi lonceng unta"],
	"w25": ["Thousand Beast Ridge", "rimba", 7, "beast", ["markas:beast"], {"daging": 5, "kulit": 6}, "Tempat manusia yang minta izin pada harimau"],
	"w35": ["Howling Canopy", "rimba", 7, "", ["desa"], {"kayu": 7, "herb": 5}, "Hutan yang dahannya lebih ramai dari tanahnya"],
	"w45": ["Ashfall City", "api", 6, "crow", ["kota"], {"flame": 4, "keramik": 4}, "Kota yang payungnya untuk menahan abu"],
	"w55": ["Sunforge Plateau", "api", 7, "crow", ["tambang"], {"ore": 5, "flame": 4}, "Dataran tempat matahari terasa sepuluh"],
	"w65": ["Lotus Mirror Lake", "sungai", 3, "lotus", ["markas:lotus"], {"lotus": 7, "teh": 2}, "Danau teratai dan biara yang menolak bayaran"],
	"w75": ["Bamboo Rain City", "sungai", 3, "azure", ["kota"], {"sutra": 5, "teh": 5}, "Kota sutra di bawah hujan daun bambu"],
	"w85": ["Pearl Diver Shoals", "sungai", 3, "", ["desa"], {"mutiara": 5, "ikan": 5}, "Karang penyelam yang bisa menahan napas satu jam"],
	"w06": ["Nether Moon Abyss", "rimba", 9, "nether", ["markas:nether"], {"tinta": 3, "herb": 2}, "Jurang tempat bulan terbit dari bawah"],
	"w16": ["Bone Orchard", "rimba", 8, "nether", ["kuil"], {"herb": 5, "kulit": 2}, "Kebun yang buahnya tidak boleh dimakan"],
	"w26": ["Mistroot City", "rimba", 8, "beast", ["kota"], {"herb": 6, "daging": 4}, "Kota di atas akar pohon yang masih tumbuh"],
	"w36": ["Drowned Temple", "rimba", 8, "", ["reruntuhan", "kuil"], {"lotus": 4, "giok": 3}, "Kuil yang doanya masih terdengar dari dalam air"],
	"w46": ["Golden Crow Summit", "api", 8, "crow", ["markas:crow"], {"flame": 6, "giok": 3}, "Puncak yang mengaku tempat matahari tidur"],
	"w56": ["Obsidian Fields", "api", 7, "", ["reruntuhan", "tambang"], {"ore": 5, "giok": 3}, "Ladang kaca hitam yang tajam"],
	"w66": ["Boiling Sea Cliffs", "api", 6, "crimson", ["desa"], {"garam": 5, "ikan": 3}, "Tebing dengan laut yang sudah matang"],
	"w76": ["Emerald Terraces", "sungai", 3, "", ["desa", "kuil"], {"teh": 7, "beras": 5}, "Seribu undakan hijau buatan kakek siapa entah"],
	"w86": ["Mudlotus Estuary", "sungai", 2, "mudlotus", ["markas:mudlotus"], {"lotus": 5, "ikan": 4}, "Muara lumpur dan sekte yang tidak peduli penampilan"],
}

## Kota di pulau lama: tingkat 1, berpasar sebelum benua terbuka, dan dari benua dihitung lewat Nine Veins Port. Bukan daerah, jadi ada() tetap salah.
const PULAU := {"lentera": "Thousand Lantern Harbor", "kabut": "Misty Valley", "pasir": "Dragonbone Desert"}

static func ada(id: String) -> bool: return W.has(id)
static func sel(id: String) -> Vector2i: return sel(PELABUHAN) if PULAU.has(id) else Vector2i(int(id[1]), int(id[2]))
static func di(v: Vector2i) -> String:
	return "w%d%d" % [v.x, v.y] if v.x >= 0 and v.y >= 0 and v.x < LEBAR and v.y < TINGGI else ""
static func nama(id: String) -> String: return PULAU[id] if PULAU.has(id) else W[id][0]
static func provinsi(id: String) -> String: return "awan" if PULAU.has(id) else W[id][1]
static func tingkat(id: String) -> int: return 1 if PULAU.has(id) else W[id][2]
static func bioma(id: String) -> String: return PROVINSI[W[id][1]].bioma
static func situs(id: String) -> Array: return W[id][4]
static func hasil(id: String) -> Dictionary: return W[id][5]
static func punya(id: String, jenis: String) -> bool: return W.has(id) and W[id][4].any(func(s: String) -> bool: return s == jenis or s.begins_with(jenis + ":"))
static func kota(id: String) -> bool: return PULAU.has(id) or punya(id, "kota") or punya(id, "ibukota") or punya(id, "pelabuhan")
static func markas(faksi: String) -> String:
	for id: String in W: if "markas:" + faksi in W[id][4]: return id
	return ""
static func tetangga(id: String) -> Array[String]:
	var out: Array[String] = []
	for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var t := di(sel(id) + d)
		if t != "": out.append(t)
	return out
static func jarak(a: String, b: String) -> int:
	var d := (sel(a) - sel(b)).abs()
	return d.x + d.y

## INFO peta (KONTRAK.md "Banyak peta") untuk tiap daerah, supaya mesin peta lama memakainya apa adanya.
static func info() -> Dictionary:
	var out := {}
	for id: String in W:
		out[id] = {"nama": W[id][0], "judul": W[id][6], "buka": "benua", "di_peta": Vector2.ZERO, "gen": "res://world/gen_benua.gd", "tema": bioma(id), "benua": true,
			"lv": [["", float(TK_LV[W[id][2]]), 5.0]] + ([LV_CERITA[id] + [5.0]] if LV_CERITA.has(id) else []), "bangun": "Orang-orang menemukanmu dan membawamu ke tempat aman"}
	return out
