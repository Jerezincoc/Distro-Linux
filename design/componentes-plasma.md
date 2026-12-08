# Componentes do Plasma a personalizar

Prioridade: **P1** = define a cara do sistema, fazer primeiro. **P2** = visível, mas depois. **P3** = acabamento.

Certeza (✅ verificado em doc oficial nesta pesquisa, 🟡 conhecido mas a testar numa VM, ❓ não confirmado). Locais de instalação ✅ vêm de [develop.kde.org/docs/plasma](https://develop.kde.org/docs/plasma/) e [portar temas para Plasma 6](https://develop.kde.org/docs/plasma/theme/theme-porting-to-plasma6/).

| # | Peça | Prio | Como entregar | Certeza / observações |
|---|---|---|---|---|
| 1 | **Esquema de cores** (claro e escuro) | P1 | Arquivos `.colors` em `/usr/share/color-schemes/` gerados dos tokens | ✅ formato INI, pasta confirmada. Um par por destaque (ou gerar ao trocar o destaque) 🟡 |
| 2 | **Estilo de aplicativos Qt + decoração de janela** | P1 | Pacote do **Klassy** (RPM do OBS ou Copr) + preset `.klpw` do IpeOS | ✅ Klassy inclui decoração, estilo de apps, esquema de cores, Plasma Style e ícones de botões; configura raio, botões, contorno, transparência, barra de rolagem, animações; tem `klassy-settings` para importar presets por linha de comando. ✅ exige **Plasma 6.6+**; conferir a versão do Fedora usada. Licença: pasta `LICENSES` existe, tipo exato **não conferido** ❓ (checar antes de redistribuir na ISO) |
| 3 | **Plasma Style** (painéis, dock, widgets, OSD) | P1 | `desktoptheme/IpeOS/` com SVGs, ou deixar o do Klassy e ajustar | ✅ pasta e função confirmadas. SVGs de painel/dock arredondado e translúcido só onde há função 🟡 |
| 4 | **Global Theme** (amarra tudo) | P1 | `look-and-feel/org.ipeos.desktop/` com `metadata.json` (`KPackageStructure: Plasma/LookAndFeel`), layout do desktop em `contents/layouts/`, defaults de cores/estilo/ícones/cursor, tela de bloqueio em `contents/lockscreen/`, splash em `contents/splash/` | ✅ estrutura e `metadata.json` obrigatório no Plasma 6; ✅ links simbólicos não funcionam, tem que copiar. O gerador de temas não salva splash nem SDDM ✅, ou seja, esses são feitos à mão |
| 5 | **Dock** (dois monitores, oculto, Iniciar) | P1 | Painéis do Plasma definidos no script de layout do Global Theme: painel inferior flutuante, ocultar automático, tamanho "ajustar ao conteúdo", gerenciador de tarefas só de ícones, botão Iniciar (Kickoff ou Kicker) | ✅ script de layout existe (API v1 igual, opções de painel mudaram para suportar flutuante). Modo ocultar, flutuar e ajustar ao conteúdo 🟡 (recursos nativos do Plasma 6, testar). Dock mudar de lado/centro: o painel permite 🟡 |
| 6 | **Ícones** | P2 | Começar com um conjunto livre existente (ex. Papirus ou Breeze) recolorido na paleta; ícones próprios só depois do logo | 🟡 licenças: conferir (Papirus GPL-3, Breeze LGPL). Evitar desenhar centenas de ícones agora |
| 7 | **Cursor** | P2 | Tema de cursor livre existente com ajuste de cor; próprio fica para depois | 🟡 a doc do KDE não traz página de cursor na lista lida ✅; pasta padrão `~/.local/share/icons` ou `/usr/share/icons` 🟡 |
| 8 | **Tela de login (SDDM)** | P2 | Tema em `/usr/share/sddm/themes/ipeos/` (QML + SVG): relógio, foto, nome, senha; fundo liso com o ornamento | ✅ pasta e teste com `sddm-greeter --test-mode`. Plasma 6 exige imports `Qt5Compat.GraphicalEffects` ✅. O SDDM roda fora da sessão: fontes e cores têm que estar em arquivo próprio do tema, não herdam do usuário 🟡. Wayland no SDDM: opção, testar 🟡 |
| 9 | **Boot (Plymouth)** | P3 | Tema Plymouth em `/usr/share/plymouth/themes/ipeos/` + regenerar initramfs (`dracut -f`) | ❓ não pesquisado na doc do KDE. Como o disco destrava pelo TPM sem senha, o boot é curto: só logo estático ou bolinha animada simples. Depende do logo (decisão pendente) |
| 10 | **Tela de bloqueio** | P2 | `contents/lockscreen/LockScreen.qml` no Global Theme, reaproveitando o visual do SDDM | ✅ caminho e mudanças do Plasma 6 (`authenticator.startAuthenticating()`) |
| 11 | **Tela de saída/splash** | P3 | `contents/splash/` do Global Theme (QML com PNG/SVG/GIF) | ✅ |
| 12 | **Efeitos do KWin** (animação de janela, visão geral, troca de apps) | P2 | Configuração padrão do Global Theme + efeitos QML próprios só se necessário (`~/.local/share/kwin/effects/`) | ✅ pasta de efeitos. Carrossel de apps recentes: ver [movimento.md](movimento.md) |
| 13 | **Fontes** | P1 | Pacote com Inter e JetBrains Mono como padrão, alternativas instaláveis | 🟡 pacotes Fedora a conferir |
| 14 | **Konsole / terminal (visual Kali)** | P2 | Perfil `.profile` + esquema `.colorscheme` no Konsole, `PS1` de duas linhas no `/etc/skel/.bashrc` | 🟡 só aparência. O prompt `┌──(user@host)-[dir]` precisa de cuidado com acentos e largura; usa JetBrains Mono |
| 15 | **Papéis de parede animados** | P3 | Plugin de papel de parede QML (thread própria, hoje em pausa), pausando com janela em tela cheia | ❓ não detalhado aqui |
| 16 | **Sons** | P3 | Tema de sons freedesktop (`/usr/share/sounds/ipeos/`) | ❓ pendente com o usuário |
| 17 | **GTK/Flatpak/Electron (Brave, VSCodium, Obsidian, Steam)** | P2 | Esses apps ignoram o estilo Qt. Instalar `xdg-desktop-portal-kde`, tema de cores via portal e GTK no mesmo esquema | 🟡 Steam e Brave seguem o esquema de cores só parcialmente: será pelo olho, com lista de exceções |
| 18 | **OnlyOffice** | P2 | Tema "claro/escuro" próprio do app, ligado ao esquema do sistema | ❓ ver se o OnlyOffice acompanha o modo do sistema no Linux |

## Entrega como produto
1. **Fase 1 (VM):** instalar Klassy, aplicar paleta, fazer o esquema de cores e o Global Theme mínimo. Meta: ver claro/escuro e troca de destaque.
2. **Fase 2:** dock e atalhos no layout; SDDM; bloqueio.
3. **Fase 3:** ícones, cursor, Plymouth, sons, papéis.
4. **Empacotamento:** um RPM por camada (`ipeos-colors`, `ipeos-plasma-theme`, `ipeos-sddm`, `ipeos-plymouth`, `ipeos-fonts`, `ipeos-defaults`) e depois um *kickstart* para a ISO (remix Fedora KDE) ✅ plano mestre.

## Escolha do conceito (Mineral, Névoa ou Grafite)
No Klassy, o conceito vira **só um preset**: Mineral = raios maiores e sem contorno; Névoa = transparência leve na barra de título com desfoque (✅ Klassy suporta desfoque, via correção do KWin no Plasma 6.6.1); Grafite = raios menores e contorno nítido. Por isso a escolha não bloqueia o trabalho dos tokens.
