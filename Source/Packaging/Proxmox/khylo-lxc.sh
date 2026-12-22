#!/usr/bin/env bash
# Creates a Khylo Server container (LXC) on a Proxmox VE host, or updates one.
#
# On the Proxmox host (as root):
#
#   curl -fsSLO https://raw.githubusercontent.com/khylo-org/khylo/main/Source/Packaging/Proxmox/khylo-lxc.sh && bash khylo-lxc.sh
#
# That's all most people need: it downloads the newest Khylo (and checks it is really Khylo's), downloads Debian,
# creates the container, installs Khylo, starts it and prints the address to open. Options:
#
#   --deb FILE         install this khylo-server .deb instead of downloading the newest one
#   --ctid N           container number (default: the next free one)
#   --hostname NAME    default: khylo
#   --cores N          default: 2
#   --memory MB        default: 2048
#   --disk GB          default: 8 (Khylo's library and artwork live here; media does not)
#   --storage NAME     where the container's disk goes (default: the first one that can hold containers)
#   --bridge NAME      network bridge (default: vmbr0)
#   --ip CIDR,gw       a fixed address like 192.168.1.50/24,192.168.1.1 (default: DHCP)
#   --media HOST:NAME  share a folder from this host as read-only /media/NAME inside; repeat for more
#   --gpu              give the container the host's graphics device for hardware transcoding
#   --unprivileged     a locked-down container. Safer, but it cannot connect network shares from inside
#                      Khylo (use --media with the share mounted on the host instead)
#   --update CTID      install the newest Khylo (or --deb FILE) into an existing container, keeping everything
#
# Network shares (SMB / NFS) added inside Khylo need a privileged container; that is the default here so they
# just work. Proxmox is told to allow only cifs and nfs mounts.
set -euo pipefail

die() { echo "Error: $*" >&2; exit 1; }
say() { echo "==> $*"; }

releases="https://github.com/khylo-org/khylo/releases"
# Khylo's public update key, the same one the server checks its own updates with (KhyloUpdateSignature.cs)
public_key="-----BEGIN PUBLIC KEY-----
MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAE42TDd4zNbR2Z5mDNzCbW3BnrcMBU
gFgmRmjL7iB3SE9TySqu/UQtmwbN3w7HDBNjSafEkYqo2zEziih/5YxBDA==
-----END PUBLIC KEY-----"

command -v pct >/dev/null || die "This must be run on a Proxmox VE host (pct was not found)."
[ "$(id -u)" = "0" ] || die "Run this as root."

deb="" ctid="" hostname="khylo" cores=2 memory=2048 disk=8 storage="" bridge="vmbr0" ip="dhcp" gw=""
gpu=0 unpriv=0 update=""
media=()
while [ $# -gt 0 ]; do
	case "$1" in
		--deb) deb=$2; shift 2 ;;
		--ctid) ctid=$2; shift 2 ;;
		--hostname) hostname=$2; shift 2 ;;
		--cores) cores=$2; shift 2 ;;
		--memory) memory=$2; shift 2 ;;
		--disk) disk=$2; shift 2 ;;
		--storage) storage=$2; shift 2 ;;
		--bridge) bridge=$2; shift 2 ;;
		--ip) ip=${2%%,*}; case "$2" in *,*) gw=${2#*,} ;; esac; shift 2 ;;
		--media) media+=("$2"); shift 2 ;;
		--gpu) gpu=1; shift ;;
		--unprivileged) unpriv=1; shift ;;
		--update) update=$2; shift 2 ;;
		-h|--help) sed -n '2,27p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
		*) die "Unknown option: $1 (try --help)" ;;
	esac
done

case "$(dpkg --print-architecture)" in
	amd64) want=amd64 ;; arm64) want=arm64 ;; *) want="" ;;
esac

fetch() {
	curl -fsSL --retry 3 --proto '=https' --proto-redir '=https' -o "$2" "$1" || die "Couldn't download $1"
}

