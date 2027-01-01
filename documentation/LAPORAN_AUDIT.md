# Laporan Audit THE LAST CRYSTAL (28 Desember 2026)

Metode: pemeriksaan kode dan simulasi jalur (Python). Game TIDAK dijalankan di Godot atau HP.

## Temuan yang diperbaiki (belum diuji di Godot)
| Prioritas | File | Masalah | Perbaikan |
|---|---|---|---|
| Tinggi | player.gd | Menginjak dua duri sekaligus mengurangi 2 nyawa | Kunci respawn 0,2 dtk |
| Tinggi | game.gd, checkpoint.gd, level.gd | Checkpoint hilang saat game ditutup | Disimpan; tombol Mulai melanjutkan |
| Tinggi | hud.gd | Game tidak jeda saat aplikasi Android diminimalkan | Jeda otomatis dan simpan |
| Sedang | main_menu.gd, hud.gd | Tombol Back keluar game dari Pilih Level/Pengaturan | Back kembali satu langkah |
| Sedang | hud.gd, touch_controls.gd | HUD dan tombol bisa tertutup notch | Mengikuti area aman layar |
| Sedang | level.gd | Di layar 4:3 batas kamera lebih pendek dari layar | Ruang tambahan di atas |
| Sedang | enemy.gd | Injakan saat jatuh cepat bisa terhitung kena damage | Memakai posisi sebelumnya |
| Rendah | game.gd, hud.gd | Bunyikan lagi selalu mengubah volume ke 80% | Status mute terpisah |
| Rendah | player.tscn | Kamera berpotensi bergetar di layar 90/120 Hz | Kamera diproses di physics |
| Rendah | project.godot | Belum ada ikon aplikasi | icon.png |

## Masih terbuka
| Prioritas | Masalah |
|---|---|
| Sedang | Tombol Jeda di layar mungkin tidak merespons saat jari lain menahan tombol arah |
| Rendah | Di awal/akhir level, tombol sentuh bisa menutupi Arven |
| Rendah | Musuh muncul lagi setelah melanjutkan dari checkpoint |
| Rendah | Gambar yang diperkecil bisa tampak bergerigi (belum memakai mipmap) |
| Rendah | Level 3 memakai tile gua; semburan api masih placeholder |

## Penyimpanan (user://save.cfg)
Disimpan: level terbuka, koin/kristal terbaik per level, pengaturan, dan cuplikan checkpoint (posisi, nyawa, koin, kristal, item yang sudah diambil). Cuplikan dihapus saat level selesai, game over, ulangi level, atau memilih level. Item yang diambil setelah checkpoint tidak ikut tersimpan.

## Daftar uji manual
Jalankan dulu `tests/uji_otomatis.tscn` (F6): pendaratan, nyawa di duri, buka level, simpan checkpoint. Lalu cek:
- [ ] Menu > Level 1 > 2 > 3 > Misi Selesai
- [ ] Jeda, Ulangi, Menu Utama, Pengaturan, volume, mute
- [ ] Game Over > Coba Lagi dan Menu Utama
- [ ] Injak tiap jenis musuh; duri, api, stalaktit, jurang, platform bergerak
- [ ] Ambil checkpoint, tutup game, buka lagi, tekan Mulai
- [ ] HP: landscape, arah + lompat bersamaan, notch, Back, minimalkan, FPS
