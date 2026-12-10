# Changelog

Format mengikuti [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Versi memakai [Semantic Versioning](https://semver.org/).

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
