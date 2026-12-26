extends Node
## Keadaan permainan: kultivasi, barang, jurus, quest, simpanan. Data di logic/data.gd.
## GS sendiri menangani Bus.enemy_killed (xp, hitungan), Bus.talk (on_talk), dan Bus.player_died (hukuman, gagal kesengsaraan).
const D := preload("res://logic/data.gd")
const Ranah := D.Ranah
const Wil := D.Wil
const JEDA_PIL := 5.0      # detik antar pil penyembuh, supaya uang tidak menggantikan menghindar
const MAX_STAGE := Ranah.PUNCAK
const PHASES := ["Early", "Middle", "Late"]
static var REALMS: Array = Ranah.R.map(func(r: Array) -> String: return r[0])
static var MAJOR := _major()      # tahap tujuan: [pil, jumlah petir]
static func _major() -> Dictionary:
	var out := {}
	for i in range(1, Ranah.R.size()): out[Ranah.awal(i)] = [Ranah.R[i][3], Ranah.R[i][4]]
	return out
const AUTOSAVE := 20.0
const VERSI := "4.0"        # ditulis di simpanan; naikkan bersama rilis, supaya simpanan versi sebelumnya disalin dulu
const SLOT := 3
const LUKA := {"santai": 0.6, "biasa": 1.0, "berat": 1.4}      # tingkat kesulitan -> pengali luka yang diterima pemain

var world_seed := 1
var root_element := "api"
var stage := 0
var xp := 0.0
var hp := 100.0
var qi := 60.0
var stones := 0
var inv := {}
var kunci := {}             # id barang -> true: tidak bisa dijual dan tidak ikut disetor sekaligus
const PETAK := ["api", "es", "petir", "angin", "tanah"]
var skills := {}
var petak: Array = PETAK.duplicate()      # isi tombol jurus 1 sampai 5; "" = kosong. Diatur di ui/pohon.gd
var sword := 0
var alat := {"senjata": "", "siaga": "", "jubah": "", "jimat": ""}      # siaga = senjata kedua, ditukar lewat tukar_senjata(); perlengkapan yang sedang dipakai, tidak ikut dihitung di tas
var quest := 0
var counts := {}            # jenis musuh -> jumlah dibunuh; "craft_<id>" -> jumlah diracik; "base" -> hitungan saat quest mulai
var tribulation := false
var pos := Vector2.ZERO     # ZERO = belum pernah disimpan, pakai World.spawn
var play_time := 0.0
var dao: RefCounted         # pohon jurus, logic/jurus/pohon.gd

# Cerita. Format di CERITA.md.
var peta := "embun"
var bendera := {}           # nama -> true
var hati := {"laras": 0, "bayu": 0, "kirana": 0, "lian": 0, "shuo": 0}
var pasangan := ""
var teman := ""             # yang sedang ikut berjalan
var sampingan := {}         # id kisah -> hitungan saat dimulai, -1 = selesai
var hadiah := {}            # npc -> hari terakhir diberi hadiah
var tunda := ""             # id misi atau kisah sampingan yang adegan selesainya belum habis dibaca; diputar ulang saat dimuat
const HATI_MAX := 10

var playing := false
var save_path := "user://save.json"      # berkas slot 1; slot lain memakai jalur()
var slot := 1
var dari_cadangan := false  # berkas utama tidak terbaca, yang dipakai .bak
var kesulitan := "biasa"
var _autosave := 0.0
var _menulis := -1      # tugas simpan otomatis di WorkerThreadPool
var _cek := 0.0
var _siap := 0.0             # lama misi tanpa pelapor sudah terpenuhi
var _said := {}             # npc -> ucapan percakapan terakhir
var _talk_key := []         # [npc, frame], supaya on_talk ganda dalam satu frame tidak menyelesaikan dua quest

func _ready() -> void:
	dao = load("res://logic/jurus/pohon.gd").new()
	# Uji otomatis tidak boleh menimpa simpanan pengguna.
	if "--auto" in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless" or get_tree().get_script() != null:
		save_path = "user://save_uji.json"
	Bus.enemy_killed.connect(_on_kill)
	Bus.talk.connect(on_talk)
	Bus.quest_changed.connect(segarkan_warga)
	for x: Signal in [Bus.pertempuran, Bus.pertempuran_usai]: x.connect(func(_i: Dictionary) -> void: segarkan_warga())
	Bus.player_died.connect(_on_died)
	Bus.sekte_berubah.connect(_quest_touch.bind("sekte"))
	Bus.dao_berubah.connect(func() -> void: hp = minf(hp, max_hp()); qi = minf(qi, max_qi()))      # atur ulang tidak menyisakan darah dari simpul yang sudah dilepas
	Bus.player_respawned.connect(func(): if hp <= 0.0: hp = max_hp())

var jeda_pil := 0.0
func _process(dt: float) -> void:
	if not playing: return
	jeda_pil = maxf(0.0, jeda_pil - dt)
	play_time += dt
	_autosave += dt
	if _autosave >= AUTOSAVE: save_nanti()
	_cek -= dt
	if _cek <= 0.0:
		_cek = 0.25
		_otomatis()

func _notification(what: int) -> void:
	# Di tengah adegan misi, simpanan dari _selesai() dibiarkan: adegannya diputar ulang utuh, jadi akibat yang sudah terlanjur berlaku tidak boleh ikut tersimpan.
	if what == NOTIFICATION_WM_CLOSE_REQUEST and playing and not (tunda != "" and get_tree().paused): save_game()

# ---------- Mulai, simpan, muat ----------
func new_game(el: String, s: int) -> void:
	world_seed = s
	root_element = el if D.SKILLS.has(el) else "api"
	stage = 0; xp = 0.0; stones = 0; sword = 0; quest = 0; play_time = 0.0
	inv = {"p_heal": 2}; kunci = {}
	skills = {root_element: 1}
	petak = PETAK.duplicate()
	counts = {"base": 0}
	alat = {"senjata": "", "siaga": "", "jubah": "", "jimat": ""}
	peta = "embun"; bendera = {}; hati = {"laras": 0, "bayu": 0, "kirana": 0, "lian": 0, "shuo": 0}; pasangan = ""; teman = ""
	sampingan = {}; hadiah = {}; tunda = ""; kesulitan = "biasa"
	dari_cadangan = false
	tribulation = false
	pos = Vector2.ZERO
	World.tod = 0.35
	World.day = 1
	Sekte.baru()
	dao.baru()
	_begin()

func _begin() -> void:
	if hp <= 0.0 or stage == 0 and play_time == 0.0:
		hp = max_hp()
		qi = max_qi()
	_said.clear()
	_talk_key = []
	_autosave = 0.0
	_siap = 0.0
	playing = true
	Bus.quest_changed.emit()

func jalur(n := slot) -> String: return save_path if n == 1 else save_path.trim_suffix(".json") + "_%d.json" % n

func save_game() -> bool:
	_tunggu_tulis()
	return _simpan(_data(), jalur()) or _save_failed()

## Simpan sambil bermain: menulis sekte besar memakan 60 ms, jadi dikerjakan utas lain dari salinannya.
func save_nanti() -> void:
	_tunggu_tulis()
	var data := _data().duplicate(true)
	var path := jalur()
	_menulis = WorkerThreadPool.add_task(func() -> void: if not _simpan(data, path): _save_failed.call_deferred(), false, "menyimpan")
func _tunggu_tulis() -> void:
	if _menulis >= 0: WorkerThreadPool.wait_for_task_completion(_menulis)
	_menulis = -1
func _exit_tree() -> void: _tunggu_tulis()

func _data() -> Dictionary:
	_autosave = 0.0
	var p := get_tree().get_first_node_in_group("player") as Node2D
	if p: pos = p.position
	var bag := inv.duplicate()
	if tribulation: # keluar di tengah petir: pil dikembalikan
		var pill: String = MAJOR[stage + 1][0]
		bag[pill] = bag.get(pill, 0) + 1
	return {"v": 2, "versi": VERSI, "waktu": Time.get_unix_time_from_system(), "kesulitan": kesulitan, "misi": D.QUESTS[quest].id if quest < D.QUESTS.size() else "", "peta": peta, "bendera": bendera, "hati": hati, "pasangan": pasangan,
		"teman": teman, "sampingan": sampingan, "hadiah": hadiah, "tunda": tunda, "seed": world_seed, "root": root_element, "stage": stage, "xp": xp, "hp": hp, "qi": qi,
		"stones": stones, "inv": bag, "kunci": kunci, "petak": petak, "skills": skills, "sword": sword, "alat": alat, "quest": quest, "counts": counts,
		"pos": [pos.x, pos.y], "play_time": play_time, "tod": World.tod, "day": World.day, "babak2": Sekte.simpan(), "dao": dao.simpan()}

