# 🌐 Memasang Website ke Internet

Proyek dari `start.sh` hanya bisa dibuka dari laptopmu sendiri. Panduan ini menjelaskan cara membukanya untuk orang lain memakai **Cloudflare**, **Nginx Proxy Manager (NPM)**, dan **DNS Checker**.

## Pilih caranya dulu

| | Cara A: tunnel sementara | Cara B: VPS |
|---|---|---|
| Cocok untuk | Demo ke dosen atau teman | Website yang dipakai sungguhan |
| Biaya | Gratis | Sewa VPS dan domain |
| Alamat | Acak, berubah setiap dijalankan | Domainmu sendiri |
| Laptop dimatikan | Website ikut mati | Website tetap hidup |
| Lama menyiapkan | Beberapa menit | Beberapa jam, termasuk menunggu DNS |

Punya domain tetapi tidak punya VPS? Lihat [Cara C](#cara-c-domain-sendiri-tanpa-vps).

**Isi halaman ini**

1. [Istilah yang sering muncul](#istilah-yang-sering-muncul)
2. [Cara A: tunnel sementara](#cara-a-tunnel-sementara)
3. [Cara B: VPS dengan NPM dan Cloudflare](#cara-b-vps-dengan-npm-dan-cloudflare)
4. [Setelah website online](#setelah-website-online)
5. [Cara C: domain sendiri tanpa VPS](#cara-c-domain-sendiri-tanpa-vps)
6. [Kalau ada masalah](#kalau-ada-masalah)
7. [Memindai celah dengan `ptt`](#memindai-celah-dengan-ptt)
8. [File di folder ini](#file-di-folder-ini)
9. [Menghapus cloudflared](#menghapus-cloudflared)

Di semua contoh, ganti `nama-proyek`, `domainmu.com`, dan `IP_VPS` dengan milikmu.

---

## Istilah yang sering muncul

| Istilah | Artinya |
|---|---|
| **VPS** | Komputer sewaan yang menyala terus dan punya alamat IP publik |
| **Domain** | Nama website, misalnya `domainmu.com` |
| **DNS** | Buku telepon internet: mengubah nama domain menjadi alamat IP |
| **Nameserver** | Server yang menyimpan catatan DNS domainmu. Di panduan ini dipegang Cloudflare |
| **A record** | Catatan DNS yang berbunyi "domain ini ada di IP sekian" |
| **Cloudflare** | Mengurus DNS, dan bisa berdiri di depan server untuk menyembunyikan IP aslinya |
| **NPM** | Nginx Proxy Manager: menerima semua pengunjung di port 80/443, lalu meneruskannya ke proyek yang tepat. Bukan `npm` milik Node.js |
| **DNS Checker** | Situs [dnschecker.org](https://dnschecker.org) untuk melihat apakah DNS sudah menyebar ke seluruh dunia |

---

## Cara A: tunnel sementara

Cloudflare memberi alamat acak yang meneruskan pengunjung ke laptopmu. Tidak perlu akun maupun domain.

> [!WARNING]
> Siapa pun yang memegang alamatnya bisa membuka websitemu, termasuk halaman login admin. Nyalakan hanya selama demo, lalu matikan.

### 1. Pasang cloudflared

Di WSL, pasang versi terbaru dari repo resmi Cloudflare:

```bash
sudo mkdir -p --mode=0755 /usr/share/keyrings
curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | sudo tee /usr/share/keyrings/cloudflare-main.gpg >/dev/null
echo 'deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared any main' | sudo tee /etc/apt/sources.list.d/cloudflared.list
sudo apt-get update && sudo apt-get install cloudflared
cloudflared --version
```

Di macOS: `brew install cloudflared`.

### 2. Sembunyikan detail error

Di laptop, halaman error menampilkan isi kode dan konfigurasi. Matikan dulu. Di folder proyek, buka `src/.env` dan ubah dua baris ini:

```env
APP_ENV=production
APP_DEBUG=false
```

Halaman depan juga berganti dari panduan pembuat menjadi tampilan untuk pengunjung. Kalau belum berubah, jalankan `dca optimize:clear`.

### 3. Buka tunnel

Pastikan proyek menyala (`dcu`), lalu:

```bash
cloudflared tunnel --url https://localhost:443 --no-tls-verify
```

Memakai domain lokal juga bisa:

```bash
cloudflared tunnel --url https://nama-proyek.test:443 --no-tls-verify
```

`--no-tls-verify` diperlukan karena sertifikat dari mkcert hanya dipercaya di laptopmu.

Cari alamat seperti ini di terminal, lalu bagikan:

```text
https://bernard-verbal-cement-garmin.trycloudflare.com
```

Mau membatasi siapa yang boleh masuk? Tambahkan email mereka. Pengunjung harus memasukkan kode yang dikirim ke emailnya. Fitur ini butuh cloudflared 2026.9.2 atau lebih baru.

```bash
cloudflared tunnel --url https://localhost:443 --no-tls-verify --allowed-mail dosen@kampus.ac.id
```

### 4. Selesai demo

1. Tekan `Ctrl + C`. Alamatnya langsung mati.
2. Kembalikan `src/.env` ke `APP_ENV=local` dan `APP_DEBUG=true`.

**Batasannya:** alamat berubah setiap kali dijalankan, tidak ada jaminan selalu hidup, dan paling banyak 200 permintaan sekaligus. Login Google tidak berfungsi di alamat acak karena alamatnya tidak terdaftar di Google.

---

## Cara B: VPS dengan NPM dan Cloudflare

```text
Pengunjung ──▶ Cloudflare ──▶ VPS :443 ──▶ NPM ──▶ nginx proyek ──▶ Laravel
               DNS, proxy                  SSL      jaringan Docker "proxy"
```

Yang perlu disiapkan:

- VPS Ubuntu dengan IP publik. RAM 2 GB dan disk 20 GB sudah cukup untuk satu proyek.
- Domain.
- Akun [Cloudflare](https://dash.cloudflare.com), paket gratis cukup.

### 1. Siapkan proyek di laptop

Di server, semua pengunjung datang lewat NPM. Tanpa pengaturan ini, Laravel mengira mereka semua satu orang, sehingga beberapa kali salah password oleh satu orang bisa ikut memblokir login orang lain.

Buka `src/bootstrap/app.php`, tambahkan baris `trustProxies`:

```php
->withMiddleware(function (Middleware $middleware) {
    $middleware->append(SecurityHeaders::class);
    $middleware->trustProxies(at: '*');
})
```

Lalu tes dan simpan ke GitHub:

```bash
dct
dcp "chore: siap dipasang di server"
```

### 2. Pindahkan DNS domain ke Cloudflare

1. Di dashboard Cloudflare, buka **Domains**, pilih **Onboard a domain**, lalu masukkan `domainmu.com`.
2. Pilih paket **Free**. Cloudflare menampilkan dua nama nameserver.
3. Buka situs tempatmu membeli domain. Matikan **DNSSEC** kalau aktif, lalu ganti nameserver lama dengan dua nameserver tadi.
4. Tunggu sampai status domain di Cloudflare menjadi **Active**. Bisa beberapa menit, bisa juga seharian.

Cek di [dnschecker.org](https://dnschecker.org): masukkan domainmu, pilih jenis **NS**. Kalau yang muncul nameserver Cloudflare, lanjut.

### 3. Arahkan domain ke VPS

Di Cloudflare, buka domainmu, lalu **DNS → Records → Add record**:

| Type | Name | Isi | Proxy status |
|---|---|---|---|
| A | `@` | `IP_VPS` | **DNS only** (awan abu-abu) |
| CNAME | `www` | `domainmu.com` | **DNS only** (awan abu-abu) |

Biarkan abu-abu dulu supaya sertifikat SSL mudah diterbitkan. Nanti dinyalakan di langkah 8.

Cek lagi di dnschecker.org dengan jenis **A**. Lanjut kalau yang muncul sudah `IP_VPS`. Dari terminal juga bisa:

```bash
dig +short domainmu.com
```

### 4. Siapkan VPS

Masuk ke VPS, lalu pasang Docker:

```bash
ssh root@IP_VPS
curl -fsSL https://get.docker.com | sh
docker compose version
```

Buka hanya port yang diperlukan:

```bash
ufw allow OpenSSH
ufw allow 80,443/tcp
ufw enable
```

Banyak penyedia VPS punya firewall sendiri di panelnya. Port 22, 80, dan 443 harus dibuka di sana juga.

> [!IMPORTANT]
> Port yang dibuka Docker **melewati ufw**. Jadi pengamannya adalah `127.0.0.1` di depan nomor port, seperti di contoh-contoh berikutnya. Jangan dihapus.

### 5. Pasang Nginx Proxy Manager

Masih di VPS:

```bash
docker network create proxy
mkdir -p ~/npm && cd ~/npm

cat > docker-compose.yml <<'EOF'
services:
  npm:
    image: jc21/nginx-proxy-manager:2
    container_name: npm
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
      - "127.0.0.1:81:81"   # halaman admin, hanya lewat SSH
    environment:
      TZ: Asia/Jakarta
    volumes:
      - ./data:/data
      - ./letsencrypt:/etc/letsencrypt
    networks: [proxy]

networks:
  proxy:
    external: true
EOF

docker compose up -d
```

Halaman admin NPM sengaja tidak dibuka ke internet, karena orang pertama yang membukanya bisa membuat akun admin. Buka lewat SSH dari **terminal laptop**, dan biarkan terminal itu menyala:

```bash
ssh -L 8181:127.0.0.1:81 root@IP_VPS
```

Sekarang buka `http://localhost:8181` di browser laptop, lalu buat akun adminmu. NPM versi sekarang tidak lagi memakai akun bawaan `admin@example.com`.

### 6. Jalankan proyek di VPS

```bash
cd ~
git clone https://github.com/USERNAME/nama-proyek-2026.git nama-proyek
cd nama-proyek
```

Repo private meminta login. Cara paling aman: jalankan `ssh-keygen -t ed25519` di VPS, tempel isi `~/.ssh/id_ed25519.pub` ke **Settings → Deploy keys** di repo GitHub-mu, lalu clone memakai alamat SSH.

**Buat password baru, dan pindahkan port** supaya tidak bentrok dengan NPM:

```bash
cp .env.example .env
chmod 600 .env
for k in DB_PASSWORD DB_ROOT_PASSWORD ADMIN_PASSWORD; do
  sed -i "s/^$k=.*/$k=$(openssl rand -hex 12)/" .env
done
sed -i 's/^HTTP_PORT=.*/HTTP_PORT=8080/; s/^HTTPS_PORT=.*/HTTPS_PORT=8443/' .env
```

Buka `nano .env`, ganti `ADMIN_EMAIL` dengan emailmu, dan catat `ADMIN_PASSWORD`. Biarkan `BIND_IP=127.0.0.1`.

**Buat sertifikat internal.** Ini hanya dipakai antara NPM dan proyek, jadi tidak perlu mkcert. Sertifikat untuk pengunjung dibuat NPM di langkah 7.

```bash
mkdir -p nginx/ssl
openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -subj "/CN=nama-proyek.test" \
  -keyout nginx/ssl/nama-proyek.test.key -out nginx/ssl/nama-proyek.test.crt
```

**Sambungkan ke jaringan NPM**, dan nyalakan otomatis setelah VPS di-restart:

```bash
cat > docker-compose.override.yml <<'EOF'
services:
  nginx:
    restart: unless-stopped
    networks: [default, proxy]
  php:
    restart: unless-stopped
  queue:
    restart: unless-stopped
  scheduler:
    restart: unless-stopped
  db:
    restart: unless-stopped

networks:
  proxy:
    external: true
EOF

docker compose up -d
```

Pertama kali butuh beberapa menit. Setelah selesai, cek dari dalam VPS. Hasilnya harus `200`:

```bash
curl -sk -o /dev/null -w '%{http_code}\n' https://127.0.0.1:8443
```

**Ubah ke mode production.** Lakukan sebelum domainnya disambungkan:

```bash
sed -i 's|^APP_ENV=.*|APP_ENV=production|; s|^APP_DEBUG=.*|APP_DEBUG=false|' src/.env
sed -i 's|^APP_URL=.*|APP_URL=https://domainmu.com|; s|^LOG_LEVEL=.*|LOG_LEVEL=warning|' src/.env

docker compose exec php composer install --no-dev --optimize-autoloader
docker compose exec php php artisan optimize
docker compose restart php queue scheduler
```

### 7. Hubungkan domain di NPM

Di halaman admin NPM, buka **Proxy Hosts**, lalu tambahkan proxy host baru.

**Tab Details**

| Isian | Nilai |
|---|---|
| Domain Names | `domainmu.com` dan `www.domainmu.com` |
| Scheme | `https` |
| Forward Hostname / IP | `nama-proyek_nginx` |
| Forward Port | `443` |
| Block Common Exploits | nyala |
| Websockets Support | nyala |

Scheme harus `https`. Kalau `http`, website berputar terus dengan pesan *too many redirects*.

**Tab SSL**

1. Pilih **Request a new Certificate**.
2. Nyalakan **Force SSL** dan **HTTP/2 Support**.

**Tab Advanced (ikon gerigi)**

Isi **Custom Nginx Configuration** dengan baris ini, supaya IP asli pengunjung tetap terbaca saat proxy Cloudflare menyala:

```nginx
real_ip_header CF-Connecting-IP;
```

Simpan, lalu buka `https://domainmu.com`. Gemboknya harus muncul tanpa peringatan.

### 8. Nyalakan proxy Cloudflare

Urutannya penting:

1. Di Cloudflare, buka **SSL/TLS → Overview** dan pilih **Full (strict)**. Jangan **Flexible**: jalur Cloudflare ke server jadi tidak terenkripsi, dan website bisa berputar terus.
2. Buka **DNS → Records**, ubah kedua record menjadi **Proxied** (awan oranye).

Setelah ini dnschecker.org menampilkan IP milik Cloudflare, bukan `IP_VPS`. Itu benar, artinya IP servermu sudah tersembunyi.

### 9. Periksa sebelum dibagikan

- [ ] `https://domainmu.com` terbuka dari HP memakai data seluler
- [ ] `https://domainmu.com/halaman-ngawur` hanya menampilkan 404 biasa, tanpa potongan kode
- [ ] `https://domainmu.com/.env` ditolak
- [ ] `http://IP_VPS:81` tidak bisa dibuka
- [ ] Bisa login di `/admin`, dan password admin sudah diganti
- [ ] Akun percobaan `user@admin.com` sudah dihapus dari panel
- [ ] `MAIL_*` di `src/.env` diisi SMTP sungguhan. Bawaannya Mailpit, jadi email tidak pernah sampai ke pengguna
- [ ] Kalau memakai login Google: `https://domainmu.com/auth/google/callback` sudah didaftarkan di Google Cloud Console

---

## Setelah website online

Perintah singkat seperti `dcu` hanya ada di laptop. Di VPS pakai perintah lengkapnya, dari folder proyek.

**Memasang versi terbaru:**

```bash
git pull
docker compose exec php composer install --no-dev --optimize-autoloader
docker compose exec php php artisan migrate --force
docker compose exec php php artisan optimize
docker compose restart php queue scheduler
```

**Setelah mengubah `src/.env`**, jalankan lagi dua perintah terakhir. Tanpa itu, nilai lama masih dipakai.

**Mencadangkan database:**

```bash
docker compose exec -T db sh -c 'exec mariadb-dump -uroot -p"$MARIADB_ROOT_PASSWORD" "$MARIADB_DATABASE"' > ~/cadangan-$(date +%F).sql
```

Salin hasilnya ke laptop. Cadangan yang hanya ada di VPS ikut hilang kalau VPS-nya bermasalah.

**Memperbarui NPM:**

```bash
cd ~/npm && docker compose pull && docker compose up -d
```

**Menambah proyek kedua di VPS yang sama:** ulangi langkah 6 dan 7 dengan port lain, misalnya `HTTP_PORT=8081`, `HTTPS_PORT=8444`, `DB_PORT_HOST=13307`, dan `MAILPIT_PORT=8026`.

---

## Cara C: domain sendiri tanpa VPS

Tunnel juga bisa memakai domainmu, dengan alamat yang tidak berubah. Laptop harus tetap menyala.

1. Pindahkan DNS domain ke Cloudflare seperti [langkah B2](#2-pindahkan-dns-domain-ke-cloudflare).
2. Ubah `src/.env` ke mode production seperti [langkah A2](#2-sembunyikan-detail-error).
3. Di dashboard Cloudflare, buka **Networking → Tunnels**, lalu **Create a tunnel**. Salin perintah pemasangan yang ditampilkan dan jalankan di WSL.
4. Pilih tunnel itu, buka **Routes → Add route → Published application**. Pilih domainmu, lalu isi **Service URL** dengan `https://localhost:443`.
5. Di **Additional application settings → TLS**, nyalakan **Disable TLS certificate verification**, karena sertifikatnya dari mkcert.

---

## Kalau ada masalah

| Gejala | Penyebab | Yang dilakukan |
|---|---|---|
| Domain tidak ditemukan | DNS belum menyebar | Cek dnschecker.org. Beberapa negara masih silang? Tunggu |
| dnschecker masih menampilkan IP lama | Nameserver belum pindah, atau A record salah | Cek jenis **NS** dulu, baru **A** |
| *Too many redirects* | Scheme di NPM `http`, atau mode SSL Cloudflare **Flexible** | Ubah scheme ke `https`, mode SSL ke **Full (strict)** |
| 502 Bad Gateway | NPM tidak bisa menghubungi proyek | `docker compose ps` di folder proyek. Nama di NPM harus `nama-proyek_nginx`, dan file override harus ada |
| Error 521 | Server menolak Cloudflare | Pastikan NPM menyala: `cd ~/npm && docker compose ps` |
| Error 522 | Server tidak menjawab | Buka port 80 dan 443 di firewall panel VPS |
| Error 525 atau 526 | Sertifikat di NPM belum ada, salah, atau kedaluwarsa | Terbitkan ulang di tab SSL |
| Sertifikat gagal diterbitkan | Domain belum mengarah ke VPS, port 80 tertutup, atau awan masih oranye | Ubah ke **DNS only**, cek dnschecker, lalu coba lagi |
| `port is already allocated` | Port 80/443 dipakai dua program | Pastikan `HTTP_PORT` dan `HTTPS_PORT` proyek sudah diubah |
| Perubahan `src/.env` tidak terasa | Konfigurasi masih tersimpan di cache | `docker compose exec php php artisan optimize`, lalu restart |
| Halaman 500 | Error aplikasi | `docker compose exec php sh -c 'tail -n 50 storage/logs/*.log'` |
| Tunnel menampilkan 502 | Proyek belum menyala | `dcu`, lalu buka `https://localhost` di laptop |

---

## Memindai celah dengan `ptt`

`ptt` adalah alat resmi [Pentest-Tools.com](https://pentest-tools.com) untuk mencari celah umum di website. Pemindaiannya dilakukan dari internet, jadi alamat `.test` di laptop tidak bisa dipindai.

> [!CAUTION]
> Pindai hanya website milikmu, atau yang pemiliknya memberi izin tertulis. Memindai website orang lain tanpa izin bisa berurusan dengan UU ITE.

**Pasang.** Cara resminya lewat Python, dan selalu mendapat versi terbaru:

```bash
sudo apt install pipx
pipx install pentesttools
pipx ensurepath        # lalu tutup dan buka lagi terminalnya
```

Atau pakai file yang ada di folder ini, yang dulu dibagikan di kelas. Versinya lebih lama dan belum dicocokkan dengan rilis resminya, jadi utamakan cara di atas.

```bash
cd ~/boilerplate/ptt
sudo apt install unzip
unzip ptt.zip
chmod +x main
sudo mv main /usr/local/bin/ptt
```

**Pakai:**

```bash
ptt run website_scanner domainmu.com
```

Itu pemindaian ringan yang gratis. Pemindaian mendalam butuh kunci API dari akun berbayar:

```bash
ptt --key KUNCI_API run website_scanner --scan_type deep domainmu.com
```

Kunci API sama rahasianya dengan password. Jangan ditulis di file yang di-commit.

---

## File di folder ini

| File | Isi |
|---|---|
| `cloudflared.deb` | cloudflared 2025.6.1 untuk Linux amd64, sama persis dengan rilis resmi Cloudflare |
| `ptt.zip` | Alat baris perintah Pentest-Tools.com untuk Linux amd64 |

`cloudflared.deb` disimpan untuk keadaan darurat, misalnya saat repo Cloudflare tidak bisa dibuka. Cloudflare hanya mendukung versi yang umurnya kurang dari setahun, jadi utamakan [cara pemasangan di atas](#1-pasang-cloudflared). Memasang dari file:

```bash
cd ~/boilerplate/ptt
sudo dpkg -i cloudflared.deb
cloudflared --version
```

---

## Menghapus cloudflared

```bash
sudo cloudflared service uninstall     # hanya kalau pernah memakai Cara C
sudo apt remove cloudflared
sudo rm -f /etc/apt/sources.list.d/cloudflared.list
sudo rm -rf ~/.cloudflared /etc/cloudflared
```

---

**Sumber resmi:** [Quick Tunnels](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/do-more-with-tunnels/trycloudflare/) · [Membuat tunnel](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/get-started/create-remote-tunnel/) · [Mode SSL Cloudflare](https://developers.cloudflare.com/ssl/origin-configuration/ssl-modes/) · [Nginx Proxy Manager](https://nginxproxymanager.com/guide/) · [Pentest-Tools CLI](https://pypi.org/project/pentesttools/)
