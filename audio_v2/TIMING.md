# TIMING: angka bersama SFX dan VFX

Semua angka milidetik, dibaca dari `game/actors/*.gd`, `game/render/fx.gd`, `game/logic/gs.gd` per 23 Des 2026.
Kalau angka di kode berubah, ubah baris di sini lalu jalankan ulang `audio_v2/src/sfx_make.py`.

Cara baca
- **t=0** = saat fungsi yang disebut di kolom Sumber dipanggil. Bunyi dan gambar sama-sama mulai di situ.
- **Total** = lama gerak di kode. Ekor (bunyi maupun partikel) boleh lewat, tetapi bagian kerasnya tidak.
- **Puncak** = saat paling keras / paling terang / kerusakan masuk.
- **A / I / D** = anticipation / impact / decay. I dihitung di sekitar puncak. A+I+D dapat melebihi Total karena ekor.
- `=>` berarti baris berikutnya mulai tepat ketika baris ini selesai.

## Pemain
| Peristiwa | Total | Puncak | A | I | D | Sumber | Berkas suara |
|---|---|---|---|---|---|---|---|
| Combo 1 (tebas ringan) | 240 | 80 | 0-60 | 60-110 | 110-300 | `attack()`, COMBO[0]; busur tampil 80-300 | swing_1 |
| Combo 2 (tebas balik, flip) | 240 | 80 | 0-60 | 60-110 | 110-300 (sisi balik bilah 170) | COMBO[1] | swing_2 |
| Combo 3 (berat, stun 300, pantul peluru) | 380 | 140 | 0-115 | 115-190 | 190-520 | COMBO[2]; busur tampil 140-360 | swing_3 |
| Kena daging / batu / air | hentakan 120 (`_flash`) | 0-5 | 0 | 0-25 | 25-200 | `enemy.hurt()` | hit / hit_stone / hit_water |
| Tangkis peluru (combo 3) | sesaat | 0-3 | 0 | 0-15 | 15-500 | `melee()` | parry |
| Langkah Awan (dash) | 160 + redam 80 | 70 | 0-30 | 30-160 | 160-380 | `dash()`, DASH_SEC, cd 750 | dash |
| Terluka | 220 (kebal 450) | 5 | 0 | 0-40 | 40-320 | `hurt()` | hurt |
| Mati | bangkit setelah 3200 | 10 | 0 | 0-150 | 150-3200 | `_die()` | death |
| Bangkit | kebal 2000 | 900 | 0-800 | 800-1000 | 1000-2000 | `_respawn()` | respawn |
| Langkah kaki | tiap 21 px = 214 | 5 (tumit), 50 (ujung) | 0 | 0-15 | 15-170 | `_footsteps()`, SPEED 98 | step* |
| Kayuh renang | tiap 550 | 120 | 0-90 | 90-180 | 180-480 | `_stroke` | swim |
| Naik pedang | 304 (14 px / 46) | 260 | 0-200 | 200-320 | 320-900 | `toggle_fly()` | fly_start => fly_loop |
| Turun pedang | 233 (14 px / 60) | 233 | 0-200 | 200-260 | 260-600 | `toggle_fly()` | fly_end |
| Duduk meditasi | masuk 600 | 500 | 0-400 | 400-700 | 700-1800 | `meditate()` | meditate_start => meditate_loop (napas 5000) |
| Petik tanaman | 200 (`_cast_t`) | 90 | 0-70 | 70-120 | 120-350 | `interact()` | harvest |
| Tambang bijih | 200 | 5 | 0 | 0-30 | 30-600 | `interact()` | mine |
| Pungut barang | sesaat | 5, 75 | 0 | 0-90 | 90-450 | `item_gained` | pickup |
| Telan pil | sesaat | 120 (telan), 420 (hangat) | 0-100 | 100-450 | 450-1400 | `use_pill()` | heal |

