extends "res://tests/test_dao_aksi.gd"
## Keseimbangan pohon jurus dan bos (JURUS.md bagian 5). Pecah menjadi bagian supaya bisa jalan bersamaan:
##   WAKTU=600 ./run.sh headless --fixed-fps 60 -s res://tests/test_seimbang.gd -- --bagian=susunan|senjata|dao|bos|jurus [--hanya=a,b] [--tahap=57] [--kali=3] [--elak=0.6]
const SUSUNAN := {"phoenix": ["api", "golok"], "winter": ["es", "pedang"], "thunder": ["petir", "tombak"], "gale": ["angin", "busur"], "mountain": ["tanah", "palu"], "nether": ["api", "belati"]}
const TAHAP := [1, 9, 21, 30, 45, 57, 84]
const BARANG := {"pedang": "ped", "golok": "gol", "tombak": "tom", "palu": "pal", "kipas": "kip", "busur": "bus", "belati": "bel", "kecapi": "kec"}
const Aktif := preload("res://logic/jurus/aktif.gd")
const BATAS_DAYA := 1.8      # kali anggaran; boneka diam yang dipukul tepat waktu membesar-besarkan pohon, lawan bos bedanya jauh lebih kecil
var pukul := 0.0      # luka patokan musuh: bagian darah pemain tanpa pohon

func arg(k: String, def := "") -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--%s=" % k): return a.substr(k.length() + 3)
	return def
func ada(k: String) -> bool: return "--" + k in OS.get_cmdline_user_args()

func _initialize() -> void:
	await process_frame
	W = root.get_node("World"); GS = root.get_node("GS"); bus = root.get_node("Bus")
	_setup()
	ak = cb.get("dao")
	GS.save_path = "user://uji_seimbang_%d.json" % OS.get_process_id()
	var sfx := root.get_node("Sfx")
	for x: String in ["_hurt", "_die"]: sfx._streams["uji" + x] = sfx._streams["hit"]
	for x: Node in [ak, cb.jurus, cb.senjata]: x.set_physics_process(false)
	for b: String in arg("bagian", "susunan,senjata,dao,bos").split(","):
		print("-- ", b)
		await call("_u_" + b)
	for x: String in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	print("LULUS" if fails == 0 else "GAGAL %d" % fails)
	quit(mini(fails, 1))

## Banyak langkah berjalan dalam satu bingkai mesin: jumlah musuh dekat harus dihitung ulang tiap langkah.
func jalan(sec: float, musuh := false) -> void:
	for i in maxi(1, int(sec / DT)):
		GS.dao._dekat_bingkai = -1
		super.jalan(DT * 1.01, musuh)

# ---------------------------------------------------------------- pemain yang wajar
## Kemajuan sampai misi ke-q: bos, Dao Fruit, dan bab dihitung GS.dao.jatah() dari sini.
func _maju_misi(q: int) -> void:
	GS.quest = q
	GS.counts = {}
	GS.bendera = {}
	for x: Dictionary in GS.D.QUESTS.slice(0, q):
		if x.type == "kill": GS.counts[x.what] = 1
		for m in RegEx.create_from_string("buah_dao_\\d+").search_all(str(x.done)): GS.bendera[m.get_string()] = true

## Misi yang sedang dikerjakan orang setahap itu.
func _misi_tahap(s: int) -> int:
	for i in GS.D.QUESTS.size(): if GS.D.QUESTS[i].type == "stage" and GS.D.QUESTS[i].goal >= s: return i
	return GS.D.QUESTS.size()

func _orang(s: int, akar: String, senjata: String, q := -1) -> void:
	_bersih()
	cb.jurus.bersih(); cb.senjata.terbang.clear(); cb.medan.clear(); cb.sumber = {}
	mobs._down = false; mobs.player = pl; mobs.tamu = false
	GS.root_element = akar
	GS.stage = s
	_maju_misi(q if q >= 0 else _misi_tahap(s))
	GS.sword = 10 + (s - 24) / 3 if s >= 24 else mini(10, s / 2)      # patokan test_ranah.gd dan bot_jujur.gd
	GS.skills = {akar: 1}
	for id: String in GS.D.SKILLS:
		if s >= GS.D.SKILLS[id].stage: GS.skills[id] = 6 if s >= 24 else clampi(s / 5, 1, 4)
	while not GS.skill_price(akar).is_empty() and GS.skill_price(akar).stage <= s and GS.skills[akar] < (99 if s >= 24 else s / 3): GS.skills[akar] += 1
	var tk := clampi(1 + (s - 24) / 12, 1, 5)
	GS.alat = {"senjata": "%s%d" % [BARANG[senjata], tk], "siaga": "", "jubah": "jub%d" % tk if s >= 24 else "", "jimat": "jim%d" % mini(4, tk) if s >= 24 else ""}
	GS.dao.baru()
	GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
	W.tod = 0.4
	pl._pasang_senjata()

