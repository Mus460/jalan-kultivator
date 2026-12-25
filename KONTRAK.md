# Jalan Kultivator — kontrak modul
RPG aksi kultivator, pixel art 2D dilihat dari atas (3/4), Godot 4.8 GDScript, native Windows. TANPA aset 3D. Teks game berbahasa Indonesia.
Kesan dalam dibuat dengan tebing bertinggi, bayangan, pantulan, cahaya. Dunia dirender 480x270 lalu diperbesar 4x; UI 1920x1080.

## Aturan
- Baca `game/core/*.gd` dulu. Itu kode bersama: JANGAN diubah oleh agen modul; bila perlu perubahan, laporkan di jawaban akhir.
- Hanya sentuh file milikmu. Jangan pakai `class_name` (cache global rebutan) — pakai `preload`. Jangan buat .tscn atau .import. Shader: file .gdshader di foldermu.
- Gambar hanya lewat `Art.tex("nama")`, suara lewat `Sfx.play("nama", pos)`. Modul lain mungkin belum ada saat kamu menguji: akses node lain lewat grup dan cek null.
- Typed GDScript, ringkas. Loop per-tile GDScript mahal (±0,1 µs–1 µs per operasi): jangan sapu 65 ribu sel per frame.
- Target 60 fps di RTX 2050 DAN Intel UHD. Anggaran CPU skrip total < 6 ms/frame.
- Uji: `./run.sh headless -s res://tests/test_<modul>.gd` (extends SceneTree; autoload tersedia lewat `root.get_node("/root/World")` setelah satu frame) atau `./run.sh win -- --auto --shot=6:C:/abs/path.png --quit=8`. Pilihan --auto lain: --root= --seed= --tp=x,y|wolf|naga|kristal --tod= --weather= --stage= --panel=. Alur utuh: `./run.sh headless --fixed-fps 60 -s res://tests/playthrough.gd`; tur gambar: `./run.sh win -s res://tests/tour.gd -- --out=C:/folder [--only=siang,naga]`. Sesi panjang dengan catatan fps dan memori: `WAKTU=430 ./run.sh win -s res://tests/bot_jujur.gd -- --pantau --menit=5`. Lihat screenshot dengan Read. Jendela: singkat, satu per satu, dan tutup sendiri. Tidak ada proses yang ditinggal. Jangan `--import`, jangan unduh apa pun, jangan pakai jaringan.
- Laptop pengguna dipakai main game: selalu lewat run.sh (prioritas rendah).
- Kamus yang kuncinya musuh atau simpul lain yang bisa dibebaskan diulang lewat `for e in kamus.keys()`, jangan `for e in kamus`: di Godot 4.8 bisa macet total.

## Satuan
Posisi px dunia, tile 16 px, peta 256x256. Kecepatan px/detik. Kedalaman air meter. `World.tod` 0..1; satu hari = 12 menit.

## Grup & API antar modul
- grup `player` (1 node, Node2D, posisi = kaki): `vel:Vector2`, `z:float`, `flying:bool`, `meditating:bool`, `facing:Vector2`, `hurt(dmg:float, element:String, from:Vector2)`, `aim_pos()->Vector2`. Kamera Camera2D anak player, dibatasi peta.
- grup `enemies` (Node2D): `kind:String`, `level:int`, `hp`, `max_hp`, `vel`, `radius:float`, `is_boss:bool`, `hurt(dmg:float, element:String, knock:Vector2)`, `apply_status(s:String, sec:float)` s = burn|freeze|stun, `hit_dist(p:Vector2)->float` (jarak ke tubuh; naga beruas).
- grup `combat` (Combat): `cast(skill_id, from:Vector2, target:Vector2, dmg:float, owner:String)` owner = "player"|"enemy"; `melee(from, dir, dmg, reach)`; `shoot(kind, from, dir, dmg, owner)` kind = fireball|ice|wind|orb|water.
- grup `sim` (Sim): `ignite(p, r)`, `extinguish(p, r)`, `freeze(p, r, sec)`, `raise_wall(t:Vector2i, sec)`, `add_water(p, r, meter)`, `conduct(p)->Array[Vector2i]` (flood fill tile air terhubung, maks 80), `harvest(t)->String` (id barang atau "", tumbuh lagi 120 dtk).
- grup `weather` (Weather): `kind:String` = cerah|berawan|hujan|badai|kabut|salju ; `force(kind, sec)`.
- Element: phys|api|es|petir|angin|tanah. Interaksi: api menyulut rumput/pohon, padam oleh hujan/air; angin mendorong & menyebarkan api; es membekukan air jadi lantai licin; petir merambat lewat air ke semua yang ada di dalamnya termasuk pemain, ×1,5 pada target basah; dinding tanah membendung & membelokkan air; arus menghanyutkan pemain, musuh, barang jatuh.

