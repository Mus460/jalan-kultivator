extends Node
## Babak dua: sekte pemain dan benua Nine Provinces. Autoload `Sekte`. Tiap sistem = satu modul di logic/sekte/<nama>.gd (modul.gd).
## Kontrak lengkap: RANCANGAN.md. Hari berganti = harian() semua modul menurut URUTAN.
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const URUTAN := ["kas", "bangunan", "murid", "pasar", "lapak", "wilayah", "faksi", "perang", "keluarga", "samar", "dewa", "peristiwa", "rintis", "pengurus"]
const URUTAN_PULAU := ["pasar", "lapak", "rintis"]      # sebelum benua terbuka
const KABAR_MAKS := 200
const FAJAR := 0.25            # World.tod

var kas: RefCounted
var bangunan: RefCounted
var murid: RefCounted
var pasar: RefCounted
var lapak: RefCounted
var wilayah: RefCounted
var faksi: RefCounted
var perang: RefCounted
var keluarga: RefCounted
var samar: RefCounted
var dewa: RefCounted
var peristiwa: RefCounted
var rintis: RefCounted
var pengurus: RefCounted

var berdiri := false          # sekte sudah didirikan (misi "papan_nama")
var nama := "Cloudrest Sect"
var lambang := 0
var hari := 0                 # World.day terakhir yang sudah dihitung; 0 = belum mulai
var log_kabar: Array = []     # [{hari, t, j}] terbaru di belakang. j: baik | buruk | perang | dagang | keluarga | dunia
var rng := RandomNumberGenerator.new()
var _semedi := false
var _antre: Array = []        # modul yang belum menghitung hari ini
var _sibuk := false
var _henti := ""

func _ready() -> void:
	for n: String in URUTAN: set(n, load("res://logic/sekte/%s.gd" % n).new())
	baru()

func modul() -> Array: return URUTAN.map(func(n: String) -> RefCounted: return get(n))

func baru() -> void:
	_kosong()
	for m in modul(): m.siap()
func _kosong() -> void:
	_antre = []
	berdiri = false; nama = "Cloudrest Sect"; lambang = 0; hari = 0; log_kabar = []
	rng.seed = hash(GS.world_seed)
	for m in modul(): m.baru()

func simpan() -> Dictionary:
	_tuntas()
	var d := {"berdiri": berdiri, "nama": nama, "lambang": lambang, "hari": hari, "kabar": log_kabar, "rng": str(rng.state)}
	for n: String in URUTAN: d[n] = get(n).s
	return d

func muat(d: Dictionary) -> void:
	if d.is_empty(): return baru()
	_kosong()
	d = bulat(d)
	berdiri = d.get("berdiri", false) == true
	nama = str(d.get("nama", nama)).left(28)
	lambang = int(d.get("lambang", 0))
	hari = int(d.get("hari", 0))
	log_kabar = d.kabar if d.get("kabar") is Array else []
	rng.state = str(d.get("rng", "0")).to_int()
	for n: String in URUTAN: get(n).muat(d[n] if d.get(n) is Dictionary else {})
	for m in modul(): m.siap()

## JSON mengembalikan semua angka sebagai pecahan; yang bulat dijadikan int lagi, sampai ke dalam.
static func bulat(v: Variant) -> Variant:
	if v is float: return int(v) if v == floorf(v) and absf(v) < 9e15 else v
	if v is Dictionary:
		for k in v: v[k] = bulat(v[k])
	elif v is Array:
		for i in v.size(): v[i] = bulat(v[i])
	return v

## Benua sudah terbuka (bab 9 dimulai).
func aktif() -> bool: return GS.bendera.has("benua")
## Pasar, lapak, dan papan pesanan berjalan: sejak Bao Shan mengajari berjualan di pulau.
func dagang() -> bool: return aktif() or GS.syarat("misi:juru_hitung")

func _process(_dt: float) -> void:
	if not GS.playing or get_tree().paused or _semedi: return
	if hari == 0: hari = World.day
	rintis.tiba()
	if _antre.is_empty() and hari < World.day:
		hari += 1
		_antre = (URUTAN if aktif() else URUTAN_PULAU).duplicate()
	if not _antre.is_empty(): _satu_modul()      # satu modul per bingkai supaya pergantian hari tidak tersendat

## Undian ditentukan oleh hari dan urusannya saja, jadi memuat ulang lalu menyelipkan undian lain tidak mengganti nasib.
func kocok(urusan: String) -> void: rng.seed = hash([GS.world_seed, hari, urusan])

func _satu_hari() -> void:
	_antre = (URUTAN if aktif() else URUTAN_PULAU).duplicate()
	_tuntas()
func _satu_modul() -> void:
	var n: String = _antre.pop_front()
	_sibuk = true
	kocok(n)
	if n == "pengurus":
		pengurus.mulai(hari)
		if pengurus.aktif(): _antre = pengurus.BIDANG.map(func(b: String) -> String: return "pengurus:" + b)
	elif ":" in n: pengurus.giliran(n.get_slice(":", 1))
	else: get(n).harian(hari)
	_sibuk = false
	if _antre.is_empty(): Bus.hari_baru.emit(hari)
