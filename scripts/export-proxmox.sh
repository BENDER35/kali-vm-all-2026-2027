#!/usr/bin/env bash
set -eu
## Usage: export-proxmox.sh [-k] [-z] <imagename> [variant]
KEEP=0; ZIP=0
while getopts "kz" opt; do case $opt in k) KEEP=1;; z) ZIP=1;; esac; done
shift $((OPTIND-1))
IMAGE="${1:?imagename required}"
OUT="${IMAGE}.qcow2"
if [ ! -f "$OUT" ]; then
  # if raw exists, convert
  if [ -f "${IMAGE}.raw" ]; then
    qemu-img convert -O qcow2 "${IMAGE}.raw" "$OUT"
  fi
fi
echo "Proxmox import: use qm importdisk <vmid> ${OUT} <storage>"
echo "${OUT}" >> "$ARTIFACTDIR/.artifacts"
