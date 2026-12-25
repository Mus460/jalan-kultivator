extends Node
## Semua sinyal lintas modul + pendaftaran tombol.
signal new_game(root_element: String)
signal continue_game
signal game_started
signal toast(text: String)
signal damage_popup(pos: Vector2, amount: int, element: String, on_player: bool)
signal explosion(pos: Vector2, radius: float, element: String)
signal jurus(efek: String, p: Vector2, q: Vector2)      # gambar jurus evolusi, lihat render/vfx/resep.gd
signal lightning(pos: Vector2, power: float)
signal splash(pos: Vector2, strength: float)
signal shake(amount: float)
signal enemy_killed(kind: String, level: int, pos: Vector2)
signal item_gained(id: String, n: int)
signal player_died
signal player_respawned
signal stage_up(stage: int, major: bool)
signal tribulation_started(strikes: int)
signal tribulation_ended(success: bool)
signal talk(npc_id: String)
signal adegan(npc_id: String, lines: Array)   # adegan tanpa menyapa NPC
signal pergi(peta: String)                   # pindah peta dengan Perahu Awan
signal warga_berubah
signal ui_open(panel: String)
signal weather_changed(kind: String)
signal tile_changed(tile: Vector2i)
signal quest_changed
# Babak dua (logic/sekte/sekte.gd)
signal hari_baru(hari: int)
signal kabar(teks: String, jenis: String)
signal sekte_berubah                         # kas, murid, bangunan, atau hubungan berubah; UI menyegarkan diri
signal bangunan_berubah                      # susunan bangunan rumah berubah: World.buildings perlu digambar ulang
signal wilayah_berubah(id: String)           # pemilik daerah berganti
signal murid_gugur(id: int)
signal pertempuran(info: Dictionary)         # minta pertempuran nyata di peta ini; lihat RANCANGAN.md
signal pertempuran_usai(info: Dictionary)
signal serbuan_pulau(tingkat: int)            # pertempuran bertahan di pulau (1 kecil, 2 besar), sebelum benua terbuka
signal topeng_berubah                        # pemain mulai atau berhenti menyamar
signal bos_diburu(kind: String)              # murid mengalahkan bos tanpa pemain; actors/enemies.gd menyingkirkannya dari dunia
signal dao_berubah                           # simpul pohon jurus dibuka, dilepas, atau diatur ulang

const KEYS := {      # tombol pertama bisa diganti pemain (pasang), sisanya tetap; daftar di Pengaturan dibuat dari sini
	"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN],
	"attack": [KEY_J], "ganti": [KEY_K], "dash": [KEY_SPACE], "skill1": [KEY_1], "skill2": [KEY_2], "skill3": [KEY_3],
	"skill4": [KEY_4], "skill5": [KEY_5], "meditate": [KEY_Q], "breakthrough": [KEY_B], "interact": [KEY_E], "sapa": [KEY_T],
	"fly": [KEY_F], "bag": [KEY_I], "map": [KEY_M], "jalan": [KEY_O], "jurnal": [KEY_L], "heal": [KEY_H], "qi": [KEY_R], "menu": [KEY_ESCAPE],
	"agung1": [KEY_Z], "agung2": [KEY_X], "agung3": [KEY_C], "agung4": [KEY_V], "sekte": [KEY_G], "kabar": [KEY_N], "pohon": [KEY_Y],
	"perintah1": [KEY_6], "perintah2": [KEY_7], "perintah3": [KEY_8],
}
const NAMA := {
	"left": "Jalan ke kiri", "right": "Jalan ke kanan", "up": "Jalan ke atas", "down": "Jalan ke bawah", "attack": "Menebas", "ganti": "Ganti senjata siaga", "dash": "Menghindar",
	"skill1": "Petak jurus 1", "skill2": "Petak jurus 2", "skill3": "Petak jurus 3", "skill4": "Petak jurus 4", "skill5": "Petak jurus 5", "meditate": "Bermeditasi", "breakthrough": "Menerobos",
	"interact": "Bicara, petik, pilih", "sapa": "Sapa di depan gedung", "fly": "Terbang", "bag": "Tas", "map": "Peta", "jalan": "Jalan otomatis ke misi", "jurnal": "Jurnal", "heal": "Healing Pill", "qi": "Qi Pill", "menu": "Jeda, tutup panel",
	"agung1": "Aura Pressure", "agung2": "Ten Thousand Swords", "agung3": "Dharma Colossus", "agung4": "Domain: Cloudrest", "sekte": "Halaman sekte", "kabar": "Kabar", "pohon": "Pohon jurus",
	"perintah1": "Perang: maju", "perintah2": "Perang: bertahan", "perintah3": "Perang: mundur",
}
const UI_IKUT := {"ui_up": "up", "ui_down": "down", "ui_left": "left", "ui_right": "right", "ui_accept": "interact"}      # di dalam panel tombolnya sama
const TETAP := [KEY_TAB, KEY_ENTER, KEY_KP_ENTER, KEY_F11, KEY_CTRL, KEY_ALT, KEY_SHIFT, KEY_META]      # dibaca langsung oleh layar
const HURUF := {KEY_SPACE: "Spasi", KEY_ESCAPE: "Esc", KEY_COMMA: ",", KEY_PERIOD: ".", KEY_SLASH: "/", KEY_SEMICOLON: ";", KEY_APOSTROPHE: "'", KEY_BRACKETLEFT: "[", KEY_BRACKETRIGHT: "]",
	KEY_MINUS: "-", KEY_EQUAL: "=", KEY_BACKSLASH: "\\", KEY_QUOTELEFT: "`"}
