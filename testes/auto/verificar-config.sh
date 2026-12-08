#!/usr/bin/env bash
# Confere se o repositório menciona o que foi decidido (pacotes, serviços, ajustes).
# Procura as palavras em qualquer arquivo fora de testes/ e .git/. Não instala nada.
# Use: testes/auto/verificar-config.sh   (saída: OK / FALTA por item)
set -u
raiz="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
falta=0
checa() { # descrição, regex
  if grep -rEqi --exclude-dir=.git --exclude-dir=testes -- "$2" "$raiz"; then echo "OK    $1"
  else echo "FALTA $1"; falta=$((falta+1)); fi
}
echo "== Pacotes/apps =="
checa "Blender" 'blender'
checa "OnlyOffice" 'onlyoffice'
checa "Steam" 'steam'
checa "Brave" 'brave'
checa "Okular" 'okular'
checa "Obsidian" 'obsidian'
checa "VSCodium" 'codium'
checa "Python e Git" 'python3'
checa "Krita" 'krita'
checa "Nmap/Wireshark (opcional, só uso próprio)" 'nmap|wireshark'
checa "Fontes Inter e JetBrains Mono" 'inter-fonts|Inter[ ,"]|jetbrains'
echo "== Sistema =="
checa "Sessão Wayland" 'wayland'
checa "zram" 'zram'
checa "Impressão (CUPS) desligada" 'cups'
checa "Bluetooth sob demanda" 'bluetooth'
checa "Firewall" 'firewall'
checa "TPM / criptografia" 'tpm|luks|clevis'
checa "Atualizações automáticas" 'dnf5?-automatic|PackageKit|offline-update'
checa "Ponto de restauração (snapshot)" 'snapper|btrfs|timeshift'
checa "Sandbox (Flatpak)" 'flatpak'
echo "== Interface =="
checa "Dock (Latte ou painel Plasma)" 'latte|dock'
checa "Atalho Meta+Shift+seta" 'Meta\+Shift|Window to Next Screen'
checa "Modos Jogo/Estudo/Standby" 'standby'
checa "Cor ipê #E8B931" 'E8B931'
echo; echo "Itens faltando: $falta"
[ "$falta" -eq 0 ]
