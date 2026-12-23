extends RefCounted
## 27 ranah. Tahap 0-8 = Qi Condensation 1-9, lalu tiap ranah tiga tahap (Early, Middle, Late), dan ranah terakhir satu tahap saja.
## Kolom ranah: nama, huruf, kalimat saat tercapai, pil terobosan, jumlah petir, umur maksimum (tahun).
const PUNCAK := 84
const R := [
	["Qi Condensation", "氣", "", "", 0, 120],
	["Foundation Establishment", "基", "Fondasi di tubuhmu sudah kokoh. Mulai sekarang Qi-mu punya tempat menetap.", "p_fondasi", 3, 200],
	["Golden Core", "丹", "", "p_inti", 5, 400], ["Nascent Soul", "嬰", "", "p_jiwa", 7, 800], ["Spirit Severing", "神", "", "p_dewa", 9, 1500],
	["Void Refinement", "虛", "", "p_hampa", 9, 3000], ["Earth Immortal", "仙", "", "p_abadi", 9, 6000],
	["True Immortal", "真", "Tubuhmu berhenti menua, dan nasi putih mulai terasa sangat enak lagi.", "p_r7", 9, 9000],
	["Mystic Immortal", "玄", "Kamu bisa mendengar rumput tumbuh. Ternyata berisik.", "p_r8", 9, 12000],
	["Golden Immortal", "金", "Pedang biasa patah kalau mengenai kulitmu. Bajumu tetap robek, sayangnya.", "p_r9", 9, 16000],
	["Immortal Lord", "君", "Angin menunggu isyaratmu sebelum lewat.", "p_r10", 10, 20000],
	["Immortal King", "王", "Orang mulai berlutut sebelum tahu kenapa.", "p_r11", 10, 26000],
	["Immortal Emperor", "帝", "Satu langkahmu menyeberangi sungai, dan sungainya minta maaf.", "p_r12", 10, 33000],
	["Saint Embryo", "胎", "Di dadamu ada cahaya kecil yang belajar bernapas.", "p_r13", 11, 41000],
	["Saint", "聖", "Kata-katamu punya berat. Pilihlah yang ringan.", "p_r14", 11, 50000],
	["Great Saint", "大", "Gunung di kejauhan sedikit menunduk.", "p_r15", 11, 60000],
	["Saint King", "霸", "Sembilan sekte menyebut namamu dalam satu tarikan napas.", "p_r16", 12, 72000],
	["Saint Emperor", "皇", "Matahari terbit sedikit lebih pagi demi kamu.", "p_r17", 12, 85000],
	["Dao Seeker", "道", "Kamu mulai melihat garis yang menyambung segala hal.", "p_r18", 12, 99000],
	["Dao Lord", "尊", "Garis itu ternyata bisa ditarik.", "p_r19", 13, 115000],
	["Dao King", "主", "Musim bertanya dulu kepadamu sebelum berganti.", "p_r20", 13, 133000],
	["Dao Ancestor", "祖", "Orang yang belum lahir sudah mengenal namamu.", "p_r21", 13, 153000],
	["Demigod", "半", "Doa pertama sampai ke telingamu. Isinya minta hujan.", "p_r22", 14, 175000],
	["Heavenly God", "天", "Langit memberi tempat duduk, tapi kursinya dingin.", "p_r23", 14, 200000],
	["God King", "神", "Bintang bergeser supaya kamu tidak silau.", "p_r24", 15, 230000],
	["World Sovereign", "界", "Sembilan provinsi berdenyut seirama dengan jantungmu.", "p_r25", 16, 270000],
	["Primordial Origin", "元", "Tidak ada lagi ketukan dari langit. Sekarang kamu yang mengetuk.", "p_r26", 18, 999999],
]
## Aura tampak: tiap ranah punya undakan 0..9 untuk render/aura.gd.
static func ranah(tahap: int) -> int: return 0 if tahap < 9 else mini(26, (tahap - 9) / 3 + 1)
static func awal(r: int) -> int: return 0 if r <= 0 else 9 + 3 * (r - 1)
static func nama_tahap(tahap: int) -> String:
	var r := ranah(tahap)
	if tahap < 9: return "%s Layer %d" % [R[0][0], tahap + 1]
	return R[r][0] if r == 26 else "%s %s" % [R[r][0], ["Early", "Middle", "Late"][tahap % 3]]
static func undak_aura(tahap: int) -> int: return 0 if tahap < 9 else mini(9, 1 + ranah(tahap) / 3)
## Daya untuk undian perang; jauh lebih landai dari HP supaya jumlah orang tetap berarti.
static func daya(tahap: int) -> float: return 10.0 * pow(1.13, tahap)