func _pohon(nama: String) -> void:
	GS.dao.terapkan(nama)
	GS.hp = GS.max_hp(); GS.qi = GS.max_qi()

## Lima petak: jurus pohon yang paling keras per detik, sisanya jurus lama.
func _petak() -> Array:
	var isi := {}
	for id: String in GS.dao.jurus_terbuka():
		if GS.dao.dilarang(id) or not Aktif.senjata(id) in ["", GS.jenis_senjata()]: continue
		isi[id] = Aktif.kali(id, GS)
	for id: String in GS.skills: if not GS.dao.dilarang(id): isi[id] = GS.skill_mult(id)
	var out := isi.keys()
	out.sort_custom(func(a: String, b: String) -> bool: return isi[a] / _jeda(a) > isi[b] / _jeda(b))
	return out.slice(0, 5)
func _jeda(id: String) -> float: return Aktif.AKTIF[id].cd if Aktif.AKTIF.has(id) else GS.D.SKILLS[id].cd
func _qi(id: String) -> float: return (Aktif.AKTIF[id].qi if Aktif.AKTIF.has(id) else GS.D.SKILLS[id].qi) * (1.0 - GS.dao.n("ongkos") - GS.dao.n(Aktif.cabang(id) + "_ongkos"))

## Satu bingkai menyerang: tebas terus, jurus disisipkan sesudah tebasan mendarat.
func _serbu(petak: Array) -> void:
	var busur: bool = pl._jenis == "busur"
	pl._hold_attack = not busur or cb.senjata.tarikan(maxf(0.0, pl._tarik)) < 2
	if pl._cast_t > 0.0: return
	if busur and pl._tarik > 0.0 or pl._atk_t > 0.0 and not pl._atk_hit: return
	if pl._atk_t <= 0.0 and pl._combo_t > 0.0 and pl._combo_t < 0.25: return pl.attack()      # satu jurus di sela tebasan, supaya pukulan penutup tetap sampai
	for id: String in petak: if pl.cooldowns.get(id, 0.0) <= 0.0 and GS.qi >= _qi(id): return pl.cast(id)
	if pl._atk_t <= 0.0: pl.attack()

func _jarak() -> float: return 110.0 if GS.jenis_senjata() in ["busur", "kecapi"] else 18.0

