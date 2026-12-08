#!/usr/bin/env bash
# Usuário, passo 10: dock oculto nos dois monitores, relógio, atalhos, sessão sempre "tudo fechado".
# Rode DENTRO da sessão KDE (Wayland), como seu usuário normal (sem sudo).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/comum.sh"
[[ $EUID -ne 0 ]] || { erro "Rode sem sudo, dentro da sessão KDE."; exit 1; }
[[ "${XDG_SESSION_TYPE:-}" == "wayland" ]] || aviso "Você não está numa sessão Wayland (está em '${XDG_SESSION_TYPE:-?}'). Funciona, mas o IpeOS foi pensado para Wayland."
C="$IPEOS_RAIZ/config"
QDBUS="$(command -v qdbus6 || command -v qdbus-qt6 || true)"

# 1) Atalhos de aplicativo (.desktop): modos Meta+1/2/3, fechar tudo Meta+Shift+Q, WhatsApp.
for f in "$C"/applications/*.desktop; do
  instalar_arquivo "$f" "$HOME/.local/share/applications/$(basename "$f")" 644
done
rodar kbuildsycoca6 >/dev/null 2>&1 || true

# 2) Atalhos do KWin / Plasma
atalho() {  # atalho ARQUIVO GRUPO NOME "atual,padrão,descrição"
  rodar kwriteconfig6 --file "$1" --group "$2" --key "$3" "$4"
}
# Meta+Shift+seta: manda a janela para o outro monitor
atalho kglobalshortcutsrc kwin "Window to Next Screen"     "Meta+Shift+Right,Meta+Shift+Right,Move Window to Next Screen"
atalho kglobalshortcutsrc kwin "Window to Previous Screen" "Meta+Shift+Left,Meta+Shift+Left,Move Window to Previous Screen"
# Meta+Tab: visão geral das janelas abertas (rolagem, estilo "apps recentes" do celular)
atalho kglobalshortcutsrc kwin "Overview" "Meta+Tab,Meta+W,Toggle Overview"
# Meta+1/2/3 normalmente ativam apps da barra de tarefas; soltamos para os modos.
for n in 1 2 3; do
  atalho kglobalshortcutsrc plasmashell "activate task manager entry $n" "none,Meta+$n,Activate Task Manager Entry $n"
done
incerto "Meta+Tab abre a 'Visão Geral' do KWin (grade de janelas). Um carrossel exato estilo celular NÃO existe no Plasma 6 padrão (Cover Switch foi removido). Ver docs/pendencias.md."

# 3) Sempre abrir tudo fechado
rodar kwriteconfig6 --file ksmserverrc --group General --key loginMode emptySession

# 4) Área de trabalho sem ícones: aponta a pasta "Área de Trabalho" para uma pasta vazia
vazia="$HOME/.local/share/ipeos/area-de-trabalho"
rodar mkdir -p "$vazia"
rodar xdg-user-dirs-update --set DESKTOP "$vazia"

# 5) Animações suaves (padrão)
rodar "$IPEOS_RAIZ/bin/ipeos-movimento" suave || true

# 6) Dock nos monitores + relógio
if [[ -n "$QDBUS" && "$IPEOS_SIMULAR" != "1" ]]; then
  log "Montando o dock e o relógio..."
  "$QDBUS" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(cat "$C/plasma/dock-e-relogio.js")"
else
  aviso "qdbus6 não encontrado (ou simulação): dock não montado agora."
fi
log "Pronto. Saia da sessão e entre de novo para os atalhos Meta+1/2/3 valerem."
