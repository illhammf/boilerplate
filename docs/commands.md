# Perintah singkat

Perintah ini dipasang ke Zsh saat `start.sh` dijalankan. Kalau belum dikenali di terminal yang sedang terbuka:

```bash
exec zsh
```

| Perintah | Fungsi |
|---|---|
| [`dcu`](#dcu) dan [`dcd`](#dcd) | Menyalakan dan mematikan proyek |
| [`dcinfo`](#dcinfo) | Alamat, akun admin, dan password database |
| [`dcl`](#dcl) | Mengikuti log |
| [`dca`](#dca) | Menjalankan perintah Artisan |
| [`dcm`](#dcm) | Membuat model, migration, seeder, dan controller |
| [`dcf`](#dcf) | Membuat halaman admin dari kolom tabel |
| [`dcr`](#dcr) | Menghapus semua file milik satu model |
| [`dct`](#dct) | Menjalankan tes |
| [`dcbackup`](#dcbackup) dan [`dcrestore`](#dcrestore) | Mencadangkan dan mengembalikan database |
| [`dcaudit`](#dcaudit) | Mencari paket yang punya celah keamanan |
| [`dci`](#dci) | Mengosongkan database lalu mengisinya dari seeder |
| [`dcp`](#dcp) | Commit dan push ke GitHub |
| `dchelp` | Menampilkan daftar ini di terminal |

!!! info "Jalankan dari folder proyek"
    Perintahnya bekerja di folder proyek dan semua subfoldernya. Di luar itu, perintah berhenti dengan pesan, jadi tidak mungkin mengenai proyek lain.

## Menyalakan dan melihat

### dcu

```bash
dcu
```

Menyalakan proyek dengan `docker compose up -d`. Migration baru ikut dijalankan, dan data yang sudah ada tidak disentuh.

### dcd

```bash
dcd
```

Mematikan proyek. Kode dan isi database tetap ada.

### dcinfo

```bash
dcinfo
```

Menampilkan alamat website, akun admin, koneksi database, dan kontainer yang sedang menyala. Password admin yang tampil adalah password awal. Kalau sudah kamu ganti di panel, yang berlaku adalah yang baru.

### dcl

```bash
dcl
dcl nginx
dcl queue
```

Mengikuti log. Tanpa nama service, yang tampil adalah log PHP. Keluar dengan `Ctrl+C`, dan proyek tetap menyala.

## Bekerja dengan Laravel

### dca

```bash
dca migrate
dca make:middleware CekUmur
dca route:list
```

Meneruskan perintah ke `php artisan` di dalam kontainer.

### dcm

```bash
dcm Produk
```

Membuat model, migration, seeder, dan controller. Halaman admin belum dibuat, karena tabelnya belum ada. Lanjutkan dengan mengisi migration, `dca migrate`, lalu `dcf Produk`.

### dcf

```bash
dcf Produk
```

Membuat Filament resource. Formulir dan daftarnya disusun dari kolom tabel di database. Setelahnya, jalankan `dca project:update` untuk membuat izinnya.

### dcr

```bash
dcr Produk
```

Menampilkan daftar file milik model itu, lalu menghapusnya setelah kamu menjawab `y`:

- model, controller, seeder, dan policy
- migration `*_create_produks_table.php`
- Filament resource beserta foldernya

Tabel di database tidak ikut terhapus. Jalankan `dca migrate:rollback` **sebelum** `dcr`.

### dct

```bash
dct
dct --filter=Produk
```

Menjalankan semua tes, atau hanya yang namanya cocok. Tes memakai database sementara, jadi datamu tidak tersentuh.

## Data dan keamanan

### dcbackup

```bash
dcbackup
```

Menyimpan seluruh isi database ke `cadangan/`, dengan tanggal dan jam di nama filenya. Folder ini tidak ikut ke GitHub.

### dcrestore

```bash
dcrestore cadangan/nama-proyek-20261229-215215.sql.gz
```

Menimpa isi database dengan isi cadangan, setelah kamu mengonfirmasi.

### dci

```bash
dci
```

Menghapus semua tabel, menjalankan migration dari awal, membuat izin, lalu menjalankan seeder. Ada konfirmasi, dan perintah ini ditolak kalau `APP_ENV=production`.

!!! danger "Semua data di database terhapus"
    Kalau kamu hanya ingin menerapkan migration baru, pakai `dca migrate`. Masih butuh datanya? Jalankan `dcbackup` dulu.

### dcaudit

```bash
dcaudit
```

Mencocokkan paket PHP di proyekmu dengan daftar celah keamanan yang sudah dipublikasikan. Kalau ada yang ditemukan:

```bash
docker compose exec php composer update
dct
```

## Menyimpan ke GitHub

### dcp

```bash
dcp "tambah fitur produk"
```

Menjalankan `git add`, `git commit`, `git pull --rebase`, dan `git push` secara berurutan di branch yang sedang aktif. Proses berhenti di langkah pertama yang gagal.

`dcp` menolak berjalan kalau ada `.env`, token, kunci, atau cadangan database yang akan ikut ter-commit. Selain itu, **semua** perubahan ikut, jadi periksa `git status` lebih dulu.

## Perintah di dalam kontainer

Masuk ke kontainer PHP:

```bash
docker compose exec php bash
```

Di dalamnya tersedia singkatan `art` untuk `php artisan`, dan `migrate` untuk `php artisan migrate`.

## Script di folder boilerplate

| Script | Fungsi | Risiko |
|---|---|---|
| `docker-cleanup.sh` | Menghapus semua kontainer, volume, network, dan image | Berlaku untuk **semua** proyek Docker di laptop. Meminta kamu mengetik `CLEAN` |
| `delete-repo.sh awalan` | Menghapus repo GitHub yang namanya diawali teks tertentu | Permanen. Baca daftar repo yang tampil sebelum mengetik `DELETE` |
| `tests/run.sh` | Menguji `start.sh` tanpa menyentuh Docker atau GitHub | Tidak ada |
