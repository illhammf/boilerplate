# Tanya jawab

## Proyek

??? question "Boleh membuat lebih dari satu proyek?"
    Boleh. Hanya satu yang bisa menyala dalam satu waktu, karena semuanya memakai port yang sama. Pindah dengan `dcd`, lalu `dcu` di folder tujuan.

??? question "Apakah start.sh aman dijalankan lagi?"
    Aman. Proyek yang sudah jadi tidak ditimpa, dan proyek yang belum tuntas dilanjutkan dari tahap terakhir.

??? question "Bagaimana menghapus proyek?"
    Matikan dulu, lalu hapus foldernya. Pastikan kodenya sudah di-push, karena langkah ini tidak bisa dibatalkan.

    ```bash
    cd ~/perkuliahan/nama-proyek
    dcd
    cd ..
    rm -rf nama-proyek
    ```

    Repo di GitHub tidak ikut terhapus.

??? question "Saya memakai --tanpa-docker. Bagaimana menyalakannya?"
    Jalankan `./start.sh nama-proyek` sekali lagi tanpa opsi itu. Prosesnya dilanjutkan.

??? question "Memperbarui boilerplate mengubah proyek lama?"
    Isi proyeknya tidak. Yang ikut terbaru hanya perintah singkat seperti `dcu` dan `dcp`.

## Data dan akun

??? question "Apa email dan password panel admin?"
    Email-nya `admin@admin.com`. Password-nya acak di setiap proyek dan bisa dilihat dengan `dcinfo`. Sudah menggantinya lalu lupa? Klik **Lupa kata sandi?** di halaman login, lalu buka emailnya di `http://localhost:8025`.

??? question "Kenapa data saya hilang?"
    Kemungkinan proyek itu dibuat sebelum 29 Desember 2026, atau `dci` pernah dijalankan. Lihat [mempertahankan data](database.md#mempertahankan-data).

??? question "Kenapa akun baru tidak bisa membuka panel?"
    Panel hanya untuk akun yang punya izin. Beri izin ke role akun itu di menu **Peran**.

??? question "Bagaimana mengaktifkan login Google?"
    Ikuti [langkah login Google](template-laravel.md#login-google). Di laptop, bukalah dari `https://localhost/admin/login`.

## GitHub

??? question "Harus punya akun GitHub?"
    Tidak. Pilih `3` saat ditanya soal repo, atau tambahkan `--tanpa-github`.

??? question "Kenapa nama repo ditambah tahun?"
    Supaya proyek dengan nama sama di tahun berbeda tidak bentrok.

## Server

??? question "Bisakah langsung dipasang di server?"
    Jangan langsung. Pengaturan ini dibuat untuk laptop: `APP_DEBUG` aktif dan sertifikatnya hanya dipercaya di laptopmu. Ikuti [panduan memasang website ke internet](https://github.com/illhammf/boilerplate/blob/main/ptt/Readme.md), yang membahas Cloudflare Tunnel untuk demo dan VPS dengan Nginx Proxy Manager.
