#!/usr/bin/env bash
# Funções comuns usadas por todos os scripts do IpeOS.
# Este arquivo NÃO é executado sozinho: os outros scripts fazem "source" dele.

# shellcheck disable=SC2034
IPEOS_RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# Se IPEOS_SIMULAR=1, nada é alterado: os scripts só mostram o que fariam.
IPEOS_SIMULAR="${IPEOS_SIMULAR:-0}"

log()   { printf '\033[1;32m[IpeOS]\033[0m %s\n' "$*"; }
aviso() { printf '\033[1;33m[IpeOS aviso]\033[0m %s\n' "$*" >&2; }
erro()  { printf '\033[1;31m[IpeOS erro]\033[0m %s\n' "$*" >&2; }
incerto() { printf '\033[1;35m[IpeOS NÃO CONFIRMADO]\033[0m %s\n' "$*" >&2; }

# Roda um comando, ou apenas mostra o comando quando está em simulação.
rodar() {
  if [[ "$IPEOS_SIMULAR" == "1" ]]; then
    printf '\033[0;36m[simulação]\033[0m %s\n' "$*"
  else
    "$@"
  fi
}

exigir_root() {
  if [[ $EUID -ne 0 && "$IPEOS_SIMULAR" != "1" ]]; then
    erro "Este script precisa de administrador. Rode com: sudo $0"
    exit 1
  fi
}

# Descobre qual é o usuário "de verdade" (quem chamou o sudo).
usuario_alvo() {
  local u="${IPEOS_USUARIO:-${SUDO_USER:-}}"
  if [[ -z "$u" || "$u" == "root" ]]; then
    if [[ "$IPEOS_SIMULAR" == "1" ]]; then echo "usuario"; return; fi
    erro "Não sei qual é o seu usuário. Rode com sudo (ex.: sudo ./instalar.sh) ou defina IPEOS_USUARIO=seunome."
    exit 1
  fi
  echo "$u"
}

pasta_usuario() { getent passwd "$1" | cut -d: -f6; }

# Pergunta simples. Resposta padrão = NÃO (só "s" ou "sim" aceitam).
confirmar() {
  local resp
  read -r -p "$1 [s/N] " resp </dev/tty || return 1
  [[ "$resp" == "s" || "$resp" == "S" || "$resp" == "sim" ]]
}

# Pergunta forte, para coisas perigosas (apagar/formatar disco):
# a pessoa precisa DIGITAR a frase exata. Nunca é pulada, nem em simulação
# (em simulação ela só é mostrada).
confirmar_forte() {
  local texto="$1" frase="$2" resp
  echo
  printf '\033[1;31m%s\033[0m\n' "$texto"
  if [[ "$IPEOS_SIMULAR" == "1" ]]; then
    echo "[simulação] pediria para digitar: $frase"
    return 1
  fi
  read -r -p "Para continuar, digite exatamente: $frase  > " resp </dev/tty || return 1
  [[ "$resp" == "$frase" ]]
}

# Copia um arquivo só se for diferente (idempotente).
# uso: instalar_arquivo ORIGEM DESTINO MODO
instalar_arquivo() {
  local origem="$1" destino="$2" modo="${3:-644}"
  if [[ -f "$destino" ]] && cmp -s "$origem" "$destino"; then return 0; fi
  log "Instalando $destino"
  rodar install -D -m "$modo" "$origem" "$destino"
}

# Lê uma lista de pacotes (ignora comentários e linhas vazias).
ler_lista() { sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e '/^$/d' "$1"; }
