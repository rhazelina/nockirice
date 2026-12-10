#!/usr/bin/env bash
# ============================================================================
#  install.sh — instalasi otomatis penuh rice Arch/CachyOS (niri + Noctalia).
#
#  Satu perintah, dari awal sampai siap reboot:
#     ./install.sh
#
#  Urutan:
#     1. cek prasyarat (Arch-based, bukan root, pacman, sudo)
#     2. paket inti (packages/rice.txt), aplikasi opsional (apps.txt),
#        dan AUR opsional (aur.txt) — explicit.txt tidak pernah dipasang
#     3. salin dotfiles ke $HOME (backup otomatis)
#     4. wallpaper default + palette + lock screen
#     5. pengaturan sistem via sudo (SDDM, grup, service, fish)
#     6. enable systemd user service
#     7. verifikasi
#
#  Opsi:
#     --link                 symlink dotfiles (bukan salin)
#     --no-packages          lewati semua paket
#     --no-apps              lewati aplikasi opsional
#     --no-aur               lewati paket AUR
#     --no-system            lewati langkah sudo
#     --reset-noctalia-state backup + hapus state Noctalia lama
#     --dry-run              tampilkan rencana tanpa mengubah apa pun
#     --yes                  jangan minta konfirmasi
# ============================================================================

set -euo pipefail
USER="$(id -un)"
# Skrip rice baru dipasang ke ~/.local/bin oleh bootstrap; pastikan direktori
# itu ada di PATH untuk pemeriksaan command -v dan pemanggilan berikutnya.
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:${PATH:-}"

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="copy"
DO_PACKAGES=1
DO_APPS=1
DO_AUR=1
DO_SYSTEM=1
DRY=0
ASSUME_YES=0
RESET_STATE=0

c_b=$'\033[1m'; c_g=$'\033[32m'; c_y=$'\033[33m'; c_c=$'\033[36m'; c_r=$'\033[31m'; c_0=$'\033[0m'
step() { printf '\n%s%s━━ %s%s\n' "$c_b" "$c_c" "$1" "$c_0"; }
ok()   { printf '   %s✓%s %s\n' "$c_g" "$c_0" "$1"; }
warn() { printf '   %s!%s %s\n' "$c_y" "$c_0" "$1"; }
die()  { printf '   %s✗%s %s\n' "$c_r" "$c_0" "$1" >&2; exit 1; }

while [ "$#" -gt 0 ]; do
    case "$1" in
        --link)                MODE="link"; shift ;;
        --copy)                MODE="copy"; shift ;;
        --no-packages)         DO_PACKAGES=0; shift ;;
        --no-apps)             DO_APPS=0; shift ;;
        --no-aur)              DO_AUR=0; shift ;;
        --no-system)           DO_SYSTEM=0; shift ;;
        --reset-noctalia-state) RESET_STATE=1; shift ;;
        --dry-run)             DRY=1; shift ;;
        --yes|-y)              ASSUME_YES=1; shift ;;
        -h|--help)             sed -n '2,28p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *)                     die "argumen tidak dikenal: $1" ;;
    esac
done

confirm() {
    [ "$ASSUME_YES" = 1 ] && return 0
    printf '   %s?%s %s [Y/n] ' "$c_y" "$c_0" "$1"
    read -r ans
    [[ -z "${ans:-}" || "${ans,,}" == "y" || "${ans,,}" == "ya" ]]
}

confirm_no() {
    [ "$ASSUME_YES" = 1 ] && return 1
    printf '   %s?%s %s [y/N] ' "$c_y" "$c_0" "$1"
    read -r ans
    [[ "${ans,,}" == "y" || "${ans,,}" == "ya" ]]
}

read_list() {
    grep -vE '^\s*(#|$)' "$1"
}

printf '%s\n' "${c_b}╭──────────────────────────────────────────────╮${c_0}"
printf '%s\n' "${c_b}│  rice Arch/CachyOS · niri + Noctalia · v1.0  │${c_0}"
printf '%s\n' "${c_b}╰──────────────────────────────────────────────╯${c_0}"

# ---------------------------------------------------------------------------
step "1/7  Memeriksa prasyarat"

[ "$(id -u)" -eq 0 ] && die "jangan jalankan sebagai root — jalankan sebagai user biasa (sudo akan diminta sendiri)"
ok "bukan root"

