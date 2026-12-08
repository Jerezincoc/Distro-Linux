# Tokens

Fonte de verdade: [`tokens/ipeos.tokens.json`](../tokens/ipeos.tokens.json). Um script (futuro, `tools/`) gera daí o esquema de cores do KDE, o Plasma Style, o SVG do SDDM e o Plymouth, para que mudar o destaque mude tudo junto.

## Cores (da paleta aprovada, #E8B931 como destaque padrão)

| Papel | Claro | Escuro |
|---|---|---|
| Fundo (`bg`) | #F5F3EE | #201F1D |
| Superfície (`surface`) | #EAE7E0 | #2A2926 |
| Apoio / bordas (`line`) | #D8D4CB | #363430 |
| Texto secundário (`text-2`) | #77746C | #A39F95 |
| Texto principal (`text-1`) | #292824 | #EDEAE3 |
| Destaque (`accent`) | #E8B931 | #E8B931 |
| Texto sobre destaque (`on-accent`) | #292824 | #201F1D |

### Contraste medido (WCAG, calculado)
| Par | Razão | Resultado |
|---|---|---|
| text-1 / bg (claro) | 13,3 | passa AA e AAA |
| on-accent / destaque | 8,0 | passa |
| text-1 / bg (escuro) | 13,7 | passa |
| text-2 / bg (escuro) | 6,2 | passa |
| **text-2 / bg (claro) #77746C** | **4,21** | **falha AA para texto normal (precisa 4,5)** |
| **text-2 / surface (claro) #77746C** | **3,78** | **falha** |
| destaque / bg (claro) | 1,66 | **proibido como texto ou ícone sozinho** |
| line / bg | 1,33 | só decoração, nunca para informar sozinha |

**Proposta:** no claro, escurecer o texto secundário para **#66635B** (5,4 em bg, 4,9 em surface). Só muda essa linha; a paleta aprovada fica como alternativa (`text-2-original`) até o usuário decidir. Isso está no JSON como `proposal`.

### Estados (derivados, a validar)
- Hover: surface mais 4% de texto principal. Pressionado: 8%.
- Foco: anel de 2 px no destaque, com 2 px de afastamento (visível nos dois temas, pois o destaque contrasta com o escuro em 8,95 e é anel, não texto).
- Seleção: fundo do destaque a 100% com texto `on-accent` (itens de lista) ou a 20% (linhas largas), a escolher na versão final.
- Erro/aviso/sucesso: **não definidos na paleta aprovada**. Pendência (ver pendencias.md). Não usar amarelo para erro.

### Destaque mutável
O KDE tem cor de destaque nativa (`--accent-color` / Configurações > Aparência > Cores). ✅ O esquema de cores de um tema pode usar `DecorationFocus` e `ForegroundActive` etc., e o Klassy declara suportar cores de destaque personalizadas com o Plasma Style. Para **deixar o amarelo trocável**, o gerador deve produzir uma variante do esquema por destaque e o Global Theme usa a que estiver escolhida. 🟡 Testar se o texto `on-accent` troca sozinho: para destaques claros usa escuro, para escuros usa claro (regra por luminância, calculada no gerador).

## Raios
| Token | px | Uso |
|---|---|---|
| `radius-xs` | 4 | campos pequenos, checkbox |
| `radius-sm` | 6 | menus, itens de lista |
| `radius-md` | 8 | botões, campos |
| `radius-lg` | 12 | janelas |
| `radius-xl` | 16 | painéis, dock, cartão de notificação |
| `radius-full` | 999 | bolinha de notificação, interruptores |

Klassy permite configurar raio de canto da janela e do estilo de aplicativos ✅ (listado nas opções). Se o raio de cada token vai sair exatamente assim é 🟡 (Klassy tem um raio de janela e um para o estilo, não um por componente).

## Espaçamento (grade de 4 px)
`space-1`=4, `-2`=8, `-3`=12, `-4`=16, `-5`=24, `-6`=32. Barra de título: margens ajustáveis no Klassy ✅.

## Bordas e sombras
Borda de 1 px na cor `line`. Sombra: só uma, curta e fraca (blur ≤ 12 px, opacidade ≤ 18%) em janelas e dock. O Klassy configura contorno fino e sombra separados para janela ativa/inativa ✅.

## Tipografia
| Token | Fonte | Observação |
|---|---|---|
| `font-ui` | Inter (OFL) | interface, 10 pt base |
| `font-mono` | JetBrains Mono (OFL) | terminal, código |
| Alternativas | Atkinson Hyperlegible, Lexend, IBM Plex Sans, Fira Code | todas OFL, escolhíveis nas configurações do KDE (Fontes) |

Escala sugerida (pt): 9 legenda, 10 base, 11 corpo grande, 13 título de seção, 16 título de janela, 28 relógio da área de trabalho (leve, peso 300). Inter possui versão variável, útil para o relógio fino. 🟡 Conferir pacote `rsms-inter-fonts` no Fedora.

Fontes fixas e fornecidas no pacote `ipeos-fonts` (ou dependência do dnf), assim funciona offline na ISO.