## GS (logic/gs.gd) — autoload
var: `world_seed, root_element, stage:int, xp:float, hp:float, qi:float, stones:int, inv:Dictionary, skills:Dictionary (id->level), sword:int, quest:int, counts:Dictionary, tribulation:bool, pos:Vector2, play_time`
func: `new_game(el, seed)`, `save_game()`, `load_game()->bool`, `has_save()->bool`, `max_hp()`, `max_qi()`, `atk()`, `xp_need()`, `realm()->int 0..4`, `realm_name()->String`, `stage_name()->String` ("Pemurnian Qi Lapis 3"), `gain_xp(n)`, `add_item(id,n)`, `take_item(id,n)->bool`, `item_count(id)`, `use_pill(id)->bool`, `spend_qi(n)->bool`, `skill_mult(id)`, `can_breakthrough()->Dictionary {ok, major, need_item, why}`, `try_breakthrough()` (minor langsung; major memulai tribulasi), `finish_tribulation(ok)`, `craft(id)->bool`, `buy(id)/sell(id)->bool`, `upgrade_sword()->bool`, `learn(skill)->bool`, `quest_info()->Dictionary {title, desc, progress, goal, target:Vector2|null}`, `on_talk(npc_id)`.
Stage 0..18: 0-8 Pemurnian Qi 1-9; 9-11 Pembangunan Fondasi Awal/Tengah/Akhir; 12-14 Inti Emas; 15-17 Jiwa Baru Lahir; 18 Transformasi Dewa (tamat, boleh lanjut).
Major = masuk 9, 12, 15, 18: butuh pil fondasi/inti/jiwa/dewa + selamat dari petir kesengsaraan. max_hp=100·1.2^s, atk=10·1.2^s, xp_need=80·1.33^s, xp meditasi/dtk = 1.5·1.18^s·qi_density.
Data (`logic/data.gd`, const via preload): ITEMS, RECIPES, SKILLS, ENEMIES, QUESTS, NPCS.
Item: herb lotus flame ore core scale p_heal p_qi p_fondasi p_inti p_jiwa p_dewa. Skill: api(Bola Api) es(Tapak Es) petir(Petir Langit) angin(Tebasan Angin) tanah(Dinding Bumi); tombol 1-5 berurutan itu.
Musuh: wolf boar fox snake golem icewolf firespirit rogue ; bos wolfking naga. Lv musuh = jarak ke spawn (tile): max(0,(d-16)/95*14)±1; hp=35·1.22^lv, dmg=8·1.2^lv.
NPC: tetua (quest/cerita) alkemis (racik) pedagang (jual-beli, tempa pedang) kitab (belajar jurus).

## World gen
`world/world_gen.gd` extends RefCounted, `generate(seed)` mengisi World < 4 detik. Pulau dikelilingi laut; sekte di tengah (plaza PATH, bangunan, NPC, peach, lentera), hutan, rumpun bambu timur, gunung salju utara, tanah vulkanik + lava selatan, danau, sungai dari pegunungan ke laut (turun monoton), jembatan di jalan, tebing.

