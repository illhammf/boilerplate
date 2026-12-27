# Buat proyek

Pastikan [laptop sudah disiapkan](installation.md), Docker Desktop menyala, dan tidak ada proyek lain yang aktif.

```bash
cd ~/boilerplate
./start.sh nama-proyek
```

Proses pertama biasanya memakan waktu 5 sampai 20 menit karena image Docker harus dibangun dulu.

## Aturan nama

Script merapikan nama yang kamu ketik: huruf besar menjadi kecil, spasi dan garis bawah menjadi tanda hubung, dan karakter lain dibuang.

| Kamu mengetik | Nama proyek | Domain |
|---|---|---|
| `Desa_Bojong` | `desa-bojong` | `https://desa-bojong.test` |
| `"Toko Online 2"` | `toko-online-2` | `https://toko-online-2.test` |

Nama yang mengandung spasi harus diapit tanda kutip. Tanpa tanda kutip, script hanya membaca kata pertamanya.

Kalau folder `/root/perkuliahan/nama-proyek` sudah ada, script berhenti supaya proyek lama tidak tertimpa.

## Pertanyaan yang muncul

### Izin Administrator dari Windows

Jendela ini muncul saat domain ditambahkan ke file hosts Windows. Pilih **Yes**. Kalau tidak terlihat, periksa taskbar, karena jendelanya kadang terbuka di belakang aplikasi lain.

### Mulai proyek dengan Docker Compose sekarang?

| Jawaban | Hasil |
|---|---|
| `y` | Image dibangun, dependensi dipasang, lalu kontainer dinyalakan |
| `n` | Hanya file proyek yang dibuat. Nyalakan nanti dengan `docker compose up -d --build` |

### Mau buat repositori GitHub?

Jawab `y` untuk membuat repo bernama `nama-proyek-2026` (tahunnya mengikuti tahun berjalan). Setelah itu kamu ditanya apakah repo dibuat private. Menekan Enter berarti **private**.

Kalau token belum disimpan atau ditolak GitHub, script memintanya langsung di terminal. Karakter yang kamu ketik memang tidak terlihat. Kamu punya tiga kesempatan.

!!! warning "Selama tahap Menunggu aplikasi siap"
    Jangan menjalankan `docker compose restart php`. Biarkan sampai selesai, maksimal 300 detik.

## Membaca ringkasan akhir

| Status | Artinya | Yang perlu dilakukan |
|---|---|---|
| ✅ Berhasil | Tahap selesai | Tidak ada |
| ⏳ Masih berproses | Kontainer menyala, tetapi web belum merespons | Jalankan `docker compose logs -f php`, tunggu tulisan `Ready to serve!` |
| ❌ Gagal | Tahap itu gagal, file proyek tetap ada | Baca pesan di terminal, lalu buka [Pemecahan masalah](troubleshooting.md) |
| ✍️ Perlu manual | File hosts Windows belum berubah | [Tambahkan domain secara manual](troubleshooting.md#domain-test-tidak-bisa-dibuka) |
| ➖ Dilewati | Kamu menjawab `n` di tahap itu | Tidak ada |

Kegagalan di tahap GitHub tidak membatalkan proyek lokalmu.

## Masuk ke panel admin

Buka `https://nama-proyek.test/admin`, lalu masuk dengan salah satu akun bawaan:

| Email | Password | Role |
|---|---|---|
| `admin@admin.com` | `password` | `super_admin`, bisa mengakses semuanya |
| `user@admin.com` | `password` | `user`, belum punya izin apa pun |

!!! danger "Hanya untuk laptop"
    Akun dan password ini tertulis di repo yang bisa dibaca siapa saja. Ganti sebelum aplikasi dipasang di server.

## Membuka kembali proyek

```bash
cd /root/perkuliahan/nama-proyek
dcu
code .
```

## Pindah ke proyek lain

Semua proyek memakai port 80, 443, dan 13306, jadi hanya satu yang bisa menyala.

```bash
cd /root/perkuliahan/nama-proyek
dcd
cd /root/perkuliahan/proyek-lain
dcu
```

!!! danger "Database dikosongkan saat proyek dinyalakan lagi"
    Kontainer PHP menjalankan `project:init` setiap kali menyala. Baca [mempertahankan data](database.md#mempertahankan-data) sebelum mengisi data penting.

Berikutnya, coba [buat fitur CRUD pertamamu](tutorial-crud.md).
