extends SceneTree
## Kerangka pengurus: urutan nilai, aturan, anggaran, usulan, racikan, simpan-muat. ./run.sh headless -s res://tests/test_pengurus.gd
var bad := 0
func _init() -> void: _jalan.call_deferred()
func ok(n: String, c: bool, info: Variant = "") -> void:
	if not c: bad += 1; print("GAGAL ", n, " ", info)

func _jalan() -> void:
	await process_frame
	var GS := root.get_node("GS")
	var S := root.get_node("Sekte")
	S.set_process(false)
	GS.save_path = "user://save_test_pengurus.json"
	GS.new_game("api", 5)
	GS.bendera["benua"] = true
	S.berdiri = true
	var P: RefCounted = S.pengurus
	ok("bawaan mati", not P.aktif() and P.hitung("pengurus") == 0)
	P.nyalakan(true)
	ok("menyala", P.hitung("pengurus") == P.BIDANG.size())
	ok("bawaan", P.nilai("bendahara", "cadangan") == 5)
	P.pilih_arah("bertahan")
	ok("arah", P.nilai("bendahara", "cadangan") == 10)
	ok("di luar batas ditolak", not P.atur("bendahara", "cadangan", 99) and not P.atur("bendahara", "x", 1) and not P.atur("bendahara", "cadangan", 3.0))
	P.atur("bendahara", "cadangan", 2)
	ok("pilihan pemain menang", P.nilai("bendahara", "cadangan") == 2)
	ok("aturan sah", P.tulis_aturan(-1, {"jika": "kas_lebih", "nilai": 0, "maka": "arah:bertahan"}))
	ok("aturan ngawur ditolak", not P.tulis_aturan(-1, {"jika": "kas_lebih", "nilai": 5, "maka": "arah:x"}) and not P.tulis_aturan(-1, {"jika": "a", "nilai": 5, "maka": "henti:misi"}))
	S.kas.masuk(100000, "cerita")
	P._timbang(); P._bagi()
	ok("arah darurat menang", P.nilai("bendahara", "cadangan") == 10)
	var jumlah: int = P.BIDANG.reduce(func(n: int, b: String) -> int: return n + P.dana(b), 0)
	ok("anggaran di bawah batas", jumlah > 0 and jumlah <= (S.kas.isi() - P.aman()) / 2, jumlah)
	P.minta("pembangun", "kayu", 5)
	ok("titipan bidang lain", P.bebas("bengkel", "kayu") == 0 and P.dicari().get("kayu", 0) == maxi(0, 5 - S.kas.gudang("kayu")))
	P.tabung("wilayah", 1000)
	ok("menabung", P._sasaran.get("wilayah", 0) == 1000)
	P.tabung("diplomat", 1 << 40)
	ok("yang terlalu mahal tidak ditabung", not P._sasaran.has("diplomat"))
	var punya: int = P.dana("wilayah")
	P.s.tabung = {"wilayah": 1000}
	P._bagi()
	ok("tabungan menambah jatah besok", P.dana("wilayah") > punya and P.dana("kuil") == 0, [punya, P.dana("wilayah")])
	P.s.tabung = {}
	P._bagi()
	P.simpan_racikan(1)
	P.pilih_arah("makmur")
	ok("racikan", P.pakai_racikan(1) and P.s.arah == "bertahan" and P.s.setel["bendahara:cadangan"] == 2 and not P.pakai_racikan(2))
	P.laksana("kuil", {"j": "x"}, "uji", 0, true)
	P.laksana("kuil", {"j": "x"}, "uji", 0, true)
	ok("usulan tidak kembar", P.usulan().size() == 1)
	var d: Dictionary = JSON.parse_string(JSON.stringify(S.simpan()))
	d.pengurus.setel["hilang:x"] = 3.0
	d.pengurus.setel["bendahara:sehari"] = 999.0
	S.muat(d)
	ok("muat membuang yang ngawur", S.periksa().is_empty() and not P.s.setel.has("hilang:x") and P.nilai("bendahara", "cadangan") == 2, S.periksa())
	P.tolak(P.usulan()[0].no)
	P._bagi()
	P.laksana("kuil", {"j": "x"}, "uji", 0, true)
	ok("yang ditolak tidak diusulkan lagi", P.usulan().is_empty())
	d.erase("pengurus")
	S.muat(d)
	ok("simpanan lama", not P.aktif() and S.periksa().is_empty())
	print("LULUS" if bad == 0 else "GAGAL: %d" % bad)
	quit(mini(bad, 1))
