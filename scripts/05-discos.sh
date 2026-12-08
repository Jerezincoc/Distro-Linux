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
    # "nofail" = o PC liga mesmo se esse disco estiver ausente. "noatime" = menos gravações.
    linha="LABEL=$rot  $pt  ext4  defaults,noatime,nofail,x-systemd.device-timeout=5s  0 2"
    if ! grep -q "LABEL=$rot" /etc/fstab; then
      log "Adicionando $rot em /etc/fstab"
      if [[ "$IPEOS_SIMULAR" == "1" ]]; then echo "[simulação] fstab += $linha"
      else cp -n /etc/fstab /etc/fstab.ipeos-original; echo "$linha" >> /etc/fstab; fi
    fi
    rodar systemctl daemon-reload
    mountpoint -q "$pt" || rodar mount "$pt" || aviso "Não consegui montar $pt"
    # Dá a pasta ao seu usuário (senão só o administrador escreve).
    [[ -d "$pt" ]] && rodar chown "$u:$u" "$pt" || true
  done
  log "Dica: no Steam, adicione /mnt/jogos como biblioteca. O Blender grava em /mnt/blender."
}

formatar() {
  local dev="${1:-}" rot="${2:-}"
  [[ -n "$dev" && -n "$rot" ]] || { erro "Uso: $0 formatar /dev/sdX IPEOS-JOGOS|IPEOS-BLENDER|IPEOS-BACKUP"; exit 1; }
  [[ -n "${PONTO[$rot]:-}" ]] || { erro "Etiqueta inválida: $rot"; exit 1; }
  [[ -b "$dev" ]] || { erro "$dev não é um disco."; exit 1; }

  # Nunca mexe no disco onde o sistema está rodando.
  local raiz; raiz="$(lsblk -no PKNAME "$(findmnt -no SOURCE /)" 2>/dev/null | head -1 || true)"
  if [[ -n "$raiz" && "$dev" == "/dev/$raiz" ]]; then erro "$dev é o disco do sistema. Recusado."; exit 1; fi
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
