extends "res://actors/enemy_base.gd"
## Dasar kedua bos Lembah Kabut: tiga babak, dan kalah tanpa mati (menyerah sebentar, lalu hilang dalam asap).
const MENYERAH := 2.2
var phase := 1
var _ganti := false      # babak baru belum diumumkan
var _kalah := -1.0       # sisa detik menyerah; negatif = masih melawan

func setup(m: Node2D, k: String, p: Vector2, lv: int) -> void:
	super(m, k, p, lv)
	is_boss = true
	leash = 460.0

func hurt(amount: float, element: String, knock: Vector2) -> void:
	if _kalah >= 0.0: return
	super(amount, element, knock)
	var ph := 3 if hp < max_hp * 0.33 else (2 if hp < max_hp * 0.66 else 1)
	if _kalah < 0.0 and ph > phase:
		phase = ph
		_ganti = true

func _status(dt: float) -> void:
	super(dt)
	if state == S.RETURN and hp >= max_hp: phase = 1

func die(loot := true, hitung := true) -> void:
	if _kalah < 0.0:
		_kalah = MENYERAH
		hp = 1.0
		burn_t = 0.0; freeze_t = 0.0; stun_t = 0.0
		vel = Vector2.ZERO
		_to(S.RETREAT, 9.0)
		_menyerah()
	elif _kalah == 0.0: super(loot, hitung)

func step(dt: float) -> void:
	if _kalah <= 0.0 or dead: return super(dt)
	_kalah = maxf(0.0, _kalah - dt)
	_flash = maxf(0.0, _flash - dt)
	z = maxf(0.0, z - 260.0 * dt)
	if _kalah == 0.0:
		_asap()
		die()
	queue_redraw()

func _menyerah() -> void: pass

## Dunia dibongkar (menyeberang, ganti gaya, keluar) selagi ia menyerah: kemenangannya tetap dicatat.
func _exit_tree() -> void:
	if _kalah <= 0.0 or dead or not GS.playing: return
	dead = true
	Bus.enemy_killed.emit(kind, level, global_position)
	mgr.drop_loot(self)

func _vfx() -> Node: return get_tree().get_first_node_in_group("vfx")
func _asap() -> void:
	var v := _vfx()
	if v: for k in 7: v.muat(v.L.ATAS, v.J.ASAP, global_position + Vector2.from_angle(k * TAU / 7.0) * Vector2(12, 7) + World.naik(Vector2(0, -10)), 15.0, 0.9, v.Pal.ASAP, 0.0, 9.0, 0.0, k * 0.03, 1.0, 0.9)
	Sfx.play("dash", global_position)
