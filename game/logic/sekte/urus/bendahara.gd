extends "res://logic/sekte/urus/bidang.gd"
const NAMA := "Bendahara"
const IKON := "b_s_gudang"
const KET := ""
const KHUSUS := {}
const SETEL := [
	{"id": "cadangan", "n": "Simpanan aman", "t": "Uang untuk sekian hari gaji, makan, dan perawatan tidak boleh disentuh pengurus mana pun.", "j": "angka", "b": 5, "min": 1, "maks": 30, "l": 1},
	{"id": "sehari", "n": "Belanja sehari", "t": "Paling banyak sekian persen dari uang di atas simpanan aman.", "j": "angka", "b": 50, "min": 10, "maks": 100, "l": 10},
]
