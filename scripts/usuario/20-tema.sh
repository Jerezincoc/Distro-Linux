#!/usr/bin/env bash
# Usuário, passo 20: cores (claro/escuro com a paleta do ipê), fontes e troca automática.
# As cores aqui são as do briefing v0.3 (docs/pendencias.md: cores de aviso/link ainda provisórias).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/comum.sh"
[[ $EUID -ne 0 ]] || { erro "Rode sem sudo, dentro da sessão KDE."; exit 1; }

DEST="E8B931"                       # amarelo do ipê (padrão, mudável com: ipeos-tema destaque "#RRGGBB")
rgb() { printf '%d,%d,%d' "0x${1:0:2}" "0x${1:2:2}" "0x${1:4:2}"; }

# esquema NOME  fundo  fundo2  fundo3  texto_suave  texto  link
esquema() {
  local nome="$1" bg="$2" alt="$3" btn="$4" suave="$5" fg="$6" link="$7"
  local saida="$HOME/.local/share/color-schemes/$nome.colors"
  log "Gerando esquema $nome"
  [[ "$IPEOS_SIMULAR" == "1" ]] && return 0
  mkdir -p "$(dirname "$saida")"
  {
    echo "[General]"; echo "ColorScheme=$nome"; echo "Name=$nome"; echo "shadeSortColumn=true"
    echo; echo "[KDE]"; echo "contrast=4"
    grupo() {  # grupo NOME fundo alt texto
      echo; echo "[Colors:$1]"
      echo "BackgroundAlternate=$(rgb "$3")"; echo "BackgroundNormal=$(rgb "$2")"
      echo "DecorationFocus=$(rgb $DEST)"; echo "DecorationHover=$(rgb $DEST)"
      echo "ForegroundActive=$(rgb "$link")"; echo "ForegroundInactive=$(rgb "$suave")"
      echo "ForegroundLink=$(rgb "$link")"; echo "ForegroundNegative=$(rgb C0392B)"
      echo "ForegroundNeutral=$(rgb B8860B)"; echo "ForegroundNormal=$(rgb "$4")"
      echo "ForegroundPositive=$(rgb 3E8E5A)"; echo "ForegroundVisited=$(rgb "$suave")"
    }
    grupo Window "$bg" "$alt" "$fg"
    grupo View "$bg" "$alt" "$fg"
    grupo Button "$alt" "$btn" "$fg"
    grupo Tooltip "$alt" "$btn" "$fg"
    grupo Complementary "$bg" "$alt" "$fg"
    grupo Header "$bg" "$alt" "$fg"
    # Seleção: fundo amarelo, texto ESCURO (amarelo sobre claro não lê bem; por isso o amarelo é fundo).
    echo; echo "[Colors:Selection]"
    echo "BackgroundAlternate=$(rgb $DEST)"; echo "BackgroundNormal=$(rgb $DEST)"
    echo "DecorationFocus=$(rgb $DEST)"; echo "DecorationHover=$(rgb $DEST)"
    for k in ForegroundActive ForegroundInactive ForegroundLink ForegroundNormal ForegroundVisited; do
      echo "$k=$(rgb 292824)"; done
    echo "ForegroundNegative=$(rgb 8B1E12)"; echo "ForegroundNeutral=$(rgb 5A4300)"; echo "ForegroundPositive=$(rgb 1F5E38)"
    echo; echo "[WM]"
    echo "activeBackground=$(rgb "$bg")"; echo "activeForeground=$(rgb "$fg")"
    echo "inactiveBackground=$(rgb "$alt")"; echo "inactiveForeground=$(rgb "$suave")"
  } > "$saida"
}
#        nome        fundo  fundo2 fundo3 suave   texto  link
esquema  IpeClaro    F5F3EE EAE7E0 D8D4CB 77746C  292824 7A5C00
esquema  IpeEscuro   201F1D 2A2926 363430 A39F95  EDEAE3 E8B931

# Fontes padrão: Inter (interface) e JetBrains Mono (código)
if fc-list : family | grep -qi '^Inter'; then rodar "$IPEOS_RAIZ/bin/ipeos-fonte" interface "Inter"; else aviso "Fonte Inter não instalada."; fi
if fc-list : family | grep -qi 'JetBrains Mono'; then rodar "$IPEOS_RAIZ/bin/ipeos-fonte" codigo "JetBrains Mono"; else aviso "Fonte JetBrains Mono não instalada."; fi

# Cor de destaque padrão
rodar kwriteconfig6 --file kdeglobals --group General --key AccentColor "$(rgb $DEST)"

# Troca automática claro/escuro (timer do usuário)
for f in ipeos-tema.service ipeos-tema.timer; do
  instalar_arquivo "$IPEOS_RAIZ/config/systemd-usuario/$f" "$HOME/.config/systemd/user/$f" 644
done
rodar systemctl --user daemon-reload
rodar systemctl --user enable --now ipeos-tema.timer
rodar "$IPEOS_RAIZ/bin/ipeos-tema" auto || true
log "Tema pronto. Troque à mão com: ipeos-tema claro | escuro | auto."
