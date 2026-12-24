extends RefCounted
## Induk tiap modul babak dua. Keadaan modul seluruhnya ada di `s` (hanya isi JSON, kunci teks) supaya simpan dan muat gratis.
var s := {}
func baru() -> void: s = {}                       # permainan baru, atau simpanan lama yang belum punya babak dua
func muat(d: Dictionary) -> void:                 # d sudah dibulatkan Sekte.bulat(); kunci yang belum ada di simpanan lama diisi bawaannya
	baru()
	s.merge(d, true)
func siap() -> void: pass                         # sesudah semua modul termuat; boleh menyentuh modul lain
func tiba() -> void: pass                         # tiap bingkai selama bermain, juga di tengah hari; hanya rintis yang memakainya
func harian(_hari: int) -> void: pass             # satu hari berlalu
func periksa() -> Array[String]: return []        # invarian yang dilanggar; [] = sehat. Dipanggil uji tiap hari simulasi
func hitung(_apa: String) -> int: return -1       # angka untuk syarat dan misi; -1 = bukan urusan modul ini
