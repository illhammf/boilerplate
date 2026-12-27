# GitHub dan kerja tim

## Repo yang dibuat otomatis

Kalau kamu menjawab `y` saat ditanya, `start.sh` melakukan ini:

1. Memeriksa token ke GitHub dan mengambil username pemiliknya.
2. Membuat repo `nama-proyek-2026`, private secara bawaan.
3. Menulis `README.md`, membuat commit pertama, lalu push ke branch `main`.

Token hanya disimpan di `~/boilerplate/.github-token` dengan izin baca untuk pemilik saja. Token tidak ditulis ke `.git/config` atau alamat remote.

## Supaya dcp tidak meminta password

Remote yang dibuat `start.sh` memakai HTTPS, sehingga Git bisa meminta username dan password saat push. GitHub tidak menerima password akun untuk itu. Karena kunci SSH sudah kamu buat saat persiapan, ganti remote-nya sekali saja:

```bash
cd /root/perkuliahan/nama-proyek
git remote set-url origin git@github.com:USERNAME/nama-proyek-2026.git
git remote -v
```

Ganti `USERNAME` dengan username GitHub kamu.

## Bergabung ke proyek teman

Minta pemilik repo menambahkanmu lewat **Settings → Collaborators**, lalu ikuti langkah ini di WSL.

```bash
# 1. Clone
cd /root/perkuliahan
git clone git@github.com:USERNAME/nama-proyek-2026.git nama-proyek
cd nama-proyek

# 2. Buat .env untuk Docker Compose
cp .env.example .env

# 3. Buat sertifikat lokal
mkdir -p nginx/ssl
mkcert -cert-file nginx/ssl/nama-proyek.test.crt -key-file nginx/ssl/nama-proyek.test.key nama-proyek.test localhost 127.0.0.1

# 4. Daftarkan domain di WSL
echo "127.0.0.1 nama-proyek.test" >> /etc/hosts

# 5. Bangun image dan pasang dependensi
docker compose build
docker compose run --rm --no-deps -w /var/www/html --entrypoint composer php install

# 6. Nyalakan
docker compose up -d
docker compose logs -f php
```

Tunggu sampai log menampilkan `Ready to serve!`. Setelah itu, [tambahkan domain ke hosts Windows](troubleshooting.md#domain-test-tidak-bisa-dibuka).

Kalau kamu belum pernah menjalankan `start.sh`, perintah singkat seperti `dcu` belum terpasang di laptopmu. Pakai padanannya di halaman [Docker](docker.md).

## Kebiasaan kerja bersama

- Ambil perubahan terbaru sebelum mulai: `git pull --rebase origin main`.
- Buat commit kecil dengan pesan yang menjelaskan isinya, misalnya `tambah validasi stok produk`.
- Jangan mengubah migration yang sudah di-push. Buat migration baru.
- Setelah menarik migration dari teman, jalankan `dca migrate`.
- Setelah `composer.json` berubah, jalankan `docker compose exec php composer install`.

## Menyelesaikan konflik

Konflik terjadi saat dua orang mengubah baris yang sama. Git menandainya seperti ini:

```text
<<<<<<< HEAD
versi dari GitHub
=======
versi kamu
>>>>>>> tambah fitur produk
```

Pilih atau gabungkan isinya, hapus ketiga baris penanda, lalu lanjutkan:

```bash
git add .
git rebase --continue
git push origin main
```

Untuk membatalkan dan kembali ke keadaan sebelum rebase, jalankan `git rebase --abort`.

## Yang tidak boleh ikut ter-commit

| File | Alasannya |
|---|---|
| `.github-token` | Memberi akses ke repo kamu |
| `.env` dan `src/.env` | Berisi kunci aplikasi dan password |
| `nginx/ssl/` | Berisi kunci privat sertifikat |
| `db/data/` | Data mentah MariaDB |
| File unggahan pengguna | Bisa berisi data pribadi seperti KTP |

Empat baris pertama sudah ada di `.gitignore` proyek yang dibuat `start.sh`.
