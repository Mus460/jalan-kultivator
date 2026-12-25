# Remake bab 1 sampai 9: "Badai yang Menipis" (v4.0)

Tujuan: pulau lama dan benua Nine Provinces terasa satu dunia sejak menit pertama. Aturan kerja, ekonomi, bahasa tetap: RANCANGAN.md bagian 1 dan 4, CERITA.md, GAYA_DIALOG.md, KONTRAK.md. Bila bertentangan, dokumen ini menang untuk bab 1 sampai 9.

## 1. Masalah yang diselesaikan
1. Bab 1 sampai 8 tidak pernah menyebut benua; ia muncul mendadak lewat peta rahasia di bab 9.
2. Peta laut tidak menggambar benua, jadi enam wilayah lama tampak seperti seluruh dunia.
3. Semua fitur besar (bangun, lapak, murid, karavan, menyamar, perang) menumpuk di bab 9 sampai 12.
4. Wilayah lama sepi: tidak ada keramaian, pasar, papan pesanan, jadwal warga.
5. Hasil bab 1 sampai 8 tidak berarti sesudah menyeberang.

## 2. Benang merah
Di timur laut selalu tampak **Storm Wall**, dinding badai yang menutup jalan ke benua selama empat ratus tahun. Semua orang tahu di baliknya pernah ada daratan bernama Nine Provinces; tidak ada yang tahu apakah masih ada. Badai itu diberi makan nadi yang sakit. Tiap nadi yang dipulihkan membuatnya menipis satu tingkat, dan makin banyak yang lolos: peti, burung surat, kapal, lalu orang. Bab 9 menjadi jawaban yang ditunggu, bukan kejutan.
**Rahasia yang TETAP disimpan** (jangan dibocorkan, boleh diisyaratkan samar): hujan sebagai hukuman langit, Yun Cang, Heavenly Court, Qi An, nasib He Shi, asal Morning Dew dari Cloudrest (baru terang di `papan_nama`; sebelumnya cuma cap gerbang tak dikenal yang terus muncul).
**Tidak berubah**: keenam wilayah dan id-nya; watak dan nasib Ruan, Su Moli, Mo Chen, naga Xiaohu; tiga tokoh romansa (laras, bayu, kirana) dan syarat hatinya; tiga pilihan akhir bab 8; semua bendera yang sekarang dibaca berkas lain; ranah akhir tiap bab (bab 1 = 9, bab 8 = 24 sampai 26).

## 3. Misi (urutan tetap; **tebal** = baru; id lama TIDAK BOLEH dihapus atau diganti, isinya boleh ditulis ulang)
- **1 embun**: pagi, napas, sumur, **atap_bocor** (sekte `rintis:dapur` 1), serigala, tempa, jurus, pasang, **peti_timur** (tempat `pantai_timur`: peti dari badai bercap gerbang asing, isinya bibit kering dan daftar nama), fondasi, jubah, raja, teratai, perahu
- **2 lentera**: berlayar, penari, **juru_hitung** (talk `baoshan`, membuka dagang pulau), **tikar_pertama** (sekte `rintis:laku` 5, barang terjual lewat lapak), arwah, suluh, **papan_pesanan** (sekte `rintis:pesanan` 1), festival, karam, inti
- **3 kabut**: kabut, duel, **dua_pelamar** (talk `qiaoqiao`; Fang Yu dan Qiao Qiao jadi murid), boneka, **tugas_pertama** (sekte `rintis:tugas` 2), makam, wulung, ambar
- **4 embun**: bara, **pagar** (sekte `rintis:gerbang` 1), salju, jiwa, liontin, golem, **obor_di_pantai** (sekte `rintis:bertahan` 1, serbuan kecil perompak yang membawa sobekan panji matahari), naga, surat
- **5 pasir**: gurun, sengat, airmata, **topeng_pasir** (sekte `rintis:menyamar` 1, menyusup ke perkemahan Void Robes), terkubur, cacing, **jalur_garam** (sekte `rintis:karavan` 2), dewa
- **6 puncak**: puncak, peti, prajurit, **surat_tiga_ketua** (sekte `rintis:sekutu` 2), hampa, permaisuri, janji
- **7 embun**: asap, **kapal_dari_timur** (talk `wei`, kapal pengungsi pertama yang lolos), serbuan (medan perang bersama murid dan sekutu, lalu sisa Void Robes), teh, ketua
- **8 langit**: naik, benang, **titik_api** (tempat `tepi_timur`: benua terlihat dari atas, gelap, satu titik api), jembatan, abadi, arga, pagi_lagi
- **9**: papan_nama, **muat_perahu** (talk `pedagang` di embun; memilih apa yang dibawa), seberang, bibi_sun, puncak_awan, penyapu (akhir adegan: efek `{"sekte": {"warisan": true}}`), atap_pertama, ranjang, tiga_orang

