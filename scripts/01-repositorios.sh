#!/usr/bin/env bash
# Passo 1: liga os "lojas de programas" extras (RPM Fusion, Brave, VSCodium, Flathub).
# Pode rodar quantas vezes quiser: só adiciona o que ainda não existe.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/comum.sh"
exigir_root

# --- RPM Fusion (codecs e programas que o Fedora não inclui) ---
versao="$(rpm -E %fedora 2>/dev/null || echo 0)"
for tipo in free nonfree; do
  if ! rpm -q "rpmfusion-$tipo-release" >/dev/null 2>&1; then
    log "Ligando RPM Fusion ($tipo)"
    rodar dnf install -y "https://mirrors.rpmfusion.org/$tipo/fedora/rpmfusion-$tipo-release-$versao.noarch.rpm"
  fi
done

# --- Brave (repositório oficial) ---
# Endereço conforme a documentação da Brave; confira se mudou antes de uma versão pública.
if [[ ! -f /etc/yum.repos.d/brave-browser.repo ]]; then
  log "Adicionando repositório da Brave"
  if [[ "$IPEOS_SIMULAR" == "1" ]]; then
    echo "[simulação] criaria /etc/yum.repos.d/brave-browser.repo"
  else
    cat > /etc/yum.repos.d/brave-browser.repo <<'REPO'
[brave-browser]
name=Brave Browser
baseurl=https://brave-browser-rpm-release.s3.brave.com/$basearch
enabled=1
gpgcheck=1
gpgkey=https://brave-browser-rpm-release.s3.brave.com/brave-core.asc
REPO
  fi
fi

# --- VSCodium (repositório oficial da comunidade) ---
if [[ ! -f /etc/yum.repos.d/vscodium.repo ]]; then
  log "Adicionando repositório do VSCodium"
  if [[ "$IPEOS_SIMULAR" == "1" ]]; then
    echo "[simulação] criaria /etc/yum.repos.d/vscodium.repo"
  else
    cat > /etc/yum.repos.d/vscodium.repo <<'REPO'
[vscodium]
name=VSCodium
baseurl=https://download.vscodium.com/rpms/
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://gitlab.com/paulcarroll/vscodium-deb-rpm-repo/-/raw/master/pub.gpg
metadata_expire=1h
REPO
  fi
fi

# --- Flathub ---
if command -v flatpak >/dev/null 2>&1 || [[ "$IPEOS_SIMULAR" == "1" ]]; then
  rodar flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
else
  aviso "Flatpak ainda não está instalado; o passo 2 instala e tente de novo."
fi
log "Repositórios prontos."