if [ -f /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    if [[ " ${ID:-} ${ID_LIKE:-} " == *" arch "* || " ${ID:-} ${ID_LIKE:-} " == *" cachyos "* ]]; then
        ok "distro: ${PRETTY_NAME:-Arch-based}"
    else
        die "rice ini hanya untuk Arch/CachyOS (terdeteksi: ${PRETTY_NAME:-?})"
    fi
else
    die "/etc/os-release tidak ditemukan — bukan Arch-based?"
fi

command -v pacman >/dev/null 2>&1 || die "pacman tidak ditemukan"
command -v sudo >/dev/null 2>&1 || die "sudo tidak ditemukan — pasang sudo dulu"
ok "pacman + sudo tersedia"

[ -d "$REPO/home" ] || die "struktur repo rusak: $REPO/home tidak ada"
[ -f "$REPO/packages/rice.txt" ] || die "packages/rice.txt tidak ada"
ok "repo lengkap ($(find "$REPO/home" -type f | wc -l) file)"

[ -n "${NIRI_SOCKET:-}" ] && ok "sedang di sesi niri" \
                          || warn "tidak terdeteksi sesi niri — hasil dilihat setelah reboot"

if [ -f "$HOME/.local/state/noctalia/settings.toml" ] && [ "$RESET_STATE" = 0 ]; then
    warn "state Noctalia lama ada dan menimpa config repo."
    warn "kalau ingin memakai layout repo, jalankan ulang dengan --reset-noctalia-state"
fi

if [ "$DRY" = 1 ]; then
    printf '\n   %s(dry-run: tidak ada yang diubah)%s\n' "$c_y" "$c_0"
fi

# ---------------------------------------------------------------------------
step "2/7  Paket"

if [ "$DO_PACKAGES" = 0 ]; then
    warn "semua paket dilewati (--no-packages)"
else
    mapfile -t CORE < <(read_list "$REPO/packages/rice.txt")
    printf '   paket inti (%s):\n' "${#CORE[@]}"
    printf '     %s\n' "${CORE[@]}"
    if [ "$DRY" = 1 ]; then
        printf '   [dry-run] sudo pacman -S --needed --noconfirm <paket inti>\n'
    elif confirm "pasang paket inti di atas?"; then
        sudo pacman -S --needed --noconfirm "${CORE[@]}"
        ok "paket inti terpasang"
    else
        warn "paket inti dilewati"
    fi

    if [ "$DO_APPS" = 1 ] && [ -f "$REPO/packages/apps.txt" ]; then
        mapfile -t APPS < <(read_list "$REPO/packages/apps.txt")
        printf '\n   aplikasi opsional (%s):\n' "${#APPS[@]}"
        printf '     %s\n' "${APPS[@]}"
        if [ "$DRY" = 1 ]; then
            printf '   [dry-run] sudo pacman -S --needed --noconfirm <aplikasi opsional>\n'
        elif confirm "pasang aplikasi opsional di atas?"; then
            sudo pacman -S --needed --noconfirm "${APPS[@]}" || warn "sebagian aplikasi opsional gagal"
            ok "aplikasi opsional selesai"
        else
            warn "aplikasi opsional dilewati"
        fi
    fi

    if [ "$DO_AUR" = 1 ] && [ -f "$REPO/packages/aur.txt" ]; then
        HELPER=""
        command -v paru >/dev/null 2>&1 && HELPER=paru
        [ -z "$HELPER" ] && command -v yay >/dev/null 2>&1 && HELPER=yay
        if [ -z "$HELPER" ]; then
            warn "paru/yay tidak ada — paket AUR dilewati (opsional)"
        else
            mapfile -t AUR < <(read_list "$REPO/packages/aur.txt")
            printf '\n   paket AUR opsional (%s):\n' "${#AUR[@]}"
            printf '     %s\n' "${AUR[@]}"
            if [ "$DRY" = 1 ]; then
                printf '   [dry-run] %s -S --needed --noconfirm <paket AUR>\n' "$HELPER"
            elif confirm_no "pasang paket AUR di atas? (default: tidak)"; then
                "$HELPER" -S --needed --noconfirm "${AUR[@]}" || warn "sebagian paket AUR gagal"
                ok "paket AUR selesai"
            else
                warn "paket AUR dilewati"
            fi
        fi
    fi
fi

# ---------------------------------------------------------------------------
step "3/7  Memasang dotfiles ke \$HOME"

if [ "$DRY" = 1 ]; then
    "$REPO/bootstrap.sh" --dry-run --only home 2>&1 | grep -E '^\s+(copy|link)' || true
else
    "$REPO/bootstrap.sh" "--$MODE" --only home
    ok "dotfiles terpasang (mode: $MODE)"
fi

if [ "$RESET_STATE" = 1 ]; then
    if [ "$DRY" = 1 ]; then
        printf '   [dry-run] backup + hapus state Noctalia lama\n'
    else
        backup_dir="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)-noctalia-state"
        for file in settings.toml state.toml theme-tokens.json; do
            src="$HOME/.local/state/noctalia/$file"
            [ -f "$src" ] || continue
            mkdir -p "$backup_dir"
            cp -a "$src" "$backup_dir/$file"
            rm -f "$src"
        done
        [ -d "$backup_dir" ] && ok "state Noctalia lama dibackup ke $backup_dir"
    fi
fi

# ---------------------------------------------------------------------------
step "4/7  Wallpaper default + palette"

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}"
wallpaper_state="$state_dir/wallpaper.current"

