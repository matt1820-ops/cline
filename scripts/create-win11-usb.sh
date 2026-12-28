#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
	cat <<'EOF'
Create a bootable Windows 11 USB installer from an ISO already downloaded
from Microsoft's official website.

Usage:
  sudo ./scripts/create-win11-usb.sh /path/to/Win11.iso /dev/sdX

This erases the selected USB drive. It does not install Windows or alter the
laptop's internal drive. The USB must be at least 8 GiB and reported by Linux
as removable.

Required tools: lsblk, findmnt, mount, umount, parted, mkfs.vfat, udevadm, tar
If the ISO contains an install.wim larger than FAT32's file limit:
  wimlib-imagex (Debian/Kali package: wimtools)
EOF
}

fail() {
	printf 'Error: %s\n' "$*" >&2
	exit 1
}

if [[ ${1:-} == "-h" || ${1:-} == "--help" ]]; then
	usage
	exit 0
fi

[[ $# -eq 2 ]] || { usage >&2; exit 2; }
[[ $EUID -eq 0 ]] || fail "Run this script with sudo."

iso=$(readlink -f -- "$1") || fail "Cannot resolve ISO path: $1"
target=$(readlink -f -- "$2") || fail "Cannot resolve USB device: $2"
[[ -f $iso && -r $iso ]] || fail "ISO is not a readable file: $iso"
[[ -b $target ]] || fail "Target is not a block device: $target"

for tool in lsblk findmnt mount umount parted mkfs.vfat udevadm tar; do
	command -v "$tool" >/dev/null 2>&1 || fail "Required command not found: $tool"
done

[[ $(lsblk -dnro TYPE -- "$target") == "disk" ]] || fail "Target must be a whole disk, not a partition."
[[ $(lsblk -dnro RM -- "$target") == "1" ]] || fail "Target is not marked removable by Linux; refusing to risk erasing an internal disk."

size_bytes=$(lsblk -bdnro SIZE -- "$target")
(( size_bytes >= 8 * 1024 * 1024 * 1024 )) || fail "USB drive must be at least 8 GiB."

root_source=$(findmnt -nro SOURCE /)
if lsblk -s -nrpo NAME -- "$root_source" 2>/dev/null | grep -Fxq -- "$target"; then
	fail "Target contains the root filesystem; refusing to erase it."
fi

if lsblk -nrpo MOUNTPOINT -- "$target" | grep -q '[^[:space:]]'; then
	fail "A partition on $target is mounted. Unmount its partitions and try again."
fi

tmpdir=$(mktemp -d)
iso_mount="$tmpdir/iso"
usb_mount="$tmpdir/usb"
mkdir "$iso_mount" "$usb_mount"
iso_is_mounted=0
usb_is_mounted=0

cleanup() {
	local status=$?
	trap - EXIT
	if (( usb_is_mounted )) && ! umount "$usb_mount"; then
		printf 'Error: could not unmount the USB at %s; remove it only after unmounting it manually.\n' "$usb_mount" >&2
		(( status != 0 )) || status=1
	fi
	if (( iso_is_mounted )) && ! umount "$iso_mount"; then
		printf 'Error: could not unmount the ISO at %s.\n' "$iso_mount" >&2
		(( status != 0 )) || status=1
	fi
	rmdir "$usb_mount" "$iso_mount" 2>/dev/null || true
	rmdir "$tmpdir" 2>/dev/null || true
	exit "$status"
}
trap cleanup EXIT

mount -o loop,ro -- "$iso" "$iso_mount" || fail "Could not mount ISO; verify that it is a valid Windows installer ISO."
iso_is_mounted=1
[[ -d "$iso_mount/efi/boot" && -d "$iso_mount/sources" ]] || fail "ISO does not look like a Windows installer (missing EFI or sources directory)."

install_wim="$iso_mount/sources/install.wim"
split_wim=0
if [[ -f $install_wim ]] && (( $(stat -c %s -- "$install_wim") > 4294967295 )); then
	command -v wimlib-imagex >/dev/null 2>&1 || fail "This ISO's install.wim exceeds FAT32's file limit. Install wimtools and retry."
	split_wim=1
fi

while IFS= read -r -d '' large_file; do
	if (( split_wim == 0 )) || [[ $large_file != "$install_wim" ]]; then
		fail "ISO contains a file too large for FAT32: ${large_file#"$iso_mount"/}"
	fi
done < <(find "$iso_mount" -type f -size +4294967295c -print0)

model=$(lsblk -dnro MODEL -- "$target" | xargs)
printf '\nSelected USB: %s (%s, %.1f GiB)\n' "$target" "${model:-unknown model}" "$(awk "BEGIN { printf \"%.1f\", $size_bytes / 1073741824 }")"
printf 'ISO: %s\n\n' "$iso"
printf 'WARNING: ALL DATA ON %s WILL BE ERASED. The laptop internal drive will not be modified.\n' "$target"
read -r -p "Type the device path exactly ($target) to continue: " confirmation
[[ $confirmation == "$target" ]] || fail "Confirmation did not match; no USB changes were made."

parted -s -- "$target" mklabel gpt
parted -s -- "$target" mkpart primary fat32 1MiB 100%
parted -s -- "$target" set 1 esp on
udevadm settle

device_name=${target##*/}
if [[ $device_name =~ [0-9]$ ]]; then
	partition="${target}p1"
else
	partition="${target}1"
fi
[[ -b $partition ]] || fail "Could not find the new USB partition: $partition"

mkfs.vfat -F 32 -n WIN11USB -- "$partition"
mount -- "$partition" "$usb_mount"
usb_is_mounted=1

if (( split_wim )); then
	mkdir -p "$usb_mount/sources"
	tar -C "$iso_mount" --exclude='./sources/install.wim' -cf - . | tar -C "$usb_mount" -xf -
	wimlib-imagex split "$install_wim" "$usb_mount/sources/install.swm" 3800
else
	cp -a "$iso_mount/." "$usb_mount/"
fi

sync
umount "$usb_mount"
usb_is_mounted=0
printf '\nDone. Safely remove the USB, plug it into the HP laptop, power on, tap Esc, then choose F9 (Boot Device Options) and select the USB UEFI entry.\n'
printf 'Windows Setup will handle installation. Back up files first and carefully select the intended internal drive there.\n'
