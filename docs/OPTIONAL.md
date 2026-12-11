# Komponen opsional

Rice inti sengaja dijaga kecil dan self-contained. Dokumen ini mencatat hal-hal
yang **tidak** termasuk inti: aplikasi GUI, paket AUR, tool lama, remote
access, dan integrasi pribadi. Semuanya opsional; rice tetap berfungsi tanpa
salah satunya.

---

## 1. Aplikasi GUI opsional

`packages/apps.txt` berisi aplikasi yang dirujuk keybind atau `mimeapps.list`:

```
firefox
nautilus
pavucontrol
vlc
chromium
btop
fastfetch
xwayland-satellite
```

Pasang lewat installer (ditanya terpisah):

```bash
./install.sh            # jawab "ya" saat ditanya aplikasi opsional
./install.sh --no-apps  # lewati
```

Atau manual:

```bash
./packages/install-packages.sh --apps
```

`btop` dan `fastfetch` ada di `apps.txt` (opsional). Tema btop sudah
disiapkan; kalau tidak memasang btop, template itu tidak terpakai. Kalau tidak
butuh browser atau file manager tertentu, lewati saja — keybind tetap ada,
hanya perintahnya tidak ditemukan sampai aplikasinya dipasang.

---

## 2. Paket AUR opsional

`packages/aur.txt` berisi aplikasi yang tidak ada di repo resmi:

```
aionui-bin
android-studio
antigravity
antigravity-cli
antigravity-ide
flutter-bin
google-chrome
spotify
unionfs-fuse
vesktop
```

Installer **tidak** memasangnya otomatis. Butuh `paru` atau `yay`:

```bash
./packages/install-packages.sh --aur
```

atau:

```bash
paru -S --needed vesktop spotify
```

Catatan:

- Paket AUR tidak ditinjau oleh Arch. Baca `PKGBUILD` sebelum memasang.
- `vesktop` dipakai untuk integrasi Discord; template warnanya ada di
  `~/.config/noctalia/templates/`. Kalau tidak memakai Vesktop, template itu
  tidak berpengaruh.
- `anydesk-bin` dulu sempat disertakan dengan autostart `Hidden=true`,
  kini sudah dicabut total dari repo dan mesin pengembangan.
- `unionfs-fuse` hanya dibutuhkan kalau memakai overlay filesystem manual.

`packages/explicit.txt` **bukan** daftar opsional. Itu snapshot `pacman -Qe`
dari mesin pengembang, termasuk kernel, driver, dan paket pribadi. Jangan
pernah memasangnya otomatis. Installer tidak membacanya.

---

## 3. Tool lama yang tidak lagi disertakan

Repo ini dulu memuat beberapa wrapper pribadi. Semuanya sudah dihapus dari
inti karena tidak self-contained, menunjuk ke folder di luar repo, atau
menggantikan fungsi yang sekarang sudah ada di skrip rice.

| Tool lama | Dulu apa | Status | Pengganti di rice |
|---|---|---|---|
| `ns` | wrapper ke `~/.local/share/noctalia-suite/ns` | dihapus | tidak ada; pakai perintah Noctalia langsung |
| `nocatoo` | wrapper ke `~/.local/share/nocatoo/nocatoo` | dihapus | tidak ada; tool terpisah |
| `noctoprevi` | CLI pribadi (`start`, `stop`, `toggle`, `next`, `prev`, `status`, `doctor`) | dihapus | `wallpaper-rotate`, `wallpaper-picker` |
| `archpurge` | tool pembersih paket/cache Arch | dihapus | `pacman -Sc`, `pacman -Rns` manual |
| `fixwall` | "Noctalia QuickShell Fixer" | dihapus | `noctalia-palette`, `rice-doctor` |

Kalau masih membutuhkan salah satunya, rawat di repo terpisah dan letakkan
wrapper di `~/.local/bin`. Jangan menambahkan path absolut atau asumsi mesin
lama ke repo ini. Untuk tool yang hanya menunjuk folder eksternal, pola yang
aman:

```bash
#!/usr/bin/env bash
set -euo pipefail
tool_dir="${XDG_DATA_HOME:-$HOME/.local/share}/nama-tool"
[ -x "$tool_dir/bin/nama-tool" ] || {
    echo "nama-tool tidak terpasang di $tool_dir" >&2
    exit 1
}
exec "$tool_dir/bin/nama-tool" "$@"
```

---

## 4. Remote access (wayvnc)

Autostart `wayvnc` sudah dihapus dari rice. Membuka VNC tanpa autentikasi dan
tanpa binding lokal adalah risiko keamanan. Kalau memang butuh akses jarak
jauh, pasang dan jalankan manual:

```bash
sudo pacman -S wayvnc
```

Konfigurasi minimal yang aman:

```ini
# ~/.config/wayvnc/config
address=127.0.0.1
port=5900
enable_auth=true
username=namauser
password=...
```

