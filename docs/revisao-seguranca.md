# Revisão de segurança do IpeOS (dez/2026)

Revisão de tudo que estava na `main` antes de instalar no PC real. As linhas citadas
são as da `main` **antes** desta correção. "Corrigido" = já mudado neste pull request.
"Decisão" = é escolha sua; nada foi mudado.

## Gravidade ALTA

1. **O sandbox não tirava o acesso amplo que os apps pedem sozinhos.** Corrigido.
   `scripts/04-seguranca.sh:11-23` e `bin/ipeos-instalar-app:70` usavam só `flatpak override --reset`,
   que apaga ajustes antigos mas mantém o que o app pede no Flathub. Conferi no Flathub:
   Blender, Krita e OnlyOffice pedem `host` (o disco inteiro), Obsidian pede `home` e `/mnt`,
   Steam pede `/mnt` (que inclui `/mnt/backup`). Ou seja, a regra "só o que for liberado" não valia.
   Correção: antes de liberar as pastas da lista, os scripts agora **negam** `host`, `home`, `/mnt`,
   `/media`, `/run/media` e o canal que deixa um app rodar comandos fora do sandbox
   (`org.freedesktop.Flatpak`). Abrir arquivo pela janela "Abrir" do sistema continua funcionando.
   Efeito colateral: o Blender usa um navegador de arquivos próprio, então ele só vai enxergar
   `/mnt/blender` e Documentos. Se precisar de outra pasta: `ipeos-instalar-app --liberar org.blender.Blender /pasta`.

2. **O TPM era configurado mesmo com Secure Boot desligado.** Corrigido.
   `scripts/04-seguranca.sh:42-51` só *avisava*. Com Secure Boot desligado, a trava "PCR 7" não
   distingue o seu sistema de um pendrive qualquer, e o TPM entregaria a chave do disco.
   Agora o passo recusa e explica, se `mokutil --sb-state` não disser "SecureBoot enabled"
   (`mokutil` entrou em `pacotes/dnf.txt`).

3. **TPM sem PIN protege o disco roubado, não o PC inteiro levado.** Decisão (ver D1).
   `scripts/04-seguranca.sh:51` usa só PCR 7. No Fedora o initramfs não é assinado, e há ataques
   públicos (com acesso físico e tempo) que fazem o TPM liberar a chave num boot adulterado.
   Você decidiu manter só TPM (risco aceito).

## Gravidade MÉDIA

4. **A recusa do "disco do sistema" não funcionava com Btrfs/criptografia.** Corrigido.
   `scripts/05-discos.sh:52-53` usava `findmnt -no SOURCE /`, que no Fedora devolve algo como
   `/dev/mapper/luks-…[/root]`; a conta dava vazio e a checagem era pulada em silêncio.
   Quem salvava era a 2ª checagem (linha 55, "disco com algo montado"). Agora a 1ª checagem sobe
   a árvore de `/`, `/boot`, `/boot/efi` e `/home` até o disco físico. Também passou a recusar
   **partição** (ex. `/dev/sdb1`): antes ela seria apagada e o script tentaria criar `/dev/sdb11`.
   Testado em simulação: o disco do sistema e um disco montado foram recusados.

5. **Discos ligados pela etiqueta.** Corrigido. `scripts/05-discos.sh:31-32` montava por
   `LABEL=IPEOS-BACKUP`; um pendrive com a mesma etiqueta tomaria o lugar do HD de backup.
   Agora grava `UUID=` (identidade única), recusa etiqueta repetida e usa `nosuid,nodev`.

6. **O backup pode ser apagado por qualquer programa seu.** Decisão (ver D2).
   `/mnt/backup` é do seu usuário (`05-discos.sh:40`) e a senha do restic fica em
   `~/.config/ipeos/restic-senha` (`40-backup.sh:9`). Um vírus de resgate ou um agente
   mal comportado rodando como você consegue apagar o backup.
   **Resolvido (D2):** o backup agora roda como administrador (`scripts/08-backup.sh`, `docs/backup.md`).

7. **A regra dos agentes de IA ainda não existe no sistema.** Decisão (ver D3).
   Nada no repositório limita um agente que rode como o seu usuário (no terminal ou como extensão
   do VSCodium, que fica fora do sandbox). Hoje a regra vale só para apps Flatpak (item 1).
   **Resolvido (D3):** VS Code com travas para Claude Code e Codex (`scripts/09-agentes.sh`, `docs/agentes-ia.md`).

