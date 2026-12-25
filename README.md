# Jalan Kultivator

RPG aksi kultivator (xianxia) pixel art untuk Windows dan Android, dibuat dengan Godot 4.8. Cerita berbahasa Indonesia, nama dan istilah bergaya manhua.

![Cloudrest Peak, gaya 3D](shots/tiga_senja.jpg)

![Morning Dew Sect, gaya 2,5D](shots/gaya_25d.png)

Ada tiga gaya gambar, dipilih di Pengaturan: **3D** (contoh, baru di Cloudrest Peak: dunia 3D, tokoh tetap pixel), **2,5D** (sudut pandang miring, bangunan bersisi dua, bayangan, cahaya per benda) dan **Klasik** (lebih ringan):

![Morning Dew Sect, gaya Klasik](shots/sekte_siang.png)

| | |
|---|---|
| ![Flood Dragon](shots/bos.png) | ![Badai](shots/badai.png) |
| ![Gunung salju](shots/salju.png) | ![Tanah vulkanik](shots/vulkanik.png) |

## Main

Unduh `Jalan.Kultivator.exe` dari halaman Releases, lalu klik ganda. Untuk HP dan tablet Android, unduh `Jalan.Kultivator.apk`. Tombol dan tujuan awal ada di [CARA_MAIN.md](CARA_MAIN.md).

## Isi

- Enam wilayah pulau yang dibangun dari benih acak, 256x256 petak, dengan kota, pasar, dan warga yang punya jadwal; di timurnya Storm Wall, badai yang menutup jalan ke benua.
- Dao Tree: pohon jurus 680 simpul dengan 36 jurus aktif baru, dan enam susunan siap pakai untuk yang tidak mau pusing.
- Delapan jenis senjata dengan kelebihan dan kelemahan masing-masing, dua di antaranya bisa siaga sekaligus.
- Sekte kecil sejak bab 1: bangunan, lapak, pesanan, murid, serbuan, penyamaran, dan karavan.
- Air mengalir, api menjalar, petir merambat lewat air, es membekukan air, dinding tanah membelokkan banjir. Cuaca dan siang-malam ikut berpengaruh.
- Babak dua: benua 63 daerah, sekte yang dibangun dari nol, murid, pasar dan lapak, perang antar sekte, keluarga, dan kuil dewa.
- Pengurus: sebelas bidang yang bisa menjalankan sekte sendiri, dari menerima murid sampai diplomasi. Cukup pilih satu arah, atau atur sampai ke tiap murid dan tiap sekte.
- Lima akar roh, 27 ranah kultivasi, heavenly tribulation, alkimia, dan tempa senjata.
- Cerita dua puluh bab: 149 misi dan 79 kisah sampingan, dengan pilihan, pengkhianatan, dan beberapa tokoh yang bisa menjadi pasangan.
- Lebih dari 70 jenis musuh dan 13 bos besar; teman seperjalanan ikut bertarung.

## Kode

| Folder | Isi |
|---|---|
| `game/core` | Perakit, sinyal, dan data dunia bersama |
| `game/world` | Pembuat pulau, simulasi air dan api, cuaca |
| `game/actors` | Pemain, musuh, bos, jurus |
| `game/logic` | Kultivasi, barang, misi, simpanan |
| `game/logic/jurus` | Dao Tree, jurus aktif, dan senjata |
| `game/logic/sekte` | Sekte, pasar, murid, perang, keluarga |
| `game/render` | Medan, air, cahaya, cuaca, efek visual |
| `game/ui` | HUD, panel, layar, peta |
| `game/audio` | Pemutar suara dan berkas suara terkompresi |
| `game/tests` | Tes modul dan bot pemain |
| `tools` | Pembuat gambar dan alat ekspor |
| `audio_v2`, `vfx_v2` | Pembuat suara dan catatan desainnya |

Aturan antarmodul ada di [KONTRAK.md](KONTRAK.md), rancangan pohon jurus di [JURUS.md](JURUS.md), cerita di [CERITA.md](CERITA.md) dan [REMAKE.md](REMAKE.md) (berisi bocoran). Gambar dan efek suara dibuat dengan kode; musik latar dari unduhan berlisensi bebas (lihat bagian Musik).

## Mengembangkan

Butuh Godot 4.8 (winget: `GodotEngine.GodotEngine`) dan Git Bash.

```bash
godot --headless --path game --import                     # sekali setelah clone
WAKTU=36000 ./run.sh win                                  # main dari sumber
./run.sh headless -s res://tests/test_logic.gd            # satu tes
./run.sh headless --fixed-fps 60 -s res://tests/playthrough.gd   # bot sampai tamat

mkdir -p tools/tpl rilis && python tools/get_template.py tools/tpl   # template ekspor
godot --headless --path game --export-release "Windows Desktop" "../rilis/Jalan Kultivator.exe"
```

WAV mentah tidak disimpan di sini. Buat ulang dengan skrip di `audio_v2/src` (Python, numpy).

## Belum diketahui

Tingkat kesulitan dan suara baru dinilai lewat pengukuran dan bot, belum lewat banyak pemain.

## Musik

Musik latar berlisensi [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Kenyaringannya disamakan dan bagian hening di ujungnya dipotong.

- **Kevin MacLeod** ([incompetech.com](https://incompetech.com)): Shenyang, Ripples, Guzheng City, Ishikari Lore, Desert City, Frozen Star, Ascending the Vale, Big Mojo, Five Armies, The Descent, Heartbreaking, Senbazuru.
- **Shane Ivers** ([silvermansound.com](https://www.silvermansound.com)): Imperial China Cinematic, Zen Garden, Summer Rain.
