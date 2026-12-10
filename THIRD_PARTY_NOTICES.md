# Third-party notices

Repo ini memuat beberapa komponen pihak ketiga. Semuanya berlisensi MIT dan
disalin apa adanya (kecuali catatan di bawah) supaya rice bisa dipasang tanpa
koneksi ke plugin store.

## Noctalia plugins

| Plugin | ID | Versi | Penulis | Lisensi | Lokasi di repo |
| --- | --- | --- | --- | --- | --- |
| Clock Card | `local/clock` | 1.0.0 | fichela | MIT | `home/.local/share/noctalia/plugins/clock/` |
| Tasks Card | `local/tasks` | 1.0.0 | fichela | MIT | `home/.local/share/noctalia/plugins/tasks/` |
| System Info Overlay | `local/sysinfo` | 1.0.0 | fichela | MIT | `home/.local/share/noctalia/plugins/sysinfo/` |
| Media Progress | `local/media-progress` | 1.0.0 | fichela | MIT | `home/.local/share/noctalia/plugins/media-progress/` |
| Battery Widget | `yocraft/battery-widget` | 2.1.0 | yocraft | MIT | `home/.local/share/noctalia/plugins/battery-widget/` |
| To Do | `nightwatch75/todo` | 1.2.2 | nightwatch75 | MIT | `home/.local/share/noctalia/plugins/todo/` |

Sumber komunitas:

- Battery Widget — <https://github.com/noctalia-dev/community-plugins/tree/main/battery-widget>
- To Do — <https://github.com/noctalia-dev/community-plugins/tree/main/todo>

Keduanya di-vendor pada versi yang tercantum di atas. Auto-update plugin
dimatikan (`[plugins].auto_update = "none"`) agar tampilan tidak berubah tanpa
sepengetahuan pemilik mesin. Untuk memperbarui, ganti isi foldernya secara
manual atau aktifkan auto-update di Noctalia.

## Font

`home/.local/share/noctalia-greeter/theme/DotGothic16-Regular.ttf` adalah font
DotGothic16. Lisensi OFL ada di
`home/.local/share/noctalia-greeter/theme/OFL.txt`.

## Tema SDDM

Tema SDDM Noctalia di `home/.local/share/noctalia-greeter/theme/` adalah tema
buatan repo ini (QML), memakai font DotGothic16 di atas. Tidak ada kode tema
pihak ketiga lain yang disalin.

## Screenshot

Screenshot di `docs/screenshots/` diambil dari mesin pengembang dan hanya
dipakai untuk dokumentasi.
