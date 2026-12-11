#!/usr/bin/env bash
# ============================================================================
#  validate.sh — pemeriksaan statis + tes layout sebelum commit / rilis.
#
#  Pakai:
#    ./tests/validate.sh
#    ./tests/validate.sh --no-shellcheck
#
#  Exit 0 kalau semua pemeriksaan lolos. Pemeriksaan yang butuh tool tertentu
#  (niri, noctalia, shellcheck) dilewati dengan pesan kalau tool tidak ada.
# ============================================================================

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO"

RUN_SHELLCHECK=1
for arg in "$@"; do
    case "$arg" in
        --no-shellcheck) RUN_SHELLCHECK=0 ;;
        -h|--help) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "argumen tidak dikenal: $arg" >&2; exit 2 ;;
    esac
done

c_g=$'\033[32m'; c_y=$'\033[33m'; c_r=$'\033[31m'; c_b=$'\033[1m'; c_0=$'\033[0m'
pass=0
fail=0
skip=0
ok()   { printf '  %s✓%s %s\n' "$c_g" "$c_0" "$1"; pass=$((pass + 1)); }
bad()  { printf '  %s✗%s %s\n' "$c_r" "$c_0" "$1"; fail=$((fail + 1)); }
note() { printf '  %s-%s %s\n' "$c_y" "$c_0" "$1"; skip=$((skip + 1)); }
head() { printf '\n%s%s%s\n' "$c_b" "$1" "$c_0"; }

# ---------------------------------------------------------------------------
head "1. Sintaks shell"
mapfile -t SCRIPTS < <(
    find . -path ./.git -prune -o -type f \
        \( -name '*.sh' -o -path './home/.local/bin/*' \) -print | sort
)
for script in "${SCRIPTS[@]}"; do
    if bash -n "$script"; then
        ok "bash -n ${script#./}"
    else
        bad "bash -n ${script#./}"
    fi
done

# ---------------------------------------------------------------------------
head "2. ShellCheck"
if [ "$RUN_SHELLCHECK" = 0 ]; then
    note "dilewati (--no-shellcheck)"
elif ! command -v shellcheck >/dev/null 2>&1; then
    note "shellcheck tidak terpasang"
else
    for script in "${SCRIPTS[@]}"; do
        if shellcheck -x -S warning "$script"; then
            ok "shellcheck ${script#./}"
        else
            bad "shellcheck ${script#./}"
        fi
    done
fi

