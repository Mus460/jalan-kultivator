# Kitab Cerita: Jalan Kultivator

Acuan untuk dunia, tokoh, nada, alur, dan format data cerita. Arah remake bab 1 sampai 9 ada di REMAKE.md; bila berbeda, REMAKE.md yang benar. Babak dua: RANCANGAN.md bagian 6 dan 7. Teks misi utama ada di `game/logic/cerita/bab*.gd`; tokoh, musuh, dan kisah sampingan tiap peta ada di `game/logic/peta/<peta>.gd`.

## Nada
Cara bicara tiap tokoh dan aturan bahasanya: GAYA_DIALOG.md.
Hangat, jenaka, lalu tiba-tiba menusuk. Kalimat pendek. Tokoh bicara lewat hal kecil (teh, bangku basah, kuah kurang garam), bukan pidato. Humor datang dari watak, bukan dari lelucon tempelan. Sedih tidak pernah dijelaskan dua kali. Hindari: "Aku merasa sedih karena...", kata sifat bertumpuk, istilah Inggris, tanda pisah panjang. Semua tokoh memanggil pemain "kamu"; pemain tidak bernama dan tidak berjenis kelamin (jangan pernah memakai "Young Miss/Tuan/kakak laki-laki"). Romansa: dewasa saling menghormati, malu-malu, lucu, tanpa isi seksual; semua tokoh romansa berumur 24 tahun ke atas, dan semua tokoh yang ikut bertarung atau bekerja 18 tahun ke atas.

## Dunia
**Nine Veins Isles.** Sembilan urat Qi (nadi) mengikat langit pada bumi. Heavenly Tribulation adalah denyutnya: langit mengetuk, bumi menjawab, seseorang naik. Tiga puluh tahun lalu denyut itu mulai cacat. Petir jatuh terlalu keras atau salah alamat; siluman yang mencoba naik patah di tengah jalan; laut naik; gurun melebar.

**Storm Wall dan benua.** Di timur pulau berdiri dinding badai yang menutup laut sejak empat ratus tahun lalu. Badai itu makan nadi yang sakit, jadi tiap nadi yang pulih (`karam`, `ambar`, `naga`, `cacing`, `permaisuri`, `arga`) membuatnya menipis (`Sekte.rintis.badai()`). Dari Bab 1 benua sudah terasa lewat yang lolos: peti berisi bibit dan daftar mangkuk, burung surat, perompak berpanji matahari, kapal pengungsi, lalu satu titik api yang terlihat dari langit. Titik api itu lentera Old Gu; peti dan daftar itu juga kirimannya. Kenapa badai itu ada baru terjawab di babak dua.

**Sebabnya.** Su Moli, adik Madam Su, mati dalam kesengsaraannya. Kekasihnya **Mo Chen**, murid pertama Elder Ruan dan kakak seperguruan Master Shen, menolak melepasnya. Ia merobek langit dan menahan jiwa Su Moli di celah itu, **Heaven's Scar**. Luka itu haus: ia meminum nadi bumi satu demi satu supaya tidak menutup. Mo Chen memotong jangkar tiap nadi untuk memberinya makan.

**Void Robes** (kultivator berjubah hitam) adalah orang-orang yang kehilangan seseorang dan dijanjikan Mo Chen akan bertemu lagi. Mereka bukan penjahat; mereka orang berduka yang tidak pernah pulang dari pemakaman.

**Tema:** mencintai seseorang berarti sanggup melepasnya, dan tetap memilih mencintai walau tahu itu. Ruan gagal melepas rasa bersalahnya, Shen membiarkan Xiaohu mendaki sendirian, Mo Chen tidak mau melepas Su Moli. Pemain mengulang pertanyaan yang sama dengan orang yang dipilihnya.

