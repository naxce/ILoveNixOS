#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C
export LIBVIRT_DEFAULT_URI=qemu:///system

trap 'printf "vm-mount: failed at line %s: %s\n" "$LINENO" "$BASH_COMMAND" >&2' ERR

die() { printf 'vm-mount: %s\n' "$*" >&2; exit 1; }

action="${1:-}"
vm="${2:-}"

case "$vm" in
kali) nbd=nbd0 ;;
win11) nbd=nbd1 ;;
*) die "usage: vm-mount.sh on|off kali|win11" ;;
esac

dev="/dev/$nbd"
dir="/mnt/vm-$vm"

case "$action" in
on)
    mountpoint -q "$dir" && { printf '%s already mounted at %s\n' "$vm" "$dir"; exit 0; }
    state=$(virsh domstate "$vm")
    [ "$state" = "shut off" ] || die "$vm is $state, shut it down first"
    info=$(virsh dominfo "$vm")
    grep -Eq '^Managed save: +no$' <<<"$info" || die "$vm has a saved state, start it and shut it down fully first"
    ;;
off)
    mountpoint -q "$dir" || [ -e "/sys/block/$nbd/pid" ] || exit 0
    ;;
*) die "usage: vm-mount.sh on|off kali|win11" ;;
esac

[ "$EUID" -eq 0 ] || exec sudo "$0" "$@"

if [ "$action" = off ]; then
    if mountpoint -q "$dir"; then
        umount "$dir" || die "close every program and terminal using $dir, then run vmoff again"
    fi
    qemu-nbd --disconnect "$dev" >/dev/null
    printf '%s unmounted\n' "$vm"
    exit 0
fi

disk=$(virsh domblklist "$vm" --details | awk '$2 == "disk" && !seen++ { print $4 }')
[ -f "$disk" ] || die "no disk image found for $vm"

[ "$vm" != win11 ] || command -v ntfs-3g >/dev/null || die "ntfs-3g is missing, run nixos first"
modprobe nbd
[ ! -e "/sys/block/$nbd/pid" ] || die "$dev is already in use, run vmoff first"

cleanup() {
    if mountpoint -q "$dir"; then umount "$dir"; fi
    qemu-nbd --disconnect "$dev" >/dev/null
}

qemu-nbd --connect="$dev" --format=qcow2 "$disk"
trap cleanup EXIT

part=""
for _ in {1..50}; do
    part=$(lsblk -bnro SIZE,PATH,TYPE "$dev" | awk '$3 == "part" { print $1, $2 }' | sort -rn | awk 'NR == 1 { print $2 }') || true
    [ -z "$part" ] || break
    sleep 0.1
done
[ -n "$part" ] || die "no partition found on $disk"
udevadm settle

mkdir -p "$dir"
mode=rw

if [ "$vm" = win11 ]; then
    ntfs-3g "$part" "$dir" -o "uid=${SUDO_UID:-0},gid=${SUDO_GID:-0}"
    if findmnt -no OPTIONS "$dir" | grep -Eq '(^|,)ro(,|$)'; then
        mode=ro
        printf 'Read-only: run "shutdown /s /t 0" inside Windows, then mount again.\n' >&2
    fi
else
    mount "$part" "$dir"
fi

trap - EXIT
printf '%s mounted %s at %s, run vmoff before starting the VM\n' "$vm" "$mode" "$dir"
