# Pohon Jurus dan Senjata: "Dao Tree" (v4.0)

Aturan kerja: REMAKE.md, RANCANGAN.md bagian 1 dan 4, KONTRAK.md. Tujuan pemilik game: pohon jurus sangat luas (ratusan simpul dan percabangan), ratusan efek berbeda, banyak senjata dengan kelebihan dan kekurangan, dan **semuanya terpakai dari menit pertama sampai tamat**.

## 1. Bentuk pohon
18 cabang melingkar dari satu simpul awal `inti` di tengah:
- 5 unsur: `api` `es` `petir` `angin` `tanah`, masing-masing 56 simpul
- 8 senjata: `pedang` (jian) `golok` (dao) `tombak` (qiang) `palu` `kipas` `busur` `belati` (sepasang) `kecapi` (guqin), masing-masing 28 simpul
- 5 laku: `tubuh` `langkah` `qi` `sukma` (racun, kutuk, roh) `ikatan` (murid, pendamping, sekutu), masing-masing 28 simpul
- `gabungan`: 36 simpul perpaduan antar cabang, terbuka bila dua cabangnya cukup dalam
Total sekurangnya 680 simpul. Jenis simpul: `kecil` (1 poin, bisa bertingkat sampai 3), `besar` (1 poin, mengubah cara main), `jurus` (1 poin, membuka jurus aktif baru), `dao` (3 poin, sangat kuat tetapi ada bayarannya). Persimpangan `pilih`: simpul dengan kunci `grup` sama saling meniadakan.

Berkas data `game/logic/jurus/data/<cabang>.gd`:
```gdscript
const NAMA := "Vermilion Flame"      # nama cabang, Inggris manhua
const WARNA := Color("e2503c")
const SIMPUL := {
	"api_01": {"n": "Ember Root", "j": "kecil", "at": Vector2i(0, 1), "dari": ["inti"], "maks": 3, "e": [["api_daya", 0.04]], "t": "Jurus api 4% lebih kuat."},
	"api_12": {"n": "Ash Remembers", "j": "besar", "at": Vector2i(-2, 4), "dari": ["api_08", "api_09"], "e": [{"saat": "bunuh", "jika": ["target:terbakar"], "maka": ["ledak", {"daya": 0.8, "r": 34, "unsur": "api"}], "jeda": 0.3}], "t": "..."},
	"api_30": {"n": "...", "j": "dao", "at": Vector2i(0, 13), "dari": [...], "grup": "api_dao", "e": [...], "t": "..."},
}
```
`at` = (lajur -4..4, cincin 1..14); mesin memutar tiap cabang ke sektornya. `dari` = cukup SATU yang sudah dibuka. Simpul awal cabang `dari: ["inti"]`. `t` = kalimat Indonesia sehari-hari yang menyebut angkanya persis; nama Inggris/pinyin gaya manhua. Sekurangnya 70% simpul `besar` dalam satu cabang harus berbeda pemicu atau aksinya, bukan cuma beda angka. Tiap cabang unsur punya 3 jalan yang jelas beda cara mainnya (misal api: ledakan sekali besar, terbakar lama, api yang menyembuhkan), berujung 3 `dao` yang saling meniadakan, dan 3 `jurus` baru. Tiap cabang senjata punya 2 jalan, 2 `dao`, dan 2 `jurus` senjata. Tiap laku punya 2 jalan, 2 `dao`, 1 `jurus`.

