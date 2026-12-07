# Minha Distro (nome provisório)

Uma distro Linux pessoal, feita para **jogar, programar, usar o Blender e estudar**,
pensada para computadores com **processador e placa de vídeo AMD**.

| O que é | Qual escolhemos |
|---|---|
| Base (de onde vêm os programas e atualizações) | Debian 13 "trixie" |
| Área de trabalho (a "cara" do sistema) | KDE Plasma, com Wayland |
| Instalador (o programa que coloca o sistema no HD/SSD) | Calamares |
| Drivers de vídeo | Mesa/RADV, abertos, já vêm no sistema |

**Programas incluídos:** Steam, Blender, VS Code, Git, Python, LibreOffice, Firefox,
loja de apps Discover (com Flatpak), tudo em português e com teclado ABNT2.

## Como a ISO é gerada

Você **não precisa ter Linux** para gerar a ISO: o GitHub faz isso sozinho.

1. Toda mudança enviada para o repositório dispara o build na aba **Actions**
   (dá para disparar na mão em *Actions → Gerar ISO → Run workflow*).
2. O build demora mais ou menos **1 a 2 horas**.
3. Quando terminar, abra o build e baixe o arquivo **iso** em *Artifacts*.
   Ele vem dentro de um `.zip`: extraia para ter o arquivo `.iso`.

Para uma versão "oficial", crie uma tag (ex.: `v0.1`). A ISO aparece em **Releases**.
Como o GitHub só aceita arquivos de até 2 GB ali, a ISO pode vir dividida em partes
(`.part00`, `.part01`...). Para juntar no Windows, abra o *Prompt de Comando* na pasta e rode:

```
copy /b minha-distro-0.1-amd64.iso.part00 + minha-distro-0.1-amd64.iso.part01 minha-distro-0.1-amd64.iso
```

No Linux: `cat minha-distro-0.1-amd64.iso.part* > minha-distro-0.1-amd64.iso`

## Gravar no pendrive (live USB)

Use um pendrive de **8 GB ou mais**. **Tudo que estiver nele será apagado.**

**Opção 1: balenaEtcher (mais fácil)**
1. Baixe em https://etcher.balena.io e instale.
2. *Flash from file* → escolha a `.iso`.
3. *Select target* → escolha o pendrive.
4. *Flash!* e espere terminar.

**Opção 2: Rufus (Windows)**
1. Baixe em https://rufus.ie.
2. Em *Dispositivo*, escolha o pendrive; em *Seleção de boot*, a `.iso`.
3. Clique em *Iniciar*. Se perguntar o modo, escolha **Gravar em modo Imagem DD**.

## Dar boot pelo pendrive

1. Com o pendrive conectado, reinicie o PC.
2. Aperte a tecla do **menu de boot** logo ao ligar (geralmente `F12`, `F11`, `F8` ou `Esc`,
   depende da placa-mãe).
3. Escolha o pendrive (pode aparecer como "UEFI: nome do pendrive").
4. O sistema abre em **modo live**: roda direto do pendrive, sem mexer no seu HD/SSD.
   Usuário: `user`, senha: `live`.
5. Para instalar de verdade, use o ícone **Instalar** na área de trabalho.
   Deixe a internet conectada durante a instalação.

> Se o PC tiver *Secure Boot* e o boot falhar, desative o Secure Boot na BIOS para testar.

## Testar numa máquina virtual (sem pendrive)

Uma **máquina virtual** é um "computador de mentira" dentro do seu, ótimo para testar sem riscos.

**No Windows:** o jeito mais fácil é o [VirtualBox](https://www.virtualbox.org):
*Novo* → tipo *Linux / Debian (64-bit)* → 4 GB de RAM → aponte para a `.iso`.

**No Linux, com QEMU:**
```
sudo apt install qemu-system-x86 ovmf
./scripts/testar-qemu.sh caminho/da/minha-distro-0.1-amd64.iso
```

## Primeiro uso

- **Steam:** na primeira vez que abrir, ela baixa o resto dela mesma (uns 300 MB).
- **Outros apps** (Discord, Lutris, Heroic, Spotify...): abra a loja **Discover**.

## Estrutura do projeto

```
distro.conf                  nome e versão da distro (mude aqui)
live/auto/config             opções do live-build (ferramenta oficial do Debian que monta a ISO)
live/config/package-lists/   listas de programas que entram no sistema
live/config/hooks/normal/    scripts extras rodados durante o build (Steam, VS Code)
scripts/build.sh             gera a ISO (usado pelo GitHub Actions)
scripts/testar-qemu.sh       abre a ISO numa máquina virtual
.github/workflows/           o build automático no GitHub
```

Para adicionar um programa, coloque o nome do pacote do Debian
(procure em https://packages.debian.org) numa das listas em `live/config/package-lists/`.

**Gerar localmente** (num Linux com Docker):
```
docker run --rm --privileged -v "$PWD":/work -w /work debian:trixie bash scripts/build.sh
```
A ISO aparece na pasta `out/`.
