extends RefCounted
## Induk tiap pengurus. Bidang tidak menyimpan keadaan sendiri: semuanya di Sekte.pengurus.s, dan semua tindakan lewat P().laksana().
## Wajib ada di tiap bidang (GDScript tidak bisa menimpa const induk):
## NAMA, IKON (gambar Art), KET (satu kalimat untuk layar)
## SETEL  [{id, n: nama, t: penjelasan, j: "angka"|"pilih"|"ya", b: bawaan, min, maks, l: langkah, p: [[nilai, teks]]}]
## KHUSUS {} atau pilihan per sasaran {n: judul, b: bawaan, p: [[nilai, teks]]}, sasarannya dari sasaran()
var id := ""

func P() -> RefCounted: return Sekte.pengurus
func atur(k: String) -> Variant: return P().nilai(id, k)
func sasaran() -> Array: return []                                   # [{id: String, nama, ket}] untuk KHUSUS
func kerja() -> void: pass                                           # sekali sehari
func boleh(_aksi: Dictionary) -> Dictionary: return {"ok": false, "why": "Tidak dikenal"}      # masih bisa dikerjakan? dipakai kartu usulan
func lakukan(_aksi: Dictionary) -> Dictionary: return {"ok": false, "why": "Tidak dikenal"}