## Hari yang baru separuh dihitung diselesaikan dulu sebelum disimpan atau dilompati.
func _tuntas() -> void: while not _sibuk and not _antre.is_empty(): _satu_modul()

## Semedi panjang: n hari sekaligus. Berhenti bila ada yang memanggil bangunkan(). -> {hari, sebab}
func semedi(n: int) -> Dictionary:
	if not aktif() or GS.tribulation or n < 1: return {"hari": 0, "sebab": "Belum bisa bersemedi"}
	return _lewati(n, true)

## Kenapa belum bisa menunggu; "" = bisa.
func tolak_tunggu() -> String:
	return "Sektemu belum berdiri" if not berdiri else "Pulang dulu ke sekte" if GS.peta != Wil.RUMAH else "Tidak bisa menunggu di tengah petir" if GS.tribulation else ""

## Menunggu di rumah tanpa berlatih, paling lama tiga hari; n = 0 sampai fajar berikutnya. Hari-harinya sama dengan semedi, tanpa Cultivation.
func tunggu(n: int) -> Dictionary:
	if tolak_tunggu() != "" or n < 0: return {"hari": 0, "sebab": tolak_tunggu()}
	var lewat := n > 0 or World.tod >= FAJAR      # sebelum fajar harinya belum berganti lagi
	if n == 0: World.tod = FAJAR
	return _lewati(clampi(n, 1, 3), false) if lewat else {"hari": 0, "sebab": ""}

## Kenapa belum bisa tidur di titik ini; "" = bisa. Harus sudah lewat tengah hari, supaya hari tidak bisa dilompati terus-menerus.
func tolak_tidur(p: Vector2) -> String:
	if GS.tribulation or perang.bertempur() or GS.hp <= 0.0: return "Tidak bisa tidur sekarang"
	if World.peta == "langit": return "Di sini matahari tidak pernah terbenam"
	if not World.tenang(p): return "Cari tempat aman dulu, di sekte atau di kota"
	return "Belum mengantuk. Bisa tidur sesudah tengah hari" if World.tod >= FAJAR and World.tod < 0.5 else ""
## Tidur sampai fajar: darah dan Qi penuh, tanpa Cultivation. -> {hari, sebab}
func tidur(p: Vector2) -> Dictionary:
	if tolak_tidur(p) != "": return {"hari": 0, "sebab": tolak_tidur(p)}
	var lewat := World.tod >= FAJAR
	World.tod = FAJAR
	GS.hp = GS.max_hp()
	GS.qi = GS.max_qi()
	if lewat: return _lewati(1, false)
	GS.save_game()
	return {"hari": 0, "sebab": ""}

func _lewati(n: int, latihan: bool) -> Dictionary:
	if hari == 0: hari = World.day
	_tuntas()
	_semedi = true
	_henti = ""
	var lewat := 0
	while lewat < n and _henti == "":
		World.day += 1
		hari = World.day
		lewat += 1
		if latihan: GS.semedi_sehari()
		_satu_hari()
	_semedi = false
	GS.save_game()
	return {"hari": lewat, "sebab": _henti}
func sedang_semedi() -> bool: return _semedi
## Kejadian genting (diserang, tamu penting, kelahiran) memutus semedi.
func bangunkan(sebab: String) -> void: if _semedi and _henti == "": _henti = sebab

func kabar(t: String, j := "dunia", toast := false) -> void:
	log_kabar.append({"hari": hari, "t": t, "j": j})
	if log_kabar.size() > KABAR_MAKS: log_kabar = log_kabar.slice(-KABAR_MAKS)
	Bus.kabar.emit(t, j)
	if toast and not _semedi: Bus.toast.emit(t)

## Angka apa pun untuk syarat, misi bertipe "sekte", dan UI. Daftar kunci: RANCANGAN.md bagian Hitungan.
func hitung(apa: String) -> int:
	match apa:
		"berdiri": return int(berdiri)
		"ranah": return GS.realm() + 1
		"tahap": return GS.stage
		"hari": return hari
	for m in modul():
		var n: int = m.hitung(apa)
		if n >= 0: return n
	push_warning("hitungan sekte tidak dikenal: " + apa)
	return 0

## Efek adegan {"sekte": {...}}. Kunci: RANCANGAN.md bagian Efek adegan. Kunci asing diteruskan ke modul lewat terap(k, v) -> bool.
func terap(e: Dictionary) -> void:
	for k: String in e:
		if k == "berdiri": berdiri = true
		elif k == "kabar": kabar(e[k], "dunia", true)
		else:
			var kena := false
			for m in modul(): if m.has_method("terap") and m.terap(k, e[k]): kena = true; break
			if not kena: push_warning("efek sekte tidak dikenal: " + k)
	Bus.sekte_berubah.emit()

func periksa() -> Array[String]:
	var out: Array[String] = []
	for n: String in URUTAN: for x: String in get(n).periksa(): out.append(n + ": " + x)
	return out
