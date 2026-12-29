<div align="center">

```text
   ██████╗   ██████╗  ██╗ ██╗     ███████╗ ██████╗    ██████╗  ██╗      █████╗  ████████╗ ███████╗
   ██╔══██╗ ██╔═══██╗ ██║ ██║     ██╔════╝ ██╔══██╗   ██╔══██╗ ██║     ██╔══██╗ ╚══██╔══╝ ██╔════╝
   ██████╔╝ ██║   ██║ ██║ ██║     █████╗   ██████╔╝   ██████╔╝ ██║     ███████║    ██║    █████╗  
   ██╔══██╗ ██║   ██║ ██║ ██║     ██╔══╝   ██╔══██╗   ██╔═══╝  ██║     ██╔══██║    ██║    ██╔══╝  
   ██████╔╝ ╚██████╔╝ ██║ ███████╗ ███████╗ ██║  ██║  ██║      ███████╗ ██║  ██║    ██║    ███████╗
   ╚═════╝   ╚═════╝  ╚═╝ ╚══════╝ ╚══════╝ ╚═╝  ╚═╝  ╚═╝      ╚══════╝ ╚═╝  ╚═╝    ╚═╝    ╚══════╝
```

# Laravel Boilerplate, Web Programming 2026

🇮🇩 [Baca dalam Bahasa Indonesia](README.md) &nbsp;|&nbsp; 🇬🇧 **English**

### One command → Laravel 12 + Filament + Docker + HTTPS + a GitHub repo. Ready to code. ⚡

