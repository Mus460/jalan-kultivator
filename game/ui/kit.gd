extends RefCounted
## Palet, huruf, tema, dan potongan kecil yang dipakai semua layar.
const INK := Color("10111d")
const INK2 := Color("191a2b")
const INK3 := Color("2a2c46")
const LINE := Color("5b5f85")
const JADE := Color("6fd3a8")
const JADE_DK := Color("2a6353")
const CIN := Color("e0523a")
const CIN_DK := Color("9c2f20")
const GOLD := Color("e6bd62")
const PAPER := Color("f1e8d3")
const MUTED := Color("bcc0d2")
const QI := Color("5cb4e0")
const ICONS := ["herb", "lotus", "flame", "ore", "core", "scale", "p_heal", "p_qi", "p_fondasi", "p_inti", "p_jiwa", "p_dewa",
	"stone", "sword", "api", "es", "petir", "angin", "tanah"]
const AGUNG_IKON := {"aura": "jim3", "pedang": "ped5", "dharma": "core5", "domain": "formasi"}
## jenis kabar -> [nama, warna, ikon]
const KABAR := {"baik": ["Kabar baik", JADE, "token"], "buruk": ["Kabar buruk", Color("ff8a70"), "p_luka"], "perang": ["Perang", Color("ff6a4a"), "panji"], "dagang": ["Dagang", GOLD, "stone"],
	"keluarga": ["Keluarga", Color("ff9fc4"), "cincin"], "dunia": ["Benua", MUTED, "kertas"]}
const EL_COLOR := {"api": Color("f0733a"), "es": Color("8fdcf2"), "petir": Color("c9a6ff"), "angin": Color("8fe0b0"), "tanah": Color("d9a860"), "phys": Color("f1e8d3")}

static var _fonts := {}
static var _icons := {}
static var _theme: Theme

## "judul" serif, "isi" sans, "segel" aksara Han untuk cap.
static func font(kind := "isi") -> Font:
	if _fonts.has(kind): return _fonts[kind]
	var f := SystemFont.new()
	match kind:
		"judul":
			f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Cambria", "serif"])
			f.font_weight = 700
		"segel":
			f.font_names = PackedStringArray(["KaiTi", "STKaiti", "Microsoft YaHei", "SimSun", "sans-serif"])
		_:
			f.font_names = PackedStringArray(["Segoe UI", "Noto Sans", "sans-serif"])
			f.font_weight = 600
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	_fonts[kind] = f
	return f

