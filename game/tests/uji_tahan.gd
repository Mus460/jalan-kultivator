extends SceneTree
## Ketahanan: keadaan yang jarang diulang berkali-kali dalam satu proses. Dicari: mati mendadak, galat skrip, dan memori atau simpul yang terus bertambah.
## ./run.sh headless --fixed-fps 30 -s res://tests/uji_tahan.gd -- --only=lapak,pindah,main [--kali=40] [--menit=15] [--benih=7]
class Watch extends Logger:
	var found: Array[String] = []
	func _log_error(fn: String, file: String, line: int, code: String, why: String, _n: bool, kind: int, bt: Array[ScriptBacktrace]) -> void:
		var t := "%s:%d %s %s %s" % [file, line, fn, code, why]
		for b in bt: t += " <- " + b.format().replace("\n", " ").left(260)
		if (kind != ERROR_TYPE_WARNING or not why.contains("leaked")) and not t in found: found.append(t)
var log_ := Watch.new()
const PetaBenua := preload("res://logic/sekte/data/wilayah.gd")
var gagal := 0
var main: Node
var ui: Node
var GS: Node
var S: Node
var W: Node
var kali := 40
var menit := 15
var benih := 7
func ok(c: bool, t: String) -> void:
	if not c: gagal += 1
	print("ok   " if c else "GAGAL ", t)
func bingkai(n: int) -> void: for i in n: await process_frame

func _initialize() -> void:
	var only: PackedStringArray = ["lapak", "pindah", "main"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="): only = a.substr(7).split(",")
		if a.begins_with("--kali="): kali = int(a.substr(7))
		if a.begins_with("--menit="): menit = int(a.substr(8))
		if a.begins_with("--benih="): benih = int(a.substr(8))
	OS.add_logger(log_)
	await process_frame
	GS = root.get_node("GS"); S = root.get_node("Sekte"); W = root.get_node("World")
	GS.save_path = "user://save_uji_tahan_%d.json" % OS.get_process_id()
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	ui = main.ui
	ui.cfg.petunjuk = false
	main.start("api", false)
	GS.stage = 34
	GS.bendera["benua"] = true
	S.berdiri = true
	S.lapak.harian(3)
	for f in only: await call("_" + f)
	ok(log_.found.is_empty(), "tanpa galat: %s" % ["\n  ".join(log_.found.slice(0, 8))])
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	main.queue_free()
	await process_frame
	for x in ["", ".bak"]: DirAccess.remove_absolute(GS.save_path + x)
	quit(mini(gagal, 1))

## Lapak malam hari yang buyar karena pemain dipukul, di tahap mana pun.
func _lapak() -> void:
	main.pergi("w73")
	await bingkai(25)
	ui.playing = true
	for id in ["teh", "beras", "herb", "arak", "p_heal", "keramik"]: GS.add_item(id, 5000)
	for k in kali:
		W.tod = 0.9
		S.lapak.s.nama = {"w73": 2400}
		S.lapak.s.buka = 0
		S.lapak.s.belanja = {}
		GS.hp = GS.max_hp()
		ui.open("lapak")
		var p: Control = ui.panel
		p._pilihkan()
		p._mulai()
		await bingkai(5 + k * 37 % 400)
		if k % 3 == 1 and S.lapak.antrean(): p._layani(S.lapak.antrean()[0]); await bingkai(3)
		GS.hp -= 10.0
		await bingkai(1 + k % 40)
		if p.fase != "usai": ok(false, "lapak ke-%d tidak buyar: %s" % [k, p.fase])
		ui.close()
		await bingkai(6)
	ok(true, "lapak buyar %d kali" % kali)

## [memori MB, objek, simpul, simpul yatim]
func ukur() -> Array:
	return [snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1), int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))]

