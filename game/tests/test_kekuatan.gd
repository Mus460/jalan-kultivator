extends "res://tests/test_combat.gd"
## Evolusi keempat dan kelima, empat jurus agung, dan aura tubuh. ./run.sh headless --fixed-fps 60 -s res://tests/test_kekuatan.gd
var Aura: GDScript      # dimuat sesudah autoload ada
const Ranah := preload("res://logic/sekte/data/ranah.gd")
var SK: Node

func _initialize() -> void:
	await process_frame
	W = root.get_node("World"); GS = root.get_node("GS"); bus = root.get_node("Bus"); SK = root.get_node("Sekte"); Aura = load("res://render/aura.gd")
	_setup()
	for t in ["_wujud", "_lenyap", "_kunci", "_tekanan", "_pedang", "_dharma", "_domain", "_mati", "_aura"]:
		print("-- ", t)
		_bersih()
		await call("_t" + t)
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	print("LULUS" if fails == 0 else "GAGAL %d" % fails)
	quit(1 if fails else 0)

func _bersih() -> void:
	_reset()
	cb.medan.clear()

## Semua terbuka: ranah 19 dan Scripture Pavilion tingkat 5.
func _dewasa(tahap := 66) -> void:
	_bersih()
	GS.stage = tahap; GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
	SK.berdiri = true
	SK.bangunan.baru()
	SK.bangunan.s.b.append({"no": 1, "id": "pustaka", "x": 0, "y": 0, "lv": 5, "sisa": 0, "rusak": 0.0})

func _luka(id: String, lv: int, letak: Array) -> Array:
	_bersih()
	GS.skills[id] = lv
	var semua := letak.map(func(o: Vector2) -> Node2D: return dummy(o, "golem", 40))
	var awal := semua.map(func(e: Node2D) -> float: return e.hp)
	var darah: float = GS.hp
	pl.aim_override = W.spawn + Vector2(70, 0)
	pl.cast(id); run(4.6)
	var luka := 0.0
	var kena := 0
	for i in semua.size():
		luka += (awal[i] - semua[i].hp) / GS.skill_mult(id)
		if semua[i].hp < awal[i]: kena += 1
	return [luka, kena, GS.hp == darah]

func _t_wujud() -> void:
	var ramai := [Vector2(70, 0), Vector2(100, 34), Vector2(100, -34), Vector2(128, 0), Vector2(-60, 0)]
	for id in ["api", "es", "petir", "angin", "tanah"]:
		for letak in [ramai, [Vector2(75, 0)]]:
			var lalu := 0.0
			for lv in [6, 10, 15]:
				var jml := 0.0
				var utuh := true
				for ulang in 3:
					var h := _luka(id, lv, letak)
					jml += h[0] / 3.0
					utuh = utuh and h[2]
				ok(jml > lalu * 1.04 and utuh, "%s wujud %d, %d sasaran: luka relatif %.0f (sebelumnya %.0f)" % [id, GS.evo(id), letak.size(), jml, lalu])
				lalu = jml

func _t_lenyap() -> void:
	for id in ["api", "es", "petir", "angin", "tanah"]:
		for lv in [10, 15]:
			_bersih(); GS.skills[id] = lv
			for o in [Vector2(70, 0), Vector2(90, 20)]: dummy(o)
			pl.cast(id); run(0.45)
			for e in get_nodes_in_group("enemies"): e.free()
			mobs.list.clear()
			run(4.0)
	ok(cb.shots.is_empty() and cb.medan.is_empty(), "sasaran lenyap di tengah jurus")

func _t_kunci() -> void:
	GS.stage = 0; GS.qi = GS.max_qi()
	var q: float = GS.qi
	for id in GS.D.AGUNG: pl.agung(id)
	ok(GS.qi == q and pl.cooldowns.is_empty(), "terkunci: tidak makan Qi")
	_dewasa()
	for i in 4: ok(InputMap.has_action("agung%d" % (i + 1)), "tombol agung%d" % (i + 1))
	for id in GS.D.AGUNG:
		_dewasa()
		ok(GS.agung_terbuka(id), id + " terbuka: " + GS.agung_kurang(id))
		q = GS.qi
		pl.agung(id)
		ok(is_equal_approx(q - GS.qi, GS.agung_qi(id)) and pl.cooldowns.has(id), id + " memakan Qi dan jeda")
		var hp: float = GS.hp
		pl.hurt(50.0, "phys", W.spawn)
		ok(GS.hp == hp, id + " kebal selama ancang-ancang")
		q = GS.qi
		pl.agung(id)
		ok(GS.qi == q, id + " tidak bisa ditekan dua kali")

