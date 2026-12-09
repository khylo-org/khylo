# Khylo Server on Proxmox

**Full guide: [Install/proxmox.md](../../../Install/proxmox.md)**

Quick start, as root on the Proxmox host:

```bash
curl -fsSLO https://raw.githubusercontent.com/khylo-org/khylo/main/Source/Packaging/Proxmox/khylo-lxc.sh && bash khylo-lxc.sh
```

It downloads the newest Khylo (checking its signature), creates a Debian container, installs Khylo, starts it, and prints the address. Options: `--deb` (install a package you already have), `--ctid`, `--ip`, `--cores`,
`--memory`, `--disk`, `--storage`, `--media`, `--gpu`, `--unprivileged`, `--update`. Run it with `--help` to see them all.

## In this folder

- `khylo-lxc.sh`: the script.
- `build.sh`: bundles the script, this guide and the Linux packages into `Builds/Dev/Server/Proxmox/khylo-proxmox-<version>.tar.gz` (run
  `Source/Packaging/Linux/build.sh` first).
