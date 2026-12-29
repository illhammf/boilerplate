<?php

use App\Http\Controllers\Auth\GoogleController;
use App\Http\Controllers\WelcomeController;
use Illuminate\Support\Facades\Route;
use Livewire\Livewire;

/*
| Jangan dihapus: membuat Livewire tetap bekerja kalau aplikasi dipasang di
| dalam subfolder (lihat ASSET_PREFIX di src/.env).
*/
Livewire::setUpdateRoute(function ($handle) {
    return Route::post(config('app.asset_prefix') . '/livewire/update', $handle);
});

Livewire::setScriptRoute(function ($handle) {
    return Route::get(config('app.asset_prefix') . '/livewire/livewire.js', $handle);
});

// Halaman depan. Ganti dengan halamanmu sendiri kalau sudah siap.
Route::get('/', WelcomeController::class)->name('home');

// Login Google, aktif setelah GOOGLE_CLIENT_ID dan GOOGLE_CLIENT_SECRET diisi
Route::middleware('throttle:20,1')->prefix('auth/google')->name('auth.google.')->group(function () {
    Route::get('redirect', [GoogleController::class, 'redirect'])->name('redirect');
    Route::get('callback', [GoogleController::class, 'callback'])->name('callback');
});
