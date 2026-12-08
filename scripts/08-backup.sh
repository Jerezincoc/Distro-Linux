#!/usr/bin/env bash
# Passo 8: backup protegido (decisão do usuário).
# O backup roda como ADMINISTRADOR, num repositório que o seu usuário não consegue apagar nem ler.
# Assim, um vírus de resgate ou um agente de IA rodando como você não destrói o backup.
# Pré-requisito: HD de backup montado em /mnt/backup (scripts/05-discos.sh montar).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/comum.sh"
exigir_root
u="$(usuario_alvo)"
casa="$(pasta_usuario "$u" 2>/dev/null || echo "/home/$u")"
DESTINO=/mnt/backup/restic
SENHA=/etc/ipeos/restic-senha

# 1) Pastas do backup (as mesmas que o vigia observa). Uma por linha: nomes com espaço funcionam.
docs="$(sudo -u "$u" xdg-user-dir DOCUMENTS 2>/dev/null || echo "$casa/Documentos")"
pastas="$(printf '%s\n' "$docs" "$casa/Projetos" "/mnt/blender")"
if [[ ! -f /etc/ipeos/backup.conf ]]; then
  log "Criando /etc/ipeos/backup.conf"
  if [[ "$IPEOS_SIMULAR" == "1" ]]; then echo "[simulação] pastas: $pastas"
  else
    install -d -m 755 /etc/ipeos
    umask 077
    cat > /etc/ipeos/backup.conf <<CFG
# Backup do IpeOS (só o administrador edita). Uma pasta por linha dentro das aspas.
PASTAS="$pastas"
DESTINO="$DESTINO"
ARQ_SENHA="$SENHA"
CFG
    chmod 600 /etc/ipeos/backup.conf
  fi
fi

# 2) Senha do backup: só do administrador.
if [[ ! -f "$SENHA" ]]; then
  antiga="$casa/.config/ipeos/restic-senha"
  if [[ -f "$antiga" && -d "$DESTINO" ]]; then
    log "Adotando o backup que já existia (a senha antiga passa a ser do administrador)."
    rodar install -D -m 600 -o root -g root "$antiga" "$SENHA"
    aviso "Pode apagar $antiga depois de anotar a senha fora do PC."
  else
    log "Criando a senha do backup em $SENHA"
    if [[ "$IPEOS_SIMULAR" != "1" ]]; then
      install -d -m 755 /etc/ipeos
      (umask 077; head -c 32 /dev/urandom | base64 > "$SENHA")
      echo; echo "Senha do backup (ANOTE e guarde fora do PC, sem ela o backup não abre):"
      cat "$SENHA"; echo
    fi
  fi
fi

# 3) O disco de backup passa a ser só do administrador.
if mountpoint -q /mnt/backup; then
  rodar chown root:root /mnt/backup
  rodar chmod 755 /mnt/backup
  if [[ -d "$DESTINO" ]]; then
    rodar chown -R root:root "$DESTINO"
    rodar chmod 700 "$DESTINO"
  elif [[ "$IPEOS_SIMULAR" != "1" ]]; then
    log "Iniciando o repositório de backup em $DESTINO"
    install -d -m 700 "$DESTINO"
    RESTIC_CACHE_DIR=/var/cache/ipeos-restic restic -r "$DESTINO" --password-file "$SENHA" init
  fi
else
  aviso "/mnt/backup não está montado. Rode scripts/05-discos.sh montar e depois este passo de novo."
fi

# 4) Serviço + permissão para o seu usuário só LIGAR o backup.
instalar_arquivo "$IPEOS_RAIZ/bin/ipeos-backup-agora" /usr/local/bin/ipeos-backup-agora 755
instalar_arquivo "$IPEOS_RAIZ/config/systemd-sistema/ipeos-backup.service" /etc/systemd/system/ipeos-backup.service
if [[ "$IPEOS_SIMULAR" == "1" ]]; then
  echo "[simulação] criaria /etc/polkit-1/rules.d/50-ipeos-backup.rules para o usuário $u"
else
  sed "s/__USUARIO__/$u/" "$IPEOS_RAIZ/config/polkit/50-ipeos-backup.rules" > /etc/polkit-1/rules.d/50-ipeos-backup.rules
  chmod 644 /etc/polkit-1/rules.d/50-ipeos-backup.rules
fi
rodar systemctl daemon-reload
log "Backup protegido pronto. Teste: salve um arquivo em Documentos e responda 'Agora'."
log "Ver os backups: sudo ipeos-backup-agora --lista"
