#!/usr/bin/env bash
# ============================================================================
#  setup-system.sh — pengaturan yang butuh sudo & tidak bisa disimpan di $HOME.
#
#  Yang dilakukan:
#    1. grup noctalia-greeter + user
#    2. tema SDDM root-owned di /var/lib/noctalia-greeter/themes/noctalia
#       (hanya wallpaper.jpg & theme.conf yang group-writable)
#    3. /etc/sddm.conf.d/20-theme.conf  → Current=noctalia
#    4. enable sddm, NetworkManager, bluetooth, systemd-oomd
#    5. fish sebagai shell default
#    6. sinkron wallpaper + theme.conf dari palette aktif
#
#  Pakai: ./system/setup-system.sh [--dry-run]
# ============================================================================

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
THEME_SRC="$REPO/home/.local/share/noctalia-greeter/theme"
THEME_ROOT="/var/lib/noctalia-greeter"
THEME_DST="$THEME_ROOT/themes/noctalia"
GROUP="noctalia-greeter"
ME="${SUDO_USER:-$(id -un)}"
USER_HOME="$(getent passwd "$ME" | cut -d: -f6)"
DRY=0

[ "${1:-}" = "--dry-run" ] && DRY=1

c_b=$'\033[1m'; c_g=$'\033[32m'; c_y=$'\033[33m'; c_c=$'\033[36m'; c_r=$'\033[31m'; c_0=$'\033[0m'
step() { printf '\n%s==> %s%s\n' "$c_b$c_c" "$1" "$c_0"; }
ok()   { printf '  %s✓%s %s\n' "$c_g" "$c_0" "$1"; }
warn() { printf '  %s!%s %s\n' "$c_y" "$c_0" "$1"; }
die()  { printf '  %s✗%s %s\n' "$c_r" "$c_0" "$1" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] && [ -z "${SUDO_USER:-}" ] && die "jalankan sebagai user biasa, bukan root"
[ -d "$THEME_SRC" ] || die "sumber tema tidak ada: $THEME_SRC (jalankan ./bootstrap.sh dulu)"
command -v sudo >/dev/null 2>&1 || die "sudo tidak ditemukan"

if [ "$DRY" = 1 ]; then
    printf '%s\n' "${c_b}Dry-run setup sistem${c_0}"
    printf '  grup        : %s\n' "$GROUP"
    printf '  tema        : %s\n' "$THEME_DST"
    printf '  sddm conf   : /etc/sddm.conf.d/20-theme.conf\n'
    printf '  service     : sddm, NetworkManager, bluetooth\n'
    printf '  oomd        : systemd-oomd\n'
    printf '  shell       : fish untuk %s\n' "$ME"
    exit 0
fi

printf '%s\n' "${c_b}Pengaturan sistem rice${c_0}"
printf 'kamu akan diminta password sudo.\n'
sudo -v

# ---------------------------------------------------------------------------
step "1/6 Grup noctalia-greeter"
if getent group "$GROUP" >/dev/null 2>&1; then
    ok "grup sudah ada: $GROUP"
else
    sudo groupadd --system "$GROUP"
    ok "grup dibuat: $GROUP"
fi
if grep -qx "$GROUP" <<<"$(id -nG "$ME" | tr ' ' '\n')"; then
    ok "user $ME sudah anggota grup"
else
    sudo usermod -aG "$GROUP" "$ME"
    ok "user $ME ditambahkan ke grup (aktif setelah login ulang)"
fi

# ---------------------------------------------------------------------------
step "2/6 Tema SDDM (root-owned, wallpaper/theme.conf group-writable)"
sudo install -d -m 0755 "$THEME_ROOT" "$THEME_ROOT/themes" "$THEME_DST"
sudo chown root:root "$THEME_ROOT" "$THEME_ROOT/themes" "$THEME_DST"
sudo chmod 0755 "$THEME_ROOT" "$THEME_ROOT/themes" "$THEME_DST"

for file in Main.qml metadata.desktop DotGothic16-Regular.ttf OFL.txt; do
    [ -f "$THEME_SRC/$file" ] || continue
    sudo install -o root -g root -m 0644 "$THEME_SRC/$file" "$THEME_DST/$file"
done

# File yang perlu bisa ditulis user (via grup) tanpa sudo.
prepare_shared_file() {
    local name="$1" source="${2:-}"
    local dest="$THEME_DST/$name"
    if [ -n "$source" ] && [ -f "$source" ]; then
        sudo install -o root -g "$GROUP" -m 0664 "$source" "$dest"
    elif [ ! -f "$dest" ]; then
        sudo install -o root -g "$GROUP" -m 0664 /dev/null "$dest"
    else
        sudo chown root:"$GROUP" "$dest"
        sudo chmod 0664 "$dest"
    fi
}

