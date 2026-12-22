# Khylo Server: install and run it

Khylo Server is the part of Khylo that lives on your own hardware. It keeps your library (movies, shows, music,
audiobooks, books, comics, podcasts, photos, DVDs and live TV), fetches artwork and details, converts video when a
screen can't play it directly, and streams to the Khylo apps on your TVs, phones and browsers. Nothing is sent to a
Khylo cloud, and there is no account to create with us.

This guide covers every way to run it.

<!-- khylo-downloads:all -->
<h2 align="center">Download</h2>

<h3 align="center"><a href="https://github.com/khylo-org/khylo/tree/main/Stable">Stable</a> &nbsp;·&nbsp; <a href="https://github.com/khylo-org/khylo/tree/main/Dev">Dev</a></h3>

<p align="center"><b>Stable</b> is the finished, tested release: the one to install.<br><b>Dev</b> is every build as soon as it is made, with the newest changes.</p>

<p align="center">There is no finished stable release yet, so Stable is empty for now. Dev has the latest.</p>

<h2 align="center">Install guides</h2>

<h3 align="center"><a href="https://github.com/khylo-org/khylo/blob/main/Install/windows.md">Windows</a> &nbsp;·&nbsp; <a href="https://github.com/khylo-org/khylo/blob/main/Install/mac.md">Mac</a> &nbsp;·&nbsp; <a href="https://github.com/khylo-org/khylo/blob/main/Install/linux.md">Linux</a> &nbsp;·&nbsp; <a href="https://github.com/khylo-org/khylo/blob/main/Install/proxmox.md">Proxmox</a> &nbsp;·&nbsp; <a href="https://github.com/khylo-org/khylo/blob/main/Install/docker.md">Docker</a> &nbsp;·&nbsp; <a href="https://github.com/khylo-org/khylo/blob/main/Install/android-tv.md">Android TV</a> &nbsp;·&nbsp; <a href="https://github.com/khylo-org/khylo/blob/main/Install/windows-app.md">Windows app</a></h3>

<h2 align="center">Code</h2>

<h3 align="center"><a href="https://github.com/khylo-org/khylo-server">Server</a> &nbsp;·&nbsp; <a href="https://github.com/khylo-org/khylo-web">Web app</a> &nbsp;·&nbsp; <a href="https://github.com/khylo-org/khylo-androidtv">Android TV app</a> &nbsp;·&nbsp; <a href="https://github.com/khylo-org/khylo-desktop">Windows app</a></h3>

<h2 align="center">More</h2>

<h3 align="center"><a href="https://github.com/khylo-org/khylo/blob/main/CHANGELOG.md">What's new</a> &nbsp;·&nbsp; <a href="https://github.com/khylo-org/khylo/issues">Report a problem</a></h3>
<!-- /khylo-downloads -->

## Pick your install

| You have | Use | Guide |
| --- | --- | --- |
| Windows 10 or 11 PC | The Windows download | [Windows](windows.md) |
| A Mac (Apple silicon or Intel) | The Mac download | [Mac](mac.md) |
| Debian, Ubuntu, Linux Mint, Raspberry Pi OS | The `.deb` package | [Linux](linux.md) |
| Fedora, Arch, openSUSE or other Linux with systemd | The `.tar.gz` package | [Linux](linux.md) |
| A Proxmox VE host | One script that makes a container | [Proxmox](proxmox.md) |
| A NAS (Synology, Unraid, TrueNAS, QNAP), or any machine with Docker | The Docker image | [Docker](docker.md) |
| A TV or streaming box with Android TV or Google TV | The Khylo app (it connects to a server you installed above) | [Android TV](android-tv.md) |
| A Windows PC you want to watch on | The Khylo app for Windows (it connects to a server you installed above) | [Windows app](windows-app.md) |

Not sure? On a computer that is on all the time, use the native download for its system (Windows, Mac or Linux). On a
NAS, use Docker. On a Proxmox box, use the Proxmox script.

## What you need

