extends RefCounted
## Resep efek: tiap fungsi = satu peristiwa game, disusun ancang-ancang -> kena -> sisa.
## Detik ke-0 = saat Bus/Sfx dipanggil (audio_v2/TIMING.md), jadi puncak gambar jatuh di bingkai bunyinya.
## Ukuran bentuk utama = jangkauan kena yang sebenarnya; tingkat jurus hanya menambah lapisan di dalamnya.
const V := preload("res://render/vfx/vfx.gd")
const J := V.J
const B := V.B
const P := V.Pal
const L := V.L
const AKAR := {"api": P.API, "es": P.ES, "petir": P.PETIR, "angin": P.ANGIN, "tanah": P.TANAH, "phys": P.BAJA, "air": P.AIR, "water": P.AIR}
const EVO2 := {"api": P.API3, "es": P.ES3, "petir": P.UNGU, "angin": P.ANGIN3, "tanah": P.TANAH3}      # warna wujud kedua
const PUNCAK := {"api": P.EMAS, "es": P.QI, "petir": P.PETIR3, "angin": P.JIWA, "tanah": P.EMAS}
const RANAH := [P.QI, P.JIWA, P.EMAS, P.UNGU, P.EMAS, P.ES, P.QI]       # warna aura per ranah
const TUBUH := {"wolf": P.ASAP, "icewolf": P.ES, "boar": P.DEBU, "fox": P.UNGU, "snake": P.AIR, "golem": P.TANAH, "firespirit": P.API, "rogue": P.DARAH, "wolfking": P.UNGU, "naga": P.AIR}

var v: V
var lepas_at := {}          # id jurus -> waktu terakhir pemain merapal
var nyala := -1             # aura rapal, ikut pemain

func _init(mesin: V) -> void:
	v = mesin
	Bus.explosion.connect(ledakan)
	Bus.lightning.connect(petir)
	Bus.jurus.connect(evolusi)
	Bus.splash.connect(percik)
	Bus.stage_up.connect(naik)
	Bus.tribulation_started.connect(langit_menutup)
	Bus.tribulation_ended.connect(gagal)
	Bus.item_gained.connect(pungut)
	Bus.player_respawned.connect(bangkit)

func tingkat(id: String) -> int: return GS.evo(id)
## Tingkat untuk ledakan jurus: hanya bila pemain baru saja merapalnya.
func _g(id: String, sec: float) -> int: return tingkat(id) if v.now - float(lepas_at.get(id, -99.0)) < sec else 1
func pal(id: String, g: int) -> int: return AKAR.get(id, P.BAJA) if g == 1 or not PUNCAK.has(id) else (EVO2 if g == 2 else PUNCAK)[id]
## Sudut untuk petir dari atas layar; muat() memutar sudut dunia, jadi di 2,5D -PI/2 biasa jatuh miring dari kanan.
func langit(geser := 0.0) -> float: return World.naik(Vector2.from_angle(-PI / 2 + geser)).angle()
func basah(p: Vector2) -> bool: return World.depth_at(p) > World.SHALLOW
func badan() -> Vector2: return v.pl.global_position + World.naik(Vector2(0, -14.0 - float(v.pl.z)))

# ---------------------------------------------------------------- pedang
func tebas(dari: Vector2, dir: Vector2, jangkau: float, gaya: int, balik: bool) -> void:
	var a := dir.angle()
	var c := P.EMAS if GS.sword >= 8 else P.QI
	var pusat := dari + World.naik(Vector2(0, -9))
	var naik := -1.0 if balik else 1.0
	if dir.x < 0.0: naik = -naik            # tebasan selalu turun dulu, ke mana pun menghadap
	v.muat(L.ATAS, J.BUSUR, pusat, jangkau + 3.0, [0.20, 0.23, 0.32][gaya], c, a, gaya, naik)
	var ujung := dari + dir * jangkau * 0.85
	if gaya == 2:
		v.muat(L.ATAS, J.GARIS, pusat + dir * jangkau * 0.7, jangkau * 1.1, 0.2, c, a, 11.0)
		v.muat(L.BAWAH, J.GELOMBANG, ujung, 20.0, 0.24, P.DEBU, 0.0, 0.55, 4.0)
		if float(v.pl.z) < 2.0 and not basah(ujung): v.muat(L.TANAH, J.RETAK, ujung, 17.0, 2.6, c, 0.0, 6.0)
		v.kejut(ujung, 40.0, 1.6, 0.22)
		v.tendang(dir, 2.0)
	if basah(ujung) and float(v.pl.z) < 4.0:
		Bus.splash.emit(ujung, 0.3 + 0.25 * gaya)
	elif World.ground[World.idx(ujung)] in [World.G.GRASS, World.G.FOREST, World.G.BAMBOO]:      # rumput terpotong ikut arah pedang
		v.pancar(3 + 3 * gaya, B.KELOPAK, ujung, 3.0, P.DAUN, a + 0.8 * naik, 0.7, 70.0, 70.0, 0.9, 2.0, 160.0, 2.0)

func himpun_pedang(sec: float) -> void:
	v.muat(L.ATAS, J.KUMPUL, badan() - v.pl.facing * 7.0, 20.0, sec, P.QI, 0.0, 3.0, 8.0)

