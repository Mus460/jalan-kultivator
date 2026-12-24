extends "res://tests/tamat.gd"
func bicara(id: String) -> void:
	print("%d ms bicara %s" % [Time.get_ticks_msec(), id])
	await super(id)
	print("%d ms selesai" % Time.get_ticks_msec())
func pergi(id: String) -> void:
	print("%d ms pergi %s dari %s" % [Time.get_ticks_msec(), id, W.peta])
	await super(id)
	print("%d ms tiba" % Time.get_ticks_msec())
