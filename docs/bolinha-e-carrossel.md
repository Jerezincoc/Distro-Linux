# Bolinha de notificação e carrossel de apps recentes

Duas peças do IpeOS que o Plasma não traz prontas. As duas foram feitas e conferidas
**fora do Plasma** (numa janela de teste e com peças falsas no lugar do KWin).
**Ainda não rodaram num Plasma de verdade.** O primeiro teste é na VM (ver o fim desta página).

---

## 1. A bolinha de notificação

![Bolinha: nasce, vira cartão, volta a ser bolinha, lista](imagens/bolinha-previa.png)

**Como ela se comporta**
1. Chega um aviso que importa: nasce uma **bolinha amarela** (a cor de destaque) no canto.
2. Ela **cresce e vira um cartão** (250 ms), com o tipo, a hora, o título e o texto.
3. Depois de 6 segundos ela **volta a ser bolinha** (200 ms). Com o mouse em cima, o cartão espera.
4. A bolinha fica ali, quieta, como lembrete. Ao lado dela aparece quantos avisos esperam.
5. **Clique na bolinha**: mostra os últimos avisos (até 3). **Clique num cartão**: abre o que ele avisa
   (a pasta Downloads, a pasta do Blender ou o WhatsApp). **×** dispensa um aviso.
   **Botão direito**: dispensa todos e a bolinha some.

**Quais avisos vão para a bolinha:** só **fim de download**, **fim de render** e **WhatsApp**,
como você decidiu. Os outros avisos continuam do jeito normal do Plasma.

**Modos:** em **Jogo** e **Estudo** ela fica em silêncio total. Em **Standby** (telas apagadas) ela
só acende a bolinha, sem abrir o cartão, para você ver ao voltar.

**Movimento:** segue o `ipeos-movimento`. Em `reduzido` ou `desligado`, a forma não cresce: o cartão
só aparece e some com um esmaecer curto. Também dá para forçar em `~/.config/ipeos/bolinha.conf`.

![Canto inferior esquerdo, com reduzir movimento](imagens/bolinha-canto-de-baixo.png)

**Ajustes** (`~/.config/ipeos/bolinha.conf`, a bolinha relê sozinha):

