# Catatan Perubahan

Semua perubahan penting pada boilerplate dicatat di sini, yang terbaru di atas.

## 29 Desember 2026

Upgrade besar pada `start.sh`, keamanan, dan isi website yang dihasilkan. Cara pakainya tetap sama: `./start.sh nama_proyek`.

### Yang paling terasa

| Dulu | Sekarang |
|---|---|
| Isi database dikosongkan setiap `dcu` | Data tetap ada. Database hanya diisi saat masih kosong |
| Pertanyaan muncul di tengah proses | Satu pertanyaan di awal: repo private, public, atau tidak usah |
| Gagal di tengah jalan berarti mengulang dari nol | Jalankan perintah yang sama, lanjut dari tahap yang belum selesai |
| Password sama di semua proyek (`p455w0rd` dan `password`) | Password acak di setiap proyek, lihat dengan `dcinfo` |
| Halaman depan bawaan Laravel | Panduan langkah berikutnya yang mencentang sendiri |

### start.sh

- Alat, port, dan token GitHub diperiksa **sebelum** membuat apa pun.
- Opsi baru: `--private`, `--public`, `--tanpa-github`, `--yes`, `--tanpa-docker`, `--tanpa-hosts`, `--tanpa-editor`, `--help`.
- Kalau proyek lain sedang memakai port yang sama, namanya disebutkan dan kamu ditanya sebelum proyek itu dimatikan.
- Unduhan Composer disimpan dan dipakai lagi oleh proyek berikutnya.
- VS Code tidak lagi wajib. Kalau tidak ditemukan, proyek tetap dibuat.
- Repo dengan nama yang sudah ada tidak pernah di-push. Sebelumnya isinya bisa tercampur.
- Remote otomatis memakai SSH kalau kunci SSH-mu sudah terhubung, jadi `dcp` tidak meminta password.
- Isinya dipecah ke folder `lib/`, dan punya 51 tes sendiri: `./tests/run.sh`.
- Versi macOS sekarang memakai `start.sh` yang sama. Dulu versi itu selalu membuat repo public dan ikut mengirim kunci sertifikat ke GitHub.

### Perintah singkat

- Baru: `dcinfo`, `dcl`, `dct`, `dcbackup`, `dcrestore`, `dcaudit`, dan `dchelp`.
- `dcd`, `dci`, dan `dcr` hanya bekerja pada proyek di folder tempatmu berada. Dulu bisa mengenai proyek lain yang sedang menyala.
- `dci` meminta konfirmasi, dan `dcr` menampilkan daftar file sebelum menghapus.
- `dcp` menolak `.env`, token, kunci, dan cadangan database.
- Berlaku juga untuk proyek lama. Perintahnya dimuat langsung dari folder boilerplate, jadi ikut terbaru setelah `git pull`.
- `dcu` memperingatkan kalau proyeknya masih versi lama yang mengosongkan database, dan bertanya dulu sebelum menyalakannya.
- `dcv` di macOS dihapus. Penggantinya `dcf`.

### Website yang dihasilkan

- **Halaman depan baru** dengan delapan langkah, dari masuk ke panel sampai menyimpan ke GitHub. Di server, pengunjung hanya melihat pemberitahuan bahwa situs sedang disiapkan.
- **Login Google**, aktif setelah dua kunci diisi di `src/.env`.
- **Mailpit** di `http://localhost:8025` menampung semua email percobaan.
- **Antrean dan jadwal** berjalan otomatis di kontainer sendiri. Sebelumnya antrean tidak pernah dikerjakan.
- **28 tes bawaan** untuk login, izin, data, dan keamanan. Jalankan dengan `dct`.
- README setiap proyek berisi panduan untuk teman satu tim dan daftar periksa sebelum naik ke server.

### Keamanan