## Musuh terkena. dir = arah dorongan, berat = pukulan penutup.
func kena(e: Node2D, dir: Vector2, el: String, berat: bool) -> void:
	var at: Vector2 = e.global_position + World.naik(Vector2(0, -float(e.radius) - float(e.z))) - dir * float(e.radius) * 0.5
	var c: int = AKAR.get(el, P.BAJA)
	var a := dir.angle()
	v.muat(L.ATAS, J.BINTANG, at, (21.0 if berat else 11.0) * (1.25 if e.is_boss else 1.0), 0.26 if berat else 0.2, c, a, 0.9 if berat else 0.6, 11.0 if berat else 8.0)
	v.pancar(12 if berat else 6, B.PIJAR, at, 4.0, c, a, 0.55, 230.0 if berat else 160.0, 90.0, 0.4)
	match e.laku:       # bahan tubuh menentukan serpihannya
		"golem": v.pancar(6 if berat else 3, B.KEPING, at, 6.0, P.ASAP, a, 0.9, 90.0, 120.0, 1.2, 2.0)
		"firespirit": v.pancar(5, B.BARA, at, 4.0, P.API, a, 0.8, 80.0, 50.0, 0.8, 1.0, 0.0, 1.5)
		"icewolf": v.pancar(4, B.SERPIH, at, 4.0, P.ES, a, 0.7, 90.0, 90.0, 0.8, 2.0)
		"snake", "naga": v.pancar(4, B.TETES, at, 4.0, P.AIR, a, 0.8, 80.0, 110.0, 0.8, 1.0)
		_: v.pancar(3, B.KEPING, at, 4.0, TUBUH.get(e.laku, P.DEBU), a, 0.7, 80.0, 90.0, 0.7)
	if e.laku != "naga": sosok(e, P.BAJA if el == "phys" else c, 0, 0.055)
	v.tendang(dir, 1.6 if berat else 0.8)

## Siluet musuh pada pose sekarang.
func sosok(e: Node2D, warna: int, mode: int, sec: float) -> void:
	var sz := Vector2(e.d.tex)
	var kol: int = e._frame()
	var brs := 0
	if e.laku == "rogue":
		kol = 5 if e.state == 4 else (4 if e.state == 3 else 0)
		brs = 2 if absf(e.face.y) <= absf(e.face.x) else (0 if e.face.y > 0.0 else 1)
	v.siluet(e._tex, Rect2(Vector2(kol, brs) * sz, sz), e.global_position, float(e.z), e.face.x < 0.0 and (e.laku != "rogue" or brs == 2), warna, mode, sec, mode == 0)

func terluka(dir: Vector2, el: String) -> void:
	var c: int = P.DARAH if el == "phys" else AKAR.get(el, P.DARAH)
	v.muat(L.ATAS, J.BINTANG, badan(), 17.0, 0.24, c, dir.angle(), 0.7, 9.0)
	v.muat(L.ATAS, J.GELOMBANG, badan(), 24.0, 0.25, P.DARAH, 0.0, 0.85, 3.0)
	v.pancar(7, B.PIJAR, badan(), 0.0, P.DARAH, dir.angle(), 0.7, 150.0, 60.0, 0.4)
	v.tendang(dir, 3.0)
	v.henti(0.05)

func mati(e: Node2D, jenis: String, p: Vector2, bos := false) -> void:
	var c: int = TUBUH.get(jenis, P.ASAP)
	if e and jenis != "naga":
		sosok(e, c, 2, 1.5 if bos else 0.5)
		e.self_modulate.a = 0.0             # tubuh lama digantikan sosok yang terkikis
	var tengah := p + World.naik(Vector2(0, -10))
	for i in 26 if bos else 7: v.butir(B.JIWA, p + v.fx._disc(10.0), randf_range(6, 18), v.fx._disc(110.0 if bos else 70.0), randf_range(10, 50), randf_range(0.9, 1.5), P.EMAS if i % 4 == 0 else P.JIWA, 1.0, 0.0, 2.6)
	v.cahaya(p, 150.0 if bos else 60.0, Color(0.5, 1, 0.8), 0.9, 0.5)
	match jenis:
		"wolf": v.muat(L.BAWAH, J.PUSAR, tengah, 20.0, 0.4, P.ASAP, 0.0, 0.7, 1.0)
		"icewolf":
			v.muat(L.TANAH, J.NODA, p, 17.0, 3.0, P.ES, 0.0, 1.0)
			v.pancar(9, B.SERPIH, tengah, 6.0, P.ES, 0.0, PI, 90.0, 120.0, 1.0, 3.0)
		"boar":
			asap(p, 15.0, P.DEBU, 4, 0.7)
			v.guncang(1.5)
		"fox":
			v.muat(L.ATAS, J.PUSAR, tengah, 22.0, 0.45, P.UNGU, 0.0, 0.8, 1.0)
			v.pancar(6, B.KEDIP, tengah, 6.0, P.UNGU, 0.0, PI, 40.0, 20.0, 0.8, 3.0, 0.0)
		"snake":
			v.muat(L.ATAS, J.MAHKOTA, p, 17.0, 0.45, P.AIR, 0.0, 0.8)
			if not basah(p): v.muat(L.TANAH, J.NODA, p, 17.0, 3.5, P.AIR, 0.0, 2.0)
		"golem":
			v.pancar(16, B.KEPING, tengah, 10.0, P.ASAP, 0.0, PI, 85.0, 170.0, 1.8, 4.0)
			v.muat(L.TANAH, J.RETAK, p, 28.0, 3.5, P.TANAH, 0.0, 8.0)
			asap(p, 26.0, P.DEBU, 5, 1.0)
		"firespirit":
			if e and e.atk == "padam": asap(p, 16.0, P.ASAP, 5, 1.1)
			else: v.pancar(14, B.BARA, tengah, 4.0, P.API, 0.0, PI, 60.0, 70.0, 1.4, 2.0, 0.0, 1.5)
		"rogue":                            # dantian pecah: qi lepas ke langit
			v.muat(L.ATAS, J.PILAR, p, 5.0, 0.6, P.UNGU, 0.0, 0.0, 0.0, 0.08)
			v.muat(L.ATAS, J.GELOMBANG, tengah, 26.0, 0.35, P.UNGU, 0.0, 0.7, 4.0)
			v.pancar(8, B.KEDIP, tengah, 6.0, P.UNGU, 0.0, PI, 50.0, 40.0, 0.9, 3.0, 0.0)
	if not bos:
		v.henti(0.045)
		return
	# bos: henti, gerak lambat, tiang cahaya, tiga gelombang
	v.henti(0.12)
	v.lambat(0.3, 0.7)
	v.kilat(0.5)
	v.trauma = 1.0
	v.muat(L.ATAS, J.BINTANG, tengah, 46.0, 0.4, c, 0.0, 0.3, 16.0)
	for i in 3:
		v.muat(L.ATAS, J.GELOMBANG, p, 70.0 + 45.0 * i, 0.6, c, 0.0, 0.6, 7.0, 0.16 * i)
		v.kejut(p, 110.0 + 50.0 * i, 3.0, 0.5, 0.16 * i)
	v.muat(L.ATAS, J.PILAR, p, 17.0, 1.7, c, 0.0, 0.0, 0.0, 0.25)
	if basah(p): Bus.splash.emit(p, 1.6)
	else:
		v.muat(L.TANAH, J.RETAK, p, 60.0, 8.0, c, 0.0, 11.0)
		asap(p, 46.0, P.ASAP, 8, 1.6)

