# Isi template Laravel

Folder `src/` berisi Laravel 12 dengan panel Filament yang sudah diatur. Halaman ini membantumu menemukan file yang perlu diubah.

## Tempat mengubah sesuatu

| Ingin mengubah | Buka |
|---|---|
| Halaman depan | `src/resources/views/welcome.blade.php` |
| Alamat halaman publik | `src/routes/web.php` |
| Alamat API | `src/routes/api.php` |
| Warna, font, dan plugin panel | `src/app/Providers/Filament/AdminPanelProvider.php` |
| Menu di panel admin | `src/app/Filament/Admin/Resources/` |
| CSS panel admin | `src/resources/css/filament/admin/theme.css` |
| Akun dan role bawaan | `src/database/seeders/UserSeeder.php` dan `RoleSeeder.php` |
| Bahasa dan zona waktu | `src/.env`, yaitu `APP_LOCALE` dan `APP_TIMEZONE` |

Setelah mengubah CSS panel atau `tailwind.config.js`, bangun ulang asetnya:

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

Versi pastinya tercatat di `src/composer.lock`.

## Role dan izin

Dua role dibuat oleh seeder:

- `super_admin` melewati semua pemeriksaan izin.
- `user` bisa masuk ke panel, tetapi belum bisa membuka menu apa pun yang dijaga policy.

!!! warning "Semua akun bisa masuk ke panel"
    Method `canAccessPanel()` di `src/app/Models/User.php` selalu mengembalikan `true`. Sebelum aplikasi dipakai orang lain, batasi berdasarkan role:

    ```php
    public function canAccessPanel(Panel $panel): bool
    {
        return $this->hasRole('super_admin');
    }
    ```

Setiap kali membuat resource baru, buat juga policy dan izinnya:

```bash
dca shield:generate --all --panel=admin
```

## Perintah Artisan tambahan

| Perintah | Fungsi | Data |
|---|---|---|
| `dca project:init` | Mengulang database dari awal, sama dengan `dci` | **Terhapus** |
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
