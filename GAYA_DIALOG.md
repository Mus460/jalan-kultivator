# Gaya dialog: orang Indonesia ngobrol, bukan terjemahan

Tujuan: pemain sekali baca langsung paham siapa bicara tentang apa, merasa, dan maunya apa. Keluhan pemain: dialog lama terasa seperti terjemahan Inggris dan maksudnya kabur.

## Cara kerja
Jangan mengganti kata per kata. Tanya dulu: "Apa yang mau disampaikan tokoh ini?" Lalu tulis seperti orang Indonesia mengatakannya langsung ke temannya. Baca dalam hati; kalau tidak akan diucapkan orang sungguhan, tulis ulang.

1. **Maksud dulu.** Kiasan boleh kalau langsung terbayang. Kalau harus ditebak, ganti dengan ucapan terus terang. Satu lelucon atau kiasan per giliran bicara cukup.
2. **Sambung kalimatnya.** Pakai "soalnya", "makanya", "padahal", "tapi", "kalau", "terus", "jadi". Hindari deretan potongan pendek ala film Barat: "Asin. Bagus. Taruh di situ. Bukan di situ."
3. **Sebut orang dan bendanya.** Jangan "itu", "yang itu", "ia" kalau pemain bisa bingung. Kalau tokoh menyinggung kejadian lama, sebut kejadiannya.
4. **Partikel secukupnya**: sih, kok, kan, dong, deh, lho, ya, nih, toh, aja. Tidak di setiap kalimat.
5. **"kamu", bukan "kau"**, untuk semua tokoh, pemain, dan narasi (juga "-mu", "kamu lihat" bukan "kaulihat"). "Saya/Anda" hanya untuk Lord Snow.
6. **Buang pola terjemahan**: "Itu bukan X. Itu Y.", "Dari semua hal yang...", "Aku tidak akan menilai", "Itu harga yang wajar", "Kau bocor", "...yang pernah kukatakan", "Adil." sebagai jawaban, "Aku menghargainya", "Tentu saja.", "Mengagumkan.".
7. **Perintah misi jelas**: siapa, ambil apa, berapa, di mana, kembali ke siapa. Tombol dan angka jangan berubah.
8. Adegan sedih tetap sederhana dan jujur. Jangan jadi melodrama, jangan jadi komedi, jangan bahasa gaul berlebihan (tanpa gue/lo, anjir, bestie, wkwk).
9. Tanpa tanda pisah panjang, tanpa istilah Inggris selain nama diri yang sudah ada.

## Contoh
| Lama | Baru |
|---|---|
| Kau memarkir perahu di gurunku. Dari semua hal yang kulihat minggu ini, itu hanya nomor tiga. | Kamu parkir perahu di tengah gurun? Ya ampun. Minggu ini aku sudah lihat banyak yang aneh, tapi ini masuk tiga besar. |
| Itu... lebih dari yang kubayar. | Kamu tetap datang? Padahal aku sudah jahat begitu sama kamu... |
| Adil. Itu harga yang wajar. | Ya sudah, wajar kok kamu begitu. Aku memang salah. |
| Kuserahkan liontinnya. Dia menepati janjinya, kau tahu? Pintunya terbuka dan Ah Deng keluar. Bajunya masih yang itu. | Liontinnya sudah kukasih ke Mo Chen. Dia menepati janji, lho. Pintunya terbuka, terus Ah Deng keluar. Bajunya masih sama seperti waktu dia hilang. |
| Aku siap kapan saja. Aku sudah siap sejak kemarin. Aku tidur sambil berdiri. | Aku siap berangkat kapan saja. Dari kemarin malah. Semalam aku sampai tidur sambil berdiri, takut ketinggalan. |
| Lima batang Spirit Dew Grass. Bukan empat. Bukan empat setengah. | Lima batang ya, jangan kurang. Dulu pernah ada yang bawa empat setengah, kusuruh balik lagi. |

## Suara tiap tokoh
- **Elder Ruan** (tetua/ranu): kakek hangat, memanggil "Nak", suka bercanda soal teh, pakai "tidak", "sudah", "toh", "ya".
- **Madam Su** (alkemis): ibu-ibu galak tapi sayang. Mengomel, blak-blakan. "Sudah, sini, minum dulu."
- **Boss Qian** (pedagang): pedagang pasar, cerewet, merayu pembeli, selalu soal harga. "Bos", "murah nih".
- **Wen Yu** (kitab): anak muda gugup, cepat panik, bicara menyambung-nyambung. "Eh, anu..."
- **Hong Ling** (laras): santai, usil, menggoda. "nggak", "aja", "udah". Kalau serius candanya hilang.
- **Lin Feng** (bayu): kaku, sopan, kalimat lengkap, "tidak"; lucu karena terlalu serius. Tetap harus wajar.
- **Bai Xue** (kirana): polos, penasaran, banyak bertanya, bicara apa adanya. "tidak".
- **Ah Qing**: remaja cerewet, "nggak", "Kak". Ke Lin Feng: "Kak Lin".
- **Captain Meng**: pelaut tua, lantang, suka gosip. **Uncle Lu**: bapak penjual mi yang ramah dan sudah banyak menyesal.
- **Duan Yan** (nadira): datar, sinis lucu, kalimat pendek tapi utuh. **Old Man Zhong** (genta): kakek riang, "Nak", suka melantur.
- **Master Yun**: wibawa, lelah. **Lady Hu**: tua, genit, senang menggoda. **Lord Snow**: sangat sopan, "Saya", "Anda", "Tuan Putri".
- **Master Shen**, **Mo Chen**, **Su Moli**: tenang dan lembut, kalimat jernih, bahasa sehari-hari yang sopan.
- **Pemain** (kau) dan pilihan jawaban: singkat, wajar, jelas maksud dan nadanya, supaya pemain tahu sedang menjawab apa.
- **Narasi** (w kosong): bahasa cerita yang enak dibaca, konkret, tidak berteka-teki.

## Yang tidak boleh berubah
Struktur berkas, id, `w`, `r`, `set`, `jika`, `hati`, `pasangan`, angka hadiah, jumlah dan urutan baris, nama tampil (Hong Ling, Sea Tear, Cloud Boat...). Hanya isi teks yang ditulis ulang. Panjang satu baris paling banyak 300 huruf; pilihan jawaban 110.
Fakta cerita, petunjuk misi, dan benda yang dipakai lagi nanti (selendang merah, hitungan lentera, bangku basah, utang teh, topi jelek, kancing) harus tetap ada.

Periksa: `python tools/cek_naskah.py <berkas...>`
