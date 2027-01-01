# Laporan v28

Godot tidak tersedia saat pengerjaan. Proyek ini BELUM dibuka atau dijalankan di Godot/Android.

## Masalah yang ditemukan dan diperbaiki
| Masalah | Perbaikan | File |
|---|---|---|
| Bagian [gui] dan [rendering] menyatu dalam satu baris berisi teks "\n" (konfigurasi rusak) | Dipisah menjadi baris normal | project.godot |
| Kode memakai TileMapLayer (Godot 4.3+), tetapi proyek tertulis 4.2 | Diubah ke 4.3 | project.godot, README.md |
| Panel ending lebih tinggi dari 420 px: tidak di tengah dan bagian bawah terpotong | CenterContainer, isi dirapatkan | ending.gd |
| Tombol "Pilih Level" di ending hanya membuka menu utama | Langsung membuka Pilih Level | ending.gd, main_menu.gd, game.gd |
| Posisi Arven di ending memakai koordinat tetap | Menempel di kiri bawah | ending.gd |
| Uji otomatis memanggil fungsi ending yang sudah tidak ada | Diganti pemeriksaan tombol ending | tests/uji_otomatis.gd |
| Batas atas kamera belum memperhitungkan zoom (layar tinggi) | Dibagi nilai zoom | level.gd |
| Halaman Pilih Level hampir memenuhi tinggi layar; ukuran tombol tidak seragam | Margin/jarak diperkecil; tombol tinggi 50 px | ui_kit.gd, main_menu.gd |
| Fokus tombol tidak ada di Pilih Level, Pengaturan, ending | Ditambahkan | main_menu.gd, settings_panel.gd, ending.gd |
| Pengaturan dari menu jeda tampil tanpa lapisan gelap | Lapisan gelap dipertahankan | hud.gd |
| Tombol Back Android tidak bereaksi di Game Over / Level Selesai | Kembali ke menu utama | hud.gd |
| Latar menu dan ending bergaya pixel art, tidak seragam dengan aset lain | Diganti latar Level 1 (menu) dan Level 5 (ending) | main_menu.gd, ending.gd |

Tidak diubah: peta level, gerakan, musuh, zoom kamera (1.12), sistem sentuh, file aset.

## Pengujian
Berhasil (statis / simulasi):
- Semua path res:// yang ditulis lengkap menunjuk ke file yang ada.
- Simulasi documentation/uji_level.py, Level 1-5: semua target terjangkau, 0 posisi buntu.
  Simulasi tidak mencakup musuh, api, stalaktit, atau waktu tunggu.
- Pemeriksaan kode checkpoint, simpan progres, pause, dan transisi.

Belum dilakukan: membuka proyek, menjalankan menu dan level, debugger, tampilan nyata,
kontrol sentuh di HP, ekspor Android.

## Masalah tersisa
- Gaya visual diarahkan ke kartun/lukisan. Tampilan gabungannya belum dilihat di Godot.
- export_presets.cfg (Android) dan ikon baru sudah ditambahkan, belum diuji di Godot.

## Kesiapan Android
Belum siap dinyatakan. Buka di Godot 4.3+, jalankan tests/uji_otomatis.tscn (F6), mainkan
Level 1-5, ekspor dengan preset Android, lalu uji di HP.

## Pembaruan latar (gaya lukisan)
- Menu utama kembali memakai bg_menu_utama.png; ending memakai bg_level_5_langit.png.
- Diubah: main_menu.gd, ending.gd. Tidak ada art set baru; karakter, UI, dan level tetap.
- Gambar latar lama masih tersimpan. Belum diuji di Godot.

## Ikon aplikasi
icon.png diganti dengan ikon baru. Preset Android (export_presets.cfg) memakai ikon di
assets/app_icon/. Belum diuji di Godot atau HP.
