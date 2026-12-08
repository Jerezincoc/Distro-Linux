#!/usr/bin/env bash
# Usuário, passo 60: bolinha de notificação no canto e carrossel de apps recentes (Meta+Tab).
# Rode DENTRO da sessão KDE (Wayland), sem sudo. Pode rodar de novo sem estragar nada.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/comum.sh"
[[ $EUID -ne 0 ]] || { erro "Rode sem sudo, dentro da sessão KDE."; exit 1; }
C="$IPEOS_RAIZ/config"
QDBUS="$(command -v qdbus6 || command -v qdbus-qt6 || true)"

# ---------------------------------------------------------------- 1) Bolinha
# Ajustes: o modelo vai para ~/.config/ipeos/bolinha.conf só se você ainda não tiver um.
if [[ ! -f "$HOME/.config/ipeos/bolinha.conf" ]]; then
  instalar_arquivo "$C/bolinha/bolinha.conf" "$HOME/.config/ipeos/bolinha.conf" 644
fi
instalar_arquivo "$C/applications/ipeos-avisos.desktop" "$HOME/.local/share/applications/ipeos-avisos.desktop" 644

if python3 -c 'import PySide6' 2>/dev/null; then
  # Liga ao entrar na sessão
  instalar_arquivo "$C/autostart/ipeos-bolinha.desktop" "$HOME/.config/autostart/ipeos-bolinha.desktop" 644
  # O pop-up do Plasma fica desligado só para os avisos que a bolinha mostra
  # (eles continuam no histórico, no sino da bandeja).
  for app in ipeos-avisos brave-browser; do
    rodar kwriteconfig6 --file plasmanotifyrc --group Applications --group "$app" --key ShowPopups false
  done
  if [[ "$IPEOS_SIMULAR" != "1" ]] && ! pgrep -f 'ipeos-bolinha$' >/dev/null; then
    (setsid ipeos-bolinha >/dev/null 2>&1 &) || true
  fi
  log "Bolinha ligada. Teste com:  ipeos-bolinha teste"
else
  aviso "PySide6 não instalado (sudo dnf install python3-pyside6). Usando o plano B: aviso nativo do Plasma no canto."
  rodar ipeos-bolinha plano-b || true
fi
incerto "Bolinha: não testada em Plasma real. Se a bolinha não aparecer, rode 'ipeos-bolinha plano-b' (volta o aviso nativo, no canto superior direito)."

# ---------------------------------------------------------------- 2) Carrossel (efeito do KWin)
EF="$IPEOS_RAIZ/plasma/kwin/effects/ipeos-carrossel"
if command -v kpackagetool6 >/dev/null; then
  if kpackagetool6 --type KWin/Effect --list 2>/dev/null | grep -q ipeos-carrossel; then
    rodar kpackagetool6 --type KWin/Effect --upgrade "$EF"
  else
    rodar kpackagetool6 --type KWin/Effect --install "$EF"
  fi
else
  aviso "kpackagetool6 não encontrado: copiando o efeito à mão."
  rodar mkdir -p "$HOME/.local/share/kwin/effects"
  rodar cp -r "$EF" "$HOME/.local/share/kwin/effects/"
fi
rodar kwriteconfig6 --file kwinrc --group Plugins --key ipeos-carrosselEnabled true
# Meta+Tab era da Visão Geral; agora é do carrossel (a Visão Geral fica em Meta+W).
rodar kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "Overview" "Meta+W,Meta+W,Toggle Overview"
if [[ -n "$QDBUS" && "$IPEOS_SIMULAR" != "1" ]]; then
  "$QDBUS" org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect ipeos-carrossel >/dev/null 2>&1 || true
  "$QDBUS" org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect ipeos-carrossel >/dev/null 2>&1 \
    || aviso "Não consegui carregar o efeito agora; ele liga ao sair e entrar na sessão."
fi
log "Carrossel pronto: Meta+Tab. Ligar/desligar em Configurações > Efeitos da área de trabalho > 'IpeOS: apps recentes'."
incerto "Carrossel: não testado em Plasma real (só a aparência foi conferida fora do KWin)."
