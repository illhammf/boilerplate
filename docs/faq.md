# Tanya jawab

## Proyek

??? question "Boleh membuat lebih dari satu proyek?"
    Boleh. Hanya satu yang bisa menyala dalam satu waktu, karena semuanya memakai port 80, 443, dan 13306. Pindah dengan `dcd`, lalu `dcu` di folder tujuan.

??? question "Apakah start.sh aman dijalankan lagi?"
    Aman. Folder proyek yang sudah ada tidak ditimpa. Blok alias di `~/.zshrc` diganti, bukan digandakan, dan versi sebelumnya disimpan di `~/.zshrc.bak`.

??? question "Bagaimana menghapus proyek?"
    Matikan dulu, lalu hapus foldernya. Pastikan kodenya sudah di-push, karena langkah ini tidak bisa dibatalkan.

    ```bash
    cd /root/perkuliahan/nama-proyek
    docker compose down
    cd ..
    rm -rf nama-proyek
    ```

    Repo di GitHub tidak ikut terhapus.

??? question "Saya menjawab n saat ditanya Docker. Bagaimana menyalakannya?"
    Dari folder proyek, jalankan:

    ```bash
    docker compose build
    docker compose run --rm --no-deps -w /var/www/html --entrypoint composer php install
    docker compose up -d
    ```

??? question "Memperbarui boilerplate mengubah proyek lama?"
    Tidak. `git pull` di `~/boilerplate` hanya berpengaruh pada proyek yang dibuat setelahnya.

## Data dan akun

??? question "Apa email dan password panel admin?"
    `admin@admin.com` dengan password `password`. Akun ini dibuat oleh `UserSeeder.php`.

??? question "Kenapa data saya hilang?"
    Database dikosongkan setiap kontainer PHP menyala. Lihat cara [mempertahankan data](database.md#mempertahankan-data).

??? question "Kenapa password database sederhana?"
    Karena hanya untuk laptop. Jangan memakainya di server.

## GitHub

??? question "Harus punya akun GitHub?"
    Tidak. Jawab `n` saat ditanya soal repo, dan proyek tetap berjalan secara lokal.

??? question "Kenapa nama repo ditambah tahun?"
    Supaya proyek dengan nama sama di tahun berbeda tidak bentrok.

## Server

??? question "Bisakah langsung dipasang di server?"
    Jangan langsung. Pengaturan ini dibuat untuk pengembangan: `APP_DEBUG` aktif, password tertulis di repo, sertifikatnya hanya dipercaya di laptopmu, dan database dikosongkan setiap kontainer PHP menyala.