# Downloads the newest release's package for this host and sets $deb. Nothing is installed unless the checksum list
# carries Khylo's signature and the package matches it.
download_latest() {
	local page tag version name sum
	[ -n "$want" ] || die "Khylo has packages for amd64 and arm64 hosts only."
	command -v curl >/dev/null || die "curl is needed to download Khylo (apt install curl)."
	command -v openssl >/dev/null || die "openssl is needed to check the download (apt install openssl)."

	say "Looking for the newest Khylo"
	page=$(curl -fsSL --retry 3 --proto '=https' --proto-redir '=https' -o /dev/null -w '%{url_effective}' "$releases/latest") ||
		die "Couldn't reach $releases"
	tag=${page##*/}
	# "latest" is the newest Stable release. While there isn't one yet, take the newest Dev build from the list of releases.
	if ! echo "$tag" | grep -qE '^V[0-9]+(\.[0-9]+)+$'; then
		tag=$(curl -fsSL --retry 3 --proto '=https' --proto-redir '=https' "$releases.atom" |
			grep -oE '/releases/tag/V[0-9]+(\.[0-9]+)+"' | grep -oE 'V[0-9.]+' | sort -t. -k1.2,1n -k2,2n -k3,3n | tail -1) || true
	fi
	echo "$tag" | grep -qE '^V[0-9]+(\.[0-9]+)+$' || die "Couldn't work out the newest version from $releases"
	version=${tag#V}
	name="khylo-server_${version}_${want}.deb"

	download_dir=$(mktemp -d)
	trap 'rm -rf "$download_dir"' EXIT
	say "Downloading Khylo $tag ($want)"
	fetch "$releases/download/$tag/SHA256SUMS.txt" "$download_dir/SHA256SUMS.txt"
	fetch "$releases/download/$tag/SHA256SUMS.txt.sig" "$download_dir/SHA256SUMS.txt.sig"
	printf '%s\n' "$public_key" >"$download_dir/khylo.pub"
	openssl dgst -sha256 -verify "$download_dir/khylo.pub" -signature "$download_dir/SHA256SUMS.txt.sig" \
		"$download_dir/SHA256SUMS.txt" >/dev/null 2>&1 ||
		die "The release's checksum list isn't signed by Khylo, so nothing was installed."

	# The name carries the version, so an older signed list can't be passed off as this release
	sum=$(awk -v n="$name" '$2 == n { print $1 }' "$download_dir/SHA256SUMS.txt")
	[ -n "$sum" ] || die "Release $tag has no $name."
	fetch "$releases/download/$tag/$name" "$download_dir/$name"
	echo "$sum  $download_dir/$name" | sha256sum -c --status - ||
		die "$name doesn't match its checksum, so nothing was installed. Try again."
	say "Checked: it is Khylo's own package"
	deb="$download_dir/$name"
}

if [ -n "$deb" ]; then
	[ -f "$deb" ] || die "Can't find $deb"
	if [ -n "$want" ] && ! echo "$deb" | grep -q "_${want}\.deb$"; then
		die "This host is $want but the package name doesn't end in _${want}.deb. Use the matching build."
	fi
else
	if [ -n "$update" ]; then
		pct status "$update" >/dev/null 2>&1 || die "Container $update doesn't exist."
	fi
	download_latest
fi

install_deb() {
	local id=$1
	say "Installing Khylo in container $id"
	pct push "$id" "$deb" /tmp/khylo-server.deb
	pct exec "$id" -- bash -c "export DEBIAN_FRONTEND=noninteractive; apt-get update -qq && apt-get install -y -qq /tmp/khylo-server.deb && rm -f /tmp/khylo-server.deb"
}

wait_for_network() {
	local id=$1
	for _ in $(seq 1 60); do
		if pct exec "$id" -- bash -c "getent hosts deb.debian.org >/dev/null 2>&1"; then
			return 0
		fi
		sleep 2
	done
	die "The container did not get network access. Check the bridge ($bridge) and the address settings."
}

address_of() {
	pct exec "$1" -- bash -c "hostname -I | awk '{print \$1}'" 2>/dev/null | tr -d '\r'
}

if [ -n "$update" ]; then
	pct status "$update" >/dev/null 2>&1 || die "Container $update doesn't exist."
	[ "$(pct status "$update" | awk '{print $2}')" = "running" ] || pct start "$update"
	wait_for_network "$update"
	install_deb "$update"
	say "Updated. Your library and settings were not touched."
	exit 0
fi

# ---- A template to build the container from -------------------------------------------------
say "Looking for a Debian template"
pveam update >/dev/null 2>&1 || true
template=$(pveam available --section system | awk '{print $2}' | grep '^debian-12-standard' | sort -V | tail -n1)
[ -n "$template" ] || die "No Debian 12 template is available. Check this host's internet access and run: pveam update"
tstore=$(pvesm status --content vztmpl | awk 'NR>1 {print $1; exit}')
[ -n "$tstore" ] || die "No storage on this host can hold container templates."
if ! pveam list "$tstore" | grep -q "$template"; then
	say "Downloading $template"
	pveam download "$tstore" "$template"
fi

# ---- Where the container lives ---------------------------------------------------------------
if [ -z "$storage" ]; then
	storage=$(pvesm status --content rootdir | awk 'NR>1 {print $1; exit}')
fi
[ -n "$storage" ] || die "No storage on this host can hold containers. Choose one with --storage."
[ -n "$ctid" ] || ctid=$(pvesh get /cluster/nextid)
pct status "$ctid" >/dev/null 2>&1 && die "Container $ctid already exists. Choose another with --ctid, or use --update $ctid."

net="name=eth0,bridge=${bridge}"
if [ "$ip" = "dhcp" ]; then
	net="${net},ip=dhcp"
else
	net="${net},ip=${ip}"
	[ -z "$gw" ] || net="${net},gw=${gw}"
fi

if [ "$unpriv" = "1" ]; then
	features="nesting=1"
else
	# Allows only SMB and NFS mounts inside, so Khylo can connect network shares by itself
	features="nesting=1,mount=nfs;cifs"
fi

say "Creating container $ctid ($hostname) on $storage"
pct create "$ctid" "${tstore}:vztmpl/${template}" \
	--hostname "$hostname" \
	--cores "$cores" --memory "$memory" --swap 512 \
	--rootfs "${storage}:${disk}" \
	--net0 "$net" \
	--unprivileged "$unpriv" \
	--features "$features" \
	--onboot 1 \
	--ostype debian \
	--description "Khylo Server"

# ---- Media folders and graphics --------------------------------------------------------------
i=0
for m in "${media[@]:-}"; do
	[ -n "$m" ] || continue
	hostdir=${m%%:*}
	name=${m#*:}
	[ -d "$hostdir" ] || die "Media folder $hostdir doesn't exist on this host."
	[ "$name" != "$m" ] || name=$(basename "$hostdir")
	pct set "$ctid" "-mp${i}" "${hostdir},mp=/media/${name},ro=1"
	i=$((i + 1))
done

if [ "$gpu" = "1" ]; then
	if [ -e /dev/dri/renderD128 ]; then
		say "Giving the container the graphics device"
		pct set "$ctid" -dev0 /dev/dri/renderD128,mode=0666
	else
		echo "Warning: no /dev/dri/renderD128 on this host, so no graphics device was shared." >&2
	fi
fi

# ---- Start, then install ---------------------------------------------------------------------
say "Starting the container"
pct start "$ctid"
wait_for_network "$ctid"

if [ "$gpu" = "1" ]; then
	# Intel's video driver is in Debian's non-free section
	pct exec "$ctid" -- bash -c 'export DEBIAN_FRONTEND=noninteractive
sed -i -E "s/^(deb .* main)( contrib)?$/\1 contrib non-free non-free-firmware/" /etc/apt/sources.list 2>/dev/null
apt-get update -qq
apt-get install -y -qq mesa-va-drivers intel-media-va-driver-non-free vainfo || apt-get install -y -qq mesa-va-drivers' || true
fi

install_deb "$ctid"

addr=$(address_of "$ctid")
say "Done."
echo
echo "  Khylo is running in container $ctid."
echo "  Open  http://${addr:-CONTAINER-ADDRESS}:8096  to finish setup."
echo
if [ "$unpriv" = "0" ]; then
	echo "  Network drives: in Khylo, add a library and choose \"Network share\"."
else
	echo "  This container is unprivileged, so Khylo can't connect network shares itself."
	echo "  Mount the share on the Proxmox host and pass it in with --media."
fi
echo "  Khylo updates itself from here on (Dashboard > Update). By hand:  bash $0 --update $ctid"
