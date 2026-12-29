# Arsitektur

Halaman ini menjelaskan bagaimana bagian-bagiannya bekerja sama, dan mengapa dibuat seperti ini.

## Perjalanan satu permintaan

```mermaid
flowchart LR
  B["Browser"] -->|"HTTPS"| N["nginx"]
  N -->|"FastCGI"| P["php<br>Laravel dan Filament"]
  P -->|"db:3306"| D[("db<br>MariaDB 10.11")]
  P -->|"email"| M["mailpit<br>localhost:8025"]
  Q["queue"] --> D
  S["scheduler"] --> D
  T["Navicat"] -->|"127.0.0.1:13306"| D
```

1. Browser membuka `https://nama-proyek.test`. File hosts mengarahkan domain itu ke `127.0.0.1`.
2. Nginx menerima koneksi HTTPS. Permintaan lewat HTTP dialihkan ke HTTPS.
3. CSS, gambar, dan file statis lain langsung dikirim Nginx dari `src/public`.
4. Permintaan lain diteruskan ke PHP-FPM, yang menjalankan Laravel.
5. Laravel membaca atau menyimpan data di MariaDB, lalu mengirim halaman kembali.

Bayangkan sebuah restoran. Nginx adalah pelayan yang menerima pesanan, PHP adalah dapur, dan MariaDB adalah gudang bahan. Tamu tidak pernah masuk ke dapur, dan hanya dapur yang mengambil isi gudang. `queue` dan `scheduler` adalah staf belakang: yang satu mengerjakan tugas yang boleh ditunda, yang lain mengerjakan tugas sesuai jam.

## Saat kontainer PHP menyala

`docker-entrypoint.sh` berjalan setiap kali kontainer PHP mulai, bukan hanya pertama kali.

```mermaid
flowchart TD
  A["Buat src/.env kalau belum ada"] --> B["Pasang vendor/ dan isi APP_KEY kalau belum ada"]
  B --> C["Tunggu database siap"]
  C --> D["Jalankan migration baru"]
  D --> E{"Database masih kosong?"}
  E -->|"Ya"| F["Isi izin dan akun admin"]
  E -->|"Tidak"| G["Data dibiarkan"]
  F --> H["Ready to serve!"]
  G --> H
```

Tidak ada langkah yang menghapus data. Kalau migration gagal, PHP tetap menyala supaya pesan error-nya terlihat di browser.

## Alasan di balik start.sh

| Keputusan | Masalah yang dicegah |
|---|---|
| Semua pemeriksaan dan pertanyaan di awal | Token salah atau port bentrok diketahui dalam hitungan detik, bukan setelah build selesai |
| Kemajuan dicatat di `.setup-state` | Proses yang terputus bisa dilanjutkan. File ini dihapus setelah semuanya selesai |
| Composer dijalankan sebelum kontainer PHP menyala | Kalau terpotong, `vendor/` tertinggal setengah jadi dan web menampilkan 502 Bad Gateway |
| Composer diulang sampai 3 kali, unduhannya disimpan | Koneksi atau DNS di WSL sering lambat |
| Menunggu `/admin/login` menjawab 200 | Kontainer yang menyala belum tentu aplikasinya siap |
| Pemeriksaan web langsung ke `127.0.0.1` | Hasilnya tetap benar walaupun file hosts belum diubah |
| DNS cadangan lewat `1.1.1.1` | GitHub tetap terjangkau saat DNS WSL macet |
| Token tidak pernah menjadi argumen perintah | Argumen bisa dibaca program lain lewat `ps` |
| Repo yang sudah ada tidak di-push | Isi repo lama tidak tercampur |
| Nginx hanya melihat `src/public` dan file unggahan | `src/.env` tidak terjangkau dari browser, bahkan kalau konfigurasinya salah |
| Port terikat ke `127.0.0.1` | Orang di WiFi yang sama tidak bisa membuka database atau panel |
| Gagal di satu tahap tidak membatalkan semuanya | Proyek lokal tetap bisa dipakai saat GitHub bermasalah |

## Isi folder boilerplate

```text
~/boilerplate/
├── start.sh              Pembuat proyek
├── start_mac.sh          Memasang alat di macOS, lalu menjalankan start.sh
├── lib/                  Isi start.sh, dipecah per urusan
├── shell/aliases.zsh     Perintah singkat dcu, dca, dcp, dan lainnya
├── tests/run.sh          Tes untuk start.sh
├── delete-repo.sh        Menghapus repo GitHub berdasarkan awalan nama
├── docker-cleanup.sh     Membersihkan seluruh isi Docker
├── mkdocs.yml, docs/     Situs dokumentasi ini
├── ptt/                  Panduan hosting, cloudflared, dan alat pemindai ptt
└── template/             Bahan dasar setiap proyek
    ├── docker-compose.yml    Disalin apa adanya
    ├── env.template          Menjadi .env dan .env.example
    ├── db/my.cnf
    ├── nginx/
    ├── php/
    └── src/              Aplikasi Laravel dan Filament
```

Mau mengubah sesuatu untuk semua proyek berikutnya? Ubah di `template/`, lalu jalankan `./tests/run.sh`.

## Isi folder proyek

```text
~/perkuliahan/nama-proyek/
├── db/
│   ├── conf.d/           Konfigurasi MariaDB
│   └── data/             Data MariaDB, tidak di-commit
├── nginx/
│   ├── default.conf      Pengaturan domain
│   └── ssl/              Sertifikat, tidak di-commit
├── php/                  Dockerfile dan entrypoint
├── src/                  Aplikasi Laravel, tempatmu bekerja
├── cadangan/             Hasil dcbackup, tidak di-commit
├── .env                  Password dan port, tidak di-commit
├── .env.example          Contoh .env tanpa password
├── docker-compose.yml
└── README.md             Dibuat otomatis
```

Proyek yang sudah jadi tidak terhubung lagi dengan boilerplate. Perubahan di `template/` hanya berlaku untuk proyek yang dibuat setelahnya. Pengecualiannya adalah perintah singkat, yang selalu dimuat dari `shell/aliases.zsh`.
