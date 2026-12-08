#!/usr/bin/env bash
# Teste automático (roda em qualquer Linux, NÃO altera o sistema):
#  1) confere a sintaxe de todos os scripts
#  2) roda o shellcheck, se estiver instalado
#  3) garante que nenhum comando de formatar/apagar disco aparece fora de scripts/05-discos.sh
#  4) roda os instaladores em modo simulação
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
falhas=0
scripts=$(grep -rlE '^#!/usr/bin/env (bash)' --exclude-dir=.git . | sort)

echo "== 1) Sintaxe =="
for s in $scripts; do bash -n "$s" || { echo "ERRO de sintaxe: $s"; falhas=$((falhas+1)); }; done
python3 -m py_compile config/blender/ipeos_aviso.py bin/ipeos-silenciar 2>&1 | grep -v 'No module named' || true

echo "== 2) shellcheck =="
if command -v shellcheck >/dev/null; then
  # shellcheck disable=SC2086
  shellcheck -x -S warning $scripts || falhas=$((falhas+1))
else echo "(shellcheck não instalado: pulado)"; fi

echo "== 3) Comandos perigosos só no 05-discos.sh =="
if grep -rnE '\b(mkfs(\.[a-z0-9]+)?|wipefs|parted|sgdisk|dd +if=|cryptsetup +(luksFormat|erase)|rm +-rf +/)' \
     --include='*.sh' --include='ipeos-*' . | grep -v 'scripts/05-discos.sh' | grep -v 'testes/verificar.sh'; then
  echo "ERRO: comando perigoso fora do 05-discos.sh"; falhas=$((falhas+1))
else echo "ok"; fi

echo "== 4) Simulação =="
IPEOS_SIMULAR=1 IPEOS_USUARIO=teste bash instalar.sh </dev/null >/dev/null 2>&1 || { echo "simulação do instalar.sh falhou"; falhas=$((falhas+1)); }

((falhas == 0)) && echo "TUDO OK" || { echo "$falhas problema(s)"; exit 1; }
