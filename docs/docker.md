# Docker

Setiap proyek terdiri dari enam kontainer. Masing-masing mengerjakan satu tugas.

| Service | Port di laptop | Tugas |
|---|---|---|
| `nginx` | 80 dan 443 | Menerima permintaan browser |
| `php` | Tidak dibuka | Menjalankan kode Laravel |
| `queue` | Tidak dibuka | Mengerjakan antrean: email, notifikasi, dan job |
| `scheduler` | Tidak dibuka | Menjalankan jadwal dari `src/routes/console.php` |
| `db` | 13306 | Menyimpan data MariaDB |
| `mailpit` | 8025 | Menampung email percobaan |

Nama kontainernya adalah nama proyek ditambah nama service, misalnya `nama-proyek_php`. Semua port hanya bisa dibuka dari laptopmu sendiri.

Folder `src/` dipasang langsung ke kontainer. Perubahan kode PHP langsung terlihat setelah browser dimuat ulang, tanpa perlu build.

## Perintah yang sering dipakai

Jalankan dari folder proyek.

| Kebutuhan | Perintah |
|---|---|
| Melihat kontainer yang menyala | `docker compose ps` |
| Mengikuti log PHP | `dcl` |
| Mengikuti log antrean | `dcl queue` |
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
| `php/Dockerfile`, `php/local.ini`, `php/www.conf`, atau `php/docker-entrypoint.sh` | `docker compose up -d --build` |

Tidak satu pun dari perintah ini menghapus isi database.

## Kalau port sudah dipakai aplikasi lain

Nomor port bisa diubah di `.env` proyek:

```ini
HTTP_PORT=8080
HTTPS_PORT=8443
DB_PORT_HOST=13307
MAILPIT_PORT=8026
```

Jalankan `dcu`, lalu buka `https://nama-proyek.test:8443`. Sesuaikan juga `APP_URL` di `src/.env`.

## Setelah laptop dinyalakan ulang

Nyalakan Docker Desktop, masuk ke folder proyek, lalu jalankan `dcu`.

## Isi image PHP

Image dibangun dari `php:8.3-fpm` dengan tambahan:

- **Ekstensi PHP:** bcmath, exif, gd, gmp, imagick, intl, pcntl, pdo_mysql, pdo_pgsql, redis, soap, dan zip. Xdebug terpasang, tetapi mati sampai kamu [mengaktifkannya](database.md#mengaktifkan-xdebug)
- **Alat:** Composer, Node.js, npm, git, dan nano

Butuh ekstensi lain? Tambahkan di `php/Dockerfile`, lalu jalankan `docker compose up -d --build`.

Unggahan dibatasi 20 MB. Untuk menaikkannya, ubah `client_max_body_size` di `nginx/default.conf` serta `upload_max_filesize` dan `post_max_size` di `php/local.ini`, lalu build ulang.