# ---------------------------------------------------------------------------
head "3. JSON & TOML"
for json in tests/fixtures/*.json; do
    if jq empty "$json" >/dev/null 2>&1; then
        ok "JSON ${json#./}"
    else
        bad "JSON ${json#./}"
    fi
done

if command -v python3 >/dev/null 2>&1; then
    while IFS= read -r -d '' toml; do
        if python3 - "$toml" <<'PY'
import sys, tomllib
with open(sys.argv[1], "rb") as handle:
    tomllib.load(handle)
PY
        then
            ok "TOML ${toml#./}"
        else
            bad "TOML ${toml#./}"
        fi
    done < <(find . -path ./.git -prune -o -type f -name '*.toml' -print0 | sort -z)
else
    note "python3 tidak ada — parsing TOML dilewati"
fi

# ---------------------------------------------------------------------------
head "4. Validasi config"
if command -v niri >/dev/null 2>&1; then
    if niri validate -c home/.config/niri/config.kdl >/dev/null 2>&1; then
        ok "niri validate"
    else
        bad "niri validate"
    fi
else
    note "niri tidak terpasang"
fi

if command -v waybar >/dev/null 2>&1; then
    if python3 -c "import json,re; json.loads(re.sub(r'//.*', '', open('home/.config/waybar/config.jsonc').read()))" >/dev/null 2>&1; then
        ok "waybar config parseable"
    else
        bad "waybar config tidak parseable"
    fi
else
    note "waybar tidak terpasang"
fi

if python3 -c "import tomllib; tomllib.load(open('home/.config/matugen/config.toml','rb')); tomllib.load(open('home/.config/matugen/config-light.toml','rb'))" >/dev/null 2>&1; then
    ok "config matugen valid"
else
    bad "config matugen tidak valid"
fi

# ---------------------------------------------------------------------------
head "5. Tidak ada path user / tool lama"
needle="/home/fi""chela"
if grep -RIn --exclude-dir=.git --exclude='*.webp' --exclude='validate.sh' "$needle" . >/tmp/rice-hardcoded.txt 2>&1; then
    bad "masih ada path $needle:"
    sed 's/^/      /' /tmp/rice-hardcoded.txt
else
    ok "tidak ada path /home/<user> yang di-hardcode"
fi
rm -f /tmp/rice-hardcoded.txt

if grep -RInE --exclude-dir=.git --exclude-dir=tests \
    '(^|[^[:alnum:]_])(nocatoo|noctoprevi|archpurge|fixwall)([^[:alnum:]_]|$)' \
    home system packages install.sh bootstrap.sh uninstall.sh >/tmp/rice-tools.txt 2>&1; then
    bad "masih ada referensi tool lama:"
    sed 's/^/      /' /tmp/rice-tools.txt
else
    ok "tidak ada referensi nocatoo/noctoprevi/archpurge/fixwall"
fi
rm -f /tmp/rice-tools.txt

if grep -q 'packages/explicit.txt' install.sh; then
    bad "install.sh membaca explicit.txt"
else
    ok "install.sh tidak memakai explicit.txt"
fi

# ---------------------------------------------------------------------------
head "6. Executable bit"
for script in \
    install.sh uninstall.sh bootstrap.sh packages/install-packages.sh \
    system/setup-system.sh home/.local/bin/cliphist-fuzzel \
    home/.local/bin/control-center home/.local/bin/mem-mode \
    home/.local/bin/palette-generate home/.local/bin/waybar-weather home/.local/bin/waybar-updates \
    home/.local/bin/altus-launcher \
    home/.local/bin/rice-doctor home/.local/bin/rice-first-run \
    home/.local/bin/sddm-theme-sync home/.local/bin/swaybg-current \
    home/.local/bin/wallpaper-picker home/.local/bin/wallpaper-rotate
do
    if [ -x "$script" ]; then
        ok "executable ${script}"
    else
        bad "tidak executable: ${script}"
    fi
done

# ---------------------------------------------------------------------------
head "7. Bar & palet"

for f in home/.config/waybar/config.jsonc home/.config/waybar/style.css home/.config/matugen/config.toml home/.config/matugen/config-light.toml home/.local/bin/palette-generate home/.local/bin/waybar-weather home/.local/bin/waybar-updates; do
    if [ -f "$f" ]; then ok "ada $f"; else bad "tidak ada $f"; fi
done

head "8. Dry-run installer"
if ./bootstrap.sh --dry-run --only home >/dev/null 2>&1; then
    ok "bootstrap.sh --dry-run"
else
    bad "bootstrap.sh --dry-run"
fi

if ./install.sh --dry-run --no-packages --no-system --yes >/dev/null 2>&1; then
    ok "install.sh --dry-run"
else
    bad "install.sh --dry-run"
fi

if ./packages/install-packages.sh --dry-run >/dev/null 2>&1; then
    ok "install-packages.sh --dry-run"
else
    bad "install-packages.sh --dry-run"
fi

# ---------------------------------------------------------------------------
printf '\n%s━━ Ringkasan ━━%s\n' "$c_b" "$c_0"
printf '  %s%d lolos%s, %s%d gagal%s, %s%d dilewati%s\n' \
    "$c_g" "$pass" "$c_0" "$c_r" "$fail" "$c_0" "$c_y" "$skip" "$c_0"

if [ "$fail" -gt 0 ]; then
    exit 1
fi
