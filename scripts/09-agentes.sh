#!/usr/bin/env bash
# Passo 9: agentes de IA (Claude Code e Codex no VS Code) com acesso só ao que for liberado.
# Decisão do usuário: o VS Code TEM agente. As travas abaixo ficam em arquivos do administrador,
# então nem você por engano nem o próprio agente conseguem afrouxar:
#  - sempre pede confirmação antes de comandos e edições (modo "Manual"; sem modo "pular permissões")
#  - comandos do agente rodam em sandbox (bubblewrap): fora do projeto, só leitura
#  - bloqueados: disco de backup, certificado digital (.pfx), configurações do IpeOS, chaves SSH/GPG
#  - sem sudo/su/pkexec, sem mexer na criptografia do disco (a chave do TPM já não é acessível sem sudo)
#  - VS Code com telemetria da Microsoft desligada
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/comum.sh"
exigir_root
u="$(usuario_alvo)"
casa="$(pasta_usuario "$u" 2>/dev/null || echo "/home/$u")"
A="$IPEOS_RAIZ/config/agentes"

instalar_arquivo "$A/claude-code-managed-settings.json" /etc/claude-code/managed-settings.json 644
instalar_arquivo "$A/codex-requirements.toml"           /etc/codex/requirements.toml 644
instalar_arquivo "$A/vscode-policy.json"                /etc/vscode/policy.json 644

# Pastas: projetos (onde os agentes trabalham) e certificados (onde eles NÃO entram).
for d in "$casa/Projetos" "$casa/Certificados"; do
  [[ -d "$d" ]] || rodar install -d -m 700 -o "$u" -g "$u" "$d"
done
log "Agentes configurados. Abra o VS Code SEMPRE numa pasta dentro de ~/Projetos."
log "Guarde o certificado .pfx em ~/Certificados (bloqueado para os agentes)."
incerto "Conferir no 1º uso: no Claude Code, /sandbox e /permissions; no Codex, /status. Ver docs/agentes-ia.md."
