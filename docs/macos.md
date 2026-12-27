# Pengguna macOS

macOS memakai script terpisah:

```bash
cd ~/boilerplate
./start_mac.sh nama-proyek
```

Script ini memasang sendiri alat yang belum ada: Homebrew, Docker Desktop, Docker Compose, mkcert, Zsh, Oh My Zsh, dan tema Powerlevel10k. Tema di `~/.zshrc` juga ikut diganti, jadi cadangkan file itu kalau kamu sudah mengaturnya.

!!! danger "Repo dibuat public dan kunci sertifikat ikut ter-commit"
    `start_mac.sh` selalu membuat repo **public** tanpa bertanya, dan `.gitignore` yang dibuatnya hanya berisi `db/data`. Akibatnya `.env` di root dan `nginx/ssl/` ikut terkirim.

    Setelah proyek jadi, jalankan dari folder proyek:

    ```bash
    printf '%s\n' '.env' 'nginx/ssl/' >> .gitignore
    git rm -r --cached .env nginx/ssl
    git commit -am "jangan simpan env dan sertifikat"
    git push
    ```

    Lalu ubah repo menjadi private lewat **Settings → General → Danger Zone**. File yang sudah terkirim tetap ada di riwayat commit.

## Sebelum menjalankan

- Tulis nama proyek dengan huruf kecil dan tanda hubung. Script ini tidak merapikan nama.
- [Hubungkan SSH ke GitHub](installation.md#8-hubungkan-ssh-ke-github), karena push dilakukan lewat SSH.
- Nyalakan Docker Desktop sampai statusnya siap.

## Perbedaan dengan versi WSL

| Bagian | WSL (`start.sh`) | macOS (`start_mac.sh`) |
|---|---|---|
| Folder proyek | `/root/perkuliahan/` | `~/perkuliahan/` |
| Nama proyek | Dirapikan otomatis | Dipakai apa adanya |
| Pembuatan repo | Ditanyakan, private secara bawaan | Selalu dibuat, public |
| Remote | HTTPS | SSH |
| `.env.example` dan README proyek | Dibuat | Tidak dibuat |
| Saklar Xdebug | `.env` di root | `src/.env` |

## Perbedaan perintah

| Perintah | Di macOS |
|---|---|
| `dcm Produk` | Langsung mencoba membuat Filament resource juga, padahal tabelnya belum ada |
| `dcf` | Tidak tersedia. Pakai `dcv Produk` setelah `dca migrate` |
| `dcr Produk` | Menghapus tanpa konfirmasi, dan file migration harus dihapus sendiri |
| `dcp "pesan"` | Tidak melakukan `git pull` lebih dulu |

`dcu`, `dcd`, `dca`, dan `dci` bekerja dengan tujuan yang sama. [Database juga dikosongkan](database.md#mempertahankan-data) setiap kontainer PHP menyala.
