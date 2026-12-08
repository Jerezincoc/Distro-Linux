#!/usr/bin/env bash
# Passo 6: atualizações automáticas e silenciosas.
#  - ponto de restauração (snapper) ANTES das atualizações grandes
#  - nunca reinicia sozinho
#  - não roda em modo Jogo nem Standby (ver bin/ipeos-atualizar)
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/comum.sh"
exigir_root
C="$IPEOS_RAIZ/config/systemd-sistema"

instalar_arquivo "$IPEOS_RAIZ/bin/ipeos-atualizar" /usr/local/bin/ipeos-atualizar 755
instalar_arquivo "$C/ipeos-atualizar.service" /etc/systemd/system/ipeos-atualizar.service
instalar_arquivo "$C/ipeos-atualizar.timer"   /etc/systemd/system/ipeos-atualizar.timer

# Decisão: o sistema usa Btrfs + Snapper para os pontos de restauração (padrão do Fedora KDE).
# Ao instalar o Fedora, deixe o sistema de arquivos em Btrfs.
if [[ "$(findmnt -no FSTYPE / 2>/dev/null)" == "btrfs" ]]; then
  if ! snapper list-configs 2>/dev/null | grep -q '^root'; then
    log "Criando configuração do snapper para /"
    rodar snapper -c root create-config /
  fi
else
  aviso "O sistema NÃO está em Btrfs, mas o IpeOS foi decidido com Btrfs+Snapper. Reinstale em Btrfs. Até lá, atualizações grandes ficam adiadas (o ipeos-atualizar recusa)."
fi

rodar systemctl daemon-reload
rodar systemctl enable --now ipeos-atualizar.timer
# Garante que o timer do dnf comum não duplique o trabalho.
rodar systemctl disable --now dnf5-automatic.timer dnf-automatic.timer 2>/dev/null || true
log "Atualizações automáticas ligadas. Veja o resultado com: journalctl -u ipeos-atualizar"