## Lawan latihan: bos diam yang memukul tiap 1,6 detik; tiap pukulan ketiga dihindari tepat waktu.
func _latih(n: int, darah: float, bagian: float, lama: float, obat := true) -> Dictionary:
	await process_frame      # "pecah_beku" ditunda sampai akhir bingkai mesin; sisa percobaan lalu dibuang di sini
	var foes := []
	for i in n:
		var e: Node2D = mobs.spawn("golem", W.spawn + Vector2.from_angle(i * 0.75 * (1 if i % 2 else -1)) * (_jarak() + 13.0 + 6.0 * (i / 3)), GS.stage)
		e.d = e.d.duplicate(); e.d.res = {}; e.laku = "uji"; e.kind = "uji"
		e.is_boss = n == 1; e.max_hp = darah / n; e.hp = e.max_hp; e.state = 2; e.face = Vector2.LEFT
		foes.append([e, e.position])
	var petak := _petak()
	var h := {"t": lama, "mati": false, "obat": 0, "keras": 0.0}
	var ke := 0
	pl.move_override = Vector2.ZERO
	for i in int(lama / DT):
		var hidup := foes.filter(func(f: Array) -> bool: return is_instance_valid(f[0]) and not f[0].dead)
		if hidup.is_empty(): h.t = i * DT; break
		pl.aim_override = hidup[0][0].position
		if i % 96 == 95:
			ke += 1
			if ke % 3 == 0:
				pl.move_override = Vector2.UP
				pl.dash()
				pl.move_override = Vector2.ZERO
			cb.sumber = {"dari": hidup[ke % hidup.size()][0]}
			pl.hurt(pukul * bagian * (1.0 if obat else 1.0 + i * DT / 12.0), "phys", hidup[0][0].position)
			cb.sumber = {}
			if pl.dead or GS.hp <= 0.0: h.t = i * DT; h.mati = true; break
			if obat and GS.hp < GS.max_hp() * 0.2 and not GS.dao.dilarang("pil"): GS.hp = GS.max_hp() * 0.7; h.obat += 1
			elif obat and GS.hp < GS.max_hp() * 0.12: GS.hp = GS.max_hp() * 0.28; h.obat += 1
			if not obat: h.keras = 1.0 + i * DT / 12.0
		_serbu(petak)
		var beku := hidup.filter(func(f: Array) -> bool: return f[0].freeze_t > 0.15).size()
		jalan(DT * 1.01)
		if beku > hidup.filter(func(f: Array) -> bool: return is_instance_valid(f[0]) and f[0].freeze_t > 0.15).size(): await process_frame
		if pl._dash_t <= 0.0: pl.position = pl.position.move_toward(W.spawn, 3.0)
		pl.vel = Vector2.ZERO
		for f: Array in hidup:
			var e: Node2D = f[0]
			if not is_instance_valid(e) or e.dead: continue
			e.position = f[1]; e.vel = Vector2.ZERO; e.state = 2
			e._status(DT)
			e.face = e.face.rotated(clampf(e.face.angle_to(e.position.direction_to(pl.position)), -3.0 * DT, 3.0 * DT))
	h.sisa = foes.reduce(func(a: float, f: Array) -> float: return a + (f[0].hp if is_instance_valid(f[0]) and not f[0].dead else 0.0), 0.0) / darah
	return h

## [satu lawan, enam lawan, tahan] sesudah siapkan(). Daya = serangan patokan per detik; tahan = sekeras apa pukulan (10% darah patokan, naik terus) sampai tumbang tanpa pil.
func _ukur(siapkan: Callable, s: int) -> Array:
	var out := [0.0, 0.0, 0.0]
	var dasar := 10.0 * pow(1.2, s) * (1.0 + 0.1 * (10 + (s - 24) / 3 if s >= 24 else mini(10, s / 2)))
	for x in 5:      # satu lawan rata-rata tiga benih: jurus besar sedikit pukulannya, hasilnya melompat
		var i := maxi(0, x - 2)
		seed(11 + x)
		siapkan.call()
		pukul = 100.0 * pow(1.2, s)
		var darah: float = dasar * (720.0 + 36.0 * s if i == 1 else 300.0 + 48.0 * s)      # terlalu tipis: habis oleh salvo pembuka; terlalu tebal: habis oleh api yang membakar persen darah
		var h: Dictionary = await _latih(6 if i == 1 else 1, darah * (1e3 if i == 2 else 1.0), [0.07, 0.07, 0.1][i], [90.0, 90.0, 180.0][i], i < 2)
		out[i] += h.keras if i == 2 else darah * (1.0 - h.sisa) / h.t / dasar / (3.0 if i == 0 else 1.0)
	return out
func _anggaran(s: int) -> float: return 1.0 + 0.9 * s / 84.0

func _u_susunan() -> void:
	for nama: String in arg("hanya", ",".join(SUSUNAN.keys())).split(","):
		for s: int in TAHAP:
			var x: Array = SUSUNAN[nama]
			var a : Array = await _ukur(func() -> void: _orang(s, x[0], x[1]), s)
			var b : Array = await _ukur(func() -> void: _orang(s, x[0], x[1]); _pohon(nama), s)
			print("%-9s tahap %2d poin %3d  satu %5.1f x%.2f  ramai %5.1f x%.2f  tahan %5.1f x%.2f  anggaran x%.2f" % [nama, s, GS.dao.jatah(), a[0], b[0] / a[0], a[1], b[1] / a[1], a[2], b[2] / a[2], _anggaran(s)])
			var daya := sqrt(b[0] / a[0] * b[1] / a[1]) / _anggaran(s)
			ok(daya > 0.75 and daya < BATAS_DAYA, "%s tahap %d: daya %.2f x anggaran" % [nama, s, daya])
			ok(b[2] / a[2] > 0.8 and b[2] / a[2] / _anggaran(s) < BATAS_DAYA, "%s tahap %d: ketahanan %.2f x anggaran" % [nama, s, b[2] / a[2] / _anggaran(s)])

