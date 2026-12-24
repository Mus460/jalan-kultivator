extends Node
## Perjalanan: memanggil Cloud Boat dan pulang ke sekte (syarat, ongkos, waktu), dan jalan otomatis. Dipasang main.gd sebagai node "Jalan".
## Kunjungan dicatat di GS.counts "kunjung_<daerah>", pulang gratis di "hari_pulang".
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const D := preload("res://logic/data.gd")
const N := 256
const DEKAT_PERAHU := 60.0
const PINGGIR := 4             # petak dari tepi yang dihindari, supaya tidak menyeberang tanpa sengaja

# ---------- Cloud Boat ----------
## Pulau lama dihitung berangkat dari Nine Veins Port, jadi pulau ke pelabuhan selalu gratis.
## Satu daerah satu jam lebih, setara jalan kaki: keliling kota dengan perahu tidak menambah untung dagang per hari. -> {batu, jam}
static func biaya(dari: String, ke: String) -> Dictionary:
	var jauh := Wil.jarak(dari if Wil.ada(dari) else Wil.PELABUHAN, ke if Wil.ada(ke) else Wil.PELABUHAN)
	if jauh == 0: return {"batu": 0, "jam": 0.0}
	var hemat := 1.0 - 0.1 * clampi(Sekte.bangunan.lv("dermaga") - 1, 0, 5)
	return {"batu": ceili((20 + 10 * jauh) * hemat), "jam": (1.5 + jauh) * hemat}

static func bayar(dari: String, ke: String) -> void:
	var b := biaya(dari, ke)
	GS.take_item("stone", mini(GS.stones, b.batu))
	World.tod += b.jam / 24.0
	if World.tod >= 1.0:
		World.tod -= 1.0
		World.day += 1

## Daerah yang pernah didatangi. Simpanan lama belum punya catatannya: dibaca dari misi, kisah, dan dagang yang hanya bisa terjadi di sana.
static func pernah(id: String) -> bool:
	if GS.counts.has("kunjung_" + id) or Sekte.lapak.s.buku.get(id, {}).has("_") or Sekte.lapak.s.nama.has(id): return true
	return D.QUESTS.slice(0, GS.quest).any(_lewat.bind(id)) or GS.sampingan.keys().any(func(k: String) -> bool: return GS.sampingan[k] < 0 and _lewat(D.SIDE[k], id))
static func _lewat(q: Dictionary, id: String) -> bool:
	return q.type == "go" and q.what == id or q.type in ["talk", "kill", "tempat"] and q.peta == id or q.npc != "" and q.lapor == id

## Alasan pemain belum bisa pergi dengan cara apa pun; "" = bebas.
func _tolak() -> String:
	if GS.tribulation: return "Tidak bisa pergi di tengah petir."
	if World.peta == "surga": return "Dari Heavenly Court cuma bisa pulang lewat Cloud Boat di gerbangnya."
	if Sekte.perang.bertempur(): return "Selesaikan dulu pertempurannya."
	return "Kamu sedang bertarung. Menjauh dulu dari musuh." if get_parent().ui.hud.bertarung() else ""

func tolak_layar(id: String) -> String:
	if id == World.peta: return "Kamu sudah di sini."
	var why := _tolak()
	if why != "": return why
	if not Wil.ada(World.peta):
		var pl := _pemain()
		if World.gerbang == Vector2.ZERO or pl == null or pl.position.distance_to(World.gerbang) > DEKAT_PERAHU: return "Dari pulau ini, berdirilah dekat Cloud Boat dulu."
	elif Sekte.bangunan.lv("dermaga") == 0: return "Bangun Cloud Dock di sektemu (butuh Main Hall tingkat 2). Sesudah itu Cloud Boat bisa dipanggil dari mana saja."
	if not get_parent().boleh_berlabuh(id):
		return "Kamu belum pernah ke sini. Datangi sekali dengan berjalan, sesudah itu bisa naik Cloud Boat." if Sekte.bangunan.lv("dermaga") > 0 else "Tanpa Cloud Dock, dari pulau cuma bisa ke Nine Veins Port. Dermaganya dibangun di sektemu."
	if not Sekte.samar.topeng().is_empty() and Sekte.pasar.tertutup_karavan(id): return "Perahunya membawa panji sektemu. Di sana penyamaranmu langsung ketahuan."
	var b := biaya(World.peta, id)
	return "Ongkosnya %d spirit stone, uangmu kurang." % b.batu if GS.stones < b.batu else ""