## 2. Kosakata efek (mesin mendukung SEMUA ini; isi data hanya boleh memakai ini)
**Angka** `["kunci", nilai]`, dijumlahkan, pecahan = persen kecuali disebut:
`serang` `darah` `qi` `tahan` (potong luka) `laju` `krit` (peluang) `krit_daya` `pulih_darah` (per detik, bagian darah) `pulih_qi` `serap` (darah dari luka yang dibuat) `jeda` (kurangi jeda semua jurus) `ongkos` (kurangi Qi) `hindar_jeda` `hindar_jauh` `lari` `terbang_ongkos` `xp` `untung_jatuhan` `murid_daya` `pendamping_daya` `semedi`;
per unsur `<unsur>_daya` `<unsur>_jeda` `<unsur>_ongkos` `<unsur>_luas` `<unsur>_tahan`;
per senjata `<senjata>_daya` `<senjata>_laju` `<senjata>_jangkau`;
status `<status>_lama` `<status>_daya`; lawan khusus `ke_bos` `ke_banyak` (>=4 di dekat) `ke_sendiri` `ke_penuh` (darah >80%) `ke_sekarat` (<25%) `dari_belakang`.
**Bentuk jurus** `["bentuk", "<jurus>", {kunci: nilai}]`, ditambahkan ke jurus itu: `jumlah` (peluru tambahan) `tembus` `pantul` `pecah` `kejar` (0/1) `luas` `lama` `ulang` (rapal ganda sekian detik kemudian) `jejak` (unsur medan yang ditinggal) `tarik` `dorong` `isi` (muatan jurus) `status` (tambahan status) `ubah` (ganti unsur).
**Pemicu** `{"saat", "jika": [..], "maka": [aksi, {..}], "peluang": 1.0, "jeda": detik}`:
- `saat`: `kena` `krit` `bunuh` `tebas3` (pukulan penutup) `rapal` `rapal:<jurus>` `hindar` `hindar_tepat` (nyaris kena) `luka` `sekarat` (darah turun di bawah 30%) `status:<status>` (musuh baru terkena) `pecah_beku` `tangkis` `detik` (tiap `jeda` detik saat bertarung) `mulai` (awal pertarungan) `bos_mulai` `semedi_usai` `murid_tumbang` `naik_tahap` `pil`
- `jika` (semua harus benar): `target:<status>` `target:bos` `target:basah` `target:sekarat` `aku:sekarat` `aku:penuh` `aku:terbang` `aku:diam` `aku:basah` `unsur:<unsur>` `senjata:<senjata>` `jurus:<jurus>` `hujan` `malam` `siang` `badai` `di_air` `dekat:<n>` (musuh dekat >= n) `sendiri` (tanpa pendamping) `tumpuk:<nama>:<n>` `qi_atas:<bagian>` `beruntun:<n>`
- `maka`: `ledak{daya,r,unsur}` `peluru{jenis,jumlah,daya,kejar}` `petir{daya,r,loncat}` `medan{unsur,r,lama,daya}` `status{nama,lama}` `sebar{status,r}` `pulih{darah|qi}` `perisai{bagian,lama}` `tumpuk{nama,maks,lama}` (menaikkan penghitung) `habiskan{nama,maka}` `kuat{kunci,nilai,lama}` (angka sementara) `kebal{lama}` `kurangi_jeda{jurus|"semua",detik}` `rapal{jurus,daya}` (gratis) `tarik{r,daya}` `dorong{r,daya}` `bayangan{jumlah,lama,daya}` `panggil{jenis,lama,daya}` (roh serigala, naga kecil, pedang terbang, boneka batu, burung api) `teleport{ke:"target"|"belakang"}` `lompat_waktu{r,lama}` (musuh melambat) `eksekusi{batas}` (bukan bos) `kutuk{nama,lama}` `tukar{darah,qi}` `pantulkan{bagian,lama}` `jatuhkan{uang}` `ulang_tebas{daya}`
**Status**: lama `terbakar` `beku` `pusing` `basah`; baru `racun` (bertumpuk) `luka` (berdarah, makin sakit bila bergerak) `rapuh` (luka diterima naik) `lamban` `takut` (lari) `tanda` (dipicu pukulan berikut) `bungkam` (tidak bisa jurus). Bos: durasi 40% dan kebal sesaat, aturan yang sudah ada.
**Bayaran** `dao`: angka negatif biasa, atau `["larang", "<jurus|senjata|terbang|pil>"]`.

