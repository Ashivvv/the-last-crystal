# Perbaikan tombol lompat (versi 8)

Status: BELUM DIUJI. Godot dan perangkat Android tidak tersedia, dan bug belum direproduksi.

## Pemeriksaan kode
- Aksi "jump" terdaftar di game.gd dan nama yang sama dipakai tombol sentuh serta player.gd.
- Tidak ada script lain yang menekan, melepas, atau mengatur ulang "jump".
- TouchScreenButton memakai sinyal pressed/released (tidak punya button_down/button_up).
- Penyebab pasti tidak ditemukan. Titik rapuh: player.gd hanya membaca Input.is_action_just_pressed.

## Perubahan
- game.gd: sinyal jump_pressed.
- touch_controls.gd: tombol lompat mengirim sinyal itu saat disentuh.
- player.gd: menerima sinyal; keyboard dan gamepad tidak berubah; penghitung diagnosis.
- tests/uji_otomatis.gd: uji sentuh dua jari di tiga level.

## Cara menguji
1. Buka tests/uji_otomatis.tscn, tekan F6, lihat panel Output (baris "lompat").
2. Di HP: ubah SHOW_JUMP_DEBUG di player.gd menjadi true, export ulang, lalu tekan lompat.
   - "sentuh" tidak naik: sentuhan tidak sampai ke tombol.
   - "sentuh" naik, "lompat" tidak, "di tanah: tidak": deteksi lantai bermasalah.
   - "lompat" naik tetapi Arven diam: ada yang menimpa velocity.
