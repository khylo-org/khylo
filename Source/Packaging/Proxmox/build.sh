#!/usr/bin/env bash
# Builds the Khylo Proxmox download: the container script, its guide, and the Khylo packages it installs, in one
# file:   Builds/Dev/Server/Proxmox/khylo-proxmox-<version>.tar.gz
#
#   Source/Packaging/Proxmox/build.sh                  uses the packages in Builds/Dev/Server/Linux (build them first)
#   Source/Packaging/Proxmox/build.sh V26.12.17   a specific build number
set -euo pipefail
cd "$(dirname "$0")/../../.."

build=${1:-$(sed -nE '/^### Build V/{s/^### Build (V[0-9.]+).*/\1/p;q;}' CHANGELOG.md)}
[[ "$build" =~ ^V[0-9]{2}\.[0-9]{2}\.[0-9]{2,3}$ ]] || { echo "The build must look like V26.12.17 (got '$build')" >&2; exit 1; }
version=${build#V}
debs=(Builds/Dev/Server/Linux/khylo-server_"${version}"_*.deb)
if [ ! -f "${debs[0]}" ]; then
	echo "No Khylo packages for $build in Builds/Dev/Server/Linux. Run Source/Packaging/Linux/build.sh $build first." >&2
	exit 1
fi

name="khylo-proxmox-${version}"
out=Builds/Dev/Server/Proxmox
tmp=$(mktemp -d)
mkdir -p "$out" "$tmp/$name"
cp Source/Packaging/Proxmox/khylo-lxc.sh Source/Packaging/Proxmox/README.md "$tmp/$name/"
cp "${debs[@]}" "$tmp/$name/"
chmod 0755 "$tmp/$name/khylo-lxc.sh"
sed -i 's/\r$//' "$tmp/$name/khylo-lxc.sh"
tar -czf "$out/$name.tar.gz" -C "$tmp" "$name"
rm -rf "$tmp"
ls -la "$out"
