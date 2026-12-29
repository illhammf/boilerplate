<?php

namespace App\Http\Controllers;

use App\Support\StarterGuide;
use Illuminate\Contracts\View\View;

class WelcomeController extends Controller
{
    public function __invoke(StarterGuide $guide): View
    {
        // Panduan hanya untuk laptop pengembang. Pengunjung situs asli tidak melihatnya.
        $local = app()->isLocal();

        return view('welcome', [
            'steps' => $local ? $guide->steps() : [],
            'current' => $local ? $guide->current() : null,
        ]);
    }
}
