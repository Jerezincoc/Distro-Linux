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
  log "Instalando ${#faltando[@]} pacotes com o dnf..."
  # --skip-unavailable: se um nome não existir, o dnf pula em vez de parar tudo.
  rodar dnf install -y --skip-unavailable "${faltando[@]}"
  # Mostra o que não foi possível instalar.
  if [[ "$IPEOS_SIMULAR" != "1" ]]; then
    for p in "${faltando[@]}"; do
      rpm -q "$p" >/dev/null 2>&1 || aviso "Pacote não instalado (nome mudou ou não existe): $p"
    done
  fi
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
