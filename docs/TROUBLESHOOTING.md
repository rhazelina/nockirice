# Troubleshooting

Mulai dari dua perintah ini sebelum mengubah apa pun:

```bash
rice-doctor
./tests/validate.sh
```

`rice-doctor` mengecek file config, palet, plugin, service user, SDDM, dan
layanan sistem. `tests/validate.sh` mengecek repo (sintaks, config, layout
widget, dry-run installer). Kalau keduanya lolos, masalahnya biasanya ada di
sesi yang sedang berjalan, bukan di file repo.

---

## 1. Installer berhenti di preflight

| Pesan | Arti | Perbaikan |
|---|---|---|
| `rice ini hanya untuk Arch/CachyOS` | `/etc/os-release` bukan Arch-based | pakai Arch/CachyOS, atau pasang manual di distro lain (tidak didukung) |
| `jangan jalankan sebagai root` | installer dijalankan dengan `sudo` | jalankan sebagai user biasa: `./install.sh` |
| `pacman tidak ditemukan` | bukan sistem Arch | tidak didukung |
| `sudo tidak ditemukan` | `sudo` belum terpasang | `su -c 'pacman -S sudo'`, lalu tambahkan user ke `wheel` |
| `repo tidak lengkap` | clone tidak utuh | clone ulang atau cek `git status` |

Installer tidak mempartisi disk dan tidak menyentuh bootloader. Kalau ragu,
jalankan dulu:

```bash
./install.sh --dry-run
```

---

## 2. Warna bar / config Waybar tidak berubah

Waybar membaca `colors.css` hasil render matugen. Kalau ganti wallpaper
tidak mengubah warna bar atau app lain:

```bash
palette-generate
pkill -SIGUSR2 waybar
grep -m1 '@define-color primary' ~/.config/waybar/colors.css
matugen image "$(cat ~/.local/state/wallpaper.current)" --type scheme-content \
    --mode dark --source-color-index 0 -c ~/.config/matugen/config.toml
```

Baris terakhir menjalankan matugen tanpa `--quiet` supaya error template
terlihat. Kalau Waybar tidak muncul sama sekali, jalankan `waybar` dari
terminal untuk melihat error config-nya secara langsung:

```bash
waybar
```

---

## 3. Wallpaper tidak berubah / palet tidak ikut

Urutan yang benar:

```bash
wallpaper-rotate --next
```

Perintah itu menulis `~/.local/state/wallpaper.current`, restart
`swaybg.service`, membuat palet, merender template, dan menyinkronkan SDDM.

Cek satu per satu:

```bash
# 1. wallpaper aktif
cat ~/.local/state/wallpaper.current

# 2. file-nya ada
test -f "$(head -1 ~/.local/state/wallpaper.current)" && echo ok

# 3. daemon wallpaper
systemctl --user status swaybg.service

# 4. palet
ls -l ~/.config/noctalia/palettes/Wallpaper.json

# 5. render template
`palette-generate`
```

Penyebab umum:

- folder `~/Pictures/Wallpaper` kosong → taruh minimal satu file
  `.jpg`/`.png`/`.webp`;
- `magick` tidak terpasang → `sudo pacman -S imagemagick`;
- wallpaper dipindah/dihapus → jalankan `wallpaper-rotate --set PATH`;
- `swaybg.service` gagal → cek `journalctl --user -u swaybg.service -b`.

Ganti folder wallpaper:

```bash
WALLPAPER_DIR=~/Gambar wallpaper-rotate --next
```

Rotasi otomatis harian dicek dengan:

```bash
systemctl --user list-timers wallpaper-rotate.timer
```

---

## 4. Lock screen tidak menampilkan gambar

`swaylock` membaca `~/.config/swaylock/config`. Baris `image=` diisi otomatis
oleh `palette-generate` dengan path absolut milik user.

```bash
# buat ulang gambar lock
wallpaper-rotate --lock-only

# cek baris image=
grep '^image=' ~/.config/swaylock/config

# cek file
ls -l ~/.local/share/wallpapers/lock-current.jpg
```

Kalau `image=` tidak ada, jalankan `palette-generate`; skrip itu menambahkan
barisnya kalau belum ada. Kalau lock screen hitam total, cek bahwa `swaylock`
terpasang dan `swayidle` memanggil perintah yang benar:

```bash
cat ~/.config/swayidle/config
```

---

## 5. Service user gagal atau tidak mau start

