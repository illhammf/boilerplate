# Catatan Setup Boilerplate
## ⚠️ Perhatian
Baca panduan ini dengan cermat sebelum menjalankan boilerplate. Ini versi ringkas; panduan lengkapnya ada di [README.md](README.md).

---

## 1. Crosscheck Requirement
Pastikan WSL sudah masuk sebagai root:
```bash
whoami
```

Output yang benar:
```sh
root
```

Install jq:
```sh
apt install jq -y
```

---

## 2. Setup GitHub Token
Buka halaman token GitHub:
```sh
https://github.com/settings/tokens
```
Langkah:

1. Masuk ke Personal Access Token
2. Pilih Tokens (classic)
3. Klik Generate new token
4. Isi note: initscript
5. Set expiration: sampai akhir semester (kalau kedaluwarsa, `start.sh` meminta yang baru)
6. Centang permission:
    - repo
    - delete_repo jika ingin memakai delete-repo.sh

### Buat file credential di dalam folder boilerplate:
```sh
nano .github-token
```

### Isi file .github-token dengan token GitHub.
Contoh:
```sh
PASTE_YOUR_TOKEN_HERE
```
Username tidak perlu diisi, script mengambilnya dari pemilik token.

---

## 3. Setup Windows PowerShell

***Jalankan PowerShell sebagai Administrator.***

Install Chocolatey:
```sh
Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

Install mkcert:
```sh
choco install mkcert
```
Install local certificate:
```sh
mkcert -install
```
Setelah selesai, **restart laptop**.

---

## 4. Jika Chocolatey Error

Jalankan PowerShell sebagai Administrator.

Hapus folder Chocolatey:
```sh
Set-ExecutionPolicy Bypass -Scope Process -Force;
[System.IO.Directory]::Delete("$env:ProgramData\chocolatey", $true)
```
Hapus path Chocolatey dari environment:
```sh
$envPath = [Environment]::GetEnvironmentVariable("Path", [EnvironmentVariableTarget]::Machine)
$newPath = ($envPath -split ";") -ne "C:\ProgramData\chocolatey\bin" -join ";"
[Environment]::SetEnvironmentVariable("Path", $newPath, [EnvironmentVariableTarget]::Machine)
```

---

## 5. Menjalankan Boilerplate

Masuk ke folder boilerplate:
```sh
cd ~/boilerplate
```
Jalankan script:
```sh
./start.sh nama-project
```
Contoh:
```sh
./start.sh pemweb
```

---

## 6. Setup Terakhir di WSL

Muat ulang ZSH supaya perintah singkat dikenali:
```sh
exec zsh
```

---

## 7. Daftar Alias

| Perintah | Fungsi |
|---|---|
| `dcu` / `dcd` | Menyalakan / mematikan proyek, data tetap ada |
| `dcinfo` | Alamat, akun admin, dan password database |
| `dcm Test` | Membuat model, migration, seeder, dan controller |
| `dcf Test` | Membuat halaman admin (setelah `dca migrate`) |
| `dcr Test` | Menghapus semua file milik model itu |
| `dca make:middleware Testing` | Menjalankan perintah artisan |
| `dci` | Mengosongkan database lalu mengisinya lagi (ada konfirmasi) |
| `dcp "pesan commit"` | Commit dan push otomatis |
| `dchelp` | Menampilkan semua perintah |

---

## 8. Untuk Pengguna MacOS

Jalankan:
```sh
./start_mac.sh nama-project
```

---

Update: 29 Desember 2026
