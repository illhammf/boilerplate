# Arsitektur

Halaman ini menjelaskan bagaimana bagian-bagiannya bekerja sama, dan mengapa dibuat seperti ini.

## Perjalanan satu permintaan

```mermaid
flowchart LR
  B["Browser"] -->|"HTTPS"| N["Nginx"]
  N -->|"FastCGI"| P["PHP-FPM 8.3<br>Laravel dan Filament"]
  P -->|"db:3306"| D[("MariaDB 10.11")]
  T["Navicat"] -->|"13306"| D
```

1. Browser membuka `https://nama-proyek.test`. File hosts mengarahkan domain itu ke `127.0.0.1`.
2. Nginx menerima koneksi HTTPS. Permintaan lewat HTTP dialihkan ke HTTPS.
3. CSS, gambar, dan file statis lain langsung dikirim Nginx dari `src/public`.
4. Permintaan lain diteruskan ke PHP-FPM, yang menjalankan Laravel.
5. Laravel membaca atau menyimpan data di MariaDB, lalu mengirim halaman kembali.

Bayangkan sebuah restoran. Nginx adalah pelayan yang menerima pesanan, PHP adalah dapur, dan MariaDB adalah gudang bahan. Tamu tidak pernah masuk ke dapur, dan hanya dapur yang mengambil isi gudang.

## Saat kontainer PHP menyala

`docker-entrypoint.sh` berjalan setiap kali kontainer PHP mulai, bukan hanya pertama kali.

```mermaid
flowchart TD
  A["Buat src/.env kalau belum ada"] --> B["Tunggu database siap"]
  B --> C["Pasang vendor/ dan isi APP_KEY kalau belum ada"]
  C --> D["Jalankan migrate"]
  D --> E["Jalankan project:init, database dikosongkan"]
  E --> F["Siapkan storage, cron, dan Xdebug"]
  F --> G["Ready to serve!"]
  style E stroke:#e95420,stroke-width:5px
```

Kotak bergaris tebal adalah penyebab data hilang setelah proyek dinyalakan ulang. Cara menghindarinya ada di [mempertahankan data](database.md#mempertahankan-data).

## Alasan di balik start.sh

| Keputusan | Masalah yang dicegah |
|---|---|
| Composer dijalankan sebelum kontainer PHP menyala | Kalau terpotong di entrypoint, `vendor/` tertinggal setengah jadi dan web menampilkan 502 Bad Gateway |
| Composer diulang sampai 3 kali | Koneksi atau DNS di WSL sering lambat |
| Menunggu `/admin/login` merespons dan `APP_KEY` terisi | Kontainer yang menyala belum tentu aplikasinya siap |
| Pemeriksaan web langsung ke `127.0.0.1` | Hasilnya tetap benar walaupun file hosts belum diubah |
| Token diperiksa sebelum membuat repo | Token salah atau tanpa scope `repo` diketahui sejak awal |
| DNS cadangan lewat `1.1.1.1` | GitHub tetap terjangkau saat DNS WSL macet |
| Push dicoba lewat dua jalur | Kalau push biasa gagal, token dipakai sementara tanpa disimpan di konfigurasi Git |
| Gagal di satu tahap tidak membatalkan semuanya | Proyek lokal tetap bisa dipakai saat GitHub bermasalah |

## Isi folder boilerplate

```text
~/boilerplate/
├── start.sh              Pembuat proyek untuk WSL
├── start_mac.sh          Pembuat proyek untuk macOS
├── delete-repo.sh        Menghapus repo GitHub berdasarkan awalan nama
├── docker-cleanup.sh     Membersihkan seluruh isi Docker
├── mkdocs.yml, docs/     Situs dokumentasi ini
├── ptt/                  Alat tambahan, termasuk pemasang cloudflared
└── template/             Bahan dasar setiap proyek
    ├── db/my.cnf
    ├── nginx/
    ├── php/
    └── src/              Aplikasi Laravel dan Filament
```

`docker-compose.yml` proyek ditulis langsung oleh `start.sh`. File `template/docker-compose.yml` tidak dipakai, jadi mengubahnya tidak berpengaruh ke proyek baru.

## Isi folder proyek

```text
/root/perkuliahan/nama-proyek/
├── db/
│   ├── conf.d/           Konfigurasi MariaDB
│   └── data/             Data MariaDB, tidak di-commit
├── nginx/
│   ├── default.conf      Pengaturan domain
│   └── ssl/              Sertifikat, tidak di-commit
├── php/                  Dockerfile dan entrypoint
├── src/                  Aplikasi Laravel, tempatmu bekerja
├── .env                  Untuk Docker Compose, tidak di-commit
├── .env.example          Contoh .env untuk anggota tim
├── docker-compose.yml
└── README.md             Dibuat otomatis
```

Proyek yang sudah jadi tidak terhubung lagi dengan boilerplate. Perubahan di `template/` hanya berlaku untuk proyek yang dibuat setelahnya.