func _simpan(data: Dictionary, path: String) -> bool:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return false
	f.store_string(JSON.stringify(data))
	f.flush()
	var err := f.get_error()
	f.close()
	if err != OK: return false
	return _ganti(tmp, path)

func _ganti(tmp: String, path: String) -> bool:
	# Simpanan lama yang rusak tidak boleh menggantikan cadangan yang masih baik.
	var lama := _read(path)
	var utuh := not lama.is_empty()
	if not utuh: lama = _read(path + ".bak")
	# Simpanan buatan versi sebelumnya disalin sekali sebelum ditulis ulang.
	var salinan := "%s_v%s.json" % [path.trim_suffix(".json"), _versi(lama)]
	if not lama.is_empty() and _versi(lama) != VERSI and not FileAccess.file_exists(salinan): DirAccess.copy_absolute(path if utuh else path + ".bak", salinan)
	if utuh: DirAccess.rename_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(tmp, path) == OK

## Sebelum 3.1 versinya tidak ditulis: dikenali dari isinya.
func _versi(d: Dictionary) -> String: return str(d.get("versi", "3.0" if d.has("babak2") else "2.5" if d.get("v", 0) == 2 else "1")).validate_filename()

func salin_slot(dari: int, ke: int) -> bool:
	_tunggu_tulis()
	var asal := jalur(dari) if not _read(jalur(dari)).is_empty() else jalur(dari) + ".bak"
	if dari == ke or _read(asal).is_empty(): return false
	return DirAccess.copy_absolute(asal, jalur(ke) + ".tmp") == OK and _ganti(jalur(ke) + ".tmp", jalur(ke))

func hapus_slot(n: int) -> void:
	_tunggu_tulis()
	for x: String in ["", ".bak", ".tmp"]: if FileAccess.file_exists(jalur(n) + x): DirAccess.remove_absolute(jalur(n) + x)

## Isi slot untuk layar judul. Kosong = belum dipakai; {"rusak": true} = ada berkasnya tetapi tidak satu pun terbaca.
func ringkas(n: int) -> Dictionary:
	var d := _read_any(n)
	if d.is_empty(): return {"rusak": true} if FileAccess.file_exists(jalur(n)) or FileAccess.file_exists(jalur(n) + ".bak") else {}
	var q := _misi_simpanan(d)
	return {"rusak": false, "cadangan": dari_cadangan, "ranah": Ranah.nama_tahap(clampi(int(d.stage), 0, MAX_STAGE)), "bab": "Bab %d: %s" % [D.QUESTS[q].bab, D.BAB[D.QUESTS[q].bab - 1].JUDUL] if q < D.QUESTS.size() else "Tamat",
		"tempat": D.PETA[d.get("peta", "embun") if D.PETA.has(d.get("peta", "embun")) else "embun"].nama, "hari": maxi(1, int(_num(d, "day", 1.0))), "lama": _num(d, "play_time", 0.0),
		"waktu": _num(d, "waktu", FileAccess.get_modified_time(jalur(n)))}

## Slot yang terakhir dimainkan dari daftar ringkas(); 1 bila semuanya kosong. Salinan membawa waktu aslinya, jadi tidak menggeser yang disalin.
func slot_terakhir(isi: Array) -> int:
	var n := 1
	for i in isi.size(): if isi[i].get("waktu", 0.0) > isi[n - 1].get("waktu", 0.0): n = i + 1
	return n

func _save_failed() -> bool:
	Bus.toast.emit("Gagal menyimpan permainan")
	return false

func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK or not j.data is Dictionary: return {}
	var d: Dictionary = j.data
	for k in ["v", "seed", "stage", "xp", "hp", "qi", "stones", "sword", "quest"]:
		if not d.get(k) is float: return {}
	for k in ["inv", "skills", "counts"]:
		if not d.get(k) is Dictionary: return {}
	return d if D.SKILLS.has(d.get("root")) else {}

func _read_any(n := slot) -> Dictionary:
	_tunggu_tulis()
	var d := _read(jalur(n))
	dari_cadangan = d.is_empty()
	return d if not dari_cadangan else _read(jalur(n) + ".bak")

func has_save(n := slot) -> bool: return not _read_any(n).is_empty()

## Nomor misi di simpanan: misi boleh bertambah atau berpindah antar versi.
func _misi_simpanan(d: Dictionary) -> int:
	var q := clampi(int(d.quest), 0, D.QUESTS.size())
	var id: Variant = d.get("misi", D.URUTAN_LAMA[q] if q < D.URUTAN_LAMA.size() else D.BAB[4].QUESTS[-1].id)
	if id is String and D.misi(id) >= 0: q = D.misi(id)
	if id is String and id == "": q = D.QUESTS.size() if _kamus(d, "bendera").has("tamat2") else D.awal_babak_dua()      # tamat babak satu: langsung ke bab 9
	return q

func load_game() -> bool:
	var d := _read_any()
	if d.is_empty(): return false
	world_seed = int(d.seed)
	root_element = d.root
	stage = clampi(int(d.stage), 0, MAX_STAGE)
	sword = clampi(int(d.sword), 0, D.SWORD_MAX)
	quest = _misi_simpanan(d)
	kesulitan = d.get("kesulitan", "biasa") if LUKA.has(d.get("kesulitan", "biasa")) else "biasa"
	peta = d.get("peta", "embun") if D.PETA.has(d.get("peta", "embun")) else "embun"
	bendera = {}
	for k in _kamus(d, "bendera"): bendera[k] = true
	var h := _kamus(d, "hati")
	for k: String in hati: hati[k] = clampi(int(_num(h, k, 0.0)), 0, HATI_MAX)
	pasangan = d.get("pasangan", "") if hati.has(d.get("pasangan", "")) else ""
	teman = d.get("teman", "") if hati.has(d.get("teman", "")) else ""
	sampingan = {}
	h = _kamus(d, "sampingan")
	for k in h: if D.SIDE.has(k) and h[k] is float: sampingan[k] = int(h[k])
	if syarat("sesudah:arga"): _lepas_melati()
	hadiah = {}
	h = _kamus(d, "hadiah")
	for k in h: if h[k] is float: hadiah[k] = int(h[k])
	tunda = d.get("tunda", "") if d.get("tunda", "") is String and (D.misi(d.get("tunda", "")) >= 0 or D.SIDE.has(d.get("tunda", ""))) else ""
	if syarat("sesudah:papan_nama"): bendera["benua"] = true      # sebelum 4.0 adegannya bisa tertukar saat dimuat, lalu tanda ini hilang dan sekte di benua macet
	stones = maxi(0, int(d.stones))
	inv = _ints(d.inv, D.ITEMS, 1 << 30)
	kunci = {}
	for k in _kamus(d, "kunci"): if D.ITEMS.has(k) and k != "stone": kunci[k] = true
	skills = _ints(d.skills, D.SKILLS, D.SKILL_MAX)
	if not skills.has(root_element): skills[root_element] = 1
	petak = PETAK.duplicate()
	var isi: Variant = d.get("petak")
	if isi is Array and isi.size() == 5 and isi.all(func(x: Variant) -> bool: return x is String and (x == "" or D.SKILLS.has(x) or preload("res://logic/jurus/aktif.gd").AKTIF.has(x))): petak = isi
	counts = _ints(d.counts, {}, 1 << 30)
	if _versi(d).naturalnocasecmp_to("4.0") < 0: _susulkan(_kamus(d, "alat"))
	dao.muat(d.get("dao"))
	h = _kamus(d, "alat")
	for k: String in alat: alat[k] = h[k] if h.get(k) is String and _jenis(h[k]) == ("senjata" if k == "siaga" else k) else ""
	tribulation = false
	xp = clampf(d.xp, 0.0, xp_need() * 2.0)
	play_time = _num(d, "play_time", 0.0)
	World.tod = fposmod(_num(d, "tod", 0.35), 1.0)
	World.day = maxi(1, int(_num(d, "day", 1.0)))
	var a: Variant = d.get("pos")
	pos = Vector2(a[0], a[1]) if a is Array and a.size() == 2 and a[0] is float and a[1] is float else Vector2.ZERO
	if d.hp <= 0.0 or _versi(d) != VERSI and not Wil.ada(peta): pos = Vector2.ZERO      # pulaunya dibangun ulang di 4.0: titik lama bisa jatuh di laut
	Sekte.muat(_kamus(d, "babak2"))
	hp = clampf(d.hp, 0.0, max_hp())      # sesudah Sekte.muat: anugerah kuil ikut menentukan batasnya
	qi = clampf(d.qi, 0.0, max_qi())
	_begin()
	return true

