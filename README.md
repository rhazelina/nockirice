# rice — Arch / CachyOS · niri · Noctalia

Dotfiles lengkap untuk **Arch Linux** dan **CachyOS** dengan compositor
**niri** dan shell **Noctalia**. Satu sumber warna: palet Material 3 yang
diturunkan dari wallpaper aktif. Ganti wallpaper, seluruh desktop ikut berubah
— bar, terminal, launcher, notifikasi, lock screen, sampai layar login SDDM.

<p align="center">
  <img src="docs/screenshots/desktop.webp" alt="Desktop niri + Noctalia" width="880">
</p>

Repo ini sengaja dibuat **self-contained**: plugin Noctalia, tema SDDM, font,
template warna, dan skrip runtime ikut disimpan di sini. Mesin baru cukup
menjalankan satu perintah.

---

## Fitur

- **Satu palet untuk semua app.** `noctalia-palette` menurunkan palet dari
  wallpaper, lalu Noctalia merender ulang template GTK, Qt, Alacritty, niri,
  mako, fuzzel, btop, swaylock, dan lainnya.
- **Fastfetch retro pixel.** Logo piksel bulan sabit + CACHYOS, kunci modul
  pendek, dan swatch palet aktif yang ikut berubah tiap ganti wallpaper
  (`fastfetch-palette`). Jalankan dengan `ff`.
- **Widget desktop adaptif.** `rice-display-setup` membaca output niri dan
  menata ulang widget untuk monitor landscape, portrait, 1080p, 1440p, atau
  resolusi lain. Tidak ada nama output atau resolusi yang di-hardcode.
- **SDDM kustom.** Tema QML sendiri (jam retro DotGothic, kanji 現在時刻,
  tanggal Jepang + Indonesia, skala font responsif). Installer memasangnya
  root-owned; hanya `wallpaper.jpg` & `theme.conf` yang group-writable
  (grup `noctalia-greeter`) sehingga bisa diperbarui tanpa sudo. Mesin
  pengembangan repo ini masih memakai model lama (direktori milik user) —
  lihat [docs/SDDM.md](docs/SDDM.md).
- **Service systemd user.** Unit Noctalia, mako, swaybg, first-run, dan
  timer rotasi wallpaper tersedia dan di-enable installer — bisa di-restart
  dan dicek sendiri-sendiri. Di mesin pengembangan, noctalia & mako masih
  dijalankan `spawn-at-startup` niri (unit tersedia, belum dimigrasi).
- **Installer idempoten.** Paket dipisah core/apps/AUR. `explicit.txt` hanya
  referensi mesin lama dan tidak pernah dipasang otomatis.
- **Dokumentasi dan tes.** Ada `tests/validate.sh`, fixture monitor, dan CI
  Arch Linux.

---

## Tampilan

Desktop widgets di workspace kosong — jam, cuaca, kalender, media, tasks,
monitor sistem, baterai, dan volume, semua memakai palet wallpaper aktif.

<p align="center">
  <img src="docs/screenshots/widgets.webp" alt="Desktop widgets Noctalia" width="880">
</p>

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
          │  noctalia-palette
          ▼
  ~/.config/noctalia/palettes/Wallpaper.json     Material 3, m3-content, dark
          │
          │  noctalia msg templates-apply
          ▼
  ┌──────────────────────────────────────────────────────────┐
  │ GTK 3/4 · Qt5/6 · Alacritty · niri · mako · fuzzel       │
  │ btop · swaylock · Vesktop                                │
  └──────────────────────────────────────────────────────────┘
          │
          │  sddm-theme-sync  (blur + dim wallpaper, theme.conf)
          ▼
  /var/lib/noctalia-greeter/themes/noctalia/     layar login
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
│   ├── .config/                  # niri, Noctalia, Alacritty, fuzzel, mako,
│   │                             # swaylock, GTK, Qt, fish, fastfetch, btop, systemd user
│   ├── .local/bin/               # skrip runtime rice
│   └── .local/share/
│       ├── noctalia/plugins/     # plugin Noctalia yang di-vendor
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

Unit berikut adalah yang dipasang dan di-enable installer di mesin baru.
Di mesin pengembangan saat ini noctalia & mako masih `spawn-at-startup`,
`swaybg.service` distart niri, dan `wallpaper-rotate.timer` aktif — migrasi
penuh ke unit menunggu pembahasan stabilitas terpisah.

| Unit | Fungsi |
|---|---|
| `noctalia.service` | bar, widget desktop, launcher |
| `mako.service` | notifikasi |
| `swaybg.service` | daemon wallpaper |
| `rice-first-run.service` | first-run + adaptasi layout monitor setiap login |
| `wallpaper-rotate.timer` | rotasi wallpaper harian |

Service lain yang dijalankan niri saat startup: `swayosd-server`,
`polkit-gnome`, `swayidle`, dan `wl-paste` untuk cliphist.

---

## Keybind penting

| Keybind | Aksi |
|---|---|
| `Mod+Space` | launcher (fuzzel) |
| `Mod+Return` | terminal (Alacritty) |
| `Mod+Shift+C` | control center |
| `Mod+Shift+W` | pilih wallpaper |
| `Mod+Ctrl+W` | wallpaper berikutnya |
| `Mod+Shift+M` | mode hemat memori |
| `Mod+Ctrl+M` | status memori |
| `Mod+Shift+D` | toggle desktop widgets |
| `Mod+Alt+D` | edit layout desktop widgets |
| `Mod+Shift+L` | lock screen |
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
- Tool lama seperti `ns`, `nocatoo`, `noctoprevi`, `archpurge`, dan `fixwall`
  tidak termasuk rice ini. Kalau masih dipakai, pasang dan rawat terpisah —
  lihat [docs/OPTIONAL.md](docs/OPTIONAL.md).
- Auto-update plugin Noctalia dimatikan supaya tampilan reproducible. Update
  manual kalau memang mau.
- `systemd-oomd` di-enable installer sebagai pagar OOM. Preset CachyOS
  adalah `disabled`, jadi jangan diasumsikan aktif hanya karena memakai
  CachyOS — terutama penting di RAM 8 GB.
- Diuji pada niri 26.04, Noctalia 5.3.0, SDDM 0.21, dan fish 4.9 di CachyOS.
  `./install.sh` tetap menjalankan `niri validate` dan
  `noctalia config validate` supaya ketahuan kalau versi baru berubah.

---

## Lisensi

Kode dan konfigurasi repo ini: MIT — lihat [LICENSE](LICENSE).

Plugin pihak ketiga, font DotGothic16, dan komponen lain punya lisensi
masing-masing. Lihat [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