8. **`ipeos-instalar-app` tratava o nome como "curinga".** Corrigido. `bin/ipeos-instalar-app:64`
   usava `grep -qx "$1"`: o nome `.*` passava como "confiável". Agora compara texto puro
   (`grep -qxF`), recusa nomes começando com `-` e valida o ID do Flatpak.

## Gravidade BAIXA

9. `bin/ipeos-atualizar:10-13` (roda como administrador) fazia `cat` de um arquivo seu; um atalho
   (symlink) faria ele imprimir outro arquivo no log. Corrigido: ignora atalho e lê só a 1ª linha.
10. Modo Jogo ou Standby ligado adia atualizações **para sempre** (`ipeos-atualizar:10-16`).
    **Resolvido (D4):** no máximo 3 dias; depois atualiza mesmo no modo (sem reiniciar).
11. Papel de parede: buscava a fonte no Google a cada vez que a área de trabalho abria
    (`web/index.html:8-9`, vaza seu IP) e podia ler outros arquivos do PC (`main.qml:93`).
    Corrigido: fonte local (Inter já é instalada) e página sem acesso a arquivos nem internet.
    De quebra: ele procurava o modo em lugar errado (`main.qml:85`) e não pausava no modo Jogo. Corrigido.
12. Aviso de download mostrava o nome do arquivo como formatação (`ipeos-vigia-downloads:29`).
    Corrigido (escapa `< > &`).
13. `scripts/07-ferramentas.sh:82` quebrava o instalador por causa da pasta `bin/__pycache__`
    (arquivo de cache que foi parar no repositório). Corrigido e criado `.gitignore`.
14. `04-seguranca.sh:62`: linha do `/etc/crypttab` com só 2 campos ficaria errada. Corrigido.
15. Grupo `wireshark` (`02-pacotes.sh:28-31`) deixa qualquer programa seu capturar a rede sem senha.
    Está ok para o uso que você decidiu; só saiba disso.
16. RPM Fusion é instalado por endereço (`01-repositorios.sh:13`), que é o método oficial;
    Brave, VS Code e Fedora conferem assinatura (`gpgcheck=1`). Aceitável.
17. Pastas do backup não podem ter espaço no nome (`40-backup.sh:21`). Já documentado.
18. Rodar o passo 4 de novo apaga o ajuste do aviso de render do Blender (`50-avisos.sh:15`).
    Depois de rodar o passo 4, rode `scripts/usuario/50-avisos.sh` de novo.

## O que está certo

- Nenhum script baixa e executa código da internet (`curl | bash` não existe).
- Formatar só acontece em `05-discos.sh formatar`, com frase digitada, e nunca em simulação.
  O teste `testes/verificar.sh` confere que nenhum outro arquivo tem comando de formatar.
- Perguntas têm resposta padrão "NÃO". Nenhum script mexe em `sudo` ou `polkit`.
- Firewall na zona `public`, sem ssh, samba e cockpit. Bluetooth e impressão desligados.
- Atualização grande só acontece com ponto de restauração criado antes.

## Não deu para verificar sem um Fedora real

- Se o TPM destrava de fato no boot (precisa do PC real; na VM só com TPM virtual).
- Se `snapper` consegue **voltar** um ponto de restauração: o Fedora não dá boot por snapshot
  por padrão. Teste na VM: criar ponto, quebrar algo, restaurar.
- Como Blender, OnlyOffice e Obsidian se comportam com o sandbox mais fechado (item 1).
- Se o NetworkManager respeita a zona `public` do firewall em todas as conexões.
- Papel de parede no Plasma, aviso do Blender, Bluetooth sob demanda (já marcados como não testados).

## Decisões (todas respondidas em dez/2026)

- **D1 TPM:** só TPM, sem PIN. Fica como está; o risco do item 3 foi aceito.
- **D2 Backup:** aprovado. Backup como administrador, em repositório que o seu usuário não apaga.
- **D3 Agentes de IA:** o editor precisa ter agente (Claude Code e Codex). Trocado VSCodium por VS Code,
  com travas: sempre pede confirmação, sandbox nos comandos, sem sudo, sem acesso a backup, `.pfx`
  e configurações do IpeOS. Custo de privacidade da troca em `docs/agentes-ia.md`.
- **D4 Atualizações:** aprovado. Adiar no máximo 3 dias.
