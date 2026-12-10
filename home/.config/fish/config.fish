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
