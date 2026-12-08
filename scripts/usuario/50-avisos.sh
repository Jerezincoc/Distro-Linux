#!/usr/bin/env bash
# Usuário, passo 50: avisos só de fim de download/render e o WhatsApp Web no Brave.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/comum.sh"
[[ $EUID -ne 0 ]] || { erro "Rode sem sudo."; exit 1; }

instalar_arquivo "$IPEOS_RAIZ/config/systemd-usuario/ipeos-vigia-downloads.service" "$HOME/.config/systemd/user/ipeos-vigia-downloads.service" 644
rodar systemctl --user daemon-reload
rodar systemctl --user enable --now ipeos-vigia-downloads.service

# Blender (Flatpak): carrega o script que avisa o fim do render.
destino="$HOME/.local/share/ipeos/blender"
instalar_arquivo "$IPEOS_RAIZ/config/blender/ipeos_aviso.py" "$destino/startup/ipeos_aviso.py" 644
if flatpak info org.blender.Blender >/dev/null 2>&1; then
  rodar flatpak override --user org.blender.Blender \
    --env=BLENDER_USER_SCRIPTS="$destino" --filesystem="$destino:ro"
fi
incerto "Aviso de fim de render: depende do Blender carregar scripts de BLENDER_USER_SCRIPTS/startup. Testar (docs/testes-vm.md)."

# WhatsApp Web: o atalho 'WhatsApp' já foi instalado pelo 10-desktop.sh (usa o Brave).
log "Avisos prontos. Silenciados automaticamente nos modos Jogo e Estudo."
log "WhatsApp: abra 'WhatsApp' no menu, escaneie o QR code e permita notificações quando o Brave perguntar."