## Jurus (sama untuk pemain dan pengelana)
| Peristiwa | Total | Puncak | A | I | D | Sumber | Berkas suara |
|---|---|---|---|---|---|---|---|
| Bola Api, lepas | sikap 240; terbang maks 1150 (235 px/s) | 60 | 0-40 | 40-120 | 120-700 | `shoot("fireball")` | fire |
| Bola Api, kena (r 34) | boom 450 | 15 | 0 | 0-90 | 90-1100 | `_land()` | fire_hit |
| Tapak Es, lepas: 6 bongkah | 305 | 30, 85, 140, 195, 250, **305** | 0-30 | 30-305 | 305-1100 | `_palm()`; r 15..27, tiap pecah 420 | ice_cast |
| Es kena / pecah | 420 | 5 | 0 | 0-40 | 40-700 | `explosion "es"` | ice |
| Petir Langit, tanda | 200 | 200 | 0-200 | => bolt | | `mark(...,0.2)` | bolt_charge |
| Petir Langit, sambar | kilat 420 | 3 | 0 | 0-60 | 60-900 | `strike()` | bolt |
| Merambat di air | 600 | 60 | 0 | 0-200 | 200-600 | `_zaps`, fx.gd | bolt_water |
| Tebasan Angin, lepas | terbang 680 (330 px/s) | 70 | 0-40 | 40-160 | 160-680 | `shoot("wind")` | wind |
| Angin kena (tembus) | cincin 304 | 15 | 0 | 0-50 | 50-350 | `_touch()` | wind_hit |
| Dinding Bumi, naik | 140 (tengah ke tepi, 40 px x 3,5) | 20, lalu 6-8 hentakan sampai 140 | 0 | 0-160 | 160-1100 | `_wall()` | quake |
| Dinding runtuh | setelah 10000 | 60 | 0-40 | 40-250 | 250-1000 | `WALL_SEC` habis | wall_crumble |
| Bola qi, lepas | terbang maks 2600 | 40 | 0-20 | 20-90 | 90-450 | `shoot("orb")` | orb |
| Bola qi, kena | cincin 298 | 5 | 0 | 0-40 | 40-400 | `_land()` | orb_hit |
| Bola air, lepas | terbang maks 1300 | 30 | 0-15 | 15-80 | 80-400 | `shoot("water")` | water_shot |
| Api bertemu es/air | sesaat | 20 | 0 | 0-80 | 80-900 | `_clash()` | steam |

## Musuh biasa
Arah serangan terkunci ketika sisa ancang-ancang 45%: tanda visual kedua sebaiknya di 55% ancang-ancang.
| Peristiwa | Total | Puncak | A | I | D | Sumber | Berkas suara |
|---|---|---|---|---|---|---|---|
| Serigala: ancang terkam | 420 | 400 | 0-420 | => serang | | `_windup("terkam")` | wolf_growl |
| Serigala: terkam | 270 (di udara 212) | 60 | 0-30 | 30-212 | 212-400 | `_attack_start` | wolf_attack |
| Serigala es: ancang / terkam | 420 / 270 | 400 / 60 | sama | sama | sama | sama | icewolf_growl / icewolf_attack |
| Babi: ancang seruduk | 750 | 700 (dua garukan kaki 120, 400) | 0-750 | => | | `_windup("seruduk")` | boar_charge |
| Babi: menyeruduk | maks 1000 | 80, derap tiap 125 | 0-40 | 40-1000 | 1000-1200 | t = 1.0 | boar_run |
| Babi: menabrak | stun 2200 | 5 | 0 | 0-60 | 60-700 | `bumped` | boar_crash |
| Babi: ancang tanduk / tanduk | 400 / 180 | 380 / 20 | 0-400 | 0-60 | 60-300 | `_windup("tanduk")` | boar_snort / boar_attack |
| Rubah: lompat mundur | 346 | 40 | 0 | 0-80 | 80-346 | vz 90, g 520 | fox_hop |
| Rubah: ancang bola qi | 550 | 530 | 0-550 | => orb | | `_windup("orb")` | fox_charge |
| Ular: ancang gigit / gigit | 340 / 200 | 320 / 50 | 0-340 | 0-90 | 90-300 | `_windup("gigit")` | snake_hiss / snake_bite |
| Ular: ancang semprot | 500 | 480 | 0-500 | => water_shot | | `_windup("semprot")` | snake_gurgle |
| Golem: ancang hantam | 950 | 900 | 0-950 | => | | `_windup("hantam")` | golem_raise |
| Golem: hantam (r 46) | 450 | 8 | 0 | 0-90 | 90-1300 | `_attack_start` | golem_slam |
| Roh Bara: ancang bola / terjang | 550 / 450 | 530 / 430 | 0-550 / 0-450 | => fire / => | | `_windup` | spirit_charge / spirit_flare |
| Roh Bara: terjang | 360 | 90 | 0-40 | 40-360 | 360-600 | t = 0.36 | spirit_dash |
| Roh Bara: padam oleh air | pudar 450 | 20 | 0 | 0-120 | 120-1000 | `atk = "padam"` | steam |
| Pengelana: ancang tebas 1 | 340 | 320 | 0-340 | => | | `_windup("tebas", 0.34)` | rogue_draw |
| Pengelana: ancang tebas 2, 3 | 200 | 180 | 0-200 | => | | `_windup("tebas", 0.2)` | rogue_ready |
| Pengelana: tebas | 180 | 20 | 0 | 0-60 | 60-260 | `_attack_start`, kena langsung | slash |
| Pengelana: ancang jurus | 650 | 630 | 0-650 | => jurus | | `_windup("jurus")` | rogue_focus |
| Pengelana: menelan pil | 1100 | 250, 900 | 0-1100 | 900-1100 | => heal | `_windup("pil")` | rogue_pill |
| Musuh mati | pudar 450 | 10-60 | 0 | 0-150 | 150-700 | `die()`, `_dying` | <jenis>_die |

