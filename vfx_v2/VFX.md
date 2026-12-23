# VFX v2 Jalan Kultivator

Isi `baru/` menggantikan gambar efek lama saat dijalankan. Bunyi, cahaya, riak, kerusakan, dan jangkauan serangan tidak diubah. Lembar kontak tiap efek ada di `lembar/`.

## Prinsip, keputusan, hasil

| Prinsip dan sumber | Keputusan di game ini | Hasil |
|---|---|---|
| Efek hidup dalam tiga tahap yang tidak linear: datang, puncak di seperempat awal, lalu memudar lebih lama ([VFX Apprentice](https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips)) | Tiap resep berisi kumpul (`KUMPUL`), puncak, dan sisa (`NODA`, `RETAK`, `ASAP`) dengan waktu mulai berbeda | `api_t*.png`, `petir_t*.png` |
| Perhatian mengikuti kepentingan; kurangi derau ([Riot, Clarity in League](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/)) | Urutan: pemain, tanda bahaya, benturan, sisa. Pemain dilubangi dari semua efek menyala. Jingga-merah berbingkai hanya untuk serangan musuh | `musuh_*.png` |
| Bentuk tebasan adalah satu sabit: ujung depan lebar, ekor runcing, puncak 1-2 bingkai ([Jason Tomlee](https://jasontomlee.itch.io/slashfx/devlog/629732/tutorial-2-slash-shape-fundamentals)) | Combo 1 tegak, combo 2 mendatar arah balik, combo 3 sabit besar dengan garis laju dan retakan | `combo_*.png`, `arah_*.png` |
| Waktu henti membekukan kedua pihak, naik menurut kerusakan, dibatasi, listrik lebih lama, sasaran banyak lebih pendek ([Sakurai](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/), [Hitlag](https://www.ssbwiki.com/Hitlag)) | Combo 35/45/84 ms, api 50, petir 66, bos mati 120 lalu gerak lambat. Ambil yang terbesar; jatah 0,16 detik per detik | Paling banyak 20 dari 60 bingkai saat dipukul tanpa henti |
| Guncangan memakai trauma kuadrat dan derau halus ([Eiserloh, GDC](https://gdcvault.com/play/1023146/Math-for-Game-Programmers-Juicing), [KidsCanCode](https://kidscancode.org/godot_recipes/3.x/2d/screen_shake/)) | `Bus.shake` lama dibaca lalu diolah ulang, paling jauh 7 px dan selalu piksel utuh; pukulan menambah sentakan searah | Kamera tidak bergetar acak |
| Sisa dan reaksi benda membuat aksi berbobot ([Vlambeer](https://gamedeveloper.com/design/vlambeer-co-founder-shares-advice-on-building-better-action-games)) | Hangus, beku, basah, dan retakan 2-8 detik; serpihan sesuai bahan tubuh musuh; rumput terpotong | `mati_*.png` |
| Paling banyak 3 kilat per detik; merah pekat dihindari ([WCAG 2.3.1](https://www.w3.org/WAI/WCAG22/Understanding/three-flashes-or-below-threshold.html), [XAG 118](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/118)) | Satu penjaga untuk kilat layar penuh: jarak minimal 0,5 detik, tanpa kedip. Kedip 22 Hz milik `lighting` diganti | 4 kilat dalam 2 detik saat petir dipicu tiap bingkai |
| Petir: garis patah dengan selubung ke sasaran, cabang sekitar 30 derajat, ujung menipis ([Tuts+](https://code.tutsplus.com/how-to-generate-shockingly-good-2d-lightning-effects-in-unity-javascript--cms-22174t)) | Lidah perintis 100 ms sebelum sambaran, batang utama, sambaran susulan, bekas Lichtenberg di tanah | `petir_t*.png`, `tribulasi_*.png` |
| Kikis bentuk dengan ambang, jangan memudarkan alfa ([VFXDoc](https://vfxdoc.readthedocs.io/en/latest/shaders/alpha-erosion/)) | Ledakan, asap, dan kematian terkikis derau atau dither Bayer; warna selalu dari tangga 6 warna | Palet tetap bersih |
| Aliran dua fase ([Vlachos, SIGGRAPH 2010](https://www.advances.realtimerendering.com/s2010/Vlachos-Waterflow(SIGGRAPH%202010%20Advanced%20RealTime%20Rendering%20Course).pdf)) | Tidak dipakai: `water.gdshader` sudah punya aliran sendiri. Efek hanya menambah riak lewat `WaterView.drop` | `terbang_air.png` |
| Ancang-ancang memberi arah, luas, dan waktu ([Game Developer](https://www.gamedeveloper.com/design/enemy-attacks-and-telegraphing), [Dark Souls 3](https://www.gamedeveloper.com/game-platforms/anatomy-of-an-enemy-attack-in-dark-souls-3)) | Bentuk tanda sama dengan daerah kena, isinya penuh tepat saat serangan mulai, kilau merah saat arah terkunci | `musuh_golem_hantam.png` |
| Memutar sprite merusak kisi piksel ([Red Blob](https://redblobgames.com/x/2410-hex-sprite-shear)) | Yang diputar rumusnya di shader, dihitung per piksel dunia. Gerak bentuk 30 langkah per detik | Ukuran piksel sama dengan dunia |
| MultiMesh dan satu salinan layar ([MultiMesh](https://docs.godotengine.org/en/stable/tutorials/performance/using_multimesh.html), [Screen reading](https://docs.godotengine.org/en/stable/tutorials/shaders/screen-reading_shaders.html)) | 264 slot bentuk, 620 butir, 28 siluet, 8 distorsi. GPU menggerakkan semuanya; distorsi menumpang di `light_screen` | Lihat bagian Ukuran |

Materi saint11 dan panduan gaya PDF Riot tidak berhasil dibuka, jadi tidak dipakai sebagai dasar.

## Selaras dengan bunyi

Semua resep dipicu oleh `Bus` atau perubahan keadaan yang juga memicu `Sfx`. Selisih paling banyak satu bingkai, karena pengamat berjalan setelah pemain dan musuh. Puncak kedua mengikuti `audio_v2/TIMING.md`: level-up 460 ms, pil 120 dan 420 ms, panen 90 ms, cincin terobosan 0/140/280 ms. Kecocokan ini diperiksa dari angka, belum didengar bersama gambarnya.

## Tingkat jurus

Level 1-2, 3-5, dan 6-8 punya tampilan berbeda; jangkauan kena tetap.

| Jurus | Tingkat 2 | Tingkat 3 |
|---|---|---|
| Api | tiga ledakan susulan | teratai enam kelopak, palet ungu-emas |
| Es | kristal lebih rapat, kilau | bongkah besar di ujung, biru tua |
| Petir | satu sambaran susulan | dua sambaran susulan, putih-emas |
| Angin | bilah kembar | bilah lebih besar, putih mint |
| Tanah | nyala di tiap petak | nyala lebih tinggi, bara emas |

## Isi

- `baru/render/vfx/vfx.gd`: mesin. `muat()` untuk bentuk, `butir()` dan `pancar()` untuk partikel, `henti()`, `guncang()`, `kilat()`, `kejut()`.
- `resep.gd`: isi tiap efek. Ubah tampilan di sini.
- `pantau.gd`: membaca pemain, musuh, dan peluru, lalu memanggil resep.
- `bentuk.gdshader` (22 bentuk), `butir.gdshader` (8 butir), `siluet.gdshader`, `distorsi.gdshaderinc`, `derau.gdshaderinc`.
- `baru/art/vfx_ramp.png` dibuat oleh `baru/tools/make_vfx.py`.

## Ukuran

Laptop ini (RTX 2050), jendela 960x540, 12 musuh, satu serangan tiap 0,26 detik, level jurus 7, masing-masing 14 detik.

| | Bingkai utuh | GPU dunia | CPU render |
|---|---|---|---|
| Permainan lama, tanpa simpul Vfx | 4,79 ms | 0,28 ms | 0,45 ms |
| Dengan VFX | 3,98 dan 4,86 ms (dua kali ukur) | 0,38 dan 0,41 ms | 0,39 dan 0,47 ms |

Skrip VFX per bingkai: rata-rata 0,22-0,28 ms, p95 0,31-0,40 ms, puncak 1,4-1,7 ms (target < 1,5 ms; puncak sesekali melewatinya). Resep yang dipanggil langsung oleh `Bus` tidak masuk angka ini, tetapi masuk angka bingkai utuh. Bingkai utuh berayun sekitar 1 ms antar pengukuran karena pertarungannya acak, jadi selisihnya tidak bisa dibaca lebih halus dari itu.

## Uji

- `uji_vfx.gd -- --cek`: enam pemeriksaan lulus (batas kilat, waktu henti, jeda, slot, setelan Dikurangi).
- Sembilan tes lama (`test_*.gd`) lulus pada salinan tertambal, sama seperti versi asli.
- `playthrough.gd` benih 1, 2, 3: nol kegagalan. Kegagalan pada percobaan sebelumnya terjadi saat proses lain menulis berkas simpanan uji yang sama.

## Langkah integrasi

Jalankan dari folder proyek:

1. `python vfx_v2/integrasi.py --cek`. Harus mencetak `jangkar lengkap`. Bila tidak, pesan menyebut file dan baris yang berubah, dan belum ada yang ditulis.
2. `python vfx_v2/integrasi.py`. File baru disalin ke `game/render/vfx/`, `game/art/`, `game/tests/`, dan `tools/make_vfx.py`. Aman diulang.
3. Bila `make_vfx.py` diubah: `cd tools && python make_vfx.py`.
4. Periksa: `godot --headless --path game --fixed-fps 60 -s res://tests/uji_vfx.gd -- --cek`.
5. Lembar kontak: `godot --path game --fixed-fps 60 -s res://tests/uji_vfx.gd -- --out=C:/folder --only=combo,api`.

Perubahan pada file lama (dikerjakan skrip):

| File | Perubahan |
|---|---|
| `core/main.gd` | satu baris `LAYERS`: `["Vfx", "res://render/vfx/vfx.gd", "world"]` setelah `Lighting` |
| `render/light_screen.gdshader` | `#include` distorsi dan satu baris geser `uv` |
| `ui/ui.gd` | setelan `kurangi`; layar naik ranah menunggu 1,8 detik supaya tiang cahaya terlihat |
| `ui/screens.gd` | pilihan "Kilat & guncangan": Penuh / Dikurangi |

VFX v2 kini satu-satunya gambar efek. Gambar lama sudah dihapus, jadi melepas baris `Vfx` membuat ledakan, petir, tebasan, peluru, dan tanda bahaya tidak tampak. `integrasi.py` ditujukan untuk kode sebelum pembersihan itu; jangan dijalankan lagi.

Kode lama yang tidak menggambar lagi sudah dihapus dari fx, lighting, combat, player, dan pengelola musuh. `combat._slashes` dan `combat.marks` tetap ada karena dibaca `pantau.gd`.

## Keterbatasan

- VFX membaca anggota privat (`_atk_t`, `_tele`, `_flash`, dan lain-lain). Bila namanya diganti, `pantau.gd` harus ikut diubah.
- Unsur pukulan jurus ditebak dari jurus terakhir dalam 1,2 detik, jadi warna percikan bisa keliru saat dua jurus dilepas berdekatan.
- Tingkat ledakan juga ditebak dari waktu rapal; ledakan musuh sejenis pada saat bersamaan bisa ikut memakai palet pemain.
- Intel UHD: semua adegan uji rata-rata di atas 200 fps tanpa vsync pada 1920x1080.
