<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Models\User;
use Filament\Facades\Filament;
use Filament\Notifications\Notification;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Str;
use Laravel\Socialite\Facades\Socialite;
use Laravel\Socialite\Two\AbstractProvider;
use Symfony\Component\HttpFoundation\RedirectResponse as SymfonyRedirect;
use Throwable;

/**
 * Login dengan Google. Aktif otomatis setelah GOOGLE_CLIENT_ID dan
 * GOOGLE_CLIENT_SECRET diisi di src/.env.
 */
class GoogleController extends Controller
{
    public static function enabled(): bool
    {
        return filled(config('services.google.client_id')) && filled(config('services.google.client_secret'));
    }

    public function redirect(): SymfonyRedirect
    {
        abort_unless(self::enabled(), 404);

        return $this->google()->with(['prompt' => 'select_account'])->redirect();
    }

    public function callback(Request $request): RedirectResponse
    {
        abort_unless(self::enabled(), 404);

        try {
            $google = $this->google()->user();
        } catch (Throwable $e) {
            report($e);

            return $this->fail('Login Google dibatalkan atau gagal. Silakan coba lagi.');
        }

        $googleId = (string) $google->getId();
        $email = Str::lower(trim((string) $google->getEmail()));
        $verified = filter_var($google->getRaw()['email_verified'] ?? false, FILTER_VALIDATE_BOOLEAN);

        // Tanpa pemeriksaan ini, orang bisa mengaku memakai email milik admin
        if ($googleId === '' || $email === '' || ! $verified) {
            return $this->fail('Email di akun Google ini belum terverifikasi.');
        }

        $user = User::firstWhere('google_id', $googleId) ?? User::firstWhere('email', $email);

        if ($user && filled($user->google_id) && $user->google_id !== $googleId) {
            return $this->fail('Email ini sudah terhubung ke akun Google lain.');
        }

        if (! $user) {
            $user = User::create([
                'name' => $google->getName() ?: Str::before($email, '@'),
                'email' => $email,
                'password' => Str::random(40),
            ]);
            $user->assignRole('user');
        }

        $user->forceFill([
            'google_id' => $googleId,
            'email_verified_at' => $user->email_verified_at ?? now(),
        ])->save();

        Auth::login($user, remember: true);
        $request->session()->regenerate();

        $panel = Filament::getPanel('admin');

        return $user->canAccessPanel($panel)
            ? redirect()->intended('/' . $panel->getPath())
            : redirect('/');
    }

    /**
     * Alamat balik mengikuti alamat yang sedang dibuka, karena di laptop login dimulai dari
     * https://localhost (Google menolak domain .test). Bawaan Socialite selalu memakai APP_URL.
     */
    private function google(): AbstractProvider
    {
        return Socialite::driver('google')
            ->redirectUrl(config('services.google.redirect') ?: route('auth.google.callback'));
    }

    private function fail(string $message): RedirectResponse
    {
        Notification::make()->title($message)->danger()->send();

        return redirect(Filament::getPanel('admin')->getLoginUrl());
    }
}