## 3. Jurus aktif
Lima jurus lama tetap, tingkat 1 sampai 20 lewat Wen Yu, evolusi tetap. Baru: 15 jurus unsur (`<unsur>_a/_b/_c`), 16 jurus senjata (`<senjata>_a/_b`), 5 jurus laku (`<laku>_a`). Total 41. Lima petak jurus (1 sampai 5) kini bebas diisi: `GS.petak = [id x5]`, bawaan lima jurus lama. Jurus baru mengikuti tingkat jurus lama seunsur atau tingkat tempa. Data `game/logic/jurus/aktif.gd`: `AKTIF := {id: {n, t, unsur, senjata, qi, cd, daya, pola, p: {...}, ikon}}`. `pola`: `peluru` `kerucut` `lingkar` `garis` `terjang` `hujan` `medan` `perisai` `panggil` `sentakan` `pusaran` `rantai` `segel` `lagu` `tangkap` `bilah`. Tiap jurus punya rupa dan rasa sendiri, ukuran VFX sebaik jurus lama (vfx_v2/VFX.md).

## 4. Senjata
| id | nama | sifat | lemah |
|---|---|---|---|
| pedang | Jian | seimbang, pukulan penutup memantulkan peluru | tidak menonjol di apa pun |
| golok | Saber | keras, bikin luka berdarah | jangkauan pendek |
| tombak | Spear | jauh, menembus barisan | lemah bila dikerumuni |
| palu | War Hammer | bikin pusing, menghancurkan tameng dan batu | sangat lambat |
| kipas | Iron Fan | mendorong, membesarkan jurus angin dan api, menangkis | luka kecil |
| busur | Bow | dari jauh, makin ditahan makin sakit | menembak sambil jalan lebih lemah, rapuh dari dekat |
| belati | Twin Daggers | cepat, sakit dari belakang, racun | harus sangat dekat |
| kecapi | Guqin | gelombang nada mengejar, menguatkan pendamping dan murid | luka langsung kecil |
`game/logic/jurus/senjata.gd`: `SENJATA := {id: {n, sifat, lemah, combo: [[lama, saat_kena, pengali, jangkauan, terjang, bentuk], ...], angka: {...}}}`. Daya per detik terhadap satu sasaran diam dalam 15% satu sama lain; bedanya di cara. Barang: `ped1..5` tetap Jian; baru `gol1..5 tom1..5 pal1..5 kip1..5 bus1..5 bel1..5 kec1..5` dengan harga dan bahan setara `ped` setingkat. Tingkat tempa berlaku untuk semua senjata. Ganti senjata kapan saja dari Tas atau tombol cepat (dua senjata siaga). Musuh dan bos tertentu punya kebal/rentan yang memberi alasan berganti senjata, tidak pernah mustahil dikalahkan.

## 5. Poin dan keseimbangan
- `GS.poin_dao()` = jatah − terpakai. Jatah: 1 tiap tahap (84), 1 tiap bos besar (sekitar 14), 1 tiap akhir bab (20), Dao Fruit langka (12): kira-kira 130 untuk 680 simpul, jadi tiap pemain hanya bisa mengambil seperlima. Rujukan jatah dihitung ulang dari kemajuan, bukan disimpan, supaya simpanan lama langsung menerima semuanya dan tidak bisa digandakan.
- Atur ulang: gratis sampai bab 3, sesudah itu berbayar spirit stone sepadan tahap; tidak pernah menghapus tingkat jurus.
- Anggaran kekuatan: susunan yang bagus di tahap s menaikkan daya per detik dan ketahanan total kira-kira `1 + 0.9 * s/84` kali dibanding tanpa pohon; darah dan serangan musuh sesudah tahap 6 dinaikkan mengikuti separuhnya, sehingga pemain tanpa pohon masih bisa menang tetapi terasa berat. Batas keras: krit 60%, tahan 60%, jeda 45%, ongkos 50%, serap 12%, pulih_darah 2%/dtk, laju 40%. Rantai pemicu tidak boleh memicu dirinya sendiri; paling banyak 3 tingkat dan 12 aksi per bingkai.
- Tidak ada efek yang menambah uang, harga, atau barang yang bisa dijual berulang (`untung_jatuhan` maks 15%, `jatuhkan` maks sekali per musuh dan sekecil jatuhan biasa).

