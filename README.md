<div align="center">

```text
   ██████╗   ██████╗  ██╗ ██╗     ███████╗ ██████╗    ██████╗  ██╗      █████╗  ████████╗ ███████╗
   ██╔══██╗ ██╔═══██╗ ██║ ██║     ██╔════╝ ██╔══██╗   ██╔══██╗ ██║     ██╔══██╗ ╚══██╔══╝ ██╔════╝
   ██████╔╝ ██║   ██║ ██║ ██║     █████╗   ██████╔╝   ██████╔╝ ██║     ███████║    ██║    █████╗  
   ██╔══██╗ ██║   ██║ ██║ ██║     ██╔══╝   ██╔══██╗   ██╔═══╝  ██║     ██╔══██║    ██║    ██╔══╝  
   ██████╔╝ ╚██████╔╝ ██║ ███████╗ ███████╗ ██║  ██║  ██║      ███████╗ ██║  ██║    ██║    ███████╗
   ╚═════╝   ╚═════╝  ╚═╝ ╚══════╝ ╚══════╝ ╚═╝  ╚═╝  ╚═╝      ╚══════╝ ╚═╝  ╚═╝    ╚═╝    ╚══════╝
```

# Laravel Boilerplate Pemrograman Web 2026

🇮🇩 **Bahasa Indonesia** &nbsp;|&nbsp; 🇬🇧 [Read this in English](README.en.md)

### Satu perintah → Laravel 12 + Filament + Docker + HTTPS + Repo GitHub. Siap ngoding. ⚡

