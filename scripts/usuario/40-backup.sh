#!/usr/bin/env bash
# Usuário, passo 40: backup que pergunta "agora ou depois" (restic, incremental, para o HD).
# Pré-requisito: o HD de backup montado em /mnt/backup (scripts/05-discos.sh montar).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/comum.sh"
[[ $EUID -ne 0 ]] || { erro "Rode sem sudo."; exit 1; }

CONF="$HOME/.config/ipeos/backup.conf"
SENHA="$HOME/.config/ipeos/restic-senha"
DESTINO="/mnt/backup/restic"
mkdir -p "$HOME/.config/ipeos"

# Pastas vigiadas: só as que existem. Edite o arquivo depois se quiser mais.
pastas=""
for p in "$(xdg-user-dir DOCUMENTS)" "$HOME/Projetos" "/mnt/blender"; do
  [[ -d "$p" ]] && pastas+="$p "
done
if [[ ! -f "$CONF" ]]; then
  log "Criando $CONF"
  [[ "$IPEOS_SIMULAR" == "1" ]] || cat > "$CONF" <<CFG
# Configuração do backup do IpeOS (pastas separadas por espaço; sem espaços nos nomes).
PASTAS="${pastas% }"
DESTINO="$DESTINO"
ARQ_SENHA="$SENHA"
ESPERA_SEG=30     # espera depois do último arquivo salvo antes de perguntar
ADIAR_MIN=60      # "Depois" = pergunta de novo em 60 minutos
CFG
fi

# Senha do backup (o restic criptografa tudo). Sem ela, o backup NÃO abre.
if [[ ! -f "$SENHA" ]]; then
  log "Criando senha do backup em $SENHA"
  if [[ "$IPEOS_SIMULAR" != "1" ]]; then
    umask 077; head -c 32 /dev/urandom | base64 > "$SENHA"
  fi
  aviso "GUARDE uma cópia dessa senha fora do PC (papel/cofre). Sem ela o backup não pode ser aberto."
fi

# Cria o repositório de backup, se o HD estiver ligado.
if mountpoint -q /mnt/backup; then
  if ! restic -r "$DESTINO" --password-file "$SENHA" cat config >/dev/null 2>&1; then
    log "Iniciando o repositório de backup em $DESTINO"
    rodar restic -r "$DESTINO" --password-file "$SENHA" init
  fi
else
  aviso "/mnt/backup não está montado. Rode scripts/05-discos.sh montar e depois este passo de novo."
fi

instalar_arquivo "$IPEOS_RAIZ/config/systemd-usuario/ipeos-backup-vigia.service" "$HOME/.config/systemd/user/ipeos-backup-vigia.service" 644
rodar systemctl --user daemon-reload
rodar systemctl --user enable --now ipeos-backup-vigia.service
log "Backup ligado. Salve um arquivo em Documentos e espere ~30 s para ver a pergunta."