func tolak_pulang() -> String:
	if not Sekte.berdiri: return "Sektemu belum berdiri."
	if World.peta == Wil.RUMAH: return "Kamu sudah di rumah."
	var why := _tolak()
	return why if why != "" else "Pulang gratis sudah dipakai. Bisa lagi besok." if GS.counts.get("hari_pulang", 0) == World.day else ""

# ---------- jalan otomatis ----------
var _misi := false             # mengikuti misi, juga menyeberang daerah; false = ke satu titik peta
var _kisah := ""               # kisah sampingan yang diikuti; "" = misi utama
var _q := []                   # keadaan misi saat berangkat: begitu berganti, berhenti
var _petik := {}               # {id, peta, t, at}: tanaman atau bijih terdekat, dicari ulang tiap detik
var _tuju := Vector2.INF
var _lintas := Vector2.ZERO    # arah keluar bila tujuannya jalan ke daerah sebelah
var _keluar := false
var _cukup := 8.0              # sudah sampai pada jarak ini
var _jalur := PackedVector2Array()
var _i := 0
var _t := 0.0                  # detik sejak berangkat
var _cek := 0.0
var _macet := 0
var _lalu := Vector2.INF
var _tugas := -1
var _hasil := {}               # diisi utas lain: {jalur, untuk}
var _pl: Node2D

func _ready() -> void:
	add_to_group("jalan")
	Bus.game_started.connect(_dunia_baru)

func _exit_tree() -> void: if _tugas >= 0: WorkerThreadPool.wait_for_task_completion(_tugas)

func _pemain() -> Node2D:
	if not is_instance_valid(_pl): _pl = get_tree().get_first_node_in_group("player") as Node2D
	return _pl

func sedang() -> bool: return _misi or _tuju != Vector2.INF

func henti(kata := "") -> void:
	_misi = false
	_kisah = ""
	_tuju = Vector2.INF
	_jalur.clear()
	if kata != "": Bus.toast.emit(kata)

## Tombol dan kotak misi: berangkat, atau berhenti bila sedang berjalan.
func saklar() -> void:
	if sedang(): henti("Berhenti")
	else: ke_misi()

## Berjalan ke misi utama, atau ke kisah sampingan bila id-nya disebut.
func ke_misi(kisah := "") -> void:
	henti()
	if not _boleh(): return
	var t: Variant = sasaran(kisah)
	if t == null:
		Bus.toast.emit(tanpa_tujuan(kisah))
		return
	_misi = true
	_kisah = kisah
	_q = _tahap()
	_berangkat(t)

func ke_titik(p: Vector2) -> void:
	henti()
	if _boleh(): _berangkat(p)

func _boleh() -> bool:
	if GS.tribulation: Bus.toast.emit("Hindari petirnya dulu")
	return _pemain() != null and not _pl.dead and not GS.tribulation

func _tahap() -> Array: return [GS.quest, GS.sampingan_status(_kisah) if _kisah != "" else ""]
func _isi(kisah: String) -> Dictionary: return D.SIDE[kisah] if kisah != "" else GS._q()
func _siap(kisah: String) -> bool: return GS.sampingan_status(kisah) == "siap" if kisah != "" else GS.quest_ready()

## Tempat yang dituju sekarang, null bila tidak ada satu titik yang bisa ditunjuk.
func sasaran(kisah := "") -> Variant:
	var at: Variant = petik(kisah)
	if at != null: return at
	if kisah == "": return GS.quest_info().get("target")
	var di: String = GS._tempat_misi(D.SIDE[kisah], _siap(kisah))
	if di != "" and di != World.peta: return GS._arah_ke(di)
	for k: Dictionary in GS.kisah_berjalan(): if k.id == kisah: return k.target
	return null

## Tanaman atau bijih yang masih kurang untuk misi ini dan bisa dipetik di alam; "" bila tidak ada.
func _bahan(kisah: String) -> String:
	var q := _isi(kisah)
	if q.is_empty() or _siap(kisah) or q.peta != World.peta: return ""
	if q.type == "sword": return "ore" if GS.item_count("ore") < GS.sword_price().get("ore", 0) else ""
	return q.what if q.type == "collect" and q.what in World.HARVEST.values() else ""