## Simpanan sebelum 4.0 sudah melewati adegan yang sekarang memberi Dao Fruit dan senjata jenis baru: diberikan sekali di sini.
func _susulkan(dipakai: Dictionary) -> void:
	var lewat: Array = D.QUESTS.slice(0, quest) + sampingan.keys().filter(func(k: String) -> bool: return sampingan[k] < 0).map(func(k: String) -> Dictionary: return D.SIDE[k])
	for q: Dictionary in lewat:
		if q.id != tunda:      # yang ditunda adegannya diputar ulang dan memasangnya sendiri; hadiahnya tidak
			for m in RegEx.create_from_string("buah_dao_\\d+").search_all(str(q.done)): bendera[m.get_string()] = true
		for k: String in q.reward: if _jenis(k) == "senjata" and D.Senjata.jenis(k) != "pedang" and not inv.has(k) and not k in dipakai.values(): inv[k] = 1

func _kamus(d: Dictionary, k: String) -> Dictionary: return d[k] if d.get(k) is Dictionary else {}
func _num(d: Dictionary, k: String, def: float) -> float:
	return d[k] if d.get(k) is float else def

func _ints(src: Dictionary, known: Dictionary, top: int) -> Dictionary:
	var out := {}
	for k in src:
		if (known.is_empty() or known.has(k)) and src[k] is float and src[k] > 0.0: out[k] = mini(int(src[k]), top)
	return out

# ---------- Angka ----------
func max_hp() -> float: return 100.0 * pow(1.2, stage) * (1.0 + bonus_alat("jubah")) * (1.0 + Sekte.dewa.anugerah().darah) * (1.0 + dao.n("darah"))
func max_qi() -> float: return (60.0 + 12.0 * stage) * (1.0 + bonus_alat("jimat")) * (1.0 + Sekte.dewa.anugerah().qi) * (1.0 + dao.n("qi"))
func atk() -> float: return 10.0 * pow(1.2, stage) * (1.0 + 0.1 * sword) * (1.0 + bonus_alat("senjata")) * (1.0 + Sekte.dewa.anugerah().serang) * (1.0 + dao.n("serang"))
## Babak dua tumbuh 1,205: di antara meditasi (1,18) dan xp musuh setingkat (1,22), supaya tiap tahap tetap 6 sampai 12 menit (test_ranah.gd).
func xp_need() -> float: return 80.0 * pow(1.33, mini(stage, 18)) * pow(1.15, clampi(stage - 18, 0, 6)) * pow(1.205, maxi(0, stage - 24))
func realm() -> int: return Ranah.ranah(stage)
func realm_name() -> String: return REALMS[realm()]
func stage_name() -> String: return Ranah.nama_tahap(stage)

## Laju meditasi per detik pada kepadatan Qi tertentu (World.qi_density). Bangunan di rumah menambah kepadatan, sampai KEPADATAN_MAX.
const KEPADATAN_MAX := 6.0
func meditation_rate(density: float) -> float:
	if peta == Wil.RUMAH and Sekte.berdiri: density += Sekte.bangunan.efek("qi")
	else: density += Sekte.rintis.qi()
	return 1.5 * pow(1.18, stage) * minf(density, KEPADATAN_MAX) * (1.0 + dao.n("semedi"))

## Satu hari semedi panjang: setara SEMEDI_DETIK meditasi di kepadatan Qi rumah. Sekitar seperlima tahap: dengan 240, menunggu lima karavan saja menaikkan 18 tahap dan meloncati tiga bab.
const SEMEDI_DETIK := 90.0
func semedi_sehari() -> void:
	gain_xp(meditation_rate(1.0) * SEMEDI_DETIK)
	hp = max_hp()
	qi = max_qi()

## Pengali atk() untuk jurus: daya dasar x tingkat x bonus akar roh. 0 bila belum dipelajari.
func skill_mult(id: String) -> float:
	var lv: int = skills.get(id, 0)
	if lv == 0: return 0.0
	return D.SKILLS[id].power * (1.0 + 0.2 * (lv - 1)) * (1.5 if id == root_element else 1.0) * (1.0 + D.Senjata.angka(jenis_senjata(), id + "_daya"))

## Wujud jurus: 1 dasar, 2 sampai 5 sesudah berevolusi.
func evo(id: String) -> int: return 1 + D.EVO_LV.filter(func(lv: int) -> bool: return skills.get(id, 0) >= lv).size()
func skill_name(id: String) -> String: return D.SKILLS[id].name if evo(id) == 1 else D.SKILLS[id].evo[evo(id) - 2][0]
func skill_desc(id: String) -> String: return D.SKILLS[id].desc if evo(id) == 1 else D.SKILLS[id].evo[evo(id) - 2][1]

## Jurus agung: "" bila terbuka, selain itu alasan masih terkunci.
func agung_kurang(id: String) -> String:
	if not D.AGUNG.has(id): return "Jurus tidak dikenal"
	var a: Dictionary = D.AGUNG[id]
	if realm() < a.ranah: return "Butuh ranah " + REALMS[a.ranah]
	if not Sekte.berdiri or Sekte.bangunan.lv("pustaka") < a.pustaka: return "Butuh Scripture Pavilion tingkat %d" % a.pustaka
	return ""
func agung_terbuka(id: String) -> bool: return agung_kurang(id) == ""
func agung_qi(id: String) -> float: return D.AGUNG[id].qi

func spend_qi(n: float) -> bool:
	if qi < n: return false
	qi -= n
	return true

# ---------- Kultivasi ----------
## Xp boleh menumpuk sampai dua kali kebutuhan; sisanya terbawa saat menerobos.
func gain_xp(n: float) -> void:
	if n <= 0.0 or stage >= MAX_STAGE: return
	var was := xp
	xp = maxf(xp, minf(xp + n, xp_need() * 2.0))
	if was < xp_need() and xp >= xp_need(): Bus.toast.emit("Qi-mu penuh. Tekan %s untuk menerobos" % Bus.tombol("breakthrough"))

func can_breakthrough() -> Dictionary:
	var r := {"ok": false, "major": MAJOR.has(stage + 1), "need_item": "", "why": ""}
	if r.major: r.need_item = MAJOR[stage + 1][0]
	if stage >= MAX_STAGE: r.why = "Kamu sudah di puncak"
	elif tribulation: r.why = "Heavenly Tribulation sedang turun"
	elif hp <= 0.0: r.why = "Kamu sedang tumbang"
	elif xp < xp_need(): r.why = "Qi belum penuh"
	elif r.major and item_count(r.need_item) < 1: r.why = "Butuh " + D.ITEMS[r.need_item].name
	else: r.ok = true
	return r

func try_breakthrough() -> bool:
	var c := can_breakthrough()
	if not c.ok: return _deny(c.why)
	if not c.major:
		_advance(false)
		return true
	take_item(c.need_item, 1)
	tribulation = true
	Bus.tribulation_started.emit(MAJOR[stage + 1][1])
	return true

## Luka satu sambaran petir terobosan; Tribulation Altar meringankannya.
func petir_hp() -> float: return max_hp() * 0.17 * (1.0 - minf(0.5, Sekte.bangunan.efek("tahan_petir")))

func finish_tribulation(ok: bool) -> void:
	if not tribulation: return
	tribulation = false
	if ok:
		_advance(true)
	else:
		if kesulitan != "santai": xp = minf(xp, xp_need()) * 0.7
		Bus.toast.emit("Terobosan gagal. Pil hancur, tetapi jalannya masih ada")
	Bus.tribulation_ended.emit(ok)

