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

if command -v noctalia >/dev/null 2>&1; then
    if noctalia config validate home/.config/noctalia/config.toml >/dev/null 2>&1; then
        ok "noctalia config validate"
    else
        bad "noctalia config validate"
    fi

    for plugin in home/.local/share/noctalia/plugins/*/; do
        if noctalia plugins lint "$plugin" >/dev/null 2>&1; then
            ok "noctalia plugins lint $(basename "$plugin")"
        else
            bad "noctalia plugins lint $(basename "$plugin")"
        fi
    done
else
    note "noctalia tidak terpasang"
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
    home/.local/bin/noctalia-palette home/.local/bin/rice-display-setup \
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
head "7. Layout widget mengikuti monitor"

if ! command -v python3 >/dev/null 2>&1; then
    note "python3 tidak ada — tes layout dilewati"
else
    TMP="$(mktemp -d "${TMPDIR:-/tmp}/rice-validate.XXXXXX")"
    trap 'rm -rf "$TMP"' EXIT

    run_case() {
        local fixture="$1" output="$2" width="$3" height="$4" scale="$5"
        local name="$6" clock_cx="$7" clock_cy="$8"
        local dir="$TMP/$name"
        mkdir -p "$dir"
        cp home/.config/noctalia/config.toml "$dir/config.toml"
        cp home/.config/noctalia/config.toml "$dir/settings.toml"

        if ! home/.local/bin/rice-display-setup \
            --from-json "$fixture" \
            --config "$dir/config.toml" \
            --state "$dir/settings.toml" >"$dir/out.txt" 2>&1; then
            bad "display-setup $name gagal: $(tr '\n' ' ' <"$dir/out.txt")"
            return
        fi

        if python3 - "$dir/config.toml" "$output" "$width" "$height" "$scale" "$clock_cx" "$clock_cy" <<'PY'
import sys, tomllib

path, output, width, height, scale, clock_cx, clock_cy = sys.argv[1:]
width, height, scale = float(width), float(height), float(scale)
clock_cx, clock_cy = float(clock_cx), float(clock_cy)

with open(path, "rb") as handle:
    data = tomllib.load(handle)

widgets = data.get("desktop_widgets", {}).get("widget", {})
if not widgets:
    raise SystemExit("tidak ada desktop_widgets.widget")

for key, widget in widgets.items():
    if widget.get("output") != output:
        raise SystemExit(f"{key}: output {widget.get('output')!r} != {output!r}")
    if float(widget.get("placement_width", 0)) != width:
        raise SystemExit(f"{key}: placement_width salah")
    if float(widget.get("placement_height", 0)) != height:
        raise SystemExit(f"{key}: placement_height salah")
    cx, cy = float(widget["cx"]), float(widget["cy"])
    if not (0 <= cx <= width and 0 <= cy <= height):
        raise SystemExit(f"{key}: posisi di luar layar ({cx}, {cy})")

clock = widgets.get("clock", {})
if float(clock.get("cx", -1)) != clock_cx or float(clock.get("cy", -1)) != clock_cy:
    raise SystemExit(f"clock: posisi {clock.get('cx')},{clock.get('cy')} != {clock_cx},{clock_cy}")
PY
        then
            ok "layout $name (${width%.0f}x${height%.0f})"
        else
            bad "layout $name tidak sesuai"
        fi

        # Idempoten: jalankan lagi, file tidak boleh berubah.
        cp "$dir/config.toml" "$dir/before.toml"
        if home/.local/bin/rice-display-setup \
            --from-json "$fixture" \
            --config "$dir/config.toml" \
            --state "$dir/settings.toml" >/dev/null 2>&1 \
            && cmp -s "$dir/before.toml" "$dir/config.toml"; then
            ok "layout $name idempoten"
        else
            bad "layout $name berubah saat dijalankan ulang"
        fi
    }

    run_case tests/fixtures/outputs-1080p.json HDMI-A-1 1920 1080 1.0 "1080p" 360 273
    run_case tests/fixtures/outputs-1440p.json DP-1 2560 1440 1.333333 "1440p" 480 364
    run_case tests/fixtures/outputs-portrait.json eDP-1 1080 1920 1.0 "portrait" 540 190
fi

# ---------------------------------------------------------------------------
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