ensure_wallpaper() {
    if [ -s "$wallpaper_state" ] && [ -f "$(head -1 "$wallpaper_state")" ]; then
        return 0
    fi

    mkdir -p "$HOME/Pictures/Wallpaper"
    local first=""
    first="$(find "$HOME/Pictures/Wallpaper" -maxdepth 1 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
        -print 2>/dev/null | sort | sed -n '1p')"

    if [ -z "$first" ]; then
        first="$HOME/Pictures/Wallpaper/default.png"
        if [ ! -f "$first" ]; then
            if [ -f /usr/share/noctalia/assets/noctalia-wallpaper.png ]; then
                cp -f /usr/share/noctalia/assets/noctalia-wallpaper.png "$first"
            elif command -v magick >/dev/null 2>&1; then
                magick -size 1920x1080 gradient:'#171211-#feb5a1' "$first"
            else
                return 1
            fi
        fi
    fi

    printf '%s\n' "$first" > "$wallpaper_state"
}

if [ "$DRY" = 1 ]; then
    printf '   [dry-run] siapkan wallpaper default + noctalia-palette + lock screen\n'
else
    mkdir -p "$HOME/Pictures/Wallpaper" "$HOME/Documents/Todo" "$state_dir"
    if ensure_wallpaper; then
        ok "wallpaper aktif: $(head -1 "$wallpaper_state")"
    else
        warn "belum ada wallpaper dan default tidak bisa dibuat"
    fi

    if [ -x "$HOME/.local/bin/noctalia-palette" ]; then
        PATH="$HOME/.local/bin:$PATH" noctalia-palette >/dev/null 2>&1 \
            && ok "palette dibuat + template dirender" \
            || warn "noctalia-palette gagal"
    else
        warn "noctalia-palette tidak ada di ~/.local/bin"
    fi

    if [ -x "$HOME/.local/bin/wallpaper-rotate" ]; then
        PATH="$HOME/.local/bin:$PATH" wallpaper-rotate --lock-only >/dev/null 2>&1 \
            && ok "gambar lock screen dibuat" \
            || warn "gambar lock screen gagal dibuat"
    fi
fi

# ---------------------------------------------------------------------------
step "5/7  Pengaturan sistem (sudo)"

if [ "$DO_SYSTEM" = 0 ]; then
    warn "dilewati (--no-system)"
elif [ "$DRY" = 1 ]; then
    printf '   [dry-run] %s/system/setup-system.sh --dry-run\n' "$REPO"
    "$REPO/system/setup-system.sh" --dry-run
else
    if confirm "terapkan pengaturan sistem (SDDM, grup, service, fish)? butuh sudo"; then
        "$REPO/system/setup-system.sh"
        ok "pengaturan sistem selesai"
    else
        warn "pengaturan sistem dilewati"
    fi
fi

# ---------------------------------------------------------------------------
step "6/7  Systemd user service"

USER_UNITS=(noctalia.service mako.service swaybg.service rice-first-run.service wallpaper-rotate.timer)

if [ "$DRY" = 1 ]; then
    printf '   [dry-run] systemctl --user enable %s\n' "${USER_UNITS[*]}"