# ---------------------------------------------------------------- bagian pohon
## Isi cabang sebanyak poin itu menuju dao ke-n dari kiri, dengan cara yang sama seperti susunan siap pakai.
func _isi(c: String, poin: int, dao := 0) -> void:
	var d := _dao(c)
	while poin > 0:
		var id: String = GS.dao._berikut(c, GS.dao._jalan(d[dao]) if dao < d.size() else [], poin, {c: 1, GS.root_element: 1, GS.jenis_senjata(): 1})
		if id == "": break
		GS.dao._ambil(id)
		poin -= GS.dao.harga(id)
	GS.dao._berubah()
	GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
func _dao(c: String) -> Array:
	var d: Array = GS.dao.simpul().keys().filter(func(id: String) -> bool: return GS.dao.simpul()[id].cabang == c and GS.dao.simpul()[id].j == "dao")
	d.sort_custom(func(a: String, b: String) -> bool: return GS.dao.simpul()[a].at.x < GS.dao.simpul()[b].at.x)
	return d

func _u_senjata() -> void:
	var tahap := int(arg("tahap", "45"))
	var polos := {}
	for poin: int in [0, 20]:
		for j: String in BARANG:
			for n: int in ([0] if poin == 0 else [0, 1]):
				var h : Array = await _ukur(func() -> void: _orang(tahap, "api", j); if poin: _isi(j, poin, n), tahap)
				if poin == 0: polos[j] = h
				print("%-7s %2d poin jalan %d  satu %5.1f (x%.2f)  ramai %5.1f (x%.2f)  tahan %5.1f (x%.2f)" % [j, poin, n, h[0], h[0] / polos[j][0], h[1], h[1] / polos[j][1], h[2], h[2] / polos[j][2]])
				if poin: ok(sqrt(h[0] / polos[j][0] * h[1] / polos[j][1]) > 0.85 and sqrt(h[0] / polos[j][0] * h[1] / polos[j][1]) < 1.8, "%s %d poin jalan %d tidak mati dan tidak merajai" % [j, poin, n])
	# satu sasaran saja: busur dan kecapi berdiri jauh, jadi angka kerumunannya tidak sebanding
	var satu := polos.values().map(func(h: Array) -> float: return h[0])
	var rata: float = satu.reduce(func(a: float, b: float) -> float: return a + b) / satu.size()
	for j: String in polos: ok(absf(polos[j][0] / rata - 1.0) < 0.2, "%s tanpa pohon %.2f x rata-rata senjata" % [j, polos[j][0] / rata])

const PENDUKUNG := {"sukma_27": ["sukma_02"], "es_21": ["es_09", "es_17"]}      # simpul yang memberi keadaan yang ditunggu daonya
## Nilai tiap dao: jalannya saja dibandingkan jalan yang sama ditambah dao itu.
func _u_dao() -> void:
	var tahap := int(arg("tahap", "57"))
	var semua: Array = GS.dao.simpul().keys().filter(func(id: String) -> bool: return GS.dao.simpul()[id].j == "dao" and GS.dao.simpul()[id].cabang != "gabungan")
	if arg("hanya") != "": semua = semua.filter(func(id: String) -> bool: return arg("hanya").split(",").has(id.get_slice("_", 0)) or arg("hanya").split(",").has(id))
	for id: String in semua:
		var c: String = GS.dao.simpul()[id].cabang
		var jalan_: Array = GS.dao._jalan(id)
		for j: String in GS.dao.simpul(): if GS.dao.simpul()[j].j == "jurus" and str(GS.dao.simpul()[id].e).contains('"%s"' % GS.dao.simpul()[j].jurus): jalan_ += GS.dao._jalan(j)
		jalan_ += PENDUKUNG.get(id, [])
		var pakai := func(dengan: bool) -> void:
			_orang(tahap, c if c in Aktif.UNSUR else "api", c if BARANG.has(c) else "pedang")
			for x: String in jalan_: if x != id or dengan: if GS.dao.punya(x) == 0: GS.dao._ambil(x)
			GS.dao._berubah()
			GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
		var a : Array = await _ukur(pakai.bind(false), tahap)
		var b : Array = await _ukur(pakai.bind(true), tahap)
		var kali := range(3).map(func(i: int) -> float: return b[i] / a[i])
		print("%-10s %-30s satu %5.1f x%.2f  ramai %5.1f x%.2f  tahan %5.1f x%.2f" % [id, GS.dao.simpul()[id].n, a[0], kali[0], a[1], kali[1], a[2], kali[2]])
		# pendamping, murid, dan peluru yang bisa ditangkis tidak ada di sini
		var luar: bool = ["murid_daya", "tangkis"].any(func(x: String) -> bool: return str(GS.dao.simpul()[id].e).contains(x))
		ok((luar or kali.max() >= 1.03) and sqrt(kali[0] * kali[1]) < 2.2, "%s ada gunanya dan tidak merajai: %.2f" % [id, kali.max()])

