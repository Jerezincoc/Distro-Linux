#!/usr/bin/env bash
# Usuário, passo 40: a pergunta "backup agora ou depois?".
# O backup em si roda como ADMINISTRADOR (scripts/08-backup.sh): o seu usuário só pede "faça agora"
# e não consegue apagar o backup. Aqui só ligamos o vigia que faz a pergunta.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/comum.sh"
[[ $EUID -ne 0 ]] || { erro "Rode sem sudo."; exit 1; }

CONF="$HOME/.config/ipeos/backup.conf"
mkdir -p "$HOME/.config/ipeos"

# Pastas vigiadas (as mesmas do backup). Edite o arquivo depois se quiser mais.
pastas=""
for p in "$(xdg-user-dir DOCUMENTS)" "$HOME/Projetos" "/mnt/blender"; do
  [[ -d "$p" ]] && pastas+="$p "
done
if [[ ! -f "$CONF" ]] || grep -q '^ARQ_SENHA=' "$CONF"; then
  log "Criando $CONF"
  [[ "$IPEOS_SIMULAR" == "1" ]] || cat > "$CONF" <<CFG
# Vigia do backup do IpeOS (pastas separadas por espaço; sem espaços nos nomes).
# O QUE entra no backup é definido pelo administrador em /etc/ipeos/backup.conf.
PASTAS="${pastas% }"
ESPERA_SEG=30     # espera depois do último arquivo salvo antes de perguntar
ADIAR_MIN=60      # "Depois" = pergunta de novo em 60 minutos
CFG
fi

[[ -f /etc/systemd/system/ipeos-backup.service ]] || aviso "O backup protegido ainda não foi instalado: rode  sudo ./scripts/08-backup.sh"

instalar_arquivo "$IPEOS_RAIZ/config/systemd-usuario/ipeos-backup-vigia.service" "$HOME/.config/systemd/user/ipeos-backup-vigia.service" 644
rodar systemctl --user daemon-reload
rodar systemctl --user enable --now ipeos-backup-vigia.service
log "Backup ligado. Salve um arquivo em Documentos e espere ~30 s para ver a pergunta."
