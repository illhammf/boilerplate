<?php

namespace App\Console\Commands;

use App\Models\User;
use Illuminate\Console\Command;

/**
 * Dijalankan entrypoint setiap kontainer PHP menyala. Tidak pernah menghapus data.
 */
class ProjectStart extends Command
{
    protected $signature = 'project:start';

    protected $description = 'Jalankan migration, lalu isi data awal hanya kalau database masih kosong';

    public function handle(): int
    {
        if ($this->call('migrate', ['--force' => true]) !== self::SUCCESS) {
            return self::FAILURE;
        }

        if (User::query()->exists()) {
            $this->components->info('Database sudah berisi data. Tidak ada yang diubah.');

            return self::SUCCESS;
        }

        if (app()->isProduction()) {
            $this->components->warn('Database kosong, tetapi akun awal tidak dibuat otomatis di production.');

            return self::SUCCESS;
        }

        $this->components->info('Database masih kosong. Mengisi izin dan akun awal...');

        $this->call('shield:generate', [
            '--all' => true,
            '--panel' => 'admin',
            '--ignore-existing-policies' => true,
        ]);

        return $this->call('db:seed', ['--force' => true]);
    }
}
