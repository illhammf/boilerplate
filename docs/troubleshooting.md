# Pemecahan masalah

Mulai dari dua perintah ini di folder proyek. Keduanya biasanya sudah menunjukkan bagian yang bermasalah.

```bash
dcinfo     # kontainer mana yang tidak menyala?
dcl        # apa kata log PHP?
```

| Gejala | Kemungkinan penyebab |
|---|---|
| [502 Bad Gateway](#502-bad-gateway) | PHP belum siap, atau `vendor/` tidak lengkap |
| [port is already allocated](#port-sudah-dipakai) | Proyek lain masih menyala |
| [Domain .test tidak bisa dibuka](#domain-test-tidak-bisa-dibuka) | File hosts Windows belum berisi domain |
| [Browser menganggap situs tidak aman](#browser-menganggap-situs-tidak-aman) | Windows belum mengenal CA dari mkcert |
| [Panel menampilkan 403](#panel-menampilkan-403) | Akun belum punya izin |
| [Data hilang setelah dcu](#data-hilang-setelah-dcu) | Proyek dibuat sebelum 29 Desember 2026 |
| [Perubahan di src/.env tidak berpengaruh](#perubahan-di-srcenv-tidak-berpengaruh) | Konfigurasi sedang di-cache |
| [Login Google gagal](#login-google-gagal) | Dibuka dari alamat `.test` |
| [Composer gagal 3 kali](#composer-gagal) | Internet atau DNS WSL lambat |
| [Token ditolak, status 401](#token-github-ditolak) | Token salah, kedaluwarsa, atau dihapus |
| [Resolving timed out](#resolving-timed-out) | DNS WSL macet |
| [Commit awal gagal](#commit-awal-gagal) | Identitas Git belum diisi |
| [Push gagal](#push-gagal) | Masalah login, atau repo sudah berisi commit lain |
| [Perintah dcu tidak dikenali](#perintah-dcu-tidak-dikenali) | Terminal belum memuat `~/.zshrc` |
| [Perintah code tidak ditemukan](#perintah-code-tidak-ditemukan) | VS Code belum ada di PATH WSL |
| [MassAssignmentException](#massassignmentexception) | Kolom belum terdaftar di `$fillable` |

## Aplikasi

### 502 Bad Gateway

Nginx menyala, tetapi PHP belum menjawab. Lihat log-nya dengan `dcl`.

Kalau prosesnya masih berjalan, tunggu sampai muncul `Ready to serve!`. Kalau log menyebut `autoload.php`, periksa file berikut:

```bash
ls src/vendor/autoload.php
```

Kalau file itu tidak ada, pasang ulang dependensinya. Folder `vendor/` aman dihapus karena isinya selalu bisa diunduh lagi dari `composer.lock`.

```bash
docker compose stop php
rm -rf src/vendor
docker compose run --rm --no-deps --entrypoint composer php install
dcu
```

**Periksa:** `grep APP_KEY src/.env` harus menampilkan nilai yang diawali `base64:`.

### Port sudah dipakai

Pesan `port is already allocated` berarti port 80, 443, 13306, atau 8025 sedang dipakai. Cari kontainernya:

```bash
docker ps --format "table {{.Names}}\t{{.Ports}}"
```

Masuk ke folder proyek yang masih menyala, matikan, lalu nyalakan proyekmu:

```bash
cd ~/perkuliahan/proyek-lain
dcd
cd ~/perkuliahan/nama-proyek
dcu
```

Kalau tidak ada kontainer yang memakainya, tutup aplikasi Windows seperti XAMPP, Laragon, atau IIS. Bisa juga [ganti nomor port](docker.md#kalau-port-sudah-dipakai-aplikasi-lain) proyekmu.

### Panel menampilkan 403

Panel hanya untuk akun yang punya izin. Masuk sebagai `admin@admin.com`, buka menu **Peran**, lalu beri izin ke role akun itu.

Menu fitur yang baru dibuat tidak muncul? Jalankan `dca project:update`, lalu beri izinnya.

### Data hilang setelah dcu

Proyek yang dibuat sebelum 29 Desember 2026 mengosongkan database setiap dinyalakan. Ikuti [cara memperbaikinya](https://github.com/illhammf/boilerplate/blob/main/CHANGELOG.md#proyek-yang-sudah-telanjur-dibuat). Data yang sudah terhapus hanya bisa kembali dari cadangan.

Proyek yang lebih baru tidak menghapus data. Lihat [mempertahankan data](database.md#mempertahankan-data).

### Perubahan di src/.env tidak berpengaruh

Konfigurasinya sedang di-cache, biasanya karena `dca project:cache`. Bersihkan:

```bash
dca optimize:clear
```

### Login Google gagal

Buka halaman login dari `https://localhost/admin/login`, bukan dari alamat `.test`. Pesan `redirect_uri_mismatch` berarti alamat di Google Cloud Console belum sama persis dengan `https://localhost/auth/google/callback`.

### MassAssignmentException

Pesannya berbunyi `Add [nama] to fillable property`. Daftarkan kolomnya di model:

```php
protected $fillable = ['nama', 'harga', 'stok'];
```

## Domain dan HTTPS

### Domain .test tidak bisa dibuka

Buka **Notepad sebagai Administrator**, lalu buka file `C:\Windows\System32\drivers\etc\hosts`. Tambahkan baris ini dan simpan:

```text
127.0.0.1 nama-proyek.test
```

**Periksa** dari PowerShell. Jawabannya harus datang dari `127.0.0.1`.

```powershell
ping nama-proyek.test
```

### Browser menganggap situs tidak aman

Ikuti langkah [percayakan sertifikat ke Windows](installation.md#5-percayakan-sertifikat-ke-windows), lalu tutup semua jendela browser. Firefox bisa memakai daftar sertifikatnya sendiri, jadi coba dulu dengan Chrome atau Edge.

## Composer dan jaringan

### Composer gagal

Periksa koneksi dari WSL:

```bash
curl -I https://repo.packagist.org
```

Kalau ada jawaban `HTTP`, ulangi perintah `start.sh` yang sama. Prosesnya dilanjutkan dari tahap ini.

### Resolving timed out

Ini masalah DNS, bukan token. `start.sh` sudah mencoba DNS cadangan untuk GitHub. Untuk memperbaiki WSL secara keseluruhan, periksa isi `/etc/resolv.conf`:

```bash
cat /etc/resolv.conf
```

Kalau file itu kosong atau tidak ada, isi dengan server DNS publik:

```bash
rm -f /etc/resolv.conf
echo "nameserver 1.1.1.1" > /etc/resolv.conf
```

File ini tidak ditimpa WSL selama `generateResolvConf=false` ada di `/etc/wsl.conf`.

## GitHub

### Token GitHub ditolak

Status 401 berarti GitHub tidak mengenali token. Buat [token classic baru](https://github.com/settings/tokens) dengan scope `repo`, lalu ganti isinya:

```bash
nano ~/boilerplate/.github-token
```

### Commit awal gagal

```bash
git config --global user.name "Nama Kamu"
git config --global user.email "emailkamu@gmail.com"
```

Lalu ulangi perintah `start.sh` yang sama.

### Push gagal

| Pesan | Perbaikan |
|---|---|
| `Authentication failed` atau diminta password | [Ganti remote ke SSH](github.md#supaya-dcp-tidak-meminta-password) |
| `Permission denied (publickey)` | Periksa dengan `ssh -T git@github.com`, lalu ulangi [langkah SSH](installation.md#8-hubungkan-ssh-ke-github) |
| `rejected` atau `fetch first` | Jalankan `git pull --rebase origin main`, lalu push lagi |
| Repo sudah ada di akunmu | Hapus atau ganti nama repo lama di GitHub, lalu ulangi perintah `start.sh` |
| `CONFLICT` | [Selesaikan konflik](github.md#menyelesaikan-konflik) |

Jangan memakai `git push --force` di repo tim, karena commit teman bisa terhapus.

## Terminal

### Perintah dcu tidak dikenali

Pastikan kamu memakai Zsh, lalu muat ulang konfigurasinya:

```bash
exec zsh
```

Kalau masih gagal, periksa apakah alias sudah ditulis. Hasilnya harus lebih dari 0.

```bash
grep -c "BOILERPLATE START" ~/.zshrc
```

### Perintah code tidak ditemukan

Cari lokasi VS Code dari WSL:

```bash
find "/c/Program Files" /c/Users/*/AppData/Local/Programs -maxdepth 3 -iname code -path "*bin*" 2>/dev/null
```

Tambahkan folder `bin` yang ditemukan ke PATH. Contohnya:

```bash
echo 'export PATH="$PATH:/c/Program Files/Microsoft VS Code/bin"' >> ~/.zshrc
source ~/.zshrc
which code
```

Gunakan `/c/`, bukan `/mnt/c/`, karena `wsl.conf` memakai `root=/`.

## Masih buntu?

[Buka issue di GitHub](https://github.com/illhammf/boilerplate/issues) dan sertakan:

- perintah yang kamu jalankan
- pesan error lengkap
- hasil `docker compose ps` dan `docker compose logs --tail=50 php`

Jangan menyalin hasil `dcinfo`, karena berisi password. Hapus juga token dari teks sebelum mengirimnya.
