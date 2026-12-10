#!/usr/bin/env bash
# ============================================================================
#  bootstrap.sh — pasang file rice ke $HOME (atau jalankan setup sistem).
#
#  Pakai:
#    ./bootstrap.sh                 # salin file ke $HOME (backup otomatis)
#    ./bootstrap.sh --link          # symlink ke repo (enak buat ngedit dotfiles)
#    ./bootstrap.sh --dry-run       # lihat apa yang akan dilakukan
#    ./bootstrap.sh --only home     # hanya file $HOME (default)
#    ./bootstrap.sh --only system   # hanya setup sistem (sudo)
#
#  Langkah sistem memanggil system/setup-system.sh.
# ============================================================================

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="copy"
DRY=0
DO_HOME=1
DO_SYSTEM=0
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$HOME/.dotfiles-backup/$STAMP"

c_reset=$'\033[0m'; c_b=$'\033[1m'; c_g=$'\033[32m'; c_y=$'\033[33m'; c_c=$'\033[36m'; c_r=$'\033[31m'
step() { printf '\n%s==> %s%s\n' "$c_b$c_c" "$1" "$c_reset"; }
ok()   { printf '  %s✓%s %s\n' "$c_g" "$c_reset" "$1"; }
warn() { printf '  %s!%s %s\n' "$c_y" "$c_reset" "$1"; }
die()  { printf '  %s✗%s %s\n' "$c_r" "$c_reset" "$1" >&2; exit 1; }

while [ "$#" -gt 0 ]; do
    case "$1" in
        --link)     MODE="link"; shift ;;
        --copy)     MODE="copy"; shift ;;
        --dry-run)  DRY=1; shift ;;
        --only)
            [ "$#" -ge 2 ] || die "--only butuh argumen: home atau system"
            case "$2" in
                home)   DO_HOME=1; DO_SYSTEM=0 ;;
                system) DO_HOME=0; DO_SYSTEM=1 ;;
                *)      die "--only hanya menerima 'home' atau 'system'" ;;
            esac
            shift 2
            ;;
        --system)   DO_HOME=0; DO_SYSTEM=1; shift ;;
        -h|--help)  sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *)          die "argumen tidak dikenal: $1" ;;
    esac
done

printf '%s\n' "${c_b}Rice Arch/CachyOS — bootstrap${c_reset}"
printf 'repo    : %s\n' "$REPO"
printf 'mode    : %s%s\n' "$MODE" "$([ "$DRY" = 1 ] && echo ' (dry-run)')"

backup() {
    local dest="$1"
    [ -e "$dest" ] || [ -L "$dest" ] || return 0
    local rel="${dest#"$HOME"/}"
    local target="$BACKUP_DIR/$rel"
    mkdir -p "$(dirname "$target")"
    cp -a "$dest" "$target"
    warn "backup: ~/$rel"
}

# ---------------------------------------------------------------------------
# 1. File di $HOME
# ---------------------------------------------------------------------------
if [ "$DO_HOME" = 1 ]; then
    step "Memasang file konfigurasi ke \$HOME"
    [ -d "$REPO/home" ] || die "struktur repo rusak: $REPO/home tidak ada"

    while IFS= read -r -d '' src; do
        rel="${src#"$REPO/home/"}"
        dest="$HOME/$rel"

        # symlink yang sudah benar → lewati
        if [ "$MODE" = "link" ] && [ -L "$dest" ] && [ "$(readlink -f "$dest")" = "$(readlink -f "$src")" ]; then
            continue
        fi
        # file identik → lewati (mode copy)
        if [ "$MODE" = "copy" ] && [ -f "$dest" ] && cmp -s "$src" "$dest"; then
            continue
        fi

        if [ "$DRY" = 1 ]; then
            printf '  %s %s\n' "$([ "$MODE" = link ] && echo 'link' || echo 'copy')" "$HOME/$rel"
            continue
        fi

        mkdir -p "$(dirname "$dest")"
        backup "$dest"

        if [ "$MODE" = "link" ]; then
            rm -rf "$dest"
            ln -s "$src" "$dest"
        else
            rm -rf "$dest"
            cp -a "$src" "$dest"
        fi
        ok "$HOME/$rel"
    done < <(find "$REPO/home" -type f -print0 | sort -z)

    if [ "$DRY" = 0 ]; then
        # Skrip di ~/.local/bin harus executable. Batasi ke file yang memang
        # berasal dari repo supaya tidak mengubah skrip pribadi user lain.
        while IFS= read -r -d '' src; do
            rel="${src#"$REPO/home/"}"
            [ -f "$HOME/$rel" ] && chmod +x "$HOME/$rel" 2>/dev/null || true
        done < <(find "$REPO/home/.local/bin" -maxdepth 1 -type f -print0)

        # Folder runtime yang dipakai service/plugin.
        mkdir -p \
            "$HOME/.config/systemd/user" \
            "$HOME/.local/share/noctalia/plugins" \
            "$HOME/.local/state" \
            "$HOME/Pictures/Wallpaper" \
            "$HOME/Documents/Todo"

        # Noctalia v4 menyimpan settings di JSON. v5 memakai TOML; file JSON
        # lama bisa menimpa config baru, jadi dipindahkan ke backup.
        for legacy in settings.json plugins.json colors.json; do
            if [ -f "$HOME/.config/noctalia/$legacy" ]; then
                backup "$HOME/.config/noctalia/$legacy"
                rm -f "$HOME/.config/noctalia/$legacy"
                warn "file Noctalia lama dipindahkan: $legacy"
            fi
        done
    fi

    if [ -d "$BACKUP_DIR" ]; then
        printf '\n  backup lama disimpan di: %s\n' "$BACKUP_DIR"
    fi
fi

# ---------------------------------------------------------------------------
# 2. Setup sistem
# ---------------------------------------------------------------------------
if [ "$DO_SYSTEM" = 1 ]; then
    step "Menjalankan setup sistem (sudo)"
    if [ "$DRY" = 1 ]; then
        printf '  akan menjalankan: %s/system/setup-system.sh\n' "$REPO"
    else
        "$REPO/system/setup-system.sh"
    fi
fi

# ---------------------------------------------------------------------------
# 3. Ringkasan
# ---------------------------------------------------------------------------
printf '\n%s%sSelesai.%s\n' "$c_b" "$c_g" "$c_reset"
if [ "$DO_HOME" = 1 ]; then
    cat <<'EOF'

Langkah berikutnya:
  1. Terapkan pengaturan sistem (SDDM, service, grup) — butuh sudo:
       ./system/setup-system.sh
  2. Buat palette dari wallpaper:
       noctalia-palette
  3. Logout lalu login ulang (atau reboot) supaya niri + Noctalia memuat
     config baru. Layout widget menyesuaikan monitor otomatis saat login.
EOF
fi