Jalankan hanya saat dibutuhkan:

```bash
wayvnc 127.0.0.1 5900
```

Lalu akses lewat SSH tunnel dari mesin lain:

```bash
ssh -L 5900:127.0.0.1:5900 user@mesin
```

Buka `vnc://127.0.0.1:5900` di client VNC. Jangan memakai
`address=0.0.0.0` kecuali benar-benar paham risikonya dan sudah memasang
firewall. Untuk akses yang lebih aman, pertimbangkan Tailscale atau SSH
tunnel daripada VNC terbuka.

---

## 5. Update plugin Noctalia

Plugin di-vendor pada versi tertentu dan auto-update dimatikan:

```toml
[plugins]
auto_update = "none"
```

Untuk memperbarui secara manual:

1. ambil versi baru dari
   <https://github.com/noctalia-dev/community-plugins>;
2. ganti isi folder di `~/.local/share/noctalia/plugins/<nama>/`;
3. pastikan `id` di `plugin.toml` tidak berubah;
4. jalankan:

   ```bash
   noctalia plugins lint ~/.local/share/noctalia/plugins/<nama>
   systemctl --user restart noctalia.service
   ```

Kalau plugin baru membutuhkan `plugin_api` yang lebih tinggi dari versi
Noctalia, plugin akan ditolak atau di-*hold back*. Update Noctalia dulu, lalu
ulangi.

Kalau ingin auto-update lagi, ubah `auto_update` di
`~/.config/noctalia/config.toml`, tetapi tampilan bisa berubah tanpa
sepengetahuanmu.

---

## 6. Integrasi pribadi

Beberapa hal di mesin pengembang tidak masuk repo karena bersifat pribadi:

- **Vesktop** — close-to-tray dan tema warna. Template warna ada di repo;
  pengaturan aplikasinya sendiri tidak.
- **Altus** — preset `closeToTray`/`trayIcon` ada di
  `home/.config/Altus/settings.json`; aplikasinya sendiri opsional dan
  dijalankan lewat fungsi fish `altus`. Launcher (desktop & fish) memakai
  `--disable-gpu` untuk menghemat memori iGPU bersama; hapus flag itu bila
  panggilan video terasa patah-patah.
- **zram / swappiness / systemd-oomd** — zram & swappiness dari CachyOS;
  `systemd-oomd` di-enable installer (preset CachyOS disabled — penting di
  RAM 8 GB). Di Arch vanilla, atur sendiri kalau ingin perilaku serupa.
- **Wallpaper pribadi** — tidak disertakan. Taruh di
  `~/Pictures/Wallpaper/`.

---

## 7. Tema dan font eksternal

Yang sudah disertakan:

- font **DotGothic16** (OFL) untuk tema SDDM;
- tema SDDM QML;
- enam plugin Noctalia.

Yang tidak disertakan:

- font MesloLGS Nerd Font Mono — dipasang lewat paket
  `ttf-meslo-nerd`;
- font CJK — `noto-fonts-cjk` kalau butuh karakter Jepang di greeter;
- icon pack dan kursor — memakai bawaan atau paket pilihanmu.

Kalau menambah tema GTK/Qt atau icon pack, daftarkan lewat template matugen
atau config aplikasi. Jangan menyalin nilai hex statis ke config app; warna
harus tetap berasal dari palet.

---

## 8. Ringkasan perintah opsional

| Kebutuhan | Perintah |
|---|---|
| aplikasi GUI | `./packages/install-packages.sh --apps` |
| paket AUR | `./packages/install-packages.sh --aur` |
| lihat isi daftar | `cat packages/apps.txt packages/aur.txt` |
| update plugin manual | ganti folder + `noctalia plugins lint` |
| remote access | pasang `wayvnc`, bind `127.0.0.1`, pakai SSH tunnel |
| cek kesehatan | `rice-doctor` |
| cek repo | `./tests/validate.sh` |

---

## 9. Catatan hemat RAM tambahan

- **Browser:** aktifkan Memory Saver di Chromium (Settings → Performance →
  Memory Saver: Balanced/Maximum). Profil tidak diedit dari repo supaya
  tidak konflik dengan sesi browser yang sedang jalan.
- **Altus:** luncurkan lewat desktop entry (fuzzel) atau fungsi fish
  `altus` agar flag `--disable-gpu` dari `altus-launcher` aktif; membuka
  file AppImage langsung melewati flag itu. PSS aktifnya didominasi
  renderer multi-akun (±1,7 GB saat dipakai penuh) — hematnya datang dari
  `mem-mode hemat`, bukan flag.
- **Spotify alternatif:** `sudo pacman -S spotifyd ncspot` memberi player
  terminal yang jauh lebih ringan dari aplikasi desktop. Belum dipasang di
  rice ini; pasang bila ingin mengganti aplikasi Spotify, lalu atur
  `~/.config/spotifyd/spotifyd.conf` (device_name/bitrate).