## Peta
| id | Nama | Wajah | Nadi |
|---|---|---|---|
| embun | Morning Dew Isle | pulau hujan, sekte di tengah, rumah | dijaga Xiaohu/Shen |
| lentera | Thousand Lantern Harbor | muara dan kanal, kota pelabuhan, rumah panggung, ribuan lentera, malam pasar | tercemar, arwah pelaut tidak bisa pulang |
| kabut | Misty Valley | bambu raksasa, kabut, teras batu, kuil pedang | diserahkan diam-diam oleh gurunya sendiri |
| pasir | Dragonbone Desert | bekas laut, tulang naga raksasa, oasis, kota terkubur | dipotong paling awal, sudah mati |
| puncak | Nine Snows Peak | gletser, danau beku, istana es | dibekukan 300 tahun lalu supaya selamat |
| langit | Fallen Sky City | pulau-pulau batu di atas laut awan, pilar patah, langit robek | tempat semua nadi berujung |

| Nine Provinces | benua di balik Storm Wall | 63 daerah (9 x 7), sembilan provinsi, id `w<lajur><baris>` | RANCANGAN.md |

Perjalanan memakai **Cloud Boat**, perahu nelayan Boss Qian yang ditemukan di atas pohon dan ternyata lebih suka di udara.

## Tokoh
- **Elder Ruan** (71): penjaga sekte, penakut yang berani belakangan. Berutang teh. Menyimpan rahasia Mo Chen. **Gugur di Bab 7** di bangku berandanya sesudah menahan gerbang.
- **Madam Su** (58): alkemis tajam lidah. Kakak Su Moli. Dialah yang meracik pil yang gagal. Surat Shen untuknya datang terlambat.
- **Boss Qian** (45): pedagang, pandai besi, pemilik perahu. Humor dan harga miring.
- **Wen Yu** (22): juru kitab, penakut, menulis segalanya. Akhirnya jadi kepala sekte.
- **Master Shen**: menahan naga dengan golden core-nya; jiwanya bebas di Bab 4.
- **Hong Ling** (25, romansa): penari lentera di Lantern Harbor. Jenaka, menggoda, pandai berbohong, tidak pernah menjawab lurus. Adiknya, Ah Deng (9), hilang saat banjir. Ia mata-mata Void Robes. Mencuri liontin di Bab 4, berbalik di Bab 5. Suka: Clear Jade Lotus, manisan. Warna: merah bata dan emas.
- **Lin Feng** (27, romansa): pedang pertama Moon Sword Sect. Kaku, jujur, leluconnya buruk dan ia tahu. Patuh pada guru yang ternyata menjual nadi. Suka: Spirit Iron Ore (untuk diasah, bukan ditempa), teh pahit. Warna: biru malam dan perak.
- **Bai Xue** (24 menurut tubuhnya, 324 menurut langit, romansa): penjaga nadi salju, tidur dalam es. Berbicara lewat **Dew Mirror** sejak Bab 2 sebelum bertemu di Bab 6. Harfiah, ingin tahu, kagum pada hal sepele (kancing, sup). Bila nadi pulih sepenuhnya, ia bisa ikut mencair. Suka: Ember Flower, benda hangat. Warna: putih, biru es, pita merah.
- **Captain Meng** (60): syahbandar Lantern Harbor, kaki kayu, tahu semua gosip.
- **Uncle Lu** (50): penjual mi malam, bekas Void Robes.
- **Master Yun** (66): ketua Moon Sword Sect. Menyerahkan nadi demi anaknya yang mati.
- **Ah Qing** (17): murid Moon Sword, adik seperguruan Lin Feng, bermulut besar.
- **Lady Hu**: rubah ekor sembilan, penjaga jangkar kabut, pernah melihat Mo Chen dan Su Moli muda.
- **Duan Yan** (34): kepala kafilah gurun, penggali kota terkubur. Kering seperti pasirnya.
- **Old Man Zhong** (80): tukang air oasis, mengaku ingat saat gurun ini laut.
- **Frozen Empress**: kakak Bai Xue, Bai Shuang. Membekukan nadi dan dirinya; ingatannya tinggal perintah "jangan biarkan mencair".
- **Lord Snow**: orang-orangan salju yang diberi nyawa Bai Xue saat kecil. Pelayan istana, sopan sekali.
- **Su Moli**: gema di kota langit. Muncul sebagai kelopak putih dan suara. Ia sudah lama minta dilepaskan.
- **Bao Shan** (38, `baoshan`): juru hitung Ledger Consortium dari benua, terdampar di Lantern Harbor sebelas tahun. Menghitung segalanya supaya tidak perlu bilang rindu rumah. Mengajari pemain berjualan. Sejak Bab 9 bekerja lagi di Ledger City.
- **Fang Yu** (21, `fangyu`): anak nelayan Lantern Harbor, periang, takut laut dalam, jago simpul. Murid Morning Dew sejak Bab 3, ikut ke Cloudrest.
- **Qiao Qiao** (20, `qiaoqiao`): pemahat bambu Misty Valley. Pendiam, jujur sampai menyakitkan. Bonekanya selalu terlalu mirip. Murid Morning Dew sejak Bab 3, ikut ke Cloudrest.
- **Granny Wei** (70, `wei`): pembuat garam, pemimpin tiga puluh pengungsi dari pesisir benua. Tidak mau dikasihani. Datang di Bab 7, pulang ke Nine Veins Port di Bab 9 bersama dua puluh dua orang.
- **Mo Chen** (61, tampak 30): tenang, lelah, tidak pernah berteriak. Menyeduh teh untuk dua orang setiap pagi selama tiga puluh tahun.