static func box(bg: Color, border := Color.TRANSPARENT, w := 0, pad := Vector2(16, 8), radius := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(w)
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad.x; s.content_margin_right = pad.x
	s.content_margin_top = pad.y; s.content_margin_bottom = pad.y
	return s

## Kotak 9-irisan dari Art, diperbesar px kali supaya seukuran piksel dunia.
static func art_box(n: String, px: int, margin: int, pad: Vector2, tint := Color.WHITE) -> StyleBoxTexture:
	if not _icons.has(n):
		var im := Art.tex(n.trim_suffix("_red"), Vector2i(48, 48)).get_image()
		if im.is_compressed(): im.decompress()
		if n.ends_with("_red"):   # giok jadi sinabar, tepi emas tetap
			im.convert(Image.FORMAT_RGBA8)
			for y in im.get_height():
				for x in im.get_width():
					var c := im.get_pixel(x, y)
					if c.g > c.r: im.set_pixel(x, y, Color(c.g * 1.45, c.r * 1.1, c.r * 0.9, c.a))
		im.resize(im.get_width() * px, im.get_height() * px, Image.INTERPOLATE_NEAREST)
		_icons[n] = ImageTexture.create_from_image(im)
	var s := StyleBoxTexture.new()
	s.texture = _icons[n]
	s.set_texture_margin_all(margin * px)
	s.modulate_color = tint
	s.content_margin_left = pad.x; s.content_margin_right = pad.x
	s.content_margin_top = pad.y; s.content_margin_bottom = pad.y
	return s

static func btn_box(tint := Color.WHITE) -> StyleBoxTexture: return art_box("button", 2, 8, Vector2(22, 8), tint)

static func theme() -> Theme:
	if _theme: return _theme
	var t := Theme.new()
	_theme = t
	t.default_font = font()
	t.default_font_size = 24
	t.set_color("font_color", "Label", PAPER)
	for c in ["Button", "CheckButton"]:
		t.set_color("font_color", c, PAPER)
		t.set_color("font_hover_color", c, Color.WHITE)
		t.set_color("font_focus_color", c, Color.WHITE)
		t.set_color("font_pressed_color", c, Color.WHITE)
		t.set_color("font_hover_pressed_color", c, Color.WHITE)
		t.set_color("font_disabled_color", c, Color("a9adbd"))
		t.set_stylebox("normal", c, btn_box())
		t.set_stylebox("hover", c, btn_box(Color(1.35, 1.35, 1.35)))
		t.set_stylebox("pressed", c, btn_box(Color(0.8, 0.8, 0.8)))
		t.set_stylebox("hover_pressed", c, btn_box(Color(0.9, 0.9, 0.9)))
		t.set_stylebox("disabled", c, btn_box(Color(0.42, 0.42, 0.5)))
		var f := box(Color.TRANSPARENT, PAPER, 4)
		f.draw_center = false
		f.set_expand_margin_all(3)
		t.set_stylebox("focus", c, f)
	t.set_stylebox("slider", "HSlider", box(INK3, LINE, 2, Vector2(4, 5)))
	t.set_stylebox("grabber_area", "HSlider", box(JADE_DK, LINE, 2, Vector2(4, 5)))
	t.set_stylebox("grabber_area_highlight", "HSlider", box(JADE, GOLD, 2, Vector2(4, 5)))
	t.set_stylebox("scroll", "VScrollBar", box(INK2, INK2, 0, Vector2(5, 0)))
	t.set_stylebox("grabber", "VScrollBar", box(LINE, LINE, 0, Vector2(5, 0)))
	t.set_stylebox("grabber_highlight", "VScrollBar", box(JADE, JADE, 0, Vector2(5, 0)))
	t.set_stylebox("grabber_pressed", "VScrollBar", box(JADE, JADE, 0, Vector2(5, 0)))
	t.set_stylebox("panel", "TooltipPanel", box(INK, JADE_DK, 2, Vector2(12, 8)))
	t.set_font_size("font_size", "TooltipLabel", 20)
	t.set_color("font_color", "TooltipLabel", PAPER)
	return t

static func icon(id: String) -> Texture2D:
	if _icons.has(id): return _icons[id]
	if not ICONS.has(id) and Art.has("dao_j_" + id): return Art.tex("dao_j_" + id)      # jurus Dao Tree
	if not ICONS.has(id) and Art.has("ikon_" + id): return Art.tex("ikon_" + id)      # barang peta lain: satu berkas per ikon
	var a := AtlasTexture.new()
	a.atlas = Art.tex("icons", Vector2i(24 * ICONS.size(), 24))
	a.region = Rect2(maxi(0, ICONS.find(id)) * 24, 0, 24, 24)
	_icons[id] = a
	return a

static func hari(n: int) -> String: return "hari ini" if n <= 0 else "besok" if n == 1 else "%d hari lagi" % n

static func label(text: String, size := 24, color := PAPER, kind := "isi") -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if kind != "isi": l.add_theme_font_override("font", font(kind))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func para(text: String, size := 24, color := PAPER) -> Label:
	var l := label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

static func pic(tex: Texture2D, px: Vector2) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.custom_minimum_size = px
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func button(text: String, cb: Callable, primary := false) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 56)
	if primary:
		b.add_theme_stylebox_override("normal", art_box("button_red", 2, 8, Vector2(22, 8)))
		b.add_theme_stylebox_override("hover", art_box("button_red", 2, 8, Vector2(22, 8), Color(1.3, 1.3, 1.3)))
	b.pressed.connect(func(): Sfx.play("click"))
	b.mouse_entered.connect(func(): if not b.disabled: Sfx.play("ui_hover", Vector2.INF, -4.0))
	b.pressed.connect(cb)
	return b