## 4. Tokoh baru (18 tahun ke atas; tidak dinikahi)
- **Bao Shan** (`baoshan`, 38): juru hitung Ledger Consortium dari benua, kapalnya terlempar menembus badai sebelas tahun lalu. Menghitung segalanya, rindu rumah, menyembunyikannya dengan angka. Mengajari berjualan. Sesudah bab 9 bekerja lagi di Ledger City (w43) dan menyapa pemain. Role `toko`. Didefinisikan di `peta/lentera.gd`.
- **Fang Yu** (`fangyu`, 21): anak nelayan Lantern Harbor, periang, takut laut dalam, jago simpul. Murid pertama Morning Dew angkatan pemain. Didefinisikan di `peta/lentera.gd`, pindah ke embun sesudah `dua_pelamar`.
- **Qiao Qiao** (`qiaoqiao`, 20): pemahat bambu Misty Valley, pendiam, jujur sampai menyakitkan, membuat boneka yang lucu tanpa sengaja. Didefinisikan di `peta/kabut.gd`, pindah ke embun sesudah `dua_pelamar`.
- **Granny Wei** (`wei`, 70): nenek pembuat garam yang memimpin tiga puluh pengungsi dari pesisir benua. Keras kepala, lucu, tidak mau dikasihani. Didefinisikan di `peta/embun.gd`, ada sejak `asap`; sesudah `seberang` ada di w83.
Gambar: `npc_<id>.png` dan `wajah_<id>*.png` seukuran dan segaya tokoh lama. Xiaoman tetap "murid pertama Cloudrest"; Fang Yu dan Qiao Qiao adalah murid Morning Dew yang ikut menyeberang.