func asap(p: Vector2, r: float, warna: int, n: int, sec: float, tunda := 0.0) -> void:
	for i in n:
		var d := Vector2.from_angle(TAU * (i + randf() * 0.7) / n) * r * randf_range(0.35, 0.8) * v.pipih(0.6)
		v.muat(L.BAWAH, J.ASAP, p + d, r * randf_range(0.34, 0.5) + 3.0, sec * randf_range(0.7, 1.0), warna, 0.0, randf_range(8, 22), 0.0, tunda + randf() * 0.06, 1.0, 0.85)

# ---------------------------------------------------------------- jurus & ledakan
func ledakan(p: Vector2, r: float, el: String) -> void:
	if not v.view.grow(90.0).has_point(p): return
	if r > 40.0 and el != "tanah" and el != "air": v.guncang(r * 0.07)
	match el:
		"api": _api(p, r)
		"es": _es(p, r)
		"petir": _bola(p, r)
		"angin": _angin(p, r)
		"tanah": _tanah(p, r)
		"air", "water": _air(p, r)
		_:
			v.muat(L.ATAS, J.BINTANG, p, r * 1.2, 0.2, P.BAJA, 0.0, 0.2, 8.0)
			v.pancar(6, B.PIJAR, p, 4.0, P.BAJA, 0.0, PI, 120.0, 80.0, 0.4)
	if basah(p): Bus.splash.emit(p, clampf(r / 40.0, 0.3, 1.0))

func _api(p: Vector2, r: float) -> void:
	var g := _g("api", 3.2) if r > 18.0 else 1
	var c := pal("api", g)
	var at := p + World.naik(Vector2(0, -7))
	if r < 14.0:
		v.muat(L.ATAS, J.LEDAK, at, r * 1.2, 0.35, c)
		v.pancar(5, B.PIJAR, at, 2.0, c, 0.0, PI, 110.0, 70.0, 0.4)
		return
	v.muat(L.ATAS, J.LEDAK, at, r * 1.02, 0.62, c, 0.0, 0.5 * (g - 1))
	v.muat(L.BAWAH, J.GELOMBANG, p, r * 1.4, 0.3, c, 0.0, 0.62, 4.0, 0.07)     # di bawah inti, muncul dari tepinya
	if g >= 2 and r > 30.0:                 # api kedua: anak ledakan menyusul di tepi
		for i in 3:
			var d := Vector2.from_angle(i * TAU / 3.0 + randf()) * r * 0.55 * v.pipih(0.7)
			v.muat(L.ATAS, J.LEDAK, at + d, r * 0.42, 0.42, c, 0.0, 0.4, 0.0, 0.07 + 0.045 * i)
	v.pancar(8 + 5 * g, B.PIJAR, at, 4.0, c, 0.0, PI, 190.0, 130.0, 0.6)
	v.pancar(5 + 4 * g, B.BARA, p, 6.0, c, 0.0, PI, 45.0, 60.0, 1.5, 2.0, 0.0, 1.0, 0.1)
	asap(p + World.naik(Vector2(0, -4)), r * 0.9, P.ASAP, 3, 1.2, 0.24)
	if basah(p): asap(p, r, P.ES, 4, 1.0, 0.05)        # uap
	else:
		v.muat(L.TANAH, J.NODA, p, r * 0.92, 6.0, P.HANGUS)
		v.pancar(6, B.KEPING, p, 3.0, P.HANGUS, 0.0, PI, 90.0, 150.0, 1.4, 2.0)
	v.kejut(p, r * 1.7, 2.4 + 0.5 * g)
	v.kejut(p + World.naik(Vector2(0, -10)), r * 0.9, -1.1, 1.1, 0.2)
	v.guncang(2.0 + g * 0.6)

