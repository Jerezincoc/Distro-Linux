# IpeOS (nome de trabalho)

Configuração reproduzível do IpeOS: Fedora KDE Plasma (Wayland) para dia a dia, Blender, jogos, estudo e programação.
A documentação de design fica em [`design/`](design/README.md): nenhum tema final foi implementado ainda; logo, nome final e conceito (Mineral, Névoa ou Grafite) aguardam decisão do jeremias.
Tudo aqui foi escrito seguindo `IpeOS-decisoes.md` e o plano mestre do projeto.

> ⚠️ **Nada foi testado em um Fedora de verdade ainda.** O que foi verificado: sintaxe, `shellcheck`, simulação dos instaladores e geração das cores. O resto está listado em [`docs/pendencias.md`](docs/pendencias.md) e deve ser testado na VM ([`docs/testes-vm.md`](docs/testes-vm.md)) antes de usar no PC.

## Segurança (regras de todos os scripts)
- **Nunca formatam disco sozinhos.** Só `scripts/05-discos.sh formatar` formata, e só se você digitar uma frase de confirmação; ele recusa o disco do sistema e discos em uso.
- **Idempotentes:** podem rodar de novo sem estragar nada.
- **Simulação:** `IPEOS_SIMULAR=1` mostra o que seria feito sem alterar nada.
- `./testes/verificar.sh` confere sintaxe, `shellcheck`, que nenhum comando de formatar aparece fora do `05-discos.sh` e roda a simulação.

## Como usar (resumo)
```
sudo ./instalar.sh                        # repositórios, pacotes, sistema, atualizações, ferramentas
sudo ./scripts/05-discos.sh listar|montar # discos (você decide; nada é formatado sozinho)
sudo ./scripts/04-seguranca.sh            # sandbox dos apps + destrave pelo TPM (pergunta antes)
./instalar-usuario.sh                     # dentro da sessão KDE, SEM sudo: dock, atalhos, tema, terminal, backup, avisos
```

## O que cada arquivo faz

### Instaladores
| Arquivo | Para quê |
|---|---|
| `instalar.sh` | Parte de administrador (passos 01, 02, 03, 06, 07, 09). |
| `instalar-usuario.sh` | Parte do usuário (passos `scripts/usuario/*`). |

### `scripts/` (administrador, um passo por arquivo)
| Arquivo | Para quê |
|---|---|
| `01-repositorios.sh` | RPM Fusion, Brave, VS Code, Flathub. |
| `02-pacotes.sh` | Instala as listas de `pacotes/`. Avisa que o CurseForge **não** é instalado (não confirmado). |
| `03-sistema.sh` | zram, desliga impressão/modem/avahi, Bluetooth só quando espetar o receptor, firewall fechado (zona `public`, sem ssh). |
| `04-seguranca.sh` | Permissões dos apps Flatpak (começam sem acesso aos seus arquivos) e destrave do disco pelo TPM (com confirmação e chave de recuperação). |
| `05-discos.sh` | `listar`, `montar` (por UUID, com `nofail`) e `formatar` (com confirmação digitada). |
| `06-atualizacoes.sh` | Timer de atualizações silenciosas com ponto de restauração (snapper) antes das grandes. Nunca reinicia. Modo Jogo/Standby adia no máximo 3 dias. |
| `07-ferramentas.sh` | Instala `bin/` em `/usr/local/bin`. |
| `08-backup.sh` | Backup protegido: roda como administrador num repositório que o seu usuário não apaga (ver `docs/backup.md`). |
| `09-agentes.sh` | Claude Code e Codex no VS Code com travas: sempre perguntam, sem sudo, sem acesso a backup e certificado; telemetria do VS Code desligada (ver `docs/agentes-ia.md`). |
| `lib/comum.sh` | Funções comuns (avisos, confirmações, simulação). |