![Laravel](https://img.shields.io/badge/Laravel-12-FF2D20?style=for-the-badge&logo=laravel&logoColor=white)
![PHP](https://img.shields.io/badge/PHP-8.3-777BB4?style=for-the-badge&logo=php&logoColor=white)
![Filament](https://img.shields.io/badge/Filament-3.3-F59E0B?style=for-the-badge)
![MariaDB](https://img.shields.io/badge/MariaDB-10.11-003545?style=for-the-badge&logo=mariadb&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![WSL](https://img.shields.io/badge/WSL2-Ubuntu-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![GitHub](https://img.shields.io/badge/GitHub-Auto_Repo-181717?style=for-the-badge&logo=github)

</div>

---

> **Language note.** This project was made for a web programming course in Indonesia. The terminal messages, the generated pages, and the [documentation site](https://illhammf.github.io/boilerplate/) are in Indonesian. This README covers everything you need to use it in English, and the most common messages are [translated below](#terminal-messages-in-english).

## 📊 Repository Stats

| Metric | Value |
|---|---|
| 👀 Views | ![Views](https://img.shields.io/endpoint?style=flat-square&url=https://raw.githubusercontent.com/illhammf/boilerplate/stats/views.json) |
| 🙋 Unique Views | ![Unique Views](https://img.shields.io/endpoint?style=flat-square&url=https://raw.githubusercontent.com/illhammf/boilerplate/stats/unique_views.json) |
| 📦 Clones | ![Clones](https://img.shields.io/endpoint?style=flat-square&url=https://raw.githubusercontent.com/illhammf/boilerplate/stats/clones.json) |
| 👤 Unique Clones | ![Unique Clones](https://img.shields.io/endpoint?style=flat-square&url=https://raw.githubusercontent.com/illhammf/boilerplate/stats/unique_clones.json) |
| ⭐ Stars | ![Stars](https://img.shields.io/github/stars/illhammf/boilerplate?style=flat-square) |
| 🍴 Forks | ![Forks](https://img.shields.io/github/forks/illhammf/boilerplate?style=flat-square) |
| 🐞 Open Issues | ![Issues](https://img.shields.io/github/issues/illhammf/boilerplate?style=flat-square) |
| 🕒 Last Commit | ![Last Commit](https://img.shields.io/github/last-commit/illhammf/boilerplate?style=flat-square) |
| 🔄 Stats Updated | ![Updated](https://img.shields.io/endpoint?style=flat-square&url=https://raw.githubusercontent.com/illhammf/boilerplate/stats/updated.json) |

---

## 📖 Contents

1. [About & Quick Start](#-about--quick-start)
2. [Features](#-features)
3. [Architecture](#-architecture)
4. [First-Time Setup](#%EF%B8%8F-first-time-setup)
5. [Using `start.sh`](#-using-startsh)
6. [Why It Works This Way](#-why-it-works-this-way)
7. [Folder Layout](#%EF%B8%8F-folder-layout)
8. [Shortcut Commands](#-shortcut-commands)
9. [Building a CRUD Feature](#-building-a-crud-feature)
10. [Database, Email & Xdebug](#%EF%B8%8F-database-email--xdebug)
11. [Google Login](#-google-login)
12. [Troubleshooting](#-troubleshooting)
13. [FAQ](#-faq)
14. [Security](#-security)
15. [macOS](#-macos)

---

## 💡 About & Quick Start

You should not have to spend an afternoon configuring a server before writing your first line of code. One command creates the project folder, an HTTPS certificate, the Docker containers, the dependencies, the database, and a GitHub repository, then opens VS Code. If a step fails, you are told which one and how to continue.

Once the [first-time setup](#%EF%B8%8F-first-time-setup) is done:

```bash
cd ~/boilerplate
./start.sh my_shop
```

Answer one question (**private** or **public** repo), click **Yes** when Windows asks for permission, and wait. Then open `https://my-shop.test`. The home page walks you through what to do next and ticks off each step as you finish it.

> Have a project created **before 29 December 2026**? Its database is still wiped every time it starts. See [how to fix it](CHANGELOG.md#proyek-yang-sudah-telanjur-dibuat) (in Indonesian). In short: back up the database, put a `#` in front of `php artisan project:init` in that project's `php/docker-entrypoint.sh`, then run `docker compose up -d --build`.

---

## ✨ Features

| | Feature | What it means |
|---|---|---|
| 🚀 | **One question** | Every check and prompt happens at the start, so you can walk away afterwards |
| ⏯️ | **Resumable** | Lost your connection halfway? Run the same command again. Finished steps are not repeated |
| 💾 | **Your data stays** | The database is only seeded when it is empty. `dcbackup` and `dcrestore` are included |
| 🧭 | **A home page that guides you** | Shows the next step, the command for it, and what is already done |
| 🐳 | **Docker, ready to go** | Nginx, PHP 8.3-FPM, MariaDB 10.11, a queue worker, a scheduler, and a mail inbox |
| 🔒 | **Local HTTPS** | Certificates from `mkcert`, so `https://my-shop.test` opens without a warning |
| 🧰 | **Laravel 12 + Filament 3** | An admin panel at `/admin` with roles, permissions, and an activity log |
| 🔑 | **Google login** | Already built in. It appears once you add two keys |
| 📬 | **Mailpit** | Every test email lands in `localhost:8025` and never reaches a real person |
| 🛡️ | **Secure from the start** | Random passwords per project, ports open only to your laptop, security headers, `dcaudit` |
| 🐙 | **Automatic GitHub repo** | The token is checked up front, then the repo is created, committed, and pushed |
| ✅ | **Tests included** | `dct` runs the test suite without touching your data |

---

## 🧱 Architecture

```text
 Browser (Windows)                                        Navicat / DBeaver
      │  https://my-shop.test                                    │ 127.0.0.1:13306
      ▼                                                          ▼
 ┌──────────────────────────── Docker Compose ─────────────────────────────┐
 │  ┌─────────┐  fastcgi   ┌───────────┐       SQL        ┌─────────────┐  │
 │  │  nginx  │ ─────────▶ │    php    │ ───────────────▶ │     db      │  │
 │  │ 80, 443 │            │  Laravel  │                  │  MariaDB    │  │
 │  └─────────┘            └─────┬─────┘                  └──────▲──────┘  │
 │                               │ email                         │         │
 │  ┌─────────┐            ┌─────▼─────┐      ┌───────────┐      │         │
 │  │  queue  │            │  mailpit  │      │ scheduler │      │         │
 │  │  jobs   │            │   8025    │      │   cron    │      │         │
 │  └────┬────┘            └───────────┘      └─────┬─────┘      │         │
 │       └──────────────────────────────────────────┴────────────┘         │
 └─────────────────────────────────────────────────────────────────────────┘
```

| Part | Details |
|---|---|
| Framework | Laravel 12, PHP 8.3 (FPM) |
| Admin panel | Filament 3 with Shield (roles and permissions) and Logger (activity log) |
| Database | MariaDB 10.11, reachable from your laptop on port `13306` |
| Web server | Nginx + HTTPS (`mkcert`), uploads up to 20 MB |
| Jobs and schedule | `queue` and `scheduler` containers, started automatically |
| Test email | Mailpit at `http://localhost:8025` |
| Environment | WSL2 (Ubuntu), Docker Compose v2, Visual Studio Code |
| Defaults | `APP_LOCALE=id`, time zone `Asia/Jakarta`. Change both in `src/.env` |

---

# 🛠️ First-Time Setup

You do this **once per computer**. On a Mac, skip to [macOS](#-macos).

**Before you start:** use a stable connection with plenty of data, and install [Docker Desktop](https://www.docker.com), [Visual Studio Code](https://code.visualstudio.com/download) with the **WSL** extension, and a database client such as Navicat or [DBeaver](https://dbeaver.io).

### 1. Turn on WSL2

1. Open **Settings → System → Optional Features → More Windows Features**.
2. Tick **Virtual Machine Platform** and **Windows Subsystem for Linux**, then restart.
3. In **PowerShell (Run as Administrator)**:

    ```powershell
    wsl --set-default-version 2
    ```

4. Install **Ubuntu** from the Microsoft Store and open it once.

### 2. Configure WSL

In Ubuntu, open `sudo nano /etc/wsl.conf` and paste:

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

Restart WSL from **PowerShell**, not from Ubuntu:

```powershell
wsl --shutdown
```

<details>
<summary>🔎 <b>What these settings do</b></summary>

| Line | Purpose |
|---|---|
| `default=root` | You log in as root. Projects are created in `/root/perkuliahan/` |
| `generateHosts=false` | WSL stops overwriting `/etc/hosts`, so your `.test` domains survive a restart |
| `root=/` | Your Windows drive appears as `/c` instead of `/mnt/c`. The script supports both |
| `interop` and `appendWindowsPath` | Lets WSL call `powershell.exe` and `code` from Windows |

</details>

### 3. Install the tools

```bash
apt update && apt upgrade -y
apt install git curl mkcert jq openssl zsh -y
mkcert -install
```

In Docker Desktop, open **Settings → Resources → WSL integration** and enable Ubuntu.

Now tell **Windows** to trust your local certificates. From Ubuntu:

```bash
cp "$(mkcert -CAROOT)/rootCA.pem" /c/Users/Public/rootCA.crt
```

Then from **PowerShell (Run as Administrator)**:

```powershell
certutil -addstore -f ROOT C:\Users\Public\rootCA.crt
```

Close every browser window and open it again. Copy only `rootCA.pem`. **Never** copy `rootCA-key.pem`.

### 4. Set up Git and SSH

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
ssh-keygen -t ed25519 -C "you@example.com"
cat ~/.ssh/id_ed25519.pub
```

Paste the key into GitHub under **Settings → SSH and GPG keys → New SSH key**, then check it:

```bash
ssh -T git@github.com
```

### 5. Clone this repository and add a token

```bash
cd ~
git clone https://github.com/illhammf/boilerplate.git
cd boilerplate
nano .github-token
```

Create the token at [github.com/settings/tokens](https://github.com/settings/tokens) with **Generate new token (classic)** and the `repo` scope. Add `delete_repo` only if you plan to use `delete-repo.sh`. Give it an expiry date: when it expires, `start.sh` asks for a new one.

> 🚨 **A token is as powerful as a password.** The file is already in `.gitignore`. Never send it to anyone.
>
> Don't want a GitHub repo? Skip the token and choose option 3 when asked.

---

# 🚀 Using `start.sh`

```bash
cd ~/boilerplate
./start.sh my_shop
```

Names are cleaned up for you: `My_Shop 2` becomes `my-shop-2`, with the domain `https://my-shop-2.test`. The project goes in `~/perkuliahan/<name>`. To use another folder, set `PROJECTS_DIR`:

```bash
PROJECTS_DIR=~/projects ./start.sh my_shop
```

A finished project is never overwritten.

### What you will be asked

| You see | What to do |
|---|---|
| `Repo GitHub ... mau dibuat seperti apa?` | `1` private (the default, just press Enter), `2` public, or `3` keep it on this laptop |
| **A Windows permission window** | Click **Yes**. It adds your domain to the Windows hosts file. It sometimes opens behind other windows |

You are only asked for a GitHub token if none is saved or it has expired. If another project is running, you are asked before it is stopped.

### Options

| Option | Effect |
|---|---|
| `--private` / `--public` | Create the repo without asking |
| `--tanpa-github` | No GitHub repo |
| `-y`, `--yes` | Ask nothing (private repo) |
| `--tanpa-docker` | Create the files only, start nothing |
| `--tanpa-hosts` | Leave the hosts files alone |
| `--tanpa-editor` | Don't open VS Code at the end |
| `--help` | Show the help text |

*Tanpa* means "without".

### The six stages

```text
./start.sh my_shop
   │
   ├─ 1. 🔍 Check the laptop    tools, ports, repo choice, GitHub token  ← every question is here
   ├─ 2. 📁 Create the files    template, random passwords, HTTPS certificate, shortcuts
   ├─ 3. 🌐 Register the domain WSL and Windows hosts files              ← Windows permission window
   ├─ 4. 🐳 Start the app       build → composer → containers → wait until the site answers
   ├─ 5. 🐙 Save to GitHub      create repo → README → commit → push
   └─ 6. 🏁 Done                open VS Code, show the addresses and admin account
```

> ⏳ The first project takes **5 to 20 minutes** because the images have to be built. Later ones take about **2 to 3 minutes**.

**Interrupted?** Run the same command again. It continues from the step that did not finish and keeps the same passwords.

### When it is done

| Address | What is there |
|---|---|
| `https://my-shop.test` | Your site, with a guide to the next steps |
| `https://my-shop.test/admin` | The admin panel |
| `http://localhost:8025` | Email sent by the app |

Sign in as `admin@admin.com`. The password is **random for each project**. It is shown in the summary, and `dcinfo` shows it again.

### Terminal messages in English

| Message | Meaning |
|---|---|
| ✅ `Berhasil` | Success |
| ⏳ `Masih berproses` | The containers are up, but the site has not answered yet. Run `dcl` to follow the log |
| ❌ `Gagal` | This step failed. Your files are still there. Read the message, then run the same command again |
| ✍️ `Perlu manual` | The Windows hosts file was not changed. Add `127.0.0.1 my-shop.test` yourself |
| ➖ `Dilewati` | Skipped, as you asked |
| `Lanjutkan? (y/n)` | Continue? |
| `Dibatalkan` | Cancelled, nothing was changed |

---

# 🧠 Why It Works This Way

Several of these decisions came from failures that really happened.

| Decision | The problem it solves |
|---|---|
| **All checks and questions come first** | A bad token or a busy port shows up in seconds, not after a ten-minute build |
| **The database is only seeded when empty** | It used to be wiped on every start. Now your data stays until you run `dci` yourself |
| **`composer install` runs before PHP starts** | An interrupted install used to leave a half-finished `vendor/` and a **502 Bad Gateway** |
| **Composer retries three times and keeps its downloads** | WSL networking is often slow, and the next project does not need to download everything again |
| **It waits for `/admin/login` to answer** | A running container does not mean the app is ready |
| **Backup DNS through `1.1.1.1`** | GitHub stays reachable when WSL's DNS stops working |
| **The token is never a command argument** | Other programs can read arguments with `ps`. The token is not written to `.git/config` either |
| **An existing repo is never pushed to** | If the name is taken, that stage stops and the old repo is left alone |
| **Nginx can only see the `public` folder** | `src/.env` and your code are out of reach, even if the configuration is wrong |
| **Tests ignore cached configuration** | Otherwise, running tests after `project:cache` would wipe your real database |

---

# 🗂️ Folder Layout

```text
~/boilerplate/
├── start.sh                 # creates projects
├── start_mac.sh             # macOS: installs the tools, then runs start.sh
├── lib/                     # the parts of start.sh
├── shell/aliases.zsh        # dcu, dca, dcp, and the other shortcuts
├── tests/run.sh             # tests for start.sh
├── delete-repo.sh           # deletes GitHub repos by name prefix
├── docker-cleanup.sh        # ⚠️ deletes EVERYTHING in Docker on this machine
├── ptt/                     # hosting guide: Cloudflare, Nginx Proxy Manager
└── template/                # what every new project is made from
```

```text
~/perkuliahan/my-shop/
├── src/                     # the Laravel app, where you work
├── php/  nginx/  db/        # server configuration
├── cadangan/                # database backups (not committed)
├── .env                     # passwords and ports (not committed)
├── .env.example             # the same file without passwords (committed)
├── docker-compose.yml
└── README.md                # generated, with instructions for your teammates
```

---

# ⚡ Shortcut Commands

These are installed for Zsh. If they are not recognised yet, run `exec zsh`. Use them from inside a project folder.

| Command | What it does |
|---|---|
| `dcu` / `dcd` | Start / stop the project. Your data stays |
| `dcinfo` | Addresses, admin account, database password, and container status |
| `dcl` | Follow the PHP log. For another service: `dcl nginx`, `dcl queue` |
| `dca <command>` | Run `php artisan` in the container, for example `dca migrate` |
| `dcm <Model>` | Create a model, migration, seeder, and controller |
| `dcf <Model>` | Create an admin page from the table's columns (after `dca migrate`) |
| `dcr <Model>` | Delete every file that belongs to a model. It lists them first |
| `dct` | Run the tests without touching your data |
| `dcbackup` | Save the database to `cadangan/` |
| `dcrestore <file>` | Restore the database from a backup |
| `dcaudit` | Look for packages with known vulnerabilities |
| `dci` | ⚠️ **Wipe** the database and seed it again (asks first) |
| `dcp "message"` | Commit, pull, and push. Refuses to commit secrets |
| `dchelp` | Show this list in the terminal |

---

# 🔁 Building a CRUD Feature

```text
dcm Product             →  create the model, migration, seeder, and controller
(add columns in src/database/migrations/..._create_products_table.php)
(list the same columns in $fillable, in src/app/Models/Product.php)
dca migrate             →  create the table
dcf Product             →  create the admin page from the table's columns
dca project:update      →  create the permissions for the new page
dcp "add products"      →  save to GitHub
```

Made a mistake? Run `dca migrate:rollback`, then `dcr Product`.

---

# 🗄️ Database, Email & Xdebug

| Field | Value |
|---|---|
| Host | `127.0.0.1` |
| Port | `13306` |
| User | `laravel` |
| Password | run `dcinfo` (random for each project) |
| Database | the project name, for example `my-shop` |

Stopping and starting a project, restarting your laptop, `dca migrate`, and `dct` all keep your data. Only `dci` wipes it, and it asks first.

**Email.** Everything the app sends stops at `http://localhost:8025`, so it is safe to try password resets and notifications.

**Xdebug.** Set `XDEBUG=true` in the project's root `.env` (not `src/.env`), then run `dcu`. It listens on port 9003.

---

# 🔑 Google Login

The **Masuk dengan Google** button is already built and appears once you add two keys.

1. In the [Google Cloud Console](https://console.cloud.google.com/apis/credentials), create an **OAuth client ID** of type **Web application**.
2. Under **Authorized redirect URIs**, add `https://localhost/auth/google/callback`.
3. Copy the keys into `src/.env`:

    ```env
    GOOGLE_CLIENT_ID=...
    GOOGLE_CLIENT_SECRET=...
    ```

4. Open **`https://localhost/admin/login`**, not the `.test` address. Google does not accept `.test` domains.

New Google accounts get the `user` role and cannot open the panel until you give that role permissions in the **Peran** (Roles) menu.

---

# 🩺 Troubleshooting

Start with `dcinfo` to see which container is down, and `dcl` to read the PHP log.

| Problem | Fix |
|---|---|
| **502 Bad Gateway** | PHP is still starting. Run `dcl` and wait for `Ready to serve!` |
| **`port is already allocated`** | Another project is running. Run `dcd` in its folder. If no container uses the port, close XAMPP, Laragon, or IIS |
| **The `.test` domain does not open** | Add `127.0.0.1 my-shop.test` to `C:\Windows\System32\drivers\etc\hosts`, using Notepad as Administrator |
| **The browser says the site is not secure** | Repeat the `certutil` step in [Install the tools](#3-install-the-tools), then close every browser window |
| **403 in the admin panel** | The account has no permissions yet. Sign in as admin and open the **Peran** (Roles) menu |
| **Composer failed three times** | Your connection or DNS is slow. Check `curl -I https://repo.packagist.org`, then run the same command again |
| **GitHub rejected the token (401)** | Create a new classic token with the `repo` scope and save it in `~/boilerplate/.github-token` |
| **The first commit failed** | Set `user.name` and `user.email` as in [Set up Git and SSH](#4-set-up-git-and-ssh), then run the same command again |
| **`dcp` asks for a password** | Switch to SSH: `git remote set-url origin git@github.com:USERNAME/my-shop-2026.git` |
| **`dcu` is not recognised** | Run `exec zsh` |

Still stuck? [Open an issue](https://github.com/illhammf/boilerplate/issues) with the command you ran and the full error. Remove any passwords or tokens first.

---

# ❓ FAQ

**Can I have several projects?**
Yes, but only one can run at a time because they share the same ports. Run `dcd` in one, then `dcu` in the other.

**I forgot the admin password.**
`dcinfo` shows the original one. If you changed it in the panel, click **Lupa kata sandi?** (Forgot password?) on the login page and open the email at `http://localhost:8025`.

**How does a teammate run my project?**
The README inside each project has the steps. Their passwords will differ from yours, and that is intentional.

**Does updating the boilerplate change my existing projects?**
Only the shortcut commands. The projects themselves are not touched.

**Can I put this straight on a server?**
Not as is. This setup is for a laptop. The [hosting guide](ptt/Readme.md) (in Indonesian) covers a temporary Cloudflare tunnel for demos, and a VPS with Cloudflare and Nginx Proxy Manager.

---

# 🔐 Security

Handled for you:

- Database and admin passwords are **random** for each project and stored in a `.env` file that only you can read.
- The site, the database, and Mailpit are reachable **only from your laptop**, not from others on the same WiFi.
- `start.sh` and `dcp` both refuse to commit `.env` files, tokens, and certificates.
- Uploaded files are never run as PHP. HTML and SVG uploads are downloaded instead of displayed.
- Only accounts with permissions can open the panel, and only a `super_admin` can promote another `super_admin`.

Still up to you:

- Never share your GitHub token. If it leaks, delete it on GitHub and create a new one.
- Choose **private** if the project contains other people's data.
- Run `dcaudit` about once a month. If it finds something, run `docker compose exec php composer update`, then `dct`.
- Be careful who you allow to manage **Peran** (Roles).

---

# 🍎 macOS

```sh
./start_mac.sh my_shop
```

This asks before installing anything that is missing (Homebrew, Docker Desktop, mkcert), then runs the same `start.sh`. The options and shortcuts are the same.

> The scripts pass their checks on bash 3.2, the version that ships with macOS, but **they have not been tried on a real Mac yet**. If something breaks, please [open an issue](https://github.com/illhammf/boilerplate/issues).

---

<div align="center">

**That's it. Go build something!** 💻🔥

> "Consistency beats talent when talent doesn't show up."

Made with ❤️ by **Ilham** · Web Programming 2026

</div>
