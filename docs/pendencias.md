# O que ainda NÃO está confirmado

Marcado de propósito, para ninguém achar que já funciona. Tudo aqui precisa ser testado
na máquina virtual (veja `testes-vm.md`) antes de instalar no PC de verdade.

## Aplicativos
- **CurseForge no Linux:** não confirmei um app oficial e estável. Não é instalado pelos scripts. Conferir no site do CurseForge na hora da instalação.
- **Minecraft (launcher oficial):** usei o Flatpak `com.mojang.Minecraft`, que é empacotado pela comunidade, não pela Mojang. A alternativa é baixar o instalador oficial em minecraft.net.
- **Blender em Flatpak e a RX 7600:** confirmar se o render usa a GPU (HIP). Se não usar, trocar para o Blender do Fedora (`dnf install blender`) ou o tarball oficial.
- **Steam em Flatpak:** `gamemoderun` dentro da sandbox pode precisar de ajuste. Se der problema, a alternativa é o Steam do RPM Fusion (menos isolado).
- **Fontes Atkinson Hyperlegible e Lexend:** não existem como pacote no Fedora (confirmado na VM, Fedora 45). Foram tiradas da lista. Opção futura: baixar os arquivos .ttf (licença OFL) para `~/.local/share/fonts`. Inter, JetBrains Mono, IBM Plex e Fira Code seguem no dnf.
- **Perfis de energia:** o Fedora usa `tuned-ppd` (conflita com `power-profiles-daemon`). O `ipeos-modo` fala com qualquer um dos dois pelo D-Bus.
- **Repositórios da Brave e do VS Code:** endereços conforme a documentação deles; conferir antes de publicar a ISO.

## Interface
- **Dock da API de scripts do Plasma 6** (`config/plasma/dock-e-relogio.js`): as propriedades `lengthMode`, `floating` e `hiding` precisam ser testadas. O script apaga os painéis existentes e recria.
- **Carrossel de apps recentes (Meta+Tab):** feito como efeito próprio do KWin (`plasma/kwin/effects/ipeos-carrossel`). Conferido só fora do KWin, com peças falsas. Testar na VM. Ver [`bolinha-e-carrossel.md`](bolinha-e-carrossel.md).
- **Notificação como "bolinha no canto":** feita (`bin/ipeos-bolinha`), conferida numa janela de teste fora do Plasma. Não testada em Plasma real: depende do QML do `layer-shell-qt` e de reconhecer o aviso do WhatsApp vindo do Brave. Plano B pronto: `ipeos-bolinha plano-b`.
- **Meta+1/2/3:** o Plasma já usa esses atalhos para a barra de tarefas. O script os solta, mas só vale depois de sair e entrar na sessão.
- **Papel de parede animado:** ainda não existe. O modo Jogo/Standby já pausa qualquer processo chamado `ipeos-papel` (o nome combinado para quando ele existir).
- **Tela de login (foto, nome):** não configurada aqui.
- **Cores de aviso (erro, atenção, sucesso) e de link:** o briefing não define; usei valores provisórios em `scripts/usuario/20-tema.sh`.

## Sistema
- **Destrave pelo TPM:** o script mantém a senha do disco (e oferece chave de recuperação). Você pediu "sem senha de disco" no uso diário, e isso acontece, mas eu não removo a senha antiga: se a BIOS ou o Secure Boot mudar, só ela destrava o disco. Recomendo manter.
- **Bluetooth sob demanda:** regra do udev, a testar com o seu receptor USB.
- **Ponto de restauração:** decidido Btrfs + Snapper. Em outro sistema de arquivos, as atualizações grandes são adiadas.
- **Standby:** apagar telas usa `kscreen-doctor --dpms off`. Como "render ou download rodando" é detectado: uso de CPU de certos programas ou velocidade de rede (ajustável em `~/.config/ipeos/standby.conf`).
- **Aviso de fim de render:** o Blender deixa um arquivo em `/mnt/blender/.ipeos` e o IpeOS mostra o aviso. Depende do Blender carregar o script (a testar).
- **Kickstart:** não usei. A instalação com disco criptografado e TPM é feita pelo instalador normal do Fedora (Anaconda). Um kickstart faz sentido só na hora de gerar a ISO do IpeOS.
- **Nome e marca:** pendente (ver plano mestre).
