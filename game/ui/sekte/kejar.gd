extends PanelContainer
## Daftar belanja bangunan yang sedang dikejar: bahan yang kurang dan di mana mendapatkannya. Dipakai HUD (ringkas) dan halaman sekte.
const K := preload("res://ui/kit.gd")
const D := preload("res://logic/data.gd")
const JEDA := 0.5
var ui: Node
var ringkas := true
var _t := 0.0
var _isi := []

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var st := K.box(Color(K.INK, 0.78) if ringkas else K.INK2, K.GOLD, 0, Vector2(14, 8))
	st.border_width_left = 5
	add_theme_stylebox_override("panel", st)
	_segar()

func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0: return
	_t = JEDA
	_segar()

func _segar() -> void:
	var x: Dictionary = Sekte.kas.sasaran()
	visible = not x.is_empty()
	var baru := [x]
	for b: Dictionary in x.get("kurang", []): baru.append([Sekte.kas.sumber(b.id), Sekte.kas.dijual_di_sini(b.id)])
	if baru == _isi: return
	_isi = baru
	for c in get_children(): remove_child(c); c.queue_free()
	if x.is_empty(): return
	var v := K.vbox(4)
	add_child(v)
	var h := K.hbox(8)
	v.add_child(h)
	var judul := K.label("Kejar: " + x.nama, 21, K.GOLD)
	judul.size_flags_horizontal = SIZE_EXPAND_FILL
	judul.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	h.add_child(judul)
	h.add_child(_tombol("Lihat", func() -> void: ui.open("bangun", x.arg, "" if ringkas else "sekte")))
	if not ringkas: h.add_child(_tombol("Berhenti", func() -> void: Sekte.kas.berhenti_kejar(); ui.panel._buka_ulang("")))
	if x.kurang.is_empty(): v.add_child(K.para(x.why + "." if x.why != "" else "Bahannya sudah lengkap. Tinggal dibangun.", 20, K.JADE))
	for i in x.kurang.size(): v.add_child(_baris(x.kurang[i], baru[i + 1][0], baru[i + 1][1]))

func _baris(b: Dictionary, dari: Array, beli_: bool) -> Control:
	var h := K.hbox(8)
	h.add_child(K.pic(K.icon(b.id), Vector2(30, 30)))
	var v := K.vbox(0)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_child(K.label("%s  %s / %s" % ["Kas" if b.id == "stone" else D.ITEMS[b.id].name, K.num(b.punya), K.num(b.perlu)], 20))
	v.add_child(K.para(". ".join(dari.slice(0, 1 if ringkas else 2)), 20, K.MUTED))
	h.add_child(v)
	if beli_: h.add_child(_tombol("Beli", beli.bind(ui, b.id, int(b.perlu) - int(b.punya), "" if ringkas else "sekte")))
	return h

func _tombol(t: String, cb: Callable) -> Button:
	var b := K.button(t, cb)
	b.name = t.to_lower()
	b.custom_minimum_size.y = 36
	b.size_flags_vertical = SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 20)
	if ringkas: b.focus_mode = FOCUS_NONE
	for k: String in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, K.box(K.INK3, K.LINE if k == "normal" else K.JADE, 2, Vector2(12, 2)))
	return b

## Pasar kota ini, langsung di barang yang dicari sebanyak yang kurang.
static func beli(ui_: Node, id: String, n: int, kembali: String) -> void:
	ui_.open("pasar", null, kembali)
	var p: Control = ui_.panel
	var i: int = p.rows.find_custom(func(r: Dictionary) -> bool: return r.id == id)
	if i < 0: return
	K.focus(p.list.get_child(i))
	(func() -> void:      # sesudah fokus pindah: ganti baris mengulang jumlahnya ke satu
		if not is_instance_valid(p) or ui_.panel != p: return
		p.n = clampi(n, 1, maxi(1, p._beli_maks(id)))
		p._select(i)).call_deferred()
