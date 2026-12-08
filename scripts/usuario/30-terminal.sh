#!/usr/bin/env bash
# Usuário, passo 30: terminal com visual do Kali (Zsh, prompt de duas linhas).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/comum.sh"
[[ $EUID -ne 0 ]] || { erro "Rode sem sudo."; exit 1; }

instalar_arquivo "$IPEOS_RAIZ/config/terminal/zshrc-ipeos" "$HOME/.config/ipeos/zshrc-ipeos" 644
instalar_arquivo "$IPEOS_RAIZ/config/terminal/IpeOS.profile" "$HOME/.local/share/konsole/IpeOS.profile" 644

# Liga o arquivo acima no seu ~/.zshrc (só uma vez).
linha='source ~/.config/ipeos/zshrc-ipeos   # IpeOS'
if [[ ! -f "$HOME/.zshrc" ]] || ! grep -qF "$linha" "$HOME/.zshrc"; then
  [[ "$IPEOS_SIMULAR" == "1" ]] && echo "[simulação] ~/.zshrc += $linha" || echo "$linha" >> "$HOME/.zshrc"
fi

# Konsole usa o perfil IpeOS por padrão
rodar kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile IpeOS.profile

# Zsh como shell padrão (pede a sua senha)
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != */zsh ]]; then
  confirmar "Trocar o shell padrão para Zsh?" && rodar chsh -s "$(command -v zsh)"
fi
log "Terminal pronto. Abra um Konsole novo."
