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
| `home/.config/niri/noctalia.kdl` | warna niri yang dirender Noctalia |
| `home/.config/noctalia/config.toml` | config deklaratif Noctalia (bar, widget, tema) |
| `home/.config/noctalia/templates.toml` | daftar template yang dirender |
| `home/.config/noctalia/templates/*` | template warna milik user |
| `home/.config/noctalia/palettes/Wallpaper.json` | palet hasil generate (runtime) |
| `home/.local/state/noctalia/settings.toml` | override GUI Noctalia (runtime, menang atas config) |
| `home/.local/state/noctalia/theme-tokens.json` | token Material lengkap untuk SDDM |
| `home/.local/state/wallpaper.current` | path wallpaper aktif |
| `home/.config/systemd/user/*.service` | service user rice |
| `home/.config/swayidle/config` | idle dan lock |
| `home/.local/bin/*` | skrip runtime rice |

File runtime (`palettes/`, `state/`, `wallpaper.current`, `lock-current.jpg`)
tidak disimpan di repo. File itu dibuat oleh `rice-first-run` atau
`noctalia-palette`.

---

## 2. Noctalia: config vs state

Noctalia 5 punya dua lapisan config:

1. `~/.config/noctalia/config.toml` — config deklaratif yang bisa di-commit.
2. `~/.local/state/noctalia/settings.toml` — override dari GUI. **Lapisan ini
   menang** atas config deklaratif.

Kalau kamu mengubah `config.toml` tetapi tampilan tidak berubah, kemungkinan
besar state lama menimpa. Cek dengan:

```bash
grep -n 'desktop_widgets\|theme\]' ~/.local/state/noctalia/settings.toml
```

Untuk kembali ke layout repo:

```bash
./install.sh --reset-noctalia-state --no-packages
```

atau hapus manual setelah backup:

```bash
mv ~/.local/state/noctalia/settings.toml \
   ~/.dotfiles-backup/settings.toml.$(date +%s)
```

Setelah itu logout-login. Noctalia akan membuat state baru dari config repo.

---

## 3. Alur palet

`noctalia-palette` adalah satu-satunya tempat yang boleh menurunkan warna:

```
wallpaper
   │  noctalia theme <image> --scheme m3-content --both
   ▼
~/.local/state/noctalia/theme-tokens.json     token lengkap
   │
   ├──► ~/.config/noctalia/palettes/Wallpaper.json   16 role + terminal
   │
   └──► noctalia msg color-scheme-set custom Wallpaper
             │
             ▼
        noctalia msg templates-apply
             │
             ├── GTK 3/4
             ├── Qt5ct/Qt6ct
             ├── Alacritty
             ├── niri (noctalia.kdl)
             ├── mako
             ├── fuzzel
             ├── btop
             ├── swaylock
             └── Vesktop (kalau ada)
```

Template user ada di `~/.config/noctalia/templates/` dan didaftarkan di
`templates.toml`. Contoh:

```toml
[theme.templates.user.btop]
input_path  = "$XDG_CONFIG_HOME/noctalia/templates/btop.theme"
output_path = "$XDG_CONFIG_HOME/btop/themes/noctalia.theme"
```

Kalau menambah template baru:

1. Buat file input di `~/.config/noctalia/templates/`.
2. Daftarkan di `templates.toml` dengan `input_path` dan `output_path`.
3. Jalankan `noctalia msg templates-apply`.
4. Cek hasilnya; kalau gagal, `noctalia config validate` dan log Noctalia.

Jangan menaruh warna statis di config app (misalnya Alacritty) karena akan
menimpa hasil template. Alacritty di repo hanya meng-import
`themes/noctalia.toml`.

### Warna terminal

Palet `Wallpaper.json` berisi `terminal.normal` dan `terminal.bright` yang
dipakai template Alacritty. `noctalia-palette` mengonversi token Noctalia
(`terminal_normal_red`, dst.) ke bentuk bersarang itu. Kalau Noctalia mengubah
nama field, konversi ada di blok Python `noctalia-palette`.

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
3. memanggil `noctalia-palette` (palet + template);
4. memanggil `sddm-theme-sync` (background login);
5. membuat `~/.local/share/wallpapers/lock-current.jpg` (blur + kartu);
6. mengirim notifikasi.

Gambar lock screen memakai warna dari palet aktif. `noctalia-palette` juga
memastikan baris `image=` di `~/.config/swaylock/config` menunjuk ke gambar
tersebut. Path tidak di-hardcode di repo.

Folder default: `~/Pictures/Wallpaper`. Bisa dioverride:

```bash
WALLPAPER_DIR=~/Gambar wallpaper-rotate --next
```

---

## 5. Layout widget mengikuti monitor

`rice-display-setup` membaca:

```bash
niri msg --json outputs
```

Output yang aktif adalah yang punya objek `logical` (niri tidak selalu mengisi
field `active`). Script memilih output fokus kalau ada, kalau tidak output
dengan posisi `x`/`y` paling kiri-atas.

Layout dasar didesain di grid:

- landscape `1920x1080`;
- portrait `1080x1920`.

Lalu diskalakan dengan `min(width/design_w, height/design_h)` dan dipusatkan.
Posisi/ukuran widget ditulis ke dua tempat:

- `~/.config/noctalia/config.toml`;
- `~/.local/state/noctalia/settings.toml` (kalau sudah ada).

Script idempoten dan dijalankan setiap login oleh `rice-first-run.service`.

Perintah manual:

```bash
rice-display-setup
rice-display-setup --output HDMI-A-1
rice-display-setup --dry-run
rice-display-setup --from-json tests/fixtures/outputs-1440p.json
```

Widget baru yang belum ada di layout akan diskalakan dari
`placement_width`/`placement_height` lama, jadi tidak hilang.

Kalau ingin mengubah posisi default, edit dict `LANDSCAPE`/`PORTRAIT` di
`home/.local/bin/rice-display-setup`, lalu jalankan tes:

```bash
./tests/validate.sh
```

### Override monitor manual

Niri memakai mode preferred tiap monitor. Kalau perlu memaksa resolusi/scale,
buka komentar di `~/.config/niri/cfg/display.kdl`:

```kdl
output "eDP-1" {
    mode "1920x1080@60"
    scale 1
}
```

Nama output harus sesuai `niri msg outputs`. Jangan menaruh output yang tidak
ada; niri akan mengabaikannya, tetapi lebih bersih kalau dihapus.

---

## 6. Service systemd user

Unit ada di `home/.config/systemd/user/`:

| Unit | Tipe | Fungsi |
|---|---|---|
| `noctalia.service` | simple | shell Noctalia |
| `mako.service` | simple | notifikasi |
| `swaybg.service` | simple | wallpaper daemon |
| `rice-first-run.service` | oneshot | first-run + layout monitor |
| `wallpaper-rotate.service` | oneshot | rotasi wallpaper |
| `wallpaper-rotate.timer` | timer | jadwal harian 07:00 |

`niri` meng-import environment Wayland lalu menyalakan
`graphical-session.target`:

```kdl
spawn-sh-at-startup "systemctl --user import-environment WAYLAND_DISPLAY NIRI_SOCKET XDG_CURRENT_DESKTOP XDG_SESSION_TYPE; systemctl --user start graphical-session.target"
```

Service dengan `WantedBy=graphical-session.target` ikut naik. Aplikasi yang
tidak perlu dikelola systemd (`swayosd-server`, `polkit-gnome`, `swayidle`,
clipboard watch) tetap dijalankan lewat `spawn-at-startup`.

> **Status mesin pengembangan:** di mesin tempat repo ini dibuat,
> noctalia/mako masih dijalankan `spawn-at-startup` dan unit-unit di atas
> belum di-enable — migrasi ke model service menunggu pembahasan
> stabilitas terpisah.

Perintah berguna:

```bash
systemctl --user status noctalia.service
systemctl --user restart noctalia.service
systemctl --user list-timers wallpaper-rotate.timer
journalctl --user -u rice-first-run.service -b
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

## 8. Plugin Noctalia

Plugin di-vendor di:

```
~/.local/share/noctalia/plugins/
├── clock/
├── tasks/
├── sysinfo/
├── media-progress/
├── battery-widget/      # yocraft/battery-widget 2.1.0
└── todo/                # nightwatch75/todo 1.2.2
```

Noctalia memindai folder itu sebagai source **local**. ID plugin tetap
`local/clock`, `yocraft/battery-widget`, dan seterusnya; source local menang
atas source git kalau ada ID yang sama.

Auto-update dimatikan di `config.toml`:

```toml
[plugins]
auto_update = "none"
enabled = [
    "yocraft/battery-widget",
    "nightwatch75/todo",
    "local/tasks",
    "local/clock",
    "local/sysinfo",
    "local/media-progress",
]
```

Untuk update manual, ganti isi folder plugin lalu restart Noctalia:

```bash
systemctl --user restart noctalia.service
```

Cek manifest:

```bash
noctalia plugins lint ~/.local/share/noctalia/plugins/todo
```

---

## 9. btop dan app lain

`btop` memakai template `home/.config/noctalia/templates/btop.theme` yang
dirender ke `~/.config/btop/themes/noctalia.theme`. `btop.conf` hanya
menunjuk `color_theme = "noctalia"`.

App lain mengikuti pola yang sama: config app menyimpan path/opsi, warna
berasal dari template. Kalau menambah app baru, buat template user dan daftarkan
di `templates.toml`, jangan menyalin nilai hex ke config app.

---

## 10. Fish dan PATH

`home/.config/fish/config.fish`:

- memuat config CachyOS **hanya kalau file itu ada**;
- menambahkan `~/.local/bin` ke PATH;
- menambahkan `~/.kilo/bin` hanya kalau folder itu ada.

Tidak ada path user yang di-hardcode. Untuk menambah tool pribadi, tambahkan
pengecekan folder seperti contoh di atas.

---

## 11. Mengedit dan memvalidasi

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
- `noctalia config validate`;
- `noctalia plugins lint`;
- tidak ada path user hardcoded;
- tidak ada referensi tool lama;
- executable bit;
- layout widget untuk 1080p, 1440p, dan portrait;
- dry-run installer.

Kalau mengedit config yang sedang dipakai, jalankan `bootstrap.sh --copy` lagi
atau `--link` sejak awal. Untuk config niri, `niri msg action load-config-file`
cukup; untuk Noctalia, `noctalia msg config-reload`.