# ---------------------------------------------------------------- bos
## bos -> [misi, tahap pemain di sana, tingkat bos]
const BOS := {"wolfking": ["raja", 9, 8], "karam": ["karam", 10, 9], "bayu_duel": ["duel", 12, 12], "ambar": ["ambar", 13, 13], "naga": ["naga", 15, 15], "cacing": ["cacing", 16, 17], "permaisuri": ["permaisuri", 21, 21], "arga": ["arga", 24, 24],
	"shuo_duel": ["final", 33, 36], "wuming": ["wuming", 51, 57], "yanzhuo": ["matahari_terbenam", 57, 61], "lingxiao": ["lingxiao", 81, 83], "yuncang": ["yuncang", 81, 84]}

func _u_bos() -> void:
	var kali := int(arg("kali", "2"))
	for k: String in arg("hanya", ",".join(BOS.keys())).split(","):
		var baris := ""
		var lama := []
		for nama: String in arg("susun", "polos," + ",".join(SUSUNAN.keys())).split(","):
			var menang := 0
			var t := 0.0
			var pil := 0
			for i in kali:
				seed(i * 31 + 5)
				_orang(BOS[k][1], SUSUNAN[nama][0] if SUSUNAN.has(nama) else "api", SUSUNAN[nama][1] if SUSUNAN.has(nama) else "pedang", GS.D.misi(BOS[k][0]))
				if SUSUNAN.has(nama): _pohon(nama)
				var h: Dictionary = await _duel(k, BOS[k][2])
				menang += int(h.menang); t += h.t / kali; pil += h.pil
				if ada("rinci"): print("   ", k, " ", nama, " ", h)
			baris += "  %s %d/%d %.0fd %.1fp" % [nama, menang, kali, t, float(pil) / kali]
			if nama == "polos": ok(menang > 0 or BOS[k][1] > 24, "%s tanpa pohon tetap bisa dikalahkan" % k)
			else:
				lama.append(t)
				ok(menang * 2 >= kali, "%s: %s menang %d dari %d" % [k, nama, menang, kali])
		print("%-10s%s" % [k, baris])
		lama.sort()
		# bot ini tidak pernah ragu: bot_jujur.gd butuh kira-kira tiga kali waktunya untuk Ambar dan cacing, jadi batas bawahnya di bab awal lebih rendah dari 45 detik
		if lama.size() == SUSUNAN.size(): ok(lama[3] >= (25.0 if BOS[k][1] <= 24 else 35.0) and lama[2] <= 110.0, "%s: lama tengah %.0f sampai %.0f detik" % [k, lama[2], lama[3]])