func _advance(major: bool) -> void:
	xp = maxf(0.0, xp - xp_need())
	stage += 1
	if stage >= MAX_STAGE: xp = 0.0
	hp = max_hp()
	qi = max_qi()
	Bus.stage_up.emit(stage, major)
	Bus.quest_changed.emit()

func _on_died() -> void:
	if tribulation: finish_tribulation(false)
	elif kesulitan != "santai": xp = maxf(0.0, xp - xp_need() * 0.1)

func _deny(why: String) -> bool:
	Bus.toast.emit(why)
	Sfx.play("denied")
	return false

# ---------- Barang & ekonomi ----------
## "stone" masuk ke batu roh, lainnya ke tas.
func add_item(id: String, n := 1) -> void:
	if n <= 0 or not D.ITEMS.has(id): return
	if id == "stone": stones += n
	else: inv[id] = inv.get(id, 0) + n
	Bus.item_gained.emit(id, n)
	_quest_touch("collect", id)

func item_count(id: String) -> int: return stones if id == "stone" else inv.get(id, 0)

func take_item(id: String, n := 1) -> bool:
	if n < 0 or item_count(id) < n: return false
	if id == "stone": stones -= n
	else:
		inv[id] = inv.get(id, 0) - n
		if inv[id] <= 0: inv.erase(id)
	_quest_touch("collect", id)
	return true

func ubah_kunci(id: String) -> void:
	if D.ITEMS.has(id) and id != "stone" and not kunci.erase(id): kunci[id] = true
## Harga untuk mengurutkan tas: harga umum pasar, atau harga jual ke Boss Qian selama pemain belum berdagang.
func harga_umum(id: String) -> int: return D.Barang.harga(id) if Sekte.dagang() and D.Barang.dagang(id) else D.ITEMS[id].sell
## Alasan barang ini tidak boleh dijual lewat jalur mana pun; kosong = boleh.
func tolak_jual(id: String) -> String: return "%s terkunci. Buka kuncinya di Tas dulu" % D.ITEMS[id].name if kunci.has(id) else ""

## Alasan sebuah pil belum bisa ditelan sekarang; kosong = boleh. Dipakai juga oleh layar tas.
func tolak_pil(id: String) -> String:
	match id:
		"p_heal", "p_heal2": return "Darahmu masih penuh" if hp >= max_hp() else "Pil tadi masih bekerja. Tunggu %d detik" % ceili(jeda_pil) if jeda_pil > 0.0 else ""
		"p_qi", "p_qi2": return "Qi-mu masih penuh" if qi >= max_qi() else ""
		"p_latih", "p_latih2":
			if stage >= MAX_STAGE: return "Kamu sudah di puncak"
			if xp >= xp_need(): return "Qi-mu sudah penuh. Menerobos dulu"
			return "Meridianmu masih panas. Besok lagi" if counts.get("hari_latih", 0) == World.day else ""
	var jenis: String = D.ITEMS.get(id, {}).get("kind", "")
	return "Pil ini ditelan saat menerobos (%s)" % Bus.tombol("breakthrough") if jenis == "terobosan" else "Pil ini untuk muridmu" if jenis == "pil" else "Tidak bisa ditelan"

func use_pill(id: String) -> bool:
	if hp <= 0.0: return false
	if dao.dilarang("pil"): return _deny("Dao yang kamu pilih melarangmu menelan pil")
	if id in ["p_heal", "p_qi"] and item_count(id) == 0 and item_count(id + "2") > 0: id += "2"      # tombol cepat tidak bilang habis selagi yang besar masih ada
	var why := tolak_pil(id)
	if why != "": return _deny(why)
	if not take_item(id, 1): return _deny("%s habis" % D.ITEMS[id].name)
	match id:
		"p_heal": hp = minf(max_hp(), hp + max_hp() * 0.5)
		"p_heal2": hp = max_hp()
		"p_qi": qi = minf(max_qi(), qi + max_qi() * 0.6)
		"p_qi2": qi = max_qi()
		"p_latih", "p_latih2":
			counts["hari_latih"] = World.day      # satu butir sehari, supaya ranah tidak bisa dibeli
			gain_xp(1.5 * pow(1.18, stage) * SEMEDI_DETIK * (1.0 if id == "p_latih" else 2.0))
	if id.begins_with("p_heal"): jeda_pil = JEDA_PIL
	Sekte.pasar.lepas_modal(id, 1)
	Sfx.play("heal")
	dao.picu("pil")
	return true

func _jenis(id: String) -> String: return D.ITEMS.get(id, {}).get("kind", "")

## Bonus perlengkapan (0,04 = 4%): tingkat barang = angka terakhir id-nya.
func bonus_alat(slot: String) -> float: return D.ALAT[slot].bonus * int(alat[slot].right(1)) if alat[slot] != "" else 0.0

## Pakai senjata, jubah, atau jimat dari tas; yang lama kembali ke tas.
func pakai_alat(id: String) -> bool:
	var slot := _jenis(id)
	if not alat.has(slot): return _deny("Tidak bisa dipakai")
	if not take_item(id, 1): return _deny("Barangnya tidak ada")
	if slot == "senjata" and alat.senjata != "" and alat.siaga == "" and boleh_siaga() and D.Senjata.jenis(id) != jenis_senjata():
		alat.siaga = alat.senjata
		alat.senjata = ""
	_ganti_alat(slot, id)
	Bus.toast.emit("%s dipakai" % D.ITEMS[id].name)
	return true

func lepas_alat(slot: String) -> bool:
	if alat.get(slot, "") == "": return false
	_ganti_alat(slot, "")
	return true

func _ganti_alat(slot: String, id: String) -> void:
	var lama: String = alat[slot]
	if lama != "": inv[lama] = inv.get(lama, 0) + 1      # langsung ke tas: bukan barang baru
	alat[slot] = id
	hp = minf(hp, max_hp())
	qi = minf(qi, max_qi())

## Jenis senjata di tangan: pedang golok tombak palu kipas busur belati kecapi.
func jenis_senjata() -> String: return D.Senjata.jenis(alat.senjata)

## Dua senjata siaga sejak bab 4. Slot kosong = jian latihan, jadi menukar dengan slot kosong tetap berarti.
func boleh_siaga() -> bool: return syarat("misi:bara")
func tukar_senjata() -> bool:
	if not boleh_siaga(): return _deny("Dua senjata siaga baru bisa mulai bab 4. Untuk sekarang, ganti lewat Tas")
	if alat.senjata == alat.siaga: return _deny("Belum ada senjata siaga. Pakai senjata jenis lain dari Tas")
	var s: String = alat.senjata
	alat.senjata = alat.siaga
	alat.siaga = s
	Sfx.play("rogue_draw")
	Bus.toast.emit(D.ITEMS[alat.senjata].name if alat.senjata != "" else "Jian latihan")
	return true

func recipe_open(id: String) -> bool: return D.RECIPES.has(id) and quest >= D.RECIPES[id].quest and stage >= D.RECIPES[id].get("tahap", 0)
func resep_kurang(id: String) -> String:
	if not D.RECIPES.has(id) or recipe_open(id): return ""
	if not D.RECIPES[id].has("tahap"): return "Madam Su belum mau membagi resep ini"
	return "Resep ini dari benua seberang. Lanjutkan cerita dulu" if quest < D.RECIPES[id].quest else "Baru bisa dibuat di " + Ranah.nama_tahap(D.RECIPES[id].tahap)

## Resep yang namanya sudah boleh dilihat pemain; yang dari benua seberang baru sesudah ia sampai di sana.
func resep_dikenal(id: String) -> bool: return recipe_open(id) or D.RECIPES[id].has("tahap") and bendera.has("benua")

