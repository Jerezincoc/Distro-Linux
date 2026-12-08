# Movimento

Regras de design (do usuário) e o que o KDE permite. **Nenhuma animação sem função.**

## Regras
| Momento | Duração | Comportamento |
|---|---|---|
| Janela abre/fecha/minimiza | ~200 ms | Cresce a partir do ícone no dock (e volta para ele) |
| Dock | ~300 ms | Aparece ao aproximar o mouse; **cresce devagar** quando entra um app |
| Notificação | 250 ms abrir, 200 ms fechar | Nasce de uma **bolinha pequena no canto**, abre em cartão e volta a ser bolinha. Nunca no meio da tela |
| Troca de modo (Jogo/Estudo/Standby) | ~300 ms | Mudança de tema suave, sem piscar |
| Troca claro/escuro | ~300 ms | Fundo funde; sem flash branco |
| Carrossel de apps recentes | 200 ms entre cartões | Rolagem horizontal; "fechar tudo" com confirmação se houver arquivo não salvo |

Curva: `cubic-bezier(0.2, 0, 0, 1)` (começa rápido, assenta suave). Sem quique (bounce).

## Controles do usuário
- **Velocidade**: controle deslizante de velocidade das animações do KWin (Configurações > Comportamento da área de trabalho) 🟡 recurso nativo existente no Plasma.
- **Reduzir movimento / desligar**: velocidade instantânea nativa 🟡 mais interruptor do IpeOS que também desliga as partes próprias (bolinha, papel animado).
- **Modo Jogo**: sem animações do compositor e sem notificações.

## O que é nativo e o que é custom
| Item | Situação |
|---|---|
| Janela cresce do dock | 🟡 efeito "Lâmpada Mágica" (Magic Lamp) ou "Escala" do KWin; Magic Lamp segue a posição do ícone na barra de tarefas. Testar com dock flutuante oculto: a animação pode partir do local errado |
| Dock oculto crescendo | 🟡 ocultar automático do painel é nativo; o crescimento conforme apps é o "ajustar ao conteúdo" |
| **Notificação bolinha → cartão** | 🟡 **Feito como programa próprio** (`bin/ipeos-bolinha`, ver `docs/bolinha-e-carrossel.md`): escuta o D-Bus, desenha em QML com layer-shell; plano B `ipeos-bolinha plano-b`. A testar na VM. Histórico: ❓ **Não existe nativo.** O Plasma mostra pop-up de notificação no canto, sem bolinha. Exige um **widget/serviço QML próprio** que assuma a notificação (o servidor de notificações é do Plasma), ou escutar o D-Bus `org.freedesktop.Notifications`. Maior risco técnico do design. **Decidido: o usuário quer tentar o código próprio**, mantendo o pop-up nativo estilizado no canto como fallback. Plano: protótipo em VM antes de prometer |
| Avisos filtrados (só fim de download/render, WhatsApp) | 🟡 regras por aplicativo nas configurações de notificação |
| Carrossel de recentes | 🟡 **Feito como efeito QML do KWin** (`plasma/kwin/effects/ipeos-carrossel`, Meta+Tab). O Cover Switch voltou no Plasma 6, mas só como visual do Alt+Tab (fecha ao soltar o Alt). A testar na VM. Histórico: ❓ KWin tem Visão Geral e "Present Windows"; o carrossel horizontal estilo celular não é nativo (o antigo Cover Switch foi retirado do Plasma 6, **conferir**). Opções: efeito KWin em QML próprio, ou um alternador de tarefas (TabBox) em QML 🟡 (existe `contents/windowswitcher` em Global Themes) |
| "Fechar tudo" | 🟡 script/atalho que pede fechamento a cada janela, para o app perguntar sobre arquivos não salvos |

## Desempenho
Meta de leveza (1,5–2,5 GB de RAM parada): evitar desfoque em toda a interface; desfoque só na barra de título se o conceito Névoa for escolhido e em GPU AMD (RX 7600) ele é barato.
