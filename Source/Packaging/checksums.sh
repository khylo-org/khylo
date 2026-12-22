#!/usr/bin/env bash
# Writes SHA-256 checksums for every built download, so people can check what they downloaded:
#   Source/Packaging/checksums.sh            ->  Builds/Dev/Server/SHA256SUMS.txt, for every build in that folder
#   Source/Packaging/checksums.sh 26.12.17   ->  the same, for this build only (what a release carries)
# Verify with:  sha256sum -c SHA256SUMS.txt   (Linux)   or   shasum -a 256 -c SHA256SUMS.txt   (Mac)
set -euo pipefail
cd "$(dirname "$0")/../.."
sums=Builds/Dev/Server/SHA256SUMS.txt
: > "$sums"
for f in Builds/Dev/Server/*/*; do
	[ -f "$f" ] || continue
	case "$(basename "$f")" in *"${1:-}"*) ;; *) continue ;; esac
	sum=$(sha256sum "$f" | cut -d' ' -f1)
	echo "$sum  $(basename "$f")" >> "$sums"
done
cat "$sums"