## Titik bahan misi yang terdekat di peta ini, null bila tidak perlu atau tidak tumbuh di sini.
func petik(kisah := "") -> Variant:
	var id := _bahan(kisah)
	if id == "" or _pemain() == null: return null
	var o: int = World.HARVEST.find_key(id)
	var now := Time.get_ticks_msec()
	if _petik.get("id") == id and _petik.peta == World.peta:
		var ada: bool = _petik.at != null and World.obj[World.idx(_petik.at)] == o
		if ada and sedang() or now < _petik.t and (ada or _petik.at == null): return _petik.at      # selama berjalan sasarannya tidak berganti-ganti
	var at: Variant = null
	var bd := INF
	var i := World.obj.find(o)
	while i >= 0:
		var c := World.center(Vector2i(i % World.N, i / World.N))
		var d := c.distance_squared_to(_pl.position) * (1.0 if World.water[i] <= World.DEEP else 4.0)      # yang di air dalam harus direnangi: pilih bila jauh lebih dekat
		if d < bd: bd = d; at = c
		i = World.obj.find(o, i + 1)
	_petik = {"id": id, "peta": World.peta, "t": now + 1000, "at": at}
	return at

func tanpa_tujuan(kisah := "") -> String:
	var q := _isi(kisah)
	var id := _bahan(kisah)
	if id != "": return "%s tidak tumbuh di sini. Cari di daerah lain atau beli di pasar" % D.ITEMS[id].name
	return "Kamu sudah di wilayahnya. Cari di sekitar sini" if q.get("type", "") in ["kill", "collect"] else "Misi ini tidak menunjuk satu tempat. Baca keterangannya" if not q.is_empty() else "Tidak ada misi yang berjalan"

func _berangkat(t: Vector2) -> void:
	_t = 0.0
	_macet = 0
	_lalu = Vector2.INF
	_arahkan(t)

func _arahkan(t: Vector2) -> void:
	_tuju = t
	_keluar = false
	_lintas = Vector2.ZERO
	_cukup = 8.0
	if _misi:
		for s: String in World.masuk: if World.masuk[s] == t: _lintas = Vector2(get_parent().SISI[s])
		_cukup = 24.0
		if World.bos.values().has(t): _cukup = 210.0      # jangan diantar sampai ke mulutnya
		elif not _siap(_kisah) and _isi(_kisah).get("type", "") in ["kill", "collect"] and petik(_kisah) == null: _cukup = 110.0
	_hitung()

func _dunia_baru() -> void:
	_pl = null
	if not sedang(): return
	if not _misi or not World.sambung: return henti()
	_t = 0.0
	_macet = 0
	_lalu = Vector2.INF
	_keluar = false
	_lintas = Vector2.ZERO
	_tuju = Vector2.INF
	_jalur.clear()
	_cek = 0.0
	if World.lv_dasar > GS.stage + 6: henti("Jalan otomatis berhenti: daerah ini berbahaya. %s kalau tetap mau lewat" % ("Tekan " + Bus.tombol("jalan") if _kisah == "" else "Mulai lagi dari Jurnal"))

## Dibaca player.gd tiap langkah: arah yang ditekan seolah-olah oleh pemain.
func arah() -> Vector2:
	if not sedang() or _pemain() == null: return Vector2.ZERO
	var p := _pl.position
	if _keluar: return _lintas
	var r := 18.0 if _pl.z > 4.0 else 5.0
	while _i < _jalur.size():
		var w := _jalur[_i]
		var d := p.distance_to(w)
		if d > r and not (_i > 0 and d < r * 3.0 and (p - w).dot(w - _jalur[_i - 1]) > 0.0): return p.direction_to(w)      # terpeleset sedikit melewati belokan tetap dihitung sampai
		_i += 1
	return Vector2.ZERO

func _physics_process(dt: float) -> void:
	if _tugas >= 0 and WorkerThreadPool.is_task_completed(_tugas): _terima()
	if not sedang() or _pemain() == null: return
	_t += dt
	if _pl.dead or GS.tribulation or _misi and _tahap() != _q: return henti()
	if _pl._calm < _t - 0.05: return henti("Kamu diserang, jalan otomatis berhenti")
	_cek -= dt
	if _tuju != Vector2.INF and not _keluar:
		var jauh := _pl.position.distance_to(_tuju)
		if _lintas != Vector2.ZERO: _keluar = jauh < 20.0
		elif jauh < _cukup: return henti("Sampai")
		elif _tugas < 0 and not _jalur.is_empty() and _i >= _jalur.size():
			return henti("Sampai" if jauh < _cukup + 40.0 else "Dari sini tidak ada jalan kering. Berenang atau terbang ke sana")
	if _cek > 0.0: return
	_cek = 0.5
	if _misi and not _keluar:
		var t: Variant = sasaran(_kisah)
		if t == null: return henti("Sampai di " + D.PETA[World.peta].nama if not _isi(_kisah).type in ["kill", "collect"] else tanpa_tujuan(_kisah))
		if _tuju == Vector2.INF or _tuju.distance_to(t) > 40.0: return _arahkan(t)
	if _tugas >= 0: return
	_macet = _macet + 1 if _pl.position.distance_to(_lalu) < 6.0 else 0
	_lalu = _pl.position
	if _macet >= 8: henti("Jalannya terhalang. Lewati sendiri sebentar")
	elif _macet == 2 or _macet == 5: _hitung()

