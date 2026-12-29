<?php

use App\Filament\Admin\Resources\UserResource\Pages\CreateUser;
use App\Filament\Admin\Resources\UserResource\Pages\EditUser;
use App\Models\User;
use Database\Seeders\RoleSeeder;
use Livewire\Livewire;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\Models\Role;

beforeEach(fn () => $this->seed(RoleSeeder::class));

test('tamu diarahkan ke halaman login', function () {
    $this->get('/admin')->assertRedirect('/admin/login');
});

test('super_admin bisa membuka panel', function () {
    $this->actingAs(User::factory()->create()->assignRole('super_admin'))
        ->get('/admin')
        ->assertOk();
});

test('akun tanpa izin apa pun ditolak dari panel', function () {
    $this->actingAs(User::factory()->create()->assignRole('user'))
        ->get('/admin')
        ->assertForbidden();
});

test('role yang diberi izin otomatis bisa masuk panel', function () {
    $role = Role::create(['name' => 'kasir']);
    $role->givePermissionTo(Permission::create(['name' => 'view_any_user']));

    $this->actingAs(User::factory()->create()->assignRole('kasir'))
        ->get('/admin')
        ->assertOk();
});

test('halaman daftar pengguna bisa dibuka super_admin', function () {
    $this->actingAs(User::factory()->create()->assignRole('super_admin'))
        ->get('/admin/users')
        ->assertOk();
});

describe('pengelola pengguna yang bukan super_admin', function () {
    beforeEach(function () {
        $role = Role::create(['name' => 'pengelola']);
        foreach (['view_any_user', 'create_user', 'update_user', 'delete_user'] as $izin) {
            $role->givePermissionTo(Permission::create(['name' => $izin]));
        }
        $this->pengelola = User::factory()->create()->assignRole('pengelola');
        $this->actingAs($this->pengelola);
    });

    test('tidak bisa mengubah atau menghapus super_admin', function () {
        $admin = User::factory()->create()->assignRole('super_admin');
        $biasa = User::factory()->create()->assignRole('user');

        expect($this->pengelola->can('update', $admin))->toBeFalse()
            ->and($this->pengelola->can('delete', $admin))->toBeFalse()
            ->and($this->pengelola->can('update', $biasa))->toBeTrue();
    });

    test('tidak bisa mengangkat dirinya menjadi super_admin', function () {
        $superAdmin = Role::findByName('super_admin');

        Livewire::test(EditUser::class, ['record' => $this->pengelola->getKey()])
            ->fillForm(['roles' => [$superAdmin->getKey()]])
            ->call('save');

        expect($this->pengelola->fresh()->hasRole('super_admin'))->toBeFalse();
    });
});

test('email yang sudah dipakai ditolak dengan pesan, bukan error 500', function () {
    $this->actingAs(User::factory()->create()->assignRole('super_admin'));
    User::factory()->create(['email' => 'sama@contoh.test']);

    Livewire::test(CreateUser::class)
        ->fillForm(['name' => 'Budi', 'email' => 'sama@contoh.test'])
        ->call('create')
        ->assertHasFormErrors(['email' => 'unique']);
});
