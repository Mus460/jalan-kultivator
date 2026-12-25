extends Node
## Data dunia bersama. Generator mengisi, simulasi mengubah, render membaca.
const N := 256
const T := 16
enum G { SAND, GRASS, FOREST, SNOW, STONE, ASH, PATH, SEABED, BURNT, BRIDGE, LAVA, BAMBOO }
enum O { NONE, OAK, PINE, BAMBOO, SNOWPINE, DEADTREE, ROCK, HERB, LOTUS, FLAMEFLOWER, ORE, LANTERN, CRYSTAL, PEACH, PUING }
const TREES := [O.OAK, O.PINE, O.BAMBOO, O.SNOWPINE, O.DEADTREE, O.PEACH]
const HARVEST := { O.HERB: "herb", O.LOTUS: "lotus", O.FLAMEFLOWER: "flame", O.ORE: "ore" }
const SHALLOW := 0.10   # di atas ini terlihat sebagai air
const DEEP := 0.70      # di atas ini berenang

var seed_value := 1
var height := PackedFloat32Array()      # meter
var water := PackedFloat32Array()       # kedalaman sekarang, meter
var base_water := PackedFloat32Array()  # kedalaman normal (laut, sungai, danau)
var flow_x := PackedFloat32Array()      # arus, piksel/detik
var flow_y := PackedFloat32Array()
var ground := PackedByteArray()         # G
var ground0 := PackedByteArray()        # tanah asli, untuk pulih setelah terbakar
var cliff := PackedByteArray()          # 1 = tebing tak bisa dilewati
var obj := PackedByteArray()            # O
var solid := PackedByteArray()          # 1 = tapak bangunan
var burn := PackedFloat32Array()        # sisa detik api, 0 = tidak terbakar
var ice := PackedFloat32Array()         # sisa detik es
var wall := PackedFloat32Array()        # sisa detik dinding bumi
var buildings: Array[Dictionary] = []   # {art:String, pos:Vector2 (tengah bawah, px)}; bangunan sekte: + no, tapak; puing di lahan sekte: + puing: Rect2i petaknya
var npcs: Array[Dictionary] = []        # {id:String, pos:Vector2, ikut?:bool}; hanya yang sedang ada (GS.segarkan_warga)
var warga: Array[Dictionary] = []       # semua tempat NPC di peta ini, termasuk yang belum atau tidak lagi ada
var crystals: Array[Vector2] = []       # urat roh, px
var spawn := Vector2(N * T / 2.0, N * T / 2.0)
var bos := {}                           # jenis bos -> sarangnya, px
var tempat := {}                        # id tempat cerita -> px
var gerbang := Vector2.ZERO             # tempat naik Perahu Awan; ZERO = tidak ada di peta ini
# Benua (diisi world/gen_benua.gd; kosong di pulau lama)
var situs: Array[Dictionary] = []       # {jenis, faksi, kotak: Rect2 px, pusat: px, gerbang: Array[px]}; jenis: ibukota kota pelabuhan desa benteng markas tambang kuil reruntuhan rumah
var masuk := {}                         # sisi -> px jalan masuk dari daerah tetangga: "barat" "timur" "utara" "selatan"; pasukan penyerang datang dari sini
var medan := {}                         # pertempuran: {pusat: px yang dipertahankan, bertahan: Array[px] barisan kita, serang: Array[px] titik lahir lawan}
## Orang lalu-lalang: {"jalur": PackedVector2Array, "siapa": [..], "ramai": 0..1} berjalan bolak-balik, atau {"titik": px, "siapa": [..], "hadap": Vector2} berdiri di tempat.
## siapa: warga bangsawan pedagang murid prajurit anak. "faksi" = pemilik seragamnya ("" = rakyat).
var keramaian: Array[Dictionary] = []
var tebing := []                        # kontur tebing yang sudah dihitung di belakang layar (render/terrain.gd); kosong = dihitung saat dipasang
var sambung := false                    # sedang menyeberang batas daerah: cuaca diteruskan, bukan diulang
var peta := "embun"
var lv_dasar := 0.0                     # tingkat musuh dekat spawn, dan tambahannya sampai ±95 petak
var lv_rentang := 14.0
var boss_wolf: Vector2:
	get: return bos.get("wolfking", Vector2.ZERO)
	set(v): bos["wolfking"] = v
