# Level 4, Level 5, dan Ending (versi 14)

## Isi
- **Level 4, Hutan Kristal Terkutuk:** jembatan retak, jalur atas, platform bergerak, lorong rahasia berisi peti, platform cepat lalu vertikal, duri dan semburan api.
- **Level 5, Benteng Kristal Langit:** pulau melayang, jalur menanjak, pusaran angin (baru), platform naik-turun besar, platform retak, lintasan akhir menuju Kristal Terakhir.
- **Ending:** satu layar kemenangan sederhana (kristal, total koin dan kristal, Menu Utama).
- Menu, simpanan, dan musik mendukung 5 level. Simpanan lama dipertahankan; yang sudah menamatkan Level 3 membuka Level 4.
- Kontrol sentuh: versi 12, tidak diubah.

## Pengujian
- `uji_level.py`: L1 30/30, L2 26/26, L3 23/23, L4 24/24, L5 24/24 target terjangkau; 0 posisi buntu.
- Kontrol negatif: Level 5 tanpa angin dan platform retak gagal, seperti seharusnya.
- Referensi file diperiksa.

## BELUM diuji
- Game tidak dijalankan di Godot atau Android: error script, tampilan, audio, performa, ending, dan multitouch.
- Simulasi tidak mencakup musuh, api, stalaktit, dan waktu platform; pusaran angin hanya didekati dengan model sederhana.
- Jalankan `tests/uji_otomatis.tscn` (lima level dan ending).

## Keterbatasan
- Latar Level 4-5 dan musik baru dibuat dengan kode, lebih sederhana daripada aset asli.
- Tile benteng memakai tile gua yang diwarnai; api masih placeholder.
