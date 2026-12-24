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
signal topeng_berubah                        # pemain mulai atau berhenti menyamar

const KEYS := {
	"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN],
	"attack": [KEY_J], "dash": [KEY_SPACE], "skill1": [KEY_1], "skill2": [KEY_2], "skill3": [KEY_3],
	"skill4": [KEY_4], "skill5": [KEY_5], "meditate": [KEY_Q], "breakthrough": [KEY_B], "interact": [KEY_E],
	"fly": [KEY_F], "bag": [KEY_I], "map": [KEY_M], "heal": [KEY_H], "menu": [KEY_ESCAPE],
	"agung1": [KEY_Z], "agung2": [KEY_X], "agung3": [KEY_C], "agung4": [KEY_V], "sekte": [KEY_G], "kabar": [KEY_N],      # agung1..4 bisa diganti di pengaturan (ui.gd)
}

func _enter_tree() -> void:
	for a in KEYS:
		InputMap.add_action(a)
		for k in KEYS[a]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(a, ev)
	var m := InputEventMouseButton.new()
	m.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("attack", m)
