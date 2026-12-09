# Roteiro de teste na máquina virtual

Faça tudo isto numa VM com a ISO oficial do **Fedora KDE** (use btrfs e marque criptografar; no virt-manager ligue o TPM virtual e UEFI/Secure Boot). Só depois de passar aqui, instale no PC.

1. `git clone https://github.com/jerezincoc/distro-linux && cd distro-linux`
2. `./testes/verificar.sh` (sintaxe + simulação; deve terminar com "TUDO OK").
3. `IPEOS_SIMULAR=1 sudo -E ./instalar.sh` para ver o que será feito, depois `sudo ./instalar.sh`.
4. Na sessão KDE (Wayland): `./instalar-usuario.sh`, sair e entrar de novo.

## Conferir
- [ ] Dock aparece no(s) monitor(es) e se esconde; botão Iniciar abre o menu; posição pode ser mudada.
- [ ] Meta+Shift+seta move janela para o outro monitor.
- [ ] Meta+1 / 2 / 3 trocam de modo; apertar de novo volta ao normal.
- [ ] Modo Jogo: aviso de teste (`notify-send teste`) não aparece; `powerprofilesctl get` (ou `busctl get-property net.hadess.PowerProfiles /net/hadess/PowerProfiles net.hadess.PowerProfiles ActiveProfile`) mostra `performance`.
- [ ] Standby: telas apagam; `systemd-inhibit --list` mostra "IpeOS" enquanto roda `sleep 600 &` com CPU alta (ex.: `stress` ou render).
- [ ] Meta+Shift+Q pergunta e fecha tudo; um editor com arquivo não salvo pergunta antes.
- [ ] Meta+Tab abre a visão geral.
- [ ] `ipeos-tema claro|escuro|auto` troca as cores; `ipeos-tema destaque "#3E8E5A"` muda o destaque.
- [ ] `ipeos-movimento desligado` e `suave` mudam as animações.
- [ ] Terminal: prompt de duas linhas, fonte JetBrains Mono.
- [ ] Backup: salvar um arquivo em Documentos mostra "Agora / Depois / Hoje não" (precisa do disco em /mnt/backup, pode ser um disco virtual).
- [ ] Download no Brave termina e mostra aviso; `ipeos-aviso "teste" -- sleep 3` avisa.
- [ ] Render curto no Blender (F12) cria `/mnt/blender/.ipeos/render-terminou` e mostra aviso.
- [ ] Atualização: `sudo systemctl start ipeos-atualizar` e `journalctl -u ipeos-atualizar`; `sudo snapper list` mostra o par pre/post numa atualização grande.
- [ ] `systemctl is-enabled cups bluetooth` mostra desligado; ao conectar um adaptador Bluetooth USB virtual o serviço liga.
- [ ] `sudo firewall-cmd --get-default-zone` mostra `public`.
- [ ] TPM: `sudo ./scripts/04-seguranca.sh`, reiniciar, o disco destrava sozinho.

No PC real, **antes de formatar qualquer disco**: `sudo ./scripts/05-discos.sh listar` e confira modelo e tamanho de cada um.
