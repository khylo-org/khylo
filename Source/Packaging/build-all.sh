#!/usr/bin/env bash
# Builds every Khylo Server download: Docker, Linux, Proxmox, Windows and Mac.
#
#   Source/Packaging/build-all.sh                  build number from the top of CHANGELOG.md
#   Source/Packaging/build-all.sh V26.12.17   a specific build number
#
# Results land in Builds/Dev/Server/<system>/ (never committed). Needs Docker.
set -euo pipefail
cd "$(dirname "$0")/../.."
build=${1:-$(sed -nE '/^### Build V/{s/^### Build (V[0-9.]+).*/\1/p;q;}' CHANGELOG.md)}
[[ "$build" =~ ^V[0-9]{2}\.[0-9]{2}\.[0-9]{2,3}$ ]] || { echo "The build must look like V26.12.17 (got '$build')" >&2; exit 1; }
# Old cache goes first, so the build reuses that space inside Docker's disk file instead of making the file bigger
python3 scripts/docker-cache-trim.py 40
scripts/disk-guard.sh 50 || exit 1
source scripts/cpu-cap.sh
echo "Building every server for $build"
Source/Packaging/Linux/build.sh "$build"
Source/Packaging/Proxmox/build.sh "$build"
Source/Packaging/Windows/build.sh "$build"
Source/Packaging/Mac/build.sh "$build"
Source/Packaging/Docker/build.sh "$build"
echo
echo "Done. Packages:"
ls -1 Builds/Dev/Server/*/* 2>/dev/null

# Keep Docker's build cache from filling the disk: it grows by about 15 GB for every full build
python3 scripts/docker-cache-trim.py 40
