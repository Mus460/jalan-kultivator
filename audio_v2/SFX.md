# Efek suara v2: ilmu, keputusan, hasil ukur, dan cara memasang

- Berkas: `audio_v2/sfx/*.wav`, 44100 Hz 16-bit. Pembuat: `audio_v2/src/sfx_make.py` (bunyi) dan `sfx_lib.py` (alat).
- Buat ulang: `nice -n 15 python audio_v2/src/sfx_make.py [awalan nama]`. Periksa saja: `--check` (keluar 1 bila ada yang gagal). Spektrogram: `--spec nama ... --out=berkas.png`.
- Waktu puncak semua gerak: `audio_v2/TIMING.md`, dipakai bersama VFX.
- Semua bunyi disintesis. Tidak ada rekaman atau berkas unduhan.

## 1. Yang salah pada versi 1, menurut ukuran
| Temuan | Angka v1 | Akibat |
|---|---|---|
| Tebasan menusuk | 71%, 48%, 84% energinya di 2-5 kHz | daerah telinga paling peka, melelahkan karena berbunyi beberapa kali per detik |
| Pukulan tumpul | sentroid 95-115 Hz | hampir seluruhnya bas; pengeras laptop kehilangan 5,5 dB |
| Kenyaringan tak berurutan | auman -9,6 LUFS, guntur -8,3, pukulan -17,7, langkah -24 s.d. -28 | auman lebih keras dari ledakan; langkah batu dan kayu tenggelam |
| Satu bunyi untuk banyak peristiwa | `roar` untuk babi, raja, dan semua ancang naga; `dash` untuk rubah, serigala, pengelana, raja | monoton, tidak memberi tahu serangan apa yang datang |
| Puncak tidak ikut gerak | tebasan dipanggil saat kena (80 ms sesudah ayunan mulai); terobosan memuncak 1,2 dtk sesudah cincin emas | bunyi terasa terlambat dan lepas dari gambar |

## 2. Prinsip -> keputusan -> hasil
Angka hasil dari `--check` terakhir. "Harsh" = bagian energi berbobot K di 2-5 kHz.