## Kegunaan barang, sebatas yang sudah diketahui pemain. Cara mendapatkannya: Sekte.kas.sumber().
func guna(id: String) -> Array[String]:
	var out: Array[String] = []
	var tulis := func(awal: String, isi: Array) -> void:
		if isi: out.append("%s %s%s" % [awal, ", ".join(isi.slice(0, 3)), ", dan %d lagi" % (isi.size() - 3) if isi.size() > 3 else ""])
	var nama_ := func(k: String) -> String: return D.ITEMS[k].name
	tulis.call("Racik", D.RECIPES.keys().filter(func(k: String) -> bool: return D.RECIPES[k].need.has(id) and resep_dikenal(k)).map(nama_))
	if id == "ore" or sword_price().has(id): out.append("Tempa senjata")
	if Sekte.berdiri:
		var B: Dictionary = Sekte.bangunan.D.B
		tulis.call("Bangun", B.keys().filter(func(b: String) -> bool: return B[b][6].has(id)).map(func(b: String) -> String: return B[b][0]))
		tulis.call("Pesanan", Sekte.bangunan.RESEP.keys().filter(func(k: String) -> bool: return Sekte.bangunan.RESEP[k][1].has(id) and not (D.RECIPES.has(k) and D.RECIPES[k].need.has(id))).map(nama_))
		if Sekte.murid.PORSI.has(id): out.append("Makanan murid")
	tulis.call("Hadiah untuk", hati.keys().filter(func(n: String) -> bool: return hadiah.has(n) and D.NPCS[n].get("suka", {}).has(id)).map(func(n: String) -> String: return D.NPCS[n].name))
	return out

func craft_maks(id: String) -> int:
	return D.RECIPES[id].need.keys().reduce(func(n: int, k: String) -> int: return mini(n, item_count(k) / int(D.RECIPES[id].need[k])), BELI_MAKS)

func kurang_racik(id: String, n: int) -> Dictionary:
	var out := {}
	for k: String in D.RECIPES[id].need: if item_count(k) < D.RECIPES[id].need[k] * n: out[k] = int(D.RECIPES[id].need[k]) * n - item_count(k)
	return out

## Ongkos dicarikan bahan: dua kali harga Boss Qian, atau tiga kali harga pasar untuk yang tidak ia jual. Harus di atas harga jual tertinggi barang jadinya di kota mana pun (test_curang.gd).
func harga_pesan(bahan: Dictionary) -> int:
	return bahan.keys().reduce(func(a: int, k: String) -> int: return a + bahan[k] * (D.ITEMS[k].buy * 2 if D.ITEMS[k].buy > 0 else D.Barang.harga(k) * 3), 0)

## pesan = bahan yang kurang dibeli dan langsung masuk kuali; tidak pernah lewat tas, jadi tidak bisa dijual lagi atau dipakai untuk misi mencari bahan.
func craft(id: String, n := 1, pesan := false) -> bool:
	if n < 1 or n > BELI_MAKS or not D.RECIPES.has(id): return false
	if not recipe_open(id): return _deny(resep_kurang(id))
	var need: Dictionary = D.RECIPES[id].need
	var kurang := kurang_racik(id, n)
	if kurang and not pesan: return _deny("Kurang %d %s" % [kurang.values()[0], D.ITEMS[kurang.keys()[0]].name])
	var ongkos := harga_pesan(kurang)
	if ongkos > 0:
		if not take_item("stone", ongkos): return _deny("Spirit stone tidak cukup")
		Sfx.play("coin")
		Sekte.pasar.tambah_modal(id, n, ongkos)
	for k in need: if need[k] * n > kurang.get(k, 0): take_item(k, need[k] * n - kurang.get(k, 0))
	counts["craft_" + id] = counts.get("craft_" + id, 0) + n
	Sfx.play("forge" if alat.has(_jenis(id)) else "craft")
	add_item(id, n)
	return true

const BELI_MAKS := 9999      # di atas ini perkalian harga bisa meluap jadi gratis
func buy(id: String, n := 1) -> bool:
	if n < 1 or n > BELI_MAKS or not D.ITEMS.has(id) or D.ITEMS[id].buy <= 0 or not syarat(D.ITEMS[id].get("jual", "")): return false
	if not take_item("stone", D.ITEMS[id].buy * n): return _deny("Spirit stone tidak cukup")
	Sfx.play("coin")
	add_item(id, n)
	Sekte.pasar.tambah_modal(id, n, D.ITEMS[id].buy * n)
	return true

func sell(id: String, n := 1) -> bool:
	if n < 1 or not D.ITEMS.has(id) or D.ITEMS[id].sell <= 0: return false
	if kunci.has(id): return _deny(tolak_jual(id))
	if not take_item(id, n): return _deny("Barangnya tidak ada")
	Sekte.pasar.lepas_modal(id, n)
	add_item("stone", D.ITEMS[id].sell * n)
	return true

## Biaya tempa berikutnya {stone, ore, lalu bahan benua mulai +11}; kosong bila sudah puncak.
func sword_price() -> Dictionary:
	if sword >= D.SWORD_MAX: return {}
	var c := {"stone": 40 * (sword + 1) * (sword + 1), "ore": 3 + 2 * sword}
	if sword >= 10: for b: String in D.BAHAN_PEDANG[(sword - 10) / 5]: c[b] = 1 + (sword - 10) % 5 / 2
	return c

func upgrade_sword() -> bool:
	var c := sword_price()
	if c.is_empty(): return _deny("Senjatamu sudah sempurna")
	for k: String in c: if k != "stone" and item_count(k) < c[k]: return _deny("Butuh %d %s" % [c[k], D.ITEMS[k].name])
	if not take_item("stone", c.stone): return _deny("Butuh %d spirit stone" % c.stone)
	for k: String in c: if k != "stone": take_item(k, c[k])
	sword += 1
	Sfx.play("forge")
	Bus.toast.emit("Senjata ditempa: tingkat %d" % sword)
	_quest_touch("sword")
	return true

## Syarat tingkat jurus berikutnya {stone, stage}; kosong bila sudah puncak.
func skill_price(id: String) -> Dictionary:
	var lv: int = skills.get(id, 0)
	if lv >= D.SKILL_MAX: return {}
	return {"stone": D.SKILLS[id].cost * (lv + 1) * (lv + 1), "stage": D.SKILLS[id].stage + lv * 3 / 2 if lv < 8 else 24 + 4 * (lv - 7)}      # tingkat 9 di tahap 28, tingkat 20 di tahap 72

## Pelajari jurus baru, atau naikkan tingkatnya bila sudah dikuasai.
func learn(id: String) -> bool:
	if not D.SKILLS.has(id): return false
	var c := skill_price(id)
	if c.is_empty(): return _deny("Jurus ini sudah sempurna")
	if stage < c.stage: return _deny("Ranahmu belum cukup untuk jurus ini")
	if not take_item("stone", c.stone): return _deny("Butuh %d spirit stone" % c.stone)
	var lama := skill_name(id)
	skills[id] = skills.get(id, 0) + 1
	if skills[id] in D.EVO_LV:
		Sfx.play("levelup")
		Bus.toast.emit("%s berevolusi menjadi %s!" % [lama, skill_name(id)])
		Bus.jurus.emit("evolusi:" + id, Vector2.ZERO, Vector2.ZERO)
	else:
		Sfx.play("learn")
		Bus.toast.emit("%s tingkat %d" % [lama, skills[id]])
	_quest_touch("learn")
	return true

# ---------- Musuh ----------
func kill_xp(kind: String, level: int) -> float:
	return 6.0 * pow(1.22, level) * D.ENEMIES[kind].xp if D.ENEMIES.has(kind) else 0.0

func _on_kill(kind: String, level: int, _at: Vector2) -> void:
	counts[kind] = counts.get(kind, 0) + 1
	gain_xp(kill_xp(kind, level) * (1.0 + dao.n("xp")))
	_quest_touch("kill", kind)

# ---------- Cerita: syarat, efek, warga ----------
## "a & b | c": bendera, !bendera, hati:laras:6, pasangan[:x], teman[:x], peta:x, misi:x (sudah dimulai), sesudah:x (sudah selesai), sebelum:x.
func syarat(s: String) -> bool:
	if s == "": return true
	for atau in s.split("|"):
		var ok := true
		for dan in atau.split("&"): ok = ok and _satu(dan.strip_edges())
		if ok: return true
	return false

func _satu(s: String) -> bool:
	if s.begins_with("!"): return not _satu(s.substr(1))
	var b := s.split(":")
	match b[0]:
		"hati": return int(hati.get(b[1], 0)) >= int(b[2])
		"pasangan": return pasangan != "" if b.size() == 1 else pasangan == b[1]
		"teman": return teman != "" if b.size() == 1 else teman == b[1]
		"peta": return peta == b[1]
		"misi": return D.misi(b[1]) >= 0 and quest >= D.misi(b[1])
		"sesudah": return D.misi(b[1]) >= 0 and quest > D.misi(b[1])
		"sebelum": return quest <= D.misi(b[1])
		"sampingan": return sampingan.get(b[1], 0) == -1
		"sekte": return Sekte.hitung(":".join(b.slice(1, -1))) >= int(b[-1])      # sekte:murid:10, sekte:bangunan:aula:3
		"stage": return stage >= int(b[1])
		"dao": return _cabang_utama() == b[1]      # dao:api
		"senjata": return jenis_senjata() == b[1]      # senjata:tombak, yang sedang dipegang
	return bendera.has(s)

