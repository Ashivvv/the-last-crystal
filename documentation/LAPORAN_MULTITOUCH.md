# Perbaikan multitouch (versi 9)
Status: BELUM DIUJI di Godot maupun Android. Bug tidak bisa direproduksi.

## Pemeriksaan
- Sebelumnya memakai TouchScreenButton (bukan Button, jadi action_mode tidak relevan).
- Tidak ada overlay di kode yang menelan sentuhan tombol lompat; hanya HUD._input untuk tombol Jeda.
- Tidak ada script lain yang memanggil action_press/action_release.
- Penyebab pasti TIDAK ditemukan dari pembacaan kode.

## Perubahan
- touch_controls.gd: TouchScreenButton diganti penanganan InputEventScreenTouch/Drag per indeks jari. Aksi dilepas hanya jika tidak ada jari lain di tombol itu. Ukuran dan posisi tidak berubah.
- game.gd, settings_panel.gd: opsi "Tes multitouch" (menampilkan area sentuh dan indeks jari).
- tests/uji_otomatis.gd: kiri/kanan + lompat (berurutan dan serentak), lepas lompat, lepas arah, di tiga level.
- player.gd (gerakan) dan peta level tidak diubah.

## Cara membuktikan
1. Godot: buka tests/uji_otomatis.tscn, F6. Ini memakai sentuhan buatan, bukan layar HP.
2. HP: export ulang, aktifkan Pengaturan > Tes multitouch, lalu tahan arah dan tekan lompat.
   - Muncul dua jari (0=move_..., 1=jump): input diterima. Jika Arven tetap tidak lompat, masalahnya di luar kontrol sentuh.
   - Hanya pernah satu jari: sentuhan kedua tidak sampai ke game (perangkat, atau cara game dijalankan).
   - Jari kedua tampil "-": sentuhan di luar area lompat.

## Versi 11
Pengguna melaporkan versi awal berfungsi. Perbedaan utama: passby_press (sejak v3) dan penanganan sentuh buatan sendiri (v9). Keduanya dibuang; kembali ke TouchScreenButton tanpa passby_press. Geser jari kiri-kanan tidak didukung lagi. BELUM DIUJI.