## Bos
| Peristiwa | Total | Puncak | A | I | D | Sumber | Berkas suara |
|---|---|---|---|---|---|---|---|
| Raja: ancang auman | 1300 | 1300 | 0-1100 | 1100-1500 | 1500-2600 | `_windup("auman")`, kawanan muncul di 1300 | king_howl |
| Raja: ancang terkam / rantai | 600 / 340 | 580 / 320 | penuh | => | | `_windup("terkam")` | king_growl / king_snarl |
| Raja: terkam | 420 (udara 269) | 70 | 0-30 | 30-269 | 269-600 | `_attack_start` | king_lunge |
| Raja: ancang cakar / cakar | 500 / 250 | 480 / 20 | penuh | 0-80 | 80-450 | `_windup("cakar")` | king_growl / king_claw |
| Raja: ancang lompat | 700 | 680 | 0-700 | => | | `_windup("lompat")` | king_crouch |
| Raja: di udara | 904 (vz 235, g 520); puncak lompatan 452 | 60 | 0 | 0-150 | 150-904 | `_attack_start` | king_leap |
| Raja: mendarat (r 52) | cincin 384 | 8 | 0 | 0-120 | 120-1500 | `_landed()` | king_slam |
| Raja: mati | 1600 | 120 | 0-60 | 60-500 | 500-2400 | `_dying = 1.6` | king_die |
| Naga: ancang terjang | 850 (fase 3: 708) | 830 | penuh | => | | `_windup("terjang")` | naga_rush_up |
| Naga: terjang | 700 | 120 | 0-60 | 60-700 | 700-1100 | t = 0.7 | naga_rush |
| Naga: ancang semburan | 800 (667) | 780 | penuh | => | | `_windup("semburan")` | naga_inhale |
| Naga: semburan | 1500, peluru tiap 130 | 100 lalu datar | 0-60 | 60-1500 | 1500-1900 | t = 1.5 | naga_spray |
| Naga: ancang banjir | 1100 (917) | 1080 | penuh | => | | `_windup("banjir")` | naga_flood_up |
| Naga: banjir meledak | 500 | 20 | 0 | 0-200 | 200-1700 | `_attack_start` | naga_flood |
| Naga: ancang badai | 1600 (1333) | 1500 | penuh | => thunder | | `_windup("badai")` | naga_storm |
| Naga: mati | 2400, letupan tiap 130 | 150 | 0-80 | 80-900 | 900-3600 | `_dying = 2.4` | naga_die |

