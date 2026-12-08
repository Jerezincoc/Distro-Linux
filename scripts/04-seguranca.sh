#!/usr/bin/env bash
# Passo 4: disco com destrave pelo TPM + permissões dos aplicativos em sandbox (Flatpak).
# O TPM só é configurado se você confirmar. Nada é apagado aqui.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/comum.sh"
exigir_root
u="$(usuario_alvo)"

# ---------------- Sandbox: permissões dos apps ----------------
# Regra: começa SEM acesso aos seus arquivos e libera só o que cada app precisa.
# Atenção: "--reset" só apaga ajustes antigos; as permissões que o próprio app pede
# continuam. Vários pedem o disco inteiro (Blender, Krita, OnlyOffice: "host";
# Obsidian: "home" e /mnt; Steam: /mnt). Por isso NEGAMOS esses acessos amplos
# primeiro e depois liberamos só as pastas da lista. Abrir um arquivo pela janela
# "Abrir" do sistema continua funcionando (é você quem escolhe o arquivo).
NEGAR_AMPLO=(--nofilesystem=host --nofilesystem=host-os --nofilesystem=host-etc
             --nofilesystem=home --nofilesystem=/mnt --nofilesystem=/media --nofilesystem=/run/media
             --no-talk-name=org.freedesktop.Flatpak)   # este último impede o app de rodar comandos fora do sandbox
liberar() {  # liberar APP permissão1 permissão2 ...
  local app="$1"; shift
  flatpak info "$app" >/dev/null 2>&1 || { aviso "$app não instalado, pulando permissões."; return 0; }
  rodar sudo -u "$u" flatpak override --user --reset "$app"
  rodar sudo -u "$u" flatpak override --user "$app" "${NEGAR_AMPLO[@]}" "$@"
}
liberar org.blender.Blender        --filesystem=/mnt/blender --filesystem=xdg-documents
liberar net.blockbench.Blockbench  --filesystem=/mnt/blender
liberar org.kde.krita              --filesystem=/mnt/blender --filesystem=xdg-pictures --filesystem=xdg-documents
liberar org.onlyoffice.desktopeditors --filesystem=xdg-documents --filesystem=xdg-download
liberar md.obsidian.Obsidian       --filesystem=xdg-documents
liberar com.valvesoftware.Steam    --filesystem=/mnt/jogos
liberar com.mojang.Minecraft       --filesystem=/mnt/jogos
log "Permissões dos aplicativos aplicadas."

# ---------------- TPM: destravar o disco sozinho ----------------
echo
log "Destrave do disco pelo TPM (opcional agora, pode ser feito depois)."
if [[ ! -e /dev/tpmrm0 && "$IPEOS_SIMULAR" != "1" ]]; then
  aviso "Não achei o TPM (/dev/tpmrm0). Ative o 'fTPM' (AMD) na BIOS e tente de novo."
  exit 0
fi
mapfile -t luks < <(lsblk -rno PATH,FSTYPE 2>/dev/null | awk '$2=="crypto_LUKS"{print $1}')
if ((${#luks[@]} == 0)); then
  aviso "Nenhum disco criptografado (LUKS) encontrado. Marque 'Criptografar' ao instalar o Fedora, depois rode este passo."
  exit 0
fi
# Sem Secure Boot ligado, o TPM entrega a chave para QUALQUER sistema que der boot
# (até um pendrive). Então recusamos configurar o TPM com Secure Boot desligado.
if [[ "$IPEOS_SIMULAR" != "1" ]] && ! mokutil --sb-state 2>/dev/null | grep -qi 'SecureBoot enabled'; then
  erro "Secure Boot está DESLIGADO (ou não consegui confirmar com 'mokutil --sb-state')."
  erro "Ligue o Secure Boot na BIOS e rode este passo de novo. Nada foi alterado."
  exit 1
fi
echo "Discos criptografados encontrados:"; printf '  %s\n' "${luks[@]}"
read -r -p "Qual deles é o do sistema (digite o caminho completo, ex. /dev/nvme0n1p3)? " disco </dev/tty
[[ " ${luks[*]} " == *" $disco "* ]] || { erro "Esse não está na lista."; exit 1; }

aviso "O TPM destrava o disco só se o boot estiver 'íntegro' (Secure Boot ligado)."
aviso "Se você mudar a BIOS ou o Secure Boot, ele vai pedir a senha. Por isso MANTENHA a senha do disco guardada."
confirmar "Registrar o TPM como forma de destravar $disco?" || { log "Ok, nada foi alterado."; exit 0; }

# Chave de recuperação: um código longo para guardar em papel/cofre (não substitui a senha).
if confirmar "Gerar também uma chave de recuperação (recomendado)?"; then
  rodar systemd-cryptenroll --recovery-key "$disco"
  aviso "ANOTE a chave que apareceu acima e guarde fora do computador."
fi
rodar systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 "$disco"

# Avisa o sistema de boot para usar o TPM ao abrir esse disco.
uuid="$(blkid -s UUID -o value "$disco" 2>/dev/null || echo)"
if [[ -n "$uuid" && -f /etc/crypttab ]] && grep -q "$uuid" /etc/crypttab; then
  if ! grep "$uuid" /etc/crypttab | grep -q 'tpm2-device'; then
    rodar cp -n /etc/crypttab /etc/crypttab.ipeos-original
    # Campos do crypttab: nome  disco  chave  opções. Se não há opções, cria; senão acrescenta.
    if [[ "$IPEOS_SIMULAR" == "1" ]]; then
      echo "[simulação] acrescentaria tpm2-device=auto na linha de $uuid em /etc/crypttab"
    else
      awk -v u="$uuid" '$0 ~ u && $1 !~ /^#/ { if (NF==2) $3="none"; if (NF<=3) $4="tpm2-device=auto"; else $4=$4",tpm2-device=auto" } {print}' \
        OFS=' ' /etc/crypttab > /etc/crypttab.ipeos-novo && mv /etc/crypttab.ipeos-novo /etc/crypttab
    fi
    log "Confira /etc/crypttab (cópia do original em /etc/crypttab.ipeos-original)."
  fi
fi
rodar dracut -f --regenerate-all
log "TPM configurado. Reinicie para testar. Se não destravar sozinho, use a senha e veja docs/pendencias.md."
