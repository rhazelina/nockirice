# Konfigurasi

Dokumen ini menjelaskan bagaimana config repo ini bekerja, file mana yang
menjadi sumber kebenaran, dan cara mengubahnya tanpa merusak alur palet.

---

## 1. Peta file

| Path | Isi |
|---|---|
| `home/.config/niri/config.kdl` | config utama niri; meng-include `cfg/*.kdl` |
| `home/.config/niri/cfg/keybinds.kdl` | semua keybind |
| `home/.config/niri/cfg/display.kdl` | override monitor manual (default kosong) |
| `home/.config/niri/cfg/autostart.kdl` | startup aplikasi dan `graphical-session.target` |
| `home/.config/niri/noctalia.kdl` | warna niri yang dirender matugen |
| `home/.config/waybar/config.jsonc` + `style.css` | bar Waybar |
| `home/.config/matugen/config.toml` (+ `config-light.toml`) | daftar template palet |
| `home/.config/matugen/templates/*` | template warna (input matugen) |
| `home/.config/noctalia/palettes/Wallpaper.json` | palet 16-role hasil generate (runtime) |
| `home/.local/state/noctalia/theme-tokens.json` | token Material lengkap untuk SDDM |
| `home/.local/state/wallpaper.current` | path wallpaper aktif |
| `home/.config/systemd/user/*.service` | service user rice |
| `home/.config/swayidle/config` | idle dan lock |
| `home/.local/bin/*` | skrip runtime rice |

File runtime (`palettes/`, `state/`, `wallpaper.current`, `lock-current.jpg`)
tidak disimpan di repo. File itu dibuat oleh `rice-first-run` atau
`palette-generate`.

---

## 2. Bar & palet: config dan runtime

Bar memakai Waybar: config deklaratif di `~/.config/waybar/config.jsonc` +
`style.css`, dengan warna dari `colors.css` hasil render matugen. Tidak ada
lapisan state GUI yang menimpa config. Kalau tampilan bar tidak berubah
setelah ganti wallpaper:

```bash
palette-generate
pkill -SIGUSR2 waybar
```

Token palet runtime tetap disimpan di `~/.local/state/noctalia/`
(`theme-tokens.json`, `tokens-dark.txt`, `tokens-light.txt`) demi
kompatibilitas konsumen lama (`sddm-theme-sync`, fastfetch,
`wallpaper-rotate`) — nama direktorinya historis, isinya murni data token.
Palet 16-role `~/.config/noctalia/palettes/Wallpaper.json` juga tetap
ditulis generator dengan format yang sama.

---

## 3. Alur palet

`palette-generate` adalah satu-satunya tempat yang boleh menurunkan warna:

```
wallpaper
   │  matugen image <image> --type scheme-content --mode dark/light --source-color-index 0
   ▼
~/.local/state/noctalia/theme-tokens.json     token lengkap (dark+light)
   │
   ├──► ~/.config/noctalia/palettes/Wallpaper.json   16 role + terminal
   │
   └──► matugen merender semua template di ~/.config/matugen/config.toml
             ├── GTK 3/4
             ├── Qt5ct/Qt6ct
             ├── Alacritty
             ├── niri (noctalia.kdl)
             ├── Waybar (colors.css)
             ├── mako (lalu makoctl reload)
             ├── fuzzel
             ├── btop
             ├── swaylock
             └── Vesktop (kalau ada)
```

Template input matugen ada di `~/.config/matugen/templates/` dan
didaftarkan di `~/.config/matugen/config.toml` sebagai
`[templates.<nama>]` dengan `input_path`/`output_path` (opsional
`post_hook`). Contoh:

```toml
[templates.btop]
input_path = "./templates/btop.theme.tpl"
output_path = "~/.config/btop/themes/noctalia.theme"
```

Kalau menambah template baru:

1. Buat file input `.tpl` di `~/.config/matugen/templates/`.
   Variabel warna: `{{colors.<role>.default.hex}}` (dan format lain seperti
   `hex_stripped`, `hex_alpha`).
2. Daftarkan di `config.toml` dengan `input_path` dan `output_path`.
3. Jalankan `palette-generate`.
4. Cek hasilnya; kalau gagal, jalankan matugen tanpa `--quiet` untuk
   melihat error template.

Jangan menaruh warna statis di config app (misalnya Alacritty) karena akan
menimpa hasil template. Alacritty di repo hanya meng-import
`themes/noctalia.toml`.

### Warna terminal

Palet `Wallpaper.json` berisi `terminal.normal` dan `terminal.bright` hasil
konversi `palette-generate` dari token skema. Template Alacritty di repo
memakai token langsung untuk warna UI dan turunan skema untuk slot aksen
terminal, jadi perubahan format token matugen hanya menyentuh blok
konversi di `palette-generate`.

---

## 4. Wallpaper dan lock screen

Wallpaper aktif disimpan sebagai path absolut di:

```
~/.local/state/wallpaper.current
```

Perintah:

```bash
wallpaper-rotate --next       # berikutnya
wallpaper-rotate --prev       # sebelumnya
wallpaper-rotate --random     # acak
wallpaper-rotate --set PATH   # pilih file tertentu
wallpaper-rotate --current    # cetak path aktif
wallpaper-rotate --lock-only  # buat ulang lock-current.jpg saja
wallpaper-picker              # pilih lewat fuzzel
```