var boss_naga: Vector2:
	get: return bos.get("naga", Vector2.ZERO)
	set(v): bos["naga"] = v

# Cuaca & waktu (ditulis world/weather.gd)
var wind := Vector2(12, 0)   # piksel/detik
var rain := 0.0              # 0..1
var storm := 0.0             # 0..1
var fog := 0.0               # 0..1
var cloud := 0.0             # 0..1
var tod := 0.35              # 0..1, 0.25 fajar, 0.5 siang, 0.75 senja
var day := 1

## Sudut pandang. Aturan main selalu memakai px dunia yang sama; hanya proyeksinya yang berganti.
const MIRING := Transform2D(Vector2(1.0, 0.5), Vector2(-1.0, 0.5), Vector2.ZERO)      # petak 16x16 jadi belah ketupat 32x16
var miring := false
const LAYAR := 4                  # px antarmuka per px dunia
var mau_tiga := false             # dipilih di Pengaturan
var tiga := false                 # dunia yang sedang tampil digambar render/tiga/tiga.gd; selalu bersama miring

## Kamera gaya piksel melangkah per piksel; dunia 3D digambar halus.
func bulat(p: Vector2) -> Vector2: return p if tiga else p.round()

## Transform untuk gambar yang harus berdiri tegak di layar dengan kaki di p.
func tegak(p: Vector2) -> Transform2D:
	if not miring: return Transform2D(0.0, p)
	var t := MIRING.affine_inverse()
	t.origin = p
	return t

## Vektor atau titik dunia -> px layar (tanpa geseran kamera).
func layar(v: Vector2) -> Vector2: return MIRING * v if miring else v
## Geseran di layar (mis. ke atas) -> geseran dunia yang tampak sama.
func naik(v: Vector2) -> Vector2: return MIRING.affine_inverse() * v if miring else v

## Ukuran kotak dunia yang melingkupi satu layar.
func luas(r: Rect2) -> Vector2: return (MIRING.affine_inverse() * r).size if miring else r.size

func _ready() -> void:
	for f: Callable in [rapikan_rumah, pasang_rintis]: get_node("/root/Bus").bangunan_berubah.connect(f)      # bukan Bus langsung: uji yang mem-preload data.gd gagal disusun

## Bangunan rintis di Morning Dew, satu gambar per tingkat. Tapaknya sudah padat sejak tingkat 0, jadi jalan warga tidak pernah berubah.
func pasang_rintis() -> void:
	if peta != "embun": return
	buildings.assign(buildings.filter(func(b: Dictionary) -> bool: return not b.has("rintis")))
	for id: String in ["dapur", "kebun", "bale", "gerbang"]:
		if not tempat.has("rintis_" + id): continue
		var t := tile(tempat["rintis_" + id])
		for y in range(t.y - 2, t.y + 1): for x in range(t.x - 2, t.x + 3): solid[y * N + x] = 1
		buildings.append({"art": "rintis_%s_%d" % [id, get_node("/root/Sekte").rintis.lv(id)], "pos": Vector2(t.x * T + 8, t.y * T + T), "rintis": id, "tapak": Rect2i(t.x - 2, t.y - 2, 5, 3)})

