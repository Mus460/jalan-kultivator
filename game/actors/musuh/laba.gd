extends "res://actors/enemy_minion.gd"
## Laba-laba Bambu: meludah benang dari jauh, lalu menerkam dari dekat. Meminjam gigitan dan semprotan ular, tetapi hidup di darat.
func setup(m: Node2D, k: String, p: Vector2, lv: int) -> void:
	super(m, k, p, lv)
	swims = false

func _bad_water(w: float) -> bool: return w > World.SHALLOW

func _chase(dt: float, to: Vector2, dist: float) -> void:
	face = to.normalized()
	_aux -= dt
	if _aux <= 0.0:
		_aux = randf_range(0.8, 1.6)
		_strafe = -_strafe
	if cd <= 0.0 and dist < 52.0 and mgr.may_attack(self): _windup("gigit", 0.42, to)
	elif cd <= 0.0 and dist > 70.0 and dist < 150.0 and los(position + to): _windup("semprot", 0.6, to)
	elif dist > 95.0: _go(to)
	else: _go(to.rotated(1.1 * _strafe), 0.75)
