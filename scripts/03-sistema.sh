#!/usr/bin/env bash
# Passo 3: leveza e segurança do sistema:
#  - memória comprimida (zram)
#  - serviços desligados (impressão, Bluetooth só quando o receptor USB é ligado, etc.)
#  - firewall fechado
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/comum.sh"
exigir_root
C="$IPEOS_RAIZ/config/sistema"

# --- zram: usa parte da RAM como "swap" comprimido, bem mais rápido que disco ---
instalar_arquivo "$C/zram-generator.conf" /etc/systemd/zram-generator.conf
instalar_arquivo "$C/99-ipeos.conf" /etc/sysctl.d/99-ipeos.conf
rodar sysctl --system >/dev/null || true

# --- Serviços que você não usa ---
# Lista: impressão (você não tem impressora), modem, descoberta de rede local.
for s in cups.service cups.socket cups.path cups-browsed.service ModemManager.service avahi-daemon.service avahi-daemon.socket; do
  if systemctl list-unit-files "$s" 2>/dev/null | grep -q "^$s"; then
    log "Desligando $s"
    rodar systemctl disable --now "$s" || aviso "Não deu para desligar $s (ok se não existir)"
  fi
done

# --- Bluetooth sob demanda ---
# O serviço fica desligado. Quando o receptor USB Bluetooth é espetado, o udev liga o serviço.
if systemctl list-unit-files bluetooth.service 2>/dev/null | grep -q '^bluetooth.service'; then
  rodar systemctl disable --now bluetooth.service || true
fi
instalar_arquivo "$C/90-ipeos-bluetooth.rules" /etc/udev/rules.d/90-ipeos-bluetooth.rules
rodar udevadm control --reload || true
incerto "Bluetooth sob demanda via regra do udev: precisa ser testado com o seu receptor USB (docs/testes-vm.md)."

# --- Firewall: só o necessário ---
if systemctl list-unit-files firewalld.service 2>/dev/null | grep -q firewalld || [[ "$IPEOS_SIMULAR" == "1" ]]; then
  rodar systemctl enable --now firewalld
  # A zona padrão do Fedora Workstation abre as portas 1025-65535. Usamos "public" (mais fechada).
  rodar firewall-cmd --set-default-zone=public
  for srv in ssh cockpit samba-client mdns; do
    rodar firewall-cmd --permanent --zone=public --remove-service="$srv" >/dev/null 2>&1 || true
  done
  rodar firewall-cmd --reload || true
fi

# --- Sem reabrir programas ao ligar: o IpeOS começa com tudo fechado ---
log "Passo 3 concluído. (A parte de 'começar tudo fechado' é do usuário: ./instalar-usuario.sh)"
