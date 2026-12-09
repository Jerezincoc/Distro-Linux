#!/usr/bin/env bash
# Passo 2: instala os programas das listas em pacotes/.
# Idempotente: o que já está instalado é pulado.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/comum.sh"
exigir_root

# ---- dnf ----
mapfile -t todos < <(ler_lista "$IPEOS_RAIZ/pacotes/dnf.txt")
faltando=()
for p in "${todos[@]}"; do
  rpm -q "$p" >/dev/null 2>&1 || faltando+=("$p")
done
if ((${#faltando[@]})); then
  log "Instalando ${#faltando[@]} pacotes com o dnf (um de cada vez: se um falhar, os outros continuam)..."
  nao_instalados=()
  for p in "${faltando[@]}"; do
    rodar dnf install -y --skip-unavailable "$p" || true
    if [[ "$IPEOS_SIMULAR" != "1" ]] && ! rpm -q "$p" >/dev/null 2>&1; then
      aviso "Pacote não instalado (nome mudou, não existe ou conflita): $p"
      nao_instalados+=("$p")
    fi
  done
  ((${#nao_instalados[@]})) && aviso "Resumo, não instalados: ${nao_instalados[*]}"
else
  log "Todos os pacotes do dnf já estão instalados."
fi

# Wireshark: deixa o seu usuário capturar pacotes sem ser administrador.
if getent group wireshark >/dev/null 2>&1; then
  u="$(usuario_alvo)"
  id -nG "$u" 2>/dev/null | grep -qw wireshark || rodar usermod -aG wireshark "$u"
fi

# ---- Flatpak ----
mapfile -t apps < <(ler_lista "$IPEOS_RAIZ/pacotes/flatpak.txt" | awk '{print $1}')
for app in "${apps[@]}"; do
  if flatpak info "$app" >/dev/null 2>&1; then continue; fi
  log "Instalando (Flatpak) $app"
  rodar flatpak install -y --noninteractive flathub "$app" || aviso "Não consegui instalar $app"
done

# ---- CurseForge ----
incerto "App do CurseForge no Linux: não confirmei uma versão oficial e estável. NÃO instalado automaticamente."
incerto "Veja docs/pendencias.md. Enquanto isso, o Minecraft oficial já funciona sem o CurseForge."
log "Pacotes prontos."
