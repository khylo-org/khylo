#!/usr/bin/env bash
# Builds the Khylo Server downloads for Windows, for Intel/AMD (x64) and ARM (arm64):
#   Builds/Dev/Server/Windows/khylo-server-<version>-windows-<arch>-setup.exe     the installer
#   Builds/Dev/Server/Windows/khylo-server-<version>-windows-<arch>-portable.zip  unzip and run, nothing installed
#
#   Source/Packaging/Windows/build.sh                       build number from the top of CHANGELOG.md
#   Source/Packaging/Windows/build.sh V26.12.17        a specific build number
#   Source/Packaging/Windows/build.sh V26.12.17 x64    just one CPU type
#
# Needs Docker. Works from anywhere; it runs from the hub folder.
set -euo pipefail
cd "$(dirname "$0")/../../.."

build=${1:-$(sed -nE '/^### Build V/{s/^### Build (V[0-9.]+).*/\1/p;q;}' CHANGELOG.md)}
[[ "$build" =~ ^V[0-9]{2}\.[0-9]{2}\.[0-9]{2,3}$ ]] || { echo "The build must look like V26.12.17 (got '$build')" >&2; exit 1; }
archs=${2:-"x64 arm64"}
out=Builds/Dev/Server/Windows
mkdir -p "$out"

for arch in $archs; do
	echo "== Building $build for Windows $arch"
	docker buildx build \
		--build-arg "KHYLO_BUILD=$build" --build-arg "RID=win-$arch" \
		--target out --output "type=local,dest=$out" \
		-f Source/Packaging/Windows/Dockerfile .
done
ls -la "$out"