func _es(p: Vector2, r: float) -> void:
	if r < 11.0:                            # serpih es kena
		v.muat(L.ATAS, J.BINTANG, p, 13.0, 0.2, P.ES, 0.0, 0.2, 7.0)
		v.pancar(6, B.SERPIH, p, 6.0, P.ES, 0.0, PI, 80.0, 100.0, 0.8, 2.0)
		return
	var g := _g("es", 1.3)
	var c := pal("es", g)
	v.muat(L.TANAH, J.NODA, p, r * 1.25, 4.5, P.ES, 0.0, 1.0)
	v.muat(L.ATAS, J.KRISTAL, p + Vector2(0, 3), r * (1.05 + 0.1 * g), 0.62 + 0.08 * g, c, 0.0, g - 1.0)
	v.pancar(3 + g, B.SERPIH, p, 5.0, c, 0.0, PI, 80.0, 130.0, 0.9, 3.0)
	v.muat(L.BAWAH, J.ASAP, p, r * 0.9, 1.0, P.ES, 0.0, 5.0, 0.0, 0.1, 2.0, 0.6)
	if g >= 2: v.pancar(g, B.KEDIP, p + World.naik(Vector2(0, -r * 0.7)), 8.0, c, 0.0, PI, 25.0, 12.0, 0.7, 3.0, 0.0, 1.0, 0.12)
	if r > 26.0:                            # bongkah terakhir = puncak rangkaian
		v.muat(L.ATAS, J.GELOMBANG, p, r * 1.6, 0.3, c, 0.0, 0.6, 4.0)
		if g == 3: v.muat(L.ATAS, J.KRISTAL, p + Vector2(0, 1), r * 1.65, 0.8, c, 0.0, 3.0, 0.0, 0.05)
		v.kejut(p, r * 2.0, 1.8, 0.28)
		v.guncang(2.2)

func _bola(p: Vector2, r: float) -> void:
	v.muat(L.ATAS, J.BINTANG, p + World.naik(Vector2(0, -6)), r * 1.7, 0.24, P.UNGU, 0.0, 0.1, 9.0)
	v.muat(L.ATAS, J.GELOMBANG, p + World.naik(Vector2(0, -6)), r * 1.7, 0.25, P.UNGU, 0.0, 0.85, 3.0)
	v.pancar(7, B.PIJAR, p, 6.0, P.UNGU, 0.0, PI, 130.0, 60.0, 0.4)

func _angin(p: Vector2, r: float) -> void:
	var g := _g("angin", 0.9)
	var c := pal("angin", g)
	v.muat(L.ATAS, J.PUSAR, p + World.naik(Vector2(0, -8)), r * 1.5 + 4.0, 0.36, c, 0.0, 0.75, 1.0 if randf() < 0.5 else -1.0)
	if r < 13.0: v.muat(L.ATAS, J.BINTANG, p + World.naik(Vector2(0, -8)), 15.0, 0.2, c, 0.0, 0.5, 8.0)
	else: v.muat(L.BAWAH, J.GELOMBANG, p, r * 1.3, 0.34, P.DEBU, 0.0, 0.6, 4.0)
	v.pancar(4 + int(r * 0.2), B.KELOPAK, p, 6.0, P.DAUN, 0.0, PI, 110.0, 70.0, 1.2, 2.0, 90.0, 1.6)
	if r > 30.0: v.kejut(p, r * 2.2, 2.6, 0.45)

func _tanah(p: Vector2, r: float) -> void:
	if r < 14.0:                            # satu petak Dinding Bumi / tambang
		var g := _g("tanah", 0.6) if r > 10.0 else 1
		var c := pal("tanah", g)
		v.pancar(4 + g, B.KEPING, p, 4.0, P.DEBU, 0.0, PI, 60.0, 150.0, 1.2, 3.0)
		v.muat(L.BAWAH, J.ASAP, p + Vector2(0, 5), 11.0, 0.75, P.DEBU, 0.0, 10.0, 0.0, 0.0, 1.0, 0.9)
		if r > 10.0:
			v.muat(L.TANAH, J.RETAK, p + Vector2(0, 5), 15.0 + 3.0 * g, 2.6, c, 0.0, 6.0)
			if g >= 2: v.muat(L.ATAS, J.AURA, p + Vector2(0, 7), 26.0 + 6.0 * g, 0.34, c, 0.0, 9.0, 0.8)
			if g == 3: v.pancar(3, B.BARA, p, 18.0, c, 0.0, PI, 15.0, 30.0, 1.2, 2.0, 0.0, 1.0, 0.1)
			v.nanti(9.9, runtuh.bind(p))
		else: v.muat(L.ATAS, J.BINTANG, p + World.naik(Vector2(0, -6)), 11.0, 0.18, P.BAJA, 0.0, 0.2, 7.0)
		return
	# hantaman tanah: golem 46, raja serigala 52
	v.muat(L.ATAS, J.BINTANG, p + World.naik(Vector2(0, -3)), r * 0.55, 0.22, P.TANAH, 0.0, 0.5, 12.0)
	v.muat(L.TANAH, J.RETAK, p, r * 1.05, 5.0, P.TANAH, 0.0, 9.0)
	v.muat(L.ATAS, J.GELOMBANG, p, r, 0.3, P.TANAH, 0.0, 0.66, 6.0)
	asap(p, r, P.DEBU, 7, 0.9, 0.03)
	v.pancar(int(r * 0.3), B.KEPING, p, 3.0, P.DEBU, 0.0, PI, r * 2.0, 190.0, 1.6, 3.0)
	v.kejut(p, r * 1.8, 3.0)
	v.guncang(r * 0.09)

func runtuh(p: Vector2) -> void:
	v.pancar(6, B.KEPING, p, 14.0, P.DEBU, 0.0, PI, 35.0, 30.0, 1.1, 3.0)
	v.muat(L.BAWAH, J.ASAP, p, 12.0, 0.8, P.DEBU, 0.0, 6.0, 0.0, 0.05, 1.0, 0.9)

