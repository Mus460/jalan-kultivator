extends SceneTree
## Semua bangunan sekte punya tiga rupa, tampak depan dan miring, dengan tapak dan ukuran yang cocok dengan logic/iso.gd.
const Bgn := preload("res://logic/sekte/data/bangunan.gd")
const Iso := preload("res://logic/iso.gd")
var gagal := 0

func cek(ok: bool, teks: String) -> void:
	if not ok: gagal += 1; print("GAGAL ", teks)

func _init() -> void:
	var nama := {"b_s_lahan": Vector2.ZERO}
	for id: String in Bgn.B:
		var t: Array = Bgn.B[id][2]
		for a: String in ["", "_2", "_3"]: nama[Bgn.B[id][9] + a] = Vector2(t[0], t[1]) * 16.0
	for n: String in nama:
		cek(Iso.B.has(n) and Iso.DEPAN.has(n), n + " tidak ada di iso.gd")
		if not Iso.B.has(n) or not Iso.DEPAN.has(n): continue
		cek(nama[n] == Vector2.ZERO or Iso.B[n][2] == nama[n], n + " tapak beda")
		for q: Array in [["iso_" + n, Iso.B[n][0]], [n, Iso.DEPAN[n][0]]]:
			var im := Image.load_from_file(ProjectSettings.globalize_path("res://art/%s.png" % q[0]))
			cek(im != null and im.get_size() == q[1], q[0] + " gambar hilang atau ukurannya beda")
		if nama[n].x > 0.0: cek(Iso.DEPAN[n][0].x <= nama[n].x + 8.0, n + " terlalu lebar")
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(mini(gagal, 1))
