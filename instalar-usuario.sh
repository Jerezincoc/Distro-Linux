#!/usr/bin/env bash
# IpeOS: instalador da PARTE DO USUÁRIO (dock, atalhos, tema, terminal, backup, avisos).
# Rode DENTRO da sessão KDE, sem sudo:   ./instalar-usuario.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
for p in 10-desktop 20-tema 30-terminal 40-backup 50-avisos 60-bolinha-e-carrossel; do
  echo "=== $p ==="
  bash "scripts/usuario/$p.sh"
done
echo "[IpeOS] Pronto. Saia da sessão e entre de novo."