| Kelompok | Prinsip (sumber) | Keputusan | Hasil ukur |
|---|---|---|---|
| Lapisan pukulan | Efek kuat adalah tumpukan lapisan tinggi, tengah, dan rendah yang mulai di bingkai kontak yang sama [1]. Transien tanpa badan terasa tipis, badan tanpa transien terasa teredam [2] | `hit`: klik 5 ms + tamparan 260-1500 Hz + badan turun 330->125 Hz + serat, semua dalam 2 ms pertama. `hit_heavy` menambah badan 210->58 Hz dan dengung bilah | Bagian yang hilang di laptop: v1 5,5 dB, v2 2,0 dB. Sentroid 95-115 Hz menjadi 191-234 Hz. Puncak hit 7, hit_heavy 7 ms |
| Benda padat | Laju luruh lebih menentukan kesan bahan daripada nada; urutannya karet < kayu < kaca < baja [3] | Sintesis modal: tiap ragam luruh dengan d = 1/(pi f tan phi). tan phi: daging 0,35; kayu 0,045; batu 0,03; es 0,006-0,03; baja 0,0012-0,006. Nilainya pilihan saya, urutannya mengikuti [3] | `hit_stone`, `mine`, `parry`, `forge`, dan `step_wood` memakai rumus yang sama, bahannya saja berbeda |
| Ayunan | Bunyi udara berasal dari pusaran di belakang bilah; frekuensinya sebanding laju dibagi tebal (bilangan Strouhal) [4] | Lengkung laju menggerakkan nada DAN keras sekaligus, jadi puncaknya pasti di saat bilah tercepat. Combo 1 naik ringan; combo 2 gelap lalu disusul sisi balik 125 ms kemudian; combo 3 lebih rendah, ada dorongan udara dan bilah berdengung | Puncak swing_1 80, swing_2 78, swing_3 139 ms (sasaran 80, 80, 140). Sentroid 1787, 1123, 777 Hz. Harsh terburuk 0,84 di v1 menjadi 0.32 di v2 |
| Petir | Farnell menyusun guntur dari sambaran, bayangan, gemuruh, dan dentum dalam [5]. Ribner-Roy: jumlahkan gelombang N dari saluran berliku; ruas yang tegak lurus pendengar memberi gelegar, bentuk besar saluran memberi gemuruh [6] | `thunder`: saluran acak 1 km, tiap ruas mengirim gelombang N yang tiba sesuai jarak/340 m/s dan makin redup nada tingginya. `thunder_far` sama dengan jarak 0,7-1 km dan tanpa retakan. `bolt` = retakan + busur + badan. `trib_bolt` = keduanya bersama gemuruh 3 dtk | Puncak thunder 30, bolt 6, trib_bolt 7, thunder_far 1010 ms. Dua dari tiga guntur dekat menyimpan gelegar susulan sekitar detik ke-2 atau ke-3, sifat saluran berliku |
| Api | Tiga lapis Farnell: jilatan (derau rendah dijepit), desis, letupan [7][8] | Letupan berpangkat 5: banyak kecil, sedikit besar. Desis dibangkitkan jarang (pangkat 4) supaya tidak seperti radio. `fire` memuncak 60 ms lalu menjauh; `fire_hit` meledak 11 ms | Puncak fire 70, fire_hit 11 ms. Harsh paling tinggi 0.04 |
| Air | Gelembung Minnaert: f x r = 3 m/s, meluruh, dan nadanya naik dengan xi sekitar 0,1 [9] | Semua air dibangun dari gelembung 0,4-22 mm. `river_loop` memuat 6.860 gelembung. Percikan: permukaan pecah, rongga menutup di 90 ms, butir jatuh | splash puncak 11 ms; nada tiap gelembung yang naik terlihat di spektrogram |
| Langkah | Langkah = banyak benturan kecil sol dan lantai; lantai padat memakai model benturan, tanah berbutir memakai model butir acak (PhISM); gaya tekan dibagi tumit dan ujung kaki [10] | Dua benturan berjarak 45-60 ms (ujung kaki 35-60% lebih pelan) + butir sesuai tanah. Delapan permukaan, lima variasi | 40 berkas, semua -27 LUFS; di v1 permukaan berselisih sampai 5,8 dB |
| Makhluk | Sumber-saringan; forman lebih bisa dipercaya sebagai petunjuk ukuran daripada nada dasar [11] | Bos dibuat besar dengan menurunkan forman (raja 1,55x, naga 2x, dada naga 2,7x), bukan hanya nadanya. Geraman = subharmonik + getar 13-38 Hz. Rubah nada gaib, ular desis 6,4 kHz, golem batu bergesek, Roh Bara bisikan di dalam jilatan | Sentroid geraman serigala 314 Hz, raja 210 Hz |
| Ancang-ancang | Bunyi adalah peringatan: pemain harus tahu serangan tanpa melihat | Tiap ancang-ancang memuncak di ujung lalu putus, tepat saat serangan lepas. `trib_charge` berdenyut 5 -> 24 kali per detik dan berdenting di 670 ms, saat lingkaran terkunci | Puncak wolf_growl 411, boar_charge 690, golem_raise 841, king_howl 1282, naga_storm 1584, trib_charge 1021 ms |
| Tidak menusuk | Telinga paling peka di 2-5 kHz karena resonansi liang telinga [12] | Batas harsh 0,33 (es dan ular 0,38 dan 0,36; burung pipit dikecualikan 0,55). Ragam es dan baja melompati daerah itu. Jangkrik dipindah ke 5,3-6,3 kHz dan pelan | Tertinggi di seluruh 325 berkas: 0.33 |
| Tidak berulang | 3-5 variasi untuk bunyi yang sering, ditambah acak nada dan keras beberapa persen [1] | Tiap variasi memakai benih, ukuran tubuh (94-107%), dan butir berbeda, bukan salinan yang digeser | selisih spektrum atau selubung antarvariasi minimal 0,8 dB (UI 0,5) |
| Ruang | Gema dipisah supaya bunyi berposisi tetap jelas | Impuls buatan: pantulan awal + ekor yang nada tingginya lebih cepat habis. Bunyi kecil kering; hantaman "hutan" 0,9 dtk; bos dan langit "lembah" 2,2 dtk; peristiwa batin "balai" 2,8 dtk | bunyi yang sering diulang tidak membawa ekor |
| Pengeras kecil | Laptop hampir tidak mengeluarkan bunyi di bawah 200 Hz | Bila kehilangan melebihi batas, bas dikurangi dan bagian tengah mengisi; saturasi memberi harmonik supaya bas tetap tersirat | Tidak ada efek pendek yang kehilangan lebih dari 5,5 dB (batas yang diperiksa) |

