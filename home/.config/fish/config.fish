# Konfigurasi fish untuk rice niri + Noctalia.
# CachyOS punya config tambahan; di Arch vanilla file itu tidak ada.

if test -f /usr/share/cachyos-fish-config/cachyos-config.fish
    source /usr/share/cachyos-fish-config/cachyos-config.fish
end

# Script rice ada di ~/.local/bin.
fish_add_path ~/.local/bin

# Opsional: tool pribadi, hanya ditambahkan kalau foldernya ada.
if test -d ~/.kilo/bin
    fish_add_path ~/.kilo/bin
end

# Prompt Pure — warna mengikuti tema statis Gruvbox di Alacritty
# (themes/gruvbox.toml). Universal vars, ditulis ulang tiap start (idempotent).
set -U pure_color_primary '#83a598'
set -U pure_color_current_directory '#8ec07c'
set -U pure_color_success '#b8bb26'
set -U pure_color_danger '#fb4934'
set -U pure_color_warning '#fabd2f'
set -U pure_color_info '#83a598'
set -U pure_color_git_branch '#928374'
set -U pure_color_git_dirty '#fe8019'
set -U pure_color_git_stash '#d3869b'
set -U pure_color_command_duration '#fabd2f'
set -U pure_color_virtualenv '#d3869b'
set -U pure_color_hostname '#a89984'
set -U pure_color_username_normal '#a89984'
set -U pure_color_exit_status '#fb4934'
set -U pure_color_prompt_on_success '#b8bb26'
set -U pure_color_prompt_on_error '#fb4934'
set -U pure_color_dark '#282828'
set -U pure_color_normal '#ebdbb2'
set -U pure_color_mute '#928374'
