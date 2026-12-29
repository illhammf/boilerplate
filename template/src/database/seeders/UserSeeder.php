<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class UserSeeder extends Seeder
{
    /**
     * Akun admin memakai ADMIN_EMAIL dan ADMIN_PASSWORD dari src/.env.
     */
    public function run(): void
    {
        $password = config('project.admin.password');

        if (blank($password)) {
            $password = Str::password(16, symbols: false);
            $this->command?->warn("ADMIN_PASSWORD kosong. Password sementara untuk akun awal: {$password}");
        }

        User::firstOrCreate(
            ['email' => config('project.admin.email')],
            ['name' => config('project.admin.name'), 'password' => $password],
        )->assignRole('super_admin');

        // Akun percobaan untuk melihat aplikasi dari sisi pengguna tanpa izin admin
        if (! app()->isProduction()) {
            User::firstOrCreate(
                ['email' => 'user@admin.com'],
                ['name' => 'User Account', 'password' => $password],
            )->assignRole('user');
        }
    }
}
