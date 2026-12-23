extends RefCounted
## Kekuatan di benua selain sekte pemain ("kita"). besar: kecil | besar | raja | iblis. watak menentukan langkah AI di faksi.gd.
## tahap = ranah ketua (GS.stage), murid & prajurit = kekuatan awal, watak: dagang | damai | bangga | rakus | licik | tertutup | perang.
const F := {
	"zhao": {"nama": "Great Zhao Empire", "ketua": "Emperor Zhao Heng", "besar": "raja", "watak": "bangga", "tahap": 57, "murid": 60, "prajurit": 900, "warna": "e6bd62", "elemen": "tanah", "musuh": ["nether"], "kawan": ["thunder"]},
	"azure": {"nama": "Azure Sword Palace", "ketua": "Jian Wuchen", "besar": "besar", "watak": "bangga", "tahap": 45, "murid": 70, "prajurit": 160, "warna": "5c8fe0", "elemen": "angin", "musuh": ["crow"], "kawan": ["lotus"]},
	"crimson": {"nama": "Crimson Furnace Valley", "ketua": "Huo Mei", "besar": "besar", "watak": "dagang", "tahap": 51, "murid": 55, "prajurit": 120, "warna": "e0523a", "elemen": "api", "musuh": ["frost"], "kawan": ["ledger"]},
	"iron": {"nama": "Iron Mountain Hall", "ketua": "Tie Shan", "besar": "besar", "watak": "tertutup", "tahap": 51, "murid": 65, "prajurit": 240, "warna": "8c8f9c", "elemen": "tanah", "musuh": ["sand"], "kawan": ["zhao"]},
	"ledger": {"nama": "Heavenly Ledger Pavilion", "ketua": "Jin Fugui", "besar": "besar", "watak": "dagang", "tahap": 42, "murid": 45, "prajurit": 200, "warna": "d9a23a", "elemen": "tanah", "musuh": ["sand"], "kawan": ["crimson"]},
	"beast": {"nama": "Thousand Beast Ridge", "ketua": "Man Qiu", "besar": "besar", "watak": "tertutup", "tahap": 63, "murid": 50, "prajurit": 260, "warna": "7ba05b", "elemen": "angin", "musuh": ["zhao"], "kawan": ["stonefrog"]},
	"lotus": {"nama": "Jade Lotus Convent", "ketua": "Abbess Miaoyin", "besar": "besar", "watak": "damai", "tahap": 45, "murid": 50, "prajurit": 40, "warna": "6fd3a8", "elemen": "es", "musuh": ["nether"], "kawan": ["azure"]},
	"nether": {"nama": "Nether Moon Cult", "ketua": "Ye Wuming", "besar": "iblis", "watak": "licik", "tahap": 72, "murid": 90, "prajurit": 420, "warna": "8a4fd0", "elemen": "es", "musuh": ["zhao", "lotus", "crow"], "kawan": []},
	"thunder": {"nama": "Thunder Drum Monastery", "ketua": "Abbot Lei Yin", "besar": "besar", "watak": "damai", "tahap": 48, "murid": 48, "prajurit": 150, "warna": "c9a6ff", "elemen": "petir", "musuh": ["nether"], "kawan": ["zhao"]},
	"star": {"nama": "Star Gazer Observatory", "ketua": "Xing Lan", "besar": "besar", "watak": "tertutup", "tahap": 48, "murid": 40, "prajurit": 70, "warna": "7f8cff", "elemen": "petir", "musuh": [], "kawan": ["frost"]},
	"frost": {"nama": "Frost Feather Palace", "ketua": "Han Yuxi", "besar": "besar", "watak": "bangga", "tahap": 54, "murid": 55, "prajurit": 140, "warna": "9be8ff", "elemen": "es", "musuh": ["crimson"], "kawan": ["star"]},
	"sand": {"nama": "Drifting Sand Brotherhood", "ketua": "Sha Lang", "besar": "besar", "watak": "rakus", "tahap": 54, "murid": 60, "prajurit": 380, "warna": "c2a47e", "elemen": "angin", "musuh": ["ledger", "iron"], "kawan": []},
	"crow": {"nama": "Golden Crow Sect", "ketua": "Yan Zhuo", "besar": "besar", "watak": "perang", "tahap": 69, "murid": 110, "prajurit": 600, "warna": "ff9a3c", "elemen": "api", "musuh": ["azure", "nether"], "kawan": []},
	"willow": {"nama": "Willow Bridge Sect", "ketua": "Liu Sanqian", "besar": "kecil", "watak": "rakus", "tahap": 27, "murid": 18, "prajurit": 40, "warna": "9dbb6a", "elemen": "angin", "musuh": [], "kawan": ["redkite"]},
	"redkite": {"nama": "Red Kite Sect", "ketua": "Feng Baobao", "besar": "kecil", "watak": "bangga", "tahap": 28, "murid": 20, "prajurit": 35, "warna": "e06a5a", "elemen": "angin", "musuh": [], "kawan": ["willow"]},
	"ninecrane": {"nama": "Nine Crane Sect", "ketua": "He Bairong", "besar": "kecil", "watak": "damai", "tahap": 30, "murid": 22, "prajurit": 20, "warna": "f1e8d3", "elemen": "es", "musuh": [], "kawan": []},
	"mudlotus": {"nama": "Mud Lotus Sect", "ketua": "Granny Ou", "besar": "kecil", "watak": "damai", "tahap": 31, "murid": 16, "prajurit": 25, "warna": "b08a6a", "elemen": "tanah", "musuh": [], "kawan": ["blackreed"]},
	"blackreed": {"nama": "Black Reed Sect", "ketua": "Lu Heizi", "besar": "kecil", "watak": "licik", "tahap": 32, "murid": 24, "prajurit": 50, "warna": "4a5568", "elemen": "es", "musuh": ["redkite"], "kawan": ["mudlotus"]},
	"stonefrog": {"nama": "Stone Frog Sect", "ketua": "Shi Dadan", "besar": "kecil", "watak": "tertutup", "tahap": 39, "murid": 26, "prajurit": 45, "warna": "7a8a7a", "elemen": "tanah", "musuh": [], "kawan": ["beast"]},
}
