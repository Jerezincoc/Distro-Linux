#!/bin/bash
# Gera a ISO. Roda dentro de um container Debian (veja .github/workflows/build-iso.yml).
# Uso local (num Linux com Docker):
#   docker run --rm --privileged -v "$PWD":/work -w /work debian:trixie bash scripts/build.sh
set -euo pipefail

cd "$(dirname "$0")/.."
ROOT="$PWD"
. "$ROOT/distro.conf"

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
	live-build apt-utils debootstrap squashfs-tools xorriso isolinux syslinux-common \
	grub-efi-amd64-bin grub-pc-bin mtools dosfstools ca-certificates

cd "$ROOT/live"
lb clean --purge || true
lb config
lb build 2>&1 | tee build.log

ISO=$(ls -1 ./*.iso 2>/dev/null | head -n1 || true)
if [ -z "$ISO" ]; then
	echo "ERRO: a ISO não foi gerada. Veja o final do build.log acima." >&2
	exit 1
fi

mkdir -p "$ROOT/out"
mv "$ISO" "$ROOT/out/${DISTRO_NAME}-${DISTRO_VERSION}-amd64.iso"
cd "$ROOT/out"
sha256sum ./*.iso > SHA256SUMS
ls -lh
# Devolve os arquivos para o usuário normal (o container roda como root)
chown -R "$(stat -c %u "$ROOT"):$(stat -c %g "$ROOT")" "$ROOT/out" "$ROOT/live" || true
