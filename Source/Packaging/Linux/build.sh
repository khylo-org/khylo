#!/usr/bin/env bash
# Builds the Khylo Server Linux packages for Intel/AMD (amd64) and ARM (arm64):
#   Builds/Dev/Server/Linux/khylo-server_<version>_<arch>.deb               Debian, Ubuntu, Proxmox
#   Builds/Dev/Server/Linux/khylo-server-<version>-linux-<arch>.tar.gz      any other systemd Linux
#
#   Source/Packaging/Linux/build.sh                       build number from the top of CHANGELOG.md
#   Source/Packaging/Linux/build.sh V26.12.17        a specific build number
#   Source/Packaging/Linux/build.sh V26.12.17 amd64  just one CPU type
#
# Needs Docker. Run it from anywhere; it works from the hub folder.
set -euo pipefail
cd "$(dirname "$0")/../../.."

build=${1:-$(sed -nE '/^### Build V/{s/^### Build (V[0-9.]+).*/\1/p;q;}' CHANGELOG.md)}
[[ "$build" =~ ^V[0-9]{2}\.[0-9]{2}\.[0-9]{2,3}$ ]] || { echo "The build must look like V26.12.17 (got '$build')" >&2; exit 1; }
archs=${2:-"amd64 arm64"}
out=Builds/Dev/Server/Linux
mkdir -p "$out"

for arch in $archs; do
	echo "== Building $build for $arch"
	docker buildx build \
		--platform "linux/$arch" \
		--build-arg "KHYLO_BUILD=$build" \
		--target out \
		--output "type=local,dest=$out" \
		-f Source/Packaging/Linux/Dockerfile .
done
ls -la "$out"