## Alur
Pemain sudah punya sekte kecil yang harus dirawat sejak Bab 1; tiap bab membuka satu lapis (bangun, dagang, murid, bertahan, menyamar, karavan, sekutu) lewat satu tokoh, satu ajakan, satu petunjuk layar. Id bercetak tebal adalah misi baru remake.
1. **Bab 1, Lima Orang di Pulau Hujan** (embun): murid baru di sekte berisi lima orang; menambal dapur (**atap_bocor**); laut naik karena naga Ancient Tide; peti dari balik badai (**peti_timur**); ternyata naga itu Xiaohu, ikan peliharaan Shen.
2. **Bab 2, Kota yang Tidak Memadamkan Lentera** (lentera): Hong Ling; Bao Shan dan lapak pertama (**juru_hitung**, **tikar_pertama**); arwah pelaut; festival lentera (kencan pertama); Dew Mirror dan suara Bai Xue; Drowned Captain; burung surat dari benua.
3. **Bab 3, Pedang yang Tidak Bertanya** (kabut): Lin Feng; Fang Yu dan Qiao Qiao jadi murid (**dua_pelamar**, **tugas_pertama**); Sword Tomb; Master Yun; Lady Hu menceritakan Mo Chen dan Su Moli.
4. **Bab 4, Pulang Lewat Hujan** (embun): gerbang ditambal (**pagar**); bara, salju, surat Shen; Hong Ling mencuri liontin; perompak berpanji matahari (**obor_di_pantai**); naga; perpisahan dengan Shen; Mo Chen mengambil golden core-nya.
5. **Bab 5, Laut yang Lupa Dirinya** (pasir): gurun adalah laut yang nadinya dipotong; menyusup ke perkemahan Void Robes (**topeng_pasir**); Hong Ling ditemukan sekarat; memaafkan atau tidak; karavan garam (**jalur_garam**); Spirit Severing.
6. **Bab 6, Tiga Ratus Tahun Terlambat Bangun** (puncak): bertemu Bai Xue; mengajak para ketua pulau bersekutu (**surat_tiga_ketua**); Frozen Empress; malam di danau; memilih hati (Janji).
7. **Bab 7, Bangku yang Masih Basah** (embun): Granny Wei lolos dari badai (**kapal_dari_timur**); Void Robes menyerbu, murid dan sekutu ikut bertahan; Ruan gugur; Wen Yu jadi ketua.
8. **Bab 8, Langit yang Dijahit** (langit): gema Su Moli; satu titik api di timur (**titik_api**); Mo Chen; membiarkan mereka berpamitan atau mengakhirinya; badai menipis; pagi lagi.
Pohon jurus dan senjata ikut dalam cerita, satu hal baru tiap bab (JURUS.md bagian 6; diperiksa `uji_hadir.gd`). Dua belas Dao Fruit diberikan lewat `"set": "buah_dao_<n>"` di adegan `done`: `peti_timur`, `naga`, `cacing`, `teh`, `atap_pertama`, `jual_pil`, `bajak_lonceng`, `final`, `emas_dan_beras`, `bangku_ketujuh`, `sembilan_nadi`, `pilar_pilar`.
9. **Bab 9, Tanah yang Takut Hujan**: halaman kosong Wen Yu ternyata peta; memilih isi palka (**muat_perahu**); menyeberang; Old Gu dan daftar mangkuknya; hasil pulau ikut jadi modal (efek `warisan`); atap pertama. Bab 9 sampai 20: RANCANGAN.md bagian 7.

