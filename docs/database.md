# Database dan Xdebug

## Hubungkan Navicat atau DBeaver

| Kolom | Isi |
|---|---|
| Host | `127.0.0.1` |
| Port | `13306` |
| User | `laravel` |
| Password | Lihat dengan `dcinfo` |
| Database | `nama-proyek` |

Laravel memakai alamat berbeda, yaitu `db:3306`, karena berjalan di dalam jaringan Docker. Port `13306` hanya untuk aplikasi di laptopmu. Jangan menukar keduanya di `src/.env`.

Password dibuat acak untuk setiap proyek, dan database hanya bisa dibuka dari laptopmu sendiri. Butuh akses penuh? Pakai user `root` dengan password dari `DB_ROOT_PASSWORD` di file `.env`.

!!! warning "Mengubah password di .env tidak mengubah database"
    Password hanya dibaca saat database dibuat pertama kali. Mengubahnya di `.env` sesudah itu membuat keduanya tidak cocok.

## Mempertahankan data

Data tetap ada sampai kamu sendiri yang menghapusnya.

| Kejadian | Isi database |
|---|---|
| Mengubah kode di `src/` | Tetap |
| `dcd` lalu `dcu`, atau laptop restart | Tetap |
| `dca migrate` | Tetap, tabel baru ditambahkan |
| `dct` | Tetap, tes memakai database sementara |
| `dci` | **Dikosongkan** setelah konfirmasi, lalu diisi seeder |
| Menghapus folder `db/data/` | **Hilang** |

### Mencadangkan

```bash
dcbackup
```

Lakukan ini sebelum mengubah migration, memakai `dci`, atau memperbarui paket. Untuk mengembalikannya:

```bash
ls cadangan/
dcrestore cadangan/nama-file.sql.gz
```

Cadangan disimpan di laptop yang sama. Untuk data penting, salin juga ke tempat lain. Jangan meletakkannya di GitHub kalau berisi data pribadi.

### Data contoh untuk tim

Data yang diketik di panel hanya ada di laptopmu. Supaya semua anggota tim mendapat data yang sama, tulis di seeder. Caranya ada di [langkah 6 tutorial CRUD](tutorial-crud.md#6-simpan-data-contoh-di-seeder).

### Proyek yang dibuat sebelum 29 Desember 2026

Proyek itu masih mengosongkan database setiap kontainer PHP menyala. Ikuti [cara memperbaikinya](https://github.com/illhammf/boilerplate/blob/main/CHANGELOG.md#proyek-yang-sudah-telanjur-dibuat).

## Email percobaan

Semua email dari aplikasi ditampung Mailpit dan bisa dibaca di `http://localhost:8025`. Tidak ada yang terkirim ke alamat sungguhan, jadi aman untuk mencoba fitur lupa password atau notifikasi. Isinya hilang setelah `dcd`.

## Dua file .env

| File | Dibaca oleh | Isinya |
|---|---|---|
| `.env` | Docker Compose | Nama proyek, password, port, dan saklar Xdebug |
| `src/.env` | Laravel | `APP_KEY`, koneksi database, email, dan pengaturan lain |

Keduanya tidak di-commit. `src/.env` dibuat otomatis saat kontainer pertama kali menyala, dan tidak ditimpa sesudahnya.

## Mengaktifkan Xdebug

Xdebug memungkinkan kamu menghentikan program di satu baris dan memeriksa isi variabelnya. Fitur ini mati secara bawaan karena memperlambat aplikasi.

1. Ubah `.env` di root proyek:

    ```ini
    XDEBUG=true
    ```

2. Terapkan dengan `dcu`.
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
