<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;

class ProjectUpdate extends Command
{
    protected $signature = 'project:update';

    protected $description = 'Jalankan migration baru, buat izin dan policy yang belum ada, lalu bersihkan cache';

    public function handle(): int
    {
        if ($this->call('migrate', ['--force' => true]) !== self::SUCCESS) {
            return self::FAILURE;
        }

        // Policy yang sudah ada tidak ditimpa, supaya aturan yang kamu tulis sendiri tetap aman
        $this->call('shield:generate', [
            '--all' => true,
            '--panel' => 'admin',
            '--ignore-existing-policies' => true,
        ]);
        $this->call('filament:optimize-clear');
        $this->call('optimize:clear');

        return self::SUCCESS;
    }
}