## Format data
**Misi** (`QUESTS` di bab*.gd): `id, title, desc, type, what, goal, npc, reward, say, done` seperti di `data.gd`, ditambah
`peta` (tempat mengerjakan, bawaan "embun"), `lapor` (peta tempat npc pelapor, bawaan sama dengan `peta`), `serbu: true` (buruan muncul di mana saja).
`type`: talk | stage | collect | kill | sword | learn | sekte (`what` = kunci `Sekte.hitung`, di pulau `rintis:<apa>`) | go (tiba di peta `what`) | tempat (sampai di `World.tempat[what]`). `npc: ""` = selesai sendiri begitu syaratnya terpenuhi, adegan `done` langsung diputar.
`say` boleh kosong; NPC yang tidak disebut memakai `obrol` miliknya: `[[syarat, [baris]], ...]`, yang terakhir terpenuhi dipakai.

**Baris adegan** (unsur `done`, `say`, `tawar`, `obrol`, `isi`):
- `"teks"`: diucapkan NPC yang sedang diajak bicara.
- `{"w": "laras", "t": "...", "r": "senyum"}`: penutur lain. `w: "kau"` = pemain, `w: ""` = narasi. `r` (opsional) raut wajah: biasa | senyum | sedih | marah | kaget.
- `{"pilih": [{"t": "jawaban", ...efek, "isi": [baris balasan]}, ...]}`: pilihan pemain (2 sampai 4). Bisa ditambah `"jika"` per pilihan.
- `{"jika": "syarat", "isi": [...], "lain": [...]}`: percabangan.
- `{"gambar": "cg_nama"}` menampilkan gambar satu layar sampai `{"gambar": ""}`. `{"musik": "romansa"|"duka"|""}`. `{"efek": "guncang"|"kilat"|"gelap"}`.
- Efek (di baris sendiri atau di pilihan): `"set": "bendera"`, `"hati": {"laras": 1}`, `"beri": {"p_heal": 2}`, `"pasangan": "bayu"`, `"teman": "laras"`.

**Syarat**: `bendera`, `!bendera`, `hati:laras:6`, `pasangan:laras`, `pasangan` (siapa saja), `misi:id` (misi itu sudah dimulai), `sesudah:id` (sudah selesai), `sebelum:id` (belum selesai), `teman:laras`, `peta:lentera`, `sekte:<hitungan>:<n>`, `dao:<cabang>` (cabang bukan senjata yang paling banyak diberi poin), `senjata:<jenis>` (yang sedang dipegang), digabung dengan ` & ` dan ` | `. Bab 10 ke atas memakai `sekte:tokoh:fangyu:1` untuk semua yang mengandaikan hasil pulau: simpanan lama tidak punya murid itu, jadi tidak melihat baris yang tidak pernah mereka alami.

**Kisah sampingan** (`SIDE` di peta/*.gd): `id: {title, desc, type (talk|collect|kill|tempat), what, goal, dari (npc pemberi), npc (pelapor, bawaan dari), peta, buka (syarat), tawar: [baris], say: [baris saat berjalan], done: [baris], reward, hati}`.

**NPC**: `{name, title, art, role, ada: {peta: syarat}, obrol, suka: {item: hati}}`. `role`: cerita | racik | toko | jurus.
