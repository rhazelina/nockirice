#!/usr/bin/env bash
# ============================================================================
#  uninstall.sh — copot file rice dari $HOME dan (opsional) dari sistem.
#
#  Yang dilakukan:
#    1. disable systemd user service rice
#    2. backup lalu hapus file yang dilacak repo dari $HOME
#    3. hapus tema SDDM + /etc/sddm.conf.d/20-theme.conf
#    4. keluarkan user dari grup noctalia-greeter
#
#  Paket TIDAK dihapus. State Noctalia/wallpaper juga dibiarkan supaya
#  kamu masih bisa kembali tanpa kehilangan data.
#
#  Pakai:
#    ./uninstall.sh                 # tanya dulu
#    ./uninstall.sh --yes           # tanpa konfirmasi
#    ./uninstall.sh --keep-system   # hanya file $HOME, tanpa sudo
#    ./uninstall.sh --dry-run       # lihat rencana
# ============================================================================

set -euo pipefail
USER="$(id -un)"

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ASSUME_YES=0
KEEP_SYSTEM=0
DRY=0

c_b=$'\033[1m'; c_g=$'\033[32m'; c_y=$'\033[33m'; c_c=$'\033[36m'; c_r=$'\033[31m'; c_0=$'\033[0m'
step() { printf '\n%s==> %s%s\n' "$c_b$c_c" "$1" "$c_0"; }
ok()   { printf '  %s✓%s %s\n' "$c_g" "$c_0" "$1"; }
warn() { printf '  %s!%s %s\n' "$c_y" "$c_0" "$1"; }
die()  { printf '  %s✗%s %s\n' "$c_r" "$c_0" "$1" >&2; exit 1; }

while [ "$#" -gt 0 ]; do
    case "$1" in
        --yes|-y)      ASSUME_YES=1; shift ;;
        --keep-system) KEEP_SYSTEM=1; shift ;;
        --dry-run)     DRY=1; shift ;;
        -h|--help)     sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *)             die "argumen tidak dikenal: $1" ;;
    esac
done

confirm() {
    [ "$ASSUME_YES" = 1 ] && return 0
    printf '  %s?%s %s [y/N] ' "$c_y" "$c_0" "$1"
    read -r ans
    [[ "${ans,,}" == "y" || "${ans,,}" == "ya" ]]
}

[ -d "$REPO/home" ] || die "repo tidak lengkap: $REPO/home tidak ada"

printf '%s\n' "${c_b}Uninstall rice${c_0}"
printf 'repo: %s\n' "$REPO"
printf 'file $HOME akan dibackup ke ~/.dotfiles-backup/ sebelum dihapus.\n'

if [ "$DRY" = 0 ] && ! confirm "lanjut copot rice?"; then
    echo "dibatalkan."
    exit 0
fi

# ---------------------------------------------------------------------------
step "1/3 Systemd user service"
UNITS=(noctalia.service mako.service swaybg.service rice-first-run.service wallpaper-rotate.timer)
if [ "$DRY" = 1 ]; then
    printf '  [dry-run] systemctl --user disable --now %s\n' "${UNITS[*]}"
else
    systemctl --user disable --now "${UNITS[@]}" 2>/dev/null || true
    systemctl --user daemon-reload 2>/dev/null || true
    ok "service user di-disable"
fi

# ---------------------------------------------------------------------------
step "2/3 File rice di \$HOME"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$HOME/.dotfiles-backup/uninstall-$STAMP"

while IFS= read -r -d '' src; do
    rel="${src#"$REPO/home/"}"
    dest="$HOME/$rel"
    [ -e "$dest" ] || [ -L "$dest" ] || continue

    if [ "$DRY" = 1 ]; then
        printf '  [dry-run] hapus ~/%s\n' "$rel"
        continue
    fi

    mkdir -p "$(dirname "$BACKUP_DIR/$rel")"
    cp -a "$dest" "$BACKUP_DIR/$rel"
    rm -rf "$dest"
done < <(find "$REPO/home" -type f -print0 | sort -z)

if [ "$DRY" = 0 ]; then
    ok "file rice dihapus (backup: $BACKUP_DIR)"
fi

# ---------------------------------------------------------------------------
step "3/3 Sistem (SDDM + grup)"
if [ "$KEEP_SYSTEM" = 1 ]; then
    warn "dilewati (--keep-system)"
elif [ "$DRY" = 1 ]; then
    printf '  [dry-run] hapus /etc/sddm.conf.d/20-theme.conf\n'
    printf '  [dry-run] hapus /var/lib/noctalia-greeter\n'
    printf '  [dry-run] keluarkan %s dari grup noctalia-greeter\n' "$USER"
else
    if confirm "hapus tema SDDM dan konfigurasi sistem? butuh sudo"; then
        sudo rm -f /etc/sddm.conf.d/20-theme.conf
        sudo rm -rf /var/lib/noctalia-greeter
        if getent group noctalia-greeter >/dev/null 2>&1; then
            sudo gpasswd -d "$USER" noctalia-greeter >/dev/null 2>&1 || true
            if [ -z "$(getent group noctalia-greeter | cut -d: -f4)" ]; then
                sudo groupdel noctalia-greeter 2>/dev/null || true
            fi
        fi
        ok "tema SDDM + grup dibersihkan"
    else
        warn "bagian sistem dilewati"
    fi
fi

printf '\n%s%sSelesai.%s\n' "$c_b" "$c_g" "$c_0"
cat <<EOF

Catatan:
  - Paket tidak dihapus. Kalau mau, cek packages/rice.txt lalu hapus manual.
  - Display manager tidak di-disable otomatis; pastikan masih ada DM lain
    sebelum menghapus sddm.
  - Shell fish tidak diubah otomatis. Kembalikan dengan:
      chsh -s /bin/bash
EOF
