# Tutorial CRUD pertama

CRUD adalah singkatan dari *create, read, update, delete*: menambah, melihat, mengubah, dan menghapus data. Di sini kamu membuat pengelolaan **Produk** di panel admin. Pastikan proyekmu sudah menyala dengan `dcu`, dan kamu berada di folder proyek.

<div class="bp-check" data-key="crud" markdown="1">

- [ ] [Buat kerangka file](#1-buat-kerangka-file)
- [ ] [Tentukan kolom tabel](#2-tentukan-kolom-tabel)
- [ ] [Izinkan kolom diisi](#3-izinkan-kolom-diisi)
- [ ] [Buat halaman admin](#4-buat-halaman-admin)
- [ ] [Atur hak akses](#5-atur-hak-akses)
- [ ] [Simpan data contoh di seeder](#6-simpan-data-contoh-di-seeder)
- [ ] [Kirim ke GitHub](#7-kirim-ke-github)

</div>

```mermaid
flowchart LR
  A["dcm Produk"] --> B["Isi migration<br>dan model"] --> C["dca migrate"] --> D["dcf Produk"] --> E["Atur akses<br>dan seeder"] --> F["dcp"]
```

## 1. Buat kerangka file

```bash
dcm Produk
```

Nama model ditulis tunggal dan diawali huruf besar. Perintah ini membuat empat file di dalam `src/`:

| File | Perannya |
|---|---|
| `app/Models/Produk.php` | Model, yaitu perwakilan tabel di kode PHP |
| `database/migrations/..._create_produks_table.php` | Migration, yaitu resep pembuatan tabel |
| `database/seeders/ProdukSeeder.php` | Seeder, yaitu pengisi data awal |
| `app/Http/Controllers/ProdukController.php` | Controller untuk halaman publik, tidak dipakai Filament |

Tabelnya bernama `produks` karena Laravel memakai aturan jamak bahasa Inggris.

## 2. Tentukan kolom tabel

Buka file migration, lalu ubah isi method `up()`:

```php title="src/database/migrations/..._create_produks_table.php" hl_lines="3-6"
Schema::create('produks', function (Blueprint $table) {
    $table->id();
    $table->string('nama');
    $table->text('deskripsi')->nullable();
    $table->unsignedInteger('harga');
    $table->unsignedInteger('stok')->default(0);
    $table->timestamps();
});
```

`nullable()` berarti kolom boleh kosong. `unsignedInteger` menolak angka negatif. Harga dalam rupiah cukup disimpan sebagai bilangan bulat.

Buat tabelnya di database:

```bash
dca migrate
```

## 3. Izinkan kolom diisi

```php title="src/app/Models/Produk.php" hl_lines="9-14"
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Produk extends Model
{
    protected $fillable = [
        'nama',
        'deskripsi',
        'harga',
        'stok',
    ];
}
```

Laravel menolak pengisian banyak kolom sekaligus kecuali kolomnya terdaftar di `$fillable`. Perlindungan ini mencegah pengguna menyelipkan kolom yang tidak seharusnya diisi. Tanpa langkah ini, menyimpan produk memunculkan `MassAssignmentException`.

## 4. Buat halaman admin

```bash
dcf Produk
```

Filament membaca kolom tabel lalu membuat formulir dan daftarnya. Itulah sebabnya `dca migrate` harus dijalankan lebih dulu.

Buka `https://nama-proyek.test/admin/produks`, masuk sebagai `admin@admin.com`, lalu tambahkan satu produk.

Hasilnya bisa kamu rapikan. Contohnya, tampilkan harga sebagai rupiah:

```php title="src/app/Filament/Admin/Resources/ProdukResource.php"
Tables\Columns\TextColumn::make('harga')
    ->money('IDR')
    ->sortable(),
```

## 5. Atur hak akses

Sebelum ada policy, **semua pengguna** yang bisa masuk ke panel juga bisa membuka menu Produk. Buat policy dan izinnya dengan Filament Shield:

```bash
dca shield:generate --all --panel=admin
```

Setelah ini `super_admin` tetap bisa mengakses semuanya, sedangkan role `user` tidak lagi melihat menu Produk sampai izinnya diberikan di menu **Roles**.

## 6. Simpan data contoh di seeder

Data yang diketik lewat panel hilang saat kontainer dinyalakan ulang. Data di seeder selalu dibuat kembali.

```php title="src/database/seeders/ProdukSeeder.php"
<?php

namespace Database\Seeders;

use App\Models\Produk;
use Illuminate\Database\Seeder;

class ProdukSeeder extends Seeder
{
    public function run(): void
    {
        Produk::firstOrCreate(
            ['nama' => 'Kopi Arabika 250 g'],
            ['deskripsi' => 'Biji kopi sangrai medium.', 'harga' => 65000, 'stok' => 20],
        );

        Produk::firstOrCreate(
            ['nama' => 'Teh Melati 100 g'],
            ['deskripsi' => 'Teh hijau dengan melati.', 'harga' => 28000, 'stok' => 35],
        );
    }
}
```

`firstOrCreate` mencari dulu berdasarkan nama, jadi menjalankan seeder dua kali tidak membuat data ganda. Daftarkan seeder-nya:

```php title="src/database/seeders/DatabaseSeeder.php" hl_lines="4"
$this->call([
    RoleSeeder::class,
    UserSeeder::class,
    ProdukSeeder::class,
]);
```

Jalankan:

```bash
dca db:seed --class=ProdukSeeder
```

## 7. Kirim ke GitHub

```bash
dcp "tambah fitur produk"
```

## Kalau salah dan ingin mengulang

Batalkan migration dulu, baru hapus file-nya:

```bash
dca migrate:rollback
dcr Produk
```

`migrate:rollback` membatalkan **kelompok migration terakhir**, jadi pastikan yang terakhir kamu jalankan memang tabel ini. Hapus juga baris `ProdukSeeder::class` dari `DatabaseSeeder.php`, karena `dcr` tidak mengubah file itu.

## Latihan

1. Tambahkan kolom `kategori` lewat migration baru, bukan dengan mengubah migration lama.
2. Tampilkan daftar produk di halaman depan memakai `ProdukController`.
3. Beri role `user` izin melihat produk, tetapi tidak izin menghapusnya.
