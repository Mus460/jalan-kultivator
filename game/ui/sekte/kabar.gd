extends "res://ui/panels.gd"
## Arsip kabar sekte dan benua (Sekte.log_kabar, 200 terakhir), terbaru di atas, bisa disaring menurut jenis.
const PER_HAL := 40
const KE := {"perang": ["Buka halaman perang", "perang"], "dagang": ["Buka pasar", "pasar"], "keluarga": ["Buka keluarga", "keluarga"], "dunia": ["Buka peta benua", "benua"]}
var saring := ""
var hal := 0

func _kabar() -> void:
	_frame(Vector2(1600, 920), "Kabar", "報")
	var tabs := K.hbox(10)
	var grp := ButtonGroup.new()
	for j: String in [""] + K.KABAR.keys():
		var b := K.button("Semua" if j == "" else K.KABAR[j][0], func() -> void: saring = j; hal = 0; sel = 0; _segar())
		b.toggle_mode = true
		b.button_group = grp
		b.button_pressed = j == ""
		b.custom_minimum_size.x = 170
		b.add_theme_stylebox_override("normal", K.box(K.INK3, K.LINE, 2))
		b.add_theme_stylebox_override("pressed", K.btn_box(Color(1.25, 1.25, 1.25)))
		tabs.add_child(b)
	body.add_child(tabs)
	_split()
	_segar()

func _isi() -> Array:
	var l: Array = Sekte.log_kabar.filter(func(x: Dictionary) -> bool: return saring == "" or x.j == saring)
	l.reverse()
	return l

func _segar() -> void:
	var l := _isi()
	var r := []
	for i in range(hal * PER_HAL, mini(l.size(), (hal + 1) * PER_HAL)):
		var k: Array = K.KABAR.get(l[i].j, K.KABAR.dunia)
		r.append({"id": i, "icon": k[2], "name": _potong(l[i].t), "sub": _kapan(l[i].hari), "right": ""})
	if hal > 0: r.append({"id": -1, "icon": "kertas", "name": "Kabar yang lebih baru", "sub": ""})
	if l.size() > (hal + 1) * PER_HAL: r.append({"id": -2, "icon": "kertas", "name": "Kabar yang lebih lama", "sub": "%d lagi" % (l.size() - (hal + 1) * PER_HAL)})
	_fill(r, "Belum ada kabar." if saring == "" else "Belum ada kabar jenis ini.")

func _kapan(h: int) -> String:
	var n: int = Sekte.hari - h
	return "Hari ini" if n <= 0 else "Kemarin" if n == 1 else "%d hari yang lalu" % n

func _potong(t: String) -> String:
	if K.font().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x <= 490.0: return t
	while K.font().get_string_size(t + "...", HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x > 490.0: t = t.left(-1)
	return t.strip_edges() + "..."

func _detail_kabar(id: int) -> void:
	if id < 0:
		_act("Buka", true, "", func() -> void: hal += 1 if id == -2 else -1; sel = 0; _segar())
		return
	var x: Dictionary = _isi()[id]
	var k: Array = K.KABAR.get(x.j, K.KABAR.dunia)
	detail.add_child(K.label(k[0], 36, k[1], "judul"))
	detail.add_child(K.label("Hari %d, %s" % [x.hari, _kapan(x.hari).to_lower()], 22, K.MUTED))
	detail.add_child(K.para(x.t, 30))
	if KE.has(x.j) and Sekte.berdiri: _act(KE[x.j][0], true, "", func() -> void: ui.open(KE[x.j][1], null, "kabar"))
