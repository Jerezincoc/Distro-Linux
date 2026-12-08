#!/usr/bin/env bash
# Roda shellcheck em todos os scripts .sh do repositório. Uso: testes/auto/lint-scripts.sh
set -u
raiz="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
command -v shellcheck >/dev/null || { echo "ERRO: instale o shellcheck (dnf install ShellCheck)"; exit 2; }
mapfile -t arqs < <(find "$raiz" -name '*.sh' -not -path '*/.git/*')
[ "${#arqs[@]}" -gt 0 ] || { echo "Nenhum script .sh encontrado."; exit 0; }
shellcheck -x "${arqs[@]}" && echo "OK: ${#arqs[@]} scripts sem problemas"
