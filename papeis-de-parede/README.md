# Papéis de parede animados do IpeOS

Cinco papéis animados e interativos, feitos em canvas 2D (sem bibliotecas externas, sem imagens): **Sol do dia** (segue a hora real), **Aurora** (sozinha, sem mouse), **Água**, **Constelações** e **Estações** (ipê em cada estação, hemisfério sul, pela data).

- `web/index.html`: um único arquivo. Abra no navegador para ver o protótipo com painel. Com `?ui=0&w=sol&accent=E8B931` roda limpo, sem painel. Parâmetros: `w` (sol, aurora, agua, const, estacoes), `accent` (hex), `hour` (0–24), `season` (auto, verao, outono, inverno, primavera), `reduce=1`.
- `plasma/org.ipeos.wallpaper/`: plugin de papel de parede do KDE Plasma 6 que mostra essa página dentro de um QtWebEngine.
- `instalar.sh`: instala só para o seu usuário (sem sudo).

## Pausa (economia)
A página para por completo (zero quadros) quando: a aba/janela fica oculta; o plugin recebe `ipeos.setPaused(true)`. O plugin pausa quando há janela maximizada/tela cheia no monitor, ou quando o arquivo `$XDG_RUNTIME_DIR/ipeos/modo` contém `jogo` ou `standby`. Os atalhos de modo do IpeOS só precisam escrever essa palavra (ou `normal`) nesse arquivo.

## Status honesto
- A página web foi testada (6 papéis, cores, pausa, sem erros de console).
- O plugin QML **ainda não foi testado num Plasma real** (o ambiente de desenvolvimento não tem KDE). Pontos a conferir na primeira execução: o filtro de janelas por monitor (`TasksModel`), se o desktop repassa o mouse ao papel de parede (Plasma só entrega hover quando a área de trabalho está visível), e o consumo de GPU no 5700X/RX 7600.
- Todo o código é original deste repositório; nenhuma imagem, fonte ou biblioteca de terceiros embutida (o painel do protótipo carrega a fonte Inter, licença OFL, do Google Fonts apenas na página de demonstração).

## Identidade (Ipê Mineral)
Os papéis usam o símbolo do ipê do briefing (copa de três blocos arredondados e tronco que se abre), desenhado em código na função `brandTree`. Ele aparece como silhueta no sol do dia e na aurora, como árvore colorida nas estações, como constelação nas constelações, e como marca pequena (símbolo + "IpêOS") no canto inferior direito. Use `?marca=0` para esconder a marca. O ornamento do jardim (manchas orgânicas com curvas de nível, tom sobre tom) fica no fundo da aurora e das constelações. Quando o design entregar o SVG limpo em `brand/`, basta trocar `brandTree` por esse desenho.