## Lahan sekte sesudah susunan bangunannya berubah. Puing hanya mengisi petaknya dengan O.PUING, jadi boleh ditimpa bangunan;
## begitu satu petaknya terpakai, sisa puing itu ikut diangkut. Dermaga sekte jadi tempat naik Perahu Awan.
func rapikan_rumah() -> void:
	if peta != "w63": return
	gerbang = Vector2.ZERO
	for k in range(buildings.size() - 1, -1, -1):
		var b := buildings[k]
		if b.art.begins_with("b_s_dermaga"): gerbang = lapang(b.pos + Vector2(0, 14))
		if not b.has("puing"): continue
		var isi: Array[int] = []
		for y in range(b.puing.position.y, b.puing.end.y): for x in range(b.puing.position.x, b.puing.end.x): if obj[y * N + x] == O.PUING: isi.append(y * N + x)
		if isi.size() == b.puing.get_area(): continue
		for i in isi: obj[i] = O.NONE
		buildings.remove_at(k)

func reset() -> void:
	for a in ["height", "water", "base_water", "flow_x", "flow_y", "burn", "ice", "wall"]:
		var f := PackedFloat32Array(); f.resize(N * N); set(a, f)
	for a in ["ground", "ground0", "cliff", "obj", "solid"]:
		var b := PackedByteArray(); b.resize(N * N); set(a, b)
	buildings.clear(); npcs.clear(); warga.clear(); crystals.clear(); bos.clear(); tempat.clear()
	gerbang = Vector2.ZERO
	situs.clear(); masuk.clear(); medan.clear(); keramaian.clear()
	tebing = []

const ISI := ["seed_value", "height", "water", "base_water", "flow_x", "flow_y", "ground", "ground0", "cliff", "obj", "solid", "burn", "ice", "wall", "buildings", "warga", "crystals", "spawn", "bos", "tempat", "gerbang", "situs", "masuk", "medan", "keramaian", "tebing"]
## Ambil isi dunia yang sudah dibuat di belakang layar (salinan skrip ini di luar pohon).
func terima(d: Node) -> void:
	for a: String in ISI: set(a, d.get(a))

## Di dalam permukiman: tidak ada siluman yang lahir di sini.
const AMAN := ["ibukota", "kota", "pelabuhan", "desa", "benteng", "markas", "rumah"]
func aman(p: Vector2, tepi := 0.0) -> bool:
	for t in situs: if (t.jenis == "sekte" or t.jenis in AMAN) and t.kotak.grow(tepi).has_point(p): return true
	return false
const TENANG := 13 * 16.0
## Pengejar berbalik di sini, dan pemain boleh tidur: permukiman, atau sekitar pusat daerah.
func tenang(p: Vector2) -> bool: return p.distance_to(spawn) < TENANG or aman(p)
## Titik di garis luar permukiman utama; f 0..1 sekali keliling.
func pinggir(f: float) -> Vector2:
	if situs.is_empty(): return spawn + Vector2.from_angle(f * TAU) * TENANG
	var r: Rect2 = situs[0].kotak.grow(24.0)
	var d := Vector2.from_angle(f * TAU)
	return r.get_center() + d * minf(r.size.x * 0.5 / maxf(absf(d.x), 0.001), r.size.y * 0.5 / maxf(absf(d.y), 0.001))

## Titik terdekat ke p yang lapang untuk berdiri; p sendiri bila tidak ketemu.
func lapang(p: Vector2, kering := true) -> Vector2:
	for r in range(0, 640, 8):
		for k in maxi(1, r / 4):
			var q := p + Vector2.from_angle(k * TAU / maxi(1, r / 4)) * r
			if not _box(q, 5.0, false) and not (kering and depth_at(q) > SHALLOW) and ground[idx(q)] != G.LAVA: return q
	return p

## Tempat bangun bila bos cerita menguasai alun-alun: gerbang peta, atau (daerah benua tidak punya) 22 petak dari pusat ke arah gerbang terdekat.
func luar_arena() -> Vector2:
	if gerbang != Vector2.ZERO or masuk.is_empty(): return lapang(gerbang if gerbang != Vector2.ZERO else spawn)
	var pintu: Array = masuk.values()
	pintu.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(spawn) < b.distance_to(spawn))
	return lapang(spawn + spawn.direction_to(pintu[0]) * 22.0 * T)

