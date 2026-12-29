<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;

class ProjectInitialize extends Command
{
    protected $signature = 'project:init {--force : Lewati konfirmasi}';

    protected $description = 'Kosongkan database, lalu isi ulang dari seeder (SEMUA DATA HILANG)';

    public function handle(): int
    {
        if (app()->isProduction()) {
            $this->components->error('Ditolak: project:init menghapus semua data dan tidak boleh dijalankan di production.');

            return self::FAILURE;
        }

        if (! $this->option('force') && ! $this->confirm('Semua data di database akan DIHAPUS. Lanjutkan?')) {
            $this->components->info('Dibatalkan. Data tidak berubah.');

            return self::FAILURE;
        }

        $this->call('migrate:fresh', ['--force' => true]);
        $this->call('shield:generate', [
            '--all' => true,
            '--panel' => 'admin',
            '--ignore-existing-policies' => true,
        ]);
        $this->call('db:seed', ['--force' => true]);
        $this->call('filament:optimize-clear');
        $this->call('optimize:clear');

        return self::SUCCESS;
    }
}