func _duel(kind: String, lv: int) -> Dictionary:
	var elak := float(arg("elak", "0.6"))
	if kind == "cacing": W.ground.fill(W.G.SAND)
	if kind == "naga": pool(0.5)
	GS.inv = {"p_heal2": 8, "p_qi2": 4} if GS.stage >= 24 else {"p_heal": 6, "p_qi": 4}
	GS.jeda_pil = 0.0
	var e: Node2D = mobs.spawn(kind, W.spawn + Vector2(130, 0), lv)
	e.provoke()
	GS.counts.erase(kind)
	var h := {"menang": false, "t": 0.0, "pil": 0, "berat": 0.0, "sisa": 1.0}
	var petak := _petak()
	var sudah := {}
	var goyang := Vector2.ZERO
	var sisi := 1.0
	var hp: float = GS.hp
	while h.t < 240.0 and not pl.dead:
		if not is_instance_valid(e) or e.dead or e.get("_kalah") != null and e._kalah >= 0.0: h.menang = true; break
		h.t += DT
		GS.jeda_pil = maxf(0.0, GS.jeda_pil - DT)
		h.berat = maxf(h.berat, (hp - GS.hp) / GS.max_hp())
		h.sisa = e.hp / e.max_hp
		var i := roundi(h.t / DT)
		if i % 9 == 0: goyang = Vector2.from_angle(randf() * TAU) * randf_range(0.0, 9.0)
		var to: Vector2 = e.position - pl.position
		var dekat: float = e.hit_dist(pl.position)
		if dekat > 1e5: dekat = to.length()
		var jauh := _jarak()
		pl.aim_override = e.position + goyang
		var mv := to.normalized() if dekat > jauh else -to.normalized() * 0.6 if dekat < jauh * 0.4 and jauh > 50.0 else to.orthogonal().normalized() * 0.35 * sisi
		if pl._tarik >= 0.0: mv = Vector2.ZERO      # tarik sambil diam
		for x: Node2D in mobs.list:      # hindari serangan yang hampir lepas
			if x.dead or x.state != 3 or x.t > 0.2: continue
			var kunci := "%d %d" % [x.get_instance_id(), int((h.t + x.t) * 4.0)]
			if sudah.has(kunci): continue
			sudah[kunci] = true
			if randf() < elak and pl.position.distance_to(x.position) < 200.0:
				sisi = -sisi
				pl.move_override = (pl.position - x.position).normalized().rotated(1.3 * sisi)
				pl.dash()
		for m in cb.marks:
			if m.c.g > 0.9: mv = pl.position.direction_to(m.p) if m.p.distance_to(pl.position) > m.r * 0.6 else Vector2.ZERO
			elif m.p.distance_to(pl.position) < m.r + 6.0: mv = (pl.position - m.p).normalized()
		if dekat < jauh + 14.0 or pl._tarik >= 0.0: _serbu(petak)
		else:
			pl._hold_attack = false
			if dekat < 190.0 and i % 20 == 0: for id: String in petak: if pl.cooldowns.get(id, 0.0) <= 0.0 and GS.qi >= _qi(id): pl.cast(id); break
		pl.move_override = mv
		if GS.hp < GS.max_hp() * 0.4 and GS.jeda_pil <= 0.0 and GS.use_pill("p_heal"): h.pil += 1
		if GS.qi < 25.0: GS.use_pill("p_qi")
		hp = GS.hp
		var beku: bool = e.freeze_t > 0.15
		jalan(DT * 1.01, true)
		if beku: await process_frame
	pl._hold_attack = false
	return h

## Tiap jurus sendirian: luka per detik jeda dan per rapalan, dalam serangan patokan.
func _u_jurus() -> void:
	for id: String in GS.D.SKILLS.keys() + Aktif.AKTIF.keys():
		var baris := ""
		for s: int in [12, 45, 84]:
			for n: int in [1, 6]:
				seed(3)
				var c := Aktif.cabang(id)
				_orang(s, c if c in Aktif.UNSUR else "api", c if BARANG.has(c) else "pedang")
				var foes := []
				for i in n: foes.append(sasaran(Vector2.from_angle(i * 0.75 * (1 if i % 2 else -1)) * (_jarak() + 18.0 + 6.0 * (i / 3)), "wolf", s))
				for e: Node2D in foes: e.is_boss = n == 1; e.max_hp = GS.atk() * 1e4; e.hp = e.max_hp; e.state = 2; e.d.mass = 1e6
				pl.move_override = Vector2.ZERO; pl.aim_override = foes[0].position
				if Aktif.AKTIF.has(id) and not id in GS.dao.jurus_terbuka(): GS.dao._punya[GS.dao.simpul().keys().filter(func(x: String) -> bool: return GS.dao.simpul()[x].get("jurus", "") == id)[0]] = 1
				GS.dao._angka = {}
				pl.cast(id)
				for f in int(maxf(6.0, _jeda(id)) / DT):
					jalan(DT * 1.01)
					for e: Node2D in foes: e.vel = Vector2.ZERO; e.state = 2
				var x: float = foes.reduce(func(a: float, e: Node2D) -> float: return a + luka(e), 0.0) / GS.atk()
				baris += "  t%d/%d %6.1f (%5.1f/d)" % [s, n, x, x / (_jeda(id) + (0.24 if _jeda(id) < 1.0 else 0.0))]
		print("%-9s%s" % [id, baris])
