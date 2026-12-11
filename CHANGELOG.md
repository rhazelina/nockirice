# Changelog

Format mengikuti [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Versi memakai [Semantic Versioning](https://semver.org/).

---

## [2.4.0] — 2026-12-12

### Ditambahkan

- Menu popup Waybar via fuzzel (adaptasi Low-Spec-Niri-Dotfiles): WiFi,
  Bluetooth, dan power menu dengan konfirmasi — menggantikan klik modul
  yang membuka terminal.
- Menu perintah keyboard-first `Mod+ALT+K` (`rice-menu`): monitor,
  workspace, media, screenshot, tampilan, dan sesi.
- Gestures niri: seret jendela ke tepi layar untuk menggulir kolom dan
  berpindah workspace (`dnd-edge-view-scroll`, `dnd-edge-workspace-switch`).
- Indikator Caps Lock di greeter SDDM (QML `keyboard.capsLock`).
- Efek blur lock screen via swaylock-effects (`effect-blur`,
  `effect-scale` di template matugen swaylock).
- Tray drawer Waybar: ikon tray tersembunyi di balik tombol expand.

### Diperbaiki

- Blok `cursor` duplikat di `input.kdl` dihapus (yang aktif di
  `misc.kdl`); `warp-mouse-to-focus` berada di dalam blok `input{}` —
  penempatan yang benar di niri 26.04.
- Status nightlight dibaca dari proses gammastep yang hidup, bukan
  file state (tidak basi melewati reboot).
- Spawn Waybar ditunda dua detik melewati pergantian mode HDMI saat
  boot, dan autostart mulai unit service secara eksplisit.

---

## [2.3.0] — 2026-12-11

### Ditambahkan

- Modul Waybar cuaca (wttr.in, cache 30 menit), updates pacman+AUR
  (interval 15 menit, klik membuka terminal update), dan CPU/RAM native.
- GUI notifikasi swaync: panel riwayat, toggle Do Not Disturb, dan slider
  volume di control center; style dari template matugen `swaync.css`.

### Diubah

- Notifikasi: mako digantikan swaync. Unit mako dinonaktifkan dan tetap
  tersedia sebagai fallback; modul notifikasi Waybar memakai
  `swaync-client -swb` (klik kiri panel, klik kanan DND).

### Diperbaiki

- Config swaync: `timeout` memakai int tunggal (format objek ditolak
  swaync 0.12.7); widget backlight dibuang karena util-nya error di
  0.12.7 (slider kecerahan tetap ada di bar).
- Autostart mulai unit secara eksplisit; spawn Waybar ditunda melewati
  pergantian mode HDMI saat boot.
- Status nightlight dibaca dari proses gammastep yang hidup, bukan file
  state yang bisa basi melewati reboot.

---

## [2.2.0] — 2026-12-11

### Ditambahkan

- Menu popup Waybar via fuzzel (adaptasi Low-Spec-Niri-Dotfiles): WiFi
  (scan/connect/disconnect/saved), Bluetooth (scan/pair/connect/remove),
  dan power menu dengan konfirmasi — menggantikan klik modul yang membuka
  terminal. Tombol Lock memakai `swaylock` langsung.
- Gestures niri: seret jendela ke tepi layar untuk menggulir kolom
  (`dnd-edge-view-scroll`) dan berpindah workspace di overview
  (`dnd-edge-workspace-switch`).

### Diperbaiki

- Blok `cursor` duplikat di `input.kdl` dihapus; yang aktif adalah blok
  di `misc.kdl`. `warp-mouse-to-focus` tetap di dalam blok `input{}`.

---

## [2.1.0] — 2026-12-11

### Ditambahkan

- Tema terminal statis Gruvbox: Alacritty memakai `themes/gruvbox.toml`,
  prompt fish Pure berwarna Gruvbox, dan fastfetch tree-style dengan
  swatch statis. Template matugen Alacritty dinonaktifkan (bisa diaktifkan
  lagi untuk tema dinamis mengikuti wallpaper).
- Modul Waybar `custom/idle` (caffeine: jeda/lanjut swayidle) dan
  `custom/nightlight` (gammastep 4200K).
- Dua monitor eksplisit di `display.kdl`: HDMI-A-1 100 Hz di kiri,
  laptop eDP-1 60 Hz di kanan, skala sama agar kursor menyeberang mulus.
  Keybind `Mod+Alt+Shift+Left/Right` memindahkan workspace antar monitor.
- Cursor: tema `capitaine-cursors` eksplisit dan `warp-mouse-to-focus`.

### Diubah

- Mesin pengembangan mengadopsi model repo: unit `mako`/`swaybg`/
  `rice-first-run` enabled, grup `noctalia-greeter` aktif, tema SDDM
  root-owned terpasang. Terverifikasi pasca-reboot: `rice-doctor`
  0 gagal, 0 warning.
- Hook sinkronisasi warna-kunci fastfetch di `palette-generate` dicabut
  karena tema terminal kini statis.
- Tabel keybind di README/CONFIG sesuai binding asli (launcher
  `Mod+Ctrl+Return`, lock `Mod+Alt+L`).

### Diperbaiki

- Autostart mulai unit secara eksplisit; `graphical-session.target`
  menolak manual start di sistem ini.
- Spawn Waybar ditunda dua detik melewati pergantian mode HDMI saat boot.
- Status nightlight dibaca dari proses gammastep yang hidup (bukan file
  state), jadi tidak basi melewati reboot.

---

## [2.0.0] — 2026-12-11

Migrasi shell: Noctalia digantikan Waybar, palet kini dirender matugen.
Desktop lama tetap bisa dipulihkan dari tag `v1.1.0`.

### Ditambahkan

- Waybar horizontal: workspaces niri, launcher/wallpaper/power, mpris,
  jam+kalender, tray, jaringan, bluetooth, audio, backlight, baterai, dan
  tombol notifikasi (DND mako) — style pill dari `colors.css`.
- `palette-generate`: mesin palet berbasis matugen (`scheme-content`)
  dengan output identik format lama (`theme-tokens.json`,
  `Wallpaper.json`, semua render app, hook fastfetch & swaylock).
- Template matugen untuk GTK3/4, Qt5/6, Alacritty, niri, Waybar, fuzzel,
  mako, swaylock, Vesktop, dan btop.
- Entri galeri README diperbarui dengan screenshot Waybar/WALL.jpg.

### Diubah

- `wallpaper-rotate` memanggil `palette-generate`; `rice-first-run`
  me-render palet lalu meminta Waybar muat ulang (`SIGUSR2`).
- `mem-mode hemat` kini juga menutup Altus dan Spotify bila dipanggil user.
- Installer, `tests/validate.sh`, dan `rice-doctor` memakai Waybar/matugen
  sebagai ganti Noctalia; `systemd-oomd` di-enable installer.
- Launcher Altus (desktop & fish) memakai `--disable-gpu` lewat wrapper
  `altus-launcher` untuk menghemat memori iGPU bersama.

### Dihapus

- Shell Noctalia: bar, desktop widgets, dan semua config/plugin/state-nya
  dari repo (tersimpan di tag `v1.1.0`).
- `noctalia-palette`, `rice-display-setup`, unit `noctalia.service`, tes
  layout widget di validator, dan screenshot `widgets.webp`.
- Keybind toggle/edit desktop widgets (`Mod+Shift+D`, `Mod+Alt+D`).
- Audio visualizer dan clipboard internal Noctalia (sudah di 1.1.0,
  kini ikut hilang bersama shell-nya); cliphist via `Mod+V` tetap jalur
  clipboard satu-satunya.

### Diperbaiki

- Bug format warna 8-digit pada template hasil konversi (mako/swaylock/
  niri kehilangan `#`) — diverifikasi via `makoctl reload` bersih dan
  `niri validate`.
- CPU idle shell: Waybar 0,37% core terukur saat idle (Noctalia
  widgets-sembunyi sebelumnya 1,0%, widgets-tampil 2,1%); niri turun ke
  0,25% tanpa render widget/visualizer.

---

## [1.1.0] — 2026-12-11

Efisiensi desktop, fastfetch retro pixel, font SDDM yang terbaca, dan
dokumentasi yang diselaraskan dengan kondisi live. Screenshot suite diambil
ulang dari wallpaper WALL.jpg.

### Ditambahkan

- Fastfetch retro pixel: logo blok bulan sabit + CACHYOS, kunci modul pendek
  (OS/HOST/KERN/UPTIME/SHELL/WM/TERM/CPU/GPU/MEM/DISK/BATT/LOCALE), warna
  kunci dari aksen palet aktif, dan swatch palet lewat `fastfetch-palette`.
  Alias fish `ff`. Hook di `noctalia-palette` menyinkronkan warna kunci
  setiap ganti wallpaper.
- Galeri "Tampilan" di README: desktop widgets, terminal fastfetch,
  launcher, notifikasi, dan layar login SDDM.
- `system/setup-system.sh` kini meng-enable `systemd-oomd` sebagai pagar
  OOM (preset CachyOS adalah `disabled`).

### Diubah

- SDDM: hierarki font diperbesar berbasis skala responsif
  (`uiScale = tinggi/1080`, dijepit 0.8–1.5) — jam 84→100, tanggal
  15/11→20/14, teks kartu 10–14→12–17, kartu 360→408. Kanji lebih terang,
  tanggal Indonesia memakai `onSurfaceVariant` penuh, tombol reveal sandi
  diberi label "Tampil"/"Sembunyi", label daya dielide agar tidak overflow.
- README, `docs/SDDM.md`, dan `docs/CONFIG.md`: klaim service systemd dan
  keamanan SDDM diselaraskan dengan kondisi live. Installer memasang model
  service + root-owned; mesin pengembangan masih memakai spawn-at-startup
  dan folder tema milik user — dicatat eksplisit sebagai status, bukan
  diklaim sudah bermigrasi.

### Dihapus

- Audio visualizer dari bar dan desktop widget. CPU idle Noctalia terukur
  turun dari ±3,4% menjadi ±1,0% core (widgets sembunyi) dan ±5,3% menjadi
  ±2,1% (widgets tampil).
- Clipboard internal Noctalia (`clipboard_enabled=false`); cliphist lewat
  `Mod+V` adalah satu-satunya jalur riwayat clipboard.
- AnyDesk dicabut total: paket `anydesk-bin` dihapus dari daftar paket,
  service `anydesk.service` dimatikan, autostart entry dihapus dari repo
  dan mesin.

### Diperbaiki

- `tests/validate.sh` hijau penuh (85/85): SC2337 di `control-center`,
  `rice-doctor`, dan `setup-system.sh`; path absolut `wallpaper-picker` di
  config Noctalia diganti nama perintah (PATH sesi sudah memuat
  `~/.local/bin`).
- `noctalia-palette`: versi repo hasil restrukturisasi digabungkan dengan
  hook fastfetch tanpa kehilangan perbaikan mana pun (guard perintah,
  TMPDIR, perbaikan path gambar swaylock).
- `fastfetch-palette` ditulis ulang dalam bash agar lolos validator yang
  mengasumsikan semua file di `~/.local/bin` adalah skrip shell.

### Keamanan

- `systemd-oomd` di-enable installer sebagai pagar OOM untuk RAM 8 GB:
  aplikasi Electron yang menumpuk akan dimatikan secara terkendali sebelum
  sesi membeku.

---

## [1.0.0] — 2026-11-12

Rilis pertama yang self-contained dan bisa dipasang di mesin Arch/CachyOS
baru dengan satu `./install.sh`.

### Ditambahkan

- `install.sh` baru: preflight Arch-only, pemisahan paket inti/apps/AUR,
  bootstrap, wallpaper default, palet, setup sistem, enable service user,
  dan verifikasi akhir.
- `uninstall.sh` untuk mencopot file rice, tema SDDM, dan grup tanpa
  menghapus paket atau data pribadi.
- `packages/apps.txt` dan `packages/aur.txt` sebagai daftar opsional yang
  terpisah dari paket inti.
- `rice-display-setup`: penata layout widget desktop yang membaca
  `niri msg --json outputs` dan mendukung landscape, portrait, 1080p, 1440p,
  serta resolusi lain tanpa nama output hardcoded.
- `rice-first-run`: persiapan login pertama dan adaptasi layout setiap login.
- `rice-doctor`: pemeriksaan cepat config, palet, plugin, service, SDDM, dan
  layanan sistem.
- Systemd user unit: `noctalia.service`, `mako.service`, `swaybg.service`,
  `rice-first-run.service`, `wallpaper-rotate.service`, dan
  `wallpaper-rotate.timer`.
- Enam plugin Noctalia di-vendor di `~/.local/share/noctalia/plugins/`:
  `local/clock`, `local/tasks`, `local/sysinfo`, `local/media-progress`,
  `yocraft/battery-widget` 2.1.0, dan `nightwatch75/todo` 1.2.2.
- Template `btop` agar tema btop mengikuti palet.
- `docs/INSTALL.md`, `docs/CONFIG.md`, `docs/SDDM.md`,
  `docs/TROUBLESHOOTING.md`, dan `docs/OPTIONAL.md`.
- `tests/validate.sh` dengan fixture monitor 1080p, 1440p, dan portrait.
- `LICENSE` (MIT) dan `THIRD_PARTY_NOTICES.md`.
- CI Arch Linux untuk menjalankan validasi repo.

### Diubah

- Repo sekarang menargetkan **Arch Linux dan CachyOS**; distro lain ditolak
  dengan pesan yang jelas.
- `bootstrap.sh` mendukung `--only home|system`, backup otomatis, pembersihan
  state JSON Noctalia lama, dan pembuatan folder runtime.
- `noctalia-palette` menangani path btop/swaylock, file sementara, validasi,
  dan menambahkan baris `image=` ke config swaylock kalau belum ada.
- `wallpaper-rotate` mendukung `--next`, `--prev`, `--random`, `--set`,
  `--current`, `--lock-only`, dan `--dry-run`; sinkron SDDM langsung tanpa
  hook terpisah.
- `control-center` memakai `noctalia-palette`, punya guard perintah, dan
  entri baru untuk doctor/display.
- Config niri tidak lagi memuat output atau path user hardcoded; autostart
  memakai `graphical-session.target`; keybind memakai `spawn-sh` dan
  `$HOME`.
- Alacritty tidak lagi menyimpan warna statis; warna berasal dari template
  Noctalia.
- Fish config memuat config CachyOS hanya kalau ada dan memakai
  `~/.local/bin` tanpa path absolut.
- `packages/rice.txt` diperluas menjadi dependensi inti yang lengkap;
  `packages/explicit.txt` diberi header referensi dan tidak pernah dibaca
  installer.
- `sddm-theme-sync` menulis lewat `cat >` agar owner/mode group-writable
  tidak berubah.
- `system/setup-system.sh` membuat grup `noctalia-greeter`, memasang tema
  root-owned, mengatur dua file group-writable, mendaftarkan tema, dan
  menjalankan sinkron pertama dengan grup yang baru.
- README ditulis ulang dalam bahasa Indonesia dengan alur instalasi, service,
  keybind, struktur repo, dan lisensi yang akurat.

### Dihapus

- `ns`, `nocatoo`, `noctoprevi`, `archpurge`, dan `fixwall` dari inti rice.
  Tool ini bersifat pribadi/eksternal dan didokumentasikan di
  `docs/OPTIONAL.md`.
- `install-sddm-theme` dan `sddm-theme-wallpaper-hook`; fungsinya sudah
  digabung ke `setup-system.sh` dan `sddm-theme-sync`.
- State JSON Noctalia lama (`settings.json`, `plugins.json`, `colors.json`)
  dan `palettes/Monet.json`.
- Autostart `wayvnc`; remote access didokumentasikan sebagai opsional.
- Plugin `polkit-agent` dari Noctalia; `polkit-gnome` menjadi satu-satunya
  agen polkit.
- `docs/CHANGES.md` yang berisi catatan mesin lama; diganti oleh changelog
  ini.

### Diperbaiki

- Layout widget tidak lagi bergantung pada nama output atau resolusi mesin
  pengembang.
- `rice-display-setup` mendukung tipe widget `local/clock:clock` maupun
  `clock`, dan idempoten saat dijalankan berulang.
- Palet dan lock screen tidak lagi memakai path `/home/<user>` hardcoded.
- Sinkron tema SDDM tidak lagi mencoba `chmod` file root-owned dari sesi
  user.
- Service user tidak lagi bergantung pada autostart niri untuk Noctalia,
  mako, swaybg, dan first-run.
- Pemeriksaan grup di installer memakai `getent group`, bukan grup proses
  yang sedang berjalan.

### Keamanan

- Kode tema SDDM (`Main.qml`, metadata, font) root-owned dan tidak bisa
  ditulis dari sesi user.
- Hanya `wallpaper.jpg` dan `theme.conf` yang group-writable lewat grup
  `noctalia-greeter`.
- Background login di-*bake* ke `/var/lib/noctalia-greeter`, bukan dibaca
  dari home user yang bermode `0700`.
- Auto-update plugin dimatikan agar supply chain plugin tidak berubah diam-
  diam.

### Catatan kompatibilitas

Diuji pada:

| Komponen | Versi |
|---|---|
| niri | 26.04 |
| Noctalia | 5.3.0 |
| SDDM | 0.21.0 |
| fish | 4.9.3 |
| CachyOS | rolling, November 2026 |

Noctalia 5 menyimpan override GUI di `~/.local/state/noctalia/settings.toml`.
File itu menang atas config repo. Gunakan `--reset-noctalia-state` kalau ingin
layout repo dipakai di mesin yang sebelumnya sudah memakai Noctalia.

`packages/explicit.txt` adalah snapshot mesin lama dan **bukan** daftar
instalasi. Jangan pasang otomatis.
