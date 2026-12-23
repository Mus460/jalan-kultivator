extends "res://actors/musuh/bos_benua.gd"
## Ling Xiao, utusan Heavenly Court. Semua serangannya rapi dan diumumkan: petak petir, sapuan bersih, tusukan sesudah membungkuk, pilar cahaya.
const SOPAN := {"petak": "Ling Xiao: Permisi, petir akan turun berbaris.", "sapu": "Ling Xiao: Mohon minggir sebentar. Ini mau disapu.", "pilar": "Ling Xiao: Maaf, tempat itu akan dipakai untuk pilar."}
var _sebut := {}

func _tabel() -> Dictionary:
	return {"tebas": [1, 0, 78, 0.45, "petir", 1, 1, 2], "kilat": [1, 60, 190, 0.62, "petir", 0, 1, 2], "petak": [1, 0, 260, 0.85, "petir", 0, 1, 1],
		"sapu": [2, 0, 260, 0.9, "angin", 0, 0, 1], "pilar": [2, 0, 260, 0.8, "petir", 0, 0, 0]}
func _kalimat() -> Dictionary:
	return {1: "Ling Xiao: Selamat datang. Mohon maaf, Anda tidak ada di daftar tamu.", 2: "Ling Xiao: Aduh, lantainya jadi kotor. Izinkan saya bereskan.",
		3: "Ling Xiao: Boleh saya bertanya? ...Duduk itu rasanya bagaimana?", "kalah": "Ling Xiao: Terima kasih atas waktunya. Saya... ingin duduk sebentar."}
func _pembuka() -> String: return "sapu" if phase == 2 else "petak"
func _warna() -> Color: return Color("e6dcff")
func _pal() -> int: return V.Pal.PETIR

func _mulai(j: String, to: Vector2) -> void:
	if SOPAN.has(j) and not _sebut.has(j):      # tiap jurus diumumkan sekali
		_sebut[j] = true
		if not state == S.WINDUP: Bus.toast.emit(SOPAN[j])
	super(j, to)

func _lepas(_to_: Vector2) -> void:
	var pp: Vector2 = mgr.player_pos()
	match atk:
		"petak":      # baris dan lajur bergantian; petak di sela barisnya aman
			t = 0.6
			var tegak_ := _rantai % 2 == 1
			for b in 3: for k in 7:
				var o := Vector2((b - 1) * 58.0, (k - 3) * 34.0)
				_tanda(pp + (o if tegak_ else Vector2(o.y, o.x)), 18.0, 0.75 + b * 0.12, 0.9)
		"sapu":      # dinding angin maju, satu celah
			t = 0.9
			var celah := randi() % 7
			for m in 5: for k in 7:
				if k == celah: continue
				_tanda(position + aim * (34.0 + m * 40.0) + aim.orthogonal() * (k - 3) * 36.0, 20.0, 0.5 + m * 0.3, 0.85, "angin")
		"pilar":
			t = 0.6
			for k in 2 + phase:
				var p := pp + (Vector2.from_angle(k * TAU / 4.0 + randf()) * 54.0 if k else Vector2.ZERO)
				for q in 2: _tanda(p, 30.0, 0.9 + q * 0.7, 0.8)

func _draw_body() -> void:
	super()
	if _kalah < 0.0 and not dead:      # lingkar cahaya tipis; tidak ada setitik debu pun padanya
		draw_arc(Vector2(0, -float(d.tex.y) + 8.0), 11.0, 0.0, TAU, 24, Color(1.0, 0.95, 0.75, 0.75), 1.0)
