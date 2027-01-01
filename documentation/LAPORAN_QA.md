# Laporan QA (versi 7)
Metode: membaca ulang script dan scene utama, serta simulasi Python. Godot tidak tersedia, sehingga game TIDAK dijalankan. Bug di bawah ditemukan lewat review kode, belum direproduksi.

## Bug yang diperbaiki
| Tingkat | File | Gejala | Penyebab | Solusi |
|---|---|---|---|---|
| Medium | hud.gd | Jeda bisa tidak merespons saat jari lain menahan arah | Tombol GUI hanya menerima jari pertama | Tangani sentuhan jari ke-2 dst. |
| Medium | audio.gd | Jeda sesaat setelah masuk portal menghidupkan lagi musik di bawah jingle | set_ducked membatalkan fade berhenti | Abaikan jika musik sedang dihentikan |
| Medium | main_menu.gd | Satu ketukan menghapus semua progres | Tanpa konfirmasi | Perlu dua ketukan |
| Medium | game.gd | Potensi tersendat di HP saat lompat/ambil koin | Frame efek dimuat ulang tiap kali | Disimpan di cache |
| Low | player.tscn | Animasi bisa berkedip di platform yang turun | floor_snap_length terlalu kecil | 8 px |
| Low | hud.gd | Esc tidak menutup Pengaturan dari jeda | Diabaikan | Menutup Pengaturan |
| Low | portal.gd | Warning parameter tidak dipakai | delta | _delta |

Critical/High: tidak ditemukan lewat review.

## Hasil pengujian
| Uji | Sebelum | Sesudah |
|---|---|---|
| uji_level.py | 30/30, 26/26, 23/23 (versi 6) | 30/30, 26/26, 23/23, 0 posisi buntu |
| uji_waktu.py (baru) | belum ada | semua lompatan platform bergerak mungkin; tunggu terlama 2,8 dtk |
| uji_kontrol.py | SEMUA OK | SEMUA OK |
| tests/uji_otomatis.tscn | belum dijalankan | diperluas (koin, checkpoint, portal, kunci L3), BELUM dijalankan |

## Daftar file diubah
audio.gd, game.gd, hud.gd, main_menu.gd, portal.gd, player.tscn, tests/uji_otomatis.gd, documentation/uji_waktu.py (baru). Cadangan versi sebelumnya: ZIP v6.

## Belum terselesaikan / belum diperiksa
- Error dan warning GDScript di editor, FPS, memori, waktu muat, Android, multitouch: belum diperiksa di Godot atau perangkat.
- Keadilan musuh, api, dan stalaktit perlu uji main.
- Di Level 3, jamur berpatroli melewati semburan api; perlu dinilai saat bermain.
- Musuh muncul lagi setelah melanjutkan dari checkpoint.
- Memilih level dari Pilih Level menghapus checkpoint tersimpan.
- Semburan api masih placeholder; Level 3 memakai tile gua.
- Screenshot gameplay tidak tersedia.