## Cabang Dao Tree di luar senjata yang paling banyak diberi poin, supaya adegan bisa menanggapi jalan pemain. "" = belum ada.
func _cabang_utama() -> String:
	var isi := {"": 0}
	var out := ""
	for id: String in dao.semua_punya():
		var c: String = dao.simpul()[id].cabang
		if D.Senjata.SENJATA.has(c): continue
		isi[c] = isi.get(c, 0) + dao.harga(id) * dao.punya(id)
		if isi[c] > isi[out]: out = c
	return out

## Efek satu baris adegan atau pilihan.
func terap(e: Dictionary) -> void:
	if e.has("set"):
		if e.set.begins_with("buah_dao_") and not bendera.has(e.set): Bus.toast.emit("Dao Fruit: kamu dapat 1 Dao Point")
		bendera[e.set] = true
	for k in e.get("hati", {}): ubah_hati(k, e.hati[k])
	for k in e.get("beri", {}): add_item(k, e.beri[k])
	if e.has("pasangan"):
		pasangan = e.pasangan
		bendera["teman_" + pasangan] = true
		ajak(pasangan)
	if e.has("teman"): ajak(e.teman)
	if e.has("ambil"): mulai_sampingan(e.ambil)
	if e.has("sekte"): Sekte.terap(e.sekte)
	if e.has("jam"): World.tod = e.jam
	if e.has("set"):
		if teman != "" and e.set == "laras_khianat" and not boleh_ajak(teman): teman = ""      # ia pergi malam itu, juga bila sedang ikut
		Bus.quest_changed.emit()

func ubah_hati(id: String, n: int) -> void:
	if not hati.has(id): return
	var was: int = hati[id]
	hati[id] = clampi(was + n, 0, HATI_MAX)
	if hati[id] > was: Bus.toast.emit("%s makin dekat denganmu" % D.NPCS[id].name)
	elif hati[id] < was: Bus.toast.emit("%s menjauh sedikit" % D.NPCS[id].name)

## Ajak seseorang berjalan bersama; "" = berpisah.
func ajak(id: String) -> void:
	teman = id if hati.has(id) else ""
	Bus.quest_changed.emit()

func boleh_ajak(id: String) -> bool: return hati.has(id) and bendera.has("teman_" + id) and (id != "laras" or not bendera.has("laras_khianat") or bendera.has("laras_pulang"))

## Hadiah: satu per hari untuk tiap orang. Kesukaan memberi lebih.
func beri_hadiah(npc: String, id: String) -> int:
	if not hati.has(npc) or hadiah.get(npc, 0) == World.day or not take_item(id, 1): return 0
	hadiah[npc] = World.day
	var n: int = D.NPCS[npc].get("suka", {}).get(id, 0)
	if n > 0: ubah_hati(npc, n)
	return n

func npc_ada(id: String) -> bool:
	if id == teman or Sekte.perang.tokoh_tempur(id): return false
	var ada: Dictionary = D.NPCS.get(id, {}).get("ada", {})
	return ada.is_empty() or ada.has(World.peta) and syarat(ada[World.peta])

func segarkan_warga() -> void:
	var baru: Array[Dictionary] = []
	for n in World.warga:
		if not npc_ada(n.id): continue
		if not Sekte.rintis.berjaga(n.id): baru.append(n); continue
		var i := World.npcs.find_custom(func(x: Dictionary) -> bool: return x.id == n.id and x.has("jaga"))
		baru.append(World.npcs[i] if i >= 0 else {"id": n.id, "pos": n.pos, "ikut": true, "jaga": true})      # titiknya milik actors/penjaga.gd
	for n in World.npcs: if n.get("ikut", false) and n.id == teman: baru.append(n)      # titik milik actors/pendamping.gd
	if baru == World.npcs: return
	World.npcs = baru
	Bus.warga_berubah.emit()

## Dipanggil sesudah dunia dibangun dan saat misi bergeser: tingkat musuh dan warga peta ini.
func segarkan_peta() -> void:
	_hab.clear()
	var r := tingkat_liar(World.peta)
	World.lv_dasar = r[1]
	World.lv_rentang = r[2]
	segarkan_warga()

## [syarat, tingkat musuh dekat rumah, tambahannya sampai tepi peta]: baris terakhir yang terpenuhi.
func tingkat_liar(id: String) -> Array: return D.PETA[id].lv.filter(func(r: Array) -> bool: return syarat(r[0]))[-1]

func peta_terbuka(id: String) -> bool: return syarat(D.PETA[id].buka)

# ---------- Quest & dialog ----------
func _q() -> Dictionary: return D.QUESTS[quest] if quest < D.QUESTS.size() else {}

func _hitung(q: Dictionary, base: int) -> int:
	match q.type:
		"talk": return 1
		"stage": return stage
		"collect": return item_count(q.what)
		"sword": return sword
		"learn": return skills.size()
		"sekte": return Sekte.hitung(q.what)
		"go": return int(peta == q.what and World.peta == q.what)
		"tempat":
			var p := get_tree().get_first_node_in_group("player") as Node2D
			return int(p != null and World.peta == q.peta and World.tempat.has(q.what) and p.position.distance_to(World.tempat[q.what]) < 70.0)      # jalan otomatis bisa berhenti sejauh 64
		"kill": # bos dihitung sejak awal, supaya tidak buntu bila sudah dikalahkan lebih dulu
			return counts.get(q.what, 0) - (0 if D.ENEMIES[q.what].get("boss", false) else base)
	return 0

func quest_progress() -> int:
	var q := _q()
	return 0 if q.is_empty() else clampi(_hitung(q, counts.get("base", 0)), 0, q.goal)

func quest_ready() -> bool: return quest < D.QUESTS.size() and quest_progress() >= D.QUESTS[quest].goal

## Musuh yang sedang dicari misi utama dan kisah sampingan, termasuk penjatuh bahan misi.
func buruan() -> Array[String]:
	var out: Array[String] = []
	var semua: Array = [_q()]
	for id in sampingan: if sampingan[id] >= 0: semua.append(D.SIDE[id])
	for q: Dictionary in semua:
		if q.get("type") == "kill": out.append(q.what)
		elif q.get("type") == "collect":
			for k in D.TEMPUR: if D.TEMPUR[k].get("jatuh", {}).has(q.what): out.append(k)
	return out

func quest_info() -> Dictionary:
	var q := _q()
	if q.is_empty():
		return {"title": "Jalan Tanpa Ujung", "desc": "Kisah utama sudah tamat, tapi sektemu jalan terus. Kejar Primordial Origin, kisah sampingan, atau daerah yang belum kamu kuasai.", "progress": 1, "goal": 1, "target": null, "ready": false}
	var ready := quest_ready()
	var desc: String = Bus.isi_tombol(q.desc)
	if ready and q.type != "talk" and q.npc != "": desc = "Selesai. Temui %s." % D.NPCS[q.npc].name
	var di := _tempat_misi(q, ready)
	var jauh := di != "" and di != World.peta
	if jauh and q.type != "go": desc += _petunjuk(di)
	return {"title": q.title, "desc": desc, "progress": quest_progress(), "goal": q.goal, "target": _arah_ke(di) if jauh else _target(q, ready), "ready": ready}

## Peta tempat misi utama menunggu; "" bila bisa dikerjakan di mana saja.
func tujuan_peta() -> String:
	var q := _q()
	return "" if q.is_empty() else _tempat_misi(q, quest_ready())

func _tempat_misi(q: Dictionary, ready: bool) -> String:
	if ready: return lapor_di(q)
	match q.type:
		"go": return q.what
		"stage": return ""
		"sekte":
			if q.what.begins_with("rintis:"): return Sekte.rintis.tujuan(q.what.trim_prefix("rintis:"), q.peta)[0]
			return q.peta if q.what.get_slice(":", 0) in ["bangunan", "jumlah", "bangunan_total", "murid", "murid_inti"] else ""
		"collect": return _daerah_khas(q.what) if q.what in KHAS else q.peta
	return q.peta

