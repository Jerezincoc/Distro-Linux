#!/bin/bash
# Abre a ISO numa máquina virtual (QEMU), sem tocar no seu computador.
# Uso: ./scripts/testar-qemu.sh caminho/para/a.iso
set -euo pipefail
ISO="${1:?Informe o caminho da ISO}"
UEFI=""
for f in /usr/share/OVMF/OVMF_CODE.fd /usr/share/ovmf/OVMF.fd /usr/share/OVMF/OVMF_CODE_4M.fd; do
	[ -f "$f" ] && UEFI="-bios $f" && break
done
exec qemu-system-x86_64 -enable-kvm -m 4096 -smp 4 -cpu host \
	-vga virtio -display gtk,gl=on \
	-cdrom "$ISO" -boot d $UEFI