func _air(p: Vector2, r: float) -> void:
	v.muat(L.ATAS, J.MAHKOTA, p, r, 0.6, P.AIR, 0.0, 1.5)
	v.muat(L.ATAS, J.GELOMBANG, p, r * 1.05, 0.36, P.AIR, 0.0, 0.6, 4.0)
	v.pancar(int(r * 0.4), B.TETES, p, 4.0, P.AIR, 0.0, PI, r * 2.2, 190.0, 1.4, 2.0)
	if not basah(p): v.muat(L.TANAH, J.NODA, p, r, 4.0, P.AIR, 0.0, 2.0)

func percik(p: Vector2, k: float) -> void:
	if k >= 0.45: v.muat(L.ATAS, J.MAHKOTA, p, 8.0 + 9.0 * minf(k, 1.6), 0.36 + 0.1 * minf(k, 1.6), P.AIR, 0.0, 0.8)

func petir(p: Vector2, daya: float) -> void:
	var trib := GS.tribulation and daya >= 1.0
	var g := 3 if trib else _g("petir", 0.45)
	var c := P.PETIR3 if trib else pal("petir", g)
	v.kilat(daya * (0.55 if trib else 0.3) * clampf(1.3 - p.distance_to(v.view.get_center()) / 500.0, 0.2, 1.0))
	v.cahaya(p, 190.0, Color(0.7, 0.65, 1), 1.5, 0.4)
	v.guncang((7.0 if trib else 3.0 + g) * clampf(1.3 - p.distance_to(v.view.get_center()) / 500.0, 0.0, 1.0))
	if not v.view.grow(120.0).has_point(p): return
	var miring := randf_range(-0.16, 0.16)
	v.muat(L.ATAS, J.PETIR, p, 300.0, 0.46 if trib else 0.38, c, langit(miring), 3.4 if trib else 1.4 + 0.5 * g, 9.0 if trib else 3.0 + g)
	for i in (2 if trib else g - 1):        # tiap tingkat menambah satu lidah petir dari langit
		v.muat(L.ATAS, J.PETIR, p + Vector2([-9, 10][i], [2, -3][i]), 270.0, 0.24, c, langit([-0.2, 0.22][i] - miring), 0.9, 2.0, 0.05 + 0.05 * i)
	v.muat(L.ATAS, J.BINTANG, p + World.naik(Vector2(0, -3)), 38.0 if trib else 22.0 + 3.0 * g, 0.26, c, 0.0, 0.7, 13.0)
	v.muat(L.ATAS, J.GELOMBANG, p, 48.0 if trib else 30.0 + 4.0 * g, 0.28, c, 0.0, 0.6, 5.0)
	v.pancar(20 if trib else 9 + 3 * g, B.PIJAR, p, 3.0, c, 0.0, PI, 210.0, 150.0, 0.5)
	for i in 3 if trib else 2:              # busur merayap di tanah, sisa sambaran
		v.muat(L.ATAS, J.PETIR, p, randf_range(24, 40), 0.3, c, randf() * TAU, 0.6, 1.0, 0.06 + 0.07 * i)
	if basah(p):
		Bus.splash.emit(p, 0.9)
		var sim := v.get_tree().get_first_node_in_group("sim")
		if sim:
			var petak: Array = sim.conduct(p)
			if petak.size() > 1: v.fx._zaps.append({s = petak, t = 0.6})
	else:
		v.muat(L.TANAH, J.NODA, p, 15.0, 6.0, P.HANGUS)
		v.muat(L.TANAH, J.RETAK, p, 42.0 if trib else 28.0 + 3.0 * g, 5.0, c, 0.0, 13.0, 1.0)     # bekas Lichtenberg
	asap(p, 13.0, P.ASAP, 3, 1.1, 0.08)
	v.kejut(p, 110.0 if trib else 60.0, 3.4 if trib else 2.0)
	if trib: v.henti(0.05)

## Pemain merapal: Qi terhisap ke telapak (0-0,1 detik), lalu aura menyala sesaat.
func rapal(id: String) -> void:
	lepas_at[id] = v.now
	var g := tingkat(id)
	var c := pal(id, g)
	var dir: Vector2 = v.pl.facing
	var tangan := badan() + dir * 11.0
	v.muat(L.ATAS, J.KUMPUL, tangan, 17.0 + 3.0 * g, 0.13, c, 0.0, 3.0 + g, 7.0 + 2.0 * g)
	v.usai(nyala)
	if g >= 2: v.muat(L.TANDA, J.FORMASI, v.pl.global_position, 14.0 + 7.0 * g, 0.3 + 0.1 * g, c, 0.0, 0.55, 1.0)
	nyala = v.muat(L.ATAS, J.AURA, v.pl.global_position, 34.0 + 4.0 * g, 0.42, c, 0.0, 9.0, 0.45 + 0.18 * g)
	match id:
		"petir":                            # tangan menunjuk langit
			v.muat(L.ATAS, J.PETIR, badan() + World.naik(Vector2(0, -12)), 46.0, 0.2, c, langit(), 0.6, 1.0)
			v.muat(L.TANDA, J.FORMASI, v.pl.global_position, 20.0, 0.45, c, 0.0, 0.5, 0.8)
		"es":
			v.muat(L.ATAS, J.GARIS, tangan + dir * 60.0, 70.0, 0.34, c, dir.angle(), 13.0, 0.0, 0.03)
			v.muat(L.BAWAH, J.GELOMBANG, v.pl.global_position, 19.0, 0.25, P.ES, 0.0, 0.55, 3.0)
		"angin": v.muat(L.ATAS, J.BUSUR, badan(), 27.0, 0.2, c, dir.angle(), 1.0, 1.0)
		"tanah":
			v.muat(L.TANAH, J.RETAK, v.pl.global_position + dir * 10.0, 26.0, 1.6, c, 0.0, 6.0)
			v.muat(L.BAWAH, J.GELOMBANG, v.pl.global_position, 24.0, 0.3, P.DEBU, 0.0, 0.6, 4.0)
		"api": v.muat(L.ATAS, J.BINTANG, tangan, 11.0 + 2.0 * g, 0.16, c, dir.angle(), 0.7, 6.0, 0.05)

