# Pemecahan masalah

Mulai dari dua perintah ini di folder proyek. Keduanya biasanya sudah menunjukkan bagian yang bermasalah.

```bash
docker compose ps
docker compose logs --tail=50 php
```

| Gejala | Kemungkinan penyebab |
|---|---|
| [502 Bad Gateway](#502-bad-gateway) | PHP belum siap, atau `vendor/` tidak lengkap |
| [port is already allocated](#port-sudah-dipakai) | Proyek lain masih menyala |
| [Domain .test tidak bisa dibuka](#domain-test-tidak-bisa-dibuka) | File hosts Windows belum berisi domain |
| [Browser menganggap situs tidak aman](#browser-menganggap-situs-tidak-aman) | Windows belum mengenal CA dari mkcert |
| [Data hilang setelah dcu](#data-hilang-setelah-dcu) | `project:init` berjalan saat kontainer menyala |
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

Nginx menyala, tetapi PHP belum menjawab. Lihat log-nya:

```bash
docker compose logs -f php
```

Kalau prosesnya masih berjalan, tunggu sampai muncul `Ready to serve!`. Kalau log menyebut `autoload.php`, periksa file berikut:

```bash
ls src/vendor/autoload.php
```

Kalau file itu tidak ada, pasang ulang dependensinya. Folder `vendor/` aman dihapus karena isinya selalu bisa diunduh lagi dari `composer.lock`.

```bash
docker compose stop php
rm -rf src/vendor
docker compose run --rm --no-deps -w /var/www/html --entrypoint composer php install
docker compose up -d
```

**Periksa:** `grep APP_KEY src/.env` harus menampilkan nilai yang diawali `base64:`.

### Port sudah dipakai

Pesan `port is already allocated` berarti port 80, 443, atau 13306 sedang dipakai. Cari kontainernya:

```bash
docker ps --format "table {{.Names}}\t{{.Ports}}"
```

Masuk ke folder proyek yang masih menyala, matikan, lalu nyalakan proyekmu:

```bash
cd /root/perkuliahan/proyek-lain
docker compose down
cd /root/perkuliahan/nama-proyek
dcu
```

Kalau tidak ada kontainer yang memakainya, periksa aplikasi Windows seperti XAMPP, Laragon, atau IIS.

### Data hilang setelah dcu

Ini perilaku bawaan, bukan kerusakan database. Entrypoint menjalankan `project:init` setiap kontainer PHP menyala. Pilih cara [mempertahankan data](database.md#mempertahankan-data). Data yang sudah terhapus hanya bisa kembali dari cadangan.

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

Kalau ada jawaban `HTTP`, ulangi pemasangan dari folder proyek:

```bash
docker compose run --rm --no-deps -w /var/www/html --entrypoint composer php install
```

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
git commit -m "Initial commit"
```

### Push gagal

| Pesan | Perbaikan |
|---|---|
| `Authentication failed` atau diminta password | [Ganti remote ke SSH](github.md#supaya-dcp-tidak-meminta-password) |
| `Permission denied (publickey)` | Periksa dengan `ssh -T git@github.com`, lalu ulangi [langkah SSH](installation.md#8-hubungkan-ssh-ke-github) |
| `rejected` atau `fetch first` | Jalankan `git pull --rebase origin main`, lalu push lagi |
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

Hapus token dan password dari teks sebelum mengirimnya.
