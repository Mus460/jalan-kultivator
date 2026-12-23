extends SceneTree
## Muat semua peta dan periksa naskah: kunci misi, tokoh, musuh, barang, syarat. ./run.sh headless -s res://tests/uji_muat.gd [-- --peta]
var gagal := 0
func _init() -> void: _jalan.call_deferred()
func cek(ok: bool, s: String) -> void:
	if not ok:
		gagal += 1
		print("GAGAL: ", s)

func _jalan() -> void:
	await process_frame
	var GS: Node = root.get_node("GS")
	var D: Variant = load("res://logic/data.gd")
	GS.save_path = "user://save_uji_muat.json"
	GS.new_game("api", 7)
	var lama := {}
	for q: Dictionary in D.QUESTS:
		cek(not lama.has(q.id), "id misi ganda " + q.id)
		lama[q.id] = true
		cek(q.npc == "" or D.NPCS.has(q.npc), q.id + ": npc " + q.npc)
		cek(D.PETA.has(q.peta) and D.PETA.has(q.lapor), q.id + ": peta")
		if q.type == "kill": cek(D.ENEMIES.has(q.what), q.id + ": musuh " + q.what)
		if q.type == "collect": cek(D.ITEMS.has(q.what), q.id + ": barang " + q.what)
		for k in q.reward: cek(k in ["xp", "stone"] or D.ITEMS.has(k), q.id + ": hadiah " + k)
		for k in q.say: _baris(D, q.id, q.say[k]); cek(D.NPCS.has(k), q.id + ": say " + k)
		_baris(D, q.id, q.done)
	for id in D.SIDE:
		var s: Dictionary = D.SIDE[id]
		cek(D.NPCS.has(s.dari) and D.NPCS.has(s.npc) and D.PETA.has(s.peta), "SIDE " + id)
		for l in [s.tawar, s.say, s.done]: _baris(D, id, l)
		_syarat(D, id, s.buka)
	for id in D.NPCS:
		for o in D.NPCS[id].obrol: _syarat(D, id, o[0]); _baris(D, id, o[1])
		for k in D.NPCS[id].get("ada", {}): cek(D.PETA.has(k), id + ": ada " + k); _syarat(D, id, D.NPCS[id].ada[k])
	for id in D.ENEMIES: _syarat(D, id, D.ENEMIES[id].get("syarat", ""))
	print("naskah: %d misi, %d kisah, %d warga, %d musuh" % [D.QUESTS.size(), D.SIDE.size(), D.NPCS.size(), D.ENEMIES.size()])
	print("GAGAL %d" % gagal if gagal else "LULUS")
	quit(mini(gagal, 1))

func _syarat(D: Variant, di: String, s: String) -> void:
	for a in s.split("|", false):
		for b in a.split("&"):
			var p := b.strip_edges().trim_prefix("!").split(":")
			if p[0] in ["misi", "sesudah", "sebelum"]: cek(D.misi(p[1]) >= 0, "%s: syarat %s" % [di, s])

func _baris(D: Variant, di: String, l: Array) -> void:
	for b in l:
		if b is String: continue
		if b.has("w"): cek(b.w in ["", "kau"] or D.NPCS.has(b.w) or D.ENEMIES.has(b.w), "%s: penutur %s" % [di, b.w])
		if b.has("jika"): _syarat(D, di, b.jika)
		for k in ["isi", "lain", "pilih"]: if b.has(k): _baris(D, di, b[k])
