#!/usr/bin/env bash
# Builds the Khylo Server download for macOS, for Apple silicon (arm64) and Intel (x64):
#   Builds/Dev/Server/Mac/khylo-server-<version>-macos-<arch>.tar.gz
#
#   Source/Packaging/Mac/build.sh                       build number from the top of CHANGELOG.md
#   Source/Packaging/Mac/build.sh V26.12.17        a specific build number
#   Source/Packaging/Mac/build.sh V26.12.17 arm64  just one CPU type
#
# Needs Docker. Works from anywhere; it runs from the hub folder.
set -euo pipefail
cd "$(dirname "$0")/../../.."

build=${1:-$(sed -nE '/^### Build V/{s/^### Build (V[0-9.]+).*/\1/p;q;}' CHANGELOG.md)}
[[ "$build" =~ ^V[0-9]{2}\.[0-9]{2}\.[0-9]{2,3}$ ]] || { echo "The build must look like V26.12.17 (got '$build')" >&2; exit 1; }
archs=${2:-"arm64 x64"}
out=Builds/Dev/Server/Mac
mkdir -p "$out"

for arch in $archs; do
	echo "== Building $build for macOS $arch"
	docker buildx build \
		--build-arg "KHYLO_BUILD=$build" --build-arg "RID=osx-$arch" \
		--target out --output "type=local,dest=$out" \
		-f Source/Packaging/Mac/Dockerfile .
done
ls -la "$out"
