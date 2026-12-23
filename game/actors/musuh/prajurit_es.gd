extends "res://actors/enemy_minion.gd"
## Prajurit es bertarung seperti pendekar, tetapi hanya mengenal satu jurus: es.
func _windup(name_: String, dur: float, dir: Vector2) -> void:
	if name_ == "jurus": _skill = "es"
	super(name_, dur, dir)
