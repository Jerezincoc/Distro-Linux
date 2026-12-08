# Agentes de IA no IpeOS (Claude Code e Codex no VS Code)

Decisão: o editor é o **VS Code** (não o VSCodium), porque as extensões do Claude Code e do Codex
são publicadas para ele. Os agentes ficam com acesso **só ao que for liberado**.

## Travas (arquivos do administrador, instalados por `scripts/09-agentes.sh`)

| O quê | Claude Code (`/etc/claude-code/managed-settings.json`) | Codex (`/etc/codex/requirements.toml`) |
|---|---|---|
| Pedir confirmação antes de comandos/edições | Modo Manual; "pular permissões" e modo automático desligados | Só `untrusted` ou `on-request` |
| Sandbox nos comandos | Ligado (bubblewrap) | Só `read-only` ou `workspace-write` |
| Sem sudo | `sudo`, `su`, `pkexec`, `run0` negados | O sandbox não deixa ganhar privilégio |
| Bloqueados | `/mnt/backup`, `/etc/ipeos`, `~/Certificados`, `*.pfx`/`*.p12`, `~/.config/ipeos`, `~/.ssh`, `~/.gnupg` | Os mesmos (`deny_read`) |

- **Trabalhe sempre numa pasta de `~/Projetos`.** É a pasta que o agente edita; fora dela ele pede.
- **Certificado digital (.pfx):** guarde em `~/Certificados`. Os agentes não leem. Testar a assinatura
  do seu programa de guias é com você, fora do agente.
- **Chave do TPM:** não fica em arquivo; só o administrador fala com o TPM. Sem sudo, o agente não chega nela.
- **Backup:** é do administrador (ver `docs/backup.md`); o agente não apaga.

## Privacidade do VS Code (custo da troca)

- O VS Code da Microsoft envia telemetria por padrão. O IpeOS **desliga** com a política
  `/etc/vscode/policy.json` (`TelemetryLevel: off`), que vale para o editor (VS Code 1.106 ou mais novo).
- Mesmo desligada, a Microsoft ainda recebe: busca e instalação de extensões (Marketplace) e checagem de
  atualizações. E **cada extensão tem a sua própria telemetria**, que essa política não controla.
- O Claude Code e o Codex enviam o seu código para os servidores da Anthropic e da OpenAI quando você pede
  algo: isso é o funcionamento deles, não telemetria.

## Não confirmado (conferir no 1º uso)

- Claude Code: rode `/permissions` e `/sandbox` e veja se as regras do administrador aparecem.
- Codex: rode `/status`; confira se a seção `[permissions.filesystem]` é aceita em `requirements.toml`
  na versão instalada (a documentação mostra essa seção, mas não testei num Fedora real).
- A extensão do Codex não diz oficialmente se o VS Code para Linux é suportado; testar na VM.