| | Minimum | Comfortable |
| --- | --- | --- |
| Processor | Any 64-bit Intel, AMD or ARM processor from the last ten years | Four or more cores; a graphics chip that can convert video (see [hardware transcoding](hardware-transcoding.md)) |
| Memory | 2 GB free | 4 GB or more |
| Disk for Khylo itself | 2 GB for the program, plus space for artwork and metadata (a few GB for a large library) | An SSD for Khylo's folder |
| Media | Anywhere Khylo can read: local drives, or network shares | |
| Network | Wired is best for the server and for TVs | |

Khylo plays most files **directly**, with no conversion, which uses almost no processor. Conversion (transcoding) only
happens when a screen can't play a file, or when you pick a lower quality to save bandwidth.

## Ports

| Port | Used for | Needed |
| --- | --- | --- |
| 8096 / TCP | The web app, the apps, and the API | Yes |
| 7360 / UDP | Apps on your network finding the server by themselves | Optional (you can type the address instead) |

The installers for Windows, Mac, Linux and Proxmox use these ports. Docker maps them in the compose file. You can change
the web port later in the dashboard under **Networking**.

## After installing

1. Open `http://<the server's address>:8096` in a browser. On the server itself that is `http://localhost:8096`.
2. Follow the [first-time setup](first-setup.md): create your account, add your media, and choose your options.
3. Connect your apps (TV, phone, tablet). They find the server by themselves on your home network, or you type its address. See [signing in](sign-in.md).

## More guides

- [Android TV app](android-tv.md): install the Khylo app on your Android TV or Google TV.
- [Windows app](windows-app.md): install the Khylo app on your Windows PC and find your way around it.
- [First-time setup](first-setup.md): the setup steps, how to organize your media, and connecting apps.
- [Moving your watch history](import-watch-history.md): bring everyone's history across from Plex or another server.
- [Network drives](network-drives.md): SMB and NFS shares on every system.
- [Listening and watching history](listening-history.md): what Khylo remembers, who can see it, and how to turn it off.
- [Mirroring](mirroring.md): play the same thing on several of your TVs at once.
- [Manage your server from your phone](manage-from-phone.md): the admin-only Khylo Manager app.
- [Away from home](remote-access.md): HTTPS, reverse proxies, and watching outside your network.
- [Hardware transcoding](hardware-transcoding.md): Intel, AMD, NVIDIA and Apple graphics.
- [Backup, restore, move and update](backup-restore-update.md)
- [Troubleshooting](troubleshooting.md)

## The files

Each release has one download per system. `<version>` looks like `26.12.17` (the year, the month and the build).

| System | File |
| --- | --- |
| Windows (Intel/AMD) | `khylo-server-<version>-windows-x64-setup.exe` |
| Windows (ARM) | `khylo-server-<version>-windows-arm64-setup.exe` |
| Mac (Apple silicon) | `khylo-server-<version>-macos-arm64.tar.gz` |
| Mac (Intel) | `khylo-server-<version>-macos-x64.tar.gz` |
| Debian, Ubuntu, Raspberry Pi OS | `khylo-server_<version>_amd64.deb` or `_arm64.deb` |
| Other Linux | `khylo-server-<version>-linux-amd64.tar.gz` or `-linux-arm64.tar.gz` |
| Proxmox | `khylo-proxmox-<version>.tar.gz` |
| Docker | the image `ghcr.io/khylo-org/khylo-server` on GitHub (`docker pull ghcr.io/khylo-org/khylo-server:latest`), or `khylo-server-docker-<version>-amd64.tar` / `-arm64.tar` |
| Android TV and Google TV app | `khylo-tv.apk` |

`amd64`/`x64` means Intel and AMD processors. `arm64` means ARM processors (Apple silicon Macs, Raspberry Pi 4 and 5,
ARM servers). Each file contains the server, the web app, and the video converter (ffmpeg); there is nothing else to
download.

Khylo is free software under the GNU General Public License v2.
