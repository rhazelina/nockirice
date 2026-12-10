# Tema SDDM

Rice ini memakai tema SDDM kustom bernama **noctalia**. Tema mengikuti palet
wallpaper aktif, tetapi kode QML-nya sengaja dipisahkan dari data yang boleh
ditulis user. Dokumen ini menjelaskan model keamanannya, cara kerja sinkron,
dan cara merawatnya.

> **Status mesin pengembangan:** dokumen ini menjelaskan model yang
> dipasang installer di mesin baru. Mesin tempat repo ini dikembangkan
> masih memakai model lama — folder tema dimiliki user `fichela` dan
> `sddm-theme-sync` versi lama menyalin seluruh tema. Migrasi ke model
> root-owned + grup menunggu pembahasan stabilitas terpisah.

---

## 1. Model keamanan

Greeter SDDM berjalan sebagai user `sddm` dan menampilkan layar login. Kalau
user biasa bisa menulis ke `Main.qml` atau file QML lain, user itu bisa
menyisipkan kode yang berjalan di dalam greeter — cukup untuk menangkap sandi
user lain. Karena itu:

- **Kode tema root-owned.** `Main.qml`, `metadata.desktop`, font, dan lisensi
  hanya bisa diubah lewat `sudo` (`./system/setup-system.sh`).
- **Hanya data tampilan yang group-writable.** `wallpaper.jpg` dan
  `theme.conf` dimiliki `root:noctalia-greeter` dengan mode `0664`. User yang
  masuk grup `noctalia-greeter` bisa memperbarui warna dan background tanpa
  sudo, tetapi tidak bisa mengubah kode.
- **Background di-*bake*.** `$HOME` biasanya `0700`, sehingga user `sddm`
  tidak bisa membacanya. `sddm-theme-sync` menulis hasil blur ke
  `/var/lib/noctalia-greeter/themes/noctalia/wallpaper.jpg`, bukan menunjuk ke
  file di home user.
- **Tidak ada sudo di skrip sinkron.** `sddm-theme-sync` hanya menulis dua
  file yang memang sudah group-writable. Kalau izinnya salah, skrip gagal
  dengan pesan yang jelas, bukan menaikkan hak akses.

---

## 2. Lokasi dan permission

| Path | Owner | Mode | Bisa diubah |
|---|---|---|---|
| `/var/lib/noctalia-greeter/` | `root:root` | `0755` | sudo |
| `/var/lib/noctalia-greeter/themes/` | `root:root` | `0755` | sudo |
| `.../themes/noctalia/` | `root:root` | `0755` | sudo |
| `.../themes/noctalia/Main.qml` | `root:root` | `0644` | sudo |
| `.../themes/noctalia/metadata.desktop` | `root:root` | `0644` | sudo |
| `.../themes/noctalia/DotGothic16-Regular.ttf` | `root:root` | `0644` | sudo |
| `.../themes/noctalia/OFL.txt` | `root:root` | `0644` | sudo |
| `.../themes/noctalia/wallpaper.jpg` | `root:noctalia-greeter` | `0664` | grup |
| `.../themes/noctalia/theme.conf` | `root:noctalia-greeter` | `0664` | grup |
| `/etc/sddm.conf.d/20-theme.conf` | `root:root` | `0644` | sudo |

Cek hasilnya:

```bash
stat -c '%U:%G %a %n' \
  /var/lib/noctalia-greeter/themes/noctalia/Main.qml \
  /var/lib/noctalia-greeter/themes/noctalia/wallpaper.jpg \
  /var/lib/noctalia-greeter/themes/noctalia/theme.conf
```

Hasil yang benar:

```
root:root             644 .../Main.qml
root:noctalia-greeter 664 .../wallpaper.jpg
root:noctalia-greeter 664 .../theme.conf
```

---

## 3. Grup `noctalia-greeter`

`setup-system.sh` membuat grup sistem `noctalia-greeter` dan menambahkan user
yang menjalankan installer ke grup itu.

```bash
getent group noctalia-greeter
id -nG "$USER" | tr ' ' '\n' | grep -x noctalia-greeter
```

Keanggotaan grup baru aktif setelah **login ulang**. Karena itu
`setup-system.sh` menjalankan sinkron pertama dengan:

```bash
sudo -u "$USER" -g noctalia-greeter sddm-theme-sync
```

Dengan cara ini background dan warna langsung terpasang tanpa menunggu
reboot. Setelah login berikutnya, `rice-first-run.service` menjalankan
`sddm-theme-sync` sebagai user biasa.

---

## 4. Alur sinkron

```
wallpaper aktif
      │
      │  wallpaper-rotate
      ▼
noctalia-palette
      │  ~/.local/state/noctalia/theme-tokens.json
      ▼
sddm-theme-sync
      ├── wallpaper.jpg   blur 1920x1080 + dim
      └── theme.conf      warna dari token Material 3 (mode dark)
```

- `wallpaper-rotate` memanggil `noctalia-palette`, lalu `sddm-theme-sync`
  setiap kali wallpaper berubah.