Saat wallpaper diganti, `wallpaper-rotate`:

1. menulis `wallpaper.current`;
2. restart `swaybg.service`;
3. memanggil `palette-generate` (palet + template);
4. memanggil `sddm-theme-sync` (background login);
5. membuat `~/.local/share/wallpapers/lock-current.jpg` (blur + kartu);
6. mengirim notifikasi.

Gambar lock screen memakai warna dari palet aktif. `palette-generate` juga
memastikan baris `image=` di `~/.config/swaylock/config` menunjuk ke gambar
tersebut. Path tidak di-hardcode di repo.

Folder default: `~/Pictures/Wallpaper`. Bisa dioverride:

```bash
WALLPAPER_DIR=~/Gambar wallpaper-rotate --next
```

---

## 6. Service systemd user

Unit ada di `home/.config/systemd/user/`:

| Unit | Tipe | Fungsi |
|---|---|---|
| `mako.service` | simple | notifikasi |
| `swaybg.service` | simple | wallpaper daemon |
| `rice-first-run.service` | oneshot | first-run tiap login (wallpaper default, palet, SDDM, lock) |
| `wallpaper-rotate.service` | oneshot | rotasi wallpaper |
| `wallpaper-rotate.timer` | timer | jadwal harian 07:00 |

`niri` meng-import environment Wayland lalu menyalakan
`graphical-session.target`:

```kdl
spawn-sh-at-startup "systemctl --user import-environment WAYLAND_DISPLAY NIRI_SOCKET XDG_CURRENT_DESKTOP XDG_SESSION_TYPE; systemctl --user start graphical-session.target"
spawn-at-startup "waybar"
```

Service dengan `WantedBy=graphical-session.target` ikut naik. Waybar, OSD
(`swayosd-server`), polkit agent, `swayidle`, dan clipboard watch tetap
dijalankan lewat `spawn-at-startup`.

> **Status mesin pengembangan:** mako masih dijalankan `spawn-at-startup`
> dan unit di atas belum di-enable; swaybg distart niri. Installer memasang
> model unit untuk mesin baru.

Perintah berguna:

```bash
systemctl --user status mako.service swaybg.service
systemctl --user restart mako.service
systemctl --user list-timers wallpaper-rotate.timer
journalctl --user -u rice-first-run.service -b
pkill -SIGUSR2 waybar   # muat ulang style Waybar setelah ganti palet
```

---

## 7. Keybind

Semua keybind ada di `home/.config/niri/cfg/keybinds.kdl`. Script rice dipanggil
dengan `spawn-sh` supaya `$HOME` diekspansi:

```kdl
Mod+Shift+C { spawn-sh "exec \"$HOME/.local/bin/control-center\""; }
```

Jangan memakai path absolut user di config niri.

Keybind yang perlu diingat:

| Keybind | Aksi |
|---|---|
| `Mod+Space` | fuzzel |
| `Mod+Return` | Alacritty |
| `Mod+Shift+C` | control center |
| `Mod+Shift+W` | wallpaper picker |
| `Mod+Ctrl+W` | wallpaper berikutnya |
| `Mod+Shift+M` | mem-mode hemat |
| `Mod+Ctrl+M` | mem-mode status |
| `Mod+Shift+D` | toggle desktop widgets |
| `Mod+Alt+D` | edit layout desktop widgets |
| `Mod+Shift+L` | lock |
| `Mod+V` | clipboard history |
| `Mod+Shift+Q` | wlogout |

---

## 8. btop dan app lain

`btop` memakai template `home/.config/noctalia/templates/btop.theme` yang
dirender ke `~/.config/btop/themes/noctalia.theme`. `btop.conf` hanya
menunjuk `color_theme = "noctalia"`.

App lain mengikuti pola yang sama: config app menyimpan path/opsi, warna
berasal dari template. Kalau menambah app baru, buat template user dan daftarkan
di `templates.toml`, jangan menyalin nilai hex ke config app.

---

## 9. Fish dan PATH

`home/.config/fish/config.fish`:

- memuat config CachyOS **hanya kalau file itu ada**;
- menambahkan `~/.local/bin` ke PATH;
- menambahkan `~/.kilo/bin` hanya kalau folder itu ada.

Tidak ada path user yang di-hardcode. Untuk menambah tool pribadi, tambahkan
pengecekan folder seperti contoh di atas.

---

## 10. Mengedit dan memvalidasi

Alur yang disarankan:

```bash
cd ~/.dotfiles
# edit file di home/...
./tests/validate.sh
git diff
```

`tests/validate.sh` mengecek:

- sintaks semua skrip;
- ShellCheck;
- JSON dan TOML;
- `niri validate`;
- parse config Waybar;
- parse config matugen;
- tidak ada path user hardcoded;
- tidak ada referensi tool lama;
- executable bit;
- keberadaan config Waybar & matugen;
- dry-run installer.

Kalau mengedit config yang sedang dipakai, jalankan `bootstrap.sh --copy` lagi
atau `--link` sejak awal. Untuk config niri, `niri msg action load-config-file`
cukup; untuk Noctalia, `noctalia msg config-reload`.
