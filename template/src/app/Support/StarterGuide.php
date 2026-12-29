<?php

namespace App\Support;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Schema;
use Spatie\Activitylog\Models\Activity;
use Throwable;

/**
 * Langkah-langkah di halaman depan proyek baru. Setiap langkah diperiksa dari keadaan
 * proyek yang sebenarnya, jadi tandanya berubah sendiri setelah pekerjaannya selesai.
 */
class StarterGuide
{
    /** @var array<int, array<string, mixed>>|null */
    private ?array $steps = null;

    /**
     * @return array<int, array{id: string, title: string, done: bool, manual: bool, text: string, commands: array<int, string>, file: ?string}>
     */
    public function steps(): array
    {
        return $this->steps ??= $this->build();
    }

    /**
     * Langkah pertama yang belum selesai, atau null kalau semuanya sudah.
     *
     * @return array<string, mixed>|null
     */
    public function current(): ?array
    {
        return collect($this->steps())->first(fn (array $step) => ! $step['done'] && ! $step['manual']);
    }

    private function build(): array
    {
        $models = $this->customModels();
        $name = $models->keys()->first() ?? 'Produk';

        return [
            $this->step('nyala', 'Nyalakan proyek', true,
                'Kalau halaman ini terbuka, Nginx, PHP, dan database sudah bekerja. Besok, nyalakan lagi dari folder proyek.',
                ['dcu']),

            $this->step('login', 'Masuk ke panel admin', $this->someoneLoggedIn(),
                'Email dan password admin dibuat acak untuk proyek ini. Lihat dengan perintah di bawah, lalu buka panelnya.',
                ['dcinfo']),

            $this->step('model', 'Buat fitur pertamamu', $models->isNotEmpty(),
                'Satu perintah membuat model, migration, seeder, dan controller. Ganti Produk dengan nama datamu: tunggal dan diawali huruf besar.',
                ['dcm Produk'], 'app/Models/'),

            $this->step('tabel', 'Isi kolom, lalu buat tabelnya', $models->contains(fn (string $class) => $this->hasOwnColumns($class)),
                'Tulis kolom di file migration, daftarkan namanya di $fillable milik model, lalu jalankan migration.',
                ['dca migrate'], 'database/migrations/'),

            $this->step('admin', 'Buat halaman admin', $this->customResources()->isNotEmpty(),
                'Formulir dan daftarnya disusun otomatis dari kolom tabel, jadi tabelnya harus sudah ada.',
                ["dcf {$name}"], 'app/Filament/Admin/Resources/'),

            $this->step('izin', 'Atur siapa yang boleh membukanya',
                $models->keys()->contains(fn (string $model) => File::exists(app_path("Policies/{$model}Policy.php"))),
                'Perintah ini membuat izin untuk halaman baru. Setelah itu, bagikan izinnya ke setiap role di menu Roles.',
                ['dca project:update'], 'app/Policies/'),

            $this->step('github', 'Simpan ke GitHub', false,
                'Commit dan push sekaligus. Halaman ini tidak bisa melihat riwayat Git, jadi tandai sendiri kalau sudah.',
                ['dcp "tambah fitur ' . strtolower($name) . '"'], manual: true),

            $this->step('depan', 'Ganti halaman ini', false,
                'Hapus isinya, lalu tulis halaman depan milikmu. Alamat halaman lain didaftarkan di routes/web.php.',
                [], 'resources/views/welcome.blade.php', manual: true),
        ];
    }

    private function step(string $id, string $title, bool $done, string $text, array $commands = [], ?string $file = null, bool $manual = false): array
    {
        return compact('id', 'title', 'done', 'manual', 'text', 'commands', 'file');
    }

    private function someoneLoggedIn(): bool
    {
        return rescue(fn () => Activity::where('log_name', config('filament-logger.access.log_name'))->exists(), false, report: false);
    }

    /**
     * Model buatan sendiri, yaitu semua yang ada di app/Models selain User.
     *
     * @return Collection<string, class-string>
     */
    private function customModels(): Collection
    {
        return collect(File::isDirectory(app_path('Models')) ? File::files(app_path('Models')) : [])
            ->map(fn ($file) => $file->getFilenameWithoutExtension())
            ->reject(fn (string $model) => $model === 'User')
            ->mapWithKeys(fn (string $model) => [$model => "App\\Models\\{$model}"]);
    }

    /** Tabel sudah dimigrasi dan berisi kolom selain id dan tanggal bawaan. */
    private function hasOwnColumns(string $class): bool
    {
        try {
            $model = new $class;

            return $model instanceof Model
                && array_diff(Schema::getColumnListing($model->getTable()), ['id', 'created_at', 'updated_at']) !== [];
        } catch (Throwable) {
            return false;
        }
    }

    private function customResources(): Collection
    {
        $path = app_path('Filament/Admin/Resources');

        return collect(File::isDirectory($path) ? File::files($path) : [])
            ->map(fn ($file) => $file->getFilename())
            ->reject(fn (string $file) => $file === 'UserResource.php');
    }
}
