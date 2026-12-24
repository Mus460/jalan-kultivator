extends Node2D
## Murid bertugas "ikut" (paling banyak Sekte.murid.REGU_IKUT): berjalan dan bertarung di samping pemain seperti pendamping cerita.
const Anggota := preload("res://actors/murid_ikut.gd")

func _ready() -> void:
	y_sort_enabled = true
	Bus.sekte_berubah.connect(_sinkron)
	Bus.warga_berubah.connect(_sinkron)
	Bus.pertempuran.connect(func(_i: Dictionary) -> void: _sinkron())
	Bus.pertempuran_usai.connect(func(_i: Dictionary) -> void: _sinkron.call_deferred())
	_sinkron.call_deferred()

func _sinkron() -> void:
	var perang: Array = Sekte.perang.jalan().filter(func(p: Dictionary) -> bool: return p.tempur > 0)
	var mau := {}
	for m: Dictionary in Sekte.murid.teman_regu():      # yang di barisan digambar medan perang; tokoh cerita digambar npcs.gd atau pendamping.gd
		if perang.any(func(p: Dictionary) -> bool: return m.no in p.kita.murid) or World.npcs.any(func(n: Dictionary) -> bool: return n.id == m.tokoh): continue
		mau[m.no] = m
	for a: Node in get_children():
		if mau.has(a.no): mau.erase(a.no)
		else: a.queue_free()
	for no: int in mau:
		var a := Anggota.new()
		a.no = no
		add_child(a)