### `scripts/usuario/` (dentro da sessão KDE, sem sudo)
| Arquivo | Para quê |
|---|---|
| `10-desktop.sh` | Dock oculto em cada monitor com botão Iniciar, relógio, área de trabalho sem ícones, atalhos, sessão sempre começa fechada, animações suaves. |
| `20-tema.sh` | Cores IpeClaro/IpeEscuro (paleta do ipê), fontes Inter e JetBrains Mono, destaque amarelo, troca automática pela hora. |
| `30-terminal.sh` | Zsh com prompt de duas linhas do Kali e perfil do Konsole. |
| `40-backup.sh` | Liga a pergunta "backup agora ou depois?" (o backup em si é o passo 08). |
| `50-avisos.sh` | Avisos de fim de download e de render; atalho do WhatsApp Web (Brave). |
| `60-bolinha-e-carrossel.sh` | Bolinha de notificação no canto e carrossel de apps recentes (Meta+Tab). Ver [`docs/bolinha-e-carrossel.md`](docs/bolinha-e-carrossel.md). |

### `bin/` (comandos do IpeOS)
| Comando | Para quê |
|---|---|
| `ipeos-modo` | Modos `jogo`, `estudo`, `standby` (Meta+1/2/3; apertar de novo volta ao normal). |
| `ipeos-silenciar` | Silencia os avisos enquanto roda (usado pelo modo). |
| `ipeos-standby-guardiao` | No Standby, impede o PC de dormir enquanto há render/download e solta quando acaba. |
| `ipeos-bolinha` | A bolinha de notificação (`teste`, `plano-b`, `ligar`). |
| `ipeos-fechar-tudo` | Meta+Shift+Q: pergunta e fecha todas as janelas (cada app ainda pergunta pelo que não foi salvo). |
| `ipeos-tema` | `claro`, `escuro`, `auto` e `destaque "#RRGGBB"`. |
| `ipeos-fonte` | Troca a fonte da interface ou do terminal (Atkinson, Lexend, IBM Plex, Fira Code...). |
| `ipeos-movimento` | `suave`, `rapido`, `reduzido`, `desligado` (animações). |
| `ipeos-aviso` | `ipeos-aviso "Render" -- comando`: avisa quando o comando acaba. |
| `ipeos-vigia-downloads` | Avisa fim de download e de render do Blender. |
| `ipeos-backup-vigia` | Pergunta "backup agora ou depois" em pedaços pequenos e incrementais. |
| `ipeos-instalar-app` | Instala programa novo: confiável vai ao sistema, desconhecido vai ao sandbox. |
| `ipeos-atualizar` | Atualizações automáticas (usado pelo timer). Não roda em modo Jogo/Standby. |

### `config/` e `pacotes/`
`pacotes/dnf.txt` e `pacotes/flatpak.txt` são as listas de programas. `config/` tem os arquivos copiados para o sistema: ajustes de memória e Bluetooth (`sistema/`), serviços do systemd (`systemd-sistema/`, `systemd-usuario/`), atalhos de modo e WhatsApp (`applications/`), scripts do KWin e do Plasma (`kwin/`, `plasma/`), terminal (`terminal/`) e o aviso de render do Blender (`blender/`).

## Regras decididas
- **Pontos de restauração:** Btrfs + Snapper (o instalador do Fedora KDE já usa Btrfs). Atualizações grandes só rodam com ponto de restauração.
- **Sandbox:** o que é confiável (lista `pacotes/confiaveis.txt`: seus apps de trabalho e ferramentas) roda no sistema, fora do sandbox. Programas **novos ou desconhecidos** entram no sandbox (Flatpak, sem acesso aos seus arquivos), senão cada app novo travaria ou exigiria liberação manual. Use `ipeos-instalar-app`. Interpretação minha da sua frase "o que for confiável fora do sandbox, e o sandbox é para novos pacotes": se quiser outra lista de confiáveis, edite o arquivo.
- **TPM:** a chave de recuperação fica mantida.
- **FGTS/certificado:** decisão adiada.

## Discos (do plano mestre)
NVMe 1 TB = sistema. Etiquetas esperadas: `IPEOS-JOGOS` (SATA 512 GB, `/mnt/jogos`), `IPEOS-BLENDER` (SATA 480 GB, `/mnt/blender`), `IPEOS-BACKUP` (HD 500 GB, `/mnt/backup`).
Lembrete do plano: antes de instalar, ensaie na VM e faça o backup do NVMe em um SATA vazio.

## Fora do escopo desta entrega
Design final, logo, boot, sons, papéis de parede animados, bolinha de notificação e agente de IA nativo. Veja `docs/pendencias.md`.