```bash
systemctl --user daemon-reload
systemctl --user status mako.service swaybg.service
systemctl --user status rice-first-run.service
journalctl --user -b --no-pager | grep -i waybar | tail -50
```

Penyebab umum:

- `graphical-session.target` belum aktif → normal di TTY; cek setelah login
  ke niri;
- environment Wayland tidak di-import → cek
  `~/.config/niri/cfg/autostart.kdl`;
- unit belum di-enable → `systemctl --user enable --now <unit>`;
- nama unit salah → `systemctl --user list-unit-files | grep -E 'mako|swaybg|rice'`.

Enable ulang semua unit rice:

```bash
systemctl --user enable --now \
  mako.service swaybg.service rice-first-run.service \
  wallpaper-rotate.timer
```

---

## 6. Font tidak terpakai

Cek font:

```bash
fc-list | grep -i 'MesloLGS Nerd Font Mono'
fc-list | grep -i 'DotGothic16'
fc-match 'MesloLGS Nerd Font Mono'
```

Kalau kosong:

```bash
sudo pacman -S ttf-meslo-nerd
fc-cache -fv
```

Font DotGothic16 untuk tema SDDM ikut di folder tema dan dimuat lewat
`FontLoader`, jadi tidak perlu dipasang ke fontconfig. Kalau karakter Jepang
tampil sebagai kotak di greeter, pasang font CJK:

```bash
sudo pacman -S noto-fonts-cjk
```

Setelah font berubah, restart service terkait:

```bash
systemctl --user restart noctalia.service
```

---

## 7. NetworkManager / Bluetooth tidak aktif

```bash
systemctl status NetworkManager.service
systemctl status bluetooth.service
rfkill list
```

Perbaikan:

```bash
sudo systemctl enable --now NetworkManager.service
sudo systemctl enable --now bluetooth.service
```

Kalau Bluetooth diblokir:

```bash
rfkill unblock bluetooth
```

`setup-system.sh` hanya meng-enable service kalau paketnya terpasang. Kalau
`bluez` belum ada:

```bash
sudo pacman -S bluez bluez-utils
```

---

## 8. Mode hemat memori

```bash
mem-mode status
mem-mode hemat
mem-mode penuh
```

`hemat` menutup Vesktop, Altus, Spotify, dan `opencode serve` yang idle.
Waybar tidak terganggu. Chromium dan IDE tidak disentuh.

Kalau bar tidak muncul setelah mode hemat:

```bash
pgrep -x waybar || setsid waybar >/dev/null 2>&1 &
```

Cek pemakaian:

```bash
free -m
zramctl
cat /proc/sys/vm/swappiness
```

---

## 9. Layar login (SDDM)

Bagian ini punya dokumen sendiri: [SDDM.md](SDDM.md). Gejala yang sering:

| Gejala | Cek |
|---|---|
| tema default | `cat /etc/sddm.conf.d/20-theme.conf` |
| layar hitam | `journalctl -u sddm.service -b` |
| background tidak berubah | `sddm-theme-sync` dan `stat` permission |
| tidak bisa login | sesi niri ada di `/usr/share/wayland-sessions/` |
| DM bentrok | `systemctl is-enabled gdm lightdm ly` |

Uji tema tanpa logout:

```bash
timeout 8 sddm-greeter --test-mode \
  --theme /var/lib/noctalia-greeter/themes/noctalia
```

---

## 10. Mengumpulkan informasi untuk laporan

Kalau perlu bertanya atau membuka issue, sertakan:

```bash
# versi
niri --version
waybar --version
matugen --version
sddm --version
fish --version
uname -r

# distro
cat /etc/os-release

# status
rice-doctor
./tests/validate.sh

# log
journalctl --user -b --no-pager | grep -i waybar | tail -100
journalctl --user -u rice-first-run.service -b --no-pager | tail -100
journalctl -u sddm.service -b --no-pager | tail -100
```

Jangan sertakan sandi, token, atau isi `~/.local/state` yang sensitif.

---

## 11. Kembali ke kondisi repo

Kalau sudah mencoba banyak hal dan ingin mulai bersih:

```bash
cd ~/.dotfiles
git status                 # pastikan tidak ada perubahan lokal yang penting
./install.sh --no-packages
```

Itu memasang ulang dotfiles dari repo (termasuk Waybar & matugen) dan membackup file lama ke `~/.dotfiles-backup/`, dengan paket serta wallpaper dibiarkan. Untuk mencopot rice sepenuhnya:

```bash
./uninstall.sh
```