## Gambar milik wujud kedua dan ketiga; dipanggil combat.gd. q.x pada teratai = wujudnya.
func evolusi(efek: String, p: Vector2, q: Vector2) -> void:
	match efek:
		"teratai_api":
			v.muat(L.ATAS, J.TERATAI, p, 42.0 + 10.0 * q.x, 0.55 + 0.35 * q.x, pal("api", int(q.x)), 0.0, 0.0, 0.0, 0.06)
			v.muat(L.TANDA, J.FORMASI, p, 58.0, 0.9, pal("api", int(q.x)), 0.0, 0.55, 1.0)
		"matahari":
			v.muat(L.ATAS, J.SURYA, p, 11.0, 0.37, P.EMAS, 0.0, 150.0)
			v.cahaya(p, 70.0, Color(1, 0.8, 0.4), 0.8, 0.4)
		"teratai_es":
			v.muat(L.ATAS, J.TERATAI, p, 66.0 if q.x > 2.0 else 48.0, 1.15, pal("es", int(q.x)), 0.0, 0.0, 0.0, 0.0 if q.x > 2.0 else 0.18)
			if q.x > 2.0:
				v.muat(L.TANDA, J.FORMASI, p, 118.0, 1.3, P.QI, 0.0, 0.55, 1.0)
				v.muat(L.ATAS, J.GELOMBANG, p, 130.0, 0.6, P.QI, 0.0, 0.6, 8.0)
				v.kejut(p, 170.0, 3.0, 0.5)
				v.kilat(0.3)
		"loncat":
			var garis := World.layar(p - q)
			var arah := World.naik(garis).angle()      # muat() memutarnya lagi ke layar
			var kaki := q + World.naik(Vector2(0, -8))
			var c := pal("petir", tingkat("petir"))
			v.muat(L.ATAS, J.PETIR, kaki, garis.length(), 0.42, c, arah, 2.4, 3.0)
			v.muat(L.ATAS, J.PETIR, kaki, garis.length(), 0.3, c, arah, 1.0, 1.0, 0.06)
			v.muat(L.ATAS, J.BINTANG, kaki, 20.0, 0.26, c, 0.0, 0.3, 10.0)
			v.pancar(6, B.PIJAR, q, 6.0, c, 0.0, PI, 130.0, 90.0, 0.4)
			v.cahaya(q, 70.0, Color(0.8, 0.65, 1), 1.0, 0.3)
		"naga":
			v.muat(L.ATAS, J.NAGA, p, 175.0, 1.5, P.PETIR3)
			v.muat(L.TANDA, J.FORMASI, p, 60.0, 1.4, P.UNGU, 0.0, 0.55, 1.0)
			for i in 2: v.muat(L.ATAS, J.GELOMBANG, p, 60.0 + 25.0 * i, 0.5, P.PETIR3, 0.0, 0.6, 6.0, 0.28 + 0.14 * i)
			v.kejut(p, 150.0, 3.5, 0.5, 0.28)
			v.guncang(6.0)
		"topan":
			var id := v.muat(L.ATAS, J.TOPAN, p, 92.0, 1.85, P.JIWA, 0.0, 34.0)
			for i in 56:
				var at := p.lerp(q, minf(i / 52.0, 1.0))
				v.nanti(i * 0.033, v.geser.bind(id, at))
				if i % 4 == 0: v.nanti(i * 0.033, func() -> void:
					v.pancar(3, B.KELOPAK, at, 8.0, P.DAUN, 0.0, PI, 120.0, 90.0, 0.9, 2.0, 60.0, 1.6)
					v.muat(L.BAWAH, J.GELOMBANG, at, 38.0, 0.3, P.DEBU, 0.0, 0.6, 4.0))
		"tombak":
			v.muat(L.ATAS, J.KRISTAL, p + Vector2(0, 3), 25.0, 0.8, pal("tanah", tingkat("tanah")), 0.0, 1.0)
			v.muat(L.TANAH, J.RETAK, p, 20.0, 2.6, P.TANAH, 0.0, 6.0)
			v.pancar(4, B.KEPING, p, 3.0, P.DEBU, 0.0, PI, 60.0, 130.0, 1.0, 2.0)
			v.guncang(1.6)
		"segel":
			v.muat(L.TANDA, J.TANDA, p, 56.0, 0.42, P.EMAS, 0.0, 0.0, 2.0)
			v.muat(L.ATAS, J.SEGEL, p, 25.0, 1.7, P.TANAH, 0.0, 190.0, 0.42)
			v.muat(L.TANDA, J.FORMASI, p, 66.0, 1.6, P.EMAS, 0.0, 0.55, 1.0, 0.42)
			v.muat(L.ATAS, J.GELOMBANG, p, 95.0, 0.5, P.EMAS, 0.0, 0.6, 8.0, 0.42)
		_:      # "evolusi:<id>": baru saja berubah wujud di Rak Kitab
			if v.pl == null: return
			var id := efek.get_slice(":", 1)
			var c := pal(id, tingkat(id))
			var at: Vector2 = v.pl.global_position
			v.muat(L.TANDA, J.FORMASI, at, 60.0, 2.4, c, 0.0, 0.55, 1.0)
			v.muat(L.ATAS, J.PILAR, at, 14.0, 1.4, c)
			v.muat(L.ATAS, J.TERATAI, at, 46.0, 1.5, c)
			for i in 2: v.muat(L.ATAS, J.GELOMBANG, at, 70.0 + 40.0 * i, 0.6, c, 0.0, 0.6, 6.0, 0.15 * i)
			_hujan_naik(at, 30, c)

