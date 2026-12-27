# Database dan Xdebug

## Hubungkan Navicat atau DBeaver

| Kolom | Isi |
|---|---|
| Host | `127.0.0.1` |
| Port | `13306` |
| User | `root` |
| Password | `p455w0rd` |
| Database | `nama-proyek` |

Laravel memakai alamat berbeda, yaitu `db:3306`, karena berjalan di dalam jaringan Docker. Port `13306` hanya untuk aplikasi di laptopmu. Jangan menukar keduanya di `src/.env`.

!!! warning "Password lokal"
    Password ini tertulis di repo publik. Jangan memakainya di server.

## Mempertahankan data

Setiap kali kontainer PHP mulai menyala, `docker-entrypoint.sh` menjalankan `php artisan project:init`. Perintah itu memanggil `migrate:fresh`, yang menghapus semua tabel, lalu mengisi ulang dari seeder.

| Kejadian | Isi database |
|---|---|
| Mengubah kode di `src/` | Tetap |
| `dca migrate` | Tetap |
| `dcd` lalu `dcu` | **Dikosongkan**, lalu diisi seeder |
| `docker compose restart php` | **Dikosongkan**, lalu diisi seeder |
| Laptop restart, lalu `dcu` | **Dikosongkan**, lalu diisi seeder |
| `dci` | **Dikosongkan**, lalu diisi seeder |

Pilih salah satu cara berikut.

=== "Simpan di seeder"

    Paling cocok untuk data contoh dan kerja tim, karena semua anggota mendapat data yang sama. Caranya ada di [langkah 6 tutorial CRUD](tutorial-crud.md#6-simpan-data-contoh-di-seeder).

=== "Matikan reset otomatis"

    Cocok kalau kamu sudah mengisi data asli. Buka `php/docker-entrypoint.sh` **di folder proyekmu**, lalu ganti baris ini:

    ```bash
    php artisan project:init || true
    ```

    menjadi:

    ```bash
    php artisan project:update || true
    ```

    `project:update` menjalankan migration baru tanpa menghapus data. Terapkan dengan build ulang:

    ```bash
    docker compose up -d --build
    ```

    Setelah perubahan ini, database yang masih kosong tidak otomatis berisi akun admin. Jalankan `dci` satu kali untuk mengisinya, misalnya di laptop teman yang baru clone.

=== "Cadangkan dulu"

    Simpan salinan sebelum `dcd`:

    ```bash
    docker compose exec -T db mysqldump -uroot -pp455w0rd nama-proyek > cadangan.sql
    ```

    Kembalikan setelah `dcu` selesai dan log menampilkan `Ready to serve!`:

    ```bash
    docker compose exec -T db mysql -uroot -pp455w0rd nama-proyek < cadangan.sql
    ```

    Jangan ikutkan `cadangan.sql` ke commit kalau berisi data pribadi.

## Dua file .env

| File | Dibaca oleh | Isinya |
|---|---|---|
| `.env` | Docker Compose | Nama proyek dan saklar Xdebug |
| `src/.env` | Laravel | `APP_KEY`, koneksi database, email, dan pengaturan lain |

Keduanya tidak di-commit. `src/.env` dibuat otomatis saat kontainer pertama kali menyala, dan tidak ditimpa sesudahnya.

## Mengaktifkan Xdebug

Xdebug memungkinkan kamu menghentikan program di satu baris dan memeriksa isi variabelnya. Fitur ini mati secara bawaan karena memperlambat aplikasi.

1. Ubah `.env` di root proyek:

    ```ini
    XDEBUG=true
    ```

2. Terapkan dengan `dcu`. Ingat, langkah ini ikut mengosongkan database.
3. Pasang extension **PHP Debug** di VS Code, lalu buat file berikut:

    ```json title=".vscode/launch.json"
    {
      "version": "0.2.0",
      "configurations": [
        {
          "name": "Xdebug di Docker",
          "type": "php",
          "request": "launch",
          "port": 9003,
          "pathMappings": {
            "/var/www/html": "${workspaceFolder}/src"
          }
        }
      ]
    }
    ```

4. Tekan `F5`, pasang breakpoint, lalu buka halaman di browser.

Kembalikan ke `XDEBUG=false` setelah selesai.
