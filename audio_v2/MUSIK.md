# Musik v2: Jalan Kultivator

**Sejak v2.5.0 lagu latar memakai unduhan CC BY 4.0 (`tools/pasang_lagu.py`).** Catatan ini untuk lagu buatan sendiri, yang masih bisa dipasang kembali.

Dengarkan semuanya di `audio_v2/dengar.html`. Buat ulang: `cd audio_v2/src && nice -n 15 python music_songs.py [nama...]`, ukur: `python music_check.py [folder_png]`.

## Motif "Embun"
1 = D. Notasi: `nada/ketuk`, `'` oktaf atas, `,` oktaf bawah.

**3/.5 6/.5 5/1 2'/1.5 1'/.5 | 6** (F# B A E' D' | B)

Dua lompatan naik seperti tetes, lalu satu aliran turun. Nada akhirnya 6: terasa hangat di atas akor A atau D (siang), dan terasa pulang di B minor (tarung). Satu motif melayani dua suasana tanpa ganti nada.

### Kandidat
| Kandidat | Notasi angka | Jangkauan | Lompat (≥4 st) | Lompat lalu balik arah | Naik-lalu-turun | Irama khas | Mendarat di D & Bm | Segar | Jumlah |
|---|---|---|---|---|---|---|---|---|---|
| K1 Embun | 3/.5 6/.5 5/1 2'/1.5 1'/.5 ¦ 6/4 | 10 st → 2 | 2 → 2 | 2 | 2 | 2 | 2 | 3 | **15** |
| K2 Rindu | 5/1 3'/1 2'/.5 1'/1.5 ¦ 6/4 | 9 st → 2 | 1 → 1 | 2 | 2 | 2 | 2 | 0 | **11** |
| K3 Tangga | 6/.5 1'/.5 2'/1 3'/1 5'/1 ¦ 3'/4 | 10 st → 2 | 0 → 0 | 0 | 2 | 1 | 2 | 1 | **8** |
| K4 Turun | 1'/1 6/1 5/1 3/1 ¦ 5/4 | 8 st → 2 | 0 → 0 | 0 | 0 | 0 | 1 | 1 | **4** |
| K5 Lompat | 6/.5 3'/1 2'/.5 6/1 1'/1 ¦ 5/4 | 9 st → 2 | 3 → 2 | 0 | 2 | 1 | 1 | 2 | **10** |
| K6 Desa | 3/.5 5/.5 6/1 5/1 3/1 ¦ 2/4 | 7 st → 2 | 0 → 0 | 0 | 2 | 1 | 1 | 0 | **6** |
| K7 Angin | 5/.5 2'/1 1'/.5 3'/2 ¦ 2'/2 6/2 | 9 st → 2 | 3 → 2 | 0 | 2 | 2 | 2 | 2 | **12** |

Kolom selain "Segar" dihitung oleh `music_motif.py`. "Segar" adalah penilaian saya dari lagu yang saya kenali, bukan pencarian di basis data melodi. K2 gugur karena pembukanya terlalu mirip lagu rakyat Barat yang terkenal, K6 karena mirip lagu rakyat Tiongkok.

## Lagu
Semua memakai kumpulan nada yang sama (D gong = B yu), jadi persilangan antar lagu tidak menimbulkan kunci yang bertabrakan.

| Lagu | Tempo | Bentuk (8 birama per huruf) | Wajah motif |
|---|---|---|---|
| music_title | 72 | A A' B A'' C | Guzheng, lalu dizi, lalu tutti dengan kontra-melodi erhu |
| music_day | 80 | A A' B A'' C | Guzheng dan dizi, drum lembut berayun tipis, piano listrik |
| music_night | 60 | A B A' C | Xiao berjarak, petikan dalam, tanpa drum |
| music_battle | 160 | A A' B A' C A B A' | Pipa, dizi, erhu; motif muat dalam satu birama cepat |
| music_boss | 120 | A A' B A' C A' | Terompet rendah dan koor, motif dua kali lebih lambat; akor C (bII) memberi ancaman |
| music_meditate | 48 | potongan motif | 1 birama = 1 napas 5 detik, sama dengan `meditate_loop` di TIMING.md |

Akor A: Gmaj9, A, F#m11, Bm7, G, A, lalu Bm-Asus (menggantung) atau Em-D (pulang). Pola IV-V-iii-vi ini lazim di pop Asia sekarang; warnanya cerah tetapi ada rindunya. Bagian B mulai dari Bm dengan nada panjang dan puncak di birama 6.

## Memasang ke game
1. Salin `audio_v2/music/*.wav` ke `game/audio/`. Empat nama lama tetap sama: day, night, battle, boss.
2. Tambahkan `title` dan `meditate` ke `MUSIC_DB`. Di `_mood()`, layar judul sekarang memakai `night`; ganti ke `title`. `test_suara.gd` baris 55 ikut diubah. Untuk meditasi, pakai `h.meditating` sesudah pemeriksaan bos dan tarung.
3. Berkas baru sekitar 17-18 LUFS. `MUSIC_DB` lama (-6 sampai -8) disetel untuk versi 1, jadi setel ulang dengan telinga. Titik awal: day -8, night -9, title -6, meditate -9, battle -7, boss -6.
4. Agar ketukan menyambung, mulai tarung dari posisi lagu jelajah. Birama jelajah 3 dtk = dua birama tarung. Di `_fade_music`, saat menyalakan battle: `p.play(fmod(_mus_p.day.get_playback_position(), 3.0))`. Kembali ke jelajah dengan cara sebaliknya.
5. Pilihan: `music_battle_drums` sudah pada kenyaringan yang sama seperti di dalam lagu tarung. Lapiskan di atas `music_day` saat musuh dekat tetapi belum menyerang, dengan sambungan posisi yang sama. Jangan diputar bersama `music_battle`, karena drumnya sudah ada di sana.
6. Stinger tidak berulang; turunkan musik latar 8-10 dB selama diputar. `stinger_breakthrough_major` menggantikan atau melengkapi efek `breakthrough`, jangan keduanya penuh bersamaan.
7. Memori: PCM 16-bit seluruhnya sekitar 149 MB. Diuji di Godot 4.8: `AudioStreamWAV.load_from_file(p, {"compress/mode": 2})` (QOA) menjadi seperlima, tetapi memuatnya sekitar 0,5 dtk per menit musik. Kalau berkas diimpor editor, pilih QOA di sana supaya biaya itu tidak muncul saat game dibuka.

## Hasil ukur
| Berkas | Detik | LUFS | Puncak sejati dBFS | Korelasi | <80 / 80-250 / 250-1k / 1-4k / 4-10k / >10k Hz (dB relatif) | Sambungan atau ujung |
|---|---|---|---|---|---|---|
| music_battle | 96.00 | -16.5 | -2.59 | 0.85 | -6.0 / -7.0 / -3.7 / -9.4 / -21.3 / -31.7 | loncat 0.15 (<1), beda rms 0.9 dB (terbesar di dalam lagu 11.8) ok |
| music_battle_drums | 96.00 | -22.2 | -6.28 | 0.99 | -2.0 / -5.1 / -17.3 / -16.9 / -18.2 / -27.7 | loncat 0.03 (<1), beda rms 2.0 dB (terbesar di dalam lagu 11.3) ok |
| music_boss | 96.00 | -16.5 | -3.16 | 0.80 | -6.6 / -5.6 / -3.6 / -12.1 / -26.9 / -35.6 | loncat 0.23 (<1), beda rms 2.4 dB (terbesar di dalam lagu 8.9) ok |
| music_day | 120.00 | -17.0 | -2.49 | 0.64 | -12.8 / -7.1 / -2.1 / -8.6 / -23.1 / -30.6 | loncat 0.17 (<1), beda rms 4.3 dB (terbesar di dalam lagu 11.5) ok |
| music_meditate | 120.00 | -18.0 | -6.28 | 0.24 | -17.7 / -9.8 / -0.7 / -16.9 / -42.9 / -66.2 | loncat 0.06 (<1), beda rms 7.6 dB (terbesar di dalam lagu 8.0) ok |
| music_night | 128.00 | -17.5 | -5.51 | 0.27 | -19.0 / -8.1 / -1.1 / -12.8 / -37.7 / -60.8 | loncat 0.07 (<1), beda rms 5.4 dB (terbesar di dalam lagu 9.4) ok |
| music_title | 133.33 | -17.0 | -3.78 | 0.44 | -15.4 / -9.1 / -1.7 / -7.8 / -26.7 / -39.3 | loncat 0.18 (<1), beda rms 8.6 dB (terbesar di dalam lagu 11.6) ok |
| stinger_breakthrough_major | 9.69 | -16.5 | -4.00 | 0.48 | -10.5 / -8.0 / -2.1 / -8.8 / -29.4 / -44.3 | awal/akhir 0.0000/0.0000 ok |
| stinger_defeat | 12.41 | -18.0 | -7.73 | 0.14 | -19.2 / -3.4 / -2.8 / -18.9 / -41.1 / -63.5 | awal/akhir 0.0000/0.0000 ok |
| stinger_ending | 62.15 | -17.0 | -4.15 | 0.54 | -14.9 / -9.3 / -1.8 / -7.4 / -27.9 / -40.1 | awal/akhir 0.0000/0.0000 ok |
| stinger_victory | 6.37 | -16.4 | -4.58 | 0.54 | -10.9 / -6.6 / -3.2 / -6.5 / -25.8 / -38.5 | awal/akhir 0.0000/0.0000 ok |

- LUFS dihitung sendiri menurut BS.1770 dengan koefisien 48 kHz pada 44,1 kHz (selisih kecil). `music_battle_drums` memang lebih pelan karena hanya satu lapis.
- "Loncat" = lompatan sampel di sambungan dibagi persentil 99,9 lagu; di bawah 1 berarti tidak ada klik. Gema dan filter dihitung melingkar, jadi ekor akhir masuk ke awal.
- Tabrakan setengah nada (jarak 1 dan 13 semitone, jalur yang tercatat: melodi, kontra-melodi, alas, iringan, bas) selama minimal setengah ketuk: 0 di semua lagu, kecuali 2 di tarung (nada lewat pipa 0,19 dtk). Melodi berada di F#3 sampai A5, tidak ada nada utama di atas A5.
- Petikan sumbang paling besar 0,3 sen (diukur pada empat nada per alat).

## Yang harus dinilai telinga
Saya tidak bisa mendengar. Angka di atas tidak menjawab hal berikut:
1. Apakah motifnya menempel setelah dua atau tiga kali dengar, dan enak disenandungkan.
2. Apakah dizi dan erhu terdengar seperti alat tiup dan gesek atau masih seperti synthesizer. Ini bagian yang paling mungkin kurang.
3. Imbangan melodi, alas, dan drum, terutama di speaker laptop.
4. Apakah tekukan guzheng terlalu sering, dan apakah drum tarung cukup bertenaga di bawah efek pedang.
5. Rasa lelah setelah 15-20 menit bermain.

Semua kenyaringan jalur ada di pemanggilan `render({...})` tiap lagu di `music_songs.py`, dalam LU relatif terhadap melodi.

## Ringkasan riset
- **Motif.** Studi tentang lagu yang menempel di kepala menemukan kontur umum (naik lalu turun), lompatan yang tidak biasa, dan tempo agak cepat ([ScienceDaily](https://sciencedaily.com/releases/2016/11/161103122229.htm)). Datanya lagu pop, bukan musik game, jadi saya pakai sebagai petunjuk. Diterapkan: kontur naik-turun dengan dua lompatan yang langsung dibalas arah sebaliknya.
- **Leitmotif.** Potongan pendek yang kembali dengan wajah berbeda mengikat musik ke cerita ([Film Stories](https://filmstories.co.uk/features/making-an-earworm-the-hidden-magic-of-video-game-music/)).
- **Lelah mendengar.** Anjurannya: hitung berapa kali loop terulang di satu adegan, beri keheningan, dan sesekali hilangkan melodi ([Rethinking the audio loop](https://gamedeveloper.com/audio/rethinking-the-audio-loop-in-games)). Diterapkan: loop 96-133 detik, bagian C yang renggang, dan jeda hening di `sfx.gd` tetap dipakai.
- **Musik berlapis.** Lapisan vertikal menjaga komposisi tetap utuh, sedangkan memotong lagu secara horizontal lebih tanggap tetapi memecahnya ([Winifred Phillips, GDC 2021](https://www.gamedeveloper.com/game-platforms/pure-vertical-layering-for-game-music-composers-from-spyder-to-sackboy-gdc-2021-)). Diterapkan: stem drum tarung.
- **Modus.** Satu kumpulan lima nada menghasilkan modus berbeda menurut nada akhirnya: D gong dan B yu memakai nada yang sama ([Music Theory Online 30.1](https://mtosmt.org/issues/mto.24.30.1/mto.24.30.1.lam.html)).
- **Guzheng.** Nada fa dan ti didapat dengan menekan senar; *lun* adalah tremolo jari ([Wikipedia: Guzheng](https://en.wikipedia.org/wiki/Guzheng)). Diterapkan: tekanan naik, vibrato yang hanya menaikkan nada, tremolo pada nada panjang pipa.
- **Petikan sintetis.** Karplus-Strong diperluas: letak petikan sebagai filter sisir, redaman per frekuensi, penala pecahan ([J. O. Smith, CCRMA](https://ccrma.stanford.edu/~jos/pasp/Extended_Karplus_Strong_Algorithm.html)).
- **Vibrato erhu.** Lebih lebar daripada biola ([Science Friday](https://www.sciencefriday.com/?p=37795)). Vibrato yang masuk belakangan, napas dizi, dan produksi lo-fi tidak saya temukan sumbernya; itu keputusan dari pengetahuan umum.

## Babak dua: lagu menurut tempat
Tidak ada lagu baru. Peta dengan `INFO.musik` memakai lagunya sendiri; daerah benua memakai tabel `LAGU` di `sfx.gd`.

| Tempat | Siang | Malam |
|---|---|---|
| Cloudrest (rumah), Imperial Heartland | day | night |
| Jade River | lentera | night |
| Stargaze Highlands | night | langit |
| Iron Spine | kabut | night |
| Frostcrown | puncak | puncak |
| Drifting Sands | pasir | night |
| Crimson Basin | pasir | kabut |
| Thousand Beast Wilds | kabut | kabut |
| Di dalam kota dan pelabuhan | lentera | lentera |
| Di dalam Zhaojing | title | lentera |
| Heavenly Court | langit | langit |
| Pertempuran sekte | boss (Five Armies) | boss |
| Wuming, Yun Cang | arga (The Descent) | arga |

Lagu kota baru berhenti 160 px di luar tembok supaya tidak bolak-balik di gerbang. Semua lagu jelajah mengingat posisinya.