Fase 3 naga mempercepat ancang-ancang 1,2 kali. Bunyi diputar dengan `pitch_scale = 1.2`, jadi panjang dan puncaknya ikut memendek persis. VFX cukup membagi waktunya dengan 1,2.

## Kesengsaraan dan terobosan
n = sambaran ke-, N = jumlah (3, 5, 7, 9). Jarak antarsambaran = lerp(1700, 1050, n/N).
| Peristiwa | Total | Puncak | A | I | D | Sumber | Berkas suara |
|---|---|---|---|---|---|---|---|
| Mulai, langit menutup | 2400 | 20 (gong), 2300 (tegang) | 0-2400 | => tanda pertama | | `_on_tribulation`, t = 2.4 | gong + trib_start |
| Tanda mengejar | 1700 -> 1050 | | 0 sampai kunci | | | `_tribulation()` | (sunyi sampai sisa 1050) |
| Hitungan 1050 terakhir | 1050 | kunci di 670, tegang 1040 | 0-670 | 670 = lingkaran terkunci | => | `_trib.t <= 1.05` | trib_charge |
| Sambaran (r 27, daya 1) | kilat 420 | 3 | 0 | 0-90 | 90-2200 | `cb.strike()` | trib_bolt |
| Gagal | sesaat | 10 | 0 | 0-200 | 200-1800 | `finish_tribulation(false)` | trib_fail |
| Terobosan besar | cincin di 0, 140, 280, masing-masing 600; cahaya 1400 | 0, 140, 280 | 0 | 0-300 | 300-4200 | `_on_stage_up(major)` | breakthrough |
| Naik lapis | cincin 600, cahaya 1400 | 20, 460 | 0-20 | 20-500 | 500-1800 | `_on_stage_up` | levelup |

Terobosan v1 punya pembuka 1,2 detik sebelum puncak, sedangkan cincin emas muncul di 0. Versi 2 meletakkan puncak di 0 supaya bunyi dan cahaya bertemu.

## Alam dan UI
| Peristiwa | Total | Puncak | A | I | D | Sumber | Berkas suara |
|---|---|---|---|---|---|---|---|
| Guntur dekat | menyusul kilat jarak/700 detik | 20 | 0 | 0-250 | 250-4500 | `_on_lightning` | thunder |
| Guntur jauh (> 700 px) | sama | 500-900 | 0-500 | 500-1200 | 1200-6000 | usulan baru | thunder_far |
| Percik air | butir 1500 | 15, rongga 90 | 0 | 0-120 | 120-650 | `splash` | splash |
| Klik / arahkan / buka / tutup panel | sesaat | 3 / 3 / 90 / 60 | 0 | 0-10 | sampai 60 / 40 / 280 / 220 | ui | click / ui_hover / page / ui_close |
| Ditolak | jeda 800 | 5, 125 | 0 | 0-140 | 140-380 | `_deny()` | denied |
| Racik pil | sesaat | 60, 420, 800 | 0-800 | 800-900 | 900-1900 | `craft()` | craft |
| Tempa pedang | sesaat | 0, 260, 520 | 0-520 | 520-600 | 600-2000 | `upgrade_sword()` | forge |

## Babak dua: jurus agung dan wujud tinggi
Puncak terukur dari `sfx_benua.py --check`; t = 0 saat `Sfx.play()`.
| Berkas suara | Puncak (ms) | Bentuk |
|---|---|---|
| agung_aura | 616 | tarikan 0-450, senyap, hantaman 600 |
| agung_pedang | 675 | naik 0-700, putus; hujan pedang mulai 900 |
| pedang_jatuh / pedang_agung | 7 / 6 | saat menancap |
| agung_dharma / dharma_telapak | 1196 / 8 | raksasa berdiri 1200 / saat kena |
| agung_domain / domain_tutup | 1122 / 594 | napas 0-900, mekar 1100 / menggembung lalu padam |
| burung_api / matahari_jatuh | 76 / 768 | sapuan / siulan turun, ledakan 800 memakai fire_hit |
| naga_es / titah_petir | 159 / 422 | auman / geram, putus di 450 |
| sayat_hampa / gunung_jatuh | 226 / 8 | desis 0-180, robek 215 / saat mendarat |