## Seni (`game/art/*.png`, transparan, tanpa anti-alias, cahaya dari kiri atas, garis tepi gelap berwarna, palet bersama `tools/palette.py`)
Lembar karakter: baris = arah (0 bawah,1 atas,2 kanan; kiri dicerminkan), kolom = frame. Titik kaki = tengah bawah.
- player: 24x32, kolom 0-3 jalan, 4-5 serang, 6 meditasi, 7 terluka/terbang. npc_tetua npc_alkemis npc_pedagang npc_kitab: 24x32, 2 kolom idle, 1 baris. rogue: sama dengan player.
- musuh (kolom 0-3 jalan, 4 ancang-ancang, 5 serang; 1 baris menghadap kanan): wolf 32x24, icewolf 32x24, boar 32x24, fox 32x24, snake 32x24, golem 40x40, firespirit 24x32, wolfking 64x48. naga_head 48x40 (2 kolom: tutup, buka mulut), naga_body 24x24, naga_tail 24x24.
- ground: 64x64 per jenis, mulus bila diulang, atlas horizontal 12 kolom urutan enum G -> `ground.png` 768x64.
- objek (varian = kolom): tree_oak 48x56x3, tree_pine 40x60x3, tree_bamboo 32x56x3, tree_snowpine 40x60x3, tree_dead 40x48x3, tree_peach 48x56x3, rock 24x20x3, herb lotus flame 16x16x1, ore 20x20x1, lantern 16x32x1, crystal 24x36x1, tuft 12x12x4 (rumput), reed 12x18x2.
- cliff: 128x96 = 3 baris bahan (batu, salju, vulkanik) x 32 px muka batu, dibaca shader tanah sebagai kontur. wall_earth 16x28. paving 256x256 dan emblem 176x132 untuk pelataran sekte. icon 256x256 (ikon jendela dan exe).
- bangunan: b_hall 144x112, b_house 80x72, b_pagoda 64x128, b_forge 72x64, b_cauldron 32x36, b_gate 80x64.
- icons: 24x24 per ikon, satu baris -> `icons.png`, urutan: herb lotus flame ore core scale p_heal p_qi p_fondasi p_inti p_jiwa p_dewa stone sword api es petir angin tanah.
- ui: panel 48x48 (9-slice tepi 12), button 48x24 (9-slice 8), slot 32x32, cursor 16x16, title 480x270 (layar judul: gunung, awan, pagoda, bulan).
- fx: jurus, tebasan, peluru, ledakan, petir, dan tanda bahaya digambar shader di `render/vfx` (warna: vfx_ramp.png; lihat `vfx_v2/VFX.md`). Lembar yang tersisa: smoke 16x16x4, flame_loop 16x24x6, leaf 6x6x4, drop_item 12x12x1, shadow 24x10x1, sword_fly 32x12x1.

## Suara (`game/audio/*.res`, QOA) — `Sfx.play("nama", posisi, dB, nada) -> AudioStreamPlayer` (null bila tidak berbunyi)
- Sumbernya `audio_v2/sfx` dan `audio_v2/music`; sesudah mengubah WAV jalankan `./run.sh headless -s "$PWD/tools/kompres_audio.gd" [-- awalan]`. `tools/make_audio.py` membuat suara v1 yang sudah tidak dipakai.
- Nama dan tempat panggilnya: `audio_v2/SFX.md` bagian 4; waktu puncak: `audio_v2/TIMING.md`; musik: `audio_v2/MUSIK.md`. `nama_2.res` dst = variasi, dipilih sendiri. "step" memilih permukaan sendiri.
- Bunyi yang bisa batal: simpan pemutar dan `get_meta("id")`, lalu `Sfx.fade(v, id)`. Ancang-ancang musuh: isi `CUE` di enemy_base.gd atau `_cue_name()`; `_windup()` memutar, menyelaraskan dengan waktu henti, dan memudarkannya.
- `Bus.explosion/lightning/splash/item_gained/...` sudah berbunyi lewat Sfx: jangan panggil `play()` lagi untuk kejadian yang sama. Musik sekali putar: `Sfx.stinger("nama", jeda)`.
- Uji: `test_suara.gd`; keselarasan bunyi, gambar, dan benturan: `./run.sh win --resolution 640x360 -s res://tests/uji_selaras.gd -- --cek` (sekitar 2,5 menit).

## Banyak peta (v2)
Baca `CERITA.md` dulu: dunia, tokoh, nada, format adegan. Naskah misi utama ada di `logic/cerita/bab1..8.gd` (jangan diubah tanpa alasan; laporkan bila janggal).

**Data peta** `logic/peta/<id>.gd` (id: embun lentera kabut pasir puncak langit):
- `INFO`: `nama, judul, buka (syarat), di_peta, gen, lv [[syarat, dasar, rentang]], musik, bangun`; opsional `cuaca {jenis_bawaan: pengganti}` (jenis: cerah berawan hujan badai kabut salju debu), `air` (6 Vector3 warna, dangkal ke dalam), `gambar {"b_nama": Vector2i(lebar, tinggi frame)}` untuk bangunan baru.
- `ITEMS`, `NPCS` (`suka {barang: hati}`, `ada {peta: syarat}`, `obrol [[syarat, [baris]]]`, opsional `balas`, `balas_suka`), `ENEMIES {id: {name, xp, boss?, syarat?, sekali?, lv?}}`.
- `K {id musuh: {laku, tex, hp, dmg, spd, ...}}`: mewarisi angka `enemy_base.K[laku]`. `laku` = perilaku dasar yang dipinjam: wolf boar fox snake golem firespirit rogue. Tambahan: `gambar` (nama png bila beda), `elemen` (elemen pukulan badan), `jatuh {barang: peluang}` (bahan misi), `skrip "res://actors/musuh/x.gd"` (bos dengan perilaku sendiri, `extends "res://actors/enemy_base.gd"`; contoh: ../enemy_wolfking.gd, ../enemy_naga.gd, arga.gd).
- `SPAWN {G.X: {musuh: bobot}, "air": {musuh: bobot}}` (kunci = nilai enum tanah). Semua musuh misi wajib terdaftar.
- `SIDE {id: {...}}` kisah sampingan, format di CERITA.md.

