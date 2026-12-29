<?php

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/*
| Semua tes Feature memakai database SQLite di memori yang dibuat ulang setiap tes,
| jadi menjalankan tes tidak pernah menyentuh data MariaDB milikmu.
*/

pest()->extend(TestCase::class)
    ->use(RefreshDatabase::class)
    ->in('Feature');