## Pencarian jalan memakan puluhan milidetik, jadi dikerjakan utas lain dari salinan dunia.
func _hitung() -> void:
	if _tugas >= 0: return      # hasilnya basi: _terima menghitung lagi
	var w := {}
	for a: String in ["cliff", "solid", "obj", "ground", "water", "wall", "burn", "ice"]: w[a] = World.get(a).duplicate()
	var orang := World.npcs.filter(func(n: Dictionary) -> bool: return not n.get("ikut", false)).map(func(n: Dictionary) -> Vector2i: return World.tile(n.pos))
	var dari := _pemain().position
	var ke := _tuju
	var untuk := [World.peta, ke]
	_tugas = WorkerThreadPool.add_task(func() -> void: _hasil = {"jalur": cari(w, orang, dari, ke), "untuk": untuk}, false, "mencari jalan")

func _terima() -> void:
	WorkerThreadPool.wait_for_task_completion(_tugas)
	_tugas = -1
	if _tuju == Vector2.INF: return
	if _hasil.untuk != [World.peta, _tuju]: return _hitung()
	_jalur = _hasil.jalur
	_i = 0
	if _jalur.is_empty(): henti("Tidak ada jalan ke sana")

## Titik-titik belok dari satu tempat ke tempat lain, atau ke tempat terdekat yang terjangkau. Tidak menyentuh World selain tetapannya.
static func cari(w: Dictionary, orang: Array, dari: Vector2, ke: Vector2) -> PackedVector2Array:
	var g := AStarGrid2D.new()
	g.region = Rect2i(0, 0, N, N)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	var lewat := [World.O.NONE, World.O.HERB, World.O.LOTUS, World.O.FLAMEFLOWER]
	var a := Vector2i(dari / 16.0)
	var b := Vector2i(ke / 16.0)
	for i in N * N:
		var t := Vector2i(i % N, i / N)
		var air: float = 0.0 if w.ground[i] == World.G.BRIDGE or w.ice[i] > 0.0 else w.water[i]
		if w.cliff[i] or w.solid[i] or w.wall[i] > 0.0 or w.burn[i] > 0.0 or w.ground[i] == World.G.LAVA or air > 0.6 or not w.obj[i] in lewat \
			or mini(mini(t.x, t.y), N - 1 - maxi(t.x, t.y)) < PINGGIR: g.set_point_solid(t)
		elif air > World.SHALLOW: g.set_point_weight_scale(t, 1.8)
	for t: Vector2i in orang: if maxi(absi(t.x - b.x), absi(t.y - b.y)) > 2: g.set_point_solid(t)
	a = _terbuka(g, a, dari)
	b = _terbuka(g, b, ke)
	var out := PackedVector2Array()
	if a.x < 0 or b.x < 0: return out
	var id := g.get_id_path(a, b, true)
	if id.is_empty(): return out
	var i := 0
	out.append(World.center(id[0]))
	while i < id.size() - 1:      # tarik lurus sejauh yang lapang
		var j := mini(i + 40, id.size() - 1)
		while j > i + 1 and not _lapang(g, World.center(id[i]), World.center(id[j])): j = i + maxi(1, (j - i) * 2 / 3)
		out.append(World.center(id[j]))
		i = j
	return out

## Petak terbuka terdekat dari titik p, (-1, -1) bila tidak ada.
static func _terbuka(g: AStarGrid2D, t: Vector2i, p: Vector2) -> Vector2i:
	for r in 14:
		var best := Vector2i(-1, -1)
		var bd := INF
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				var q := t + Vector2i(x, y)
				if maxi(absi(x), absi(y)) != r or not g.is_in_boundsv(q) or g.is_point_solid(q): continue
				var d := World.center(q).distance_squared_to(p)
				if d < bd: bd = d; best = q
		if best.x >= 0: return best
	return Vector2i(-1, -1)

static func _lapang(g: AStarGrid2D, a: Vector2, b: Vector2) -> bool:
	var n := ceili(a.distance_to(b) / 7.0)
	var s := a.direction_to(b).orthogonal() * 6.5
	for k in n + 1:
		var p := a.lerp(b, float(k) / n)
		for q: Vector2 in [p + s, p - s]:
			var t := Vector2i(q / 16.0)
			if g.is_point_solid(t) or g.get_point_weight_scale(t) > 1.0: return false
	return true
