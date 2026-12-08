# Design system do IpeOS

Como transformar o briefing visual (v0.3) em algo que o KDE Plasma realmente aplica. Tudo aqui é **proposta**: o criador decide cada peça.

| Arquivo | Conteúdo |
|---|---|
| [principios.md](principios.md) | Ideia central, regras e o que evitar |
| [tokens.md](tokens.md) | Cores, raios, espaçamento, tipografia (e como mudar o destaque) |
| [componentes-plasma.md](componentes-plasma.md) | Cada peça do Plasma a personalizar: prioridade, como entregar, o que é verificado |
| [movimento.md](movimento.md) | Regras de animação e o que o KDE permite |
| [ornamento.md](ornamento.md) | Onde entra o desenho de jardim (Burle Marx) |
| [presets.md](presets.md) | Preset do conceito escolhido (Ipê Mineral) |
| [logo-aplicacao.md](logo-aplicacao.md) | Onde cada opção de logo entra |
| [../brand/README.md](../brand/README.md) | As duas opções de logo (SVG), ajustes e direitos autorais |
| [estrutura-repositorio.md](estrutura-repositorio.md) | Pastas e fluxo de build |
| [pendencias.md](pendencias.md) | O que o usuário ainda precisa decidir e riscos |

Fonte das decisões: `IpeOS-decisoes.md` (pasta de arquivos do projeto). Os tokens legíveis por máquina estão em [`../tokens/ipeos.tokens.json`](../tokens/ipeos.tokens.json).

## Legenda de certeza
- ✅ **Verificado** na documentação oficial do KDE ou do Klassy.
- 🟡 **Provável**, mas precisa de teste numa VM com Fedora KDE.
- ❓ **Não confirmado**: não prometer antes de testar.
