{{--
    Halaman depan bawaan. Di laptop (APP_ENV=local) isinya panduan langkah berikutnya,
    di server isinya hanya pemberitahuan bahwa situs sedang disiapkan.

    Langkah-langkahnya disusun di app/Support/StarterGuide.php.
    Mau membuat halaman depan sendiri? Hapus semua isi file ini dan mulai dari awal.
--}}
<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ config('app.name') }}</title>
    @vite('resources/css/welcome.css')
</head>
<body>
<main class="halaman">
    <header class="kepala">
        <h1 class="nama-proyek">{{ config('app.name') }}</h1>

        @if ($steps === [])
            <p class="pengantar">Situs ini sedang disiapkan. Silakan kembali lagi nanti.</p>
        @elseif ($current)
            <p class="pengantar">Proyekmu sudah menyala. Berikutnya: {{ Str::lcfirst($current['title']) }}.</p>
            <a class="tombol" href="{{ url('/admin') }}">Buka panel admin</a>
        @else
            <p class="pengantar">Langkah dasarnya sudah selesai. Sekarang buat halaman depanmu sendiri.</p>
            <a class="tombol" href="{{ url('/admin') }}">Buka panel admin</a>
        @endif
    </header>

    @if ($steps !== [])
        @php($lastDone = collect($steps)->where('done', true)->last()['id'] ?? null)

        <section class="kartu" aria-labelledby="judul-kartu">
            <div class="kartu-kepala">
                <div>
                    <h2 id="judul-kartu">Langkah mengerjakan proyek</h2>
                    <p>Klik satu langkah untuk melihat caranya. Semua perintah diketik di terminal, dari folder proyek ini.</p>
                </div>
                <p>Paraf</p>
            </div>

            <ol class="langkah">
                @foreach ($steps as $step)
                    @php($isCurrent = $current && $current['id'] === $step['id'])
                    <li @class(['sekarang' => $isCurrent])>
                        <details @if ($isCurrent) open @endif>
                            <summary @if ($isCurrent) aria-current="step" @endif>
                                <span class="nomor">{{ $loop->iteration }}</span>
                                <span class="judul"><span>{{ $step['title'] }}</span></span>
                            </summary>
                            <div class="isi">
                                <p>{{ $step['text'] }}</p>
                                @foreach ($step['commands'] as $command)
                                    <div class="perintah">
                                        <code>{{ $command }}</code>
                                        <button type="button" data-salin="{{ $command }}">Salin</button>
                                    </div>
                                @endforeach
                                @if ($step['file'])
                                    <p class="lokasi">Lokasinya di <code>src/{{ $step['file'] }}</code></p>
                                @endif
                            </div>
                        </details>
                        <div class="paraf">
                            @if ($step['done'])
                                <span @class(['cap', 'cap-baru' => $step['id'] === $lastDone])>Selesai</span>
                            @elseif ($step['manual'])
                                <button type="button" class="tandai" data-tandai="{{ $step['id'] }}" aria-pressed="false"
                                        aria-label="Tandai selesai: {{ $step['title'] }}">Tandai</button>
                            @endif
                        </div>
                    </li>
                @endforeach
            </ol>
        </section>

        <div class="catatan">
            <section>
                <h2>Kalau perlu</h2>
                <dl>
                    <div>
                        <dt>Membaca email dari aplikasi</dt>
                        <dd>Email tidak benar-benar terkirim. Semuanya masuk ke <a href="http://localhost:8025">localhost:8025</a>.</dd>
                    </div>
                    <div>
                        <dt>Mencari penyebab error</dt>
                        <dd><code>dcl</code> menampilkan log yang sedang berjalan.</dd>
                    </div>
                    <div>
                        <dt>Mencadangkan database</dt>
                        <dd><code>dcbackup</code> menyimpan salinannya ke folder <code>cadangan/</code>.</dd>
                    </div>
                    <div>
                        <dt>Memastikan tidak ada yang rusak</dt>
                        <dd><code>dct</code> menjalankan semua tes tanpa menyentuh datamu.</dd>
                    </div>
                    <div>
                        <dt>Login dengan Google</dt>
                        <dd>
                            @if (\App\Http\Controllers\Auth\GoogleController::enabled())
                                Sudah aktif. Tombolnya ada di halaman login panel.
                            @else
                                Belum aktif. Isi <code>GOOGLE_CLIENT_ID</code> dan <code>GOOGLE_CLIENT_SECRET</code> di <code>src/.env</code>.
                            @endif
                        </dd>
                    </div>
                </dl>
            </section>

            <section>
                <h2>Di mana mengubahnya</h2>
                <dl>
                    <div>
                        <dt>Alamat halaman</dt>
                        <dd><code>src/routes/web.php</code></dd>
                    </div>
                    <div>
                        <dt>Tampilan halaman</dt>
                        <dd><code>src/resources/views/</code></dd>
                    </div>
                    <div>
                        <dt>Warna dan plugin panel admin</dt>
                        <dd><code>src/app/Providers/Filament/AdminPanelProvider.php</code></dd>
                    </div>
                    <div>
                        <dt>Data contoh</dt>
                        <dd><code>src/database/seeders/</code></dd>
                    </div>
                    <div>
                        <dt>Nama aplikasi, email, dan kunci layanan</dt>
                        <dd><code>src/.env</code>, tidak ikut ke GitHub</dd>
                    </div>
                </dl>
            </section>
        </div>

        <script>
            // Tombol Salin
            document.querySelectorAll('[data-salin]').forEach(function (button) {
                button.addEventListener('click', function () {
                    navigator.clipboard.writeText(button.dataset.salin).then(function () {
                        button.textContent = 'Tersalin';
                        setTimeout(function () { button.textContent = 'Salin'; }, 1600);
                    }, function () {
                        button.textContent = 'Gagal';
                    });
                });
            });

            // Langkah yang ditandai sendiri diingat di browser ini
            document.querySelectorAll('[data-tandai]').forEach(function (button) {
                var key = 'langkah:' + location.host + ':' + button.dataset.tandai;

                function render(done) {
                    button.setAttribute('aria-pressed', String(done));
                    button.innerHTML = done ? '<span class="cap">Selesai</span>' : 'Tandai';
                }

                render(localStorage.getItem(key) === '1');
                button.addEventListener('click', function () {
                    var done = button.getAttribute('aria-pressed') !== 'true';
                    done ? localStorage.setItem(key, '1') : localStorage.removeItem(key);
                    render(done);
                });
            });
        </script>
    @endif
</main>
</body>
</html>