## Fokus di akhir frame. Lewat id karena kendalinya bisa sudah dibuang sebelum itu.
static func focus(c: Control) -> void:
	var id := c.get_instance_id()
	(func():
		var n := instance_from_id(id) as Control
		if n and n.is_inside_tree(): n.grab_focus()).call_deferred()

static func vbox(gap := 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v

static func hbox(gap := 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return h

static func gap(expand := true) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if expand:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c

## Cap sinabar persegi berisi satu aksara.
static func seal(ch: String, px := 56.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(px, px)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		c.draw_rect(Rect2(0, 0, px, px), CIN_DK)
		c.draw_rect(Rect2(3, 3, px - 6, px - 6), Color("f3dcc4"), false, 2.0)
		text_mid(c, "segel", ch, Vector2(px, px) * 0.5, int(px * 0.62), Color("fbeedd")))
	return c

## Teks satu baris berpusat di titik p, dengan garis tepi tinta bila diminta.
static func text_mid(ci: CanvasItem, kind: String, s: String, p: Vector2, size: int, col: Color, outline := 0) -> void:
	var f := font(kind)
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	text_at(ci, kind, s, p + Vector2(-w * 0.5, (f.get_ascent(size) - f.get_descent(size)) * 0.5), size, col, outline)

static func text_at(ci: CanvasItem, kind: String, s: String, p: Vector2, size: int, col: Color, outline := 0) -> void:
	if outline > 0: ci.draw_string_outline(font(kind), p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(INK, col.a))
	ci.draw_string(font(kind), p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

static func draw_frame(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(Rect2(r.position + Vector2(10, 12), r.size), Color(0, 0, 0, 0.4))
	ci.draw_style_box(art_box("panel", 3, 12, Vector2.ZERO), r)

## Hati piksel, digambar sendiri: fon sistem sering tidak punya glifnya. isi 0..1 tidak dibulatkan: penuh atau kosong saja.
const HATI := ["0110110", "1111111", "1111111", "0111110", "0011100", "0001000"]
static func draw_hati(ci: CanvasItem, p: Vector2, px: float, penuh := true) -> void:
	for y in 6:
		for x in 7:
			if HATI[y][x] == "0": continue
			var tepi: bool = y == 0 or x == 0 or x == 6 or y == 5 or HATI[y + 1][x] == "0" or HATI[y - 1][x] == "0"
			var c := Color("ff7fae") if penuh else Color("3a2c46")
			if penuh and x == 1 and y == 1: c = Color("ffe1ec")
			elif penuh and x >= 5: c = Color("d9487f")
			elif not penuh and tepi: c = Color("6d5878")
			ci.draw_rect(Rect2(p + Vector2(x, y) * px, Vector2(px, px)), c)

static func hati(n: int, dari: int, px := 4.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(dari * 8 * px, 6 * px)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void: for i in dari: draw_hati(c, Vector2(i * 8 * px, 0), px, i < n))
	return c

## Wajah tokoh untuk potret kecil; setengah badan dari sprite bila lembar wajahnya belum ada.
static func wajah(id: String) -> Texture2D:
	var t := AtlasTexture.new()
	var ada: bool = Art.has("wajah_" + id)
	var badan: String = "npc_" + id if Art.has("npc_" + id) else GS.D.NPCS.get(id, {}).get("art", "npc_kitab")
	t.atlas = Art.tex("wajah_" + id if ada else badan if Art.has(badan) else "npc_kitab")
	t.region = Rect2(0, 0, 64, 64) if ada else Rect2(0, 0, 24, 24)
	return t

## 9.500, 12,3 rb, 4,5 jt, 6,7 M (miliar), 8,9 T (triliun).
static func num(v: float) -> String:
	for p: Array in [[1e12, " T"], [1e9, " M"], [1e6, " jt"]]: if absf(v) >= p[0] * 0.99995: return ("%.1f" % (v / p[0])).replace(".", ",") + p[1]
	if absf(v) >= 10000.0: return ("%.1f rb" % (v / 1000.0)).replace(".", ",")
	return str(int(v))
