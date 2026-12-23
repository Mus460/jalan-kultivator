extends "res://actors/enemy_minion.gd"
## Boneka Pedang: tidak minum pil, tidak berkelit, hanya menebas dan melempar bilah angin. Kayu, jadi bunyinya kayu.
func setup(m: Node2D, k: String, p: Vector2, lv: int) -> void:
	super(m, k, p, lv)
	_pill = false

func _voice(_what: String) -> void: Sfx.play("hit_wood", global_position)

func _chase(_dt: float, to: Vector2, dist: float) -> void:
	face = to.normalized()
	if cd <= 0.0 and dist < 36.0:
		_combo = 0
		_windup("tebas", 0.42, to)
	elif cd <= 0.0 and dist > 80.0 and dist < 150.0 and los(position + to):
		_skill = "angin"
		_spot = mgr.player_pos()
		_windup("jurus", 0.7, to)
	elif dist > 26.0: _go(to)
