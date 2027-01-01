# Panduan Pengembangan

## Struktur
- `scenes/`   : player, enemies, objects, levels, ui
- `scripts/`  : logika, dengan susunan folder serupa
- `resources/levels/` : peta tiap level (.tres)
- `assets/sprites/`   : tempat PNG Anda

## Cara kerja
- `scripts/autoload/game.gd` (autoload `Game`): nyawa, koin, simpan, pengaturan, input, suara.
- `scripts/levels/level.gd`: membaca peta, mengisi TileMapLayer, lalu memunculkan objek. Karena dibangun saat game berjalan, level terlihat kosong di editor.
- Signal utama: `Game.stats_changed` (HUD), `Game.game_over`, `collected` (pickup), `entered` (portal).
- Layer fisika: 1 dunia, 2 pemain, 3 musuh.

## Mengedit peta
Buka `resources/levels/level_N.tres` di Inspector atau editor teks. Semua baris harus sama panjang.

| Karakter | Arti | Karakter | Arti |
|---|---|---|---|
| `.` | kosong | `#` | tanah |
| `=` | platform (bisa ditembus dari bawah) | `P` | posisi awal |
| `c` | koin | `K` | kristal |
| `L` | Kristal Terakhir | `F` | checkpoint |
| `E` | portal finis | `^` | duri |
| `T` | semburan api | `S` | stalaktit |
| `M` | platform bergerak | `s` | slime |
| `m` | jamur | `b` | kelelawar |
| `g` | golem | `X` | platform retak |
| `N` | platform cepat | `V` | platform naik-turun |
| `v` | kelelawar naik-turun | `w` | kelelawar gelombang |
| `H` | dinding palsu | | |

Batas lompatan: naik maksimal 3 ubin (desain disarankan 2) dan jurang disarankan maksimal 3 ubin.

Setelah mengedit, jalankan `python3 documentation/uji_level.py` (opsional, butuh Python, beberapa menit).

## Aset gambar
Semua PNG ada di `assets/sprites/` (ukurannya sebagian sudah diperkecil dari aset asli).

- **Mengganti gambar:** timpa PNG dengan nama dan ukuran yang sama.
- **Karakter, musuh, koin:** atur frame di node `Visual/Sprite` (SpriteFrames) pada scene-nya.
- **Objek lain:** ubah Texture di `Visual/Sprite`. Kristal merah dan duri gua diganti lewat `set_theme()` di script-nya.
- **Tanah dan platform:** `scripts/levels/terrain_art.gd`. **Latar:** `scripts/levels/background.gd`.
- **Panel:** tombolnya sudah tergambar di PNG; area klik transparan diatur dengan `UI.hotspot()` di `hud.gd`. Jika panel diganti, sesuaikan angkanya.
- **Efek:** tabel `FX` di `game.gd`.

Paket aset tidak berisi aset kuil dan api. Level 3 memakai tile gua bernuansa emas dan latar menu; semburan api masih placeholder.

Ukuran tabrakan (px): pemain 22x40, slime 26x20, jamur 24x28, kelelawar 26x18, golem 34x44, koin 18x18, portal 30x56.

## Menambah level
Buat `.tres` dan `.tscn` baru, tambahkan ke `LEVELS` di `game.gd`, `NAMES` di `main_menu.gd`, serta perbesar array `best_coins`/`best_crystals` (termasuk pengecekan `size() == 3` di `load_game`).