## Tingkat musuh menurut jarak dari spawn.
func level_di(p: Vector2) -> float:
	return lv_dasar + maxf(0.0, (p.distance_to(spawn) / T - 16.0) / 95.0 * lv_rentang)

func ready_data() -> bool: return height.size() == N * N
func tile(p: Vector2) -> Vector2i: return Vector2i(clampi(int(p.x) / T, 0, N - 1), clampi(int(p.y) / T, 0, N - 1))
func idx(p: Vector2) -> int:
	var t := tile(p)
	return t.y * N + t.x
func center(t: Vector2i) -> Vector2: return Vector2(t.x * T + 8, t.y * T + 8)
func inside(t: Vector2i) -> bool: return t.x > 1 and t.y > 1 and t.x < N - 2 and t.y < N - 2

func depth_at(p: Vector2) -> float:
	var i := idx(p)
	return 0.0 if ground[i] == G.BRIDGE or ice[i] > 0.0 else water[i]
func flow_at(p: Vector2) -> Vector2:
	var i := idx(p)
	return Vector2(flow_x[i], flow_y[i]) if depth_at(p) > SHALLOW else Vector2.ZERO
func on_ice(p: Vector2) -> bool:
	var i := idx(p)
	return ice[i] > 0.0 and water[i] > SHALLOW
func is_night() -> bool: return tod < 0.22 or tod > 0.80
func wind_at(p: Vector2) -> Vector2:
	var t := Time.get_ticks_msec() * 0.001
	return wind * (0.65 + 0.45 * sin(p.x * 0.017 + p.y * 0.011 - t * 1.7) + 0.15 * sin(t * 5.3 + p.x * 0.05))

## Tabrakan titik. flying = abaikan pohon & air, tetap tertahan tepi peta dan bangunan.
func blocked(p: Vector2, flying := false) -> bool:
	if p.x < 40 or p.y < 40 or p.x > N * T - 40 or p.y > N * T - 40: return true
	var t := tile(p)
	var i := t.y * N + t.x
	if solid[i]: return true
	if flying: return false
	if cliff[i] or wall[i] > 0.0: return true
	var o := obj[i]
	if o == O.NONE or o == O.HERB or o == O.LOTUS or o == O.FLAMEFLOWER: return false
	if o == O.PUING: return true
	return p.distance_squared_to(center(t)) < 30.0

## Gerak kotak kecil dengan geser di dinding. Kembalikan posisi baru.
func move(p: Vector2, delta: Vector2, half := 4.0, flying := false) -> Vector2:
	var steps := maxi(1, ceili(delta.length() / 4.0))
	var d := delta / steps
	for s in steps:
		var a := p + Vector2(d.x, 0)
		if not _box(a, half, flying) or _box(p, half, flying): p = a
		a = p + Vector2(0, d.y)
		if not _box(a, half, flying) or _box(p, half, flying): p = a
	return Vector2(clampf(p.x, 41, N * T - 41), clampf(p.y, 41, N * T - 41))
func _box(p: Vector2, h: float, fl: bool) -> bool:
	return blocked(p + Vector2(-h, -2), fl) or blocked(p + Vector2(h, -2), fl) or blocked(p + Vector2(-h, 2), fl) or blocked(p + Vector2(h, 2), fl)

## Kepadatan Qi untuk meditasi, 1.0 .. ~5.0
func qi_density(p: Vector2) -> float:
	var q := 1.0
	for c in crystals:
		var d := p.distance_to(c)
		if d < 80.0: q += (1.0 - d / 80.0) * (1.5 + c.distance_to(spawn) / 900.0)
	return q + (0.3 if is_night() else 0.0)