## Sepuluh daerah, enam putaran: putaran pertama mengisi gambar yang memang diingat, sesudahnya tidak boleh naik.
func _pindah() -> void:
	S.wilayah.ganti_pemilik("w73", "kita", "cerita")
	for i in 150: S.murid.masukkan(S.murid.buat({"tahap": i % 40}))
	var rute := ["w63", "w33", "embun", "w73", "surga", "w13", "langit", "w43", "pasir", "w64"]
	var catat := []
	for putar in 6:
		var lama := 0
		for id: String in rute:
			var t := Time.get_ticks_msec()
			main.pergi(id)
			lama = maxi(lama, Time.get_ticks_msec() - t)
			await bingkai(30)
			ui.close()
			ui.playing = true
			await bingkai(5)
			GS.hp = GS.max_hp()
		main.pergi("w63")
		await bingkai(30)
		catat.append(ukur())
		print("  putaran %d: %s, pindah terlama %d ms" % [putar + 1, catat[-1], lama])
	var a: Array = catat[1]
	var z: Array = catat[-1]
	ok(z[0] - a[0] < 12.0 and z[1] - a[1] < 800 and z[2] - a[2] < 250 and z[3] <= a[3], "%d kali pindah: memori %.1f -> %.1f MB, objek %d -> %d, yatim %d" % [6 * (rute.size() + 1), a[0], z[0], a[1], z[1], z[3]])

## Bermain acak: berjalan, memukul, jurus, terbang, membuka layar, menyeberang batas. Waktunya waktu permainan.
func _main() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = benih
	S.wilayah.ganti_pemilik("w73", "kita", "cerita")
	S.kas.masuk(500000, "cerita")
	for i in 100: S.murid.masukkan(S.murid.buat({"tahap": i % 40}))
	GS.quest = GS.D.QUESTS.size()      # cerita tidak menghentikan jalan-jalan
	main.pergi("w63")
	await bingkai(20)
	ui.playing = true
	var layar := ["bag", "map", "sekte", "murid", "pasar", "jurnal", "benua", "faksi", "perang", "bangun", "keluarga", "menu"]
	var tekan := ["attack", "dash", "skill1", "skill2", "skill3", "heal", "fly", "agung1", "agung2", "meditate"]
	var arah := ["left", "right", "up", "down"]
	var catat := []
	var hari0: int = S.hari
	var daerah := {}
	var mulai := Time.get_ticks_msec()
	var n := menit * 60 * 30
	var pegang := ""
	for f in n:
		if f % 45 == 0:
			for a: String in arah: Input.action_release(a)
			if pegang != "": Input.action_release(pegang)
			Input.action_press(arah[(f / 5400 + int(g.randf() < 0.3) * g.randi_range(1, 3)) % 4])      # tiga menit condong ke satu arah supaya batas daerah terlewati
			pegang = tekan[g.randi_range(0, tekan.size() - 1)]
			Input.action_press(pegang)
			GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
		if f % 1800 == 1700:      # daerah sebelah dibuat di utas lain lalu diseberangi, seperti saat berjalan sampai tepi
			var sisi: String = main.SISI.keys()[g.randi_range(0, 3)]
			var id: String = PetaBenua.di(PetaBenua.sel(W.peta) + main.SISI[sisi])
			if id != "":
				main._siapkan(id)
				await bingkai(g.randi_range(0, 60))
				if get_first_node_in_group("player") and not GS.tribulation: main._seberang(id, sisi, get_first_node_in_group("player"))
		if f % 900 == 899:
			ui.open(layar[f / 900 % layar.size()])
			await bingkai(4)
		if f % 15 == 0 and ui.kind != "": ui.close()
		if f % 5400 == 5399:
			daerah[W.peta] = true
			catat.append(ukur())
			print("  menit %d, hari %d, %s: %s" % [(f + 1) / 1800, W.day, W.peta, catat[-1]])
		await process_frame
	for a: String in arah + tekan: Input.action_release(a)
	print("  %d menit permainan dalam %d detik, %d hari, %d daerah" % [menit, (Time.get_ticks_msec() - mulai) / 1000, S.hari - hari0, daerah.size()])
	# kembali ke tempat yang sama sebelum dibandingkan: isi tiap daerah berbeda
	main.pergi("w63"); await bingkai(30)
	var a := ukur()
	print("  di rumah lagi: %s" % [a])
	ok(a[0] < catat[0][0] + 60.0 and a[3] < 50, "memori sesudah bermain %.1f MB, yatim %d" % [a[0], a[3]])