## Pelapor bisa sudah pindah peta: ikuti dia, atau tetap di peta lapor bila ia sedang tidak di mana-mana.
func lapor_di(q: Dictionary) -> String:
	var ada: Dictionary = D.NPCS.get(q.npc, {}).get("ada", {})
	if not ada.has(q.lapor) or syarat(ada[q.lapor]): return q.lapor
	for p: String in ada: if syarat(ada[p]): return p
	return q.lapor

static var KHAS: Array = Wil.PROVINSI.values().map(func(p: Dictionary) -> String: return p.khas)
## Daerah terdekat di provinsi penghasil bahan khas ini; daerah sekarang bila memang di sana.
func _daerah_khas(id: String) -> String:
	var dari: String = World.peta if Wil.ada(World.peta) else Wil.RUMAH
	var best := ""
	for w: String in Wil.W:
		if Wil.PROVINSI[Wil.provinsi(w)].khas == id and (best == "" or Wil.jarak(dari, w) < Wil.jarak(dari, best)): best = w
	return best

## Sisi peta yang mengantar ke daerah lain, sepanjang sumbu yang masih lebih jauh.
func _sisi(di: String) -> String:
	var d := Wil.sel(di) - Wil.sel(World.peta)
	if absi(d.x) >= absi(d.y): return "timur" if d.x > 0 else "barat"
	return "selatan" if d.y > 0 else "utara"

func _petunjuk(di: String) -> String:
	var nama_: String = D.PETA[di].nama
	if not Wil.ada(di): return " Naik Cloud Boat%s ke %s." % [" dari " + Wil.nama(Wil.PELABUHAN) if Wil.ada(World.peta) and World.gerbang == Vector2.ZERO else "", nama_]
	if not Wil.ada(World.peta): return " Naik Cloud Boat ke %s%s." % [Wil.nama(Wil.PELABUHAN), "" if di == Wil.PELABUHAN else ", lalu jalan ke " + nama_]
	return " Tempatnya di %s, %d daerah dari sini. Jalan ke %s." % [nama_, Wil.jarak(World.peta, di), _sisi(di)]

## Titik di peta ini yang mengantar ke peta lain: tepi menuju daerah itu, atau tempat Cloud Boat.
func _arah_ke(di: String) -> Variant:
	if not Wil.ada(World.peta): return _gerbang()
	if not Wil.ada(di):
		if World.gerbang != Vector2.ZERO or World.peta == Wil.PELABUHAN: return _gerbang()
		di = Wil.PELABUHAN
	return World.masuk.get(_sisi(di))

func bab_sekarang() -> String:
	for i in D.BAB.size():
		for q in D.BAB[i].QUESTS: if q.id == _q().get("id", ""): return "Bab %d: %s" % [i + 1, D.BAB[i].JUDUL]
	return "Tamat"

func _gerbang() -> Variant: return null if World.gerbang == Vector2.ZERO else World.gerbang

## Tujuan penunjuk arah, atau null bila pemain harus menjelajah.
func _target(q: Dictionary, ready: bool) -> Variant:
	if q.type == "tempat": return World.tempat.get(q.what)
	if ready or q.type in ["sword", "learn"]: return _npc_pos(q.npc)
	if counts.has("serbuan_pulau") and World.tempat.has("serbuan") and (q.get("serbu", false) or q.what == "rintis:bertahan"): return World.tempat.serbuan      # barisan yang menunggu
	if q.type == "sekte" and q.what.begins_with("rintis:"): return World.tempat.get(Sekte.rintis.tujuan(q.what.trim_prefix("rintis:"), q.peta)[1])
	if q.type == "stage":
		if MAJOR.has(stage + 1) and item_count(MAJOR[stage + 1][0]) == 0: return _tempat_racik()
		return _nearest(World.crystals)
	if q.type == "collect":
		var dari := ""
		for k in D.TEMPUR: if D.TEMPUR[k].get("jatuh", {}).has(q.what) and (dari == "" or _hidup_di_sini(k) and not _hidup_di_sini(dari)): dari = k      # daftar satwa mulai dari yang paling banyak; yang langka tidak punya wilayah untuk ditunjuk
		return null if dari == "" else _buruan_di(dari)
	return _buruan_di(q.what) if q.type == "kill" else null

func _hidup_di_sini(kind: String) -> bool: return World.bos.has(kind) or D.spawn_di(World.peta).values().any(func(w: Dictionary) -> bool: return w.has(kind))

## Tempat meracik terdekat: kuali Madam Su, Alchemy Pavilion di rumah, atau jalan ke sana.
func _tempat_racik() -> Variant:
	for n in World.npcs: if D.NPCS.get(n.id, {}).get("role", "") == "racik": return n.pos
	for b in World.buildings: if b.art.begins_with("b_s_alkimia"): return b.pos
	return _arah_ke(Wil.RUMAH) if Wil.ada(World.peta) and World.peta != Wil.RUMAH else _gerbang()

func _buruan_di(kind: String) -> Variant:
	if World.bos.has(kind): return World.bos[kind]
	var at: Array[Vector2] = []
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.get("kind") == kind: at.append(e.position)
	return _nearest(at) if not at.is_empty() else _habitat(kind)

var _hab := {}      # kind -> {from, at}; beberapa buruan bisa dicari sekaligus.
## Wilayah terdekat tempat buruan quest muncul; null bila pemain sudah berdiri di sana.
func _habitat(kind: String) -> Variant:
	if not World.ready_data(): return null
	var tanah := []           # peta lain: jenis tanah tempat musuh ini terdaftar di SPAWN
	var air := kind == "snake"
	var far := 20.0
	if World.peta == "embun":
		if not D.HABITAT.has(kind): return null
		tanah = D.HABITAT[kind].ground
		far = D.HABITAT[kind].far
	else:
		var tabel: Dictionary = D.spawn_di(World.peta)
		var puncak := 0.0
		for g in tabel: puncak = maxf(puncak, tabel[g].get(kind, 0.0))
		for g in tabel:
			if tabel[g].get(kind, 0.0) * 2.0 < puncak: continue      # jalan tua gurun: mumi hanya sesekali lewat
			if not tabel[g].has(kind) or (tabel[g][kind] * 2.0 < tabel[g].values().max() and tabel[g].size() > 1): continue      # tunjuk hanya tempat ia benar-benar banyak
			if g is String: air = true
			else: tanah.append(g)
		if not tanah.is_empty(): air = false
		elif not air: return null      # tidak hidup di alam peta ini
	var p := get_tree().get_first_node_in_group("player") as Node2D
	var from: Vector2 = p.position if p else World.spawn
	if not _hab.has(kind) or from.distance_to(_hab[kind].from) > 160.0:
		var best := INF
		var at := Vector2.INF
		for k in 82 * 82 * 2:      # putaran kedua: petak sempit pun boleh bila tak ada hamparan luas
			if k == 82 * 82 and at != Vector2.INF: break
			var x := 6 + k % 82 * 3
			var y := 6 + k / 82 % 82 * 3
			var i := y * World.N + x
			if World.cliff[i] or World.solid[i] or (World.base_water[i] < 0.25 or World.base_water[i] > 1.0 if air else not World.ground0[i] in tanah or World.base_water[i] > 0.0): continue
			var c := World.center(Vector2i(x, y))
			if kind == "snake" and World.boss_naga != Vector2.ZERO and c.distance_to(World.boss_naga) < 45 * 16.0: continue      # jangan kirim pemula ke sarang naga
			if c.distance_to(World.spawn) > far * 16.0 and c.distance_squared_to(from) < best and not World.aman(c):
				if k < 82 * 82 and not air and not _hamparan(i, tanah): continue
				best = c.distance_squared_to(from)
				at = c
		_hab[kind] = {"from": from, "at": at}
	return null if _hab[kind].at == Vector2.INF or from.distance_to(_hab[kind].at) < 130.0 else _hab[kind].at

## Musuh muncul 20-27 petak dari pemain, jadi satu petak yang cocok saja tidak cukup.
func _hamparan(i: int, tanah: Array) -> bool:
	var n := 0
	for k in 24:
		var t := Vector2i(i % World.N, i / World.N) + Vector2i(Vector2.from_angle(k * TAU / 8.0) * (6 + k / 8 * 8))
		n += int(World.inside(t) and World.ground0[t.y * World.N + t.x] in tanah)
	return n >= 11