Sumber:
1. [Violet Recording, How to Design Sound Effects for Games](https://violetrecording.com/how-to-design-sound-effects-for-games/)
2. [Splice, How to design a weapon sound for video games](https://splice.com/blog/design-weapon-sound-video-games/) (hanya ringkasan pencarian yang terbaca)
3. [Klatzky, Pai, Krotkov 2000, Perception of Material from Contact Sounds](https://www.cs.ubc.ca/labs/lci/papers/docs2000/pai-KlaPai00.pdf)
4. [Selfridge, Moffat, Reiss 2017, sound synthesis of objects swinging through air](https://napier-repository.worktribe.com/output/3025510/sound-synthesis-of-objects-swinging-through-air-using-physical-models) (abstrak). Catatan: di uji dengar mereka model pedang dinilai kurang meyakinkan dibanding benda lain
5. [Farnell, Designing Sound, kode praktik 17 guntur](https://mitp-content-server.mit.edu/books/content/sectbyfn/books_pres_0/8375/designing_sound.zip/practical17.html)
6. [National Academies, bab guntur, tentang model Ribner-Roy](https://books.nap.edu/read/898/chapter/31) (ringkasan pencarian)
7. [Farnell, kode praktik 11 api](https://mitp-content-server.mit.edu/books/content/sectbyfn/books_pres_0/8375/designing_sound.zip/practical11.html) (ringkasan pencarian)
8. [Chadwick dan James 2011, Animating Fire with Sound](https://research.cs.cornell.edu/Sound/fire/FireSound2011.pdf) (bacaan lanjut, tidak dipakai langsung)
9. [Moss dkk. 2009, Sounding Liquids](https://gamma.cs.unc.edu/SoundingLiquids/soundingliquids.pdf), memuat rumus Minnaert dan hasil van den Doel
10. [Nordahl, Serafin, Turchet dkk., simulasi berjalan di berbagai tanah](https://vbn.aau.dk/ws/files/39622533/Audio-haptic%20physically-based%20simulation%20of%20walking%20on%20different%20grounds.pdf)
11. [Artikel PMC7423041 tentang forman dan ukuran tubuh](https://pmc.ncbi.nlm.nih.gov/articles/PMC7423041)
12. [HyperPhysics, kepekaan telinga terbesar](https://hyperphysics.gsu.edu/hbase/Sound/maxsens.html) (ringkasan pencarian)
13. [Designing Sound, HDR Audio di Wwise](https://designingsound.org/2013/06/21/finding-your-way-with-high-dynamic-range-audio-in-wwise/): bunyi penting menurunkan yang kurang penting; cukup segelintir bunyi yang boleh memicu
14. [Audiokinetic, Mastering a Game with Wwise](https://audiokinetic.com/en/mastering-a-game-with-wwise-part1): sasaran keseluruhan konsol -24 LUFS +-2 (ringkasan pencarian)

## 3. Sasaran kenyaringan dan ruang frekuensi
Campuran sudah tertanam di berkas: putar dengan 0 dB kecuali tabel di bagian 4 menyebut lain. Efek pendek diukur sebagai maksimum jendela 400 ms BS.1770, loop sebagai rata-rata berkas. Puncak sejati semua di bawah -1 dBFS.

| Kategori | LUFS | Kategori | LUFS |
|---|---|---|---|
| guntur, petir tribulasi | -12 | lepas jurus | -18 |
| bos; peristiwa besar | -14 | suara musuh kecil | -19 |
| ledakan, gempa, sambaran | -15 | ayunan | -20 |
| pukulan | -17 | dash, pungut tanaman | -22 |
| suasana (masih -5 dB dari kode) | -22 | UI; dengung (terbang, meditasi, jantung) | -26 |
| | | langkah | -27 |

| Daerah | Pemilik |
|---|---|
| 40-150 Hz | guntur, dada bos, hantaman tanah. Suasana dan langkah tidak boleh menetap di sini |
| 150-600 Hz | badan pukulan, geraman, dinding batu |
| 600-2000 Hz | ayunan, forman, gelembung; tempat isyarat bahaya terbaca di laptop |
| 2-5 kHz | dibiarkan lapang untuk melodi guzheng dan suling |
| 5-10 kHz | percikan es, desis, bunga api, jangkrik; pelan |

Nada pada bunyi musikal (levelup, breakthrough, heal, pickup, meditasi, UI) memakai D mayor pentatonik (D E Fis A B), sama dengan musik siang v1. Bila musik v2 berganti nada dasar, ubah angka MIDI di `sfx_make.py`.

## 4. Peta pemakaian
Kolom **Titik**: S = sinyal yang sudah ditangani sfx.gd, G = ganti nama di panggilan yang ada, B = panggilan baru. "Maks" = suara bersamaan untuk nama itu. "Nada" = rentang acak; ayunan dan ancang-ancang kecil supaya puncaknya tidak bergeser.

### Pemain
| Peristiwa | Berkas (variasi) | dB | Nada | Maks | Titik |
|---|---|---|---|---|---|
| Ayunan combo 1, 2, 3 | swing_1, swing_2, swing_3 (4) | 0 | 3% | 2 | B `player.attack()` sesudah `_atk_i` ditentukan: `Sfx.play("swing_%d" % (_atk_i + 1), position)`. HAPUS `Sfx.play("slash")` di `combat.melee()`, sebab puncak ayunan sudah jatuh di saat kena |
| Tebasan musuh | slash (4) | 0 | 5% | 2 | tetap |
| Kena daging | hit (5) | 0 | 6% | 3 | tetap di `enemy_base.hurt()`, hanya untuk elemen phys |
| Kena, combo 3 | hit_heavy (4) | 0 | 4% | 2 | B: `combat.melee()` bila `heavy and n > 0` |
| Kena golem | hit_stone (5) | 0 | 6% | 3 | G di `hurt()` bila `kind == "golem"` |
| Kena di air | hit_water (4) | 0 | 6% | 3 | G di `hurt()` bila `in_water` |
| Kena kayu, peluru ke pohon | hit_wood (3) | -3 | 6% | 2 | B `_stopped()` pada pohon |
| Tangkis peluru | parry (3) | 0 | 3% | 2 | G `melee()` baris `Sfx.play("hit", s.p)` |
| Dash | dash (4) | 0 | 4% | 2 | tetap |
| Terluka, mati, bangkit | hurt (4), death, respawn | 0 | 4%, 0, 0 | 1 | tetap; respawn B pada `Bus.player_respawned` |
| Langkah | step, step_stone, step_snow, step_wood, step_water, step_mud, step_sand, step_ice (5) | -3 | 6% | 2 | `_surface()`: es -> step_ice; SAND/ASH -> step_sand; `Player.is_mud` -> step_mud; dangkal -> step_water menggantikan splash 0,25 |
| Kayuh renang | swim (4) | 0 | 5% | 1 | G `_footsteps()` cabang swimming |
| Naik, terbang, turun | fly_start, fly_loop, fly_end | 0 | 0 | 1 | G `toggle_fly()` "wind"; loop lewat `_want` bila `flying`; fly_end B saat turun dan `_forced_landing()` |
| Meditasi | meditate_start, meditate_loop, meditate_end | 0 | 0 | 1 | B `meditate()`, `_want`, `_stop_meditation()` hanya bila tadinya duduk |
| HP di bawah 25% | lowhp_loop | 0 | 0 | 1 | B `_want.lowhp` |
| Petik, tambang | harvest (4), mine (4) | 0 | 5% | 1 | B `interact()`; mine menggantikan "hit" |

### Jurus
| Peristiwa | Berkas (variasi) | dB | Nada | Maks | Titik |
|---|---|---|---|---|---|
| Bola Api lepas / kena | fire (3) / fire_hit (4) | 0 | 5% | 2 / 3 | tetap / S ELEM.api = "fire_hit" |
| Tapak Es lepas / kena | ice_cast (2) / ice (4) | 0 / -4 | 3% / 6% | 1 / 2 | B di `_palm()` / S, GAP.ice = 0.35 supaya enam ledakan tidak menumpuk |
| Petir tanda / sambar / di air | bolt_charge (3) / bolt (4) / bolt_water (2) | 0 | 2% / 5% / 4% | 2 / 2 / 1 | B `cast()` "petir" / S / B bila `conduct()` mengembalikan > 1 tile |
| Angin lepas / kena | wind (3) / wind_hit (3) | 0 | 5% | 2 | tetap / S ELEM.angin = "wind_hit" |
| Dinding naik / runtuh | quake (3) / wall_crumble (2) | 0 / -3 | 4% | 1 | tetap / B `later(WALL_SEC, ...)` di `_wall()` |
| Bola qi lepas / kena | orb (3) / orb_hit (3) | 0 | 5% | 3 | G `shoot()` orb / S ELEM.petir = "orb_hit" |
| Bola air lepas / kena | water_shot (3) / splash (5) | 0 | 6% | 3 | G `shoot()` water / S |
| Uap: api bertemu air, Roh Bara padam | steam (3) | 0 | 5% | 2 | G `_clash()` dan `_status()` firespirit |

`Bus.explosion` untuk elemen tanah dan air sebaiknya tidak berbunyi: setiap pemanggilnya sudah punya bunyi sendiri (quake, mine, golem_slam, golem_die, king_slam, naga_flood, naga_die). Kalau tidak, terdengar dobel.

### Musuh
Ancang-ancang dipasang di `_windup()` dan serangan di `_attack_start()`; `_hurt` di `hurt()` (beri jeda 0,25 dtk); `_die` di `_on_death()`.
| Jenis | Ancang-ancang | Serangan | Terluka / mati |
|---|---|---|---|
| wolf | terkam: wolf_growl (3) | wolf_attack (3) | wolf_hurt (3) / wolf_die (2); howl (2) sesekali |
| icewolf | terkam: icewolf_growl (3) | icewolf_attack (3) | wolf_hurt / wolf_die, nada +8% |
| boar | seruduk: boar_charge (2); tanduk: boar_snort (2) | boar_run (2); boar_attack (2); menabrak: boar_crash (2) | boar_hurt (2) / boar_die (2) |
| fox | orb: fox_charge (2) | orb; lompat mundur: fox_hop (2) | fox_hurt (2) / fox_die (2) |
| snake | gigit: snake_hiss (3); semprot: snake_gurgle (2) | snake_bite (3); water_shot | snake_hurt (2) / snake_die (2) |
| golem | hantam: golem_raise (2) | golem_slam (2) | hit_stone / golem_die |
| firespirit | bola: spirit_charge (2); terjang: spirit_flare (2) | fire; spirit_dash (2) | spirit_hurt (2) / spirit_die; padam: steam |
| rogue | tebas pertama: rogue_draw (2); lanjutan 0,2 dtk: rogue_ready (2); jurus: rogue_focus (2); pil: rogue_pill | slash; jurus; heal; hindar: dash | rogue_hurt (3) / rogue_die (2) |
| wolfking | auman: king_howl; terkam dan cakar: king_growl (2); rantai 0,34: king_snarl (2); lompat: king_crouch | king_lunge (2); king_claw (2); king_leap; mendarat: king_slam | king_hurt (3) / king_die |
| naga | terjang: naga_rush_up; semburan: naga_inhale; banjir: naga_flood_up; badai: naga_storm | naga_rush; naga_spray (peluru airnya jangan berbunyi); naga_flood; thunder | naga_hurt (3) / naga_die; muncul: roar (2) |

Volume 0 dB. Nada musuh kecil 5%, bos 2%. Maks 2 per nama, bos 1. Jarak dengar: bos dan king_howl 800 px, golem_slam 600, lainnya 420.

### Langit, terobosan, barang, UI, suasana
| Peristiwa | Berkas (variasi) | dB | Nada | Maks | Titik |
|---|---|---|---|---|---|
| Guntur < 700 px / lebih jauh | thunder (3) / thunder_far (3) | 0 | 6% | 1 | S `_on_lightning`; thunder_far juga acak tiap 12-25 dtk saat `World.storm > 0.6` |
| Kesengsaraan mulai | gong + trib_start | 0 | 0 | 1 | S `tribulation_started` |
| Hitungan sambaran | trib_charge (3) | 0 | 0 | 1 | B `_tribulation()`: sekali per sambaran saat `_trib.t` melewati 1,05 |
| Sambaran | trib_bolt (4) | 0 | 4% | 2 | S `_on_lightning` bila `GS.tribulation`, menggantikan bolt + thunder; GAP 0.2 |
| Gagal | trib_fail | 0 | 0 | 1 | S `tribulation_ended(false)`, menggantikan denied |
| Terobosan besar, naik lapis | breakthrough, levelup | 0 | 0 | 1 | S `stage_up` |
| Belajar jurus | learn | 0 | 0 | 1 | G `GS.learn()` levelup |
| Quest selesai / quest baru | quest_done / quest_new | 0 | 0 | 1 | G `on_talk()` levelup / B 0,9 dtk sesudahnya |
| Pil, racik, tempa | heal (2), craft, forge | 0 | 0 | 1 | tetap, tetap, G `upgrade_sword()` |
| Pungut / jual-beli | pickup (4) / coin (3) | 0 | 2% | 2 | S / B `buy()`, `sell()`, dan barang "stone" |
| Percik air | splash (5), splash_big (2) | rumus lama | 6% | 3 | S; splash_big bila kekuatan >= 1 |
| UI | click (3), ui_hover (2), page, ui_close, denied, talk (2), save | 0 (hover -4) | 2% | 1 | click, page, denied, talk tetap; ui_hover B di `kit.gd` `mouse_entered`; ui_close B `ui.close()`; save B `save_game()` hanya bila pemain menekan simpan |
| Suasana | rain, wind, fire, river, night, + snow, sea, lava (`_loop`) | -5 | 0 | 1 | `_want`; snow menggantikan wind bila `_snow`; lava dipisah dari fire; sea bila air tanpa arus di tepi peta |
| Burung | bird (5) | -4 | 4% | 1 | tetap, VARIANTS.bird = 5 |

## 5. Suara bersamaan dan ducking
1. Naikkan VOICES 24 -> 32. Batas per nama mengikuti kolom Maks; bila penuh, buang yang paling lama.
2. Jangan ulangi variasi yang sama dua kali berturut-turut: simpan indeks terakhir per nama, bukan `pick_random()` murni.
3. `play()` butuh dua tambahan: parameter `pitch := 1.0` (naga fase 3 memakai 1.2) dan mengembalikan pemutarnya. Bila ancang-ancang batal (`_to(S.RETREAT)` dari WINDUP, atau musuh mati), pudarkan pemutar itu 60 ms.
4. Prioritas saat penuh: isyarat bahaya (ancang bos, trib_charge, bolt_charge) > terluka > kena > lepas jurus > ayunan > suara musuh > langkah. Isyarat bahaya tidak boleh direbut.
5. Bus baru `Cue` (anak Sfx) untuk isyarat bahaya, guntur, trib_bolt, king_slam, naga_flood. Kompresor sidechain dari `Cue`:

| Yang diturunkan | Besar | Serang | Lepas |
|---|---|---|---|
| Music | 4-5 dB (yang ada sekarang, dari Hits: ambang -20, rasio 3) | 3 ms | 350 ms |
| Ambience | 6 dB | 10 ms | 500 ms |
| Hits | 3 dB | 5 ms | 200 ms |

6. Selama trib_start dan king_howl, Ambience turun lagi 4 dB supaya heningnya terasa sebelum pukulan.
7. Impor sebagai QOA (Compress Mode di panel Import) untuk menghemat ukuran. Loop: Forward, seluruh berkas; `_load()` yang ada sudah benar untuk stereo 44,1 kHz.
8. `test_suara.gd` memeriksa nama v1 ("ice", "quake", "slash"): sesuaikan sesudah ELEM diganti.

## 6. Yang belum terbukti
Ukuran di atas membuktikan waktu, kenyaringan, spektrum, sambungan, dan kebersihan berkas. Ukuran tidak membuktikan bahwa bunyinya enak. Pembuatnya tidak bisa mendengar. Yang perlu dinilai telinga, urut dari yang paling berisiko:
1. Geraman, auman, dan rintihan: suara makhluk hidup paling sulit disintesis dan paling mungkin terdengar seperti mesin. Bila buruk, rekaman berlisensi lebih baik daripada menyetel angka.
2. Ayunan: cukup tajam di pengeras laptop, atau terlalu lembut?
3. Pukulan: cukup berat dengan headphone?
4. Loop hujan, sungai, dan malam selama 5 menit: apakah ada pola yang mulai terdengar?
5. Imbangan dengan musik v2, yang belum ada saat berkas ini dibuat.

## 7. Babak dua
Pembuat: `audio_v2/src/sfx_benua.py` (argumen sama dengan sfx_make.py). 62 berkas, semua lulus `--check`. Belum pernah didengar manusia; yang paling berisiko suara orang: sorak, celoteh kota dan pasar, paduan suara, terompet.
Kategori tambahan: siar -18 LUFS (kabar sekte dan perang), lirih -21 (sering terdengar atau batin), tancap -20.

| Peristiwa | Berkas (variasi) | Titik |
|---|---|---|
| Undak aura naik | aura_1 .. aura_9 | S `stage_up`, 3,2 dtk sesudah terobosan |
| Terobosan ranah 7-12, 13-17, 18-21, 22-26 | terobosan_abadi, _suci, _dao, _dewa | S `stage_up`; ranah di bawahnya tetap breakthrough |
| Jurus agung | agung_aura, agung_pedang, pedang_jatuh (4), pedang_agung, agung_dharma, dharma_telapak, agung_domain, domain_tutup | B `combat.gd` |
| Jurus wujud 4 dan 5 | burung_api, matahari_jatuh, naga_es, musim_dingin, titah_petir, sayat_hampa, gunung_jatuh | B `combat.gd` |
| Mulai membangun, selesai | palu (3), bangun_selesai | S `sekte_berubah` |
| Belanja di panel: di bawah 1000, 1000 ke atas | tawar (3), koin_banyak | S `sekte_berubah` saat dijeda |
| Ancaman atau pertempuran, pasukan berangkat, menang, kalah | gong_perang, terompet (2), sorak (2), perang_kalah | S `sekte_berubah`, `pertempuran`, `pertempuran_usai` |
| Langkah barisan (2 dtk) | pasukan (2) | B modul medan perang |
| Murid gugur | papan_leluhur | S `murid_gugur`: musik dan suasana hening 3,4 dtk, lonceng di 1,1 |
| Subuh di rumah atau permukiman | lonceng_subuh | S `World.tod` melewati 0,25; penuh bila ada Dawn Bell Tower |
| Murid diterima, calon di gerbang, anak lahir | murid_baru, ketuk_gerbang, kelahiran | S `sekte_berubah` |
| Topeng dipasang atau dilipat, dibuka dramatis | pakai_topeng, buka_topeng | S `topeng_berubah` |
| Mukjizat, doa | mukjizat, doa | S `sekte_berubah`, `kabar` |
| Panel sekte dibuka | panel_sekte | B `ui.gd`, menggantikan page |
| Suasana | kota, pasar, sekte, perang, surga (`_loop`) | `_ramai()`: jarak ke `World.situs` dan lapak, malam 40%, hujan mengurangi |

Kabar sekte tidak menumpuk: `_antrekan()` membunyikannya bergiliran menurut `URUT`, paling banyak tiga menunggu, papan leluhur selalu terakhir.
