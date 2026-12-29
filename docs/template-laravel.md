# Isi template Laravel

Folder `src/` berisi Laravel 12 dengan panel Filament yang sudah diatur. Halaman ini membantumu menemukan file yang perlu diubah.

## Tempat mengubah sesuatu

| Ingin mengubah | Buka |
|---|---|
| Halaman depan | `src/resources/views/welcome.blade.php` |
| Langkah di panduan halaman depan | `src/app/Support/StarterGuide.php` |
| Alamat halaman publik | `src/routes/web.php` |
| Alamat API | `src/routes/api.php` |
| Warna, font, dan plugin panel | `src/app/Providers/Filament/AdminPanelProvider.php` |
| Menu di panel admin | `src/app/Filament/Admin/Resources/` |
| CSS panel admin | `src/resources/css/filament/admin/theme.css` |
| Akun dan role bawaan | `src/database/seeders/UserSeeder.php` dan `RoleSeeder.php` |
| Bahasa dan zona waktu | `src/.env`, yaitu `APP_LOCALE` dan `APP_TIMEZONE` |

Setelah mengubah CSS atau `tailwind.config.js`, bangun ulang asetnya:

```bash
docker compose exec php npm install
docker compose exec php npm run build
```

Bahasa bawaannya `id`, dan zona waktunya `Asia/Jakarta`.

## Paket yang sudah terpasang

| Paket | Yang kamu dapat |
|---|---|
| `filament/filament` | Panel admin, formulir, dan tabel |
| `bezhansalleh/filament-shield` | Role dan izin dari menu **Roles** |
| `z3d0x/filament-logger` | Catatan siapa mengubah apa |
| `joaopaulolndev/filament-edit-profile` | Halaman profil dan avatar |
| `joshembling/image-optimizer` | Mengubah gambar unggahan, misalnya ke WebP |
| `hasnayeen/themes` | Pilihan tema panel |
| `awcodes/overlook` | Ringkasan jumlah data di dasbor |
| `awcodes/light-switch` | Tombol mode gelap di halaman login |
| `laravel/socialite` | Login dengan Google |

Versi pastinya tercatat di `src/composer.lock`.

## Role dan izin

Dua role dibuat oleh seeder:

- `super_admin` melewati semua pemeriksaan izin.
- `user` belum punya izin apa pun, jadi belum bisa membuka panel.

Panel hanya bisa dibuka akun yang punya minimal satu izin. Aturannya ada di `canAccessPanel()` di `src/app/Models/User.php`. Untuk memberi akses, buka menu **Peran**, pilih role-nya, lalu centang izinnya.

Hanya `super_admin` yang bisa mengangkat atau mengubah `super_admin` lain.

!!! warning "Hati-hati memberi izin mengelola Peran"
    Siapa pun yang bisa mengubah peran bisa menambah izinnya sendiri. Simpan izin itu untuk orang yang benar-benar kamu percaya.

Setiap kali membuat resource baru, buat juga policy dan izinnya:

```bash
dca project:update
```

Policy yang sudah kamu ubah tidak ditimpa.

## Login Google

Tombol **Masuk dengan Google** sudah ada, dan muncul setelah dua kunci diisi.

1. Buka [Google Cloud Console](https://console.cloud.google.com/apis/credentials), lalu buat **OAuth client ID** jenis **Web application**.
2. Isi **Authorized redirect URIs** dengan `https://localhost/auth/google/callback`. Kalau aplikasinya sudah punya domain asli, tambahkan juga `https://domainmu.com/auth/google/callback`.
3. Salin kuncinya ke `src/.env`:

    ```ini
    GOOGLE_CLIENT_ID=...
    GOOGLE_CLIENT_SECRET=...
    ```

4. Buka `https://localhost/admin/login`.

!!! info "Kenapa localhost, bukan alamat .test?"
    Google menolak domain `.test`. Proyekmu juga menjawab di `localhost`, dan itu satu-satunya alamat lokal yang diterima Google.

Akun baru dari Google mendapat role `user`. Kalau email-nya sudah terdaftar, akun yang lama dipakai dan role-nya tidak berubah. Email yang belum diverifikasi Google ditolak.

## Email, antrean, dan jadwal

- **Email** berhenti di Mailpit, `http://localhost:8025`.
- **Antrean:** kelas job yang memakai `ShouldQueue` dikerjakan otomatis oleh kontainer `queue`. Lihat prosesnya dengan `dcl queue`.
- **Jadwal:** tulis di `src/routes/console.php`, dan kontainer `scheduler` memeriksanya setiap menit.

    ```php
    use Illuminate\Support\Facades\Schedule;

    Schedule::command('app:kirim-laporan')->dailyAt('07:00');
    ```

## Tes

`dct` menjalankan tes di `src/tests/`. Yang sudah tersedia menguji login, izin panel, keamanan data, dan header keamanan. Semuanya memakai database sementara, jadi datamu tidak tersentuh.

## Perintah Artisan tambahan

| Perintah | Fungsi | Data |
|---|---|---|
| `dca project:init` | Mengulang database dari awal, sama dengan `dci` | **Terhapus** |
| `dca project:start` | Migration, lalu data awal kalau database masih kosong. Dijalankan otomatis saat proyek menyala | Tetap |
| `dca project:update` | Menjalankan migration baru, memperbarui izin, dan membersihkan cache | Tetap |
| `dca project:cache` | Membangun ulang cache | Tetap |
| `dca dev:init` | Membuat file bantuan untuk autocomplete di editor | Tetap |

`project:cache` menyimpan konfigurasi ke cache. Kalau setelah itu perubahan di `src/.env` tidak berpengaruh, jalankan `dca optimize:clear`.

## Tips yang sering dibutuhkan

**Nama tabel bukan jamak bahasa Inggris.** Tulis namanya di model:

```php
protected $table = 'produk';
```

**Unggah file.** Batasi jenis dan ukurannya, contohnya 5 MB:

```php
Forms\Components\FileUpload::make('foto')
    ->image()
    ->maxSize(5120)
```

**Dokumen pribadi.** Simpan KTP, KK, dan sejenisnya di disk privat, jangan di `public`. File di disk `public` bisa dibuka siapa pun yang tahu alamatnya.

**Gambar SVG.** SVG yang diunggah pengguna diunduh, bukan ditampilkan, karena bisa berisi skrip. Pakai PNG atau WebP, atau simpan SVG milikmu sendiri di `src/public/`.
