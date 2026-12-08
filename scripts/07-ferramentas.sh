#!/usr/bin/env bash
# Passo 7: instala as ferramentas do IpeOS (pasta bin/) em /usr/local/bin.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/comum.sh"
exigir_root
for f in "$IPEOS_RAIZ"/bin/*; do
  [[ -f "$f" ]] || continue   # pula pastas (ex.: __pycache__)
  instalar_arquivo "$f" "/usr/local/bin/$(basename "$f")" 755
done
instalar_arquivo "$IPEOS_RAIZ/config/kwin/fechar-tudo.js" /usr/local/share/ipeos/fechar-tudo.kwin.js 644
for f in "$IPEOS_RAIZ"/config/bolinha/*; do   # bolinha de notificação (QML + modelo de ajustes)
  instalar_arquivo "$f" "/usr/local/share/ipeos/bolinha/$(basename "$f")" 644
done
instalar_arquivo "$IPEOS_RAIZ/pacotes/confiaveis.txt" /usr/local/share/ipeos/confiaveis.txt 644
log "Ferramentas instaladas em /usr/local/bin (ipeos-modo, ipeos-tema, ipeos-aviso...)."
