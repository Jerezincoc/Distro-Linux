#!/usr/bin/env bash
# Passo 5: discos de jogos, Blender e backup.
#
# SEGURANÇA: este script NUNCA formata nada sozinho.
#   ./05-discos.sh listar                 -> só mostra os discos (não altera nada)
#   ./05-discos.sh montar                 -> liga na inicialização os discos JÁ formatados e etiquetados
#   ./05-discos.sh formatar /dev/sdX ROT  -> formata UM disco, só depois de você digitar uma frase de confirmação
#
# Etiquetas esperadas: IPEOS-JOGOS (512 GB), IPEOS-BLENDER (480 GB), IPEOS-BACKUP (HD 500 GB).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/comum.sh"
exigir_root

declare -A PONTO=( [IPEOS-JOGOS]=/mnt/jogos [IPEOS-BLENDER]=/mnt/blender [IPEOS-BACKUP]=/mnt/backup )

listar() {
  lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINTS,MODEL
  echo; echo "Etiquetas que o IpeOS procura: ${!PONTO[*]}"
}

montar() {
  u="$(usuario_alvo)"
  for rot in "${!PONTO[@]}"; do
    pt="${PONTO[$rot]}"
    if ! lsblk -rno LABEL | grep -qx "$rot" && [[ "$IPEOS_SIMULAR" != "1" ]]; then
      aviso "Disco com etiqueta $rot não encontrado (ok se ainda não preparou)."
      continue
    fi
    rodar mkdir -p "$pt"
    # Liga pelo UUID (identidade única do disco), não pela etiqueta: um pendrive com a
    # mesma etiqueta não pode "se passar" pelo disco de backup.
    # "nofail" = o PC liga mesmo se esse disco estiver ausente. "noatime" = menos gravações.
    # "nosuid,nodev" = arquivos desse disco não ganham poderes de administrador.
    if ! grep -qE "^[^#]*[[:space:]]${pt}[[:space:]]" /etc/fstab; then
      mapfile -t uuids < <(lsblk -rno UUID,LABEL | awk -v r="$rot" '$2==r && $1!="" {print $1}')
      if ((${#uuids[@]} > 1)); then
        aviso "Mais de um disco com a etiqueta $rot. Não vou adivinhar qual é: deixe só um ligado e rode de novo."
        continue
      fi
      uuid="${uuids[0]:-UUID-DO-DISCO}"
      linha="UUID=$uuid  $pt  ext4  defaults,noatime,nosuid,nodev,nofail,x-systemd.device-timeout=5s  0 2  # $rot"
      log "Adicionando $rot em /etc/fstab"
      if [[ "$IPEOS_SIMULAR" == "1" ]]; then echo "[simulação] fstab += $linha"
      else cp -n /etc/fstab /etc/fstab.ipeos-original; echo "$linha" >> /etc/fstab; fi
    elif grep -qE "^[^#]*LABEL=${rot}[[:space:]]" /etc/fstab; then
      aviso "$pt está no /etc/fstab pela etiqueta (LABEL=$rot). Mais seguro trocar por UUID=... (veja: lsblk -o NAME,UUID,LABEL)."
    fi
    rodar systemctl daemon-reload
    mountpoint -q "$pt" || rodar mount "$pt" || aviso "Não consegui montar $pt"
    # Jogos e Blender: a pasta é sua. Backup: fica só do administrador (scripts/08-backup.sh),
    # para nenhum programa seu conseguir apagar o backup.
    if [[ "$rot" != "IPEOS-BACKUP" ]]; then
      [[ -d "$pt" ]] && rodar chown "$u:$u" "$pt" || true
    fi
  done
  log "Dica: no Steam, adicione /mnt/jogos como biblioteca. O Blender grava em /mnt/blender."
}

formatar() {
  local dev="${1:-}" rot="${2:-}"
  [[ -n "$dev" && -n "$rot" ]] || { erro "Uso: $0 formatar /dev/sdX IPEOS-JOGOS|IPEOS-BLENDER|IPEOS-BACKUP"; exit 1; }
  [[ -n "${PONTO[$rot]:-}" ]] || { erro "Etiqueta inválida: $rot"; exit 1; }
  [[ -b "$dev" ]] || { erro "$dev não é um disco."; exit 1; }
  dev="$(readlink -f "$dev")"   # /dev/disk/by-id/... vira /dev/sdX

  # Só aceita o disco inteiro (ex.: /dev/sdb), nunca uma partição (ex.: /dev/sdb1).
  if [[ "$(lsblk -dno TYPE "$dev" 2>/dev/null)" != "disk" ]]; then
    erro "$dev não é um disco inteiro (é partição ou outro tipo). Use o nome do disco, ex.: /dev/sdb."; exit 1
  fi
  # Nunca mexe no disco onde o sistema está (/, /boot, /boot/efi, /home), mesmo com
  # Btrfs e criptografia no meio: sobe a "árvore" de cada um até achar o disco físico.
  local alvo disco
  for alvo in / /boot /boot/efi /home; do
    findmnt -n "$alvo" >/dev/null 2>&1 || continue
    while read -r disco; do
      if [[ "$disco" == "$dev" ]]; then erro "$dev é o disco do sistema. Recusado."; exit 1; fi
    done < <(lsblk -rnspo NAME,TYPE "$(findmnt -nvo SOURCE "$alvo")" 2>/dev/null | awk '$2=="disk"{print $1}')
  done
  # Nunca mexe em disco com algo montado.
  if lsblk -rno MOUNTPOINTS "$dev" | grep -q .; then erro "$dev tem partições em uso (montadas). Desmonte antes."; exit 1; fi

  echo "Você pediu para formatar: $dev (rótulo $rot)"
  lsblk -o NAME,SIZE,FSTYPE,LABEL,MODEL "$dev"
  echo "TUDO que está nesse disco será APAGADO e não tem como desfazer."
  confirmar_forte "Confira se o disco acima é mesmo o certo e se não tem nada importante." "APAGAR $dev" || { log "Cancelado. Nada foi alterado."; exit 1; }

  rodar wipefs -a "$dev"
  rodar parted -s "$dev" mklabel gpt mkpart "$rot" ext4 1MiB 100%
  # O nome da partição muda conforme o tipo de disco (sda1, nvme0n1p1).
  part="${dev}1"; [[ "$dev" == *nvme* || "$dev" == *mmcblk* ]] && part="${dev}p1"
  rodar partprobe "$dev"; rodar sleep 2
  rodar mkfs.ext4 -F -L "$rot" "$part"
  log "Pronto: $part formatado como $rot. Agora rode: $0 montar"
}

case "${1:-listar}" in
  listar)   listar ;;
  montar)   montar ;;
  formatar) shift; formatar "$@" ;;
  *) erro "Comandos: listar | montar | formatar DISCO ETIQUETA"; exit 1 ;;
esac
