function altus --description 'Jalankan Altus AppImage kalau ada'
    set -l app "$HOME/Applications/Altus.AppImage"
    if test -x "$app"
        "$app" --disable-gpu $argv
    else
        echo "Altus tidak ditemukan di $app" >&2
        return 1
    end
end
