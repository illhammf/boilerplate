<?php

use App\Models\User;
use Illuminate\Support\Facades\Hash;

test('database kosong diisi akun awal dari .env', function () {
    config(['project.admin.email' => 'saya@contoh.test', 'project.admin.password' => 'rahasia-sekali-123']);

    $this->artisan('project:start')->assertSuccessful();

    $admin = User::firstWhere('email', 'saya@contoh.test');

    expect($admin)->not->toBeNull()
        ->and($admin->hasRole('super_admin'))->toBeTrue()
        ->and(Hash::check('rahasia-sekali-123', $admin->password))->toBeTrue();
});

test('data yang sudah ada tidak pernah dihapus saat kontainer dinyalakan lagi', function () {
    $user = User::factory()->create(['name' => 'Data Asli']);

    $this->artisan('project:start')->assertSuccessful();

    expect(User::count())->toBe(1)
        ->and($user->fresh()->name)->toBe('Data Asli');
});

test('akun awal tidak dibuat di production', function () {
    app()->detectEnvironment(fn () => 'production');

    $this->artisan('project:start')->assertSuccessful();

    expect(User::count())->toBe(0);
});

test('project:init menolak mengosongkan database production', function () {
    User::factory()->create();
    app()->detectEnvironment(fn () => 'production');

    $this->artisan('project:init', ['--force' => true])->assertFailed();

    expect(User::count())->toBe(1);
});

test('project:init batal kalau tidak dikonfirmasi', function () {
    User::factory()->create();

    $this->artisan('project:init')
        ->expectsConfirmation('Semua data di database akan DIHAPUS. Lanjutkan?', 'no')
        ->assertFailed();

    expect(User::count())->toBe(1);
});
