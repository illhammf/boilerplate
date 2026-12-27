---
title: Beranda
hide:
  - navigation
  - toc
---

<div class="bp-hero" markdown="0">
  <h1>Satu perintah, satu proyek Laravel yang siap dikerjakan</h1>
  <p>Boilerplate ini menyiapkan Laravel 12, panel admin Filament, Docker, HTTPS lokal, dan repo GitHub untuk praktikum Pemrograman Web. Ketik nama proyekmu untuk melihat apa yang akan dibuat.</p>
  <div class="bp-term">
    <div class="bp-term__bar">root@DemoHost: ~/boilerplate</div>
    <div class="bp-term__body">
      <div class="bp-term__prompt">
        <b>root@DemoHost:~/boilerplate#</b>
        <label for="bp-project">./start.sh</label>
        <input id="bp-project" type="text" autocomplete="off" autocapitalize="off" spellcheck="false" placeholder="nama-proyek" aria-describedby="bp-note">
      </div>
      <dl>
        <dt>Folder</dt><dd data-bp="/root/perkuliahan/{n}">/root/perkuliahan/nama-proyek</dd>
        <dt>Website</dt><dd data-bp="https://{n}.test">https://nama-proyek.test</dd>
        <dt>Panel admin</dt><dd data-bp="https://{n}.test/admin">https://nama-proyek.test/admin</dd>
        <dt>Database</dt><dd data-bp="{n} di 127.0.0.1:13306">nama-proyek di 127.0.0.1:13306</dd>
        <dt>Repo GitHub</dt><dd data-bp="{n}-{y}">nama-proyek-2026</dd>
      </dl>
      <p class="bp-term__note" id="bp-note">Ini pratinjau, tidak menjalankan apa pun. Nama yang kamu ketik dipakai di contoh perintah pada semua halaman.</p>
    </div>
  </div>
  <div class="bp-hero__actions">
    <p>Baru pertama kali? Siapkan laptop dulu, cukup sekali.</p>
    <a class="md-button md-button--primary" href="installation/">Siapkan laptop</a>
    <a class="md-button" href="membuat-proyek/">Buat proyek</a>
  </div>
</div>

## Mulai dari mana?

<ul class="bp-paths" markdown="0">
  <li><a href="installation/">Laptop belum disiapkan</a><span>Pasang WSL2, Docker Desktop, mkcert, dan token GitHub. Ada daftar periksa supaya kamu tahu sudah sampai mana.</span></li>
  <li><a href="membuat-proyek/">Laptop sudah siap</a><span>Jalankan <code>start.sh</code>, pahami setiap pertanyaannya, dan baca status di ringkasan akhir.</span></li>
  <li><a href="tutorial-crud/">Proyek sudah jadi, lalu apa?</a><span>Buat fitur Produk dari nol sampai muncul di panel admin.</span></li>
  <li><a href="commands/">Lupa perintah</a><span>Daftar <code>dcu</code>, <code>dcd</code>, <code>dca</code>, <code>dcm</code>, <code>dcf</code>, <code>dcr</code>, dan <code>dcp</code> beserta contohnya.</span></li>
  <li><a href="troubleshooting/">Ada error</a><span>Cari gejalanya, lalu ikuti langkah perbaikannya.</span></li>
</ul>

!!! danger "Baca ini sebelum mengisi data"
    Setiap kali kontainer PHP menyala, isi database dikosongkan lalu diisi ulang dari seeder. Data yang kamu ketik lewat panel admin akan hilang setelah `dcd` dan `dcu`. Simpan data contoh di seeder, atau ikuti cara [mempertahankan data](database.md#mempertahankan-data).

## Yang terjadi setelah kamu menekan Enter

<ol class="bp-steps" markdown="0">
  <li><strong>Memeriksa alat</strong><br>Script berhenti lebih awal kalau <code>git</code>, <code>docker</code>, <code>mkcert</code>, <code>code</code>, <code>nc</code>, <code>curl</code>, atau <code>sed</code> belum ada.</li>
  <li><strong>Membuat folder dan menyalin template</strong><br>Konfigurasi Docker dan aplikasi Laravel disalin ke folder proyekmu.</li>
  <li><strong>Membuat sertifikat HTTPS</strong><br><code>mkcert</code> menerbitkan sertifikat untuk domain <code>.test</code>.</li>
  <li><strong>Menulis konfigurasi</strong><br>Nginx, <code>.env</code>, <code>.gitignore</code>, dan <code>docker-compose.yml</code> diisi dengan nama proyekmu.</li>
  <li><strong>Memasang perintah singkat</strong><br>Alias seperti <code>dcu</code> dan <code>dcp</code> ditulis ke <code>~/.zshrc</code>.</li>
  <li><strong>Mendaftarkan domain</strong><br>Domain ditambahkan ke file hosts WSL dan Windows. Di sini muncul jendela izin Windows.</li>
  <li><strong>Menyalakan aplikasi</strong><br>Image dibangun, Composer dijalankan, kontainer dinyalakan, lalu script menunggu sampai web benar-benar merespons.</li>
  <li><strong>Membuat repo GitHub</strong><br>Opsional. Token diperiksa dulu sebelum repo dibuat.</li>
  <li><strong>Commit pertama</strong><br>README proyek ditulis, lalu semuanya di-commit dan di-push.</li>
  <li><strong>Membuka VS Code</strong><br>Ringkasan status setiap tahap tampil di terminal.</li>
</ol>

Alasan di balik urutan ini dijelaskan di halaman [Arsitektur](arsitektur.md).

## Isi satu proyek

| Bagian | Yang dipakai |
|---|---|
| Framework | Laravel 12 dengan PHP 8.3 (FPM) |
| Panel admin | Filament 3.3 di `/admin`, lengkap dengan role, izin, dan log aktivitas |
| Database | MariaDB 10.11, diakses dari laptop lewat port `13306` |
| Web server | Nginx dengan HTTPS dari `mkcert` |
| Lingkungan | WSL2 Ubuntu, Docker Compose v2, dan VS Code |

## Statistik repo

Angka ini dikumpulkan otomatis oleh GitHub Actions setiap 12 jam.

![Jumlah views](https://img.shields.io/endpoint?style=flat-square&label=views&url=https://raw.githubusercontent.com/illhammf/boilerplate/stats/views.json)
![Jumlah clones](https://img.shields.io/endpoint?style=flat-square&label=clones&url=https://raw.githubusercontent.com/illhammf/boilerplate/stats/clones.json)
![Waktu pembaruan](https://img.shields.io/endpoint?style=flat-square&url=https://raw.githubusercontent.com/illhammf/boilerplate/stats/updated.json)