![Laravel](https://img.shields.io/badge/Laravel-12-FF2D20?style=for-the-badge&logo=laravel&logoColor=white)
![PHP](https://img.shields.io/badge/PHP-8.3-777BB4?style=for-the-badge&logo=php&logoColor=white)
![Filament](https://img.shields.io/badge/Filament-3.3-F59E0B?style=for-the-badge)
![MariaDB](https://img.shields.io/badge/MariaDB-10.11-003545?style=for-the-badge&logo=mariadb&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![WSL](https://img.shields.io/badge/WSL2-Ubuntu-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![GitHub](https://img.shields.io/badge/GitHub-Auto_Repo-181717?style=for-the-badge&logo=github)

**[📚 Dokumentasi lengkap](https://illhammf.github.io/boilerplate/)** &nbsp;|&nbsp; **[🆕 Apa yang baru](CHANGELOG.md)**

</div>

---

## 📊 Repository Stats

> 🤖 Semua angka di bawah ini diperbarui **otomatis**, tidak perlu diedit manual.

> Views dan Clones dihitung total sejak bot pertama aktif (angka "unik" adalah jumlah unik per hari).

| Statistik | Nilai |
|---|---|
| 👀 Views | ![Views](https://img.shields.io/endpoint?style=flat-square&url=https://raw.githubusercontent.com/illhammf/boilerplate/stats/views.json) |
| 🙋 Unique Views | ![Unique Views](https://img.shields.io/endpoint?style=flat-square&url=https://raw.githubusercontent.com/illhammf/boilerplate/stats/unique_views.json) |
| 📦 Clones | ![Clones](https://img.shields.io/endpoint?style=flat-square&url=https://raw.githubusercontent.com/illhammf/boilerplate/stats/clones.json) |
| 👤 Unique Clones | ![Unique Clones](https://img.shields.io/endpoint?style=flat-square&url=https://raw.githubusercontent.com/illhammf/boilerplate/stats/unique_clones.json) |
| ⭐ Stars | ![Stars](https://img.shields.io/github/stars/illhammf/boilerplate?style=flat-square) |
| 🍴 Forks | ![Forks](https://img.shields.io/github/forks/illhammf/boilerplate?style=flat-square) |
| 🐞 Open Issues | ![Issues](https://img.shields.io/github/issues/illhammf/boilerplate?style=flat-square) |
| 🕒 Commit Terakhir | ![Last Commit](https://img.shields.io/github/last-commit/illhammf/boilerplate?style=flat-square) |
| 🔄 Stats Diperbarui | ![Updated](https://img.shields.io/endpoint?style=flat-square&url=https://raw.githubusercontent.com/illhammf/boilerplate/stats/updated.json) |

---

## 📖 Daftar Isi

1. [Tentang & Quick Start](#-tentang--quick-start)
2. [Fitur Unggulan](#-fitur-unggulan)
3. [Arsitektur & Tech Stack](#-arsitektur--tech-stack)
4. [Persiapan Awal (Sekali Saja)](#%EF%B8%8F-persiapan-awal-sekali-saja)
5. [Cara Pakai `start.sh`](#-cara-pakai-startsh)
6. [Di Balik Layar: Kenapa Dibuat Begini?](#-di-balik-layar-kenapa-dibuat-begini)
7. [Struktur Boilerplate & Hasil Proyek](#%EF%B8%8F-struktur-boilerplate--hasil-proyek)
8. [Shortcut Command](#-shortcut-command)
9. [Alur Membuat Fitur CRUD](#-alur-membuat-fitur-crud)
10. [Database, Email & Xdebug](#%EF%B8%8F-database-email--xdebug)
11. [Login Google](#-login-google)
12. [Troubleshooting](#-troubleshooting)
13. [FAQ](#-faq)
14. [Keamanan](#-keamanan)
15. [Pengguna macOS](#-pengguna-macos)

---

## 💡 Tentang & Quick Start

Boilerplate ini dibuat untuk praktikum Web Development berbasis Laravel. Idenya sederhana: **kamu tidak perlu lagi setup manual**. Satu perintah menyiapkan folder proyek, sertifikat HTTPS, kontainer Docker, dependensi, database, dan repository GitHub, lalu membuka VS Code. Kalau ada tahap yang gagal, kamu diberi tahu tahap mana dan cara melanjutkannya.

### ⚡ Quick Start (kalau persiapan awal sudah beres)

```bash
cd ~/boilerplate
./start.sh nama_proyek
```

Jawab satu pertanyaan (repo **private** atau **public**), klik **Yes** saat Windows meminta izin, lalu tunggu. Setelah selesai, buka `https://nama-proyek.test`. Halaman depannya memandu langkah berikutnya, dan mencentang sendiri langkah yang sudah kamu kerjakan. 🤩

> Belum pernah setup? Mulai dari [Persiapan Awal](#%EF%B8%8F-persiapan-awal-sekali-saja).
>
> Punya proyek yang dibuat **sebelum 29 Desember 2026**? Database proyek itu masih dikosongkan setiap dinyalakan. Baca [cara memperbaikinya](CHANGELOG.md#proyek-yang-sudah-telanjur-dibuat).

---

## ✨ Fitur Unggulan

| | Fitur | Penjelasan |
|---|---|---|
| 🚀 | **Satu pertanyaan saja** | Semua pemeriksaan dan pertanyaan ada di awal, jadi prosesnya bisa ditinggal |
| ⏯️ | **Bisa dilanjutkan** | Internet putus di tengah jalan? Jalankan perintah yang sama, tahap yang sudah selesai tidak diulang |
| 💾 | **Data tidak hilang** | Database hanya diisi saat masih kosong. Ada juga `dcbackup` dan `dcrestore` |
| 🧭 | **Halaman depan yang memandu** | Menampilkan langkah berikutnya, perintahnya, dan mana yang sudah selesai |
| 🐳 | **Docker siap pakai** | Nginx, PHP 8.3-FPM, MariaDB 10.11, antrean, penjadwal, dan kotak email |
| 🔒 | **HTTPS lokal otomatis** | Sertifikat dibuat `mkcert`, jadi `https://nama-proyek.test` tidak memunculkan peringatan |
| 🧰 | **Laravel 12 + Filament 3** | Panel admin di `/admin`, lengkap dengan role, izin, dan jejak aktivitas |
| 🔑 | **Login Google** | Sudah terpasang, aktif setelah dua kunci diisi |
| 📬 | **Mailpit** | Semua email percobaan masuk ke `localhost:8025`, tidak pernah terkirim ke orang sungguhan |
| 🛡️ | **Aman sejak awal** | Password acak di setiap proyek, port hanya untuk laptopmu, header keamanan, `dcaudit` |
| 🐙 | **Repo GitHub otomatis** | Token diperiksa di awal, repo dibuat, commit pertama, lalu push |
| ✅ | **Tes otomatis** | `dct` menjalankan 26 tes bawaan tanpa menyentuh datamu |

---

## 🧱 Arsitektur & Tech Stack

```text
 Browser (Windows)                                        Navicat / DBeaver
      │  https://nama-proyek.test                                │ 127.0.0.1:13306
      ▼                                                          ▼
 ┌──────────────────────────── Docker Compose ─────────────────────────────┐
 │  ┌─────────┐  fastcgi   ┌───────────┐       SQL        ┌─────────────┐  │
 │  │  nginx  │ ─────────▶ │    php    │ ───────────────▶ │     db      │  │
 │  │ 80, 443 │            │  Laravel  │                  │  MariaDB    │  │
 │  └─────────┘            └─────┬─────┘                  └──────▲──────┘  │
 │                               │ email                         │         │
 │  ┌─────────┐            ┌─────▼─────┐      ┌───────────┐      │         │
 │  │  queue  │            │  mailpit  │      │ scheduler │      │         │
 │  │ antrean │            │   8025    │      │  jadwal   │      │         │
 │  └────┬────┘            └───────────┘      └─────┬─────┘      │         │
 │       └──────────────────────────────────────────┴────────────┘         │
 └─────────────────────────────────────────────────────────────────────────┘
```

| Komponen | Detail |
|---|---|
| Framework | Laravel 12, PHP 8.3 (FPM) |
| Panel admin | Filament 3 dengan Shield (role dan izin) dan Logger (jejak aktivitas) |
| Database | MariaDB 10.11, dari laptop lewat port `13306` |
| Web server | Nginx + HTTPS (`mkcert`), unggahan sampai 20 MB |
| Antrean dan jadwal | Kontainer `queue` dan `scheduler`, menyala otomatis |
| Email percobaan | Mailpit di `http://localhost:8025` |
| Lingkungan | WSL2 (Ubuntu), Docker Compose v2, Visual Studio Code |
| Bahasa bawaan | `APP_LOCALE=id`, zona waktu `Asia/Jakarta` |

---

# 🛠️ Persiapan Awal (Sekali Saja)

> Bagian ini cukup dikerjakan **satu kali** per komputer. Baca pelan-pelan dan jangan terburu-buru. 🙏

### 🚫 Peringatan Wajib Baca

- ❌ Jangan pakai jaringan Esa Unggul (WiFi/LAN)
- 📶 Pastikan jaringan stabil dan tidak lag
- 💾 Siapkan kuota yang banyak karena akan download banyak hal
- 🛠️ Pastikan sudah memasang **Visual Studio Code**, **Docker Desktop**, dan **Navicat v17** dari Djambred
- ⚠️ **Satu proyek saja yang boleh aktif** karena port 80/443 dipakai bergantian. Kalau proyek lain masih menyala, `start.sh` memberi tahu namanya dan menawarkan untuk mematikannya.

### 🌐 Tools Perkuliahan

1. WSL
2. Docker (https://www.docker.com)
3. Navicat (https://shared.djncloud.my.id/tools_tempur/)
4. VSCode (https://code.visualstudio.com/download)
5. GitHub (https://github.com)
6. VPS (sewa 3 bulan)
7. Domain (sewa 1 tahun)
8. Cloudflared (https://www.cloudflare.com)

Nomor 6 sampai 8 baru dipakai saat website mau dibuka ke internet. Panduannya ada di [ptt/Readme.md](ptt/Readme.md).

---

### 1️⃣ Install WSL

1. Buka **Settings → System → Optional Features**
2. Klik **More Windows Features**
3. Centang **Virtual Machine Platform** dan **Windows Subsystem for Linux**
4. Restart komputer
5. Install **Ubuntu** dari Microsoft Store

### 2️⃣ Set WSL ke WSL2

Buka **PowerShell (Run as Administrator)**:

```sh
wsl --set-default-version 2
```

### 3️⃣ Konfigurasi WSL (WAJIB)

```sh
nano /etc/wsl.conf
```

Isi dengan (salin semua):

```ini
[network]
generateResolvConf=false
generateHosts=false
hostname=DemoHost

[boot]
systemd=true
command=service docker start

[user]
default=root

[automount]
enabled=true
root=/
options="metadata,uid=1003,gid=1003,umask=077,fmask=11,case=off"
mountFsTab=true

[interop]
enabled=true
appendWindowsPath=true
```

Referensi: https://learn.microsoft.com/en-us/windows/wsl/wsl-config#configure-global-options-with-wslconfig

Lalu restart WSL dari **PowerShell (bukan dari WSL!)**:

```sh
wsl --shutdown
```

<details>
<summary>🔎 <b>Kenapa konfigurasinya begini?</b></summary>

| Baris | Fungsinya |
|---|---|
| `default=root` | Proyek dibuat di `/root/perkuliahan/...` dan script berjalan sebagai root |
| `generateHosts=false` | File `/etc/hosts` tidak ditimpa tiap WSL restart, jadi domain `.test` tidak hilang |
| `root=/` | Drive Windows muncul sebagai `/c`, bukan `/mnt/c`. Script mendeteksi keduanya untuk mengedit hosts Windows |
| `interop` + `appendWindowsPath` | WSL bisa memanggil `powershell.exe` dan `code` milik Windows |

</details>

### 4️⃣ Install Dependencies

Buka WSL lagi, lalu jalankan:

```bash
apt update && apt upgrade -y
apt install git curl mkcert jq openssl -y
apt install python3 python3-pip default-jdk plantuml -y   # opsional, untuk tugas kuliah lain
mkcert -install
```

> `start.sh` memeriksa dulu: `git`, `docker`, `mkcert`, `curl`, dan `docker compose` (v2). Kalau ada yang kurang, script berhenti sebelum membuat apa pun dan memberi tahu apa yang hilang.

Supaya browser di **Windows** ikut percaya pada sertifikatnya, daftarkan sekali saja:

```bash
cp "$(mkcert -CAROOT)/rootCA.pem" /c/Users/Public/rootCA.crt
```

Lalu dari **PowerShell (Run as Administrator)**:

```powershell
certutil -addstore -f ROOT C:\Users\Public\rootCA.crt
```

Tutup semua jendela browser, lalu buka lagi. Yang disalin hanya `rootCA.pem`. **Jangan pernah** menyalin `rootCA-key.pem`.

### 5️⃣ Setup ZSH

Perintah singkat seperti `dcu` berjalan di Zsh, jadi pasang dulu:

```bash
apt install zsh -y
```

Sisanya opsional, biar ganteng 😎

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
git clone https://github.com/zsh-users/zsh-autosuggestions $ZSH_CUSTOM/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting $ZSH_CUSTOM/plugins/zsh-syntax-highlighting
nano ~/.zshrc
```

Ubah `plugins=(git)` menjadi:

```sh
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)
```

```sh
source ~/.zshrc
```

### 6️⃣ Identitas Git (jangan dilewat!)

Commit awal butuh nama dan email. Tanpa ini, commit gagal dan push tidak jalan.

```bash
git config --global user.name "Nama Kamu"
git config --global user.email "emailkamu@gmail.com"
```

### 7️⃣ Setup GitHub SSH

```bash
ssh-keygen -t ed25519 -C "emailkamu@gmail.com"
cat ~/.ssh/id_ed25519.pub
```

Login GitHub → **Settings → SSH and GPG Keys → New SSH Key** → tempel hasilnya. Lalu tes:

```sh
ssh -T git@github.com
```

Kalau muncul `Hi (username kamu)!`, berarti berhasil ✅

### 8️⃣ Clone Boilerplate

```bash
cd ~
git clone https://github.com/illhammf/boilerplate.git
cd boilerplate
```

### 9️⃣ Setup GitHub Token

Buka https://github.com/settings/tokens → **Generate new token (classic)**:

- Nama: `INITSCRIPT`
- Expiration: pilih **90 hari** atau sampai akhir semester. Kalau kedaluwarsa, `start.sh` meminta yang baru
- Scope: `repo` (**wajib**), dan `delete_repo` hanya kalau mau memakai `delete-repo.sh`

Simpan ke file di dalam folder `~/boilerplate`:

```sh
nano .github-token     # isi: token kamu
```

> 💡 Cukup sekali. Username diambil sendiri dari pemilik token, dan filenya diatur supaya hanya bisa dibaca olehmu.
> 🚨 **Token setara dengan password.** File ini sudah ada di `.gitignore`, jangan dikirim ke siapa pun.

---

# 🚀 Cara Pakai `start.sh`

```bash
cd ~/boilerplate
./start.sh nama_proyek
```

### Aturan nama proyek

Nama otomatis dirapikan: huruf kecil, spasi dan `_` menjadi `-`, karakter lain dibuang.

| Kamu ketik | Menjadi | Domain |
|---|---|---|
| `Desa_Bojong` | `desa-bojong` | `https://desa-bojong.test` |
| `Toko Online 2` | `toko-online-2` | `https://toko-online-2.test` |

Folder tujuannya `~/perkuliahan/<nama>`. Proyek yang sudah jadi tidak pernah ditimpa.

### 💬 Yang akan muncul

| Muncul | Yang perlu dilakukan |
|---|---|
| `Repo GitHub mau dibuat seperti apa?` | `1` private (bawaan, cukup Enter), `2` public, atau `3` simpan di laptop saja |
| **Jendela izin Windows** | Klik **Yes**. Ini izin menambahkan domain ke `C:\Windows\System32\drivers\etc\hosts`. Kadang muncul di belakang jendela lain |

Hanya itu. Token GitHub ditanyakan kalau belum tersimpan atau sudah kedaluwarsa. Kalau proyek lain masih menyala, kamu ditanya dulu sebelum proyek itu dimatikan.

### ⚙️ Opsi

| Opsi | Fungsi |
|---|---|
| `--private` / `--public` | Langsung buat repo tanpa bertanya |
| `--tanpa-github` | Simpan di laptop saja |
| `-y`, `--yes` | Jangan bertanya apa pun (repo private) |
| `--tanpa-docker` | Buat file proyeknya saja |
| `--tanpa-hosts` | Jangan ubah file hosts |
| `--tanpa-editor` | Jangan buka VS Code di akhir |
| `--help` | Tampilkan bantuan |

Contoh sekali jalan: `./start.sh toko_online --public`

### 🗺️ Enam tahap

```text
./start.sh nama_proyek
   │
   ├─ 1. 🔍 Memeriksa laptop     alat, port, pilihan repo, token GitHub  ← semua pertanyaan di sini
   ├─ 2. 📁 Membuat file proyek  template, password acak, sertifikat HTTPS, perintah singkat
   ├─ 3. 🌐 Mendaftarkan domain  hosts WSL dan Windows                   ← jendela izin Windows
   ├─ 4. 🐳 Menyalakan aplikasi  build → composer → kontainer → tunggu web menjawab
   ├─ 5. 🐙 Menyimpan ke GitHub  buat repo → README → commit → push
   └─ 6. 🏁 Selesai              buka VS Code, tampilkan alamat dan akun admin
```

> ⏳ Proyek pertama butuh **5 sampai 20 menit** karena image harus dibangun. Proyek berikutnya sekitar **2 sampai 3 menit**.

### ⏯️ Berhenti di tengah jalan?

Internet putus, laptop mati, atau `Ctrl+C`? Jalankan perintah yang sama. Tahap yang sudah selesai tidak diulang, dan password-nya tetap.

### ✅ Setelah selesai

| Alamat | Isi |
|---|---|
| `https://nama-proyek.test` | Website. Halaman depannya memandu langkah berikutnya |
| `https://nama-proyek.test/admin` | Panel admin |
| `http://localhost:8025` | Email yang dikirim aplikasi |

Email admin `admin@admin.com`, dan password-nya **acak di setiap proyek**. Tampil di ringkasan akhir, dan bisa dilihat lagi dengan `dcinfo`.

### 🩺 Arti status

| Badge | Arti | Tindakan |
|---|---|---|
| ✅ Berhasil | Tahap selesai | Tidak ada |
| ⏳ Masih berproses | Kontainer menyala, web belum menjawab | Lihat log dengan `dcl` |
| ❌ Gagal | Tahap gagal, file proyek tetap ada | Baca pesannya, lalu ulangi perintah yang sama |
| ✍️ Perlu manual | Hosts Windows belum berubah | Tambahkan `127.0.0.1 nama-proyek.test` ke hosts Windows |
| ➖ Dilewati | Sesuai pilihanmu | Tidak ada |

### 🔄 Membuka dan berpindah proyek

```sh
cd ~/perkuliahan/nama-proyek && dcd    # matikan yang aktif
cd ~/perkuliahan/proyek-lain && dcu    # nyalakan yang lain
code .                                 # buka di VS Code (pasang extension WSL)
```

---

# 🧠 Di Balik Layar: Kenapa Dibuat Begini?

Beberapa keputusan lahir dari error yang benar-benar terjadi saat dipakai.

| Keputusan | Masalah yang dipecahkan |
|---|---|
| **Semua pemeriksaan dan pertanyaan di awal** | Token salah atau port bentrok ketahuan dalam hitungan detik, bukan setelah menunggu build 10 menit |
| **Database hanya diisi saat kosong** | Dulu isinya dikosongkan setiap `dcu`. Sekarang data tetap ada sampai kamu sendiri menjalankan `dci` |
| **`composer install` sebelum kontainer PHP menyala** | Dulu kalau terpotong, `vendor/` tertinggal setengah jadi dan muncul **502 Bad Gateway** |
| **Composer diulang 3 kali, unduhannya disimpan** | Internet WSL sering lambat. Proyek berikutnya tidak perlu mengunduh ulang |
| **Menunggu `/admin/login` benar-benar menjawab** | Kontainer yang menyala belum tentu aplikasinya siap |
| **DNS cadangan lewat `1.1.1.1`** | GitHub tetap terjangkau saat DNS WSL macet |
| **Token tidak pernah jadi argumen perintah** | Argumen bisa dibaca program lain lewat `ps`. Token juga tidak ditulis ke `.git/config` |
| **Repo yang sudah ada tidak ditimpa** | Kalau nama repo sudah dipakai, script berhenti di tahap itu. Isi repo lama aman |
| **Nginx hanya melihat folder `public`** | `src/.env` dan kode tidak terjangkau dari browser, bahkan kalau konfigurasinya salah |
| **Tes mengabaikan konfigurasi yang di-cache** | Tanpa ini, menjalankan tes setelah `project:cache` akan mengosongkan database asli |
| **Repo bernama `<proyek>-<tahun>`** | Contoh: `desa-bojong-2026`, supaya proyek tiap tahun tidak bentrok |

---

# 🗂️ Struktur Boilerplate & Hasil Proyek

### Isi folder boilerplate

```text
~/boilerplate/
├── start.sh                 # pembuat proyek
├── start_mac.sh             # untuk macOS: pasang alat, lalu jalankan start.sh
├── lib/                     # isi start.sh, dipecah per urusan
├── shell/aliases.zsh        # perintah singkat dcu, dca, dcp, ...
├── tests/run.sh             # tes untuk start.sh
├── delete-repo.sh           # hapus repo GitHub berdasarkan awalan nama
├── docker-cleanup.sh        # ⚠️ hapus SEMUA isi Docker di laptop
├── docs/                    # sumber situs dokumentasi
├── ptt/                     # panduan hosting: Cloudflare, NPM, DNS Checker
├── .github-token            # token GitHub ← JANGAN di-commit
└── template/                # bahan dasar tiap proyek
    ├── docker-compose.yml   # disalin apa adanya
    ├── env.template         # menjadi .env proyek
    ├── db/  nginx/  php/    # konfigurasi server
    └── src/                 # Laravel + Filament
```

Perintah singkat dimuat langsung dari `shell/aliases.zsh`. Setelah `git pull`, perintahnya ikut terbaru.

### Hasil proyek yang dibuat

```text
~/perkuliahan/nama-proyek/
├── src/                     # aplikasi Laravel, tempatmu bekerja
├── php/  nginx/  db/        # konfigurasi server
│   ├── nginx/ssl/           # sertifikat (tidak di-commit)
│   └── db/data/             # isi database (tidak di-commit)
├── cadangan/                # hasil dcbackup (tidak di-commit)
├── .env                     # password dan port (tidak di-commit)
├── .env.example             # contoh .env tanpa password (di-commit)
├── docker-compose.yml
└── README.md                # dibuat otomatis, termasuk panduan untuk teman satu tim
```

> `src/.env` milik Laravel dibuat otomatis saat pertama kali menyala, dan sesudahnya tidak pernah ditimpa.

---

# ⚡ Shortcut Command

Terpasang otomatis di Zsh. Belum dikenali? Jalankan `exec zsh`. Semua perintah dijalankan dari dalam folder proyek.

| Perintah | Fungsi |
|---|---|
| `dcu` / `dcd` | Nyalakan / matikan proyek. Data tetap ada |
| `dcinfo` | Alamat, akun admin, password database, dan status kontainer |
| `dcl` | Ikuti log PHP. Service lain: `dcl nginx`, `dcl queue` |
| `dca <perintah>` | `php artisan` di dalam kontainer, contoh: `dca migrate` |
| `dcm <Model>` | Buat model, migration, seeder, dan controller |
| `dcf <Model>` | Buat halaman admin dari kolom tabel (setelah `dca migrate`) |
| `dcr <Model>` | Hapus semua file milik satu model. Daftarnya ditampilkan dulu |
| `dct` | Jalankan tes, tanpa menyentuh datamu |
| `dcbackup` | Simpan database ke `cadangan/` |
| `dcrestore <file>` | Kembalikan database dari cadangan |
| `dcaudit` | Cari paket yang punya celah keamanan |
| `dci` | ⚠️ **Kosongkan** database lalu isi ulang dari seeder (ada konfirmasi) |
| `dcp "pesan"` | Commit, pull, lalu push. Menolak file rahasia |
| `dchelp` | Tampilkan daftar ini di terminal |

Penjelasan lengkap tiap perintah ada di [halaman perintah singkat](https://illhammf.github.io/boilerplate/commands/).

---

# 🔁 Alur Membuat Fitur CRUD

```text
dcm Produk              →  buat model + migration + seeder + controller
(isi kolom di src/database/migrations/..._create_produks_table.php)
(daftarkan kolomnya di $fillable, src/app/Models/Produk.php)
dca migrate             →  buat tabel di database
dcf Produk              →  buat halaman admin dari kolom tabel
dca project:update      →  buat izin untuk halaman baru
dcp "fitur produk"      →  simpan ke GitHub
```

Langkah yang sama, beserta tanda selesainya, ada di halaman depan proyekmu. Versi lengkap dengan contoh kode ada di [tutorial CRUD](https://illhammf.github.io/boilerplate/tutorial-crud/).

Tips:
- Nama tabel tidak mengikuti aturan jamak bahasa Inggris? Tulis di model: `protected $table = 'nama_tabel';`
- Batasi unggahan: `->maxSize(5120)` untuk 5 MB.
- Dokumen pribadi (KTP, KK, dan sejenisnya) simpan di disk **privat**, bukan `public`.
- Salah buat? `dca migrate:rollback`, lalu `dcr Produk`.

---

# 🗄️ Database, Email & Xdebug

### Koneksi Navicat / DBeaver

| Kolom | Isi |
|---|---|
| Host | `127.0.0.1` |
| Port | `13306` |
| User | `laravel` |
| Password | lihat dengan `dcinfo` (acak di setiap proyek) |
| Database | nama proyek, contoh: `desa-bojong` |

### Kapan database berubah?

| Kejadian | Isi database |
|---|---|
| `dcd` lalu `dcu`, atau laptop restart | Tetap |
| `dca migrate` | Tetap, tabel baru ditambahkan |
| `dct` | Tetap, tes memakai database terpisah |
| `dci` | **Dikosongkan**, setelah kamu mengonfirmasi |

### Email percobaan

Semua email dari aplikasi berhenti di `http://localhost:8025`, jadi aman untuk mencoba fitur lupa password atau notifikasi.

### Mengaktifkan Xdebug

Ubah `XDEBUG=true` di `.env` (di root proyek, bukan `src/.env`), lalu jalankan `dcu`.

---

# 🔑 Login Google

Tombol **Masuk dengan Google** sudah ada, dan muncul setelah dua kunci diisi.

1. Buka [Google Cloud Console](https://console.cloud.google.com/apis/credentials), lalu buat **OAuth client ID** jenis **Web application**.
2. Isi **Authorized redirect URIs** dengan `https://localhost/auth/google/callback`.
3. Salin kuncinya ke `src/.env`:

    ```env
    GOOGLE_CLIENT_ID=...
    GOOGLE_CLIENT_SECRET=...
    ```

4. Buka **`https://localhost/admin/login`**, bukan alamat `.test`. Google menolak domain `.test`.

Akun baru dari Google mendapat role `user` dan belum bisa membuka panel sampai kamu memberinya izin di menu **Peran**.

---

# 🩺 Troubleshooting

Mulai dari sini, di folder proyek:

```bash
dcinfo     # kontainer mana yang tidak menyala?
dcl        # apa kata log PHP?
```

<details>
<summary>❌ <b>502 Bad Gateway</b></summary>

PHP belum siap. Jalankan `dcl`, lalu tunggu sampai muncul `Ready to serve!`. Kalau log menyebut `autoload.php`, folder `vendor/` tidak lengkap:

```bash
rm -rf src/vendor
docker compose run --rm --no-deps --entrypoint composer php install
dcu
```

</details>

<details>
<summary>❌ <b><code>port is already allocated</code></b></summary>

Proyek lain masih menyala. Hanya satu proyek yang boleh aktif.

```bash
docker ps --format "table {{.Names}}\t{{.Ports}}"     # cari pemakainya
cd ~/perkuliahan/proyek-lain && dcd
cd ~/perkuliahan/nama-proyek && dcu
```

Tidak ada kontainer yang memakainya? Tutup XAMPP, Laragon, atau IIS di Windows.

</details>

<details>
<summary>❌ <b>Composer gagal 3 kali</b></summary>

Biasanya DNS atau internet WSL lambat. Cek koneksi, lalu ulangi perintah `start.sh` yang sama. Prosesnya dilanjutkan dari tahap ini.

```bash
curl -I https://repo.packagist.org
```

</details>

<details>
<summary>❌ <b>Panel admin menampilkan 403</b></summary>

Akunmu belum punya izin apa pun. Masuk sebagai admin, buka menu **Peran**, lalu beri izin ke role akun itu. Menu fitur baru tidak muncul? Jalankan `dca project:update`.

</details>

<details>
<summary>❌ <b>Token GitHub ditolak (401) atau tanpa scope <code>repo</code></b></summary>

Buat ulang token classic dengan scope `repo`, lalu perbarui:

```bash
nano ~/boilerplate/.github-token
```

Atau jalankan `start.sh` lagi. Token baru akan diminta langsung di terminal (maksimal 3 kali).

</details>

<details>
<summary>❌ <b>Tidak ada koneksi ke api.github.com / <code>Resolving timed out</code></b></summary>

Itu masalah koneksi atau DNS, bukan token. Script otomatis mencoba DNS cadangan. Kalau tetap gagal, perbaiki internetnya, lalu ulangi perintah yang sama.

</details>

<details>
<summary>❌ <b>Commit awal gagal</b></summary>

Identitas Git belum diset. Isi, lalu ulangi perintah `start.sh` yang sama:

```bash
git config --global user.name "Nama Kamu"
git config --global user.email "emailkamu@gmail.com"
```

</details>

<details>
<summary>❌ <b><code>git push</code> gagal</b></summary>

Ulangi perintah `start.sh` yang sama. Kalau tertulis repo dengan nama itu sudah ada, hapus atau ganti nama repo lama di GitHub, atau pakai nama proyek lain.

`dcp` meminta username dan password? Hubungkan SSH (langkah 7), lalu:

```bash
git remote set-url origin git@github.com:USERNAME/nama-proyek-2026.git
```

</details>

<details>
<summary>❌ <b><code>dcp</code> gagal saat pull/rebase (conflict)</b></summary>

Kamu dan temanmu mengubah baris yang sama.

1. Buka file yang konflik, lalu cari baris `<<<<<<<`, `=======`, dan `>>>>>>>`.
2. Sisakan isi yang benar, lalu hapus ketiga tanda tadi.
3. Lanjutkan:

```bash
git add .
git rebase --continue
git push
```

Mau batal? `git rebase --abort`.

</details>

<details>
<summary>✍️ <b>Hosts Windows "Perlu manual"</b></summary>

UAC ditolak atau PowerShell tidak terdeteksi. Buka **Notepad sebagai Administrator**, buka `C:\Windows\System32\drivers\etc\hosts`, lalu tambahkan:

```text
127.0.0.1 nama-proyek.test
```

</details>

<details>
<summary>❌ <b>Browser menganggap situs tidak aman</b></summary>

Windows belum mengenal sertifikat dari WSL. Ulangi bagian `certutil` di [langkah 4](#4%EF%B8%8F%E2%83%A3-install-dependencies), lalu tutup semua jendela browser. Firefox memakai daftar sertifikat sendiri, jadi coba dulu dengan Chrome atau Edge.

</details>

<details>
<summary>❌ <b>Docker tidak jalan / build lama</b></summary>

Pastikan **Docker Desktop aktif**. Build pertama normalnya 5–20 menit, tunggu saja.

</details>

<details>
<summary>❌ <b>Perintah <code>code</code> tidak ditemukan</b></summary>

Proyek tetap dibuat, hanya VS Code yang tidak terbuka otomatis. Untuk memperbaikinya, jalankan:

```sh
ls / | grep -E '^c$|^d$'
```

Kalau muncul `c`:

```sh
ls "/c/Program Files" | grep -i "code\|vs"
find "/c/Program Files" -maxdepth 3 \( -iname "code" -o -iname "code.cmd" -o -iname "Code.exe" \) 2>/dev/null
```

Kalau `cmd.exe` tidak terbaca dari PATH, panggil langsung:

```sh
"/c/Windows/System32/cmd.exe" /c "where code"
ls "/c/Windows/System32/cmd.exe"
```

Kalau file itu ada, berarti interop Windows ada dan hanya PATH-nya yang belum terbaca.

Kalau `find` menemukan, misalnya:

```text
/c/Program Files/VSCode-win32-x64-1.112.0/bin/code
```
atau
```text
/c/Program Files/Microsoft VS Code/bin/code
```

maka isi `~/.zshrc` harus memakai **`/c/...`, bukan `/mnt/c/...`** (karena `root=/` di `wsl.conf`):

```sh
export PATH="$PATH:/c/Program Files/VSCode-win32-x64-1.112.0/bin"
```

Lalu:

```sh
source ~/.zshrc
hash -r
which code
code .
```

</details>

---

# ❓ FAQ

**Boleh membuat banyak proyek?**
Boleh, tapi hanya satu yang bisa menyala dalam satu waktu. Pindah dengan `dcd` lalu `dcu`.

**Apakah aman menjalankan `start.sh` lagi dengan nama yang sama?**
Aman. Proyek yang sudah jadi ditolak, proyek yang belum tuntas dilanjutkan.

**Lupa password admin?**
Password awalnya ada di `dcinfo`. Sudah pernah diganti di panel dan lupa? Klik **Lupa kata sandi** di halaman login, lalu buka emailnya di `http://localhost:8025`.

**Bagaimana kalau teman satu tim mau menjalankan proyekku?**
README di setiap proyek berisi langkah lengkapnya. Password di laptop temanmu berbeda dari punyamu, dan itu memang disengaja.

**Memperbarui boilerplate mengubah proyek lama?**
Hanya perintah singkatnya (`dcu`, `dcp`, dan lainnya). Isi proyek lama tidak disentuh.

**Bisa langsung dipasang di server?**
Jangan langsung. Ini konfigurasi untuk laptop. Ikuti [panduan memasang website ke internet](ptt/Readme.md): ada cara sementara untuk demo, dan cara VPS dengan Cloudflare dan Nginx Proxy Manager.

**Kenapa angka di Repository Stats berubah sendiri?**
Dikumpulkan otomatis oleh GitHub Actions.

---

# 🔐 Keamanan

Yang sudah diurus otomatis:

- Password database dan admin **acak** di setiap proyek, tersimpan di `.env` yang hanya bisa dibaca olehmu.
- Website, database, dan Mailpit hanya bisa dibuka **dari laptopmu**, bukan dari WiFi yang sama.
- `.env`, token, sertifikat, dan cadangan database ditolak saat commit, baik oleh `start.sh` maupun `dcp`.
- File unggahan tidak pernah dijalankan sebagai PHP. File HTML dan SVG diunduh, bukan ditampilkan.
- Hanya akun yang punya izin yang bisa membuka panel, dan hanya `super_admin` yang bisa mengangkat `super_admin` lain.

Yang tetap tugasmu:

- Jangan bagikan token GitHub. Kalau bocor, hapus di GitHub dan buat yang baru.
- Pilih **private** kalau proyek berisi data orang lain.
- Jalankan `dcaudit` sebulan sekali. Ada celah? `docker compose exec php composer update`, lalu `dct`.
- Jangan memberi izin mengelola **Peran** ke sembarang akun.

---

# 🍎 Pengguna macOS

```sh
./start_mac.sh nama_proyek
```

Script ini memasang alat yang belum ada (Homebrew, Docker Desktop, mkcert) setelah bertanya, lalu menjalankan `start.sh` yang sama. Semua opsi dan perintah singkat juga sama.

> Versi ini sudah lolos uji di bash 3.2, versi bawaan macOS, tetapi **belum dicoba di Mac sungguhan**. Kalau ada masalah, [buka issue](https://github.com/illhammf/boilerplate/issues).

---

<div align="center">

### 🥳 Sampai sini berarti setup-mu sudah selesai!

**Tinggal ngoding, gasss!** 💻🔥

> "Konsistensi Mengalahkan Bakat Saat Bakat Tidak Muncul."

Dibuat dengan ❤️ oleh **Ilham** · Pemrograman Web 2026

</div>
