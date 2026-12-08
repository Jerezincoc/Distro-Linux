#!/usr/bin/env bash
# Rode DENTRO da máquina virtual, depois de instalar e reiniciar. Só lê, não altera nada.
# Cada linha: OK / FALHA / AVISO.
# shellcheck disable=SC2015  # ok/falha/aviso nunca falham, então A && B || C é seguro
ok()   { echo "OK     $1"; }
falha(){ echo "FALHA  $1"; }
aviso(){ echo "AVISO  $1"; }
serv_ativo() { systemctl is-active --quiet "$1"; }
serv_off()   { ! systemctl is-active --quiet "$1" && ! systemctl is-enabled --quiet "$1" 2>/dev/null; }

[ "${XDG_SESSION_TYPE:-}" = wayland ] && ok "Sessão Wayland" || falha "Sessão não é Wayland (${XDG_SESSION_TYPE:-?})"
serv_off cups.service && ok "CUPS (impressão) desligado" || falha "CUPS ligado"
serv_ativo firewalld && ok "Firewall ativo" || falha "firewalld não está ativo"
serv_ativo bluetooth.service && aviso "Bluetooth rodando (esperado: só sob demanda)" || ok "Bluetooth parado"
swapon --show 2>/dev/null | grep -qi zram && ok "zram ativo" || falha "zram não está ativo"
tem_app() { command -v "$1" >/dev/null 2>&1 || rpm -q "$1" >/dev/null 2>&1 || flatpak list 2>/dev/null | grep -qi "$1"; }
for p in blender onlyoffice steam okular python3 git; do
  tem_app "$p" && ok "App/pacote: $p" || falha "App/pacote ausente: $p"
done
fc-list | grep -qi "Inter" && ok "Fonte Inter" || falha "Fonte Inter ausente"
fc-list | grep -qi "JetBrains Mono" && ok "Fonte JetBrains Mono" || falha "JetBrains Mono ausente"
lsblk -o FSTYPE | grep -q crypto_LUKS && ok "Disco criptografado (LUKS)" || falha "Nenhum disco LUKS"
[ -e /dev/tpm0 ] || [ -e /dev/tpmrm0 ] && ok "TPM visível (na VM precisa de TPM virtual)" || aviso "Sem TPM na VM: destrave automático só testa no PC real"
rpm -q dnf5-plugin-automatic >/dev/null 2>&1 || rpm -q dnf-automatic >/dev/null 2>&1 \
  && ok "Atualização automática instalada" || falha "dnf-automatic ausente"
command -v snapper >/dev/null && ok "Snapper (restauração)" || aviso "Sem ferramenta de ponto de restauração"
if command -v kreadconfig6 >/dev/null; then
  kreadconfig6 --file kdeglobals --group General --key AccentColor | grep -q . && ok "Cor de destaque definida" || aviso "Cor de destaque não definida"
fi
# RAM parada: aguarde 3 min após o login sem abrir nada
usado=$(free -m | awk '/^Mem:/{print $3}')
echo "RAM usada agora: ${usado} MB (alvo 1500–2500 MB, ocioso, sem abrir apps)"
if [ "$usado" -le 2500 ]; then ok "RAM dentro da meta"; else falha "RAM acima de 2500 MB"; fi
echo "Obs.: na VM o valor inclui o convidado inteiro; no PC real pode diferir."
