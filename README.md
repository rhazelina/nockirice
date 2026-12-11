# rice — Arch / CachyOS · niri · Waybar

Dotfiles lengkap untuk **Arch Linux** dan **CachyOS** dengan compositor
**niri** dan bar **Waybar**. Satu sumber warna: palet Material 3 yang
diturunkan **matugen** dari wallpaper aktif. Ganti wallpaper, seluruh desktop
ikut berubah — bar, terminal, launcher, notifikasi, lock screen, sampai
layar login SDDM.

<p align="center">
  <img src="docs/screenshots/desktop.webp" alt="Desktop niri + Noctalia" width="880">
</p>

Repo ini sengaja dibuat **self-contained**: plugin Noctalia, tema SDDM, font,
template warna, dan skrip runtime ikut disimpan di sini. Mesin baru cukup
menjalankan satu perintah.

---

## Fitur

- **Satu palet untuk semua app.** `palette-generate` (matugen) menurunkan
  palet dari wallpaper, lalu me-render ulang template GTK, Qt, Alacritty,
  niri, Waybar, mako, fuzzel, btop, swaylock, dan lainnya.
- **Fastfetch retro pixel.** Logo piksel bulan sabit + CACHYOS, kunci modul
  pendek, dan swatch palet aktif yang ikut berubah tiap ganti wallpaper
  (`fastfetch-palette`). Jalankan dengan `ff`.
- **Bar Waybar yang mengikuti palet.** Modul workspaces niri, tray, mpris,
  jaringan, audio, backlight, baterai, dan notifikasi (DND mako) dengan
  style pill dari variabel warna `colors.css` hasil render matugen.
- **SDDM kustom.** Tema QML sendiri (jam retro DotGothic, kanji 現在時刻,
  tanggal Jepang + Indonesia, skala font responsif). Installer memasangnya
  root-owned; hanya `wallpaper.jpg` & `theme.conf` yang group-writable
  (grup `noctalia-greeter`) sehingga bisa diperbarui tanpa sudo. Mesin
  pengembangan repo ini masih memakai model lama (direktori milik user) —
  lihat [docs/SDDM.md](docs/SDDM.md).
- **Service systemd user.** Unit mako, swaybg, first-run, dan timer rotasi
  wallpaper tersedia dan di-enable installer — bisa di-restart dan dicek
  sendiri-sendiri. Waybar dan daemon kecil lain dijalankan
  `spawn-at-startup` dari niri.
- **Installer idempoten.** Paket dipisah core/apps/AUR. `explicit.txt` hanya
  referensi mesin lama dan tidak pernah dipasang otomatis.
- **Dokumentasi dan tes.** Ada `tests/validate.sh`, fixture monitor, dan CI
  Arch Linux.

---

## Tampilan

Terminal dengan fastfetch retro pixel — logo blok bulan sabit + CACHYOS,
kunci modul pendek, dan swatch palet aktif di baris PALETTE.

<p align="center">
  <img src="docs/screenshots/terminal.webp" alt="Fastfetch retro pixel" width="880">
</p>

Launcher fuzzel dan notifikasi mako:

<p align="center">
  <img src="docs/screenshots/launcher.webp" alt="Launcher fuzzel" width="560">
</p>

<p align="center">
  <img src="docs/screenshots/notification.webp" alt="Notifikasi mako" width="880">
</p>

Layar login SDDM kustom — jam DotGothic, kanji 現在時刻, tanggal Jepang +
Indonesia, dengan skala font responsif:

<p align="center">
  <img src="docs/screenshots/sddm.webp" alt="Layar login SDDM noctalia" width="880">
</p>

---

## Persyaratan

- Arch Linux atau CachyOS (distro lain ditolak dengan pesan jelas).
- User biasa dengan akses `sudo`. Jangan jalankan installer sebagai root.
- Koneksi internet untuk mengambil paket.
- Partisi/systemd yang normal (installer memakai `systemctl`, `chsh`, dan SDDM).

