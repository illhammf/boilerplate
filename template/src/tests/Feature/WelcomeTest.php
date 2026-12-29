<?php

use App\Models\User;
use App\Support\StarterGuide;
use Illuminate\Auth\Events\Login;
use Illuminate\Support\Facades\File;

// Sudah mengganti halaman depan dengan milikmu? Tes panduan ini otomatis dilewati.
beforeEach(function () {
    if (! str_contains(File::get(resource_path('views/welcome.blade.php')), 'app/Support/StarterGuide.php')) {
        $this->markTestSkipped('Halaman depan bawaan sudah diganti. File tes ini boleh dihapus.');
    }
});

test('di laptop, halaman depan menampilkan panduan langkah berikutnya', function () {
    app()->detectEnvironment(fn () => 'local');

    $this->get('/')
        ->assertOk()
        ->assertSee('Masuk ke panel admin')
        ->assertSee('dcm Produk')
        ->assertSee('dca migrate');
});

test('di production, panduan dan perintah tidak ditampilkan ke pengunjung', function () {
    app()->detectEnvironment(fn () => 'production');

    $this->get('/')
        ->assertOk()
        ->assertDontSee('dcm Produk')
        ->assertDontSee('dca migrate')
        ->assertDontSee('welcome.blade.php');
});

test('proyek baru: langkah pertama selesai, langkah kedua yang aktif', function () {
    $steps = collect(app(StarterGuide::class)->steps());

    expect($steps->firstWhere('id', 'nyala')['done'])->toBeTrue()
        ->and($steps->firstWhere('id', 'login')['done'])->toBeFalse()
        ->and(app(StarterGuide::class)->current()['id'])->toBe('login');
});

test('langkah login selesai setelah ada yang masuk ke panel', function () {
    event(new Login('web', User::factory()->create(), false));

    $steps = collect(app(StarterGuide::class)->steps());

    expect($steps->firstWhere('id', 'login')['done'])->toBeTrue()
        ->and(app(StarterGuide::class)->current()['id'] ?? null)->not->toBe('login');
});

test('kata sandi admin tidak pernah muncul di halaman depan', function () {
    app()->detectEnvironment(fn () => 'local');
    config(['project.admin.password' => 'jangan-tampil-987']);

    $this->get('/')->assertDontSee('jangan-tampil-987');
});