## Tokoh yang akan diajak bicara dari titik p, {} bila tidak ada. Yang ditunggu misi didahulukan, supaya tidak tertutup tetangganya.
func npc_dekat(p: Vector2) -> Dictionary:
	var tuju: String = _q().get("npc", "") if quest_ready() or _q().get("what", "") in ["anak", "rumah_tangga"] else ""      # dua misi ini diputuskan lewat obrolan, jadi didahulukan juga sebelum selesai
	var best := 34.0
	var out := {}
	for n in World.npcs:
		var d: float = p.distance_to(n.pos) + (14.0 if n.get("ikut", false) else 0.0)      # pendamping mengalah pada warga lain
		if d >= 34.0: continue
		if n.id == tuju: return n
		if d < best: best = d; out = n
	return out

func _npc_pos(id: String) -> Variant:
	for n in World.npcs:
		if n.id == id: return n.pos
	return null

func _nearest(points: Array[Vector2]) -> Variant:
	var p := get_tree().get_first_node_in_group("player") as Node2D
	var from: Vector2 = p.position if p else World.spawn
	var best: Variant = null
	for c in points:
		if best == null or from.distance_squared_to(c) < from.distance_squared_to(best): best = c
	return best

func _quest_touch(type: String, what := "") -> void:
	var q := _q()
	if q.get("type", "") == type and (what == "" or q.what == what):
		Bus.quest_changed.emit()
		return
	for id in sampingan:
		if sampingan[id] >= 0 and D.SIDE[id].type == type and (what == "" or D.SIDE[id].what == what):
			Bus.quest_changed.emit()
			return

## Misi dan kisah tanpa pelapor selesai sendiri; adegannya langsung diputar.
func _otomatis() -> void:
	for id in sampingan:
		if sampingan[id] >= 0 and D.SIDE[id].type == "tempat" and not bendera.has("tiba_" + id) and _hitung(D.SIDE[id], 0) > 0:
			bendera["tiba_" + id] = true
			Bus.toast.emit("Ditemukan: " + D.SIDE[id].title)
			Bus.quest_changed.emit()
	var q := _q()
	if q.is_empty() or q.npc != "" or tribulation or hp <= 0.0 or get_tree().paused or not Sekte.lapak.s.sesi.is_empty() or not quest_ready():
		_siap = 0.0
		return
	_siap += 0.25
	if _siap < (3.0 if q.type == "kill" else 1.0 if q.type == "go" else 0.0): return
	_siap = 0.0
	Bus.adegan.emit("", _selesai())

## Serahkan misi utama sekarang: hadiah, misi berikutnya, simpan. Mengembalikan adegan penutupnya.
func _selesai() -> Array:
	var q := _q()
	if q.type == "collect": take_item(q.what, q.goal)
	quest += 1
	tunda = q.id
	if q.id == "arga" and _lepas_melati(): Bus.toast.emit("Su Moli sudah pergi. Titipannya yang belum selesai dilepas dari jurnal.")
	var next := _q()
	counts["base"] = counts.get(next.get("what", ""), 0)
	Sfx.play("quest_done")      # sebelum hadiah, supaya bunyi pungutnya tertutup
	_hadiahi(q.reward)
	if not next.is_empty(): get_tree().create_timer(0.9).timeout.connect(func() -> void: Sfx.play("quest_new"))
	Bus.toast.emit("Selesai: " + q.title)
	segarkan_peta()
	Bus.quest_changed.emit()
	save_game()
	return q.done

## Su Moli tidak pernah muncul lagi sesudah Mo Chen kalah; kisah darinya yang belum dilaporkan akan tersangkut selamanya.
func _lepas_melati() -> bool:
	var ada := false
	for id: String in sampingan.keys():
		if sampingan[id] >= 0 and D.SIDE[id].npc == "melati":
			sampingan.erase(id)
			ada = true
	return ada

func _hadiahi(r: Dictionary) -> void:
	for id in r:
		if id == "xp": gain_xp(r.xp)
		else: add_item(id, r[id])

## Dipanggil UI saat dialog ditutup: adegan sudah dibaca sampai habis.
func adegan_habis() -> void:
	if tunda == "": return
	tunda = ""
	save_game()

## Dipanggil otomatis oleh Bus.talk. Menyelesaikan quest bila siap, lalu menetapkan isi dialog().
func on_talk(npc_id: String) -> void:
	var key := [npc_id, Engine.get_process_frames()]
	if key == _talk_key: return
	_talk_key = key
	var q := _q()
	if not q.is_empty() and q.npc == npc_id and q.lapor == World.peta and quest_ready():
		_said[npc_id] = _selesai()
		return
	for id in D.SIDE:
		var s: Dictionary = D.SIDE[id]
		var st := sampingan_status(id)
		if st == "siap" and s.npc == npc_id: _said[npc_id] = _selesai_sampingan(id)
		elif st == "tawar" and s.dari == npc_id:
			_said[npc_id] = s.tawar + [{"pilih": [{"t": "Serahkan padaku.", "ambil": id}, {"t": "Nanti dulu."}]}]
		else: continue
		return
	_said[npc_id] = _smalltalk(npc_id)

# ---------- Kisah sampingan ----------
## tutup | tawar | jalan | siap | selesai
func sampingan_status(id: String) -> String:
	var s: Dictionary = D.SIDE[id]
	if not sampingan.has(id): return "tawar" if syarat(s.buka) else "tutup"
	if sampingan[id] < 0: return "selesai"
	return "siap" if (bendera.has("tiba_" + id) if s.type == "tempat" else _hitung(s, sampingan[id]) >= s.goal) else "jalan"

func mulai_sampingan(id: String) -> void:
	if not D.SIDE.has(id) or sampingan.has(id): return
	sampingan[id] = counts.get(D.SIDE[id].what, 0)
	Sfx.play("quest_new")
	Bus.toast.emit("Kisah baru: " + D.SIDE[id].title)
	Bus.quest_changed.emit()

func _selesai_sampingan(id: String) -> Array:
	var s: Dictionary = D.SIDE[id]
	if s.type == "collect": take_item(s.what, s.goal)
	sampingan[id] = -1
	tunda = id      # adegan penutupnya masih membawa akibat; diputar ulang bila permainan ditutup di tengahnya
	bendera.erase("tiba_" + id)
	Sfx.play("quest_done")
	_hadiahi(s.reward)
	for k in s.hati: ubah_hati(k, s.hati[k])
	Bus.toast.emit("Selesai: " + s.title)
	Bus.quest_changed.emit()
	save_game()
	return s.done

## Kisah yang sedang berjalan untuk jurnal dan HUD: [{id, title, desc, progress, goal, ready, target}]
func kisah_berjalan() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id in sampingan:
		if sampingan[id] < 0: continue
		var s: Dictionary = D.SIDE[id]
		var siap := sampingan_status(id) == "siap"
		var di := _tempat_misi(s, siap)
		if di == "": di = World.peta
		var desc: String = "Selesai. Temui %s." % D.NPCS[s.npc].name if siap else s.desc
		if di != World.peta: desc += " (%s)" % D.PETA[di].nama
		out.append({"id": id, "title": s.title, "desc": desc, "goal": s.goal, "ready": siap, "progress": s.goal if siap else clampi(_hitung(s, sampingan[id]), 0, s.goal),
			"target": (_arah_ke(di) if Wil.ada(di) and Wil.ada(World.peta) else null) if di != World.peta else _npc_pos(s.npc) if siap else _target(s, false)})
	return out

## Ucapan NPC dari percakapan terakhir; bila belum pernah disapa, ucapan sesuai kemajuan quest. Tanpa efek samping.
func dialog(npc_id: String) -> Array:
	return _said[npc_id] if _said.has(npc_id) else _smalltalk(npc_id)

func _smalltalk(npc_id: String) -> Array:
	var q := _q()
	if q.get("say", {}).has(npc_id): return q.say[npc_id]
	for id in sampingan:
		if sampingan[id] >= 0 and D.SIDE[id].dari == npc_id and not D.SIDE[id].say.is_empty(): return D.SIDE[id].say
	var out: Array = ["..."]
	for o: Array in D.NPCS.get(npc_id, {}).get("obrol", []):
		if syarat(o[0]): out = o[1]
	return out
