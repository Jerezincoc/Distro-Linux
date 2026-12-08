# Marca IpeOS (nome de trabalho): duas opções de logo

**Escolhido pelo jeremias: opção B: árvore minimalista, copa de três blocos amarelos e tronco com dois galhos.** A opção A (árvore completa) fica guardada como alternativa. Aqui estão as duas opções redesenhadas em SVG.

## Originais (raster, gerados em outra IA)
Em [`original/`](original/). Servem só de referência: são imagens (WebP) e perdem qualidade em tamanho pequeno. O logo completo ainda tem brilho e ruído nas bordas e fundo transparente com letras brancas.

| Arquivo | O que é |
|---|---|
| `opcao-a-logo-completo-arvore-dourada.webp` | Árvore de blocos amarelos e marrom-dourado, galhos finos, linha de chão e escrita "IpêOS" (Ipê quase branco, OS amarelo) |
| `opcao-b-icone-minimalista-ipe.webp` | Copa de três blocos arredondados amarelos (#ECB01C no original). **O tronco branco quase some no fundo branco do arquivo**, por isso a primeira versão em SVG saiu sem galhos, o que estava errado |

## Versões em SVG (`svg/`)
Geradas por [`tools/gerar_logos.py`](../tools/gerar_logos.py) (formas desenhadas à mão no código, letras como contornos da fonte Inter, que é OFL). Assim o texto não depende de fonte instalada.

| Opção | Arquivos | Quando usar |
|---|---|---|
| **A, árvore completa** | `opcao-a-arvore-*.svg` e `opcao-a-logo-completo-*.svg` | Telas grandes: boot, login, papel de parede, site. **Fica poluída abaixo de ~32 px** |
| **B, ícone minimalista** | `opcao-b-icone-*.svg` e `opcao-b-logo-horizontal-*.svg` | Qualquer tamanho. Legível em 16 px (botão Iniciar, bandeja) |

Cada um em 4 variantes: `claro` (para fundo claro), `escuro` (para fundo escuro), `mono` (cor única #292824) e `mono-branco` (branco puro, para estampar ou colocar sobre imagem).

Uma combinação possível, **se o usuário quiser**: árvore A nos tamanhos grandes e árvore B nos pequenos, como família. Não decidido.

## Ajustes em relação aos originais
- **Amarelo:** o ícone original usa #ECB01C (mais alaranjado) e a árvore usa #D28A02 e #FBBE02. Todos foram trocados pelo **#E8B931 da paleta** (o #ECB01C está a 1,06:1 dele: visualmente quase igual, só mais saturado). O tom escuro dos blocos internos virou #B98A12 (claro) e #C99A1E (escuro), derivados do destaque.
- **Fundo claro:** o amarelo sobre #F5F3EE tem contraste de 1,66:1, então o **"OS" amarelo não funciona em fundo claro**. Na versão `claro`, "OS" usa #8A6700 (4,7:1) e o amarelo fica só nas formas da árvore, que são grandes. No escuro, "OS" fica #E8B931 (9:1).
- Sem brilho, sem degradê, sem sombra, em linha com os princípios do design.
- **Nome:** "Ip" e "ê" em Inter Medium; o circunflexo (^) do "ê" e o "OS" na cor de destaque, com o **"OS" em Inter Light (fino)**, como pedido pelo usuário. No fundo claro, o ^ e o "OS" usam #8A6700 por causa do contraste. Ajuste fino do ^ em `CAR_DY` e do peso em `FONT_FINA` no script. O destaque trocável do usuário **não muda o logo**: o logo mantém o ipê amarelo.

## Escolha
Em 07/12/2026 o usuário escolheu a **opção B**. Marca oficial = `svg/opcao-b-icone-*.svg` e `svg/opcao-b-logo-horizontal-*.svg`. Ponto aberto: a versão atual é um redesenho meu, traçado sobre a imagem que ele enviou em 07/12 (copa de três blocos e tronco com dois galhos, no fundo escuro); o usuário pode pedir ajustes de forma (proporção dos blocos, tronco).

## Direitos autorais e marca (decidir antes de lançar)
- Os dois logos originais foram **gerados por IA**. Em muitos países, e segundo o entendimento atual do escritório de direitos autorais dos EUA, obras feitas só por IA **podem não ter proteção de direitos autorais**, ou seja, qualquer pessoa poderia copiar. No Brasil a questão não está pacificada. As versões SVG daqui foram redesenhadas a partir deles, então herdam a dúvida.
- O usuário decide se **mantém** (aceitando o risco, bom para um projeto livre) ou **manda redesenhar por designer** antes de publicar a ISO.
- Isso é separado do **registro de marca**: "IPÊ" tem registro em vigor na classe 9 (Lupatech) no INPI. Ver `design/pendencias.md`.
- Aviso: este texto não é aconselhamento jurídico.
