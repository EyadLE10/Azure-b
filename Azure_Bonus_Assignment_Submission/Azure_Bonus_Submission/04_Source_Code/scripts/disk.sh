#!/usr/bin/env bash
# Only after matching Azure disk name, size and LUN 0 to a newly created disk.
set -euo pipefail
[[ $EUID == 0 && ${1:-} == new-disk-spin-wheel-data-lun0-4GiB ]]
dev=$(readlink -e /dev/disk/azure/scsi1/lun0)
lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS,FSTYPE "$dev"
[[ -b "$dev" && $(lsblk -dn -o TYPE "$dev") == disk ]]
[[ $(blockdev --getsize64 "$dev") == 4294967296 ]]
[[ $(lsblk -nr "$dev" | wc -l) == 1 ]]
[[ -z $(lsblk -n -o MOUNTPOINTS "$dev") ]]
signatures=$(wipefs --noheadings "$dev")
[[ -z $signatures ]]
target=/mnt/wheel-data
mkdir -p "$target"
! mountpoint -q "$target" || exit 1
[[ -z $(ls -A "$target") ]]
if grep -q '/mnt/wheel-data' /etc/fstab; then exit 1; fi
mkfs.ext4 "$dev"
uuid=$(blkid -s UUID -o value "$dev")
[[ -n $uuid ]]
printf 'UUID=%s /mnt/wheel-data ext4 defaults,nofail,nodev,nosuid 0 2\n' "$uuid" >> /etc/fstab
systemctl daemon-reload
mount "$target"
[[ $(findmnt -n -o UUID --mountpoint "$target") == "$uuid" ]]
touch "$target/.wheel-volume"
chmod 750 "$target"
chown 10001:10001 "$target"
findmnt --mountpoint "$target"