func _t_tekanan() -> void:
	_dewasa()
	var kecil := dummy(Vector2(60, 0), "golem", 64)
	var besar := dummy(Vector2(-60, 0), "golem", 80)
	var jauh := dummy(Vector2(0, 400), "golem", 50)
	var hk: float = kecil.hp
	var hb: float = besar.hp
	cb.shoot("orb", W.spawn + Vector2(150, 0), Vector2.UP, 5, "enemy")
	pl.agung("aura"); run(1.4)
	ok(kecil.hp < hk and kecil.stun_t > 0.0, "yang lemah tertekan")
	ok(besar.hp == hb and besar.stun_t <= 0.0, "yang lebih kuat tidak tunduk")
	ok(jauh.stun_t <= 0.0, "yang jauh aman")
	ok(cb.shots.is_empty(), "peluru lawan buyar")
	besar.vel = Vector2(300, 0); besar.state = 2; run(0.05)
	ok(besar.vel.length() <= float(besar.d.spd) * 0.7 + 1.0, "yang kuat melambat")
	run(6.0)
	ok(cb.medan.is_empty() and kecil.stun_t <= 0.7, "tekanan habis")

func _t_pedang() -> void:
	_dewasa()
	var e := dummy(Vector2(90, 0), "golem", 84)
	pl.aim_override = e.position
	var hp: float = e.hp
	pl.agung("pedang"); run(0.85)
	ok(e.hp == hp, "belum ada pedang sebelum hening usai")
	run(2.3)
	var tengah: float = e.hp
	run(1.0)
	ok(tengah < hp and e.hp < tengah, "hujan pedang %.0f atk, penutup %.0f atk" % [(hp - tengah) / GS.atk(), (tengah - e.hp) / GS.atk()])

func _t_dharma() -> void:
	_dewasa()
	var e := dummy(Vector2(90, 0), "golem", 84)
	var hp: float = e.hp
	pl.agung("dharma"); run(1.1)
	ok(e.hp == hp, "raksasa baru berdiri")
	run(12.5)
	ok(e.hp < hp and cb.medan.is_empty(), "tapak menghantam %.0f atk" % ((hp - e.hp) / GS.atk()))
	hp = e.hp; run(2.0)
	ok(e.hp == hp, "raksasa pergi")

func _t_domain() -> void:
	_dewasa()
	var e := dummy(Vector2(90, 0), "golem", 84)
	var hp: float = e.hp
	pl.agung("domain"); run(1.2)
	GS.hp = GS.max_hp() * 0.4
	pl.cooldowns["tanah"] = 6.0
	cb.shoot("orb", W.spawn + Vector2(120, 0), Vector2.LEFT, 5, "enemy")
	run(3.1)
	ok(cb.shots.is_empty(), "peluru lawan lenyap di dalam wilayah")
	ok(not pl.cooldowns.has("tanah"), "jeda jurus dasar dua kali lebih cepat")
	ok(GS.hp > GS.max_hp() * 0.45, "pemilik wilayah pulih")
	run(8.0)
	ok(e.hp < hp and cb.medan.is_empty(), "wilayah memukul %.0f atk lalu menutup" % ((hp - e.hp) / GS.atk()))

func _t_mati() -> void:
	_dewasa()
	pl.agung("dharma"); run(1.3)
	pl._inv = 0.0
	pl.hurt(GS.max_hp() * 2.0, "phys", W.spawn)
	ok(pl.dead and cb.medan.is_empty(), "tumbang memadamkan jurus")
	pl._respawn()

func _t_aura() -> void:
	var n := Node2D.new()
	root.add_child(n)
	ok(Aura.pasang(n, 0, Color.RED) == null and n.get_child_count() == 0, "undak 0 tanpa simpul")
	for u in range(1, 10): Aura.pasang(n, u, Color.RED)
	ok(n.get_child_count() == 2 and n.get_node("AuraTubuh").undak == 9, "dipasang berulang tetap satu")
	Aura.pasang(n, 0, Color.RED)
	await process_frame
	await process_frame
	ok(not n.get_node("AuraTubuh").visible and not n.get_node("AuraBelakang").visible, "undak 0 memadamkan")
	n.queue_free()
	for t in [0, 9, 84]:
		GS.stage = t
		pl._pasang_aura()
		ok(pl._undak == Ranah.undak_aura(t), "undak pemain tahap %d = %d" % [t, pl._undak])
	SK.samar.s.topeng = SK.samar.TOPENG.keys()[0]
	pl._pasang_aura()
	ok(pl._undak == Ranah.undak_aura(SK.samar.tahap_tampak()) and pl._undak < 9, "menyamar menyembunyikan aura")
	SK.samar.s.topeng = ""
