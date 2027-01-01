# Laporan Audio, Dekorasi, dan Atmosfer (versi 6)

## File baru
- `assets/audio/` : 4 musik (menu, hutan, gua, kuil), 3 suara lingkungan, 19 efek (OGG)
- `assets/sprites/decor/` : tanaman, jamur bercahaya, akar, pilar, batu, lapisan parallax, partikel
- `assets/sprites/props/sulur_gantung.png` (dari paket aset Anda)
- `scripts/autoload/audio.gd`, `scripts/levels/decor.gd`, `scripts/levels/atmosphere.gd`
- `documentation/alat/buat_audio.py`, `buat_dekorasi.py`

Semua audio dan dekorasi baru dibuat lewat sintesis/kode untuk proyek ini, tanpa sampel atau musik pihak lain.

## File diubah
`project.godot`, `game.gd`, `level.gd`, `background.gd`, `player.gd`, `portal.gd`, `crumbling.gd`, `hud.gd`, `main_menu.gd`, `settings_panel.gd`, `ui_kit.gd`, `tests/uji_otomatis.gd`. Peta level tidak diubah.

## Fitur
- Musik crossfade 0,8 dtk; tidak diulang saat "Ulangi Level"; dikecilkan saat jeda; berhenti saat jingle menang/game over.
- Volume Utama, Musik, Efek (suara lingkungan ikut Efek); tersimpan.
- Opsi "Dekorasi bergerak & partikel" untuk HP lemah.
- Partikel paling banyak sekitar 34 per level, di belakang platform dan karakter.
- Dekorasi lantai hanya di tanah tanpa objek. Di gua tidak ada kristal/batu runcing di lantai agar tidak mirip duri atau kristal koleksi.

## Hasil pengujian
- Dijalankan: simulasi jalur (30/30, 26/26, 23/23 target), pemeriksaan referensi file, pengecekan durasi dan level puncak audio.
- Tidak dijalankan: Godot, mendengarkan audio, performa, dan Android. `pratinjau_dekorasi.png` adalah simulasi, bukan screenshot (tanpa partikel dan cahaya).

## Belum selesai / risiko
- Musik sintesis berkualitas sederhana dan pendek (21-37 dtk per putaran).
- Sambungan loop belum didengar.
- Performa di HP murah belum diukur.
- Semburan api belum punya aset dan suara khusus.
