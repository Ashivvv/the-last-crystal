# Laporan Desain Level (versi 4)

## Analisis level lama
- Pendek (110, 115, 125 petak); jurang kebanyakan 3 petak sehingga ritmenya monoton.
- Level 1 dan 2 tanpa platform bergerak; tidak ada platform retak di level mana pun.
- Duri hanya 2-3 petak per level; jebakan api hanya di Level 3.
- Musuh ada di tanah lapang yang mudah dilompati, dengan banyak area kosong di antaranya.
- Tidak ada area rahasia dan hampir tidak ada jalur alternatif.
- Checkpoint hanya 2-3 dan tidak terlalu berdekatan; itu bukan masalah utamanya.

## Perubahan
| | Level 1 (mudah-menengah) | Level 2 (menengah-sulit) | Level 3 (sulit) |
|---|---|---|---|
| Panjang | 110 > 150 | 115 > 166 | 125 > 180 |
| Kristal | 2 > 3 | 2 > 3 | 3 > 4 |
| Checkpoint | 2 > 3 | 2 > 3 | 3 > 5 |

**Level 1:** jurang 2-4 petak, duri tunggal lalu ganda (mengajarkan bahaya), satu platform bergerak, bukit dengan lorong rahasia, lintasan platform di atas duri, dan jalur atas berisi kristal.

**Level 2:** tiga stalaktit berurutan, jembatan retak, lorong sempit berduri, dua platform bergerak dengan kecepatan berbeda plus kelelawar naik-turun, lorong rahasia, rangkaian platform retak, dan platform vertikal menuju kristal.

**Level 3:** lompatan presisi di atas duri, rangkaian retak menanjak, tiga semburan api, platform cepat lalu vertikal, lorong rahasia, dan tantangan akhir sebelum serta sesudah checkpoint terakhir hingga Kristal Terakhir.

## Mekanisme baru
Platform retak (runtuh 0,5 dtk setelah diinjak, muncul lagi 2,5 dtk), platform cepat dan vertikal, dinding palsu (sedikit lebih terang, memudar saat didekati), kelelawar naik-turun dan gelombang, hitungan kristal "x/total". Checkpoint dari peta lama dibuang otomatis; level terbuka dan skor tetap ada.

## Pengujian
`uji_level.py`: Level 1 30/30, Level 2 26/26, Level 3 23/23 target terjangkau, 0 posisi buntu. Saat platform bergerak dan retak dibuang, pengujian gagal seperti seharusnya.

**Belum diuji:** game belum dijalankan di Godot. Musuh, api, stalaktit, waktu tunggu platform, rasa kesulitan, dan kontrol sentuh tidak tercakup simulasi.

## Gambar peta (diagram, bukan screenshot game)
`gambar/level_1_peta.png` sampai `level_3_peta.png`. Peta lama ada di `level_lama/`.

## Menyetel kesulitan
- Lebih mudah: naikkan `DELAY` di `crumbling.gd`, atau `MAX_LIVES` di `game.gd`.
- Ubah peta di `resources/levels/`, naikkan `MAP_VERSION`, lalu jalankan `uji_level.py`.
