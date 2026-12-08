# Roteiro de teste na máquina virtual

Marque `[x]` o que passou e anote ao lado o que falhou. Faça na ordem.

## 0. Preparar a VM (no Windows, sem tocar nos seus discos)
Use **VirtualBox** ou **GNOME Boxes** (no Windows, VirtualBox). ISO oficial: Fedora KDE Plasma Desktop.
- [ ] 8 GB de RAM, 4 processadores, disco virtual de 60 GB, **EFI ligado**, aceleração 3D ligada
- [ ] Segunda tela virtual (VirtualBox: Tela > Número de monitores = 2) para testar o dock nos dois monitores
- [ ] (Opcional) TPM 2.0 virtual: VirtualBox 7 tem em Sistema > TPM. Sem ele, o destrave automático só se testa no PC real
- [ ] Tirar um **instantâneo** logo após instalar, para voltar atrás se algo quebrar

## 1. Instalação
- [ ] Instala com disco criptografado (LUKS) e sem erro
- [ ] Reinicia e entra na tela de login com nome, foto e senha
- [ ] Sessão é Wayland (rode `echo $XDG_SESSION_TYPE`, deve mostrar `wayland`)
- [ ] Rode `vm/verificar-dentro-da-vm.sh` e anote tudo que deu FALHA

## 2. Visual e dock
- [ ] Dock aparece nos **dois** monitores, escondido; surge ao passar o mouse na borda
- [ ] Botão Iniciar abre o menu; dock cresce ao fixar um app novo
- [ ] Posição do dock muda (centro, canto, lateral)
- [ ] **Meta+Shift+seta** move a janela entre monitores
- [ ] Área de trabalho sem ícones, só o relógio
- [ ] Tema claro e escuro: troca manual funciona; troca automática pela hora funciona
- [ ] Cor de destaque inicial é amarelo #E8B931 e muda nas configurações
- [ ] Fontes: interface em Inter, terminal em JetBrains Mono; trocar para outra da lista funciona
- [ ] Terminal com prompt de duas linhas colorido (visual Kali)
- [ ] Animações suaves; a chave "reduzir movimento" desliga de fato
- [ ] Notificação aparece como bolinha no canto e abre em cartão (nunca no meio da tela)

## 3. Atalhos e apps recentes
- [ ] Carrossel de janelas recentes abre e rola
- [ ] "Fechar tudo" fecha as janelas e **pergunta** antes de fechar algo não salvo
- [ ] `ipeos-bolinha teste`: nasce a bolinha no canto superior direito, vira cartão e volta a ser bolinha; clique na bolinha mostra a lista
- [ ] Bolinha: em modo Jogo/Estudo não aparece nada; com `ipeos-movimento reduzido` o cartão só esmaece
- [ ] Bolinha: aviso do WhatsApp Web (Brave) aparece na bolinha e **não** aparece em dobro no pop-up do Plasma
- [ ] Meta+Tab abre o carrossel; rodinha passa os apps; arrastar para cima fecha; Enter vai para o app
- [ ] Carrossel: "Fechar tudo" com um arquivo não salvo no OnlyOffice pergunta antes, e o OnlyOffice pergunta de novo
- [ ] Ao ligar, nada abre sozinho (só sistema e relógio)

## 4. Modos
- [ ] **Meta+1 Jogo**: avisos silenciam, papel de parede animado pausa, desempenho sobe
- [ ] **Meta+2 Estudo**: avisos silenciam, sem distração
- [ ] **Meta+3 Standby**: telas apagam; um download ou `sleep 600` de teste continua rodando
- [ ] Sair de cada modo volta tudo ao normal
- [ ] Aviso só chega quando um download/render termina (simule com `notify-send` ou um download pequeno)

## 5. Backup
- [ ] Ao salvar um arquivo, aparece "backup agora ou depois"
- [ ] "Agora" copia só o arquivo (incremental, pequeno) para o disco de backup (na VM, um segundo disco virtual)
- [ ] "Depois" não perde o pedido (aparece de novo mais tarde)
- [ ] Restaurar um arquivo do backup funciona

## 6. Atualizações
- [ ] Atualização automática roda sem janela e sem reiniciar sozinha
- [ ] Antes de uma grande, cria ponto de restauração (conferir com `snapper list`, se for o escolhido)
- [ ] Em modo Jogo/Standby a atualização não começa
- [ ] Voltar a um ponto de restauração funciona

## 7. Segurança e sandbox
- [ ] Firewall ativo, portas de entrada fechadas (`sudo firewall-cmd --list-all`; a partir de outro PC/VM, `nmap` na VM não acha nada aberto)
- [ ] Apps dele abrem normalmente (já liberados); um app novo desconhecido pede permissão
- [ ] Um app em sandbox **não** lê a pasta pessoal sem permissão (`flatpak info --show-permissions <app>`)
- [ ] Impressão (CUPS) desligada; Bluetooth parado até ser pedido

## 8. Desempenho
- [ ] Ligue, faça login, espere 3 minutos sem abrir nada, rode `free -m`: RAM usada **entre 1500 e 2500 MB** (anote o valor; na VM pode ficar um pouco diferente)
- [ ] `systemctl list-units --type=service --state=running`: nada estranho rodando
- [ ] Tempo do boot: `systemd-analyze` (anote)

## 9. Programa do FGTS (Python)
- [ ] `python3 -I testes/fgts/teste_assinatura.py` passa
- [ ] Copie o programa para a VM, defina `IPEOS_PFX` e `IPEOS_PFX_SENHA` (use o .pfx **só na VM**, apague no fim) e gere uma guia
- [ ] O PDF da guia abre no Okular e confere com o gerado no Windows
- [ ] O portal Conectividade Social aceita o login/assinatura no Brave? Se não, a VM Windows de apoio fica como plano B

## 10. Final
- [ ] Reiniciar 3 vezes seguidas sem travar
- [ ] Lista final de problemas enviada de volta (cole a saída do script e suas anotações)
