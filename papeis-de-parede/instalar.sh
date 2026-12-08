#!/usr/bin/env bash
# Instala o papel de parede IpeOS para o usuário atual (nada de sistema, sem sudo).
set -euo pipefail
aqui="$(cd "$(dirname "$0")" && pwd)"
dest_web="$HOME/.local/share/ipeos/papeis-de-parede/web"
mkdir -p "$dest_web"
cp "$aqui/web/index.html" "$dest_web/"
kpackagetool6 --type Plasma/Wallpaper --install "$aqui/plasma/org.ipeos.wallpaper" 2>/dev/null \
  || kpackagetool6 --type Plasma/Wallpaper --upgrade "$aqui/plasma/org.ipeos.wallpaper"
echo "Pronto. Em Configurações > Papel de parede, escolha 'IpeOS animado'."
echo "Se o caminho da página for diferente, ajuste PastaWeb (padrão: $dest_web/index.html)."
