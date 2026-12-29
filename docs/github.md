# GitHub dan kerja tim

## Repo yang dibuat otomatis

Kalau kamu memilih private atau public, `start.sh` melakukan ini:

1. Memeriksa token ke GitHub dan mengambil username pemiliknya.
2. Membuat repo `nama-proyek-2026`.
3. Menulis `README.md`, membuat commit pertama, lalu push ke branch `main`.

Token hanya disimpan di `~/boilerplate/.github-token` dengan izin baca untuk pemilik saja. Token tidak ditulis ke `.git/config`, alamat remote, atau argumen perintah.

Kalau repo dengan nama itu sudah ada, `start.sh` tidak mengirim apa pun ke sana. Hapus atau ganti nama repo lama di GitHub, lalu ulangi perintah yang sama.

## Supaya dcp tidak meminta password

Kalau kunci SSH sudah [terhubung ke GitHub](installation.md#8-hubungkan-ssh-ke-github) saat proyek dibuat, remote otomatis memakai SSH dan tidak ada yang perlu dilakukan.

Kalau belum, hubungkan SSH dulu, lalu ganti remote-nya:

```bash
cd ~/perkuliahan/nama-proyek
git remote set-url origin git@github.com:USERNAME/nama-proyek-2026.git
```

Ganti `USERNAME` dengan username GitHub kamu.

## Bergabung ke proyek teman

Minta pemilik repo menambahkanmu lewat **Settings → Collaborators**, lalu ikuti langkah ini di WSL.

```bash
# 1. Clone
cd ~/perkuliahan
git clone git@github.com:USERNAME/nama-proyek-2026.git nama-proyek
cd nama-proyek

# 2. Buat .env dan isi password acak
cp .env.example .env
chmod 600 .env
for k in DB_PASSWORD DB_ROOT_PASSWORD ADMIN_PASSWORD; do
  sed -i "s/^$k=.*/$k=$(openssl rand -hex 12)/" .env
done

# 3. Buat sertifikat lokal
mkdir -p nginx/ssl
mkcert -cert-file nginx/ssl/nama-proyek.test.crt -key-file nginx/ssl/nama-proyek.test.key nama-proyek.test localhost 127.0.0.1

# 4. Daftarkan domain di WSL
echo "127.0.0.1 nama-proyek.test" | sudo tee -a /etc/hosts

# 5. Nyalakan. Pertama kali butuh beberapa menit
docker compose up -d
```

Setelah itu, [tambahkan domain ke hosts Windows](troubleshooting.md#domain-test-tidak-bisa-dibuka). Password di laptopmu berbeda dari punya temanmu, dan bisa dilihat di file `.env`.

Langkah yang sama ada di `README.md` proyek. Perintah singkat seperti `dcu` baru tersedia setelah kamu menjalankan `start.sh` satu kali. Sebelum itu, pakai padanannya di halaman [Docker](docker.md).

## Kebiasaan kerja bersama

- Ambil perubahan terbaru sebelum mulai: `git pull --rebase origin main`.
- Buat commit kecil dengan pesan yang menjelaskan isinya, misalnya `tambah validasi stok produk`.
- Jangan mengubah migration yang sudah di-push. Buat migration baru.
- Setelah menarik migration dari teman, jalankan `dca migrate`. Datamu tetap ada.
- Jalankan `dct` sebelum push.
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
| `db/data/` dan `cadangan/` | Isi database |
| File unggahan pengguna | Bisa berisi data pribadi seperti KTP |

Empat baris pertama sudah ada di `.gitignore` proyek, dan `dcp` menolak berjalan kalau file seperti itu tetap ikut. Baris terakhir adalah tanggung jawabmu.