Kalau memakai laptop dengan hybrid GPU atau monitor eksternal, niri akan
memakai mode preferred masing-masing monitor. Override manual bisa ditambahkan
di `~/.config/niri/cfg/display.kdl` (contohnya sudah ada, dalam komentar).

---

## Instalasi cepat

```bash
git clone git@github.com:rhazelina/nockirice.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

Installer berjalan berurutan:

| Tahap | Isi |
|---|---|
| 1 | preflight: Arch-based, bukan root, `pacman`, `sudo`, struktur repo |
| 2 | paket inti (`packages/rice.txt`), aplikasi opsional (`apps.txt`), AUR opsional (`aur.txt`) |
| 3 | salin dotfiles ke `$HOME` dengan backup otomatis |
| 4 | siapkan wallpaper default, palet, dan gambar lock screen |
| 5 | setup sistem via sudo: grup, tema SDDM, service, systemd-oomd, fish |
| 6 | enable systemd user service |
| 7 | verifikasi config, palet, font, tema, dan service |

Opsi yang sering dipakai:

```bash
./install.sh --dry-run                 # simulasi, tidak mengubah apa pun
./install.sh --link                    # symlink ke repo, enak untuk mengedit
./install.sh --no-packages             # mesin sudah lengkap
./install.sh --no-apps                 # lewati aplikasi GUI opsional
./install.sh --no-aur                  # lewati paket AUR
./install.sh --no-system               # lewati langkah sudo
./install.sh --reset-noctalia-state    # backup + hapus state Noctalia lama
./install.sh --yes                     # tanpa konfirmasi
```

`--reset-noctalia-state` diperlukan kalau dulu pernah memakai Noctalia dan
ingin layout dari repo dipakai. Tanpa opsi itu, state lama di
`~/.local/state/noctalia/settings.toml` menang atas config repo.

### Setelah installer selesai

1. Logout lalu login ulang (atau reboot) supaya grup `noctalia-greeter` dan
   service user aktif.
2. Taruh gambar di `~/Pictures/Wallpaper/` kalau ingin wallpaper sendiri.
3. Ganti wallpaper kapan saja:

   ```bash
   wallpaper-rotate --next
   wallpaper-picker
   ```

4. Kalau ada yang aneh:

   ```bash
   rice-doctor
   ```

Tes layar login tanpa reboot:

```bash
timeout 8 sddm-greeter --test-mode --theme /var/lib/noctalia-greeter/themes/noctalia
```

---

## Cara kerja warna

```
  ~/Pictures/Wallpaper/*
          │
          │  palette-generate (matugen, scheme-content)
          ▼
  ~/.local/state/noctalia/theme-tokens.json     Material 3 lengkap (dark+light)
          │
          ├──► ~/.config/noctalia/palettes/Wallpaper.json   16 role (kompatibilitas)
          │
          └──► matugen merender semua template
                    ├── GTK 3/4 · Qt5/6 · Alacritty · niri · Waybar
                    ├── mako · fuzzel · btop · swaylock · Vesktop
                    └── SDDM (via sddm-theme-sync: blur + theme.conf)
```

`$HOME` biasanya bermode `700`, jadi user `sddm` tidak bisa membacanya.
Karena itu background login di-*bake* ke `/var/lib/noctalia-greeter/`
(world-readable), bukan dibaca langsung dari home user.

---

## Struktur repo

```
.
├── install.sh                    # instalasi otomatis penuh
├── uninstall.sh                  # copot file rice (paket tidak dihapus)
├── bootstrap.sh                  # pasang file $HOME atau setup sistem
├── packages/
│   ├── rice.txt                  # paket inti
│   ├── apps.txt                  # aplikasi GUI opsional
│   ├── aur.txt                   # aplikasi AUR opsional
│   ├── explicit.txt              # snapshot mesin lama — referensi saja
│   └── install-packages.sh
├── system/
│   └── setup-system.sh           # grup, SDDM, service, fish (sudo)
├── home/
│   ├── .config/                  # niri, Waybar, matugen, Alacritty, fuzzel,
│   │                             # mako, swaylock, GTK, Qt, fish, fastfetch, systemd user
│   ├── .local/bin/               # skrip runtime rice
│   └── .local/share/
│       └── noctalia-greeter/     # tema SDDM + font + OFL
├── tests/
│   ├── validate.sh
│   └── fixtures/                 # output niri untuk tes layout
├── docs/
│   ├── INSTALL.md
│   ├── CONFIG.md
│   ├── SDDM.md
│   ├── TROUBLESHOOTING.md
│   ├── OPTIONAL.md
│   └── screenshots/
├── CHANGELOG.md
├── THIRD_PARTY_NOTICES.md
└── LICENSE
```

---

## Service systemd user

Unit berikut di-enable installer di mesin baru. Waybar dan swaync tidak
memakai unit: keduanya dijalankan `spawn-at-startup` dari niri. Di mesin
pengembangan swaybg distart niri dan timer aktif; unit mako tersedia
sebagai fallback bila swaync tidak dipakai.

| Unit | Fungsi |
|---|---|
| `swaybg.service` | daemon wallpaper |
| `rice-first-run.service` | first-run + adaptasi layout monitor setiap login |
| `wallpaper-rotate.timer` | rotasi wallpaper harian |

Waybar (bar), swaync (notifikasi), dan service lain yang dijalankan niri saat startup: `swayosd-server`,
`polkit-gnome`, `swayidle`, dan `wl-paste` untuk cliphist.

---

## Keybind penting

| Keybind | Aksi |
|---|---|
| `Mod+Ctrl+Return` | launcher (fuzzel) |
| `Mod+Return` | terminal (Alacritty) |
| `Mod+Shift+C` | control center |
| `Mod+Shift+W` | pilih wallpaper |
| `Mod+Ctrl+W` | wallpaper berikutnya |
| `Mod+Shift+M` | mode hemat memori |
| `Mod+Ctrl+M` | status memori |
| `Mod+Alt+L` | lock screen |
| `Mod+Alt+K` | menu perintah (rice-menu) |
| `Mod+V` | riwayat clipboard |

Daftar lengkap ada di `home/.config/niri/cfg/keybinds.kdl`.

---

## Dokumentasi

- [Instalasi dan pemasangan manual](docs/INSTALL.md)
- [Konfigurasi, palet, service, dan layout monitor](docs/CONFIG.md)
- [Model keamanan dan perawatan tema SDDM](docs/SDDM.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)
- [Aplikasi dan tool opsional](docs/OPTIONAL.md)
- [Catatan perubahan](CHANGELOG.md)

---

## Catatan

- `packages/explicit.txt` adalah snapshot `pacman -Qe` dari mesin lama. Isinya
  termasuk kernel, driver, dan aplikasi pribadi. **Jangan pasang otomatis.**
- Tool lama seperti `ns`, `nocatoo`, `noctoprevi`, `archpurge`, `fixwall`,
  `noctalia-palette`, dan `rice-display-setup` tidak termasuk rice ini
  (palet kini dari `palette-generate`/matugen). Kalau masih dipakai, pasang
  dan rawat terpisah — lihat [docs/OPTIONAL.md](docs/OPTIONAL.md).
- Wallpaper berganti otomatis tiap hari pukul 07:00 lewat
  `wallpaper-rotate.timer`; matikan timer itu bila ingin wallpaper tetap.
- `systemd-oomd` di-enable installer sebagai pagar OOM. Preset CachyOS
  adalah `disabled`, jadi jangan diasumsikan aktif hanya karena memakai
  CachyOS — terutama penting di RAM 8 GB.
- Diuji pada niri 26.04, Waybar 0.16, matugen 4.2, SDDM 0.21, dan fish 4.9 di CachyOS.
  `./install.sh` tetap menjalankan `niri validate` dan
  `noctalia config validate` supaya ketahuan kalau versi baru berubah.

---

## Lisensi

Kode dan konfigurasi repo ini: MIT — lihat [LICENSE](LICENSE).

Plugin pihak ketiga, font DotGothic16, dan komponen lain punya lisensi
masing-masing. Lihat [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
