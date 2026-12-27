# Perintah singkat

Perintah ini dipasang ke `~/.zshrc` setiap kali `start.sh` dijalankan, dan hanya tersedia di Zsh. Kalau belum dikenali di terminal yang sedang terbuka:

```bash
source ~/.zshrc
```

| Perintah | Fungsi |
|---|---|
| [`dcu`](#dcu) | Menyalakan proyek |
| [`dcd`](#dcd) | Mematikan proyek |
| [`dca`](#dca) | Menjalankan perintah Artisan |
| [`dci`](#dci) | Mengosongkan database lalu mengisinya dari seeder |
| [`dcm`](#dcm) | Membuat model, migration, seeder, dan controller |
| [`dcf`](#dcf) | Membuat halaman admin dari kolom tabel |
| [`dcr`](#dcr) | Menghapus semua file milik satu model |
| [`dcp`](#dcp) | Commit dan push ke GitHub |

!!! info "Jalankan dari folder proyek"
    Perintah selain `dcu` dan `dcp` mencari kontainer PHP dari `COMPOSE_PROJECT_NAME` di file `.env` proyek. Kalau kontainer proyek itu tidak ditemukan, yang dipakai adalah kontainer PHP lain yang sedang menyala. Periksa dulu foldermu sebelum memakai `dcd`, `dci`, atau `dcr`.

## Menyalakan dan mematikan

### dcu

```bash
dcu
```

Sama dengan `docker compose up -d`. Karena entrypoint menjalankan `project:init`, database ikut [dikosongkan dan diisi ulang](database.md#mempertahankan-data) setiap kontainer PHP mulai menyala.

### dcd

```bash
dcd
```

Mematikan dan menghapus kontainer proyek. Kode di `src/` tidak tersentuh.

## Bekerja dengan Laravel

### dca

```bash
dca migrate
dca make:middleware CekUmur
dca route:list
```

Meneruskan perintah ke `php artisan` di dalam kontainer.

### dci

```bash
dci
```

Menjalankan `php artisan project:init`: menghapus semua tabel, menjalankan migration, membuat izin Shield, lalu menjalankan seeder.

!!! danger "Semua data di database terhapus"
    Kalau kamu hanya ingin menerapkan migration baru, pakai `dca migrate` atau `dca project:update`.

### dcm

```bash
dcm Produk
```

Membuat model, migration, seeder, dan controller. Halaman admin belum dibuat, karena tabelnya belum ada. Lanjutkan dengan mengisi migration, `dca migrate`, lalu `dcf Produk`.

### dcf

```bash
dcf Produk
```

Membuat Filament resource. Formulir dan daftarnya disusun dari kolom tabel di database.

### dcr

```bash
dcr Produk
```

Setelah konfirmasi, perintah ini menghapus:

- model, controller, seeder, dan policy
- migration `*_create_produks_table.php`
- Filament resource beserta foldernya

Tabel di database tidak ikut terhapus. Jalankan `dca migrate:rollback` **sebelum** `dcr`.

## Menyimpan ke GitHub

### dcp

```bash
dcp "tambah fitur produk"
```

Menjalankan `git add .`, `git commit`, `git pull origin main --rebase`, dan `git push origin main` secara berurutan. Proses berhenti di langkah pertama yang gagal. Perintah ini mengasumsikan kamu bekerja di branch `main`.

Periksa `git status` lebih dulu, karena **semua** perubahan ikut ter-commit.

## Perintah di dalam kontainer

Masuk ke kontainer PHP:

```bash
docker compose exec php bash
```

Di dalamnya tersedia singkatan lain:

| Perintah | Fungsi |
|---|---|
| `art` | `php artisan` |
| `migrate` | `php artisan migrate` |
| `fresh` | `php artisan migrate:fresh --seed`, **menghapus semua data** |

## Script di folder boilerplate

| Script | Fungsi | Risiko |
|---|---|---|
| `docker-cleanup.sh` | Menghapus semua kontainer, volume, network, dan image | Berlaku untuk **semua** proyek Docker di laptop. Meminta kamu mengetik `CLEAN` |
| `delete-repo.sh awalan` | Menghapus repo GitHub yang namanya diawali teks tertentu | Permanen. Baca daftar repo yang tampil sebelum mengetik `DELETE` |
