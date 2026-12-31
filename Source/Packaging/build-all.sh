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
# C: may never drop below 50 GB free, also while the build runs. Docker's disk file grows during a full build and only gives the
# space back when Source/Packaging/shrink-docker-disk.ps1 runs: on 2026-12-30 it went from 50.5 GB (shrunk after the build before) to
# 90.8 GB, and C: from 96 GB to 43 GB free. So a build starts only with room for that on top of the floor: what the file can
# still grow (it reaches about 91 GB, 95 counted), plus 10 GB for the packages, temporary files and the PC's other work.
needed=50
case "$(uname -s)" in
	MINGW* | MSYS* | CYGWIN*)
		docker_gb=$(powershell -NoProfile -Command "\$f = Join-Path \$env:LOCALAPPDATA 'Docker\wsl\disk\docker_data.vhdx'; if (Test-Path \$f) { [math]::Floor((Get-Item \$f).Length / 1GB) } else { 0 }" | tr -d '\r')
		[[ "$docker_gb" =~ ^[0-9]+$ ]] || docker_gb=0
		grow=$((docker_gb < 95 ? 95 - docker_gb : 0))
		needed=$((50 + grow + 10))
		echo "This build needs ${needed} GB free on C: the 50 GB floor, ${grow} GB that Docker's disk file (${docker_gb} GB) can still grow, and 10 GB for the packages."
		;;
esac
scripts/disk-guard.sh "$needed" "$build" || exit 1
source scripts/cpu-cap.sh
echo "Building every server for $build"
# Looked at again after each system, so a build that takes more than expected stops before C: goes any lower
Source/Packaging/Linux/build.sh "$build"
scripts/disk-guard.sh 50 "$build" || exit 1
Source/Packaging/Proxmox/build.sh "$build"
scripts/disk-guard.sh 50 "$build" || exit 1
Source/Packaging/Windows/build.sh "$build"
scripts/disk-guard.sh 50 "$build" || exit 1
Source/Packaging/Mac/build.sh "$build"
scripts/disk-guard.sh 50 "$build" || exit 1
Source/Packaging/Docker/build.sh "$build"
echo
echo "Done. Packages:"
ls -1 Builds/Dev/Server/*/* 2>/dev/null

# Keep Docker's build cache from filling the disk: it grows by about 15 GB for every full build
python3 scripts/docker-cache-trim.py 40