prepare_shared_file "theme.conf" "$THEME_SRC/theme.conf"

if [ -f "$THEME_SRC/wallpaper.jpg" ]; then
    prepare_shared_file "wallpaper.jpg" "$THEME_SRC/wallpaper.jpg"
elif [ -f /usr/share/noctalia/assets/noctalia-wallpaper.png ]; then
    prepare_shared_file "wallpaper.jpg" "/usr/share/noctalia/assets/noctalia-wallpaper.png"
elif command -v magick >/dev/null 2>&1; then
    tmp_wall="$(mktemp "${TMPDIR:-/tmp}/sddm-default.XXXXXX.jpg")"
    magick -size 1920x1080 gradient:'#171211-#feb5a1' "$tmp_wall"
    prepare_shared_file "wallpaper.jpg" "$tmp_wall"
    rm -f "$tmp_wall"
else
    prepare_shared_file "wallpaper.jpg" ""
fi

sudo chmod -R a+rX "$THEME_DST"
ok "tema di $THEME_DST"

# ---------------------------------------------------------------------------
step "3/6 Mendaftarkan tema ke SDDM"
sudo install -d -m 0755 /etc/sddm.conf.d
sudo tee /etc/sddm.conf.d/20-theme.conf >/dev/null <<EOF
[Theme]
Current=noctalia
ThemeDir=$THEME_ROOT/themes
EOF
ok "/etc/sddm.conf.d/20-theme.conf"

if command -v sddm >/dev/null 2>&1; then
    sudo systemctl enable sddm.service
    ok "sddm.service enabled"
else
    warn "sddm tidak terpasang — lewati enable"
fi
sudo systemctl set-default graphical.target
ok "default target: graphical.target"

for other in gdm lightdm ly greetd; do
    if systemctl is-enabled "$other" >/dev/null 2>&1; then
        warn "display manager lain masih enabled: $other — matikan kalau bentrok"
    fi
done

# ---------------------------------------------------------------------------
step "4/6 NetworkManager, Bluetooth & systemd-oomd"
if command -v NetworkManager >/dev/null 2>&1 || pacman -Qq networkmanager >/dev/null 2>&1; then
    sudo systemctl enable --now NetworkManager.service
    ok "NetworkManager enabled + running"
else
    warn "NetworkManager tidak terpasang — lewati"
fi
if pacman -Qq bluez >/dev/null 2>&1; then
    sudo systemctl enable --now bluetooth.service
    ok "bluetooth enabled + running"
else
    warn "bluez tidak terpasang — lewati"
fi

if systemctl cat systemd-oomd.service >/dev/null 2>&1; then
    sudo systemctl enable --now systemd-oomd.service
    ok "systemd-oomd enabled + running (pagar OOM)"
else
    warn "systemd-oomd tidak ditemukan — lewati"
fi

# ---------------------------------------------------------------------------
step "5/6 Fish sebagai shell default"
FISH_BIN="$(command -v fish || true)"
if [ -n "$FISH_BIN" ]; then
    grep -qx "$FISH_BIN" /etc/shells 2>/dev/null || echo "$FISH_BIN" | sudo tee -a /etc/shells >/dev/null
    sudo chsh -s "$FISH_BIN" "$ME"
    ok "shell $ME → $FISH_BIN"
else
    warn "fish tidak terpasang — lewati chsh"
fi

# ---------------------------------------------------------------------------
step "6/6 Sinkron wallpaper + warna tema SDDM"
SYNC="$USER_HOME/.local/bin/sddm-theme-sync"
if [ -x "$SYNC" ]; then
    if sudo -u "$ME" -g "$GROUP" env \
        HOME="$USER_HOME" \
        PATH="$USER_HOME/.local/bin:/usr/local/bin:/usr/bin:/bin" \
        "$SYNC"; then
        ok "wallpaper + theme.conf disinkronkan"
    else
        warn "sinkron tema gagal — cek ~/.local/state/wallpaper.current"
    fi
else
    warn "sddm-theme-sync tidak ada di $SYNC — jalankan ./bootstrap.sh dulu"
fi

# ---------------------------------------------------------------------------
printf '\n%s%sSiap.%s Verifikasi cepat:\n' "$c_b" "$c_g" "$c_0"
stat -c '  %U:%G %a %n' "$THEME_DST/Main.qml" "$THEME_DST/wallpaper.jpg" "$THEME_DST/theme.conf" 2>/dev/null || true
printf '  Uji layar login tanpa reboot:\n'
printf '    timeout 8 sddm-greeter --test-mode --theme %s\n\n' "$THEME_DST"
printf '  Logout / reboot untuk melihat hasil sebenarnya.\n'