## 5. Modul `Sekte.rintis` (`game/logic/sekte/rintis.gd`, masuk URUTAN)
Lapisan kecil sebelum benua terbuka; TIDAK menjalankan politik, perang antar faksi, atau peristiwa benua. Semua aksi mengembalikan `{ok, why}`; tiap aksi punya `boleh_*`.
- `terbuka(f) -> bool`: `bangun` (misi:atap_bocor), `dagang` (misi:juru_hitung), `murid` (misi:dua_pelamar), `menyamar` (misi:topeng_pasir), `karavan` (misi:jalur_garam), `sekutu` (misi:surat_tiga_ketua). Tetap terbuka sesudah bab 9 sejauh masuk akal.
- `nadi() -> int` 0..6: banyaknya dari misi selesai karam, ambar, naga, cacing, permaisuri, arga. `badai() -> float` = 1 - nadi/6.
- Bangunan `dapur` `kebun` `bale` `gerbang`, tingkat 0..3: `lv(id)`, `ongkos(id) -> {barang: n, "stone": n}`, `bangun(id)`, `manfaat(id, lv) -> String`. dapur: pulih dan Qi lebih cepat saat semedi di embun; kebun: bahan herbal harian; bale: jumlah murid dan mutu tugas; gerbang: kekuatan bertahan. `Bus.bangunan_berubah` sesudah berubah.
- Murid pulau `fangyu`, `qiaoqiao`: `murid() -> Array[{id, nama, tugas, sisa, akrab}]`, `suruh(id, tugas)`, tugas `kebun` `ronda` `antar` (1 sampai 2 hari, hasil kecil), `ambil(id)`.
- Karavan pulau: `rute() -> Array`, `kirim(rute, barang, n)`, tiba 1 sampai 2 hari; untung di bawah lapak sendiri.
- Sekutu: `hubungan(id) -> int` 0..100 untuk `lentera` `kabut` `pasir` `puncak`; naik dari misi, kisah sampingan, hadiah (`hadiah(id, barang)`), pesanan; `sekutu(id)` bila >= 50.
- Bertahan: `kekuatan() -> int` (gerbang, murid, sekutu), dipakai medan perang pulau. `catat_bertahan(menang: bool)`. Kalah tidak membuat buntu: rusak ringan, boleh diulang.
- Menyamar di pulau: `samar_pulau(on)`; hitungan `rintis:menyamar`.
- `hitung("rintis:<apa>")` untuk `dapur kebun bale gerbang` (tingkat), `laku pesanan tugas bertahan menyamar karavan sekutu nadi`. Hitungan tidak pernah turun, jadi misi tidak bisa buntu atau terlanjur terlewat.
- `terap("warisan", true)`: sekali saja, mengubah hasil pulau jadi modal awal sekte benua: murid pulau menjadi murid sungguhan, sebagian bahan, nama dagang, sahabat. Nilainya kecil (tidak menggeser ekonomi bab 9 sampai 10), dan simpanan lama yang sudah melewati `penyapu` tidak menerimanya dua kali.
Pasar dan lapak: `lentera`, `kabut`, `pasir` menjadi kota pulau tingkat 1 (`Wil.PULAU`), hanya barang yang memang ada di pulau. Harga pulau dan benua tidak boleh memberi untung bolak-balik (`test_curang`). `Sekte.aktif()` tetap berarti benua terbuka; pakai `Sekte.dagang()` untuk pasar, lapak, dan pesanan. Sebelum benua terbuka hanya modul pasar, lapak, rintis yang berjalan harian.

## 6. Peta
Enam wilayah dibangun ulang dengan id sama, 256x256, benih menghasilkan peta yang sama di tiap mesin. Dipakai alat `situs.gd` dan `ramai.gd`: jalan tersambung tanpa buntu, warga berjadwal, sudut rahasia, tanda jelas. Lentera, kabut, pasir punya kota sungguhan dengan pasar (`World.tempat["pasar"]`) dan papan pesanan (`World.tempat["papan"]`). Semua kunci `World.tempat` dan titik NPC lama tetap ada. Baru: embun `pantai_timur`, `rintis_dapur` `rintis_kebun` `rintis_bale` `rintis_gerbang` (petak tengah-bawah tapak 5x4 yang datar dan kosong), `dermaga_timur`; langit `tepi_timur`; pasir `kemah_void`. Waktu membangun peta tidak lebih lambat dari sekarang.
Gambar bangunan pulau: `rintis_<id>_<lv>.png` lv 0..3 (0 = rusak), gaya dan skala bangunan embun yang ada, kedua gaya grafik.
**Storm Wall**: tampak di tepi timur embun dan dari langit, tebalnya `Sekte.rintis.badai()`; kilat jauh, tanpa beban berarti bagi laptop dan HP.
**Peta dunia**: `peta_dunia.png` digambar ulang 480x270: enam pulau di barat, pesisir benua di timur, di antaranya badai. Lapisan badai terpisah `peta_badai.png` 480x270 transparan, dipudarkan menurut `badai()`.

## 7. Batas teknis
- Simpanan lama wajib bisa dimuat. Pemain yang sudah lewat suatu misi baru dianggap sudah menyelesaikannya; hitungan rintis untuk mereka diisi wajar saat memuat. Tidak ada kemajuan yang mundur.
- Setiap misi harus bisa diselesaikan hanya dengan yang sudah diajarkan. Tiap fitur baru dikenalkan oleh satu tokoh, satu kalimat ajakan, satu petunjuk layar.
- Panjang: bab 1 sampai 9 tidak boleh terasa bertele-tele. Misi baru singkat (2 sampai 6 menit) dan mengganti kegiatan berburu yang berulang; sasaran buruan lama boleh dikurangi.
- PC dan Android (`Bus.sentuh`, teks tombol lewat `Bus.isi_tombol`), kedua gaya grafik.
