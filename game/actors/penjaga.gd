extends Node2D
## Murid yang menjaga pinggiran rumah: Fang Yu dan Qiao Qiao yang bertugas "jaga" di Morning Dew, lalu Sekte.murid.penjaga() di Cloudrest.
## Monster yang mereka usir tidak menjatuhkan apa pun di tanah; hasilnya dihitung per hari (rintis TUGAS.jaga, murid._hasil_jaga) supaya tidak bisa dipanen.
const Pendamping := preload("res://actors/pendamping.gd")
const KITA := Color("4fc3b0")

class Penjaga extends Pendamping:
	const LIHAT := 170.0
	const PUKUL := 5.0      # pukulan untuk monster biasa
	var no: Variant          # id tokoh pulau (String) atau nomor murid
	var _pos_t := 0.0

	func _ready() -> void:
		add_to_group("bayang")
		transform = World.tegak(position)
		_asap = 0.0

	func _physics_process(dt: float) -> void:
		if not World.ready_data() or _pemain() == null: return
		_jeda -= dt
		_atk_t -= dt
		_asap += dt * 2.5
		_pos_t -= dt
		_pikir -= dt
		if _pikir <= 0.0:
			_pikir = 0.2
			_musuh = _cari_musuh()
		if _musuh: _tuju = _musuh.position
		elif _pos_t <= 0.0 or _macet > 1.4:
			_pos_t = randf_range(6.0, 12.0)
			_macet = 0.0
			var p := pos_jaga(_pl.position)
			if p != HAMPA:
				_tuju = p
				if position.distance_to(_pl.position) > 600.0 and p.distance_to(_pl.position) > 320.0: position = p      # dua-duanya di luar layar
		if _musuh and is_instance_valid(_musuh) and _musuh.hit_dist(position) <= 24.0:
			_tuju = HAMPA
			if _jeda <= 0.0: _serang()
		_gerak(dt, 40.0, false)
		_n.pos = position
		queue_redraw()

	## Satu titik di garis luar rumah, sedekat mungkin dengan pemain supaya penjaganya terlihat bekerja.
	static func pos_jaga(dekat: Vector2) -> Vector2:
		var best := HAMPA
		for k in 12:
			var p := World.pinggir(randf())
			if World._box(p, 6.0, false) or World.depth_at(p) > World.SHALLOW: continue
			if best == HAMPA or p.distance_to(dekat) < best.distance_to(dekat): best = p
		return best

	## Buruan misi pemain dibiarkan, juga bos.
	func _cari_musuh() -> Node2D:
		var out: Node2D
		var best := LIHAT
		var misi: Array = GS.buruan()
		for e in get_tree().get_nodes_in_group("enemies"):
			if e.dead or e.is_boss or e.kind in misi or not World.aman(e.position, 14 * 16.0): continue
			var d: float = e.hit_dist(position)
			if d < best: best = d; out = e
		return out

	func _serang() -> void:
		facing = position.direction_to(_musuh.position)
		_jeda = randf_range(0.7, 1.0)
		_atk_t = 0.3
		Sfx.play("swing_1", position, -9.0)
		_musuh.diusir(_musuh.max_hp / PUKUL, facing * 60.0)

func _ready() -> void:
	y_sort_enabled = true
	Bus.sekte_berubah.connect(_sinkron)
	Bus.warga_berubah.connect(_sinkron)
	_sinkron.call_deferred()

func _sinkron() -> void:
	var mau := {}
	for n: Dictionary in World.npcs: if n.has("jaga"): mau[n.id] = n
	if World.peta == GS.D.Wil.RUMAH: for m: Dictionary in Sekte.murid.penjaga(): mau[m.no] = {}
	for a: Penjaga in get_children():
		if mau.has(a.no): a._n = mau[a.no]; mau.erase(a.no)
		else: a.queue_free()
	for no: Variant in mau:
		var a := Penjaga.new()
		a.no = no
		a._n = mau[no]
		a._tex = Art.tex(GS.D.NPCS[no].art) if no is String else Art.tex("o_murid_%s%d" % [Sekte.murid.satu(no).jk, 1 + int(no) % 3])
		if not no is String:
			a.material = ShaderMaterial.new()
			a.material.shader = preload("res://actors/ramai.gdshader")
			a.kain = KITA
		var p := Penjaga.pos_jaga(World.spawn)
		a.position = a._n.get("pos", p if p != Vector2.INF else World.spawn)
		add_child(a)