| Ajuste | O que muda |
|---|---|
| `canto` | `superior-direito` (padrão, longe do dock), `superior-esquerdo`, `inferior-direito`, `inferior-esquerdo` |
| `monitor` | em qual tela ela fica (vazio = a principal) |
| `cor` | vazio = cor de destaque do sistema (amarelo ipê #E8B931); ou outra cor `#RRGGBB` |
| `segundos_aberto` | quanto tempo o cartão fica aberto |
| `mostrar_texto_whatsapp` | `nao` = mostra só quem mandou, sem o texto da mensagem |
| `reduzir_movimento` | `auto`, `sim` ou `nao` |

**Comandos**
```
ipeos-bolinha teste     # manda 3 avisos de exemplo (download, render, WhatsApp)
ipeos-bolinha plano-b   # desliga a bolinha e volta ao aviso nativo do Plasma, no canto superior direito
ipeos-bolinha ligar     # volta para a bolinha
```

### Como ela funciona por dentro (explicado simples)
- **D-Bus** é o "correio" interno do Linux: todo programa que quer mostrar um aviso manda uma
  carta para o serviço de avisos. Quem recebe essas cartas continua sendo o **Plasma** (por isso o
  histórico no sino da bandeja e o "Não perturbe" seguem funcionando).
- A bolinha **só lê as cartas** que passam (com o comando `busctl monitor`, que já vem no Fedora).
  Ela não substitui o Plasma. Se ela travar, nada do sistema quebra.
- Para não aparecerem **dois avisos** (o do Plasma e a bolinha), o instalador desliga só o **pop-up**
  do Plasma para os avisos do IpeOS e do Brave. Eles continuam no histórico.
- Para ficar presa no canto, a janela usa **layer-shell** (o jeito do Wayland de pôr algo fixo na
  tela, por cima das janelas, sem roubar o teclado). É a mesma peça que o Plasma usa no painel.
- O desenho é em **QML** (a linguagem de interface do KDE) e o programa é em **Python** (PySide6).

### O que ainda é incerto (precisa da VM)
- **WhatsApp:** o Brave avisa em nome dele (`brave-browser`). A bolinha reconhece pela palavra
  "whatsapp" no aviso. Se o Brave mandar o aviso sem essa palavra, ajuste `filtro_whatsapp`.
  Como o pop-up do Brave foi desligado, **outros avisos do Brave** ficam só no histórico.
- **layer-shell no QML:** a parte de QML do `layer-shell-qt` precisa estar instalada no Fedora.
  Se não estiver, a bolinha avisa e você usa o plano B.
- **Desktop-entry:** o Plasma agrupa os avisos pelo nome do app. Usei `ipeos-avisos` e `brave-browser`.

### Plano B (já pronto)
Se a bolinha não funcionar no Plasma real, `ipeos-bolinha plano-b` volta para o **aviso nativo do
Plasma, no canto superior direito**. Ele não nasce de uma bolinha: o que impede é que o Plasma não
deixa trocar a animação dos pop-ups dele por um widget, e o tema (cores, cantos) é o que dá para
estilizar. O visual do pop-up nativo segue o tema do IpeOS quando o tema do Plasma for feito.

---

## 2. Carrossel de apps recentes (Meta+Tab)

![Carrossel](imagens/carrossel-previa.png)

> Imagem feita fora do KWin: as miniaturas são falsas e os cantos arredondados das miniaturas não
> aparecem neste teste (no KWin, sim).

| Ação | Como |
|---|---|
| Abrir / fechar | **Meta+Tab** (a Visão Geral do Plasma foi para **Meta+W**) |
| Passar de app | rodinha do mouse, setas, ou clique num cartão do lado |
| Ir para o app | clique no cartão do meio, ou **Enter** |
| Fechar um app | **arrastar o cartão para cima** (como no celular), o **×** ou **Delete** |
| Fechar tudo | botão **Fechar tudo** embaixo |
| Sair sem mudar nada | **Esc** ou clique fora |

O app mais recente fica **à direita**. Ele abre já no app anterior, então **Meta+Tab, Enter** troca
rápido entre os dois últimos.

**Fechar tudo e arquivo não salvo**

![Pergunta do fechar tudo](imagens/carrossel-fechar-tudo.png)

- Se algum app **parece ter arquivo não salvo**, o carrossel **pergunta antes** e mostra quais.
  "Parece" porque não existe um jeito universal de saber: o IpeOS olha o título da janela
  (`*arquivo`, `arquivo*`, `●`, "modificado"), que é o sinal que Blender, OnlyOffice, VSCodium,
  Krita e os apps do KDE usam.
- De qualquer forma, **cada app ainda pergunta** "salvar?" antes de fechar, porque o carrossel só
  **pede** para fechar (como clicar no × da janela). Se um app ficar perguntando, o carrossel sai da
  frente para você responder.
- Se nenhum parece ter arquivo não salvo, ele fecha sem perguntar (como o "limpar tudo" do celular).
- O `Meta+Shift+Q` (fechar tudo direto, com pergunta sempre) continua existindo.

### Por que foi feito assim
- O **Cover Switch** não sumiu de vez no Plasma 6: ele voltou como um dos visuais do **Alt+Tab**
  (Configurações > Comportamento das janelas > Alternador de tarefas). Mas o Alt+Tab fecha assim que
  você solta o Alt, então não dá para rolar com calma, arrastar para fechar nem ter "Fechar tudo".
- A **Visão Geral** (Meta+W) mostra uma grade, não um carrossel.
- Por isso fiz um **efeito do KWin em QML**. O KWin é o "compositor": o programa que desenha todas as
  janelas na tela, e só ele enxerga as miniaturas no Wayland. É a mesma tecnologia da Visão Geral,
  usando só a parte **pública** e documentada (`SceneEffect`, `WindowThumbnail`, `Workspace`), então
  é o caminho mais estável que existe hoje para isso.

### O que ainda é incerto (precisa da VM)
- Nada disso rodou num KWin de verdade. Pode haver um nome de propriedade diferente na versão do
  Fedora: se o efeito não abrir, o registro mostra o erro com `journalctl --user -b | grep -i kwin`.
- O teclado (setas, Enter, Esc) depende do efeito receber o foco; o mouse deve funcionar sempre.
- Velocidade: usa a velocidade de animação do sistema (Kirigami). Com `ipeos-movimento desligado`,
  os cartões trocam sem animação.

---

## Instalar e testar (na VM primeiro)
```
sudo ./scripts/02-pacotes.sh     # instala python3-pyside6 e layer-shell-qt
sudo ./scripts/07-ferramentas.sh # copia ipeos-bolinha e os arquivos QML
./scripts/usuario/60-bolinha-e-carrossel.sh   # dentro da sessão KDE, sem sudo
ipeos-bolinha teste              # devem aparecer 3 avisos na bolinha
```
Depois aperte **Meta+Tab** com alguns apps abertos. Anote o que não funcionar em
`testes/relatorio.md`.

**Arquivos:** `bin/ipeos-bolinha`, `config/bolinha/` (QML e ajustes),
`plasma/kwin/effects/ipeos-carrossel/` (o efeito), `scripts/usuario/60-bolinha-e-carrossel.sh`.
