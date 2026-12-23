extends RefCounted
## Barang benua. Digabung ke D.ITEMS oleh logic/data.gd; buy/sell 0 di sini karena harga kota dihitung logic/sekte/pasar.gd dari "harga".
## kind: pangan | bahan | khas | inti | pil | terobosan | senjata | jubah | jimat | mewah | khusus. tk = tingkat 1..9 (langka).
## Kolom: nama, kind, harga dasar, tk, keterangan.
const B := {
	"beras": ["Spirit Rice", "pangan", 4, 1, "Beras yang ditanam di tanah berurat Qi. Dimakan murid tiap hari."],
	"daging": ["Beast Meat", "pangan", 9, 1, "Daging siluman. Alot, tapi bikin kuat."],
	"ikan": ["Silver Carp", "pangan", 7, 1, "Ikan sungai yang masih melirik walau sudah digoreng."],
	"teh": ["Cloud Mist Tea", "pangan", 14, 2, "Teh dataran tinggi. Murid betah kalau ada ini."],
	"arak": ["Old Plum Wine", "pangan", 22, 2, "Arak prem tua. Banyak rahasia keluar bersamanya."],
	"garam": ["Sea Salt", "pangan", 6, 1, "Murah di pantai, mahal di gunung."],
	"kayu": ["Ironwood", "bahan", 8, 1, "Kayu sekeras besi. Bahan semua bangunan."],
	"batu": ["Cloud Stone", "bahan", 7, 1, "Batu pucat yang ringan. Bahan semua bangunan."],
	"kulit": ["Beast Hide", "bahan", 12, 1, "Kulit siluman untuk jubah dan tenda."],
	"kertas": ["Talisman Paper", "bahan", 10, 2, "Kertas kuning yang tidak mau basah."],
	"tinta": ["Cinnabar Ink", "bahan", 18, 2, "Tinta merah untuk jimat."],
	"keramik": ["Celadon Ware", "mewah", 40, 3, "Guci hijau pucat. Laku di kota besar."],
	"sutra": ["River Silk", "mewah", 55, 3, "Sutra Jade River, selembut janji pedagang."],
	"giok": ["Raw Jade", "bahan", 70, 4, "Giok mentah. Bahan jimat dan formasi."],
	"mutiara": ["Moon Pearl", "mewah", 120, 4, "Mutiara yang bersinar saat purnama."],
	"lukisan": ["Mountain Scroll", "mewah", 260, 5, "Lukisan gunung. Kabutnya bergerak kalau tidak dilihat."],
	"inti_besi": ["Iron Heart", "khas", 180, 4, "Jantung gunung Iron Spine. Berdenyut sekali sehari."],
	"sumsum_es": ["Frost Marrow", "khas", 180, 4, "Sumsum gletser Frostcrown. Jangan digenggam tanpa sarung."],
	"debu_bintang": ["Star Dust", "khas", 180, 4, "Debu bintang dari Stargaze. Membuat orang bersin cahaya."],
	"tulang_gurun": ["Dune Bone", "khas", 180, 4, "Tulang laut lama di Drifting Sands."],
	"tinta_naga": ["Dragon Vein Ink", "khas", 180, 4, "Tinta dari nadi naga di bawah ibu kota."],
	"embun_awan": ["Cloud Dew", "khas", 180, 4, "Embun yang jatuh ke atas. Hanya di Cloudrest."],
	"taring_purba": ["Primeval Fang", "khas", 180, 4, "Taring siluman tua dari Beast Wilds."],
	"bara_matahari": ["Sun Ember", "khas", 180, 4, "Bara yang tidak pernah padam dari Crimson Basin."],
	"akar_giok": ["Jade Root", "khas", 180, 4, "Akar teratai giok dari Jade River."],
	"core2": ["Earth Beast Core", "inti", 160, 3, "Inti siluman yang sudah belajar bersabar."],
	"core3": ["Heaven Beast Core", "inti", 420, 5, "Inti siluman yang pernah melihat langit dari dekat."],
	"core4": ["Saint Beast Core", "inti", 1100, 7, "Inti siluman suci. Hangat seperti telapak tangan."],
	"core5": ["Divine Beast Core", "inti", 3000, 9, "Inti binatang dewa. Bernyanyi pelan di malam hari."],
	"p_heal2": ["Great Healing Pill", "pil", 180, 3, "Memulihkan seluruh darah."],
	"p_qi2": ["Great Qi Pill", "pil", 220, 3, "Memulihkan seluruh Qi."],
	"p_latih": ["Meridian Pill", "pil", 300, 3, "Murid atau kamu mendapat latihan setara satu hari."],
	"p_latih2": ["Heavenly Meridian Pill", "pil", 1400, 6, "Latihan setara satu hari penuh di urat roh terbaik."],
	"p_akar": ["Root Washing Pill", "pil", 2400, 6, "Menaikkan bakat seorang murid. Hanya mempan tiga kali seumur hidup."],
	"p_umur": ["Longevity Peach", "pil", 3200, 7, "Menambah umur seorang murid."],
	"p_luka": ["Bone Mending Salve", "pil", 120, 2, "Mempercepat sembuhnya murid yang terluka."],
	"ped1": ["Iron Sword", "senjata", 90, 1, "Pedang murid luar."], "ped2": ["Cold Steel Sword", "senjata", 320, 3, "Pedang yang tidak berkarat."],
	"ped3": ["Spirit Sword", "senjata", 1100, 5, "Pedang yang mengenal pemiliknya."], "ped4": ["Immortal Sword", "senjata", 4000, 7, "Pedang yang memilih lawannya sendiri."],
	"ped5": ["Heaven-Cleaving Sword", "senjata", 15000, 9, "Pedang yang membuat awan minggir."],
	"jub1": ["Disciple Robe", "jubah", 70, 1, "Jubah murid. Lengannya selalu kepanjangan."], "jub2": ["Hide Armor", "jubah", 260, 3, "Zirah kulit siluman."],
	"jub3": ["Spirit Silk Robe", "jubah", 900, 5, "Jubah sutra roh. Menolak noda dan tombak."], "jub4": ["Immortal Robe", "jubah", 3400, 7, "Jubah yang berkibar walau tidak ada angin."],
	"jub5": ["Nine Heavens Robe", "jubah", 13000, 9, "Jubah bersulam sembilan langit."],
	"jim1": ["Warding Charm", "jimat", 80, 2, "Jimat penolak bala."], "jim2": ["Jade Pendant", "jimat", 420, 4, "Liontin giok yang menghangat saat ada bahaya."],
	"jim3": ["Soul Bell", "jimat", 1600, 6, "Lonceng yang menahan jiwa supaya tidak buru-buru pergi."], "jim4": ["Star Compass", "jimat", 5200, 8, "Kompas yang menunjuk apa yang kamu butuhkan."],
	"formasi": ["Formation Flag", "khusus", 350, 4, "Bendera formasi untuk benteng dan pertahanan daerah."],
	"panji": ["War Banner", "khusus", 500, 4, "Panji perang. Menaikkan semangat pasukan."],
	"benih_jiwa": ["Soul Lotus Seed", "khusus", 6000, 5, "Benih teratai jiwa. Dirawat dua orang yang saling mencintai, mekar menjadi seorang anak."],
	"cincin": ["Paired Jade Rings", "khusus", 2500, 4, "Sepasang cincin giok untuk melamar."],
	"token": ["Sect Token", "khusus", 0, 1, "Tanda pengenal sektemu."],
	"p_r7": ["True Marrow Pill", "terobosan", 0, 3, "Syarat True Immortal."], "p_r8": ["Mystic Dew Pill", "terobosan", 0, 3, "Syarat Mystic Immortal."],
	"p_r9": ["Golden Body Pill", "terobosan", 0, 4, "Syarat Golden Immortal."], "p_r10": ["Lord's Breath Pill", "terobosan", 0, 4, "Syarat Immortal Lord."],
	"p_r11": ["King's Blood Pill", "terobosan", 0, 4, "Syarat Immortal King."], "p_r12": ["Emperor's Crown Pill", "terobosan", 0, 5, "Syarat Immortal Emperor."],
	"p_r13": ["Saint Embryo Pill", "terobosan", 0, 5, "Syarat Saint Embryo."], "p_r14": ["Saint Bone Pill", "terobosan", 0, 5, "Syarat Saint."],
	"p_r15": ["Great Vow Pill", "terobosan", 0, 6, "Syarat Great Saint."], "p_r16": ["Nine Thrones Pill", "terobosan", 0, 6, "Syarat Saint King."],
	"p_r17": ["Rising Sun Pill", "terobosan", 0, 6, "Syarat Saint Emperor."], "p_r18": ["Dao Seed Pill", "terobosan", 0, 7, "Syarat Dao Seeker."],
	"p_r19": ["Dao Thread Pill", "terobosan", 0, 7, "Syarat Dao Lord."], "p_r20": ["Four Seasons Pill", "terobosan", 0, 7, "Syarat Dao King."],
	"p_r21": ["Unborn Name Pill", "terobosan", 0, 8, "Syarat Dao Ancestor."], "p_r22": ["First Prayer Pill", "terobosan", 0, 8, "Syarat Demigod."],
	"p_r23": ["Heaven Seat Pill", "terobosan", 0, 8, "Syarat Heavenly God."], "p_r24": ["Star Moving Pill", "terobosan", 0, 9, "Syarat God King."],
	"p_r25": ["Nine Provinces Pill", "terobosan", 0, 9, "Syarat World Sovereign."], "p_r26": ["Origin Pill", "terobosan", 0, 9, "Syarat Primordial Origin."],
}
## Barang lama yang juga diperdagangkan di kota benua: harga dasar dan tingkatnya.
const LAMA := {"herb": [4, 1], "lotus": [11, 1], "flame": [14, 2], "ore": [11, 1], "core": [40, 2], "scale": [75, 2], "p_heal": [14, 1], "p_qi": [24, 1]}

static func harga(id: String) -> int: return B[id][2] if B.has(id) else LAMA[id][0] if LAMA.has(id) else 0
static func tk(id: String) -> int: return B[id][3] if B.has(id) else LAMA[id][1] if LAMA.has(id) else 1
static func dagang(id: String) -> bool: return harga(id) > 0
static func items() -> Dictionary:
	var out := {}
	for id: String in B: out[id] = {"name": B[id][0], "kind": B[id][1], "buy": 0, "sell": 0, "desc": B[id][4], "benua": true}
	return out
