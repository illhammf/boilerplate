<?php

use App\Models\User;
use Database\Seeders\RoleSeeder;
use Laravel\Socialite\Facades\Socialite;
use Laravel\Socialite\Two\GoogleProvider;
use Laravel\Socialite\Two\InvalidStateException;
use Laravel\Socialite\Two\User as GoogleUser;

function akunGoogle(array $ubah = []): GoogleUser
{
    $data = array_merge(['id' => 'g-123', 'name' => 'Budi', 'email' => 'budi@contoh.test', 'email_verified' => true], $ubah);

    return (new GoogleUser)->setRaw($data)->map([
        'id' => $data['id'],
        'name' => $data['name'],
        'email' => $data['email'],
    ]);
}

function googleMenjawab(GoogleUser|Throwable $jawaban): void
{
    $driver = Mockery::mock(GoogleProvider::class);
    $driver->shouldReceive('redirectUrl')->andReturnSelf();
    $jawaban instanceof Throwable
        ? $driver->shouldReceive('user')->andThrow($jawaban)
        : $driver->shouldReceive('user')->andReturn($jawaban);

    Socialite::shouldReceive('driver')->with('google')->andReturn($driver);
}

beforeEach(function () {
    $this->seed(RoleSeeder::class);
    config(['services.google.client_id' => 'id', 'services.google.client_secret' => 'secret']);
});

test('tombol Google hanya muncul kalau sudah dikonfigurasi', function () {
    $this->get('/admin/login')->assertSee('Masuk dengan Google');

    config(['services.google.client_id' => null]);

    $this->get('/admin/login')->assertDontSee('Masuk dengan Google');
    $this->get('/auth/google/redirect')->assertNotFound();
    $this->get('/auth/google/callback')->assertNotFound();
});

test('akun baru dibuat dengan role user, bukan admin', function () {
    googleMenjawab(akunGoogle());

    $this->get('/auth/google/callback')->assertRedirect('/');

    $user = User::firstWhere('email', 'budi@contoh.test');

    $this->assertAuthenticatedAs($user);
    expect($user->google_id)->toBe('g-123')
        ->and($user->getRoleNames()->all())->toBe(['user']);
});

test('akun lama dengan email yang sama dihubungkan, role-nya tetap', function () {
    $admin = User::factory()->create(['email' => 'budi@contoh.test'])->assignRole('super_admin');
    googleMenjawab(akunGoogle(['email' => 'Budi@Contoh.test']));

    $this->get('/auth/google/callback')->assertRedirect('/admin');

    expect(User::count())->toBe(1)
        ->and($admin->fresh()->google_id)->toBe('g-123')
        ->and($admin->fresh()->getRoleNames()->all())->toBe(['super_admin']);
});

test('email Google yang belum terverifikasi ditolak', function () {
    User::factory()->create(['email' => 'budi@contoh.test'])->assignRole('super_admin');
    googleMenjawab(akunGoogle(['email_verified' => false]));

    $this->get('/auth/google/callback')->assertRedirect('/admin/login');

    $this->assertGuest();
});

test('akun yang sudah terhubung ke Google lain tidak bisa diambil alih', function () {
    $user = User::factory()->create(['email' => 'budi@contoh.test']);
    $user->forceFill(['google_id' => 'g-lama'])->save();
    googleMenjawab(akunGoogle(['id' => 'g-baru']));

    $this->get('/auth/google/callback')->assertRedirect('/admin/login');

    $this->assertGuest();
    expect($user->fresh()->google_id)->toBe('g-lama');
});

test('login yang dibatalkan kembali ke halaman login tanpa error 500', function () {
    googleMenjawab(new InvalidStateException);

    $this->get('/auth/google/callback')->assertRedirect('/admin/login');

    $this->assertGuest();
});

// Google menolak domain .test, jadi di laptop login dimulai dari https://localhost.
// Alamat baliknya harus mengikuti alamat yang sedang dibuka, bukan APP_URL.
test('alamat balik mengikuti alamat yang sedang dibuka', function (string $host) {
    config(['app.url' => 'https://proyek.test', 'services.google.client_id' => 'id', 'services.google.client_secret' => 'rahasia']);

    $lokasi = $this->get("https://{$host}/auth/google/redirect")->assertRedirect()->headers->get('Location');
    parse_str(parse_url($lokasi, PHP_URL_QUERY), $query);

    expect($query['redirect_uri'])->toBe("https://{$host}/auth/google/callback");
})->with(['localhost', 'proyek.test']);
