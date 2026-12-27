# Docker

Setiap proyek terdiri dari tiga kontainer. Masing-masing mengerjakan satu tugas.

| Service | Nama kontainer | Port di laptop | Tugas |
|---|---|---|---|
| `nginx` | `nama-proyek_nginx` | 80 dan 443 | Menerima permintaan browser |
| `php` | `nama-proyek_php` | Tidak dibuka | Menjalankan kode Laravel |
| `db` | `nama-proyek_db` | 13306 | Menyimpan data MariaDB |

Folder `src/` dipasang langsung ke kontainer. Perubahan kode PHP langsung terlihat setelah browser dimuat ulang, tanpa perlu build.

## Perintah yang sering dipakai

Jalankan dari folder proyek.

| Kebutuhan | Perintah |
|---|---|
| Melihat kontainer yang menyala | `docker compose ps` |
| Mengikuti log PHP | `docker compose logs -f php` |
| Melihat 50 baris log Nginx terakhir | `docker compose logs --tail=50 nginx` |
| Masuk ke kontainer PHP | `docker compose exec php bash` |
| Memasang ulang dependensi Composer | `docker compose exec php composer install` |
| Melihat pemakaian ruang Docker | `docker system df` |

Keluar dari log dengan `Ctrl+C`. Kontainernya tetap menyala.

## Kapan harus build ulang

| Yang berubah | Yang dijalankan |
|---|---|
| Kode di `src/` | Tidak ada |
| `.env` di root proyek | `dcu` |
| `nginx/default.conf` | `docker compose restart nginx` |
| `php/Dockerfile`, `php/local.ini`, atau `php/docker-entrypoint.sh` | `docker compose up -d --build` |

Menyalakan ulang kontainer `php`, termasuk lewat `dcu` setelah `.env` berubah, akan [mengosongkan database](database.md#mempertahankan-data).

## Setelah laptop dinyalakan ulang

Hanya kontainer `db` yang menyala otomatis bersama Docker. Jalankan `dcu` untuk menyalakan sisanya. Kontainer `db` dari proyek lama juga bisa ikut menyala dan memakai port 13306, jadi biasakan menutup proyek dengan `dcd`.

## Isi image PHP

Image dibangun dari `php:8.3-fpm` dengan tambahan:

- **Ekstensi PHP:** soap, exif, pcntl, intl, gmp, zip, pdo_mysql, pdo_pgsql, bcmath, gd, redis, mongodb, imagick, memcached, dan xdebug
- **Alat:** Composer, Node.js, npm, git, dan nano
- **Cron:** menjalankan Laravel Scheduler setiap menit

Ukuran unggahan dibatasi 20 MB oleh Nginx, walaupun PHP mengizinkan 128 MB. Untuk menaikkannya, ubah `client_max_body_size` di `nginx/default.conf`, lalu restart Nginx.
