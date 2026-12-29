# Siapkan laptop

Halaman ini cukup diikuti **satu kali** per laptop. Setelah selesai, membuat proyek baru hanya butuh satu perintah.

!!! warning "Sebelum mulai"
    - Jangan memakai jaringan kampus Esa Unggul (WiFi maupun LAN). Pakai koneksi yang stabil.
    - Siapkan kuota yang cukup, karena WSL, Docker, dan image-nya berukuran besar.
    - Pengguna macOS cukup mengikuti langkah 7 sampai 10, lalu membuka halaman [Pengguna macOS](macos.md).

<div class="bp-check" data-key="persiapan" markdown="1">

- [ ] [Pasang aplikasi di Windows](#1-pasang-aplikasi-di-windows)
- [ ] [Aktifkan WSL2 dan Ubuntu](#2-aktifkan-wsl2-dan-ubuntu)
- [ ] [Atur wsl.conf](#3-atur-wslconf)
- [ ] [Pasang paket di Ubuntu](#4-pasang-paket-di-ubuntu)
- [ ] [Percayakan sertifikat ke Windows](#5-percayakan-sertifikat-ke-windows)
- [ ] [Pasang Zsh](#6-pasang-zsh)
- [ ] [Isi identitas Git](#7-isi-identitas-git)
- [ ] [Hubungkan SSH ke GitHub](#8-hubungkan-ssh-ke-github)
- [ ] [Clone boilerplate](#9-clone-boilerplate)
- [ ] [Simpan token GitHub](#10-simpan-token-github)

</div>

## 1. Pasang aplikasi di Windows

| Aplikasi | Dipakai untuk |
|---|---|
| [Docker Desktop](https://www.docker.com) | Menjalankan Nginx, PHP, dan MariaDB |
| [Visual Studio Code](https://code.visualstudio.com/download) | Menulis kode. Pasang juga extension **WSL** |
| Navicat 17 atau [DBeaver](https://dbeaver.io) | Melihat isi database |

## 2. Aktifkan WSL2 dan Ubuntu

WSL menjalankan Linux di dalam Windows. `start.sh` ditulis untuk Linux, jadi semua perintah nantinya dijalankan dari sini.

1. Buka **Settings → System → Optional features → More Windows features**.
2. Centang **Virtual Machine Platform** dan **Windows Subsystem for Linux**.
3. Restart laptop.
4. Buka PowerShell sebagai Administrator, lalu jadikan WSL2 sebagai bawaan:

    ```powershell
    wsl --set-default-version 2
    ```

5. Pasang **Ubuntu** dari Microsoft Store, lalu buka sampai selesai membuat pengguna.

**Periksa:** perintah berikut di PowerShell harus menampilkan Ubuntu dengan `VERSION` 2.

```powershell
wsl -l -v
```

## 3. Atur wsl.conf

Di terminal Ubuntu, buka file konfigurasinya:

```bash
sudo nano /etc/wsl.conf
```

Isi dengan:

```ini
[network]
generateResolvConf=false
generateHosts=false
hostname=DemoHost

[boot]
systemd=true
command=service docker start

[user]
default=root

[automount]
enabled=true
root=/
options="metadata,uid=1003,gid=1003,umask=077,fmask=11,case=off"
mountFsTab=true

[interop]
enabled=true
appendWindowsPath=true
```

Simpan dengan `Ctrl+O` lalu Enter, dan keluar dengan `Ctrl+X`. Terapkan dari **PowerShell**, bukan dari Ubuntu:

```powershell
wsl --shutdown
```

??? info "Arti baris yang penting"
    | Baris | Fungsinya |
    |---|---|
    | `default=root` | Kamu masuk sebagai root, karena proyek dibuat di `/root/perkuliahan` |
    | `generateHosts=false` | Domain `.test` di `/etc/hosts` tidak terhapus saat WSL restart |
    | `generateResolvConf=false` | WSL tidak membuat ulang `/etc/resolv.conf`, jadi pengaturan DNS dikelola sendiri |
    | `root=/` | Drive C muncul sebagai `/c`, bukan `/mnt/c` |
    | `appendWindowsPath=true` | Ubuntu bisa memanggil `code` dan `powershell.exe` milik Windows |

**Periksa:** buka Ubuntu lagi. Hasilnya harus `root`.

```bash
whoami
```

## 4. Pasang paket di Ubuntu

```bash
apt update && apt upgrade -y
apt install git curl mkcert jq openssl -y
mkcert -install
```

Nyalakan Docker Desktop, lalu buka **Settings → Resources → WSL integration** dan aktifkan untuk Ubuntu.

**Periksa:** setiap baris harus menampilkan lokasi atau versi, tanpa pesan `not found`.

```bash
which git docker mkcert curl
docker compose version
```

Daftar ini sama dengan yang diperiksa `start.sh`. Perintah `code` tidak wajib, tetapi tanpa itu VS Code tidak terbuka otomatis. Kalau `which code` tidak menampilkan apa pun, ikuti [perbaikan perintah code](troubleshooting.md#perintah-code-tidak-ditemukan).

## 5. Percayakan sertifikat ke Windows

`mkcert` di Ubuntu membuat otoritas sertifikat (CA) sendiri. Browser di Windows belum mengenal CA itu, jadi perlu didaftarkan supaya `https://` tidak memunculkan peringatan.

Salin sertifikat CA dari Ubuntu ke Windows:

```bash
cp "$(mkcert -CAROOT)/rootCA.pem" /c/Users/Public/rootCA.crt
```

Lalu daftarkan dari PowerShell **sebagai Administrator**:

```powershell
certutil -addstore -f ROOT C:\Users\Public\rootCA.crt
```

Tutup semua jendela browser, lalu buka lagi.

!!! danger "Jangan salin rootCA-key.pem"
    File itu adalah kunci privat CA. Siapa pun yang memilikinya bisa membuat sertifikat palsu yang dipercaya laptopmu. Yang disalin hanya `rootCA.pem`.

## 6. Pasang Zsh

Perintah singkat seperti `dcu` berjalan di Zsh, dan `start.sh` membukanya di akhir proses.

```bash
apt install zsh -y
```

??? tip "Opsional: Oh My Zsh dan plugin"
    ```bash
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    ```

    Setelah Oh My Zsh terbuka, jalankan:

    ```bash
    git clone https://github.com/zsh-users/zsh-autosuggestions $ZSH_CUSTOM/plugins/zsh-autosuggestions
    git clone https://github.com/zsh-users/zsh-syntax-highlighting $ZSH_CUSTOM/plugins/zsh-syntax-highlighting
    nano ~/.zshrc
    ```

    Ubah `plugins=(git)` menjadi `plugins=(git zsh-autosuggestions zsh-syntax-highlighting)`, lalu jalankan `source ~/.zshrc`.

## 7. Isi identitas Git

Git menolak membuat commit tanpa nama dan email. Akibatnya, push pertama juga gagal.

```bash
git config --global user.name "Nama Kamu"
git config --global user.email "emailkamu@gmail.com"
```

## 8. Hubungkan SSH ke GitHub

```bash
ssh-keygen -t ed25519 -C "emailkamu@gmail.com"
cat ~/.ssh/id_ed25519.pub
```

Salin hasilnya, lalu tempel di GitHub lewat **Settings → SSH and GPG keys → New SSH key**.

**Periksa:** jawabannya harus menyapa dengan username kamu.

```bash
ssh -T git@github.com
```

## 9. Clone boilerplate

```bash
cd ~
git clone https://github.com/illhammf/boilerplate.git
cd boilerplate
```

## 10. Simpan token GitHub

Token dipakai `start.sh` untuk membuat repo atas namamu. Lewati langkah ini kalau kamu hanya mau bekerja secara lokal.

1. Buka [halaman token classic](https://github.com/settings/tokens), lalu pilih **Generate new token (classic)**.
2. Beri nama, misalnya `INITSCRIPT`.
3. Centang scope `repo`. Scope `delete_repo` hanya perlu kalau kamu mau memakai `delete-repo.sh`.
4. Pilih masa berlaku. Kalau token kedaluwarsa, `start.sh` akan meminta yang baru, jadi kamu tidak harus memilih **No expiration**.
5. Simpan tokennya:

    ```bash
    nano ~/boilerplate/.github-token
    ```

Username tidak perlu diisi. Script mengambilnya dari pemilik token, lalu menyimpannya di `.github-user`.

!!! danger "Token setara dengan password"
    Jangan mengirimnya ke siapa pun atau memasukkannya ke commit. `.github-token` dan `.github-user` sudah ada di `.gitignore`. Kalau token bocor, hapus di GitHub, lalu buat yang baru.

Laptopmu siap. Lanjut ke [Buat proyek](membuat-proyek.md).
