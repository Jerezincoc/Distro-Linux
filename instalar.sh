#!/usr/bin/env bash
# IpeOS: instalador da PARTE DE ADMINISTRADOR. Rode num Fedora KDE recém-instalado:
#   sudo ./instalar.sh              (instala tudo, passo a passo)
#   IPEOS_SIMULAR=1 ./instalar.sh   (só mostra o que faria, não altera nada)
# Os discos NÃO são formatados aqui. Veja scripts/05-discos.sh.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
source scripts/lib/comum.sh
exigir_root
usuario_alvo >/dev/null

if [[ "$IPEOS_SIMULAR" != "1" && -f /etc/os-release ]] && ! grep -qi '^ID=fedora' /etc/os-release; then
  aviso "Isto não parece ser um Fedora. O IpeOS foi feito para Fedora KDE."
  confirmar "Continuar mesmo assim?" || exit 1
fi

passos=(01-repositorios 02-pacotes 03-sistema 06-atualizacoes 07-ferramentas 09-agentes)
for p in "${passos[@]}"; do
  log "=== $p ==="
  bash "scripts/$p.sh"
done

cat <<'FIM'

[IpeOS] Parte de administrador pronta. O que falta, na ordem:
  1) Discos (você decide, nada é formatado sozinho):
       sudo ./scripts/05-discos.sh listar
       sudo ./scripts/05-discos.sh montar            (discos já etiquetados)
  2) Backup protegido (depois de montar o HD de backup):
       sudo ./scripts/08-backup.sh
  3) Segurança (sandbox + TPM, pergunta antes):
       sudo ./scripts/04-seguranca.sh
  4) Dentro da sessão KDE, SEM sudo:  ./instalar-usuario.sh
FIM
