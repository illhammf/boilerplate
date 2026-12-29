<?php

return [

    /*
    | Akun admin pertama. Dibuat UserSeeder saat database masih kosong.
    | Nilainya diisi otomatis di src/.env ketika proyek dibuat.
    */

    'admin' => [
        'name' => env('ADMIN_NAME', 'Super Admin'),
        'email' => env('ADMIN_EMAIL', 'admin@admin.com'),
        'password' => env('ADMIN_PASSWORD'),
    ],

];