- `rice-first-run.service` memanggil `sddm-theme-sync` setiap login, jadi
  layar login selalu mengikuti wallpaper terakhir.
- `theme.conf` diambil dari `theme-tokens.json`:

  ```toml
  [General]
  background=wallpaper.jpg
  card=...
  cardOpacity=0.86
  primary=...
  primaryHover=...
  onPrimary=...
  surface=...
  onSurface=...
  onSurfaceVariant=...
  outline=...
  error=...
  fontFamily=MesloLGS Nerd Font Mono
  ```

- `Main.qml` membaca nilai itu lewat objek `config` dan punya fallback kalau
  file konfigurasi belum ada.
- `sddm-theme-sync` menulis dengan `cat > file`, bukan `mv` atau `sed -i`,
  supaya inode, owner, dan mode group-writable tidak berubah.

Sinkron manual:

```bash
sddm-theme-sync
```

Kalau gagal karena izin:

```bash
# pastikan grup aktif di sesi ini
id -nG | tr ' ' '\n' | grep -x noctalia-greeter

# kalau belum, logout-login, atau jalankan ulang setup sistem
./system/setup-system.sh
```

---

## 5. Memasang atau memperbarui kode tema

Kode tema ada di repo:

```
home/.local/share/noctalia-greeter/theme/
├── Main.qml
├── metadata.desktop
├── theme.conf
├── wallpaper.jpg
├── DotGothic16-Regular.ttf
└── OFL.txt
```

Setelah mengedit QML atau metadata:

```bash
./system/setup-system.sh
```

Skrip itu:

1. menyalin ulang kode tema sebagai `root:root 0644`;
2. mempertahankan/memperbaiki `wallpaper.jpg` dan `theme.conf` sebagai
   `root:noctalia-greeter 0664`;
3. menulis `/etc/sddm.conf.d/20-theme.conf`;
4. menjalankan sinkron pertama.

Jangan menyalin file tema langsung ke `/var/lib` dengan `cp` biasa. Itu bisa
mengubah owner/mode dan membuat sinkron berikutnya gagal.

---

## 6. Uji layar login tanpa reboot

```bash
timeout 8 sddm-greeter --test-mode \
  --theme /var/lib/noctalia-greeter/themes/noctalia
```

Yang diuji: QML bisa dimuat, font ditemukan, background terbaca, dan warna
`theme.conf` terpakai. Untuk melihat tema yang benar-benar dipakai SDDM,
logout atau reboot.

Cek konfigurasi SDDM:

```bash
cat /etc/sddm.conf.d/20-theme.conf
systemctl status sddm.service
journalctl -u sddm.service -b --no-pager | tail -50
```

---

## 7. Troubleshooting

| Gejala | Penyebab umum | Perbaikan |
|---|---|---|
| Layar login masih tema default | `20-theme.conf` tidak terbaca, SDDM tidak memakai `ThemeDir` yang benar | cek isi file, jalankan `systemctl restart sddm` dari TTY |
| Layar login hitam / QML error | `Main.qml` rusak atau dependency Qt kurang | cek `journalctl -u sddm`, pulihkan QML dari repo, jalankan `setup-system.sh` |
| Background tidak berubah | `wallpaper.current` kosong, `magick` tidak ada, atau izin tulis salah | jalankan `wallpaper-rotate --next`, cek `stat`, jalankan `sddm-theme-sync` |
| `sddm-theme-sync: tidak punya izin tulis` | user belum masuk grup atau grup belum aktif | logout-login, atau jalankan `./system/setup-system.sh` |
| Warna login tidak cocok dengan desktop | `theme-tokens.json` belum diperbarui | jalankan `noctalia-palette`, lalu `sddm-theme-sync` |
| Login gagal setelah ganti tema | sesi niri tidak terdaftar | cek `/usr/share/wayland-sessions/`, pilih sesi niri di greeter |
| DM lain bentrok | `gdm`/`lightdm`/`ly` masih enabled | `sudo systemctl disable --now <dm>` lalu enable `sddm` |

Kalau perlu kembali ke tema bawaan sementara:

```bash
sudo rm -f /etc/sddm.conf.d/20-theme.conf
sudo systemctl restart sddm
```

Tema kustom tetap ada di `/var/lib/noctalia-greeter`; pasang lagi dengan
`./system/setup-system.sh`.

---

## 8. Uninstall

```bash
./uninstall.sh
```

Bagian sistem akan menghapus:

- `/etc/sddm.conf.d/20-theme.conf`;
- `/var/lib/noctalia-greeter`;
- user dari grup `noctalia-greeter` (grup dihapus kalau kosong).

Untuk mempertahankan tema dan hanya mencopot file `$HOME`:

```bash
./uninstall.sh --keep-system
```

---

## 9. Kenapa tidak memakai `greetd` + `noctalia-greeter`?

`greetd` adalah display manager lain. Menggantinya berarti mengganti seluruh
alur login, unit systemd, dan konfigurasi PAM — di luar cakupan rice ini.
Tema SDDM yang ada sudah memenuhi kebutuhan: mengikuti palet, aman dari
modifikasi user, dan tidak butuh layanan tambahan.
