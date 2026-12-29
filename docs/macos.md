# Pengguna macOS

```bash
cd ~/boilerplate
./start_mac.sh nama-proyek
```

Script ini memeriksa Homebrew, Docker Desktop, dan mkcert. Yang belum ada dipasang setelah kamu menyetujuinya. Setelah itu, `start.sh` yang sama dengan versi WSL dijalankan, jadi semua opsi, perintah singkat, dan isi proyeknya juga sama.

!!! warning "Belum dicoba di Mac sungguhan"
    Script ini sudah lolos uji di bash 3.2, versi bawaan macOS, tetapi belum pernah dijalankan di Mac. Kalau ada yang tidak berfungsi, [buka issue](https://github.com/illhammf/boilerplate/issues) dan sertakan pesan error-nya.

## Sebelum menjalankan

- [Isi identitas Git](installation.md#7-isi-identitas-git).
- [Hubungkan SSH ke GitHub](installation.md#8-hubungkan-ssh-ke-github) dan [simpan token](installation.md#10-simpan-token-github) kalau mau membuat repo.
- Siapkan password Mac kamu. macOS memintanya saat sertifikat dipasang dan saat domain ditambahkan ke `/etc/hosts`.

## Perbedaan dengan WSL

| Bagian | WSL | macOS |
|---|---|---|
| Folder proyek | `/root/perkuliahan/` | `/Users/namamu/perkuliahan/` |
| Pendaftaran domain | Hosts WSL dan Windows | Hanya `/etc/hosts` |
| Sertifikat HTTPS | Perlu [didaftarkan ke Windows](installation.md#5-percayakan-sertifikat-ke-windows) | Otomatis dipercaya setelah `mkcert -install` |

## Proyek dari versi lama

`start_mac.sh` sebelum 29 Desember 2026 selalu membuat repo **public** dan ikut mengirim `.env` serta kunci sertifikat. Kalau kamu pernah memakainya, jalankan dari folder proyek itu:

```bash
printf '%s\n' '.env' 'nginx/ssl/' >> .gitignore
git rm -r --cached .env nginx/ssl
git commit -am "jangan simpan env dan sertifikat"
git push
```

Lalu ubah repo menjadi private lewat **Settings → General → Danger Zone**. File yang sudah terkirim tetap ada di riwayat commit.