## 6. Hadir dari menit pertama sampai tamat (WAJIB, diuji `uji_hadir.gd`)
| Saat | Pohon dan senjata | Dunia dan sekte |
|---|---|---|
| 5 menit pertama (`pagi`, `napas`) | Tahap pertama memberi 1 poin; Ruan menyuruh membuka simpul pertama; Storm Wall terlihat | memperbaiki dapur di `atap_bocor` |
| Bab 1 | Boss Qian meminjamkan tiga senjata latihan untuk dicoba (`tempa`), pilihan pertama arah unsur (`jurus`), 9 poin | bangunan pulau |
| Bab 2 | busur dan kipas dijual di Lantern Harbor, petak jurus bebas diisi | lapak, pesanan |
| Bab 3 | tombak dan jian guru di Sword Tomb, simpul `jurus` pertama terjangkau, atur ulang gratis terakhir | murid |
| Bab 4 | simpul `pilih` pertama, dua senjata siaga | bertahan |
| Bab 5 | belati, cabang `sukma` dari Void Robes | karavan, menyamar |
| Bab 6 | kecapi Bai Xue, cabang `ikatan`, gabungan pertama | sekutu |
| Bab 7 sampai 8 | `dao` pertama; bos yang membaca susunanmu | perang bersama |
| Bab 9 sampai 12 | Dao Fruit di benua, guru cabang di tiap markas sekte, murid mewarisi satu cabang | sekte benua |
| Bab 13 sampai 16 | turnamen dengan lawan bersusunan pohon berbeda, gabungan tingkat tinggi | kerajaan, keluarga |
| Bab 17 sampai 20 | `dao` kedua, musuh dan bos memakai simpul yang sama, Yun Cang mencerminkan susunan pemain | perang, langit |
Tiap bab 1 sampai 20 harus: memberi sekurangnya 3 poin, membuka atau menyorot sekurangnya satu hal baru dari pohon/senjata, menyebutnya sekali dalam cerita atau obrolan, dan memakai sekurangnya dua fitur sekte/dagang/murid/bangunan. Tidak ada fitur yang diperkenalkan lalu dilupakan: tiap fitur dipakai lagi sekurangnya tiap tiga bab.

## 7. API
`GS.dao` (`game/logic/jurus/pohon.gd`, RefCounted, satu instans): `simpul() -> Dictionary` semua data, `punya(id) -> int` tingkat, `boleh(id) -> {ok, why}`, `buka(id) -> bool`, `lepas(id) -> bool` (hanya simpul ujung), `atur_ulang()`, `ongkos_ulang() -> int`, `poin() -> int`, `jatah() -> int`, `n(kunci) -> float` angka terjumlah dan dibatasi (termasuk sementara), `bentuk(jurus) -> Dictionary`, `picu(saat, konteks: Dictionary)` dipanggil tempur, `dilarang(x) -> bool`, `simpan()/muat(d)`, `saran() -> Array[id]` tiga saran simpul berikut, `susunan() -> Array` enam susunan siap pakai untuk pemain malas (`terapkan(nama)`; `jalan` memilih dao tujuan per cabang, dihitung dari kiri). Sinyal `Bus.dao_berubah`.
Pelaksana aksi: `game/actors/dao_aksi.gd` (node anak Combat, `lakukan(aksi, p, konteks)`), jurus aktif `game/actors/jurus_aksi.gd` (`rapal(id, dari, ke, daya, own)`), serangan senjata `game/actors/senjata_aksi.gd` (`tebas(jenis, langkah, dari, arah, daya)`).
Konteks: `{target, at, unsur, daya, jurus, senjata, krit, tingkat}`.
Panel `pohon` (`game/ui/pohon.gd`), tombol `Y` atau dari Tas dan HUD, bekerja dengan tetikus, papan tik, dan sentuh (cubit memperbesar).