- Paket Laravel, Livewire, dan Filament diperbarui. Versi sebelumnya punya puluhan celah yang sudah dipublikasikan, termasuk celah kritis di Livewire 3.6.2 (CVE-2025-54068).
- Website, database, dan Mailpit hanya bisa dibuka dari laptopmu, bukan dari jaringan WiFi yang sama.
- Panel admin hanya bisa dibuka akun yang punya izin. Sebelumnya semua akun bisa masuk.
- Pengelola pengguna tidak bisa lagi mengangkat dirinya menjadi `super_admin`.
- Token GitHub tidak lagi terlihat di daftar proses, baik di `start.sh` maupun `delete-repo.sh`.
- Nginx hanya melihat folder `public`. File unggahan tidak pernah dijalankan sebagai PHP, sedangkan HTML dan SVG diunduh, bukan ditampilkan.
- Header keamanan dipasang di semua halaman, dan cookie sesi hanya dikirim lewat HTTPS.
- `project:init`, `migrate:fresh`, dan sejenisnya ditolak kalau `APP_ENV=production`.
- Tes tidak bisa lagi menyentuh database asli, termasuk setelah `dca project:cache`.

### Panduan hosting

`ptt/Readme.md` ditulis ulang menjadi panduan lengkap: tunnel sementara untuk demo, VPS dengan Cloudflare dan Nginx Proxy Manager, cek DNS, sampai daftar masalah yang sering muncul. Jalur NPM sudah dicoba di laptop, dari clone sampai login admin.

### Yang dihapus

- Ekstensi PHP `mongodb` dan `memcached`, serta SSH dan Telnet di dalam image. Butuh lagi? Tambahkan di `php/Dockerfile` proyekmu.
- `bun.lock`. Aset dibangun dengan npm, jadi penggantinya `package-lock.json`.
- Dua tes contoh bawaan Laravel.
- `start_old.sh`, karena sudah digantikan `start.sh`.

### Proyek yang sudah telanjur dibuat

Upgrade ini **tidak mengubah proyek lama**. Proyek yang dibuat sebelum tanggal ini masih mengosongkan database setiap dinyalakan, kecuali sudah kamu ubah sendiri. Setelah kamu menjalankan `start.sh` versi baru satu kali, `dcu` akan memperingatkanmu. Perbaiki sebelum menyalakannya lagi:

```bash
cd ~/perkuliahan/nama-proyek

# 1. Cadangkan. Nyalakan database saja, PHP jangan dulu
docker compose up -d db
docker compose exec -T db mysqldump -uroot -pp455w0rd nama-proyek > ~/cadangan-nama-proyek.sql

# 2. Matikan baris yang mengosongkan database. Migration tetap berjalan
sed -i 's/^php artisan project:init/# &/' php/docker-entrypoint.sh
grep -n 'project:init' php/docker-entrypoint.sh     # baris perintahnya harus diawali #

# 3. Bangun ulang dan nyalakan
docker compose up -d --build
```

Kalau langkah 1 menampilkan `Can't connect`, tunggu 10 detik lalu ulangi. Pastikan file cadangannya tidak kosong sebelum lanjut ke langkah 2.

Setelah itu, tutup celah Livewire di proyek yang sama, lalu coba halaman-halaman utamanya:

```bash
docker compose exec php composer update livewire/livewire laravel/framework --with-dependencies
```

### Yang belum sempurna

- `start_mac.sh` sudah diuji di bash 3.2, versi bawaan macOS, tetapi belum pernah dicoba di Mac sungguhan.
- Login Google di laptop harus dibuka dari `https://localhost/admin/login`, karena Google menolak domain `.test`.
- Panduan hosting belum dicoba dengan domain, VPS, dan sertifikat Let's Encrypt sungguhan. Yang sudah dicoba: seluruh jalurnya di laptop, memakai sertifikat buatan sendiri.
- `npm audit` masih melaporkan dua celah tingkat sedang di alat penyusun CSS. Alat itu tidak ikut berjalan di website.
- Paket `z3d0x/filament-logger` (log aktivitas) sudah tidak dikembangkan pembuatnya. Masih berfungsi, tetapi perlu diganti saat pindah ke Filament versi berikutnya.

### Tahap berikutnya

Laravel 12 menerima perbaikan keamanan sampai 24 Februari 2027. Berikutnya boilerplate perlu pindah ke Laravel 13 dan Filament 5. Yang menahan saat ini adalah empat plugin panel yang belum mendukungnya: tema, log aktivitas, pengoptimal gambar, dan bilah progres.