# ---------------------------------------------------------------- gerak pemain
func melesat(dir: Vector2) -> void:
	var p: Vector2 = v.pl.global_position
	var c: int = AKAR[GS.root_element]
	v.muat(L.BAWAH, J.GELOMBANG, p, 19.0, 0.26, P.DEBU, 0.0, 0.55, 4.0)
	if basah(p): v.riak(p, 14.0, 1.6)
	else: asap(p - dir * 5.0, 12.0, P.DEBU, 3, 0.5)
	v.muat(L.ATAS, J.GARIS, badan() + dir * 52.0, 62.0, 0.27, c, dir.angle(), 10.0, 0.0, 0.02)

func bayang() -> void:
	var row: int = v.pl._row()
	v.siluet(v.pl._tex, Rect2(7 * 24, row * 32, 24, 32), v.pl.global_position + World.naik(Vector2(0, -1)), float(v.pl.z), row == 2 and v.pl._muka().x < 0.0, AKAR[GS.root_element], 1, 0.34)

func mendarat(dir: Vector2) -> void:
	if not basah(v.pl.global_position): v.muat(L.BAWAH, J.ASAP, v.pl.global_position + dir * 6.0, 9.0, 0.4, P.DEBU, 0.0, 5.0, 0.0, 0.0, 1.0, 0.8)

func lepas_landas(naik_pedang: bool) -> void:
	var p: Vector2 = v.pl.global_position
	v.muat(L.BAWAH, J.GELOMBANG, p, 30.0, 0.4, P.DEBU, 0.0, 0.55, 4.0, 0.0 if naik_pedang else 0.2)
	v.muat(L.ATAS, J.PUSAR, p, 24.0, 0.45, P.QI, 0.0, 0.5, 1.0)
	if naik_pedang: v.muat(L.ATAS, J.KILAP, p + World.naik(Vector2(0, -12)), 15.0, 0.3, P.QI, 0.0, 0.0, 0.0, 0.2, 0.0, 0.0, true)
	v.riak(p, 16.0, 1.4)

func bangkit() -> void:
	var p: Vector2 = v.pl.global_position
	v.view = Rect2(p - Vector2(240, 135), Vector2(480, 270))
	v.muat(L.TANDA, J.FORMASI, p, 40.0, 2.0, P.JIWA, 0.0, 0.5, 1.0)
	v.muat(L.ATAS, J.KUMPUL, p + World.naik(Vector2(0, -14)), 50.0, 0.85, P.JIWA, 0.0, 6.0, 16.0)
	v.muat(L.ATAS, J.PILAR, p, 13.0, 0.9, P.JIWA, 0.0, 0.0, 0.0, 0.8)
	v.muat(L.ATAS, J.GELOMBANG, p, 50.0, 0.4, P.JIWA, 0.0, 0.6, 5.0, 0.86)

# ---------------------------------------------------------------- hadiah
func pungut(id: String, _n: int) -> void:
	if v.pl == null: return
	var langka: bool = id in ["core", "scale", "lotus"] or id.begins_with("p_")
	v.pancar(5 if langka else 2, B.KEDIP, badan(), 4.0, P.EMAS if langka else P.QI, 0.0, PI, 34.0, 34.0, 0.5, 3.0, 0.0)
	if langka: v.muat(L.ATAS, J.GELOMBANG, badan(), 17.0, 0.3, P.EMAS, 0.0, 0.8, 2.0)

func panen(p: Vector2, id: String) -> void:
	if id == "ore": return                  # percikan logamnya datang lewat Bus.explosion
	var c: int = {"lotus": P.BUNGA, "flame": P.API}.get(id, P.JIWA)
	v.pancar(7, B.KELOPAK, p, 5.0, P.DAUN if id == "herb" else c, 0.0, PI, 55.0, 80.0, 0.9, 2.0, 130.0, 2.0)
	v.muat(L.ATAS, J.KUMPUL, p + World.naik(Vector2(0, -5)), 22.0, 0.1, c, 0.0, 4.0, 8.0)
	v.muat(L.ATAS, J.GELOMBANG, p, 19.0, 0.32, c, 0.0, 0.6, 3.0, 0.09)
	v.muat(L.ATAS, J.KILAP, p + World.naik(Vector2(0, -7)), 12.0, 0.3, c, 0.0, 0.0, 0.0, 0.09)
	v.pancar(6, B.KEDIP, p, 5.0, c, 0.0, PI, 24.0, 40.0, 0.9, 3.0, 0.0, 1.0, 0.09)

func telan(c: int) -> void:
	var kaki: Vector2 = v.pl.global_position + Vector2(0, 1.0 - float(v.pl.z))
	v.muat(L.ATAS, J.KUMPUL, badan() + World.naik(Vector2(0, -8)), 15.0, 0.13, c, 0.0, 3.0, 7.0)
	v.muat(L.ATAS, J.AURA, kaki, 44.0, 0.9, c, 0.0, 10.0, 0.95, 0.12)
	v.muat(L.ATAS, J.GELOMBANG, kaki, 30.0, 0.4, c, 0.0, 0.55, 4.0, 0.40)
	for i in 14: v.butir(B.BARA, kaki + v.fx._disc(15.0), randf_range(0, 10), Vector2.ZERO, randf_range(28, 62), randf_range(0.7, 1.2), c, 2.0 if i % 3 == 0 else 1.0, 0.0, 0.6, randf_range(0.12, 0.45))
	v.cahaya(kaki, 80.0, Color(0.5, 1, 0.7) if c == P.JIWA else Color(0.4, 0.8, 1), 0.9, 1.0)

