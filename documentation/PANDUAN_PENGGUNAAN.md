# Panduan Penggunaan

| Aksi | PC | Gamepad | Android |
|---|---|---|---|
| Gerak | A/D atau panah | D-pad / stik kiri | Tombol kiri-kanan |
| Lompat (tinggi tetap) | Spasi / W / panah atas | A | Tombol lompat |
| Jeda | Esc / P | Start | Tombol II / Back |

## Aturan
- 5 nyawa per level. Kena musuh atau api: nyawa berkurang dan terpental.
- Kena duri atau jatuh: nyawa berkurang, kembali ke checkpoint (bendera).
- Injak musuh dari atas untuk mengalahkannya. Golem butuh 3 kali.
- Level 3: ambil Kristal Terakhir (merah muda) agar portal terbuka.
- Level selesai membuka level berikutnya. Progres tersimpan otomatis di `user://save.cfg`.
- Checkpoint tersimpan: setelah game ditutup, tombol Mulai melanjutkannya.

## Export ke Android
1. Editor > Manage Export Templates > unduh.
2. Pasang OpenJDK 17 dan Android SDK, lalu isi path-nya di Editor Settings > Export > Android.
3. Project > Export > Add > Android. Isi Package Unique Name, misalnya `com.namaanda.thelastcrystal`.
4. Export Project (APK), lalu pasang di HP.

Orientasi landscape sudah diatur. Untuk melihat tombol sentuh di PC, pilih Pengaturan > Kontrol sentuh: Selalu, dan aktifkan Project Settings > Input Devices > Pointing > Emulate Touch From Mouse.

## Ukuran tombol sentuh
Diatur di `scripts/ui/touch_controls.gd`: `ARROW_DP`/`JUMP_DP` dan batasnya (`ARROW_RANGE`/`JUMP_RANGE`, px game), `ARROW_GAP`, `SIDE_MARGIN`, `BOTTOM_MARGIN`. Ubah `SHOW_TOUCH_AREA` ke `true` untuk melihat area sentuh. Jika angka diubah, samakan juga di `documentation/uji_kontrol.py`.