**Generator** `world/gen_<id>.gd` `extends "res://world/world_gen.gd"`, timpa fungsi yang perlu saja (`_shape _lakes _rivers _biomes _sect _lava _roads _places` ...). Wajib mengisi: `W.spawn`, `W.gerbang` (tempat Perahu Awan, dekat spawn, dengan bangunan `b_perahu`), `W.warga` (setiap NPC yang `ada` di peta itu, ditambah titik untuk laras/bayu/kirana bila mereka ada di sana), `W.bos[id]`, `W.tempat[id]` (semua `what` misi bertipe `tempat`), `W.crystals`. Semuanya terjangkau jalan kaki. `W.warga.append({"id":..., "pos":...})`.

**Seni bertema**: `Art.tex("x")` memakai `x_<peta>.png` bila ada. Jadi `ground_pasir.png`, `cliff_pasir.png`, `tree_oak_pasir.png`, `rock_pasir.png`, `paving_pasir.png` dst. menggantikan aslinya di peta itu dengan ukuran frame yang SAMA. Ini cara utama membuat peta terlihat berbeda: arti tiap enum tanah dan pohon bebas ditentukan ulang per peta. Pembuatnya `tools/peta_<id>.py` (PIL, impor `palette.py` dan contoh gaya di `tools/make_env.py`, `tools/make_chars.py`).

**Lain**: `wajah_<npc>.png` 320x64 (5 raut 64x64: biasa senyum sedih marah kaget; juga `wajah_kau`), `cg_*.png` 480x270, `peta_dunia.png` 480x270, `ikon_<barang>.png` 24x24, `npc_<id>.png` 48x32, `music_<nama>.res` (nama = INFO.musik, id bos, atau `{"musik": x}` di adegan).

**Uji**: `./run.sh headless -s res://tests/uji_muat.gd` (naskah), `./run.sh headless --fixed-fps 60 -s res://tests/uji_peta.gd -- --only=<id>` (peta, bos, tempat, musuh), gambar: `./run.sh win -- --auto --peta=<id> --misi=<id misi> --tp=<tempat|bos|x,y> --tod=0.4 --shot=5:C:/abs/x.png --quit=7`. run.sh sudah mengantre: satu jendela dan empat proses headless.

## Gaya 2,5D (v2.1)
`World.miring` memilih gaya; bawaannya setelan `gaya` (ui.gd), dipaksa dengan `--miring` / `--klasik` saat uji. Aturan main tetap di px dunia, hanya gambarnya yang diproyeksikan `World.MIRING` lewat `viewport.canvas_transform`.
- Benda berdiri: `transform = World.tegak(posisi)`. Vektor atau titik dunia yang digambar di dalam node tegak lewat `World.layar(v)`. Geseran "ke atas" yang dihitung di ruang dunia lewat `World.naik(Vector2(0, -h))`. Ketiganya tidak mengubah apa pun di gaya klasik.
- Arah hadap untuk memilih gambar: `muka()` musuh, `_muka()` pemain. `bayang` = bingkai terakhir, dipakai render/objects.gd untuk bayangan siluet.
- Bangunan bersisi dua: tambah di `SEMUA` pada `tools/make_iso.py`, jalankan; hasilnya `iso_<nama>.png` dan `logic/iso.gd`. Bangunan tanpa versi iso tetap memakai gambar depannya.
- Lingkaran di lantai: pakai `v.pipih(k)` (GDScript) atau `pipih(k)` (shader). Kanvas 2,5D sudah memipihkan; dipipihkan dua kali jadi oval serong.
- Uji: `./run.sh headless --fixed-fps 60 -s res://tests/uji_gaya.gd`.
