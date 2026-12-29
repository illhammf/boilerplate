# Buat proyek

Pastikan [laptop sudah disiapkan](installation.md) dan Docker Desktop menyala.

```bash
cd ~/boilerplate
./start.sh nama-proyek
```

Proyek pertama biasanya butuh 5 sampai 20 menit karena image Docker harus dibangun dulu. Proyek berikutnya sekitar 2 sampai 3 menit.

## Aturan nama

Script merapikan nama yang kamu ketik: huruf besar menjadi kecil, spasi dan garis bawah menjadi tanda hubung, dan karakter lain dibuang. Panjangnya maksimal 50 huruf.

| Kamu mengetik | Nama proyek | Domain |
|---|---|---|
| `Desa_Bojong` | `desa-bojong` | `https://desa-bojong.test` |
| `Toko Online 2` | `toko-online-2` | `https://toko-online-2.test` |

Proyek yang sudah jadi tidak pernah ditimpa. Kalau namanya sudah dipakai, script berhenti dan memberi tahu.

## Yang perlu kamu jawab

### Repo GitHub mau dibuat seperti apa?

| Pilihan | Hasil |
|---|---|
| `1` atau Enter | Repo **private**, hanya kamu dan orang yang kamu undang |
| `2` | Repo **public**, bisa dilihat semua orang |
| `3` | Tidak ada repo, proyek hanya di laptopmu |

Nama repo-nya `nama-proyek-2026`, mengikuti tahun berjalan. Kalau token belum disimpan atau ditolak GitHub, script memintanya di terminal. Karakter yang kamu ketik memang tidak terlihat.

### Izin Administrator dari Windows

Jendela ini muncul saat domain ditambahkan ke file hosts Windows. Pilih **Yes**. Kalau tidak terlihat, periksa taskbar, karena jendelanya kadang terbuka di belakang aplikasi lain.

### Matikan proyek lain?

Hanya muncul kalau ada proyek lain yang menyala. Jawab `y` untuk mematikannya. Datanya tetap ada, kecuali proyek itu [dibuat sebelum 29 Desember 2026](https://github.com/illhammf/boilerplate/blob/main/CHANGELOG.md#proyek-yang-sudah-telanjur-dibuat).

## Tanpa pertanyaan

| Opsi | Fungsi |
|---|---|
| `--private` atau `--public` | Langsung membuat repo |
| `--tanpa-github` | Tidak membuat repo |
| `-y` atau `--yes` | Tidak bertanya apa pun, repo private |
| `--tanpa-docker` | Hanya membuat file proyek |
| `--tanpa-hosts` | Tidak mengubah file hosts |
| `--tanpa-editor` | Tidak membuka VS Code |

```bash
./start.sh nama-proyek --public
```

Proyek dibuat di `~/perkuliahan`. Untuk memakai folder lain, tulis `PROJECTS_DIR=~/folder-lain ./start.sh nama-proyek`.

## Kalau prosesnya terputus

Jalankan perintah yang sama. Script melanjutkan dari tahap yang belum selesai, dengan password dan pilihan repo yang sama.

## Membaca ringkasan akhir

| Status | Artinya | Yang perlu dilakukan |
|---|---|---|
| ✅ Berhasil | Tahap selesai | Tidak ada |
| ⏳ Masih berproses | Kontainer menyala, tetapi web belum merespons | Jalankan `dcl`, tunggu tulisan `Ready to serve!` |
| ❌ Gagal | Tahap itu gagal, file proyek tetap ada | Baca pesan di terminal, lalu ulangi perintah yang sama. Masih gagal? Buka [Pemecahan masalah](troubleshooting.md) |
| ✍️ Perlu manual | File hosts Windows belum berubah | [Tambahkan domain secara manual](troubleshooting.md#domain-test-tidak-bisa-dibuka) |
| ➖ Dilewati | Sesuai pilihanmu | Tidak ada |

Kegagalan di tahap GitHub tidak membatalkan proyek lokalmu.

## Masuk ke panel admin

Buka `https://nama-proyek.test/admin`, lalu masuk dengan akun yang tampil di ringkasan akhir. Lupa? Jalankan `dcinfo` di folder proyek.

| Email | Role |
|---|---|
| `admin@admin.com` | `super_admin`, bisa mengakses semuanya |
| `user@admin.com` | `user`, belum punya izin, jadi belum bisa membuka panel |

Password keduanya sama, dan dibuat acak untuk setiap proyek.

Halaman depan di `https://nama-proyek.test` menampilkan langkah berikutnya dan mencentang sendiri langkah yang sudah selesai.

## Membuka kembali proyek

```bash
cd ~/perkuliahan/nama-proyek
dcu
code .
```

## Pindah ke proyek lain

Semua proyek memakai port yang sama, jadi hanya satu yang bisa menyala.

```bash
cd ~/perkuliahan/nama-proyek
dcd
cd ~/perkuliahan/proyek-lain
dcu
```

Berikutnya, coba [buat fitur CRUD pertamamu](tutorial-crud.md).
