extends RefCounted
## Bab 2: Kota yang Tidak Memadamkan Lentera. Format: CERITA.md.
const JUDUL := "Kota yang Tidak Memadamkan Lentera"
const QUESTS := [
	{"id": "berlayar", "title": "Dua Hari ke Barat Daya", "desc": "Naik Cloud Boat di dekat gerbang sekte ([interact]), lalu berlayar ke Thousand Lantern Harbor.", "type": "go", "what": "lentera", "npc": "", "peta": "lentera",
		"reward": {"stone": 100, "xp": 300},
		"say": {
			"tetua": ["Sudah, berangkat sana, Nak, sebelum aku berubah pikiran dan minta ikut. Lututku ini malah sudah siap jalan duluan."],
			"alkemis": ["Pil pemulih sudah, pil Qi sudah, kaus kaki kering juga sudah. Kaus kakinya jangan sampai ketinggalan! Kalau kakimu basah dua hari, pil apa pun percuma."],
			"pedagang": ["Kemudinya di belakang ya, Bos. Kalau remnya... nah, itu belum ada. Kalau mau berhenti, ya mendarat."],
			"kitab": ["Eh, anu, nanti pulangnya ceritakan semua yang kamu lihat di sana, ya! Terus kalau ada yang jual buku, tolong belikan satu. Yang belum pernah kena air, soalnya buku di sini lembap semua."]},
		"done": [
			{"w": "", "t": "Dari jauh, yang kelihatan lebih dulu adalah lampunya. Ada ribuan lentera di jendela, di tiang perahu, sampai di atas air. Padahal ini siang bolong, tapi tidak ada satu pun yang dimatikan."},
			{"w": "sumi", "t": "Hei! Kamu yang naik perahu terbang! Ikat perahumu yang benar, jangan sampai airnya menetes ke atap rumah orang!"},
			{"w": "sumi", "t": "Oh, kamu dari Morning Dew Isle? Sektenya si Ruan masih ada? Dia itu kalah main dadu sama aku dan belum bayar empat puluh keping. Sudah bertahun-tahun, jadi sama bunganya seratus dua puluh!"},
			{"w": "kau", "t": "Aku mencari orang-orang berjubah hitam. Mereka mencuri resep pil milik sekte kami."},
			{"w": "sumi", "t": "Oh, Void Robes. Orang sini semua pernah lihat, tapi kalau ditanya pasti bilang tidak. Coba tanya Hong Ling, penari di panggung lentera. Tapi tanyanya dua kali, ya. Jawaban pertamanya biasanya bohong."}]},
	{"id": "penari", "title": "Tanya Dua Kali", "desc": "Temui Hong Ling, penari lentera, di dekat panggung. Tanyakan soal Void Robes.", "type": "talk", "npc": "laras", "peta": "lentera",
		"reward": {"stone": 150, "xp": 350},
		"done": [
			{"w": "", "t": "Hong Ling sedang membetulkan sumbu lentera pakai tusuk konde. Dia tahu kamu datang, tapi tidak menoleh."},
			{"w": "laras", "t": "Mau tanya sesuatu, ya? Kelihatan dari caramu berdiri. Tapi informasi dariku nggak gratis, lho, dan dari bajumu kayaknya kamu nggak punya uang.", "r": "senyum"},
			{"pilih": [
				{"t": "Kata Captain Meng, kamu harus ditanya dua kali.", "hati": {"laras": 1}, "isi": [{"w": "laras", "t": "Aduh, Meng! Kalau semua orang dikasih tahu, aku mau dagang apa? Ya udah, jawaban pertamaku: aku nggak tahu apa-apa.", "r": "kaget"}, {"w": "laras", "t": "Nah, sekarang tanya sekali lagi. Yang ini kujawab jujur."}]},
				{"t": "Lentera yang kamu pasang itu miring.", "hati": {"laras": 1}, "isi": [{"w": "laras", "t": "Bukan lenteranya yang miring, tapi panggungnya. Kota ini kan dibangun di atas lumpur, jadi semuanya miring.", "r": "senyum"}]},
				{"t": "Di mana Void Robes?", "isi": [{"w": "laras", "t": "Wah, langsung ke intinya, nggak pakai basa-basi. Kamu pasti dari pulau kecil. Di sini orang biasanya memuji aku dulu baru bertanya."}]}]},
			{"w": "laras", "t": "Void Robes lewat sini tiga malam lalu, naik kapalnya Drowned Captain. Anehnya, kapal itu udah tenggelam sebelas tahun yang lalu."},
			{"w": "laras", "t": "Sejak nadi di bawah muara tercemar, arwah pelaut nggak bisa pulang. Mereka datang ke sini karena lihat cahaya lentera, terus lupa mau ke mana. Makanya lentera nggak pernah dimatikan. Kalau gelap, mereka panik."},
			{"w": "laras", "t": "Tolong bebaskan dulu delapan arwah di tepi kanal. Orang sini takut sekali sama mereka. Kalau udah agak aman, pasti ada yang berani cerita soal Void Robes.", "r": "biasa"},
			{"set": "kenal_laras"}]},
	{"id": "arwah", "title": "Yang Lupa Jalan Pulang", "desc": "Kalahkan 8 Sailor Wraith di tepi kanal dan rawa supaya arwah mereka bebas, lalu kembali ke Hong Ling.", "type": "kill", "what": "arwah", "goal": 8, "npc": "laras", "peta": "lentera",
		"reward": {"stone": 350, "p_heal": 2, "xp": 700},
		"say": {"laras": ["Kalau kamu kasihan sama mereka, wajar kok. Tapi jangan bengong di tempat, soalnya mereka tetap menyerang."], "sumi": ["Kalau ketemu arwah yang topinya miring, itu dulu mualimku. Tolong bilang gajinya sudah kubayarkan ke istrinya, biar dia tenang."]},
		"done": [
			{"w": "laras", "t": "Lampu di dermaga timur udah nggak kedip-kedip lagi. Kata orang sini, itu tandanya ada arwah yang akhirnya sampai di rumah.", "r": "senyum"},
			{"w": "", "t": "Hong Ling menunjuk lentera di seberang kanal satu per satu sambil berhitung pelan. Begitu selesai, dia mengulang lagi dari awal."},
			{"w": "laras", "t": "Maaf, kebiasaan. Adikku yang mulai, tiap malam dia mengajakku menghitung lentera. Hitungannya selalu meleset satu."},
			{"pilih": [
				{"t": "Sekarang adikmu di mana?", "isi": [{"w": "laras", "t": "Lagi di luar kota.", "r": "sedih"}, {"w": "", "t": "Kamu ingat pesan Captain Meng: jawaban pertama Hong Ling biasanya bohong. Tapi melihat wajahnya, kamu memilih tidak bertanya lagi. Dia kelihatan lega."}]},
				{"t": "Malam ini lenteranya ada berapa?", "hati": {"laras": 1}, "isi": [{"w": "laras", "t": "Seribu dua ratus enam. Kalau adikku yang hitung, pasti jadi seribu dua ratus tujuh.", "r": "senyum"}]}]},
			{"w": "laras", "t": "Malam ini ada Festival Hanyut, kita menghanyutkan lentera untuk orang yang belum pulang. Tapi minyaknya habis dicuri Wild Lantern di rawa bambu air. Ambilkan enam botol, ya? Nanti kucari tahu soal Void Robes."}]},
	{"id": "suluh", "title": "Minyak untuk Seribu Lampu", "desc": "Kalahkan Wild Lantern di rawa bambu air, kumpulkan 6 Torch Oil, lalu antarkan ke Hong Ling.", "type": "collect", "what": "suluh", "goal": 6, "npc": "laras", "peta": "lentera",
		"reward": {"stone": 400, "p_qi": 3, "xp": 900},
		"say": {"laras": ["Wild Lantern itu dulunya lentera biasa. Ditinggal menyala sendirian bertahun-tahun, lama-lama jadi galak. Hati-hati, mereka bisa menggigit."], "sumi": ["Cari minyak suluh? Dulu harganya murah, beli di pasar juga bisa. Sekarang harus rebutan sama Wild Lantern. Awas jarimu!"]},
		"done": [
			{"w": "laras", "t": "Wah, enam botol, dan jarimu masih lengkap! Aku kalah taruhan sama Meng, nih. Kukira bakal hilang satu.", "r": "kaget"},
			{"w": "laras", "t": "Nanti malam datang ke ujung panggung, ya. Pakai baju yang nggak bau rawa. Jangan geer, aku bukan mengajak kencan. Aku cuma... ya, kasih tahu aja tempatnya.", "r": "senyum"}]},
	{"id": "festival", "title": "Festival Hanyut", "desc": "Datang ke ujung panggung lentera untuk ikut Festival Hanyut bersama Hong Ling.", "type": "tempat", "what": "panggung", "npc": "", "peta": "lentera",
		"reward": {"stone": 200, "xp": 900},
		"say": {"laras": ["Tunggu aku di ujung panggung yang di atas air, ya. Nanti aku menyusul. Aku mau pura-pura sibuk dulu, biar nggak kelihatan terlalu semangat."], "sumi": ["Festival Hanyut itu lucu. Setahun sekali orang sekota menangis ramai-ramai mengingat keluarganya, tapi namanya tetap pesta. Aku juga ikut, kok."]},
		"done": [
			{"jam": 0.86}, {"gambar": "cg_festival"}, {"musik": "romansa"},
			{"w": "", "t": "Malam itu seluruh kota mendadak hening, tapi lampunya tetap menyala. Satu per satu lentera kertas diturunkan ke air, sampai kanal terlihat seperti langit penuh bintang."},
			{"w": "laras", "t": "Tulis satu nama di kertasnya. Boleh orang yang kamu tunggu, boleh orang yang mau kamu relakan. Kadang kita sendiri bingung dia termasuk yang mana."},
			{"pilih": [
				{"t": "Tulis nama Master Shen.", "set": "lentera_tirta", "isi": [{"w": "laras", "t": "Master Shen? Yang hilang itu? Kamu menunggu orang yang belum pernah kamu temui? Manis sih, tapi agak gila juga.", "r": "senyum"}]},
				{"t": "Tulis nama Hong Ling.", "hati": {"laras": 2}, "set": "lentera_laras", "isi": [{"w": "laras", "t": "Lho, kok namaku? Aku kan di sini, nggak ke mana-mana. Kamu nggak perlu...", "r": "kaget"}, {"w": "", "t": "Hong Ling tidak melanjutkan kalimatnya. Baru kali ini kamu melihatnya kehabisan kata-kata."}]},
				{"t": "Biarkan kertasnya kosong.", "hati": {"laras": 1}, "isi": [{"w": "laras", "t": "Nggak ditulis? Nggak apa-apa. Kata adikku, lentera kosong malah hanyutnya paling jauh.", "r": "biasa"}]}]},
			{"w": "", "t": "Hong Ling menghanyutkan lenteranya paling akhir. Kamu sempat membaca satu kata di kertasnya sebelum terbawa air: 'sebentar'."},
			{"w": "laras", "t": "Tahu nggak apa yang bikin aku sebal tiap festival? Lenteranya justru paling cantik waktu udah jauh, waktu udah nggak bisa diambil lagi."},
			{"pilih": [
				{"t": "Genggam tangannya.", "hati": {"laras": 2}, "set": "genggam_laras", "isi": [{"w": "", "t": "Tangannya dingin dan bau minyak suluh. Dia tidak menarik tangannya. Dia juga tidak berani menoleh, tapi telinganya merah."}]},
				{"t": "Temani dia tanpa bicara.", "hati": {"laras": 1}, "isi": [{"w": "", "t": "Kalian duduk diam sampai lentera terakhir lewat di bawah jembatan. Anehnya tidak canggung sama sekali."}]}]},
			{"gambar": ""}, {"musik": ""},
			{"w": "", "t": "Tiba-tiba satu lentera berbalik melawan arus dan menabrak kakimu. Isinya bukan lilin, tapi cermin tembaga sebesar telapak tangan. Kacanya berembun dari dalam."},
			{"gambar": "cg_cermin"},
			{"w": "kirana", "t": "Halo? Ini sudah menyala belum, ya? Aku cuma bisa melihat... dagu. Kamu ini dagu?"},
			{"pilih": [
				{"t": "Aku orang, bukan dagu. Kamu siapa?", "hati": {"kirana": 1}, "isi": [{"w": "kirana", "t": "Oh, orang! Aku juga orang. Sepertinya. Sudah lama aku tidak melihat badanku sendiri. Namaku Bai Xue. Di tempatku semuanya putih. Di tempatmu juga?"}]},
				{"t": "Iya, aku dagu.", "hati": {"kirana": 2}, "isi": [{"w": "kirana", "t": "Halo, Dagu! Senang berkenalan denganmu. Aku baru tahu dagu bisa bicara. Ramah pula.", "r": "senyum"}]}]},
			{"w": "kirana", "t": "Aku harus pergi, cerminnya mulai tertutup embun. Tolong jangan dibuang, ya? Sudah lama sekali tidak ada yang menjawabku. Aku mau menghitung berapa tahun, tapi jariku beku."},
			{"gambar": ""}, {"set": "punya_cermin"},
			{"w": "laras", "t": "Tunggu. Barusan kamu ngobrol sama cermin?"},
			{"w": "laras", "t": "...Udah, nggak usah dijelaskan. Aku udah dapat kabar soal resepmu. Ada di dalam peti di kapal Drowned Captain, di bangkai kapal selatan muara. Kaptennya masih di sana, dan dia nggak sadar kalau udah mati."}]},
	{"id": "karam", "title": "Nakhoda yang Tidak Tahu Ia Tenggelam", "desc": "Kalahkan Drowned Captain di bangkai kapalnya di selatan muara, lalu kembali ke Hong Ling.", "type": "kill", "what": "karam", "goal": 1, "npc": "laras", "peta": "lentera",
		"reward": {"stone": 900, "core": 3, "xp": 1500},
		"say": {"laras": ["Jangan bilang ke Drowned Captain kalau dia udah mati, ya. Nanti dia malah ngamuk.", "Kalau dia mulai memutar jangkarnya, cepat menjauh. Jangkar itu berat, kena sekali aja bisa gawat."],
			"sumi": ["Drowned Captain itu suamiku. Kenapa kaget? Sebelas tahun kunyalakan lentera di jendela yang menghadap laut, siapa tahu dia pulang. Sekarang aku cuma mau dia bisa istirahat. Tolong, ya."]},
		"done": [
			{"w": "", "t": "Di dalam peti ada resep Golden Core Pill, tulisan tangannya bulat dan rapi. Di bawahnya ada buku catatan muatan kapal. Isinya sama di setiap baris: 'satu nadi, dikirim ke atas'."},
			{"w": "sumi", "t": "Sebelum menghilang, suamiku sempat menoleh ke jendelaku. Aku lihat sendiri. Dasar tua bangka, sebelas tahun kutunggu, cuma menoleh sebentar begitu."},
			{"w": "sumi", "t": "Malam ini lentera di jendela itu kumatikan. Akhirnya aku bisa tidur nyenyak. Yah... mudah-mudahan. Sudahlah."},
			{"w": "laras", "t": "Coba lihat cap di buku muatan ini, gambar bulan sabit dan pedang. Ini cap Moon Sword Sect di Misty Valley. Mereka terkenal paling jujur di seluruh kepulauan, makanya aku jadi khawatir."},
			{"pilih": [
				{"t": "Ikut aku ke sana, yuk.", "hati": {"laras": 1}, "isi": [{"w": "laras", "t": "Nanti aku menyusul, ya. Masih ada urusan yang harus kubereskan. Aku memang sering bilang begitu, tapi kadang beneran, kok.", "r": "sedih"}]},
				{"t": "Makasih banyak ya, Hong Ling.", "isi": [{"w": "laras", "t": "Jangan makasih dulu. Aku nggak sebaik yang kamu kira.", "r": "sedih"}]}]},
			{"w": "laras", "t": "Pulang dulu sana, racik pilmu. Moon Sword Sect cuma mau menerima tamu yang udah punya Golden Core. Itu lho, yang bikin perut bersinar.", "r": "senyum"}, {"set": "teman_laras"}]},
	{"id": "inti", "title": "Matahari Kecil di Perut", "desc": "Racik Golden Core Pill pada Madam Su, terobos ke Golden Core, lalu lapor ke Wen Yu di Morning Dew Isle.", "type": "stage", "what": "", "goal": 12, "npc": "kitab",
		"reward": {"stone": 700, "p_heal": 4, "p_qi": 4, "xp": 1200},
		"say": {
			"tetua": ["Nanti petirnya menyambar lima kali, Nak. Sampai yang ketiga masih lumayan. Yang keempat dan kelima baru terasa betul, jadi jangan lengah."],
			"alkemis": ["Bahannya Clear Jade Lotus, Ember Flower, sama Beast Core. Aduknya searah jarum jam, jangan dibolak-balik! Kalau sampai meledak, kamu yang bersihkan tungkunya."],
			"pedagang": ["Ember Flower, Bos! Masih segar, murah nih! Gerobakku gosong? Ah, itu... tandanya bunganya masih panas, kualitas bagus!"],
			"kitab": ["Eh, anu, sobekan buku harian Master Shen sudah ketemu! Tapi isinya... aduh, kurang enak. Kamu capai Golden Core dulu, ya? Setelah itu baru kubacakan, biar kamu kuat mendengarnya."]},
		"done": ["Lho, perutmu bersinar! Beneran bersinar! Anu... boleh kucatat, tidak? Sebentar saja, kok.",
			"Oh iya, ini halaman yang disobek dari buku harian itu: 'Kalau aku mati, segel naga akan lepas pelan-pelan. Naga itu akan mengamuk kesakitan dan pulau ini ikut tenggelam. Liontin bisa membuka segelnya, tapi butuh api yang tak padam dan es yang tak cair.'",
			"Terus di pinggirnya ada tulisan kecil: 'Tanya Yun kenapa nadinya berhenti berdenyut.' Yun itu ketua Moon Sword Sect! Capnya kan sama dengan cap di buku muatan yang kamu bawa!",
			{"w": "tetua", "t": "Yun itu orangnya lurus sekali, Nak. Saking lurusnya, dia tidak pernah mau mengaku kalau sedang susah. Pergilah ke Misty Valley dan tanyai dia baik-baik. Yang sopan, ya, pedang mereka banyak."}]},
]