else
    if systemctl --user daemon-reload 2>/dev/null; then
        if systemctl --user enable "${USER_UNITS[@]}" 2>/dev/null; then
            ok "service user enabled: ${USER_UNITS[*]}"
        else
            warn "gagal enable service user — login ulang lalu jalankan: systemctl --user enable ${USER_UNITS[*]}"
        fi
        systemctl --user start wallpaper-rotate.timer 2>/dev/null || true
    else
        warn "systemd user manager tidak berjalan — enable service setelah login"
    fi

    systemctl --user mask localsearch-3.service >/dev/null 2>&1 \
        && ok "localsearch-3.service di-mask" \
        || warn "localsearch-3.service tidak bisa di-mask (mungkin tidak terpasang)"

    if command -v gsettings >/dev/null 2>&1; then
        gsettings set org.gnome.desktop.interface monospace-font-name 'MesloLGS Nerd Font Mono 11' 2>/dev/null || true
        gsettings set org.gnome.desktop.interface font-name 'Adwaita Sans 10' 2>/dev/null || true
        gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
    fi
fi

# ---------------------------------------------------------------------------
step "7/7  Verifikasi"

fail=0
check() {
    local label="$1" cmd="$2"
    if eval "$cmd" >/dev/null 2>&1; then
        ok "$label"
    else
        warn "$label — GAGAL"
        fail=$((fail + 1))
    fi
}

if [ "$DRY" = 1 ]; then
    warn "dry-run: verifikasi dilewati"
else
    check "config niri ada"                 "[ -f '$HOME/.config/niri/config.kdl' ]"
    check "config Noctalia ada"             "[ -f '$HOME/.config/noctalia/config.toml' ]"
    check "niri config valid"               "niri validate -c '$HOME/.config/niri/config.kdl'"
    check "Noctalia config valid"           "noctalia config validate '$HOME/.config/noctalia/config.toml'"
    check "palette Wallpaper.json"          "[ -s '$HOME/.config/noctalia/palettes/Wallpaper.json' ]"
    check "token palette lengkap"            "[ -s '$HOME/.local/state/noctalia/theme-tokens.json' ]"
    check "gambar lock screen"               "[ -s '$HOME/.local/share/wallpapers/lock-current.jpg' ]"
    check "skrip rice executable"           "[ -x '$HOME/.local/bin/noctalia-palette' ] && [ -x '$HOME/.local/bin/rice-display-setup' ]"
    check "font MesloLGS terpasang"         "fc-list | grep -qi 'MesloLGS Nerd Font Mono'"
    check "tema SDDM ter-deploy"            "[ -f /var/lib/noctalia-greeter/themes/noctalia/Main.qml ]"
    check "SDDM memakai tema noctalia"      "grep -q '^Current=noctalia' /etc/sddm.conf.d/20-theme.conf"
    check "grup noctalia-greeter ada"       "getent group noctalia-greeter"
    check "user di grup noctalia-greeter"   "getent group noctalia-greeter | cut -d: -f4 | tr ',' '\n' | grep -qx '$USER'"
    check "fish shell default"              "[ \"$(getent passwd "$USER" | cut -d: -f7)\" = \"$(command -v fish)\" ]"
    check "service user enabled"            "systemctl --user is-enabled noctalia.service"
    check "wallpaper aktif valid"           "[ -s '$wallpaper_state' ] && [ -f \"$(head -1 "$wallpaper_state")\" ]"
fi

# ---------------------------------------------------------------------------
printf '\n%s%s━━ Selesai ━━%s\n' "$c_b" "$c_g" "$c_0"

if [ "$DRY" = 1 ]; then
    printf '  Ini baru simulasi. Jalankan tanpa %s--dry-run%s untuk memasang.\n\n' "$c_c" "$c_0"
    exit 0
fi

if [ "${fail:-0}" -gt 0 ]; then
    printf '  %s%s%s Ada %s pemeriksaan yang gagal — lihat pesan di atas.\n\n' "$c_b" "$c_y" "$c_0" "$fail"
else
    printf '  Semua pemeriksaan lolos.\n\n'
fi

cat <<EOF
  Langkah berikutnya:
    1. logout / reboot untuk masuk ke sesi niri + Noctalia
    2. layout widget menyesuaikan monitor otomatis saat login
    3. ganti wallpaper kapan saja:
         wallpaper-rotate --next
    4. kalau ada yang aneh:
         rice-doctor

  Keybind yang perlu diingat:
     Mod+Space    → launcher (fuzzel)
     Mod+Shift+C  → control center
     Mod+Shift+W  → pilih wallpaper
     Mod+Shift+M  → mode hemat memori
     Mod+Ctrl+M   → status memori
     Mod+Shift+D  → toggle desktop widgets
     Mod+Alt+D    → edit layout desktop widgets
     Mod+Shift+L  → lock screen

  Uji layar login tanpa reboot:
     timeout 8 sddm-greeter --test-mode --theme /var/lib/noctalia-greeter/themes/noctalia

EOF