## Nama yang sama di layar sentuh; tombolnya digambar ui/sentuh.gd.
const SENTUH := {"left": "tongkat kiri", "right": "tongkat kiri", "up": "tongkat kiri", "down": "tongkat kiri", "attack": "tombol pedang", "ganti": "Ganti", "dash": "Hindar",
	"skill1": "ikon jurus", "skill2": "ikon jurus", "skill3": "ikon jurus", "skill4": "ikon jurus", "skill5": "ikon jurus", "meditate": "Semedi", "breakthrough": "Terobos ranah", "interact": "tombol hijau", "sapa": "Sapa",
	"fly": "Terbang", "bag": "Tas", "map": "Peta", "jalan": "kotak misi", "jurnal": "Jurnal", "heal": "pil merah", "qi": "pil biru", "menu": "Jeda",
	"agung1": "ikon jurus agung", "agung2": "ikon jurus agung", "agung3": "ikon jurus agung", "agung4": "ikon jurus agung", "sekte": "Sekte", "kabar": "Kabar", "pohon": "Pohon jurus di Tas", "perintah1": "Maju", "perintah2": "Bertahan", "perintah3": "Mundur"}
const GANTI := {"[up] [left] [down] [right]": "Tongkat kiri", "[skill1] [skill2] [skill3] [skill4] [skill5]": "Ikon jurus", "[agung1] [agung2] [agung3] [agung4]": "Ikon jurus agung", " Panah juga bisa.": "",
	" atau klik kiri": "", " / klik kiri": "", "Klik kiri / ": "", "angin, dan tanah, ke arah kursor": "angin, dan tanah. Ketuk untuk musuh terdekat, geser untuk membidik", "ke arah kursor": "ke musuh terdekat",
	"Klik": "Ketuk", "klik": "ketuk", "Tab menukar": "Tombol di atasnya menukar"}      # naskah yang menyebut papan tik atau tetikus
var sentuh := OS.has_feature("mobile") or "--sentuh" in OS.get_cmdline_user_args()
var _pilihan := {}      # tindakan -> tombol pilihan pemain
var _ui := {}           # ui_* -> tombol yang sedang dititipkan ke tindakan bawaan Godot

func _enter_tree() -> void:
	for a in KEYS: InputMap.add_action(a)
	var m := InputEventMouseButton.new()
	m.button_index = MOUSE_BUTTON_LEFT
	if not sentuh: InputMap.action_add_event("attack", m)
	pasang({})

func kode(a: String) -> int: return _pilihan.get(a, KEYS[a][0])
func nama_tombol(k: int) -> String: return HURUF.get(k, OS.get_keycode_string(k))
func tombol(a: String) -> String: return SENTUH[a] if sentuh else nama_tombol(kode(a))
## Nama tombol di depan tulisan sebuah tombol layar; di layar sentuh tulisannya saja cukup.
func awalan(a: String) -> String: return "" if sentuh else tombol(a) + "  "
func nama(a: String) -> String: return NAMA.get(a, a.capitalize())

## "[meditate]" di dalam naskah menjadi tombol yang berlaku.
func isi_judul(t: String) -> String: return isi_tombol(t).left(1).to_upper() + isi_tombol(t).substr(1)
func isi_tombol(t: String) -> String:
	if sentuh: for a in GANTI: t = t.replace(a, GANTI[a])
	if not "[" in t: return t
	for a in KEYS: t = t.replace("[%s]" % a, tombol(a))
	return t

## Tombol yang tidak boleh dipilih: dibaca langsung oleh layar, atau tombol kedua yang selalu berlaku (panah).
func terlarang(k: int) -> bool: return k == KEY_ESCAPE or k in TETAP or KEYS.values().any(func(b: Array) -> bool: return b.find(k) > 0)

## Memakai pilihan tombol pemain dan mengembalikan yang berlaku. Yang bentrok (misalnya dengan tindakan baru di versi berikutnya) kembali ke bawaan.
func pasang(pilihan: Dictionary) -> Dictionary:
	var g := {}
	for a: Variant in pilihan: if KEYS.has(a) and pilihan[a] is int and pilihan[a] > 0 and not terlarang(pilihan[a]) and pilihan[a] != KEYS[a][0]: g[a] = pilihan[a]
	var ulang := true
	while ulang:
		ulang = false
		var punya := {}
		for a: String in KEYS:
			var k: int = g.get(a, KEYS[a][0])
			if punya.has(k) and (g.erase(a) or g.erase(punya[k])):
				ulang = true
				break
			punya[k] = a
	_pilihan = g
	for a: String in KEYS:
		for e in InputMap.action_get_events(a): if e is InputEventKey: InputMap.action_erase_event(a, e)
		for k: int in [kode(a)] + KEYS[a].slice(0 if a == "menu" and g.has(a) else 1): InputMap.action_add_event(a, _tombol(k))      # Esc selalu menutup layar
	for a: String in UI_IKUT:
		if _ui.has(a): InputMap.action_erase_event(a, _ui[a])
		_ui.erase(a)
		var e := _tombol(kode(UI_IKUT[a]))
		if InputMap.action_has_event(a, e): continue      # Spasi sudah bawaan Godot: jangan ikut terhapus nanti
		_ui[a] = e
		InputMap.action_add_event(a, e)
	return g

func _tombol(k: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = k as Key
	return e
