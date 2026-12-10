#!/usr/bin/env bash
# ============================================================================
#  install-packages.sh — pasang paket rice secara manual.
#
#  Daftar:
#    rice.txt       → paket inti (repo resmi)
#    apps.txt       → aplikasi GUI opsional (repo resmi)
#    aur.txt        → aplikasi AUR opsional
#    explicit.txt   → snapshot mesin lama, REFERENSI SAJA (tidak dipasang)
#
#  Pakai:
#    ./packages/install-packages.sh              # inti
#    ./packages/install-packages.sh --core       # inti
#    ./packages/install-packages.sh --apps       # aplikasi opsional
#    ./packages/install-packages.sh --aur        # AUR (butuh paru/yay)
#    ./packages/install-packages.sh --reference  # cetak explicit.txt
#    ./packages/install-packages.sh --dry-run    # lihat daftar saja
# ============================================================================

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DO_CORE=0
DO_APPS=0
DO_AUR=0
REFERENCE=0
DRY=0

for arg in "$@"; do
    case "$arg" in
        --core)      DO_CORE=1 ;;
        --apps)      DO_APPS=1 ;;
        --aur)       DO_AUR=1 ;;
        --reference) REFERENCE=1 ;;
        --dry-run)   DRY=1 ;;
        -h|--help)   sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *)           echo "argumen tidak dikenal: $arg" >&2; exit 1 ;;
    esac
done

if [ "$DO_CORE" = 0 ] && [ "$DO_APPS" = 0 ] && [ "$DO_AUR" = 0 ] && [ "$REFERENCE" = 0 ]; then
    DO_CORE=1
fi

read_list() {
    grep -vE '^\s*(#|$)' "$1"
}

if [ "$REFERENCE" = 1 ]; then
    echo "==> packages/explicit.txt (referensi mesin lama — tidak dipasang)"
    cat "$HERE/explicit.txt"
    exit 0
fi

if [ "$DO_CORE" = 1 ]; then
    mapfile -t CORE < <(read_list "$HERE/rice.txt")
    echo "==> Paket inti (${#CORE[@]})"
    printf '    %s\n' "${CORE[@]}"
    if [ "$DRY" = 0 ]; then
        sudo pacman -S --needed --noconfirm "${CORE[@]}"
    fi
fi

if [ "$DO_APPS" = 1 ]; then
    mapfile -t APPS < <(read_list "$HERE/apps.txt")
    echo "==> Aplikasi opsional (${#APPS[@]})"
    printf '    %s\n' "${APPS[@]}"
    if [ "$DRY" = 0 ]; then
        sudo pacman -S --needed --noconfirm "${APPS[@]}" || {
            echo "!! sebagian aplikasi opsional gagal dipasang" >&2
        }
    fi
fi

if [ "$DO_AUR" = 1 ]; then
    mapfile -t AUR < <(read_list "$HERE/aur.txt")
    echo "==> Paket AUR (${#AUR[@]})"
    printf '    %s\n' "${AUR[@]}"
    if [ "$DRY" = 0 ]; then
        HELPER=""
        command -v paru >/dev/null 2>&1 && HELPER=paru
        [ -z "$HELPER" ] && command -v yay >/dev/null 2>&1 && HELPER=yay
        if [ -z "$HELPER" ]; then
            echo "!! paru/yay tidak ada — paket AUR dilewati" >&2
            exit 1
        fi
        "$HELPER" -S --needed --noconfirm "${AUR[@]}"
    fi
fi

if [ "$DRY" = 1 ]; then
    echo "==> dry-run: tidak memasang apa pun"
fi