func naik(_tahap: int, besar: bool) -> void:
	if v.pl == null: return
	var p: Vector2 = v.pl.global_position
	var c: int = RANAH[GS.realm()]
	if not besar:
		v.muat(L.ATAS, J.PILAR, p, 9.0, 0.95, c)
		v.muat(L.ATAS, J.GELOMBANG, p, 52.0, 0.5, c, 0.0, 0.6, 5.0)
		v.muat(L.ATAS, J.GELOMBANG, p, 34.0, 0.4, c, 0.0, 0.6, 3.0, 0.46)      # nada kedua levelup.wav
		v.muat(L.ATAS, J.AURA, p, 46.0, 1.2, c, 0.0, 10.0, 0.9)
		_hujan_naik(p, 20, c)
		v.kejut(p, 80.0, 1.8, 0.4)
		v.cahaya(p, 120.0, Color(1, 0.85, 0.5), 1.4, 1.4)
		return
	# Terobosan ranah: momen terbesar. Hening sekejap, lalu tiang, tiga cincin di 0/140/280 md, formasi, dan hujan cahaya.
	v.henti(0.1)
	v.lambat(0.35, 0.55)
	v.kilat(0.75)
	v.trauma = 0.9
	v.muat(L.ATAS, J.BINTANG, p + World.naik(Vector2(0, -14)), 60.0, 0.4, c, 0.0, 0.2, 20.0)
	v.muat(L.ATAS, J.PILAR, p, 26.0, 2.6, c)
	v.muat(L.ATAS, J.PILAR, p, 9.0, 3.0, P.EMAS, 0.0, 0.0, 0.0, 0.1)
	v.muat(L.TANDA, J.FORMASI, p, 78.0, 4.2, c, 0.0, 0.55, 1.0)
	v.muat(L.TANAH, J.RETAK, p, 70.0, 7.0, c, 0.0, 12.0)
	for i in 3:
		v.muat(L.ATAS, J.GELOMBANG, p, 90.0 + 60.0 * i, 0.6, [c, P.EMAS, c][i], 0.0, 0.6, 9.0 - i, 0.14 * i)
		v.kejut(p, 150.0 + 60.0 * i, 4.0, 0.55, 0.14 * i)
	v.muat(L.ATAS, J.PUSAR, p, 70.0, 1.1, c, 0.0, 0.55, 1.0, 0.2)
	v.muat(L.ATAS, J.PUSAR, p, 100.0, 1.3, P.EMAS, 0.0, 0.55, -1.0, 0.35)
	v.muat(L.ATAS, J.AURA, p, 62.0, 3.4, c, 0.0, 13.0, 1.0, 0.2)
	_hujan_naik(p, 70, c)
	asap(p, 60.0, P.DEBU, 8, 1.2, 0.04)
	v.cahaya(p + World.naik(Vector2(0, -14)), 240.0, Color(1, 0.88, 0.6), 1.6, 2.4)

func _hujan_naik(p: Vector2, n: int, c: int) -> void:
	for i in n:
		var d := Vector2.from_angle(randf() * TAU) * randf_range(8, 20.0 + n) * v.pipih(0.6)
		v.butir(B.KEDIP if i % 4 == 0 else B.BARA, p + d, randf_range(0, 8), d.orthogonal() * 1.2, randf_range(50, 150), randf_range(0.9, 2.0), P.EMAS if i % 3 == 0 else c, 3.0 if i % 4 == 0 else (2.0 if i % 3 == 0 else 1.0), 0.0, 0.7, randf() * 0.012 * n)

func langit_menutup(_n: int) -> void:
	if v.pl == null: return
	var p: Vector2 = v.pl.global_position
	v.muat(L.TANDA, J.FORMASI, p, 62.0, 2.6, P.UNGU, 0.0, 0.55, 1.0)
	v.muat(L.ATAS, J.KUMPUL, p + World.naik(Vector2(0, -14)), 110.0, 2.3, P.UNGU, 0.0, 9.0, 26.0)
	v.muat(L.ATAS, J.GELOMBANG, p, 120.0, 0.7, P.UNGU, 0.0, 0.6, 5.0)      # gong
	v.kejut(p, 200.0, 3.0, 0.8)
	for i in 5: v.muat(L.ATAS, J.PETIR, p + Vector2(-150 + i * 75, -95 + randf_range(-20, 20)), 70.0, 0.22, P.UNGU, langit(randf_range(-0.5, 0.5)), 0.7, 2.0, 0.5 + 0.38 * i)
	v.guncang(3.0)

func gagal(ok: bool) -> void:
	if ok or v.pl == null: return
	v.muat(L.ATAS, J.GELOMBANG, badan(), 60.0, 0.5, P.DARAH, 0.0, 0.7, 5.0)
	v.pancar(18, B.KEPING, badan(), 8.0, P.UNGU, 0.0, PI, 110.0, 130.0, 1.4, 2.0)
	asap(v.pl.global_position, 30.0, P.ASAP, 5, 1.6)

func lava_letup(p: Vector2) -> void:
	v.muat(L.ATAS, J.LEDAK, p, 6.0, 0.4, P.API)
	v.pancar(3, B.BARA, p, 3.0, P.API, 0.0, PI, 14.0, 42.0, 1.4, 2.0, 0.0, 0.8, 0.1)
	v.kejut(p + World.naik(Vector2(0, -8)), 26.0, -1.2, 1.2)
